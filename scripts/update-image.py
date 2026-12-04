#!/usr/bin/env python3
"""Track the latest stable LimeSurvey 7 image published by adamzammit."""

import argparse
import json
import os
from pathlib import Path
import re
import stat
import tempfile
from urllib.parse import urlparse
from urllib.request import urlopen


CHART = Path(__file__).resolve().parents[1] / "charts/limesurvey/Chart.yaml"
TAGS_URL = "https://hub.docker.com/v2/namespaces/adamzammit/repositories/limesurvey/tags"
TAG = re.compile(r"7(?:\.(?:0|[1-9][0-9]*)){2,3}")
CHART_VERSION = re.compile(r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}")


def version(value):
    parts = tuple(map(int, value.split(".")))
    return parts + (0,) * (4 - len(parts))


def newest_tag(required_architectures):
    url = f"{TAGS_URL}?page_size=100"
    visited = set()
    candidates = []
    while url:
        endpoint = urlparse(url)
        if endpoint.scheme != "https" or endpoint.netloc != "hub.docker.com" or url in visited:
            raise ValueError(f"Unexpected Docker Hub pagination URL: {url}")
        visited.add(url)
        with urlopen(url, timeout=30) as response:
            page = json.load(response)
        for tag in page["results"]:
            name = tag["name"]
            if not TAG.fullmatch(name):
                continue
            architectures = {
                image["architecture"]
                for image in tag["images"]
                if image.get("os") == "linux" and image.get("status", "active") == "active"
            }
            if required_architectures <= architectures:
                candidates.append(name)
        url = page["next"]
    if not candidates:
        raise ValueError("Docker Hub has no stable LimeSurvey 7 tags for the required platforms.")
    return max(candidates, key=lambda tag: (version(tag), -len(tag)))


def chart_field(document, field, pattern):
    expression = re.compile(rf'^{field}:[ \t]+(?:"([^"\r\n]+)"|([^\s"\x27#]+))[ \t]*$', re.MULTILINE)
    entries = list(expression.finditer(document))
    if len(entries) != 1:
        raise ValueError(f"Expected exactly one top-level {field} in Chart.yaml.")
    value = entries[0][1] or entries[0][2]
    if not pattern.fullmatch(value):
        raise ValueError(f"Unexpected {field}: {value!r}")
    return value, expression


def update_chart(path, tag, write):
    content = path.read_text(encoding="utf-8")
    app_version, app_field = chart_field(content, "appVersion", TAG)
    chart_version, version_field = chart_field(content, "version", CHART_VERSION)
    if version(tag) <= version(app_version):
        print(f"Chart {chart_version} already tracks image {app_version}; newest eligible tag is {tag}.")
        return

    major, minor, patch = map(int, chart_version.split("."))
    next_chart = f"{major}.{minor}.{patch + 1}"
    print(f"Image {app_version} -> {tag}; chart {chart_version} -> {next_chart}")
    if write:
        content = app_field.sub(f'appVersion: "{tag}"', content, count=1)
        content = version_field.sub(f"version: {next_chart}", content, count=1)
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as handle:
            staged = Path(handle.name)
            handle.write(content)
        try:
            staged.chmod(stat.S_IMODE(path.stat().st_mode))
            os.replace(staged, path)
        finally:
            staged.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="Update Chart.yaml. Default is read-only.")
    parser.add_argument("--architectures", default="amd64,arm64", help="Required Linux architectures, comma-separated.")
    args = parser.parse_args()
    architectures = {part.strip() for part in args.architectures.split(",")}
    if not all(re.fullmatch(r"[a-z0-9]+", arch) for arch in architectures):
        parser.error("--architectures must contain comma-separated Linux architecture names")
    try:
        update_chart(CHART, newest_tag(architectures), args.write)
    except (OSError, ValueError, KeyError, TypeError) as error:
        parser.exit(1, f"Could not update LimeSurvey image: {error}\n")


if __name__ == "__main__":
    main()

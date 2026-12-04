#!/usr/bin/env bash
set -euo pipefail
umask 077

defaults=$1
volume=$2
config="$volume/config"
state="$volume/.limesurvey-config-refresh"
previous="$state/previous"
staging="$state/staging"
marker=.area42-image-config

# Use only the configuration shipped with this init container's image.
test -r "$defaults/version.php"
test -r "$defaults/internal.php"
fingerprint=$(
    cd "$defaults"
    find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum
)

mkdir -p -- "$state"
exec 9>"$state/lock"
flock -x 9

# A previous init container may have stopped between the two renames.
if [[ ! -e $config && -d $previous ]]; then
    mv -T -- "$previous" "$config"
fi

if [[ -f $config/$marker && $(cat -- "$config/$marker") == "$fingerprint" ]]; then
    exit 0
fi

trap 'rm -rf -- "$staging"' EXIT
rm -rf -- "$staging"
mkdir -- "$staging"
cp -a -- "$defaults/." "$staging/"
for name in config.php security.php allowed_hosts.php; do
    if [[ -e $config/$name || -L $config/$name ]]; then
        if [[ ! -f $config/$name || -L $config/$name ]]; then
            printf 'Expected a regular file at %s\n' "$config/$name" >&2
            exit 1
        fi
        cp -a -- "$config/$name" "$staging/$name"
    fi
done
printf '%s\n' "$fingerprint" > "$staging/$marker"

if [[ -d $config ]]; then
    rm -rf -- "$previous"
    mv -T -- "$config" "$previous"
fi
if ! mv -T -- "$staging" "$config"; then
    if [[ -d $previous ]]; then
        mv -T -- "$previous" "$config"
    fi
    exit 1
fi

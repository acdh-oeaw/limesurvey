# LimeSurvey

## Description

LimeSurvey Community Edition with persistent configuration refresh on image upgrades.

## Usage

```console
helm install limesurvey ./charts/limesurvey --namespace limesurvey -f values.yaml
```

## Refreshing persistent configuration on image upgrades

The `adamzammit/limesurvey` image ships a configuration tree with each release.
With persistence enabled, `persistence.refreshConfigOnImageChange` replaces
the PVC's `config` directory with that tree when its contents change. It is
enabled by default and refreshes an existing PVC on first use. The init container
preserves `config.php`, `security.php` and `allowed_hosts.php` when present.
The preceding directory is available on the PVC at
`.limesurvey-config-refresh/previous` until the next refresh. Back up the
database and review any additional custom config files before enabling this
option. Provide version-specific customizations separately if they are still
needed with the new image.

This option uses the `Recreate` deployment strategy so older pods stop before
the shared config directory changes. It requires a writable PVC and an init
container security context that can preserve file ownership. Deployment
replacement causes downtime.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` | Set the affinity for the pod. |
| autoscaling.enabled | bool | `false` |  |
| autoscaling.maxReplicas | int | `100` |  |
| autoscaling.minReplicas | int | `1` |  |
| autoscaling.targetCPUUtilizationPercentage | int | `80` |  |
| deployment | object | `{}` |  |
| externalDatabase.database | string | `"limesurvey"` | External Database database name |
| externalDatabase.existingSecret | string | `""` | Use an existing secret for retrieving the database password. The secret must contain the field "mariadb-password" |
| externalDatabase.host | string | `"mariadb.example.com"` | External Database server host |
| externalDatabase.password | string | `""` | External Database user password |
| externalDatabase.port | int | `3306` | External Database server port |
| externalDatabase.type | string | `"mysql"` | Type of external database ("mysql" or "pgsql") |
| externalDatabase.username | string | `"limesurvey"` | External Database username |
| extraDeploy | list | `[]` | This allows you to have an array of extra objects to deploy with the release |
| extraEmptyDirMounts | list | `[]` | This allows you to mount additional "emptyDirs" into the Limesurvey container |
| extraVolumeMounts | list | `[]` | This allows you to mount additional volumes into the Limesurvey container |
| fullnameOverride | string | `""` | String to override the default generated fullname |
| image.pullPolicy | string | `"IfNotPresent"` | The docker image pull policy |
| image.repository | string | `"adamzammit/limesurvey"` | The docker image repository to use |
| image.tag | string | vhart appVersion | The docker image tag to use |
| imagePullSecrets | list | `[]` |  |
| ingress.annotations | object | `{}` | Additional annotations |
| ingress.className | string | `""` | Specifies what type of Ingress should be created |
| ingress.enabled | bool | `false` | Specifies whether Ingress should be created or not |
| ingress.hosts[0].host | string | `"chart-example.local"` |  |
| ingress.hosts[0].paths[0].path | string | `"/"` |  |
| ingress.hosts[0].paths[0].pathType | string | `"ImplementationSpecific"` |  |
| ingress.tls | list | `[]` | Ingress tls |
| initContainerSecurityContext | object | `{}` |  |
| limesurvey.admin.email | string | `"lime@lime.lime"` | The email address of the Limesurvey administrator |
| limesurvey.admin.existingSecret | string | `""` | Use existing secret (admin.password will be ignored). secret must contain the key limesurvey-admin-password |
| limesurvey.admin.name | string | `"Lime Administrator"` | The full name of the Limesurvey administrator |
| limesurvey.admin.password | string | `""` | The password of the Limesurvey administrator |
| limesurvey.admin.username | string | `"admin"` | The username of the Limesurvey administrator) |
| limesurvey.apiMode | string | `"off"` | Set to one of 'off', 'json' or 'xml' to turn on the RPC-API |
| limesurvey.dbSessions | string | `""` | Leave blank or don't set to use file based sessions. Set to any value to use DB based sessions |
| limesurvey.debug | string | `"0"` | Debug level of Limesurvey, 0 is off, 1 for errors, 2 for strict PHP and to be able to edit standard templates |
| limesurvey.dontShowScriptName | string | `""` | Leave blank or don't set to show the script name `index.php` in URLs. Set to any value to omit the script name |
| limesurvey.dontUpdate | string | `""` | Leave blank or don't set for normal startup. Set to any value to avoid updating password, config settings, and clearning cache |
| limesurvey.livenessProbe.enabled | bool | `true` |  |
| limesurvey.livenessProbe.failureThreshold | int | `3` |  |
| limesurvey.livenessProbe.httpGet.httpHeaders[0].name | string | `"X-Forwarded-Proto"` |  |
| limesurvey.livenessProbe.httpGet.httpHeaders[0].value | string | `"https"` |  |
| limesurvey.livenessProbe.httpGet.path | string | `"/"` |  |
| limesurvey.livenessProbe.httpGet.port | string | `"http"` |  |
| limesurvey.livenessProbe.initialDelaySeconds | int | `0` |  |
| limesurvey.livenessProbe.periodSeconds | int | `10` |  |
| limesurvey.livenessProbe.successThreshold | int | `1` |  |
| limesurvey.livenessProbe.timeoutSeconds | int | `1` |  |
| limesurvey.phpSessionSaveHandler | string | `""` | Leave blank or don't set to use default sessions. Set to the desired handler (eg redis, memcached) if you want to specify. Must use in conjuction with phpSessionSavePath |
| limesurvey.phpSessionSavePath | string | `""` | Leave blank or don't set to use default sessions. Set to the desired session path if you want to specify. See https://github.com/phpredis/phpredis#php-session-handler for redis path syntax. Must use in conjuction with phpSessionSaveHandler |
| limesurvey.readinessProbe.enabled | bool | `true` |  |
| limesurvey.readinessProbe.failureThreshold | int | `3` |  |
| limesurvey.readinessProbe.httpGet.httpHeaders[0].name | string | `"X-Forwarded-Proto"` |  |
| limesurvey.readinessProbe.httpGet.httpHeaders[0].value | string | `"https"` |  |
| limesurvey.readinessProbe.httpGet.path | string | `"/"` |  |
| limesurvey.readinessProbe.httpGet.port | string | `"http"` |  |
| limesurvey.readinessProbe.initialDelaySeconds | int | `0` |  |
| limesurvey.readinessProbe.periodSeconds | int | `10` |  |
| limesurvey.readinessProbe.successThreshold | int | `1` |  |
| limesurvey.readinessProbe.timeoutSeconds | int | `1` |  |
| limesurvey.smtp.debug | string | `""` | set this to any value to enable SMTP debug mode |
| limesurvey.smtp.existingSecret | string | `""` | Use existing secret (smtp.password will be ignored). secret must contain the key limesurvey-smtp-password |
| limesurvey.smtp.from_email | string | `"your-email@example.net"` | The email address where messages will be sent from |
| limesurvey.smtp.host | string | `""` | set the SMTP host - you can also specify a different port than 25 by using this format: [hostname:port], e.g. "smtp.example.com:587") |
| limesurvey.smtp.password | string | `""` | SMTP authorization password - empty password is not allowed |
| limesurvey.smtp.ssl | string | `""` | set this to "ssl" to use SSL/TLS or "tls" to use StartTLS for SMTP connection |
| limesurvey.smtp.user | string | `""` | only set this if your server requires authorization - if you set it you HAVE to set a password too |
| limesurvey.sqlDebug | string | `"0"` | Debug level of Limesurvey for SQL, 0 is off, 1 is on - note requires LIMESURVEY_DEBUG set to 2 |
| limesurvey.startupProbe.enabled | bool | `true` |  |
| limesurvey.startupProbe.failureThreshold | int | `3` |  |
| limesurvey.startupProbe.httpGet.httpHeaders[0].name | string | `"X-Forwarded-Proto"` |  |
| limesurvey.startupProbe.httpGet.httpHeaders[0].value | string | `"https"` |  |
| limesurvey.startupProbe.httpGet.path | string | `"/"` |  |
| limesurvey.startupProbe.httpGet.port | string | `"http"` |  |
| limesurvey.startupProbe.initialDelaySeconds | int | `0` |  |
| limesurvey.startupProbe.periodSeconds | int | `10` |  |
| limesurvey.startupProbe.successThreshold | int | `1` |  |
| limesurvey.startupProbe.timeoutSeconds | int | `1` |  |
| limesurvey.tablePrefix | string | `"lime_"` | Set this to "myprefix_" if you want your table names to have the myprefix_ |
| limesurvey.tz | string | `"Europe/Berlin"` | Time zone name. If set, will configure PHP and LimeSurvey to use this time zone |
| limesurvey.useInnodb | string | `"true"` | Leave blank or don't set to use standard MyISAM database. Set to any value to use InnoDB |
| mariadb.architecture | string | `"standalone"` |  |
| mariadb.auth.database | string | `"limesurvey"` |  |
| mariadb.auth.existingSecret | string | `""` | Existing Secret containing mariadb-root-password and mariadb-password. |
| mariadb.auth.password | string | `""` | Application database password. Generated on first install if empty. |
| mariadb.auth.rootPassword | string | `""` | Local MariaDB root password. Generated on first install if empty. |
| mariadb.auth.username | string | `"limesurvey"` |  |
| mariadb.enabled | bool | `true` | Deploy a standalone MariaDB server. Set to false to use externalDatabase. |
| mariadb.image.pullPolicy | string | `"IfNotPresent"` |  |
| mariadb.image.repository | string | `"docker.io/library/mariadb"` | MariaDB container image repository. |
| mariadb.image.tag | string | `"11.8.10"` | MariaDB container image tag. |
| mariadb.primary.affinity | object | `{}` |  |
| mariadb.primary.nodeSelector | object | `{}` |  |
| mariadb.primary.persistence.accessMode | string | `"ReadWriteOnce"` |  |
| mariadb.primary.persistence.enabled | bool | `true` | Enable persistent storage for /var/lib/mysql. |
| mariadb.primary.persistence.existingClaim | string | `""` | Existing PVC initialized by the official MariaDB image, or an empty PVC. |
| mariadb.primary.persistence.size | string | `"8Gi"` |  |
| mariadb.primary.persistence.storageClass | string | `nil` | StorageClass name. A null value uses the cluster default. |
| mariadb.primary.resources | object | `{}` | CPU and memory requests and limits for MariaDB. |
| mariadb.primary.service.ports.mysql | int | `3306` | Port exposed by the MariaDB Service. |
| mariadb.primary.tolerations | list | `[]` |  |
| nameOverride | string | `""` | String to override the default generated name |
| nodeSelector | object | `{}` | Set the node selector for the pod. |
| persistence.accessModes[0] | string | `"ReadWriteOnce"` |  |
| persistence.annotations."helm.sh/resource-policy" | string | `"keep"` |  |
| persistence.enabled | bool | `true` | Enable persistence using Persistent Volume Claims ref: http://kubernetes.io/docs/user-guide/persistent-volumes/ |
| persistence.existingClaim | string | `nil` |  |
| persistence.finalizers[0] | string | `"kubernetes.io/pvc-protection"` |  |
| persistence.refreshConfigOnImageChange | bool | `true` | Refresh version-specific config files on the PVC from the image before starting LimeSurvey. Uses the Recreate deployment strategy. |
| persistence.selectorLabels | object | `{}` |  |
| persistence.size | string | `"5Gi"` |  |
| persistence.storageClass | string | `nil` |  |
| podAnnotations | object | `{}` | Annotations for the pods |
| podSecurityContext | object | `{}` |  |
| replicaCount | int | `1` | Numbers of replicas |
| resources | object | `{}` | Set the resources requests and limits |
| securityContext | object | `{}` |  |
| service.port | int | `80` | Default Service port |
| service.type | string | `"ClusterIP"` | Specifies what type of Service should be created |
| serviceAccount.annotations | object | `{}` | Annotations to add to the service account |
| serviceAccount.create | bool | `false` | Specifies whether a service account should be created |
| serviceAccount.name | string | `""` | The name of the service account to use. If not set and create is true, a name is generated using the fullname template |
| tolerations | list | `[]` | Set the tolerations for the pod. |
| topologySpreadConstraints | list | `[]` | Set the topology spread constraints for the pod. |

**Homepage:** <https://www.limesurvey.org/>

## Source Code

* <https://github.com/adamzammit/limesurvey-docker>
* <https://github.com/LimeSurvey/LimeSurvey>
* <https://github.com/MariaDB/mariadb-docker>

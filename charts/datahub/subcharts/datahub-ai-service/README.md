# datahub-ai-service

A Helm chart for DataHub's AI service, which serves DataHub's MCP tools at `/mcp`. Clients reach
it through the DataHub frontend, which proxies `<frontend host>/mcp` to it. In the `datahub` chart
it is switched by `global.datahub.ai.enabled`, off by default because the image is published from
DataHub v1.10.0. See the `datahub` chart's README,
section "MCP server (datahub-ai-service)", for proxy timeouts, rate limiting and NetworkPolicy.

## Chart Values

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| enabled | bool | `false` | The `datahub` chart's fallback switch, read only when `global.datahub.ai.enabled` is unset (as after `helm upgrade --reuse-values` from an older chart). Use `global.datahub.ai.enabled` |
| image.repository | string | `"acryldata/datahub-ai-service"` | Image repository |
| image.tag | string | `global.datahub.version` | Image tag |
| replicaCount | int | `1` | Replicas when the HPA is off |
| mcp.enabled | bool | `true` | Serve MCP at `/mcp` (`DATAHUB_AI_MCP_ENABLED`) |
| mcp.responseMode | string | `"sse"` | `sse` streams responses; `json` returns one body, for proxies that can't stream (`DATAHUB_AI_MCP_RESPONSE_MODE`) |
| mcp.mutationsOverride | bool | unset | `false` turns off the tools that change metadata (`TOOLS_IS_MUTATION_ENABLED`); unset keeps the service's default |
| gmsUrl | string | `""` | GMS base URL (`DATAHUB_GMS_URL`). Empty: `<protocol>://<release>-datahub-gms:<port>` from `global.datahub.gms`, plus `global.basePath.gms` when base paths are on |
| authMode | string | `"auto"` | `auto` follows GMS; `required` serves `/mcp` only while GMS auth is on (`DATAHUB_AI_AUTH_MODE`) |
| tokenCacheTtlSeconds | number | `300` | How long a verified token is trusted before GMS checks it again; a revoked token works for up to this long (`DATAHUB_MCP_TOKEN_CACHE_TTL_SECONDS`) |
| gmsTimeoutSeconds | number | unset (30) | Timeout for each request to GMS (`DATAHUB_AI_GMS_TIMEOUT_SECONDS`) |
| toolTimeLimitSeconds | number | unset (300) | How long one tool call may keep calling GMS (`DATAHUB_AI_TOOL_TIME_LIMIT_SECONDS`) |
| allowedHosts | list | `[]` | Hosts `/mcp` answers while GMS auth is off (`DATAHUB_AI_ALLOWED_HOSTS`). Empty: the frontend's Ingress and HTTPRoute hostnames plus localhost |
| allowedOrigins | list | `[]` | Origins `/mcp` accepts while GMS auth is off (`DATAHUB_AI_ALLOWED_ORIGINS`). Empty: as for `allowedHosts`, over http and https |
| trustedProxies | list | `[]` | Peers whose `X-Forwarded-Host` is believed (`DATAHUB_AI_TRUSTED_PROXIES`). Empty: `<release>-datahub-frontend-headless`, the frontend's pods |
| telemetry.enabled | bool | `true` | Anonymous DataHub SDK telemetry (`DATAHUB_TELEMETRY_ENABLED`); `false` turns it off. With the NetworkPolicy on, allow its egress in `networkPolicy.telemetry.to` |
| usageEvents.enabled | bool | `true` | Record tool calls as DataHub usage events (`DATAHUB_AI_USAGE_EVENTS_ENABLED`) |
| extraEnvs | list | `[]` | Extra environment variables |
| resources | object | `{}` | Container resources (the `datahub` chart sets requests and a memory limit) |
| podSecurityContext | object | non-root, uid/gid 1000, `RuntimeDefault` seccomp | Pod security context |
| securityContext | object | non-root, read-only root filesystem, no capabilities | Container security context; `/tmp` is an `emptyDir` |
| terminationGracePeriodSeconds | int | `60` | Time for in-flight calls to finish on shutdown |
| service.type | string | `"ClusterIP"` | Service type |
| service.port | int | `9005` | Service port |
| podDisruptionBudget.enabled | bool | `true` | Create a PodDisruptionBudget |
| podDisruptionBudget.maxUnavailable | int | `1` | Or set `minAvailable` instead |
| hpa.enabled | bool | `false` | Create a HorizontalPodAutoscaler (`minReplicas` 2, `maxReplicas` 4, CPU 70%, memory 80%) |
| serviceMonitor.create | bool | `false` | Create a ServiceMonitor for `serviceMonitor.path` (`/metrics`, for a future endpoint) |
| networkPolicy.enabled | bool | `false` | Allow only frontend ingress and GMS and DNS egress |
| networkPolicy.frontendPodSelector | object | `{}` | Pods allowed in. Empty: the release's `datahub-frontend` pods |
| networkPolicy.gms.to / ports | list | the release's `datahub-gms` pods, TCP 8080 | GMS egress; set `to` when GMS is outside the release |
| networkPolicy.dns.to / ports | list | `kube-system` `k8s-app: kube-dns`, UDP/TCP 53 | DNS egress |
| networkPolicy.prometheus.enabled / from | bool / list | `false` / `[]` | Scrape ingress on the service port |
| networkPolicy.telemetry.to / ports | list | `[]` / TCP 443 | Telemetry egress, only with `telemetry.enabled` |
| networkPolicy.extraIngress / extraEgress | list | `[]` | Further rules |

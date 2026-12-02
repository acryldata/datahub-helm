{{/*
Checks for global.datahub.ai.enabled. Each subchart sees only its own values, so datahub-ai-service
and the frontend find each other and GMS by the names those subcharts use by default, and the pods
get them as plain environment variables (a change rolls the pods). Here the umbrella chart, which
sees every subchart's values, renders the real names with each subchart's own helpers and fails
when an override (fullnameOverride, nameOverride, service.port) would leave a default pointing at
nothing, naming the value to set. It also checks the images are new enough for MCP.
*/}}
{{- define "datahub.validate.aiService" -}}
{{- $ai := index .Values "datahub-ai-service" | default dict -}}
{{- $frontend := index .Values "datahub-frontend" | default dict -}}
{{- $gms := index .Values "datahub-gms" | default dict -}}
{{- $global := .Values.global.datahub -}}
{{- $aiCtx := dict "Values" (merge (dict "global" .Values.global) $ai) "Release" .Release "Chart" (dict "Name" "datahub-ai-service") -}}
{{- $frontendCtx := dict "Values" (merge (dict "global" .Values.global) $frontend) "Release" .Release "Chart" (dict "Name" "datahub-frontend") -}}
{{- $gmsCtx := dict "Values" $gms "Release" .Release "Chart" (dict "Name" "datahub-gms") -}}
{{- $errors := list -}}

{{- /* The AI service, the frontend's /mcp proxy and GMS's MCP_SERVER_ENABLED ship in v1.10.0. */ -}}
{{- $images := list (list "datahub-ai-service" (($ai.image | default dict).tag | default $global.version)) -}}
{{- if $frontend.enabled -}}
{{- $images = append $images (list "datahub-frontend" (($frontend.image | default dict).tag | default $global.version)) -}}
{{- end -}}
{{- if $gms.enabled -}}
{{- $images = append $images (list "datahub-gms" (($gms.image | default dict).tag | default $global.version)) -}}
{{- end -}}
{{- range $images -}}
{{- $tag := toString (index . 1) -}}
{{- /* Nested, not and: Helm 3.4 evaluates every argument of and. Only plain vX.Y.Z tags are checked. */ -}}
{{- if regexMatch "^v?[0-9]+\\.[0-9]+\\.[0-9]+$" $tag -}}
{{- if semverCompare "<1.10.0" $tag -}}
{{- $errors = append $errors (printf "%s's image tag is %s; MCP needs DataHub v1.10.0 or later. Set global.datahub.version (or %s.image.tag) to v1.10.0+, or global.datahub.ai.enabled=false." (index . 0) $tag (index . 0)) -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- /* The frontend's /mcp proxy target. */ -}}
{{- if and $frontend.enabled (not ($global.ai | default dict).serviceUrl) -}}
{{- $actual := printf "http://%s:%v" (include "datahub-ai-service.fullname" $aiCtx) (($ai.service | default dict).port | default 9005) -}}
{{- $expected := include "datahub-frontend.aiServiceUrl" $frontendCtx -}}
{{- if ne $actual $expected -}}
{{- $errors = append $errors (printf "the frontend would send /mcp to %s, but datahub-ai-service's Service is %s. Set global.datahub.ai.serviceUrl=%s." $expected $actual $actual) -}}
{{- end -}}
{{- end -}}

{{- /* GMS, for datahub-ai-service. */ -}}
{{- if and $gms.enabled (not $ai.gmsUrl) (not ($global.gms | default dict).host) -}}
{{- $name := include "datahub-gms.fullname" $gmsCtx -}}
{{- $port := ($gms.service | default dict).port | default 8080 -}}
{{- $url := include "datahub-ai-service.gmsUrl" $aiCtx -}}
{{- $want := printf "%s://%s:%v" (($global.gms | default dict).protocol | default "http") $name $port -}}
{{- if not (or (eq $url $want) (hasPrefix (printf "%s/" $want) $url)) -}}
{{- $errors = append $errors (printf "datahub-ai-service would reach GMS at %s, but GMS's Service is %s port %v. Set global.datahub.gms.host=%s and global.datahub.gms.port=\"%v\" (or datahub-ai-service.gmsUrl)." $url $name $port $name $port) -}}
{{- end -}}
{{- end -}}

{{- /* The frontend's headless Service, whose pods datahub-ai-service trusts. */ -}}
{{- if and $frontend.enabled (not $ai.trustedProxies) -}}
{{- $actual := include "datahub-frontend.headlessServiceName" $frontendCtx -}}
{{- $expected := include "datahub-ai-service.trustedProxies" $aiCtx -}}
{{- if ne $actual $expected -}}
{{- $errors = append $errors (printf "datahub-ai-service would trust %s, but the frontend's headless Service is %s. Set datahub-ai-service.trustedProxies[0]=%s." $expected $actual $actual) -}}
{{- end -}}
{{- end -}}

{{- /* NetworkPolicy pod selectors use the default app.kubernetes.io/name labels. */ -}}
{{- $np := $ai.networkPolicy | default dict -}}
{{- if $np.enabled -}}
{{- if and $frontend.enabled (not $np.frontendPodSelector) -}}
{{- $label := include "datahub-frontend.name" $frontendCtx -}}
{{- if ne $label "datahub-frontend" -}}
{{- $errors = append $errors (printf "datahub-ai-service's NetworkPolicy would admit pods labeled app.kubernetes.io/name=datahub-frontend, but the frontend's pods are labeled %s. Set datahub-ai-service.networkPolicy.frontendPodSelector." $label) -}}
{{- end -}}
{{- end -}}
{{- if and $gms.enabled (not ($np.gms | default dict).to) -}}
{{- $label := include "datahub-gms.name" $gmsCtx -}}
{{- if ne $label "datahub-gms" -}}
{{- $errors = append $errors (printf "datahub-ai-service's NetworkPolicy would allow GMS pods labeled app.kubernetes.io/name=datahub-gms, but GMS's pods are labeled %s. Set datahub-ai-service.networkPolicy.gms.to." $label) -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- if $errors -}}
{{- fail (printf "global.datahub.ai.enabled is true, but:\n- %s" (join "\n- " $errors)) -}}
{{- end -}}
{{- end -}}

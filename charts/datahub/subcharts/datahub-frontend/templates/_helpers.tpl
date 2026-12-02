{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "datahub-frontend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "datahub-frontend.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "datahub-frontend.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "datahub-frontend.labels" -}}
helm.sh/chart: {{ include "datahub-frontend.chart" . }}
{{ include "datahub-frontend.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels
*/}}
{{- define "datahub-frontend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "datahub-frontend.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define "datahub-frontend.serviceAccountName" -}}
{{- if .Values.serviceAccount.name -}}
{{- .Values.serviceAccount.name -}}
{{- else if and .Values.global.datahub.appServiceAccount .Values.global.datahub.appServiceAccount.name -}}
{{- .Values.global.datahub.appServiceAccount.name -}}
{{- else if .Values.serviceAccount.create -}}
{{- default (include "datahub-frontend.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- default "default" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}

{{/*
Return the appropriate apiVersion for ingress.
*/}}
{{- define "datahub-frontend.ingress.apiVersion" -}}
{{- if semverCompare ">=1.19-0" (default "1.19-0" ((.Capabilities).KubeVersion).Version) -}}
{{- print "networking.k8s.io/v1" -}}
{{- else if semverCompare "<1.14-0" .Capabilities.KubeVersion.Version }}
{{- print "extensions/v1beta1" -}}
{{- else -}}
{{- print "networking.k8s.io/v1beta1" -}}
{{- end -}}
{{- end -}}

{{/*
Return the appropriate apiVersion for HorizontalPodAutoscaler.
*/}}
{{- define "datahub-frontend.hpa.apiVersion" -}}
  {{- if and (.Capabilities.APIVersions.Has "autoscaling/v2") (semverCompare ">=1.23-0" .Capabilities.KubeVersion.Version) -}}
    {{- print "autoscaling/v2" -}}
  {{- else -}}
    {{- print "autoscaling/v2beta1" -}}
  {{- end -}}
{{- end -}}

{{- define "acryl.debug" -}}
{{- if .Values.debug.enabled -}}
  {{- if .Values.debug.suspend -}}
    {{ "-agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address=5005" | quote }}
  {{- else -}}
    {{ "-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=5005" | quote }}
  {{- end -}}
{{- else -}}
  {{- "" -}}
{{- end -}}
{{- end -}}

{{/*
Kafka IAM environment variables for AWS MSK authentication if enabled.
For Java/Spring-based services that use Spring Kafka.
*/}}
{{- define "datahub.kafka.iam.env" -}}
{{- if .Values.global.kafka.iam.enabled -}}
- name: SPRING_KAFKA_PROPERTIES_SASL_CLIENT_CALLBACK_HANDLER_CLASS
  value: software.amazon.msk.auth.iam.IAMClientCallbackHandler
- name: SPRING_KAFKA_PROPERTIES_SASL_JAAS_CONFIG
  value: software.amazon.msk.auth.iam.IAMLoginModule required;
- name: SPRING_KAFKA_PROPERTIES_SASL_MECHANISM
  value: AWS_MSK_IAM
- name: SPRING_KAFKA_PROPERTIES_SSL_PROTOCOL
  value: TLS
- name: SPRING_KAFKA_PROPERTIES_SECURITY_PROTOCOL
  value: SASL_SSL
{{- end -}}
{{- end -}}

{{/*
Create the jvm shadow debug flag
*/}}
{{- define "datahub-frontend-alt.debug" -}}
{{- $ := index . 0 -}}
{{- $altKey := index . 1 -}}
{{- $altValue := index . 2 -}}
{{- if ($altValue.debug).enabled -}}
    {{- if ($altValue.debug).suspend -}}
    "{{- printf "%s=%s" "-agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address" (default 5005 ($altValue.debug).port | toString) -}}"
    {{- else -}}
    "{{- printf "%s=%s" "-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address" (default 5005 ($altValue.debug).port | toString) -}}"
    {{- end -}}
{{- else -}}
    {{ "" }}
{{- end -}}
{{- end -}}

{{/*
Expand the name for alternatives
*/}}
{{- define "datahub-frontend-alt.name" -}}
{{- $ := index . 0 -}}
{{- $altKey := index . 1 -}}
{{- $altValue := index . 2 -}}
{{- default (printf "%s-%s" $.Chart.Name $altKey) $altValue.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name for alternative components
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "datahub-frontend-alt.fullname" -}}
{{- $ := index . 0 -}}
{{- $altKey := index . 1 -}}
{{- $altValue := index . 2 -}}
{{- if hasKey $altValue "fullnameOverride" -}}
  {{- $altValue.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
  {{- $name := default (printf "%s-%s" $.Chart.Name $altKey) $altValue.nameOverride -}}
  {{- if and (contains $name $.Release.Name) (contains $name $altKey) -}}
    {{- $name | trunc 63 | trimSuffix "-" -}}
  {{- else -}}
    {{- printf "%s-%s" $.Release.Name $name | trunc 63 | trimSuffix "-" -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create a default fully qualified app name for alternative *GMS* components
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "datahub-frontend-alt.gms_fullname" -}}
{{- $ := index . 0 -}}
{{- $altKey := index . 1 -}}
{{- $altValue := index . 2 -}}
{{- if hasKey $altValue "gmsFullnameOverride" -}}
  {{- $altValue.gmsFullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
  {{- $name := default (printf "datahub-gms-%s" $altKey) $altValue.gmsNameOverride -}}
  {{- if contains $name $.Release.Name -}}
    {{- printf $name | trunc 63 | trimSuffix "-" -}}
  {{- else -}}
    {{- printf "%s-%s" $.Release.Name $name | trunc 63 | trimSuffix "-" -}}
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Common alternative labels
*/}}
{{- define "datahub-frontend-alt.labels" -}}
{{- $ := index . 0 -}}
{{- $altKey := index . 1 -}}
{{- $altValue := index . 2 -}}
helm.sh/chart: {{ include "datahub-frontend.chart" $ }}
{{ include "datahub-frontend-alt.selectorLabels" . }}
{{- if $.Chart.AppVersion }}
app.kubernetes.io/version: {{ $.Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ $.Release.Service }}
{{- end -}}

{{/*
Selector alternative labels
*/}}
{{- define "datahub-frontend-alt.selectorLabels" -}}
{{- $ := index . 0 -}}
{{- $altKey := index . 1 -}}
{{- $altValue := index . 2 -}}
app.kubernetes.io/name: {{ include "datahub-frontend-alt.name" . }}
app.kubernetes.io/instance: {{ $.Release.Name }}
{{- end -}}

{{/*
global.datahub.monitoring metricsMode: legacy | jmx_and_actuator | actuator_only (default jmx_and_actuator).
*/}}
{{- define "datahub-frontend.monitoring.metricsMode" -}}
{{- .Values.global.datahub.monitoring.metricsMode | default "jmx_and_actuator" | trim -}}
{{- end -}}

{{- define "datahub-frontend.monitoring.jmxPort" -}}
{{- int (.Values.global.datahub.monitoring.jmxPort | default 4318) -}}
{{- end -}}

{{- define "datahub-frontend.monitoring.actuatorPrometheusPort" -}}
{{- int (.Values.global.datahub.monitoring.actuatorPrometheusPort | default 4319) -}}
{{- end -}}

{{- define "datahub-frontend.monitoring.jmxMetricsPath" -}}
{{- (.Values.global.datahub.monitoring.jmxExporter | default dict).metricsPath | default "/metrics" -}}
{{- end -}}

{{/*
Management-port probes (/health/live, /health/ready) share the listener that
serves /actuator/prometheus. Reject a port that cannot be that listener.
*/}}
{{- define "datahub-frontend.management.validate" -}}
{{- $management := .Values.management | default dict -}}
{{- if $management.enabled -}}
{{- $mgmtPort := int ($management.port | default 4319) -}}
{{- if eq $mgmtPort (int .Values.service.containerPort) -}}
{{- fail "datahub-frontend.management.port must not equal the Play HTTP container port; probes belong on MANAGEMENT_SERVER_PORT" -}}
{{- end -}}
{{- $mode := include "datahub-frontend.monitoring.metricsMode" . -}}
{{- if and .Values.global.datahub.monitoring.enablePrometheus (or (eq $mode "jmx_and_actuator") (eq $mode "actuator_only")) -}}
{{- $promPort := int (include "datahub-frontend.monitoring.actuatorPrometheusPort" .) -}}
{{- if ne $mgmtPort $promPort -}}
{{- fail (printf "datahub-frontend.management.port (%d) must equal global.datahub.monitoring.actuatorPrometheusPort (%d): /health/live, /health/ready, and /actuator/prometheus share MANAGEMENT_SERVER_PORT" $mgmtPort $promPort) -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Graceful shutdown env vars.
FRONTEND_WAIT_BEFORE_TERMINATION and FRONTEND_SERVER_TERMINATION_TIMEOUT are set only when
gracefulshutdownEnabled is true, so the app keeps its defaults (no wait on stop) otherwise.
*/}}
{{- define "datahub-frontend.gracefulShutdownEnvs" -}}
- name: FRONTEND_GRACEFUL_SHUTDOWN_ENABLED
  value: {{ .Values.gracefulshutdownEnabled | quote }}
- name: FRONTEND_BEFORE_SERVICE_UNBIND_TIMEOUT
  value: {{ .Values.beforeServiceUnbindTimeout | quote }}
- name: FRONTEND_SERVICE_REQUESTS_DONE_TIMEOUT
  value: {{ .Values.serviceRequestDoneTimeout | quote }}
- name: FRONTEND_SERVICE_STOP_TIMEOUT
  value: {{ .Values.serviceStopTimeout | quote }}
{{- if .Values.gracefulshutdownEnabled }}
- name: FRONTEND_WAIT_BEFORE_TERMINATION
  value: {{ .Values.waitBeforeTermination | quote }}
- name: FRONTEND_SERVER_TERMINATION_TIMEOUT
  value: {{ .Values.serverTerminationTimeout | quote }}
{{- end }}
{{- end -}}

{{/*
/mcp proxy to datahub-ai-service. DATAHUB_AI_SERVICE_URL is set only while global.datahub.ai.enabled;
without it the frontend answers /mcp with 404. global.datahub.ai.serviceUrl wins; otherwise the AI
service's Service as datahub-ai-service names it without fullnameOverride or nameOverride. The
datahub chart fails the render when that Service is named or numbered differently.
*/}}
{{- define "datahub-frontend.aiServiceUrl" -}}
{{- $ai := (.Values.global.datahub).ai | default dict -}}
{{- if $ai.serviceUrl -}}
{{- $ai.serviceUrl -}}
{{- else if contains "datahub-ai-service" .Release.Name -}}
{{- printf "http://%s:9005" (.Release.Name | trunc 63 | trimSuffix "-") -}}
{{- else -}}
{{- printf "http://%s:9005" (printf "%s-datahub-ai-service" .Release.Name | trunc 63 | trimSuffix "-") -}}
{{- end -}}
{{- end -}}

{{- define "datahub-frontend.aiServiceEnvs" -}}
{{- $ai := (.Values.global.datahub).ai | default dict -}}
{{- if $ai.enabled -}}
- name: DATAHUB_AI_SERVICE_URL
  value: {{ include "datahub-frontend.aiServiceUrl" . | quote }}
{{- $proxy := .Values.aiProxy | default dict }}
{{- with $proxy.timeoutSeconds }}
- name: DATAHUB_AI_PROXY_TIMEOUT_SECONDS
  value: {{ . | quote }}
{{- end }}
{{- with $proxy.streamIdleTimeoutSeconds }}
- name: DATAHUB_AI_PROXY_STREAM_IDLE_TIMEOUT_SECONDS
  value: {{ . | quote }}
{{- end }}
{{- with $proxy.maxInFlight }}
- name: DATAHUB_AI_PROXY_MAX_IN_FLIGHT
  value: {{ . | quote }}
{{- end }}
{{- end -}}
{{- end -}}

{{/*
Headless Service that resolves to the frontend pods' own addresses. datahub-ai-service trusts
X-Forwarded-Host only from these, since that is where proxied /mcp connections come from.
*/}}
{{- define "datahub-frontend.headlessServiceName" -}}
{{- $name := include "datahub-frontend.fullname" . -}}
{{- $h := printf "%s-headless" ($name | trunc 54 | trimSuffix "-") -}}
{{- /* A 63-character name that already ends in -headless would map to itself. */ -}}
{{- if eq $h $name -}}
{{- $h = printf "%s-headless" ($name | trunc 53 | trimSuffix "-") -}}
{{- end -}}
{{- $h -}}
{{- end -}}

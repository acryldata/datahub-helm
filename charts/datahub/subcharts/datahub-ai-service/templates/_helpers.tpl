{{/* vim: set filetype=mustache: */}}
{{- define "datahub-ai-service.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Fully qualified app name. If the release name contains the chart name, it is used as is.
*/}}
{{- define "datahub-ai-service.fullname" -}}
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

{{- define "datahub-ai-service.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "datahub-ai-service.labels" -}}
helm.sh/chart: {{ include "datahub-ai-service.chart" . }}
{{ include "datahub-ai-service.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "datahub-ai-service.selectorLabels" -}}
app.kubernetes.io/name: {{ include "datahub-ai-service.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "datahub-ai-service.serviceAccountName" -}}
{{- $app := (.Values.global.datahub).appServiceAccount | default dict -}}
{{- if .Values.serviceAccount.name -}}
{{- .Values.serviceAccount.name -}}
{{- else if $app.name -}}
{{- $app.name -}}
{{- else if .Values.serviceAccount.create -}}
{{- include "datahub-ai-service.fullname" . -}}
{{- else -}}
default
{{- end -}}
{{- end -}}

{{- define "datahub-ai-service.image" -}}
{{- $registry := .Values.image.registry | default .Values.global.imageRegistry -}}
{{- $tag := .Values.image.tag | default (.Values.global.datahub).version -}}
{{- /* Nested, not and: Helm 3.4 evaluates every argument of and. Its lint also renders this
subchart while global.datahub.ai.enabled is off, hence that check too. */ -}}
{{- if (((.Values.global).datahub).ai).enabled -}}
{{- if regexMatch "^v?[0-9]+\\.[0-9]+\\.[0-9]+$" (toString $tag) -}}
{{- if semverCompare "<1.10.0" (toString $tag) -}}
{{- fail (printf "datahub-ai-service needs DataHub v1.10.0 or later; the image tag is %v. Set global.datahub.version (or datahub-ai-service.image.tag) to v1.10.0+, or global.datahub.ai.enabled=false." $tag) -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- if $registry -}}{{ $registry }}/{{- end -}}
{{ .Values.image.repository }}:{{ required "datahub-ai-service.image.tag or global.datahub.version is required" $tag }}
{{- end -}}

{{/*
ConfigMap the datahub chart renders with GMS's URL, the frontend's headless Service and public
hostnames, under the names those Services are rendered with.
*/}}
{{- define "datahub-ai-service.configMapName" -}}
{{- printf "%s-datahub-ai-service-config" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "datahub-ai-service.hpa.apiVersion" -}}
{{- if .Capabilities.APIVersions.Has "autoscaling/v2" -}}
autoscaling/v2
{{- else -}}
autoscaling/v2beta2
{{- end -}}
{{- end -}}

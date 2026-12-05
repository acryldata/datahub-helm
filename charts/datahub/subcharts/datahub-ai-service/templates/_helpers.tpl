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
{{- if $registry -}}{{ $registry }}/{{- end -}}
{{ .Values.image.repository }}:{{ required "datahub-ai-service.image.tag or global.datahub.version is required" $tag }}
{{- end -}}

{{/*
GMS base URL: gmsUrl, else global.datahub.gms (host defaults to GMS's Service name when it has no
fullnameOverride or nameOverride), plus the GMS base path when one is set. The datahub chart fails
the render when GMS's Service is named or numbered differently and nothing here says so.
*/}}
{{- define "datahub-ai-service.gmsUrl" -}}
{{- if .Values.gmsUrl -}}
{{- .Values.gmsUrl | trimSuffix "/" -}}
{{- else -}}
{{- $gms := (.Values.global.datahub).gms | default dict -}}
{{- $host := $gms.host -}}
{{- if not $host -}}
{{- if contains "datahub-gms" .Release.Name -}}
{{- $host = .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $host = printf "%s-datahub-gms" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- $basePath := "" -}}
{{- $bp := .Values.global.basePath | default dict -}}
{{- if and $bp.enabled $bp.gms (ne $bp.gms "/") -}}
{{- $basePath = $bp.gms | trimSuffix "/" -}}
{{- end -}}
{{- printf "%s://%s:%v%s" ($gms.protocol | default "http") $host ($gms.port | default "8080") $basePath -}}
{{- end -}}
{{- end -}}

{{/*
Peers whose X-Forwarded-Host is believed: trustedProxies, else the frontend's headless Service, named
as datahub-frontend names it without fullnameOverride or nameOverride. Its pod addresses are what
proxied connections arrive from; the frontend's ClusterIP Service would not match.
*/}}
{{- define "datahub-ai-service.trustedProxies" -}}
{{- if .Values.trustedProxies -}}
{{- join "," .Values.trustedProxies -}}
{{- else -}}
{{- $name := printf "%s-datahub-frontend" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- if contains "datahub-frontend" .Release.Name -}}
{{- $name = .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- /* Same rule as datahub-frontend.headlessServiceName; the datahub chart checks they agree. */ -}}
{{- $h := printf "%s-headless" ($name | trunc 54 | trimSuffix "-") -}}
{{- /* A 63-character name that already ends in -headless would map to itself. */ -}}
{{- if eq $h $name -}}
{{- $h = printf "%s-headless" ($name | trunc 53 | trimSuffix "-") -}}
{{- end -}}
{{- $h -}}
{{- end -}}
{{- end -}}

{{/*
ConfigMap the datahub chart renders with the frontend's public hostnames.
*/}}
{{- define "datahub-ai-service.hostsConfigMapName" -}}
{{- printf "%s-datahub-ai-service-hosts" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "datahub-ai-service.hpa.apiVersion" -}}
{{- if .Capabilities.APIVersions.Has "autoscaling/v2" -}}
autoscaling/v2
{{- else -}}
autoscaling/v2beta2
{{- end -}}
{{- end -}}

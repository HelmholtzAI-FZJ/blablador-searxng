{{- define "blablador-searxng.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "blablador-searxng.fullname" -}}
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

{{- define "blablador-searxng.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "blablador-searxng.labels" -}}
helm.sh/chart: {{ include "blablador-searxng.chart" . }}
app: {{ include "blablador-searxng.fullname" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "blablador-searxng.selectorLabels" -}}
app: {{ include "blablador-searxng.fullname" . }}
{{- end -}}

{{- define "blablador-searxng.image" -}}
{{- if .digest -}}
{{- printf "%s@%s" .repository .digest -}}
{{- else -}}
{{- $tag := required "Set an immutable release image.tag or image.digest" .tag -}}
{{- if eq $tag "latest" -}}{{- fail "The latest image tag is forbidden; provide a release tag or digest" -}}{{- end -}}
{{- printf "%s:%s" .repository $tag -}}
{{- end -}}
{{- end -}}

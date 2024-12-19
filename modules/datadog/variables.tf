variable "helm_chart_name" {
  type        = string
  default     = "datadog"
  description = "Datadog Helm chart name."
}

variable "helm_chart_release_name" {
  type        = string
  default     = "datadog"
  description = "Datadog Helm chart release name."
}

variable "helm_chart_repo" {
  type        = string
  default     = "https://helm.datadoghq.com"
  description = "Datadog Helm repository name."
}

variable "create_namespace" {
  type        = bool
  default     = true
  description = "Whether to create Kubernetes namespace with name defined by `namespace`."
}

variable "namespace" {
  type        = string
  default     = "datadog"
  description = "Datadog Helm chart namespace which the service will be created."
}

variable "helm_version" {
  type        = string
  default     = "3.53.3"
  description = "Datadog helm chart version name"
}

variable "datadog_api_key" {
  type        = string
  default     = ""
  description = "Provide the datadog API key to be used with datadog agent pods, default empty string"
}

variable "datadog_app_key" {
  type        = string
  default     = ""
  description = "Provide the datadog APP key to be used with datadog agent pods, default empty string"
}

variable "enable_dd_cluster_agent" {
  type        = string
  default     = "true"
  description = "Flag to enable Datadog Cluster Agent, default true"
}

variable "enable_metrics_provider" {
  type        = string
  default     = "true"
  description = "Flag to enable metrics server provider, default false"
}

variable "datadog_agent_site" {
  type        = string
  default     = "us5.datadoghq.com"
  description = "The datadog endpoint to send metrics to, default datadoghq.com"
}

variable "values" {
  type        = list(any)
  default     = null
  description = "(Optional) List of values in raw yaml to pass to helm. Values will be merged, in order, as Helm does with multiple -f options."
}

variable "settings" {
  type        = map(any)
  default     = {}
  description = "Additional settings which will be passed to the Helm chart values, see https://github.com/DataDog/helm-charts/blob/master/charts/datadog/values.yaml for possible values"
}

variable "sensitive_settings" {
  type        = map(any)
  default     = {}
  description = "Additional sensitive settings which will be passed to the Helm chart values, see https://github.com/DataDog/helm-charts/blob/master/charts/datadog/values.yaml for possible values"
}

variable "versions" {
  type        = string
  default     = "3.53.3"
  description = "datadog version"
}

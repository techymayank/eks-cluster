

resource "helm_release" "datadog_agent" {
  name       = var.helm_chart_name
  repository = var.helm_chart_repo
  chart      = var.helm_chart_release_name
  namespace        = var.namespace
  create_namespace = var.create_namespace
  version    =  var.versions
  set_sensitive {
    name  = "datadog.apiKey"
    value = var.datadog_api_key
  }

  set_sensitive {
    name  = "datadog.appKey"
    value = var.datadog_app_key
  }

  set {
    name  = "clusterAgent.enabled"
    value = var.enable_dd_cluster_agent
  }

  set {
    name  = "clusterAgent.metricsProvider.enabled"
    value = var.enable_metrics_provider
  }

  set {
    name  = "datadog.site"
    value = var.datadog_agent_site
  }

  values = [templatefile("${path.module}/values.yaml",{})]

  dynamic "set_sensitive" {
    for_each = var.sensitive_settings
    content {
      name  = set.key
      value = set.value
    }
  }
  dynamic "set" {
    for_each = var.settings
    content {
      name  = set.key
      value = set.value
    }
  }

}


resource "kubernetes_namespace" "playground" {
  metadata {
    name = var.namespace
    labels = {
      managed-by = "terraform"
      project    = "devops-playground"
    }
  }
}

resource "kubernetes_config_map" "cluster_info" {
  metadata {
    name      = "cluster-info"
    namespace = kubernetes_namespace.playground.metadata[0].name
  }

  data = {
    harbor_url    = var.harbor_url
    managed_by    = "terraform"
    environment   = "dev"
  }
}

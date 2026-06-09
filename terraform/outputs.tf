output "namespace" {
  description = "Created namespace"
  value       = kubernetes_namespace.playground.metadata[0].name
}

output "harbor_url" {
  description = "Harbor registry URL"
  value       = var.harbor_url
}

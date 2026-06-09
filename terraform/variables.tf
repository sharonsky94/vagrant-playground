variable "namespace" {
  description = "Kubernetes namespace for devops playground"
  type        = string
  default     = "devops-playground"
}

variable "harbor_url" {
  description = "Harbor registry URL"
  type        = string
  default     = "http://harbor.devops.local"
}

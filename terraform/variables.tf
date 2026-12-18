variable "kubeconfig_path" {
  description = "Path to the kubeconfig used to connect to the local cluster."
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Kubernetes context to manage."
  type        = string
  default     = "docker-desktop"
}

variable "namespace" {
  description = "Namespace in which to deploy the API."
  type        = string
  default     = "default"
}

variable "image" {
  description = "Container image available to the Kubernetes nodes."
  type        = string
  default     = "todo-api:local"
}

variable "replicas" {
  description = "Number of API replicas."
  type        = number
  default     = 1
}

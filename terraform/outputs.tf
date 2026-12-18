output "deployment_name" {
  description = "Name of the Kubernetes Deployment."
  value       = kubernetes_deployment_v1.todo_api.metadata[0].name
}

output "service_name" {
  description = "Name of the Kubernetes Service."
  value       = kubernetes_service_v1.todo_api.metadata[0].name
}

output "service_port" {
  description = "ClusterIP port exposed by the API Service."
  value       = kubernetes_service_v1.todo_api.spec[0].port[0].port
}

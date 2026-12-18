resource "kubernetes_deployment_v1" "todo_api" {
  metadata {
    name      = "todo-api"
    namespace = var.namespace
    labels = {
      app = "todo-api"
    }
  }

  wait_for_rollout = false

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = "todo-api"
      }
    }

    template {
      metadata {
        labels = {
          app = "todo-api"
        }
      }

      spec {
        automount_service_account_token = false
        enable_service_links            = false

        container {
          name              = "api"
          image             = var.image
          image_pull_policy = "IfNotPresent"

          port {
            name           = "http"
            container_port = 8000
          }

          liveness_probe {
            http_get {
              path = "/health/live"
              port = "http"
            }

            initial_delay_seconds = 5
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/health/ready"
              port = "http"
            }

            initial_delay_seconds = 3
            period_seconds        = 5
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "64Mi"
            }

            limits = {
              cpu    = "500m"
              memory = "256Mi"
            }
          }

          security_context {
            allow_privilege_escalation = false
            read_only_root_filesystem  = true
            run_as_non_root            = true
            run_as_user                = 100

            capabilities {
              drop = ["ALL"]
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "todo_api" {
  metadata {
    name      = "todo-api"
    namespace = var.namespace
  }

  wait_for_load_balancer = false

  spec {
    type = "ClusterIP"

    selector = {
      app = "todo-api"
    }

    port {
      name        = "http"
      port        = 80
      target_port = "http"
    }
  }
}

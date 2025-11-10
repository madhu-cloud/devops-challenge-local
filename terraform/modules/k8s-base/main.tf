terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.31"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
  }
}

provider "kubernetes" {
  config_path = var.kubeconfig_path
}

provider "helm" {
  kubernetes {
    config_path = var.kubeconfig_path
  }
}

# Namespaces
resource "kubernetes_namespace" "staging" {
  metadata { name = "staging" }
}

resource "kubernetes_namespace" "production" {
  metadata { name = "production" }
}

# NGINX Ingress Controller via Helm
# resource "helm_release" "ingress_nginx" {
#   name       = "ingress-nginx"
#   repository = "https://kubernetes.github.io/ingress-nginx"
#   chart      = "ingress-nginx"
#   namespace  = "kube-system"
#   version    = "4.11.2"

#   values = [
#     yamlencode({
#       controller = {
#         admissionWebhooks = { enabled = true }
#         metrics = { enabled = true }
#       }
#     })
#   ]
# }

# Optional: service account for Jenkins (cluster-admin for demo; tighten in real use)
resource "kubernetes_service_account" "jenkins" {
  metadata {
    name      = "jenkins"
    namespace = "kube-system"
  }
}

resource "kubernetes_cluster_role_binding" "jenkins_admin" {
  metadata { name = "jenkins-admin-binding" }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.jenkins.metadata[0].name
    namespace = "kube-system"
  }
}

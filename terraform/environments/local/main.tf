terraform {
  required_version = ">= 1.6.0"
}

module "k8s_base" {
  source          = "../../modules/k8s-base"
  kubeconfig_path = var.kubeconfig_path
}

aws_region                = "us-east-1"
project_name              = "micro"
environment               = "stg"
vpc_cidr                  = "10.1.0.0/16"
azs                       = ["us-east-1a", "us-east-1b"]
cluster_version           = "1.36"
node_group_desired_size   = 2
node_group_min_size       = 1
node_group_max_size       = 4
node_group_instance_types = ["c7i-flex.large"]
tags = {
  Project   = "terraform-micro"
  ManagedBy = "terraform"
}
karpenter_tags = {
  Project   = "terraform-micro"
  ManagedBy = "karpeneter"
}
eks_module_version   = "21.24.1"
argocd_namespace     = "argocd"
argocd_chart_version = "10.6.4"
argocd_repository    = "https://argoproj.github.io/argo-helm"
argocd_chart_name    = "argo-cd"
argocd_deploy_name   = "argocd"
k8s_git_repository   = "https://github.com/argoproj/argo-cd.git"
namespaces_git_path  = "namespaces"
#

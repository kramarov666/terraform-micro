data "terraform_remote_state" "eks" {
  backend = "s3"

  config = {
    bucket = "prod-tfstate-bucket-326130805573-us-east-1"
    key    = "terraform-micro/prod/eks/terraform.tfstate"
    region = var.aws_region
  }
}

locals {
  default_tags = merge(var.tags, {
    Environment = var.environment
  })

  karpenter_tags = merge(data.terraform_remote_state.eks.outputs.karpenter_tags, {
    Environment = var.environment
    Name        = "${var.environment}-karpenter"
  })

  application_template_variables = {
    cluster_name                   = data.terraform_remote_state.eks.outputs.eks_cluster_name
    cluster_endpoint               = data.terraform_remote_state.eks.outputs.eks_cluster_endpoint
    karpenter_controller_role      = data.terraform_remote_state.eks.outputs.karpenter_controller_role_arn
    ebs_kms_key_id                 = data.terraform_remote_state.eks.outputs.kms_ebs_key_id
    vault_kms_key_arn              = data.terraform_remote_state.eks.outputs.vault_unseal_kms_key_arn
    vault_unseal_role_arn          = data.terraform_remote_state.eks.outputs.vault_unseal_role_arn
    aws_region                     = var.aws_region
    karpenter_node_role_name       = data.terraform_remote_state.eks.outputs.karpenter_node_role_name
    alb_role_arn                   = data.terraform_remote_state.eks.outputs.alb_role_arn
    ebs_driver_role_arn            = data.terraform_remote_state.eks.outputs.ebs_driver_role_arn
    vault_backup_recovery_role_arn = data.terraform_remote_state.eks.outputs.vault_backup_recovery_role_arn
    tags                           = data.terraform_remote_state.eks.outputs.default_tags
    karpenter_tags                 = local.karpenter_tags
  }

  templated_apps = [
    templatefile("${path.module}/manifests/argocd/administrative.yaml.tftpl", local.application_template_variables),
    templatefile("${path.module}/manifests/argocd/aws-load-balancer-service-account.yaml.tftpl", local.application_template_variables),
    templatefile("${path.module}/manifests/argocd/aws-load-balancer-controller.yaml.tftpl", local.application_template_variables),
    templatefile("${path.module}/manifests/argocd/vault.yaml.tftpl", local.application_template_variables),
    templatefile("${path.module}/manifests/argocd/karpenter/karpenter.yaml.tftpl", local.application_template_variables),
  ]

  static_apps = [
    file("${path.module}/manifests/argocd/namespaces.yaml"),
    file("${path.module}/manifests/argocd/miracle6.yaml"),
    file("${path.module}/manifests/argocd/abcd.yaml"),
    file("${path.module}/manifests/argocd/consul.yaml"),
    file("${path.module}/manifests/argocd/external-secrets.yaml"),
    file("${path.module}/manifests/argocd/prometheus-kafka-exporter.yaml"),
    file("${path.module}/manifests/argocd/kube-prometheus-stack.yaml"),
    file("${path.module}/manifests/argocd/grafana.yaml"),
    file("${path.module}/manifests/argocd/strimzi-kafka-operator.yaml"),
    file("${path.module}/manifests/argocd/elastic-operator.yaml"),
    file("${path.module}/manifests/argocd/fluent-operator.yaml"),
    file("${path.module}/manifests/argocd/karpenter/karpenter-crd.yaml"),
  ]

  apps_manifest = join("\n---\n", concat(local.templated_apps, local.static_apps))
}

provider "helm" {
  kubernetes = {
    host                   = data.terraform_remote_state.eks.outputs.eks_cluster_endpoint
    cluster_ca_certificate = base64decode(data.terraform_remote_state.eks.outputs.eks_cluster_certificate_authority_data)

    exec = {
      api_version = "client.authentication.k8s.io/v1"
      command     = "aws"
      args = [
        "eks",
        "get-token",
        "--cluster-name",
        data.terraform_remote_state.eks.outputs.eks_cluster_name
      ]
    }
  }
}

resource "helm_release" "argocd" {
  name             = var.argocd_deploy_name
  repository       = var.argocd_repository
  chart            = var.argocd_chart_name
  namespace        = var.argocd_namespace
  create_namespace = true
  version          = var.argocd_chart_version
  upgrade_install  = true

  values = [
    file("${path.module}/value-files/argocd/values.yaml")
  ]
}

resource "null_resource" "kubernetes_manifest" {
  depends_on = [
    helm_release.argocd
  ]

  triggers = {
    cluster_name = data.terraform_remote_state.eks.outputs.eks_cluster_name

    manifest_hash    = sha256(local.apps_manifest)
    repo_secret_hash = sha256(var.k8s_git_repository_ssh_private_key)
  }

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]

    working_dir = "${path.module}/manifests/argocd"

    command = <<-EOT
      set -e

      aws eks update-kubeconfig \
        --name '${data.terraform_remote_state.eks.outputs.eks_cluster_name}' \
        --region '${var.aws_region}'

      kubectl apply -f repo-secret.yaml

      printf '%s' '${replace(local.apps_manifest, "'", "'\\''")}' | kubectl apply -f -

    EOT
  }
}
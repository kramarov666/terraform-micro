output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_certificate_authority_data" {
  description = "EKS cluster certificate authority data"
  value       = module.eks.cluster_certificate_authority_data
}

output "eks_cluster_security_group_id" {
  description = "EKS cluster security group ID"
  value       = module.eks.cluster_security_group_id
}

output "alb_role_arn" {
  description = "ARN of the ALB Ingress Controller IAM role"
  value       = aws_iam_role.aws_load_balancer_controller.arn
}

output "ebs_driver_role_arn" {
  description = "ARN of the EBS CSI Driver IAM role"
  value       = aws_iam_role.aws_ebs_csi_driver_role.arn
}

output "kms_ebs_key_arn" {
  description = "ARN of the KMS key for EBS volume encryption"
  value       = module.kms.ebs_key_arn
}

output "kms_ebs_key_id" {
  description = "ID of the KMS key for EBS volume encryption"
  value       = module.kms.ebs_key_id
}

output "vault_unseal_kms_key_arn" {
  description = "ARN of the KMS key used by Vault for auto-unseal"
  value       = var.vault_unseal_kms_key_arn
}

output "vault_unseal_role_arn" {
  description = "ARN of the IAM role assumed by the Vault server service account"
  value       = module.vault.unseal_role_arn
}

output "vault_backup_recovery_role_arn" {
  description = "ARN of the IAM role assumed by the Vault backup recovery service account"
  value       = module.vault.backup_recovery_role_arn
}

output "karpenter_controller_role_arn" {
  description = "IAM role ARN assumed by the Karpenter controller through IRSA"
  value       = aws_iam_role.karpenter_controller.arn
}

output "karpenter_node_role_name" {
  description = "IAM role name for EC2 instances provisioned by Karpenter"
  value       = aws_iam_role.karpenter_node.name
}

output "default_tags" {
  description = "Standard tags applied to EKS infrastructure resources"
  value       = local.default_tags
}

output "karpenter_tags" {
  description = "Tags applied to EC2 instances provisioned by Karpenter"
  value       = var.karpenter_tags
}

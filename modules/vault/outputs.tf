output "unseal_role_arn" {
  description = "ARN of the IAM role assumed by the Vault server service account"
  value       = aws_iam_role.unseal.arn
}

output "backup_recovery_role_arn" {
  description = "ARN of the IAM role assumed by the Vault backup recovery service account"
  value       = aws_iam_role.backup_recovery.arn
}

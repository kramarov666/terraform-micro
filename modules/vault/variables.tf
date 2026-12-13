variable "name_prefix" {
  description = "Prefix used for Vault IAM role and policy names"
  type        = string
}

variable "oidc_provider_arn" {
  description = "EKS OIDC provider ARN used by Vault service accounts"
  type        = string
}

variable "cluster_oidc_issuer_url" {
  description = "EKS cluster OIDC issuer URL"
  type        = string
}

variable "vault_unseal_kms_key_arn" {
  description = "ARN of the KMS key used by Vault for auto-unseal"
  type        = string
}

variable "vault_backup_s3_bucket" {
  description = "S3 bucket name used for Vault backups"
  type        = string
}

variable "tags" {
  description = "Tags applied to Vault IAM resources"
  type        = map(string)
  default     = {}
}

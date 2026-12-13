module "vault" {
  source = "../../modules/vault"

  name_prefix              = local.name_prefix
  oidc_provider_arn        = module.eks.oidc_provider_arn
  cluster_oidc_issuer_url  = module.eks.cluster_oidc_issuer_url
  vault_unseal_kms_key_arn = var.vault_unseal_kms_key_arn
  vault_backup_s3_bucket   = var.vault_backup_s3_bucket
  tags                     = var.tags
}

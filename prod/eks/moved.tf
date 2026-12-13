moved {
  from = aws_kms_key.ebs
  to   = module.kms.aws_kms_key.ebs
}

moved {
  from = aws_kms_alias.ebs
  to   = module.kms.aws_kms_alias.ebs
}

moved {
  from = aws_kms_key_policy.ebs
  to   = module.kms.aws_kms_key_policy.ebs
}

moved {
  from = aws_iam_role.vault_unseal
  to   = module.vault.aws_iam_role.unseal
}

moved {
  from = aws_iam_policy.vault_unseal
  to   = module.vault.aws_iam_policy.unseal
}

moved {
  from = aws_iam_role_policy_attachment.vault_unseal
  to   = module.vault.aws_iam_role_policy_attachment.unseal
}

moved {
  from = aws_iam_role.vault_backup_recovery
  to   = module.vault.aws_iam_role.backup_recovery
}

moved {
  from = aws_iam_policy.vault_backup_recovery
  to   = module.vault.aws_iam_policy.backup_recovery
}

moved {
  from = aws_iam_role_policy_attachment.vault_backup_recovery
  to   = module.vault.aws_iam_role_policy_attachment.backup_recovery
}

module "kms" {
  source = "../../modules/kms"

  project_name            = var.project_name
  environment             = var.environment
  ebs_csi_driver_role_arn = aws_iam_role.aws_ebs_csi_driver_role.arn
  tags                    = local.default_tags
}

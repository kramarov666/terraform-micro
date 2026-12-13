variable "project_name" {
  description = "Project name used to prefix the KMS key and alias"
  type        = string
}

variable "environment" {
  description = "Environment name used to prefix the KMS key and alias"
  type        = string
}

variable "ebs_csi_driver_role_arn" {
  description = "ARN of the EBS CSI driver IAM role allowed to use the key"
  type        = string
}

variable "tags" {
  description = "Tags applied to the KMS key"
  type        = map(string)
  default     = {}
}

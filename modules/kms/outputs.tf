output "ebs_key_arn" {
  description = "ARN of the EBS encryption key"
  value       = aws_kms_key.ebs.arn
}

output "ebs_key_id" {
  description = "ID of the EBS encryption key"
  value       = aws_kms_key.ebs.key_id
}

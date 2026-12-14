# Terraform Micro

This project provisions an AWS VPC and an EKS cluster using:

- a custom VPC module under `modules/vpc`
- the public Terraform AWS EKS module from the registry
- an S3 backend for Terraform state

## Prerequisites

- Terraform >= 1.15.0
- AWS CLI configured with an account and region
- IAM permissions to create VPC, EKS, IAM roles, and S3/DynamoDB state resources

## S3 backend setup

Create an S3 bucket and DynamoDB lock table first:

```bash
aws s3 mb s3://my-terraform-state-bucket --region us-east-1
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region us-east-1
```

Then copy the backend example and update the values:

```bash
cp backend.hcl.example backend.hcl
```

Edit `backend.hcl` with your bucket name, key, region, and DynamoDB table.

## Environments

Terraform roots are grouped by environment and component:

- `prod/eks/` uses `terraform-micro/prod/eks/terraform.tfstate`.
- `prod/argocd/` uses `terraform-micro/prod/argocd/terraform.tfstate`.
- `stg/eks/` uses `terraform-micro/stg/eks/terraform.tfstate`.
- `stg/argocd/` uses `terraform-micro/stg/argocd/terraform.tfstate`.

The roots share reusable modules under `modules/`.

## GitHub Actions deployment

Run the `terraform` workflow manually and choose `stg` or `prod`. Production
plan jobs use the protected `preprod` GitHub Environment; staging uses `stg`
and does not pass through `preprod`. Configure `stg` without required reviewers
if staging should proceed without approval.

Configure `TF_ROLE_ARN_READONLY`, `TF_ROLE_ARN_ADMIN`, and `AWS_DEFAULT_REGION`
as GitHub Actions variables. The EKS plan also requires
`VAULT_UNSEAL_KMS_KEY_ARN` and `VAULT_BACKUP_S3_BUCKET`; Argo CD requires the
`K8S_REPO_SSH_KEY` secret. Make these available to the matching plan/apply
environments.

Initialize and plan production with:

```bash
terraform -chdir=prod/eks init
terraform -chdir=prod/eks plan -var="cicd_admin_role_arn=<role-arn>"
```

For staging, provide the staging Vault unseal key and backup bucket as well:

```bash
terraform -chdir=stg/eks init
terraform -chdir=stg/eks plan \
  -var="cicd_admin_role_arn=<role-arn>" \
  -var="vault_unseal_kms_key_arn=<staging-key-arn>" \
  -var="vault_backup_s3_bucket=<staging-backup-bucket>"
```

Initialize and plan the Argo CD roots after their EKS roots are applied. Both
require `k8s_git_repository_ssh_private_key`; the staging root reads outputs
from the staging EKS state.

## Karpenter

The Argo CD configuration deploys the Karpenter Helm chart at version `1.15.0`.
The EKS Terraform configuration provides the controller's IRSA role, the EC2
node role, and subnet and security-group discovery tags.

Karpenter does not launch nodes until a `NodePool` and matching `EC2NodeClass`
are applied to the cluster. Configure those resources in the Kubernetes Git
repository monitored by Argo CD, and set the `EC2NodeClass.spec.role` to the
Terraform output `karpenter_node_role_name`.

## Destroy

```bash
terraform destroy
```

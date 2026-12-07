# Terraform AWS S3 Backend Bootstrap

This guide creates an S3 bucket, then configures this Terraform project to store its state in that bucket.

It uses two stages:

1. **Create the bucket:** initialize and apply the configuration with local state. The bucket must exist before Terraform can use it as a backend.
2. **Move state to S3:** add the S3 backend configuration and migrate this project's local state to the bucket.

For a new project, this guide uses S3 native state locking (`use_lockfile = true`). A DynamoDB table is not required.

> This makes the bucket project depend on the bucket for its own state. Keep a secure local state backup. For a more resilient setup, keep a separate bootstrap project on local state and use the S3 bucket only for other projects' state.

---

## 1. What are we building?

Terraform normally stores its state in a local file named `terraform.tfstate`. A remote backend stores that state in S3 so authorized team members and machines can share it.

The S3 backend provides:

- **State storage:** an S3 object such as `project/terraform.tfstate`.
- **Versioning:** lets you recover an earlier version of the state object.
- **Encryption:** encrypts state at rest in S3.
- **State locking:** Terraform creates a temporary `.tflock` object in S3 when `use_lockfile = true` is enabled.

The lock prevents two Terraform operations from changing the same state at the same time.

> Terraform state can contain sensitive values. Keep the bucket private, restrict IAM access, and never commit state files to Git.

## 2. Prerequisites

Install and check:

- Terraform CLI version 1.10.0 or newer (for S3 native lock files).
- AWS CLI.
- An AWS account.
- AWS credentials configured for the CLI with permissions to create and manage S3 buckets.

Check installations:

```bash
terraform version
aws --version
```

Check AWS authentication:

```bash
aws sts get-caller-identity
```

This should return the AWS account and identity Terraform will use. If it fails, configure credentials before continuing, for example:

```bash
aws configure
```

Do not put AWS access keys directly into Terraform files.

## 3. Stage 1 — Create the state bucket (bootstrap project)

The bucket must exist before another Terraform project can use it as a backend. Therefore, create it first using a small Terraform project with the default local backend.

### 3.1 Create a directory

In WSL/Linux:

```bash
mkdir -p ~/terraform-learning/bootstrap
cd ~/terraform-learning/bootstrap
```

### 3.2 Create `main.tf`

```hcl
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

# S3 bucket that will store the state of other Terraform projects.
resource "aws_s3_bucket" "terraform_state" {
  # S3 bucket names must be globally unique across AWS.
  # Replace this with your own unique, lowercase bucket name.
  bucket = "replace-with-your-globally-unique-bucket-name"

  # Protect the backend bucket from accidental Terraform deletion.
  lifecycle {
    prevent_destroy = true
  }
}

# Keep previous versions of the state object so it can be recovered.
resource "aws_s3_bucket_versioning" "terraform_state_versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt objects stored in the bucket using S3-managed keys (SSE-S3).
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state_encryption" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Prevent public access to the state bucket.
resource "aws_s3_bucket_public_access_block" "terraform_state_public_access" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "terraform_state_bucket_name" {
  value = aws_s3_bucket.terraform_state.bucket
}
```

Replace the bucket placeholder with a globally unique name, for example:

```hcl
bucket = "annu-terraform-state-airbnb-2026-unique123"
```

S3 bucket names are globally unique, lowercase, and cannot contain underscores.

### 3.3 Initialize and validate

Run these commands from the `bootstrap` directory:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
```

Read the plan. It should show the S3 bucket and its versioning, encryption, and public-access-block configuration.

### 3.4 Create the bucket

If the plan is correct:

```bash
terraform apply
```

Review the proposed changes and type `yes` when Terraform asks for confirmation.

Terraform creates the bucket. The bootstrap project's own state is still local, normally in:

```text
~/terraform-learning/bootstrap/terraform.tfstate
```

**Back up this local state file securely.** It is needed to manage the bootstrap resources later. Do not delete it or commit it to Git.

## 4. Stage 2 — Move this project's state to S3

After the bucket has been created successfully, add the following block inside the existing `terraform {}` block in `main.tf`. Use the bucket name created in stage 1:

### 4.1 Add the backend configuration

```hcl
backend "s3" {
  bucket       = "annu-terraform-state-tutorial"
  key          = "terraform-state/terraform.tfstate"
  region       = "eu-north-1"
  encrypt      = true
  use_lockfile = true
}
```

Backend settings:

| Setting | Meaning |
|---|---|
| `bucket` | Existing S3 bucket that stores the state |
| `key` | Object path for this project's state |
| `region` | Region where the bucket exists |
| `encrypt` | Requests encryption for the state object |
| `use_lockfile` | Enables S3-native state locking |

The `key` is the S3 object path for this project's state. Use a different key for every Terraform project.

### 4.2 Migrate the local state

Back up the local state securely before migrating it. From this project's directory, run:

```bash
cp terraform.tfstate ~/terraform-state-bootstrap.tfstate.backup
terraform init -migrate-state
```

Confirm Terraform's prompt to copy the existing state to S3. If this project has no local state to migrate, use `terraform init` instead. When migration completes, the state is stored at `s3://annu-terraform-state-tutorial/terraform-state/terraform.tfstate`.

### 4.3 Validate

```bash
terraform fmt
terraform validate
terraform plan
```

At this point, this project uses the remote S3 backend. Terraform will use the remote state for subsequent plans and applies.

## 5. How the files and state are arranged

The configuration and Terraform working files remain in the project directory:

```text
project-directory/
├── main.tf
├── .terraform/
└── .terraform.lock.hcl
```

After migration, this project's state is stored remotely in S3:

```text
S3 bucket: annu-terraform-state-tutorial
└── terraform-state/
    ├── terraform.tfstate
    └── terraform.tfstate.tflock  # Temporary lock object while locked
```

The `.tflock` object is temporary; Terraform removes it after the operation releases the lock.

## 6. Why this guide does not create a DynamoDB table

Older S3 backend configurations commonly used a DynamoDB table for state locking:

```hcl
backend "s3" {
  bucket         = "your-state-bucket"
  key            = "airbnb/terraform.tfstate"
  region         = "eu-north-1"
  dynamodb_table = "terraform-state-locking"
}
```

Terraform's S3 backend now supports native S3 lock files:

```hcl
use_lockfile = true
```

For a new setup, use S3 native locking. DynamoDB-based locking is deprecated by Terraform, although existing configurations can continue to use it during migration.

## 7. Useful commands

Run these from the relevant Terraform project directory:

```bash
terraform init       # Initialize providers and backend
terraform fmt        # Format Terraform files
terraform validate   # Check configuration syntax and consistency
terraform plan       # Preview infrastructure changes
terraform apply      # Apply approved changes
terraform state list # List resources tracked in the current state
```

Check the current AWS identity:

```bash
aws sts get-caller-identity
```

## 8. Security and operational notes

- Keep the S3 bucket private and all four public-access-block settings enabled.
- Keep bucket versioning enabled.
- Use encryption at rest.
- Restrict access to the state bucket and state objects using IAM policies. Only authorized Terraform operators should have access.
- The identity running Terraform needs appropriate S3 permissions for the bucket and state objects, including permissions to read/write the state and manage the lock object. It also needs permissions for the AWS resources being managed.
- Do not commit `terraform.tfstate`, `terraform.tfstate.*`, `.terraform/`, or secret files to Git.
- Consider enabling CloudTrail data events or other audit logging for sensitive state buckets.
- Keep a secure backup of the local state from before migration. It is the recovery copy if the backend bucket becomes unavailable.
- Since this project stores its state in the bucket it manages, deleting that bucket also makes this project's remote state unavailable. Avoid deleting the bucket manually.
- Consider adding a `prevent_destroy` lifecycle rule to guard against accidental bucket deletion through Terraform; it is not a substitute for backups or IAM controls.

## 9. Troubleshooting

### `BucketAlreadyExists` or bucket name is unavailable

S3 bucket names are globally unique. Change the bucket name in the bootstrap configuration and run `terraform plan` again.

### `AccessDenied`

Check the AWS identity:

```bash
aws sts get-caller-identity
```

Then check that the identity has the necessary permissions for S3 and the resources being created.

### Backend initialization fails

Check that:

- The bucket was successfully created in stage 1.
- The bucket name in the backend block matches exactly.
- The backend region matches the bucket's region.
- The AWS CLI identity has access to the bucket and its objects.
- Your Terraform version supports `use_lockfile`.

### The bootstrap bucket was deleted

Terraform cannot initialize the S3 backend while its bucket is missing. To
recreate it, use the pre-migration local state backup and temporarily switch
this project back to the local backend:

```bash
cp ~/terraform-state-bootstrap.tfstate.backup terraform.tfstate
# Remove the backend "s3" block from main.tf before running init.
terraform init -reconfigure
terraform plan
terraform apply
```

Review the plan before applying. After the bucket is recreated, add the S3
backend block again and run `terraform init -migrate-state` to move the local
state back to S3. Keep the backup secure and do not overwrite it during recovery.

### Terraform reports that the backend configuration changed

Run:

```bash
terraform init -reconfigure
```

only when you intend to point the project at the configured backend without migrating existing local state. If you need to move existing state, back it up and use `terraform init -migrate-state` instead.

---

## Quick recap

1. Configure AWS CLI credentials and verify them with `aws sts get-caller-identity`.
2. Initialize the project without an S3 backend and apply to create the bucket.
3. Add the S3 backend block using the created bucket name.
4. Back up the local state and run `terraform init -migrate-state`.
5. Run `terraform validate` and `terraform plan`.

**The key idea:** create the bucket first with local state; only then can Terraform migrate that state to S3.

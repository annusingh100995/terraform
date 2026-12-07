
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # store the state in s3. Comment this while creating the bucket, once the crearte uncomment this and run tf init
  backend "s3" {
    bucket       = "annu-terraform-state-tutorial"
    key          = "terraform-state/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}


# AWS provider configuration
provider "aws" {
  region = "eu-north-1"
}

# 1. Create the S3 bucket for Terraform state
resource "aws_s3_bucket" "terraform_state" {
  bucket = "annu-terraform-state-tutorial"
}

# 2. Enable bucket versioning
resource "aws_s3_bucket_versioning" "terraform_bucket_versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 3. Enable server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state_crypto" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. Block public access to the state bucket
resource "aws_s3_bucket_public_access_block" "terraform_state_public_access" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "terraform_state_bucket" {
  value = aws_s3_bucket.terraform_state.bucket
}

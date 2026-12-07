
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

# Create S3 bucket
resource "aws_s3_bucket" "medallion" {
  bucket = "ecom-aws-medallion-etl-pipeline"
  force_destroy = true

  tags = {
    Name        = "Medallion ETL Pipeline"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}

locals {
  s3_folders = [
    "raw/orders/load_date=2026-03-20/",
    "raw/orders/load_date=2026-03-21/",
    "raw/products/load_date=2026-03-20/",
    "bronze/orders/",
    "bronze/products/",
    "silver/orders_curated/",
    "silver/rejected_orders/",
    "gold/daily_product_sales/",
    "gold/category_sales/"
  ]
}

resource "aws_s3_object" "folders" {
  for_each = toset(local.s3_folders)

  bucket  = aws_s3_bucket.medallion.id
  key     = each.value
  content = ""
}

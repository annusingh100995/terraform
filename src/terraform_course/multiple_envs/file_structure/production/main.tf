terraform {
    backend "s3" {
        bucket          = "annu-terraform-state-tutorial"
        key             = "07-managing-multiple-environments/production/terraform.tfstate"
        region          = "eu-north-1"
        encrypt      = true
        use_lockfile = true
    }

    required_providers {
        aws = {
            source      = "hashicorp/aws"
            version     = "~>5.0"
        }
    }
}

provider "aws" {
    region = "eu-north-1"
}

variable "db_pass" {
    description = "password for db"
    type        = string
    sensitive   = true
}

locals {
    environment_name = "staging"
}

module "web_app" {
    source = "/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app-module"

    bucket_prefix       = "web-app-data-${local.environment_name}"
    #domain              = "http://${aws_lb.load_balancer.dns_name}"
    app_name            = "web-app"
    environment_name    = local.environment_name
    instance_type       = "t3.micro"
    #create_dns_zone     = true
    db_name             = "${local.environment_name}mydb"
    db_user             = "foo"
    db_pass             = var.db_pass
}
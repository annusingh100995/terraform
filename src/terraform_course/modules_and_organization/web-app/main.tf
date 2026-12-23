terraform {
    backend "s3" {
        bucket          = "annu-terraform-state-tutorial"
        key             = "06-organization-and-modules/web-app/terraform.tfstate"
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

variable "db_pass_1" {
    description = "password for db # 1"
    type        = string
    sensitive   = true
}

variable "db_pass_2" {
    description = "password for db # 2"
    type        = string
    sensitive   = true
}

module "web_app_1" {
    source = "../web-app-module"

    bucket_prefix       = "web-app-1-data"
    #domain              = "http://${aws_lb.load_balancer.dns_name}"
    app_name            = "web-app-1"
    environment_name    = "production"
    instance_type       = "t3.micro"
    #create_dns_zone     = true
    db_name             = "webapp1db"
    db_user             = "foo"
    db_pass             = var.db_pass_1
}

module "web_app_2" {
    source = "../web-app-module"

    bucket_prefix       = "web-app-2-data"
    #domain              = "http://${aws_lb.load_balancer.dns_name}"
    app_name            = "web-app-2"
    environment_name    = "production"
    instance_type       = "t3.micro"
    #create_dns_zone     = true
    db_name            = "webapp2db"
    db_user             = "foo"
    db_pass             = var.db_pass_2
}

terraform {
    backend "s3" {
        bucket          = "annu-terraform-state-tutorial"
        key             = "07-managing-multiple-environments/global/terraform.tfstate"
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

resource = "aws_route53_zone" "primary"{
    name = ""
}
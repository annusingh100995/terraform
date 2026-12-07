## Module
COntainer for bundling reosurse in reuseable fashion

## Types of modules
- Root
- Child - seperate external module referred to from atf file
Modules sources 
local paths
terraform resgistry
github
bitbucket
git repo
https url
s3 buckets

Local patj
module "web-app" {
    source = "../web-app"
}

Terraform registry
module "consul"{
    source = "hashicorp/consul/aws"
    version = "0.1.0"
}

module "example"{
    source = "github.com/hashicorl/example?ref=v1.2.0""
}

module "example"{
    source = "git@github.com:hashicorp/example.git"
}

module "example"{
    source = "git::ssh://username@example.com/storage.git""
}


## Making a good module
group resources into logical grouping
provide defaults
should return outputs to integrate with other systems

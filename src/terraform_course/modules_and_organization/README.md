# Terraform Modules and Organization

A Terraform module is a directory containing Terraform configuration that can
be reused by another Terraform configuration.

This chapter demonstrates two types of modules:

| Example | Directory | Purpose |
| --- | --- | --- |
| Local module | [`web-app-module/`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app-module) | A module created for this project |
| Module consumer | [`web-app/`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app) | Calls the local module twice |
| External module | [`consul/`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/consul) | Downloads a module from GitHub |

## Root and child modules

The configuration in the directory where you run `terraform init` is called the
**root module**.

The modules called by that root module are called **child modules**.

For example, [`web-app/main.tf`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app/main.tf)
is the root module. It calls `web-app-module`, which is a child module:

```hcl
module "web_app_1" {
  source = "../web-app-module"

  bucket_prefix    = "web-app-1-data"
  app_name         = "web-app-1"
  environment_name = "production"
  instance_type    = "t3.micro"
  db_name          = "webapp1db"
  db_user          = "foo"
  db_pass          = var.db_pass_1
}
```

The `source` value tells Terraform where to find the child module. Terraform
reuses the module code when it creates resources.

## Module sources

Terraform modules can come from many locations:

### Local filesystem

Use a relative or absolute path to a module in the local filesystem:

```hcl
module "web_app" {
  source = "../web-app-module"
}
```

Run `terraform init` after changing a local module source.

### Terraform Registry

Use a published module from the Terraform Registry:

```hcl
module "consul" {
  source  = "hashicorp/consul/aws"
  version = "0.1.0"
}
```

The `version` value pins an example to a specific module release.

### GitHub

HTTPS:

```hcl
module "example" {
  source = "github.com/hashicorp/terraform-example-module"
}
```

Git URL:

```hcl
module "example" {
  source = "git::https://github.com/hashicorp/terraform-example-module.git"
}
```

Pinned Git branch, tag, or commit:

```hcl
module "example" {
  source = "git::https://github.com/hashicorp/terraform-example-module.git?ref=v1.2.0"
}
```

SSH:

```hcl
module "example" {
  source = "git@github.com:hashicorp/terraform-example-module.git"
}
```

SSH modules require SSH access and credentials for GitHub.

Other supported sources include Git repositories over HTTPS or SSH, private
repository services, HTTPS URLs, S3 buckets, and published Terraform modules.

## Local web application module

The [`web-app-module/`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app-module)
directory contains reusable infrastructure for:

- EC2 instances
- An application load balancer
- Networking and security groups
- An RDS PostgreSQL database
- S3 storage
- Optional Route 53 DNS records

The module receives configuration through input variables. Its
[`variables.tf`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app-module/variables.tf)
defines values such as `app_name`, `environment_name`, `instance_type`,
`db_name`, `db_user`, and `db_pass`.

Examples of module inputs include:

```hcl
bucket_prefix    = "web-app-1-data"
app_name         = "web-app-1"
environment_name = "production"
instance_type    = "t3.micro"
db_name          = "webapp1db"
db_user          = "foo"
db_pass          = var.db_pass_1
```

After creating infrastructure, a module can expose values through outputs.
The [`web-app/outputs.tf`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app/outputs.tf)
example exposes the load balancer URLs for both module instances:

```hcl
output "web_app_1_url" {
  value = "http://${module.web_app_1.load_balancer_dns_name}"
}
```

## Deploy the local module example

Navigate to the module consumer:

```bash
cd /mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/web-app
terraform init
terraform plan
terraform apply
```

Terraform prompts for the two database passwords defined in
`web-app/main.tf`. Use different database passwords for `db_pass_1` and
`db_pass_2`.

After applying, view the load balancer URLs:

```bash
terraform output
```

Open either returned URL with `http://`.

## External Consul module example

The [`consul/`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/consul)
example downloads an external module through Git:

```hcl
module "consul" {
  source = "git@github.com:hashicorp/terraform-aws-consul.git"
}
```

Deploying this example requires GitHub SSH access and AWS credentials. You can
study its syntax without applying it:

```bash
cd /mnt/d/Learnings/github/terraform_course/src/terraform_course/modules_and_organization/consul
terraform init
terraform plan
```

## Characteristics of a good module

A reusable module should:

- Group logically related resources.
- Accept input variables instead of hard-coding environment-specific values.
- Provide sensible defaults where they do not reduce safety.
- Mark passwords and other sensitive values as `sensitive`.
- Return useful information through outputs.
- Keep resource names and dependencies clear.
- Document required variables and supported providers.
- Avoid coupling the module to one application or environment unnecessarily.

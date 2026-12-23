# Multiple Environments Using Separate Directory Structures

This example creates separate Terraform configurations for each environment.
Each environment has its own directory, backend state key, and infrastructure
configuration.

```text
file_structure/
├── global/       # Infrastructure shared by every environment
├── staging/      # Staging environment
└── production/   # Production environment
```

This is a file-based approach to managing multiple environments. It differs
from Terraform workspaces because the configuration and state for each
environment are kept in separate directories.

## Why separate directories?

Separate directories provide a clear view of which configuration belongs to
each environment. They also isolate state so changes to staging cannot
accidentally modify production.

The trade-off is that each environment must be initialized and applied
separately.

## Global configuration

The [`global`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/file_structure/global)
directory is for infrastructure shared across environments, such as a Route 53
hosted zone or an organization-wide resource.

This directory is not required if you do not own a domain or do not need custom
DNS records.

For a domain you control, initialize and apply the global configuration first:

```bash
cd /mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/file_structure/global
terraform init
terraform plan
terraform apply
```

Do not run the global configuration now if it is unrelated to infrastructure
you need.

## Staging environment

The [`staging`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/file_structure/staging)
directory deploys the staging application.

```bash
cd /mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/file_structure/staging
terraform init
terraform plan
terraform apply
```

Terraform will prompt for `db_pass` because it is a sensitive input variable.

## Production environment

The [`production`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/file_structure/production)
directory deploys the production application.

```bash
cd /mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/file_structure/production
terraform init
terraform plan
terraform apply
```

Review the plan carefully before applying production changes. The production
database and application are separate resources from staging.

## Separate state

Each directory contains its own S3 backend configuration:

- Staging: `07-managing-multiple-environments/staging/terraform.tfstate`
- Production: `07-managing-multiple-environments/production/terraform.tfstate`
- Global: `07-managing-multiple-environments/global/terraform.tfstate`

For this DNS-free example, deploy the staging and production directories only.
The web application module disables DNS by default, so no owned domain or Route
53 hosted zone is required.

After applying, find the load balancer address with:

```bash
terraform output
```

Open the returned load balancer URL using `http://`.

## Deployment order

1. Deploy `global` only when it contains infrastructure you need.
2. Deploy `staging` and test the application.
3. Deploy `production` after staging changes are verified.

Before destroying or changing an environment, use its own directory. This
ensures that Terraform reads and updates the correct state file.
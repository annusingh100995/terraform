
# Terraform Workspaces

This example demonstrates how to use Terraform workspaces to deploy the same
configuration to multiple environments. The active workspace name is available
as `terraform.workspace` and is used in [`main.tf`](/mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/workspaces/main.tf)
to name resources by environment.

## Initialize the configuration

Navigate to this directory and initialize Terraform:

```bash
cd /mnt/d/Learnings/github/terraform_course/src/terraform_course/TO_DO_multiple_envs/workspaces
terraform init
```

Initialization downloads the required providers and configures the S3 backend.
The backend uses this configuration's `eu-north-1` region and AWS credentials
from the current environment.

## List workspaces

List the available workspaces:

```bash
terraform workspace list
```

The output includes `default`, which is Terraform's initial workspace.

## Create a workspace

Create and select a workspace for a new environment:

```bash
terraform workspace new production
```

To create a development or test workspace, use the same command with the
desired name:

```bash
terraform workspace new development
terraform workspace new test
```

## Select a workspace

Switch to an existing workspace before planning or applying:

```bash
terraform workspace select production
```

Confirm the active workspace:

```bash
terraform workspace show
```

## Plan and apply

Always verify the active workspace and review the plan before deployment:

```bash
terraform workspace show
terraform plan -var="db_pass=<database-password>"
terraform apply -var="db_pass=<database-password>"
```

For an interactive prompt instead of placing the password in shell history,
run:

```bash
terraform apply
```

Terraform will prompt for the sensitive `db_pass` variable.

## State and isolation

Terraform workspaces maintain separate state instances for one backend
configuration. In this example, resource names include `terraform.workspace`,
so the selected environment is also reflected in the application configuration.

Workspaces are convenient for a single, closely related deployment, but they
provide less operational isolation than separate directories or separate
backend configurations. Confirm the active workspace before every apply to
avoid deploying the wrong environment.

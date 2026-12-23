# Managing Multiple Environments

When an application has multiple environments—for example, staging and
production—you want to keep their infrastructure and Terraform state separate.
This directory demonstrates two ways to organize those environments:

| Approach | Example | Main idea |
| --- | --- | --- |
| Terraform workspaces | [`workspaces/`](./workspaces/README.md) | Reuse one Terraform configuration and select an environment by choosing a workspace. |
| Separate directories | [`file_structure/`](./file_structure/README.md) | Keep a separate Terraform configuration and state key for each environment. |

## What is an environment?

An environment is a separate deployment of an application. Staging is commonly
used to test changes before they are released; production is the version used
by real users.

Each environment can have its own resources and settings. For example, staging
and production should not accidentally share a database.

## Approach 1: Workspaces

With workspaces, Terraform uses the same configuration for each environment.
You select a workspace, and the configuration can use
`terraform.workspace` to identify it.

For example, the configuration in [`workspaces/main.tf`](./workspaces/main.tf)
uses the current workspace name as its environment name.

**Advantages**

- Less repeated configuration.
- Easy to create and switch between named environments.

**Trade-offs**

- It is easier to plan or apply to the wrong environment if you forget which
  workspace is selected.
- Workspaces separate Terraform state, but they do not automatically provide
  separate AWS accounts, permissions, credentials, or configuration.
- All workspaces use the same Terraform configuration and backend setup.

Before planning or applying, check the selected workspace:

```bash
terraform workspace show
```

See the [workspace guide](./workspaces/README.md) for the example commands.

## Approach 2: Separate directories

With separate directories, each environment has its own Terraform
configuration:

```text
file_structure/
├── global/       # Optional shared resources
├── staging/      # Staging configuration
└── production/   # Production configuration
```

The staging and production configurations use different S3 state keys, so
Terraform tracks them separately. You initialize and apply each environment
from its own directory.

**Advantages**

- It is clear which configuration you are working with.
- Environment-specific configuration and state are easier to inspect.
- It reduces the chance of selecting the wrong environment by mistake.

**Trade-offs**

- You must initialize and apply each environment separately.
- Some configuration may be repeated. Shared modules can reduce that
  duplication.

See the [separate-directory guide](./file_structure/README.md) for details.

## Which approach should I use?

For a small learning example, workspaces are a convenient way to understand
how Terraform keeps state for multiple deployments.

Separate directories make the environment boundary more visible and can be
easier to reason about as configurations grow. In real systems, stronger
isolation may also require separate AWS accounts, credentials, permissions, or
backend configuration; separate folders or workspaces alone do not provide
those protections.

## Domain and DNS

You do not need to own a domain to learn either approach. The application can
be accessed through its AWS load balancer address.

The `global/` directory is intended for shared resources such as a Route 53
hosted zone. It is optional and is not needed for this DNS-free example. The
current `global/main.tf` is unfinished, so do not run `terraform apply` from
that directory.

## Before deploying

These configurations use an S3 backend. Before running `terraform init`, make
sure:

- You have AWS credentials configured for the account where you intend to
  create resources.
- The S3 bucket named in the backend configuration already exists and is
  accessible to your AWS identity.
- You have reviewed the Terraform plan and understand which resources it will
  create.

Terraform resources can incur AWS charges. When you are finished learning,
destroy resources from the same environment directory or workspace where you
created them.



The chapter demonstrates two independent approaches:

| Example           | What it teaches                                          |
| ----------------- | -------------------------------------------------------- |
| `consul/`         | How to consume an external, third-party Terraform module |
| `web-app-module/` | How to create your own Terraform module                  |
| `web-app/`        | How to call and use your own module                      |

The structure is essentially:

**Example 1: External module**

`consul/main.tf`

Calls an external GitHub module

`hashicorp/terraform-aws-consul`

**Example 2: Your own module**

`web-app/main.tf`

Calls a local module

`web-app-module/`

compute.tf, networking.tf, database.tf, storage.tf, etc.

This distinction is important:

- **External module:** Someone else writes and maintains the infrastructure code; you consume it.
- **Local module:** You write the infrastructure code and reuse it in your projects.

So you can learn the entire `web-app` and `web-app-module` examples without deploying Consul at all.

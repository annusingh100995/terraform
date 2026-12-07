# Terraform AWS Web Application

## 1. Project Overview

This project demonstrates how to provision a basic, highly available web application infrastructure on AWS using **Terraform as Infrastructure as Code (IaC)**.

The application runs on two EC2 instances. An AWS Application Load Balancer (ALB) distributes incoming HTTP requests between these instances.

The project also provisions:
- An Amazon S3 bucket for application data.
- An Amazon RDS PostgreSQL database.
- Security groups to control network traffic.
- An S3 backend to store Terraform's state remotely.

The objective is to understand how Terraform provisions AWS resources, manages dependencies, maintains infrastructure state, and handles failed deployments.

## 2. Architecture

```text
                     Internet
                         |
                         |
                    HTTP Request
                         |
                         v
              Application Load Balancer
                    (Port 80)
                         |
                  Target Group
                    (Port 8080)
                    /        \
                   /          \
                  v            v
           EC2 Instance 1  EC2 Instance 2
             Port 8080       Port 8080
                  |             |
                  v             v
            Hello World 1  Hello World 2


       Other AWS resources provisioned by Terraform:

       S3 Bucket          RDS PostgreSQL
       Application Data   Database
```

### Request flow

1. A user opens the ALB's DNS URL in a browser.
2. The ALB receives the HTTP request on port 80.
3. The ALB forwards the request to its target group.
4. The target group contains two registered EC2 instances.
5. Each EC2 instance runs a Python HTTP server on port 8080.
6. The server returns a different response:
   - Instance 1: `Hello, World 1`
   - Instance 2: `Hello, World 2`

The ALB uses round-robin routing to distribute requests between healthy targets.

## 3. AWS Services Used

| AWS service | Purpose |
|---|---|
| EC2 | Hosts the web application |
| Application Load Balancer | Distributes incoming traffic |
| Target Group | Registers EC2 instances as ALB targets |
| Security Groups | Controls inbound and outbound traffic |
| S3 | Stores application data |
| RDS | Provides a managed PostgreSQL database |
| S3 | Stores Terraform remote state |

## 4. Terraform Concepts Learned

### Infrastructure as Code

Instead of manually creating resources in the AWS Console, we define the infrastructure in Terraform configuration files.

For example:

```hcl
resource "aws_instance" "instance_1" {
  ami           = "ami-083dedce92603a2ad"
  instance_type = "t3.micro"
}
```

Terraform reads this configuration and creates the corresponding EC2 instance.

### Terraform provider

The AWS provider allows Terraform to communicate with AWS.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}
```

The provider specifies which cloud platform Terraform manages and which AWS region to use.

### Remote state using S3

Terraform maintains a state file (`terraform.tfstate`) to track the resources it manages.

Instead of keeping this state locally, we configured an S3 backend:

```hcl
terraform {
  backend "s3" {
    bucket       = "annu-terraform-state-tutorial"
    key          = "web-app/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

**Why use remote state?**

- State is stored centrally in S3.
- Multiple working environments can access the same state.
- S3 versioning can help recover earlier state versions.
- State locking helps prevent concurrent Terraform operations from modifying the same state simultaneously.

The `key` identifies the state file belonging to this project.

For example:

```text
annu-terraform-state-tutorial/
│
├── terraform-state/
│   └── terraform.tfstate
│
└── web-app/
    └── terraform.tfstate
```

The web application and the separate Terraform state-bucket project use different state files.

## 5. EC2 Instances

We created two EC2 instances:

- `instance_1`
- `instance_2`

Both use the same AMI and instance type but return different HTTP responses.

The `user_data` configuration executes a shell script when an instance launches.

Example:

```bash
#!/bin/bash

echo "Hello, World 1" > index.html

python3 -m http.server 8080 &
```

The second instance uses `Hello, World 2`.

This demonstrates how EC2 user data can automate initial instance configuration.

## 6. Application Load Balancer

The ALB provides a single public entry point for the application.

Instead of accessing each EC2 instance directly, users access the ALB DNS name.

Example:

```text
http://web-app-lb-195692457.eu-north-1.elb.amazonaws.com
```

### Listener

The ALB listener accepts incoming HTTP traffic on port 80.

```hcl
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.load_balancer.arn
  port              = 80
  protocol          = "HTTP"
}
```

### Target Group

The target group contains the two EC2 instances.

```hcl
resource "aws_lb_target_group" "instances" {
  name     = "example-target-group"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default_vpc.id
}
```

### Target Group Attachments

Both EC2 instances are registered with the target group.

```hcl
resource "aws_lb_target_group_attachment" "instance_1" {
  target_group_arn = aws_lb_target_group.instances.arn
  target_id        = aws_instance.instance_1.id
  port             = 8080
}

resource "aws_lb_target_group_attachment" "instance_2" {
  target_group_arn = aws_lb_target_group.instances.arn
  target_id        = aws_instance.instance_2.id
  port             = 8080
}
```

### Health Checks

The target group checks whether the instances are healthy.

```hcl
health_check {
  path                = "/"
  protocol            = "HTTP"
  matcher             = "200"
  interval            = 15
  timeout             = 3
  healthy_threshold   = 2
  unhealthy_threshold = 2
}
```

If an instance becomes unhealthy, the ALB stops routing new requests to it.

### Round-robin routing

We verified that both instances were receiving requests.

We used:

```bash
for i in {1..30}; do
  curl -s -H "Connection: close" \
  http://YOUR-ALB-DNS-NAME/
  echo
done
```

The output showed responses from both instances.

One important observation: browser connections can be reused, so repeatedly refreshing a browser page does not necessarily produce alternating responses.

## 7. Security Groups

Security groups act as virtual firewalls for AWS resources.

We configured:

| Security group | Port | Purpose |
|---|---:|---|
| ALB security group | 80 | Allows HTTP traffic from the internet |
| EC2 security group | 8080 | Allows traffic to the Python HTTP servers |

**Production security recommendation:** EC2 should accept traffic on port 8080 only from the ALB security group, rather than directly from the public internet.

## 8. Amazon S3

We provisioned an S3 bucket for application data.

The configuration includes:

- Bucket creation.
- Bucket versioning.
- Server-side encryption using AES-256.
- `force_destroy = true` for this learning environment.

S3 is object storage. It does not have actual directories; folders shown in the AWS Console are generally represented by object key prefixes.

The application-data bucket is separate from the S3 bucket used for Terraform state.

## 9. Amazon RDS PostgreSQL

We also provisioned a managed PostgreSQL database using Terraform.

Example configuration:

```hcl
resource "aws_db_instance" "db_instance" {
  allocated_storage          = 20
  auto_minor_version_upgrade = true
  storage_type               = "gp2"

  engine         = "postgres"
  instance_class = "db.t3.micro"

  db_name  = "mydb"
  username = "foo"
  password = "YOUR_PASSWORD"

  skip_final_snapshot = true
}
```

### Important RDS concepts

**Engine:** Specifies the database technology, in this case PostgreSQL.

**Instance class:** Defines the compute capacity of the database, such as `db.t3.micro`.

**Allocated storage:** Defines the database storage capacity.

**Storage type:** Defines the underlying storage technology.

We initially encountered two errors while creating RDS:

1. `FreeTierRestrictionError`: The original `db.t2.micro` instance class was not allowed by the account's Free plan. We changed it to `db.t3.micro`.
2. `InvalidParameterCombination`: Magnetic storage (`standard`) was deprecated for this creation. We changed the storage type to `gp2`.

After these changes, RDS was successfully created.

Note that the application currently serves static responses and does not yet connect to PostgreSQL. Database connectivity is a potential next development step.

Also, `skip_final_snapshot = true` means Terraform can delete the database without creating a final snapshot. This is suitable only for disposable learning environments.

## 10. Terraform Deployment Workflow

The following commands are used to manage the infrastructure.

### Initialize Terraform

```bash
terraform init
```

Initializes the working directory, downloads the AWS provider and configures the S3 backend.

### Format Terraform files

```bash
terraform fmt
```

Formats the Terraform configuration.

### Validate configuration

```bash
terraform validate
```

Checks whether the Terraform configuration is syntactically and structurally valid.

### Preview infrastructure changes

```bash
terraform plan
```

Shows which resources Terraform intends to create, update or delete.

### Provision infrastructure

```bash
terraform apply
```

Creates or updates AWS resources to match the Terraform configuration.

### Retrieve the application URL

```bash
terraform output web_app_url
```

Displays the ALB DNS URL.

### Destroy infrastructure

```bash
terraform destroy
```

Deletes the resources managed by this Terraform project's state.

The separate Terraform state bucket is not deleted because it belongs to another Terraform project.

**Important:** The application-data bucket has `force_destroy = true`, and the RDS database has `skip_final_snapshot = true`. Destroying the infrastructure can therefore permanently delete stored objects and database data.

## 11. Understanding Terraform Apply Failures

One important lesson from this project was that Terraform does not provide an all-or-nothing deployment.

For example, during the RDS creation attempts:

- EC2 instances were successfully created.
- The Application Load Balancer was successfully created.
- The target group was configured.
- RDS creation failed.

Terraform did not automatically delete the resources that had already been created.

After correcting the configuration, running `terraform apply` again allowed Terraform to continue reconciling the infrastructure.

This is an important concept when managing real-world infrastructure.

## 12. Troubleshooting

### Error: Invalid filter `vpc_id`

**Cause:** AWS EC2 API expects the filter name `vpc-id`.

**Solution:**

```hcl
data "aws_subnets" "default_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default_vpc.id]
  }
}
```

### Error: RDS FreeTierRestrictionError

**Cause:** The selected RDS instance class was not permitted by the account's Free plan.

**Solution:** Change the instance class to an eligible option, such as `db.t3.micro`, subject to regional and engine availability.

### Error: Magnetic storage is deprecated

**Cause:** The configuration used `storage_type = "standard"`.

**Solution:**

```hcl
storage_type = "gp2"
```

### Only one EC2 instance appears to receive requests

**Cause:** Browser connection reuse can make traffic distribution appear uneven.

**Solution:** Use repeated independent requests:

```bash
for i in {1..30}; do
  curl -s -H "Connection: close" http://YOUR-ALB-DNS-NAME/
  echo
done
```

Also verify that both targets are healthy and registered with the target group.

## 13. Potential Improvements

The current project is a basic demonstration. Possible improvements include:

1. Add HTTPS using AWS Certificate Manager.
2. Register a custom domain using Route 53.
3. Restrict EC2 inbound traffic to the ALB security group.
4. Connect the application to RDS PostgreSQL.
5. Store database credentials in AWS Secrets Manager.
6. Use separate public and private subnets.
7. Move EC2 instances into an Auto Scaling Group.
8. Add CloudWatch monitoring and alarms.
9. Use Terraform modules to organize reusable infrastructure.
10. Add GitHub Actions for automated Terraform validation and deployment.

## 14. Key Takeaways

Through this project, we learned:

- How to provision AWS resources using Terraform.
- How Terraform providers and state files work.
- How to configure an S3 remote backend.
- How to create EC2 instances and configure them using user data.
- How an Application Load Balancer distributes traffic.
- How target groups and health checks work.
- How security groups control network access.
- How to provision S3 buckets and RDS databases.
- How to troubleshoot AWS account restrictions and resource configuration errors.
- How Terraform behaves when an apply operation partially fails.
- How to destroy infrastructure managed by Terraform.

**Project outcome:** Successfully provisioned a basic AWS web application with two EC2 instances behind an Application Load Balancer, alongside an S3 application-data bucket and a PostgreSQL RDS database, using Terraform.

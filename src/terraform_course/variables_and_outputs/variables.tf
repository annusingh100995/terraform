# General Variables

variable "region" {
    description     = "Default region for provider"
    type            = string
    default         = "eu-north-1"
}

# EC2 Variable

variable "ami" {
    description         = "Amazon machine image to use for EC 2"
    type                = string
    default             = "ami-083dedce92603a2ad"
}

variable "instance_type" {
    description         = "ec2 instance type"
    type                = string
    default             = "t3.micro"
}

# S3 Vairbales

variable "bucket_prefix" {
    description         = "prefix for s3 bucket for app data "
    type                = string
}

# Route 53 variable

variable "domain" {
    description         = "Domain for website"
    type                = string
}

# RDS Variable

variable "db_name" {
    description = "Name of DB"
    type        = string
}

variable "db_user" {
    description = "Username fo DB "
    type        = string
}

variable "db_pass" {
    description = "Password for DB"
    type        = string    
    sensitive   = true
}
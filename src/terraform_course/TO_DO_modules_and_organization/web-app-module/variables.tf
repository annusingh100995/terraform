# General

variable "region" {
    description     = "Default region for provider"
    type            = string 
    default         = "eu-north-1"
}

variable "app_name" {
    description     = "Nmae of the web application"
    type            = string 
    default         = "web-app"
}

variable "environment_name" {
    description     = "Deployment ENV -DEV"
    type            = string 
    default         = "dev"
}

# ami

variable "ami" {
    description     = "EC2 instance type image "
    type            = string 
    default         = "ami-083dedce92603a2ad"
}

variable "instance_type" {
    description     = "EC2 instance type"
    type            = string 
    default         = "t3.micro"
}

# buckets

variable "bucket_prefix" {
    description     = "prefix of s3 bucket for app data"
    type            = string 
}

# ROUTE 53 variable

variable "create_dns_zone" {
    description     = "If true, crea n new route53 sone, if false read existing zone"
    type            = bool 
    default         = false
}


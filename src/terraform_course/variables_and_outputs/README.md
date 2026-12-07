## Variable Types

1. Input Vairables 

`hcl
variable "instance_type" {
    description     = "ec2 instance type"
    type            = string
    default         = "t3.micro"
}

2. Local Variables - use repeted value

locals {
    service_name    = "My Service"
    owner           = "Annu"
}


3. Output Variables - Setup configurations at multiple places

outout "instance_is_addr" {
    value = aws_instance.instance.public_ip
}

Setting Variable - Precedence (lowest to highest )
1. Manula entry durign paln/appy - dangeours/not managable
2. Default values in decalration block
3. TV_VAR_<name> env variables
4. terraform.tfvars file
5. *.auto.tfvars file
6. command line -var or -var-file

Types and validation
string, number , boolena

COmplex
list set man object tuple

validation
- type checking alotomatic
- custome condtion (cusotm validation rules) can be written

Sensitive data
- mark varibale as senstivei
- pass to terraform apply with 
    -- TV_VAR_variable
    --- -var (reterived from secret manager)
- can also use exernal secert manager
    -- exmaple aws secret manager


terrafrom.tf.vars contains the varibles values, this is automatically passed when tf apply command is applied.
To apply any additional .vars file this can be done via cmd line
tf apply -vars-file= 

output variables = So if an instance is provisioned, it will have an ip adress and output vairbal get be used to get that ip address when it is provisioned

### Passwords

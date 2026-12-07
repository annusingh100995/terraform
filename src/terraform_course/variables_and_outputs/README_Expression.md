## Expression and Functions

Template strings, operators, conditionals,
for, splat, dynamic blocks, constraints

## Meta agruments
1. depends_on- to enforce ordering
like you need ip address to start with next step

also if there is not direct dependency
like have perssion to do a step

2. count = if multiple resouces need to be provisioned.
`
resource "aws_instance" "server"{
    count = 4
    ami = "ami-a1bdfsdf"
    instance_type = "t2.micro"

    tags = {
        Name = "Server ${count.index}"
    }
}
`

3. for_each
allow more customization
`
local {
    subnet_ids = toset([
        "subnet-abcdef",
        "subnet-0123456"
    ])
}
resource "aws_instance" "server" {
    for_each = local.subnet_ids
    ami = "ami-12321"
    instance_type = "t2.micro"
    subnet_id = each.key

    tag = {
        Name = "Server ${each.key}"
    }
}

`

4. Lifecycle
A set of meta args to control tf behavior
  -- vreate_before_destro = can hel woth zero downtime
  -- ignore-chnages = to prevent metadata changes being set from somewhere else
  --  prevent_destroy = to reject destrpy plans of the resoruce

## Provisioner
perform action on local or remote machines
 Terraform + {Ansible/Chef/Puppet}
 Ansible - configuartion management - to install in instance 
 start up stript after provisioning

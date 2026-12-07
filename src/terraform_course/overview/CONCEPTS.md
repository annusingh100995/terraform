## State Files

State files are the Terraform's representations of the world.

JSON file describe the world (resources). 

Terraform also has data objects that could be populated via an API call or hard-coded to store something.

State will contain sensitive information, so care has to be taken about this fact, using encryption or access management.

Can be stored locally or remotely(S3, Terraform Cloud)

### terraform plan
This command finds the difference between teh actual state and the desired state that is mentioned in the config file
It then figures out the sequence of API calls thaat need to be made to get to the desired state.


### terraform destory
Destroeys everhthing in the config file for a project, used for clean up

## Remote banckend

### Terraform backend
Option 1
backend "remote"
this is managed offering and inclueds payment

Option 2 
S3 for storage
DynamoDB used for manageed simultaneous updates
backend s3

BootStrapping used to define the backend for storing the Terraform Code remotely
and then we can define the provisioning.



### VPC Module 

This VPC module creates below resources and we are using High Availability with two zones.

* VPC 
* Internet Gateway with association to VPC
* 2 Public Subnets
* 2 Private Subnets 
* 2 Database Subnets 
* Elastic IP 
* NAT Gateway with associatopn to Public Subnet 
* Public Route tables
* Private Route tables 
* Database Route Tables
* Routes creation 
* VPC Peering 
* Peering Routes Association


### Inputs 

* vpc_cidr (Optional) - Default value is "10.0.0.0/16". User can override.
* project (Mandatory) - User must provide the project name. Example: Roboshop 
* environment (Mandatory) - User must provide environment name. Example: Dev 
* public_subnets_cidr (Mandatory) - User must propvide two valid public subnet CIDR's.
* private_subnets_cidr (Mandatory) - User must propvide two valid private subnet CIDR's.
* database_subnets_cidr (Mandatory) - User must propvide two valid database subnet CIDR's.
* common_tags (Optional) - Default value is empty, Beter to provide values.
* vpc_tags (Optional) - Default value is empty, Beter to provide values.
* igw_tags (Optional) - Default value is empty, Beter to provide values.
* public_subnets_tags (Optional) - Default value is empty, Beter to provide values.
* private_subnet_tags (Optional) - Default value is empty, Beter to provide values.
* database_subnets_tags (Optional) - Default value is empty, Beter to provide values.
* ngw_tags (Optional) - Default value is empty, Beter to provide values.
* public_rtbl_tags (Optional) - Default value is empty, Beter to provide values.
* private_rtbl_tags (Optional) - Default value is empty, Beter to provide values.
* database_rtbl_tags (Optional) - Default value is empty, Beter to provide values.
* is_peering_required (Optional) - Default value is "false" but user can override
* acceptor_vpc_id (Optional) - Default value is Default VPC ID but user can override by providing the Acceptor VPC ID

### Outputs

* vpc_id - ID of the VPC created
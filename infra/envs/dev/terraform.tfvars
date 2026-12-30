environment     = "dev"
region          = "ap-south-1"
account_suffix  = "387215" # e.g. last 6 digits of account id
vpc_cidr        = "10.10.0.0/16"
azs             = ["ap-south-1a", "ap-south-1b"]
private_subnets = ["10.10.1.0/24", "10.10.2.0/24"]
public_subnets  = ["10.10.101.0/24", "10.10.102.0/24"]
one_nat_per_az  = false

node_instance_types = ["t3.small"] # Free-plan-eligible; smallest
node_min            = 1
node_max            = 2
node_desired        = 1

db_instance_class      = "db.t4g.micro"
db_multi_az            = false
db_deletion_protection = false
db_backup_days         = 1

create_oidc_provider = true # dev creates the shared OIDC provider

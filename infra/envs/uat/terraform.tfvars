environment     = "uat"
region          = "ap-south-1"
account_suffix  = "CHANGE_ME"
vpc_cidr        = "10.20.0.0/16"
azs             = ["ap-south-1a", "ap-south-1b"]
private_subnets = ["10.20.1.0/24", "10.20.2.0/24"]
public_subnets  = ["10.20.101.0/24", "10.20.102.0/24"]
one_nat_per_az  = false

node_instance_types = ["m7i-flex.large"]
node_min            = 1
node_max            = 3
node_desired        = 2

db_instance_class      = "db.t4g.small"
db_multi_az            = false
db_deletion_protection = false
db_backup_days         = 7

create_oidc_provider       = false # reuse the dev-created provider
existing_oidc_provider_arn = "CHANGE_ME_ARN"

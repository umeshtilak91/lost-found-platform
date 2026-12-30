environment     = "prod"
region          = "ap-south-1"
account_suffix  = "CHANGE_ME"
vpc_cidr        = "10.30.0.0/16"
azs             = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
private_subnets = ["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]
public_subnets  = ["10.30.101.0/24", "10.30.102.0/24", "10.30.103.0/24"]
one_nat_per_az  = true # HA egress

node_instance_types = ["m7i-flex.large"]
node_min            = 2
node_max            = 6
node_desired        = 3

db_instance_class      = "db.t4g.small"
db_multi_az            = true # HA database
db_deletion_protection = true
db_backup_days         = 14

create_oidc_provider       = false
existing_oidc_provider_arn = "CHANGE_ME_ARN"

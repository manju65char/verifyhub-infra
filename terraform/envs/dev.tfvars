# Purpose: dev environment values. Only values change between environments.
environment             = "dev"
account_id              = "111111111111"
region                  = "ap-south-1"
vpc_cidr                = "10.20.0.0/16"
azs                     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
nat_per_az              = false
cost_center             = "example-cc"
kubernetes_version      = "1.31"
visibility_timeout      = 300
document_retention_days = 30
pg_instance_class       = "db.t4g.medium"
waf_rate_limit          = 2000
queue_age_threshold_s   = 300
domain_name             = "dev.verifyhub.example.com"
zone_id                 = "Z0000000000EXAMPLE"

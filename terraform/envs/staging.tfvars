# Purpose: staging environment values. NAT per AZ for realistic routing.
environment             = "staging"
account_id              = "222222222222"
region                  = "ap-south-1"
vpc_cidr                = "10.30.0.0/16"
azs                     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
nat_per_az              = true
cost_center             = "example-cc"
kubernetes_version      = "1.31"
visibility_timeout      = 300
document_retention_days = 30
pg_instance_class       = "db.t4g.medium"
waf_rate_limit          = 2000
queue_age_threshold_s   = 300
domain_name             = "staging.verifyhub.example.com"
zone_id                 = "Z0000000000EXAMPLE"

# Purpose: Multi-AZ PostgreSQL, encrypted, private, and protected from deletion.
# RDS creates and rotates the master password in Secrets Manager, so it never enters Terraform state.

resource "aws_db_subnet_group" "this" {
  name       = var.name
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

resource "aws_security_group" "db" {
  name        = "${var.name}-db"
  description = "PostgreSQL from the cluster only"
  vpc_id      = var.vpc_id
  tags        = var.tags
}

# for_each keys come from the list index, so they are known at plan time.
# The security group IDs themselves may be unknown until apply, and they are only values here.
resource "aws_vpc_security_group_ingress_rule" "from_app" {
  count                        = length(var.allowed_sg_ids)
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = var.allowed_sg_ids[count.index]
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_db_instance" "this" {
  identifier                    = var.name
  engine                        = "postgres"
  engine_version                = "16.4"
  instance_class                = var.instance_class
  allocated_storage             = var.allocated_storage
  max_allocated_storage         = var.max_allocated_storage
  storage_type                  = "gp3"
  storage_encrypted             = true
  kms_key_id                    = var.kms_key_arn
  db_name                       = var.db_name
  username                      = var.master_username
  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.kms_key_arn

  multi_az               = true
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  backup_retention_period   = var.backup_retention_days
  copy_tags_to_snapshot     = true
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-final"

  iam_database_authentication_enabled = true
  performance_insights_enabled        = true
  performance_insights_kms_key_id     = var.kms_key_arn
  auto_minor_version_upgrade          = true

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

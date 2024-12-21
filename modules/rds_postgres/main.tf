locals {
  name                       = var.use_name_prefix ? null : "${var.project_name}-${var.environment}"
  name_prefix                = var.use_name_prefix ? "${var.project_name}-${var.environment}" : null
  subnet_group_description   = coalesce(var.description, format("%s subnet group", var.project_name))
  parmater_group_description = coalesce(var.description, format("%s parameter group", var.project_name))
  availability_zone          = var.multi_az ? null : var.availability_zone
}


resource "aws_db_parameter_group" "this" {
  for_each = var.rds_instances

  name        = "${var.environment}-${var.project_name}-custom-${each.value.identifier}" # Custom naming
  description = "${each.value.identifier}-${var.project_name}-${var.environment} parameter group"           # Description based on identifier
  family      = var.family

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = lookup(parameter.value, "apply_method", null)
    }

  }

  skip_destroy = var.skip_destroy

  tags = merge(
    var.tags,
    {
      "Name" = "${var.environment}-${var.project_name}-custom-${each.value.identifier}" # Custom naming in tags
    },
  )

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_instance" "rds_postgres" {
  for_each              = var.rds_instances
  identifier            = var.use_identifier_prefix ? null : "${var.environment}-${var.project_name}-${each.value.identifier}"
  identifier_prefix     = var.use_identifier_prefix ? "${var.environment}-${var.project_name}-${each.value.identifier}" : null
  allocated_storage     = each.value.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted
  db_name               = replace("${var.environment}-${var.project_name}-${each.value.identifier}", "-", "_")
  username              = each.value.username
  password              = each.value.password
  port                  = var.database_port
  engine                = each.value.engine
  engine_version        = each.value.engine_version
  character_set_name    = var.charset_name
  instance_class        = each.value.instance_class
  kms_key_id            = var.kms_key_arn
  vpc_security_group_ids = compact(
    concat(
      [join("", aws_security_group.this[*].id)],
      var.associate_security_group_ids
    )
  )
  db_subnet_group_name                = aws_db_subnet_group.this[0].name
  availability_zone                   = local.availability_zone
  ca_cert_identifier                  = var.ca_cert_identifier
  parameter_group_name                = aws_db_parameter_group.this[each.key].name
  license_model                       = var.license_model
  multi_az                            = var.multi_az
  iops                                = var.iops
  storage_throughput                  = var.storage_type == "gp3" ? var.storage_throughput : null
  publicly_accessible                 = var.publicly_accessible
  snapshot_identifier                 = var.snapshot_identifier
  allow_major_version_upgrade         = var.allow_major_version_upgrade
  auto_minor_version_upgrade          = var.auto_minor_version_upgrade
  apply_immediately                   = var.apply_immediately
  maintenance_window                  = var.maintenance_window
  skip_final_snapshot                 = var.skip_final_snapshot
  copy_tags_to_snapshot               = var.copy_tags_to_snapshot
  backup_retention_period             = var.backup_retention_period
  backup_window                       = var.backup_window
  tags                                = merge(var.tags, var.db_instance_tags)
  deletion_protection                 = var.deletion_protection
  final_snapshot_identifier           = var.final_snapshot_identifier
  replicate_source_db                 = var.replicate_source_db
  timezone                            = var.timezone
  iam_database_authentication_enabled = var.iam_database_authentication_enabled

  enabled_cloudwatch_logs_exports       = var.enabled_cloudwatch_logs_exports ? ["postgresql", "upgrade"] : []
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_kms_key_id       = var.performance_insights_enabled ? var.performance_insights_kms_key_id : null
  performance_insights_retention_period = var.performance_insights_enabled ? var.performance_insights_retention_period : null
  monitoring_interval                   = var.monitoring_interval
  monitoring_role_arn                   = var.monitoring_role_arn

  dynamic "restore_to_point_in_time" {
    for_each = var.snapshot_identifier == null && var.restore_to_point_in_time != null ? [1] : []

    content {
      restore_time                             = lookup(var.restore_to_point_in_time, "restore_time", null)
      source_db_instance_identifier            = lookup(var.restore_to_point_in_time, "source_db_instance_identifier", null)
      source_db_instance_automated_backups_arn = lookup(var.restore_to_point_in_time, "source_db_instance_automated_backups_arn", null)
      source_dbi_resource_id                   = lookup(var.restore_to_point_in_time, "source_dbi_resource_id", null)
      use_latest_restorable_time               = lookup(var.restore_to_point_in_time, "use_latest_restorable_time", null)
    }
  }

  depends_on = [
    aws_db_subnet_group.this,
    aws_security_group.this,
    aws_db_parameter_group.this,
  ]

  lifecycle {
    ignore_changes = [
      snapshot_identifier, # if created from a snapshot, will be non-null at creation, but null afterwards
    ]
  }

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}
# Renders the platform chart's values from reference architecture outputs.
#
# The outputs come from a file (`outputs_file`) or a map (`outputs`). Both use
# the reference architecture's own output names, so the mapping from output name
# to chart value exists once, in `facts` below.

locals {
  # `terraform output -json` wraps each value as {"value": ..., "type": ...}.
  # A list of 0 or 1 files, not a conditional: both branches of a conditional
  # must have the same type, and an empty object does not match a decoded one.
  from_file = merge([for path in compact([var.outputs_file]) : {
    for name, output in jsondecode(file(path)) : name => output.value
  }]...)

  out = merge(local.from_file, var.outputs)

  # The reference architecture reports the name inside eks_cluster_details. A
  # caller passing `outputs` can give cluster_name directly.
  cluster_name = try(local.out.cluster_name, local.out.eks_cluster_details.cluster_name)

  facts = {
    cluster_name = local.cluster_name

    # Reference architecture output -> template variable
    service_account_role_arn = local.out.service_account_role_arn
    cloudwatch_role_arn      = local.out.grafana_cloudwatch_role_arn
    grafana_role_arn         = local.out.grafana_role_arn
    ebs_storage_class        = local.out.block_storage_class_name
    ingress_class            = local.out.ingress_class_name
    s3_bucket                = local.out.active_storage_bucket_name
    db_name                  = local.out.database_name
    db_username              = local.out.database_username
    db_port                  = local.out.database_port
    db_host                  = local.out.database_host

    # Kubernetes Secret names, which the chart reads. Not rds_pg_secret_name or
    # api_secret_name: those are the AWS Secrets Manager names, and differ.
    pg_secret_name          = local.out.k8s_secret_names.rds_pg
    api_secret_name         = local.out.k8s_secret_names.api
    owning_user_secret_name = local.out.k8s_secret_names.owning_user
    # Optional. Empty leaves outbound email off.
    smtp_secret_name = try(coalesce(local.out.k8s_secret_names.smtp), "")

    # Decisions, not facts about the infrastructure
    domain              = var.domain
    region              = var.region
    image_tag           = var.image_tag == null ? "" : var.image_tag
    licence_name        = var.licence_name == null ? "" : var.licence_name
    materials_at_once   = var.materials_at_once == null ? 0 : var.materials_at_once
    honeybadger_enabled = var.honeybadger_enabled
    monitoring_enabled  = var.monitoring_enabled

    tmp_storage_size_limit  = var.tmp_storage_size_limit
    grafana_storage_size    = var.grafana_storage_size
    prometheus_storage_size = var.prometheus_storage_size
    loki_storage_size       = var.loki_storage_size

    owning_user_email        = var.owning_user_email
    owning_user_first_name   = var.owning_user_first_name
    owning_user_last_name    = var.owning_user_last_name
    owning_user_organisation = var.owning_user_organisation
  }
}

resource "local_file" "values" {
  filename = var.output_file
  # The provider's default marks the file executable.
  file_permission = "0644"
  content         = templatefile("${path.module}/templates/aws-eks-auto-mode-with-monitoring.yaml.tftpl", local.facts)
}

variable "env_name" {
  description = "The environment name (e.g., sbox-adsignal-shared-us1)"
  type        = string
}

variable "tags" {
  description = "A mapping of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

variable "subnet_ids" {
  description = "A list of subnet IDs for the RDS instance"
  type        = list(string)
}

variable "engine_version" {
  description = "The Postgres database engine version. Major-only by default so RDS selects the current minor; a pinned minor rots as AWS retires it."
  type        = string
  default     = "17"
}

variable "parameter_group_family" {
  description = "The Postgres parameter group family"
  type        = string
  default     = "postgres17"
}

variable "instance_class" {
  description = "The instance class to use for the RDS instance"
  type        = string
}

variable "allocated_storage" {
  description = "The allocated storage in GBs"
  type        = number
  default     = 50
}

variable "max_allocated_storage" {
  description = "The maximume allocated storage in GBs"
  type        = number
  default     = 150
}

variable "enhanced_monitoring_interval" {
  description = "The interval, in seconds, between points when Enhanced Monitoring metrics are collected default 0 disables"
  type        = number
  default     = 0
}

variable "maintenance_window" {
  description = "The window to perform maintenance in"
  type        = string
  default     = "Mon:00:00-Mon:03:00"
}

variable "backup_window" {
  description = "The daily time range during which automated backups are created if automated backups are enabled"
  type        = string
  default     = "03:00-06:00"
}

variable "vpc_security_group_ids" {
  description = "A list of VPC security group IDs to associate"
  type        = list(string)
}

variable "backup_retention_period" {
  description = "The days to retain backups for"
  type        = number
  default     = 30
}

variable "performance_insights_enabled" {
  description = "Whether to enable Performance Insights"
  type        = bool
  default     = false
}

variable "performance_insights_retention_period" {
  description = "The number of days to retain Performance Insights data"
  type        = number
  default     = 7
}

variable "parameters" {
  description = "A list of DB parameter group parameters to apply"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "deletion_protection" {
  description = "Whether to allow the RDS instance to be destroyed"
  type        = bool
  default     = false
}

variable "secret_naming_convention" {
  description = "Naming convention for secrets to be accessed by the service account. This should correspond to the naming convention used in secrets manager."
  type        = string
  default     = ""
}

variable "create_aws_secret" {
  description = "Create a secret with the rds config to AWS Secrets Manager"
  type        = bool
  default     = true
}

variable "minimal_db_config" {
  description = "When true, disables multi-AZ and overrides instance_class to db.m5.xlarge. Intended for test and internal load test environments to reduce RDS costs."
  type        = bool
  default     = false
}

variable "multi_az" {
  description = "Run a Multi-AZ standby. null keeps the old behaviour (on, unless minimal_db_config). Set false for internal and PoC environments that do not need the standby."
  type        = bool
  default     = null
}

variable "availability_zone" {
  description = "AZ for a single-AZ instance, e.g. to keep the DB in the same AZ as the nodes. Requires multi_az = false: AWS rejects it on a Multi-AZ instance. null lets AWS pick. Changing it on an existing instance replaces the instance, so set it to the AZ the instance is already in."
  type        = string
  default     = null
}

variable "db_name" {
  description = "Name of the initial database. Not \"match\" - it is reserved in RDS Postgres. Changing this on an existing instance replaces it."
  type        = string
  default     = "matchdb"
}

variable "db_username" {
  description = "Master username. Changing this on an existing instance replaces it."
  type        = string
  default     = "matchdb"
}

variable "permissions_boundary" {
  description = "ARN of the policy to set as the permissions boundary on every IAM role this module creates. null sets none."
  type        = string
  default     = null
}

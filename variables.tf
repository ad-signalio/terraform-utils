# ---- Where the infrastructure facts come from. Set one. --------------------

variable "outputs_file" {
  description = "Path to a file holding `terraform output -json` from the reference architecture. Leave null if passing `outputs`."
  type        = string
  default     = null
}

variable "outputs" {
  description = "Reference architecture outputs as a map, keyed by output name. For calling this module from the same Terraform that builds the infrastructure. Overrides the same key in `outputs_file`."
  # any, not map(any): k8s_secret_names is an object, and the elements of a map
  # must all share one type.
  type    = any
  default = {}
}

# ---- Decisions with no default. Terraform prompts for these. ---------------

variable "domain" {
  description = "Public hostname the platform is served on, for example snicket.example.com."
  type        = string
}

variable "region" {
  description = "AWS region the infrastructure was built in, for example eu-west-2."
  type        = string
}

variable "owning_user_email" {
  description = "Email of the first administrator, created on first install."
  type        = string
}

variable "owning_user_organisation" {
  description = "Organisation name shown in the platform."
  type        = string
}

# ---- Everything below has a default. ---------------------------------------

variable "licence_name" {
  description = "Name of your licence in Distr, for example ACME_PROD. It must match exactly: a name that does not exist makes the deployment fail. Null leaves the licence out."
  type        = string
  default     = null

  validation {
    condition     = var.licence_name == null ? true : can(regex("^[A-Za-z0-9][A-Za-z0-9 _.-]*$", var.licence_name))
    error_message = "licence_name is the licence's name, not its token or a template expression. Use letters, digits, spaces, dots, hyphens and underscores."
  }
}

variable "owning_user_first_name" {
  description = "First name of the first administrator."
  type        = string
  default     = "Admin"
}

variable "owning_user_last_name" {
  description = "Last name of the first administrator."
  type        = string
  default     = "User"
}

variable "image_tag" {
  description = "Platform image tag. Null uses the version the chart was released with, which is right unless Snicket Labs gives you a tag."
  type        = string
  default     = null
}

variable "materials_at_once" {
  description = "How many materials process at once. Null keeps the chart default."
  type        = number
  default     = null

  validation {
    condition     = var.materials_at_once == null ? true : var.materials_at_once >= 1 && floor(var.materials_at_once) == var.materials_at_once
    error_message = "materials_at_once must be a whole number, 1 or more."
  }
}

variable "honeybadger_enabled" {
  description = "Send errors to Honeybadger. The pods then wait for the Honeybadger key secret, so set false if you have not created one."
  type        = bool
  default     = true
}

variable "monitoring_enabled" {
  description = "Install the bundled monitoring (Prometheus, Grafana and Loki). Set false if the Distr agent is namespace-scoped, because it cannot install the cluster-wide resources monitoring needs."
  type        = bool
  default     = true
}

variable "output_file" {
  description = "Where to write the rendered values."
  type        = string
  default     = "values.yaml"
}

variable "tmp_storage_size_limit" {
  description = "Cap on each pod's /tmp scratch space. A cap above the node's disk size has no effect."
  type        = string
  default     = "100Gi"
}

variable "grafana_storage_size" {
  description = "Size of the Grafana volume."
  type        = string
  default     = "10Gi"
}

variable "prometheus_storage_size" {
  description = "Size of the Prometheus volume."
  type        = string
  default     = "10Gi"
}

variable "loki_storage_size" {
  description = "Size of the Loki volume."
  type        = string
  default     = "50Gi"
}

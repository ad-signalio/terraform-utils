terraform {
  required_version = ">= 1.9"

  # No cloud provider: this reads a JSON file and writes a YAML one.
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = ">= 2.4"
    }
  }
}

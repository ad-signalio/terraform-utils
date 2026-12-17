resource "random_password" "secret_key_base" {
  length  = 128
  special = false
}

# random_bytes, not random_id: a random_id's id is its value, so Terraform
# printed both keys on create and on every refresh (sc-26318). random_bytes
# keeps its value in sensitive attributes only.
resource "random_bytes" "api_secret_key_base" {
  length = 64 # 128 hex characters
}

# Hub uses this string as a raw AES-256 key, which must be exactly 32 bytes.
# 16 random bytes as hex is 32 characters.
resource "random_bytes" "ingest_credential_encryption_key" {
  length = 16 # 32 hex characters
}


resource "aws_secretsmanager_secret" "api_secrets" {
  name_prefix = "${var.secret_naming_convention}-api-secrets"
  description = "Rails secrets for ${var.env_name}"

  recovery_window_in_days = 0

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "api_secrets_version" {
  secret_id = aws_secretsmanager_secret.api_secrets.id
  secret_string = jsonencode({
    ingest_credential_encryption_key = random_bytes.ingest_credential_encryption_key.hex
    secret_key_base                  = random_password.secret_key_base.result
    api_secret_key_base              = random_bytes.api_secret_key_base.hex
  })
}

resource "random_password" "user_password" {
  length      = 20
  special     = true
  min_lower   = 2
  min_upper   = 2
  min_numeric = 2
}

resource "aws_secretsmanager_secret" "user_password" {
  name_prefix             = "${var.secret_naming_convention}-user-password"
  description             = "Password for ${var.env_name} initial user."
  recovery_window_in_days = 0

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "user_password_version" {
  secret_id = aws_secretsmanager_secret.user_password.id
  secret_string = jsonencode({
    password = random_password.user_password.result
  })
}
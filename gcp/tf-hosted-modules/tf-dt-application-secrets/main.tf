# Enable the Secret Manager API (self-contained, disable_on_destroy=false).
resource "google_project_service" "required" {
  project            = var.project_id
  service            = "secretmanager.googleapis.com"
  disable_on_destroy = false
}

resource "random_password" "secret_key_base" {
  length  = 64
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

resource "random_password" "user_password" {
  # The match app requires the owning user's password to contain an uppercase
  # letter, a lowercase letter, a number AND a symbol (User PASSWORD_REQUIREMENTS).
  # An all-alphanumeric password (special=false) fails that validation, and the
  # owning user is silently never seeded (find_or_create_by swallows it). Force a
  # compliant mix; override_special stays within the app's accepted symbol set.
  length           = 24
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
  override_special = "!@#$%^&*-_=+"
}

# --- api-secrets: Rails app secrets (one JSON secret) ---
resource "google_secret_manager_secret" "api_secrets" {
  project   = var.project_id
  secret_id = "${var.env_name}-api-secrets"

  replication {
    auto {}
  }

  depends_on = [google_project_service.required]
}

resource "google_secret_manager_secret_version" "api_secrets" {
  secret = google_secret_manager_secret.api_secrets.id
  secret_data = jsonencode({
    secret_key_base                  = random_password.secret_key_base.result
    api_secret_key_base              = random_bytes.api_secret_key_base.hex
    ingest_credential_encryption_key = random_bytes.ingest_credential_encryption_key.hex
  })
}

# --- user-password: owning user's initial password ---
resource "google_secret_manager_secret" "user_password" {
  project   = var.project_id
  secret_id = "${var.env_name}-user-password"

  replication {
    auto {}
  }

  depends_on = [google_project_service.required]
}

resource "google_secret_manager_secret_version" "user_password" {
  secret = google_secret_manager_secret.user_password.id
  secret_data = jsonencode(merge(
    { password = random_password.user_password.result },
    var.owning_user_email == "" ? {} : { username = var.owning_user_email },
  ))
}

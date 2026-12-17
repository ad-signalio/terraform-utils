## Upgrading from v1

v2 generates `api_secret_key_base` and `ingest_credential_encryption_key` with
`random_bytes` instead of `random_id`. A `random_id`'s id is its value, so v1
printed both keys in plan and apply output, on create and on every refresh.

Upgrading without the steps below gives an existing environment a new
`api_secret_key_base`, which signs users out. To keep it, move it into the new
resource before the first plan on v2:

1. Change the module `source` to the v2 tag and run `terraform init -upgrade`.
2. Run this from the root module, with `M` set to this module's address. The
   output goes to `/dev/null` because `import` prints the value it imports.

   ```bash
   M=module.application-secrets
   k=api_secret_key_base
   b64=$(terraform state show -no-color "$M.random_id.$k" | sed -n 's/^ *b64_std *= *"\(.*\)"$/\1/p')
   terraform state rm "$M.random_id.$k" > /dev/null
   terraform import "$M.random_bytes.$k" "$b64" > /dev/null
   ```

3. Run `terraform plan`. It should create a new
   `ingest_credential_encryption_key` and update the secret version, as below.

## Upgrading from v2.0

Before v2.1, `ingest_credential_encryption_key` was 64 hex characters. Hub uses
it as a raw AES-256 key, which must be 32 bytes, so it rejected the key and
could not store ingest credentials or issue S3 external IDs. v2.1 generates 32
hex characters.

The first apply on v2.1 replaces the key and updates the secret version. No
data is lost: hub could not encrypt anything with the old key. Once External
Secrets has synced the new value, restart hub so it reads it.

A new environment needs none of this.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 4.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.5 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 4.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.5 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_secretsmanager_secret.api_secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret.user_password](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.api_secrets_version](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.user_password_version](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [random_bytes.api_secret_key_base](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/bytes) | resource |
| [random_bytes.ingest_credential_encryption_key](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/bytes) | resource |
| [random_password.secret_key_base](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [random_password.user_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_env_name"></a> [env\_name](#input\_env\_name) | The environment name (e.g., sbox-adsignal-shared-us1) | `string` | n/a | yes |
| <a name="input_owning_user_email"></a> [owning\_user\_email](#input\_owning\_user\_email) | Email of the Admin user to access Match. Deprecated — email is now set in helm values, not stored in AWS Secrets Manager. | `string` | `""` | no |
| <a name="input_secret_naming_convention"></a> [secret\_naming\_convention](#input\_secret\_naming\_convention) | Naming convention for secrets to be accessed by the service account. This should correspond to the naming convention used in secrets manager. | `string` | `""` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A mapping of tags to assign to the resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_api_secret_name"></a> [api\_secret\_name](#output\_api\_secret\_name) | Name of the AWS Secrets Manager secret for API credentials. |
| <a name="output_user_secret_name"></a> [user\_secret\_name](#output\_user\_secret\_name) | Name of the AWS Secrets Manager secret for user credentials. |
<!-- END_TF_DOCS -->
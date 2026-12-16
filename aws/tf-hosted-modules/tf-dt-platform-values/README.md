# tf-dt-platform-values

Turns the outputs of the Snicket Labs
[reference architecture](https://github.com/snicketlabs/reference-architecture)
into the configuration (Helm values) that the platform needs in Distr.

It runs on your machine, creates nothing in AWS and needs no AWS login. It
supports the AWS reference architecture (EKS Auto Mode).

## Before you start

- Terraform 1.9 or later.
- The reference architecture, already applied.
- The name of your licence in Distr, such as `ACME_PROD`. Snicket Labs gives you
  this.

## Create your configuration

1. In the directory where you applied the reference architecture, save its
   outputs:

   ```bash
   terraform output -json > ~/platform-outputs.json
   ```

2. In a new, empty directory, download this module. Replace `vX.Y.Z` with the
   latest version from the
   [releases page](https://github.com/ad-signalio/terraform-utils/releases):

   ```bash
   mkdir platform-values && cd platform-values
   terraform init -from-module="git::https://github.com/ad-signalio/terraform-utils.git//aws/tf-hosted-modules/tf-dt-platform-values?ref=aws/tf-hosted-modules/tf-dt-platform-values/vX.Y.Z"
   ```

3. Create `terraform.tfvars` with your answers:

   ```hcl
   outputs_file             = "~/platform-outputs.json"
   domain                   = "snicket.example.com"
   region                   = "eu-west-2"
   licence_name             = "ACME_PROD"
   owning_user_email        = "admin@example.com"
   owning_user_first_name   = "Sam"
   owning_user_last_name    = "Lee"
   owning_user_organisation = "Example"
   ```

4. Run it:

   ```bash
   terraform apply
   ```

5. Check `values.yaml`, then paste it into your deployment in Distr.

The bundled monitoring is on by default. If your Distr agent is namespace-scoped,
add `monitoring_enabled = false`: that agent cannot install it.

`values.yaml` holds names, endpoints and the first administrator's details. It
holds no passwords or keys: the licence is a reference that Distr fills in when
it deploys.

## Use it from your own Terraform

Pass the outputs as a map instead of a file, using the same output names:

```hcl
module "platform_values" {
  source = "git::https://github.com/ad-signalio/terraform-utils.git//aws/tf-hosted-modules/tf-dt-platform-values?ref=aws/tf-hosted-modules/tf-dt-platform-values/vX.Y.Z"

  outputs = {
    cluster_name       = module.eks.eks_cluster_name
    ingress_class_name = module.ingress_resources.ingress_class_name
    # ...and every other output that main.tf reads
  }

  domain                   = "snicket.example.com"
  region                   = "eu-west-2"
  owning_user_email        = "admin@example.com"
  owning_user_organisation = "Example"
}
```

`module.platform_values.content` is the rendered configuration.

## If it fails

**`This object does not have an attribute named ...`**: your reference
architecture is older than this module and does not have that output. Update the
reference architecture, apply it, and save the outputs again. Do not fill the gap
by hand.

**The deployment fails in Distr on `licenseToken`**: the licence name does not
match. Copy it exactly from Distr.

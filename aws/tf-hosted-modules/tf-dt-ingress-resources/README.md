<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.70 |
| <a name="requirement_kubernetes"></a> [kubernetes](#requirement\_kubernetes) | >= 3.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.70 |
| <a name="provider_kubernetes"></a> [kubernetes](#provider\_kubernetes) | >= 3.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [kubernetes_ingress_class_v1.match_alb](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/ingress_class_v1) | resource |
| [kubernetes_manifest.match_alb_ingress_class_params](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/manifest) | resource |
| [aws_acm_certificate.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/acm_certificate) | data source |
| [aws_eks_clusters.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_clusters) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_certificate_arns"></a> [certificate\_arns](#input\_certificate\_arns) | ACM certificate ARNs for Ingresses using this IngressClass. Must be in the load balancer's own region. Takes precedence over certificate\_domain. | `list(string)` | `[]` | no |
| <a name="input_certificate_domain"></a> [certificate\_domain](#input\_certificate\_domain) | Instead of certificate\_arns, look up an ISSUED certificate by domain -- e.g. "*.example.com". Resolved in the provider's region. Ignored if certificate\_arns is set. | `string` | `""` | no |
| <a name="input_eks_cluster_name"></a> [eks\_cluster\_name](#input\_eks\_cluster\_name) | The environment name (e.g., sbox-adsignal-shared-us1) | `string` | n/a | yes |
| <a name="input_inbound_cidrs"></a> [inbound\_cidrs](#input\_inbound\_cidrs) | CIDRs allowed to reach the load balancer. The controller writes these into<br/>the security group it creates for the load balancer, so this is how an<br/>internet-facing load balancer gets narrowed to known networks.<br/><br/>Empty leaves the controller's own default in place, which is 0.0.0.0/0. | `list(string)` | `[]` | no |
| <a name="input_ingress_class_name"></a> [ingress\_class\_name](#input\_ingress\_class\_name) | Name of the IngressClass and its IngressClassParams, and the load balancer<br/>group name. The default was "match-alb" before v2.0.0.<br/><br/>Changing it on a running cluster replaces the load balancer: the group name<br/>decides which ALB the Ingresses share, so a new name is a new ALB with a new<br/>DNS name, and the old one goes once nothing uses it. An environment created<br/>before v2.0.0 should set "match-alb" here to keep its load balancer. | `string` | `"snicketlabs-alb"` | no |
| <a name="input_scheme"></a> [scheme](#input\_scheme) | Whether the load balancer provisioned for Ingresses using this IngressClass<br/>is reachable from the internet ("internet-facing") or only from inside the<br/>VPC and whatever is peered or VPN'd to it ("internal"). | `string` | `"internet-facing"` | no |
| <a name="input_snicket_labs_remote_lb_access"></a> [snicket\_labs\_remote\_lb\_access](#input\_snicket\_labs\_remote\_lb\_access) | Allow Snicket Labs support to reach the load balancer, by adding our egress<br/>proxy's address to inbound\_cidrs.<br/><br/>It takes effect only where it would change something: the load balancer has<br/>to be internet-facing, and inbound\_cidrs has to be a real restriction<br/>already -- neither empty (the controller's own default is 0.0.0.0/0) nor<br/>open to 0.0.0.0/0 itself. So this does not put a hole in a deployment that<br/>did not narrow access in the first place.<br/><br/>Set it to false only once another support route is agreed: with no way in,<br/>a failing environment cannot be diagnosed for the customer. | `bool` | `true` | no |
| <a name="input_ssl_policy"></a> [ssl\_policy](#input\_ssl\_policy) | SSL policy for the HTTPS listener, e.g. ELBSecurityPolicy-TLS13-1-2-2021-06. Left to the controller's default when empty. | `string` | `""` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for the AWS resources the ALB controller provisions for Ingresses using<br/>this IngressClass -- the load balancer, target groups and security groups.<br/><br/>These cannot be tagged by terraform: the controller creates them, not us. Set<br/>on IngressClassParams rather than as an Ingress annotation because EKS Auto<br/>Mode's controller does not honour the standard alb.ingress.kubernetes.io<br/>annotations. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_inbound_cidrs"></a> [inbound\_cidrs](#output\_inbound\_cidrs) | CIDRs the load balancer's security group will admit, the Snicket Labs support address included where snicket\_labs\_remote\_lb\_access adds it. Empty means no restriction was set and the controller's own 0.0.0.0/0 default applies. |
| <a name="output_ingress_class_name"></a> [ingress\_class\_name](#output\_ingress\_class\_name) | Name of the IngressClass, for the platform chart's ingress.className. |
<!-- END_TF_DOCS -->
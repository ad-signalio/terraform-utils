# tf-dt-eks-network-policy

Turns on Kubernetes NetworkPolicy enforcement for an EKS Auto Mode cluster.

## Why

EKS Auto Mode **accepts NetworkPolicies but does not enforce them** until the
`kube-system/amazon-vpc-cni` ConfigMap exists with
`enable-network-policy-controller: "true"`
([AWS docs](https://docs.aws.amazon.com/eks/latest/userguide/auto-net-pol.html)).
Nothing creates that ConfigMap under Auto Mode. Without it, a chart's
NetworkPolicy (for example the remote-access egress lockdown) is stored and then
silently ignored.

## Usage

```hcl
module "network_policy" {
  source  = "git::https://github.com/ad-signalio/terraform-utils.git?ref=aws/tf-hosted-modules/tf-dt-eks-network-policy/vX.Y.Z"
  enabled = var.use_auto_mode
}
```

It needs a `kubernetes` provider that points at the cluster: the same one the
other Auto Mode modules (`tf-dt-eks-auto-mode-nodepool`,
`tf-dt-auto-mode-efs-storage-class`) use.

## Auto Mode only

On a cluster that is not in Auto Mode, the `vpc-cni` add-on owns this ConfigMap.
Set `enabled = false` there, and use `tf-dt-eks`'s `enable_network_policy`
instead.

## Before applying to a live cluster

Enforcement applies to **every NetworkPolicy already in the cluster**. Policies
that were silently ignored will start to block traffic. Run
`kubectl get networkpolicy -A` first, and check each policy allows what its
workload needs.

Verified 2026-12-09 on an Auto Mode cluster (Kubernetes 1.36): a deny-all
egress policy created before the ConfigMap was ignored, then enforced about
20 seconds after the ConfigMap was created, on the existing nodes, with no
reapply.

The NodeClass `networkPolicy` field (default `DefaultAllow`) still sets the
behaviour for pods that no policy selects. This module does not change it.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_kubernetes"></a> [kubernetes](#requirement\_kubernetes) | >= 2.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_kubernetes"></a> [kubernetes](#provider\_kubernetes) | >= 2.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [kubernetes_config_map_v1.amazon_vpc_cni](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/config_map_v1) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Turn on NetworkPolicy enforcement. Set false on clusters that are not in EKS Auto Mode: there the vpc-cni add-on owns the amazon-vpc-cni ConfigMap, and tf-dt-eks's enable\_network\_policy turns enforcement on instead. Pass the same value as tf-dt-eks's use\_auto\_mode. | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_network_policy_enforced"></a> [network\_policy\_enforced](#output\_network\_policy\_enforced) | Whether this module turned NetworkPolicy enforcement on. |
<!-- END_TF_DOCS -->

# NetworkPolicy enforcement for EKS Auto Mode.
#
# Auto Mode accepts NetworkPolicy objects but ignores them until this
# ConfigMap exists with enable-network-policy-controller set to "true".
# Nothing else creates it under Auto Mode: there is no vpc-cni add-on to
# configure, and the EKS API has no setting for it.
# https://docs.aws.amazon.com/eks/latest/userguide/auto-net-pol.html
#
# Auto Mode only. On a cluster with the vpc-cni add-on, the add-on manages
# this ConfigMap, so creating it here would fight the add-on.
#
# Turning enforcement on makes every NetworkPolicy already in the cluster
# take effect. Check for existing policies before applying to a live cluster.

resource "kubernetes_config_map_v1" "amazon_vpc_cni" {
  count = var.enabled ? 1 : 0

  metadata {
    name      = "amazon-vpc-cni"
    namespace = "kube-system"
  }

  data = {
    "enable-network-policy-controller" = "true"
  }
}

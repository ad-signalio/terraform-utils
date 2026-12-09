variable "enabled" {
  description = "Turn on NetworkPolicy enforcement. Set false on clusters that are not in EKS Auto Mode: there the vpc-cni add-on owns the amazon-vpc-cni ConfigMap, and tf-dt-eks's enable_network_policy turns enforcement on instead. Pass the same value as tf-dt-eks's use_auto_mode."
  type        = bool
  default     = true
}

variable "mws_endpoint" {
  type        = string
  default     = "https://api.mwsapis.ru"
  description = "MWS API endpoint."
}

variable "mws_token" {
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
  description = "Optional MWS IAM token. Prefer MWS_TOKEN environment variable instead of tfvars."
}

variable "service_account_authorized_key_path" {
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
  description = "Optional path to MWS service account authorized key. Prefer MWS_SERVICE_ACCOUNT_AUTHORIZED_KEY_PATH environment variable instead of tfvars."
}

variable "project" {
  type        = string
  description = "MWS project name."
}

variable "zone" {
  type        = string
  default     = "ru-central1-a"
  description = "Default MWS availability zone."
}

variable "network_name" {
  type        = string
  description = "VPC network name."
}

variable "network_internet_access" {
  type        = bool
  default     = true
  description = "Enable internet access flag on the VPC network."
}

variable "network_mtu" {
  type        = number
  default     = 1500
  description = "VPC network MTU."
}

variable "subnet_name" {
  type        = string
  description = "VPC subnet name."
}

variable "subnet_cidr" {
  type        = string
  default     = "192.168.0.0/16"
  description = "VPC subnet CIDR."
}

variable "egress_nat_name" {
  type        = string
  description = "Egress NAT gateway name."
}

variable "egress_nat_external_address_count" {
  type        = number
  default     = 1
  description = "Number of reserved external addresses used by Egress NAT."
}

variable "egress_nat_external_address_name_prefix" {
  type        = string
  description = "Prefix for reserved Egress NAT external address names."
}

variable "node_external_address_count" {
  type        = number
  default     = null
  nullable    = true
  description = "Number of reserved external addresses for worker nodes. Defaults to the total fixed node count."
}

variable "node_external_address_name_prefix" {
  type        = string
  description = "Prefix for reserved worker node external address names."
}

variable "cluster_name" {
  type        = string
  description = "Managed Kubernetes cluster name."
}

variable "cluster_display_name" {
  type        = string
  default     = null
  nullable    = true
  description = "Managed Kubernetes cluster display name."
}

variable "cluster_description" {
  type        = string
  default     = "Managed Kubernetes cluster for Agones workloads."
  description = "Managed Kubernetes cluster description."
}

variable "cluster_zone" {
  type        = string
  default     = "ru-central1-b"
  description = "Managed Kubernetes control plane zone."
}

variable "cluster_primary_endpoint_address_name" {
  type        = string
  description = "Internal address name for the Kubernetes API primary endpoint."
}

variable "cluster_public_endpoint_enabled" {
  type        = bool
  default     = true
  description = "Reserve and attach a public external address for Kubernetes API endpoint."
}

variable "cluster_public_endpoint_address_name" {
  type        = string
  default     = null
  nullable    = true
  description = "External address name for the Kubernetes API public endpoint."
}

variable "pods_cidr" {
  type        = string
  default     = "10.244.0.0/16"
  description = "Kubernetes Pods CIDR."
}

variable "services_cidr" {
  type        = string
  default     = "10.96.0.0/16"
  description = "Kubernetes Services CIDR."
}

variable "release_channel" {
  type        = string
  default     = "stable"
  description = "Managed Kubernetes release channel."
}

variable "kubernetes_version" {
  type        = string
  default     = "v1.34.1-mws.1"
  description = "Minimum Kubernetes version for cluster and node groups."
}

variable "maintenance_days" {
  type        = list(string)
  default     = ["MONDAY", "WEDNESDAY"]
  description = "Maintenance window weekdays."
}

variable "maintenance_hour" {
  type        = number
  default     = 3
  description = "Maintenance window start hour."
}

variable "maintenance_duration" {
  type        = string
  default     = "4h"
  description = "Node group maintenance duration."
}

variable "node_service_account_name" {
  type        = string
  description = "Service account name for managed Kubernetes node groups."
}

variable "default_node_vm_type_ref" {
  type        = string
  default     = "compute/vmTypes/gen-2-8"
  description = "Default VM type ref for node groups."
}

variable "default_node_image_storage_size" {
  type        = string
  default     = "20GB"
  description = "Default node image storage size."
}

variable "default_node_image_storage_iops" {
  type        = number
  default     = null
  nullable    = true
  description = "Default node image storage IOPS."
}

variable "default_node_labels" {
  type        = map(string)
  default     = {}
  description = "Labels added to every node group."
}

variable "node_groups" {
  type = map(object({
    node_count         = number
    zone               = optional(string)
    vm_type_ref        = optional(string)
    image_storage_size = optional(string)
    image_storage_iops = optional(number)
    labels             = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
    })), [])
  }))
  description = "Managed Kubernetes node groups keyed by node group name."
}

variable "create_agones_firewall_rule" {
  type        = bool
  default     = true
  description = "Create an ingress firewall rule for Agones hostPort range."
}

variable "agones_firewall_rule_name" {
  type        = string
  default     = "allow-agones-udp-7000-8000"
  description = "Agones ingress firewall rule name."
}

variable "agones_source_cidrs" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "CIDR ranges allowed to connect to Agones game servers."
}

variable "agones_destination_cidrs" {
  type        = list(string)
  default     = ["192.168.0.0/16"]
  description = "Destination CIDRs for the Agones ingress firewall rule."
}

variable "agones_proto_ports" {
  type        = list(string)
  default     = ["UDP:7000-8000"]
  description = "Protocol/port expressions for Agones game servers."
}

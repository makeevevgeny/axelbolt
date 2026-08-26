output "network_id" {
  value       = mws_vpc_network.this.id
  description = "VPC network resource ID."
}

output "network_name" {
  value       = mws_vpc_network.this.network
  description = "VPC network name."
}

output "subnet_id" {
  value       = mws_vpc_subnet.this.id
  description = "VPC subnet resource ID."
}

output "subnet_name" {
  value       = mws_vpc_subnet.this.subnet
  description = "VPC subnet name."
}

output "egress_nat_id" {
  value       = mws_vpc_egress_nat.this.id
  description = "Egress NAT resource ID."
}

output "egress_nat_external_addresses" {
  value = {
    for name, address in mws_vpc_external_address.egress_nat :
    name => {
      id         = address.metadata.id
      ip_address = address.status.ip_address
    }
  }
  description = "Reserved external addresses used by Egress NAT."
}

output "node_external_addresses" {
  value = {
    for name, address in mws_vpc_external_address.node :
    name => {
      id         = address.metadata.id
      ip_address = address.status.ip_address
    }
  }
  description = "Reserved external addresses intended for worker nodes."
}

output "cluster_id" {
  value       = mws_mk8s_cluster.this.id
  description = "Managed Kubernetes cluster resource ID."
}

output "cluster_name" {
  value       = mws_mk8s_cluster.this.cluster_name
  description = "Managed Kubernetes cluster name."
}

output "node_group_ids" {
  value = {
    for name, node_group in mws_mk8s_node_group.this :
    name => node_group.id
  }
  description = "Managed Kubernetes node group IDs."
}

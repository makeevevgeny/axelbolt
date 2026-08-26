locals {
  cluster_display_name = coalesce(var.cluster_display_name, var.cluster_name)
  total_fixed_nodes    = sum([for node_group in values(var.node_groups) : node_group.node_count])

  node_external_address_count = coalesce(var.node_external_address_count, local.total_fixed_nodes)

  node_external_address_names = toset([
    for index in range(local.node_external_address_count) :
    format("%s-%03d", var.node_external_address_name_prefix, index + 1)
  ])

  egress_nat_external_address_names = toset([
    for index in range(var.egress_nat_external_address_count) :
    format("%s-%03d", var.egress_nat_external_address_name_prefix, index + 1)
  ])
}

resource "mws_vpc_network" "this" {
  network         = var.network_name
  internet_access = var.network_internet_access
  mtu             = var.network_mtu
}

resource "mws_vpc_subnet" "this" {
  subnet  = var.subnet_name
  network = mws_vpc_network.this.network
  cidr    = var.subnet_cidr
}

resource "mws_vpc_external_address" "egress_nat" {
  for_each = local.egress_nat_external_address_names

  external_address = each.key
}

resource "mws_vpc_egress_nat" "this" {
  egress_nat = var.egress_nat_name
  network    = mws_vpc_network.this.network

  metadata = {
    display_name = var.egress_nat_name
    description  = "Egress NAT for ${var.cluster_name} Managed Kubernetes cluster."
  }

  external = {
    addresses = [
      for address in mws_vpc_external_address.egress_nat : {
        ref = address.metadata.id
      }
    ]
  }

  internal = {
    subnets = [mws_vpc_subnet.this.metadata.id]
  }
}

resource "mws_vpc_external_address" "node" {
  for_each = local.node_external_address_names

  external_address = each.key
}

resource "mws_vpc_address" "cluster_primary_endpoint" {
  address = var.cluster_primary_endpoint_address_name
  network = mws_vpc_network.this.network
  subnet  = mws_vpc_subnet.this.metadata.id
}

resource "mws_vpc_external_address" "cluster_public_endpoint" {
  count = var.cluster_public_endpoint_enabled ? 1 : 0

  external_address = coalesce(var.cluster_public_endpoint_address_name, "${var.cluster_name}-public-endpoint")
}

resource "mws_iam_service_account" "node" {
  service_account = var.node_service_account_name
}

resource "mws_mk8s_cluster" "this" {
  availability = {
    zonal_ha = {
      zone = var.cluster_zone
    }
  }

  cluster_name = var.cluster_name

  metadata = {
    display_name = local.cluster_display_name
    description  = var.cluster_description
  }

  network = {
    pods_cidr     = var.pods_cidr
    services_cidr = var.services_cidr
    primary_endpoint = {
      ref = mws_vpc_address.cluster_primary_endpoint.id
    }
    public_endpoint = var.cluster_public_endpoint_enabled ? {
      ref = mws_vpc_external_address.cluster_public_endpoint[0].metadata.id
    } : null
  }

  version_control = {
    release_channel = var.release_channel
    maintenance_window = {
      weekly = {
        days = var.maintenance_days
        hour = var.maintenance_hour
      }
    }
    version = var.kubernetes_version
  }
}

resource "mws_mk8s_node_group" "this" {
  for_each = var.node_groups

  cluster_name    = mws_mk8s_cluster.this.cluster_name
  node_group_name = each.key

  service_account = {
    ref = mws_iam_service_account.node.metadata.id
  }

  subnet = {
    ref = mws_vpc_subnet.this.metadata.id
  }

  vm_type = {
    ref = coalesce(each.value.vm_type_ref, var.default_node_vm_type_ref)
  }

  scale = {
    fixed = each.value.node_count
  }

  rollout_strategy = {
    max_surge       = 1
    max_unavailable = 0
  }

  version_control = {
    auto_update = true
    version     = var.kubernetes_version
    maintenance_window = {
      weekly = {
        days     = var.maintenance_days
        hour     = var.maintenance_hour
        duration = var.maintenance_duration
      }
    }
  }

  image_storage_size = coalesce(each.value.image_storage_size, var.default_node_image_storage_size)
  image_storage_iops = each.value.image_storage_iops != null ? each.value.image_storage_iops : var.default_node_image_storage_iops

  labels = [
    for key, value in merge(var.default_node_labels, each.value.labels) : {
      key   = key
      value = value
    }
  ]

  taints = each.value.taints
  zone   = coalesce(each.value.zone, var.zone)
}

resource "mws_vpc_firewall_rule" "agones_udp" {
  count = var.create_agones_firewall_rule ? 1 : 0

  metadata = {
    display_name = var.agones_firewall_rule_name
    description  = "Allow Agones game server UDP hostPort range."
  }

  firewall_rule = var.agones_firewall_rule_name
  network       = mws_vpc_network.this.network
  priority      = 1000
  direction     = "INGRESS"
  action        = "ALLOW"

  source = {
    spec = {
      cidrs = var.agones_source_cidrs
    }
  }

  destination = {
    spec = {
      cidrs = var.agones_destination_cidrs
    }
  }

  proto_ports = var.agones_proto_ports
  active      = true
}

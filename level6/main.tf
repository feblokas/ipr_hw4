terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
}

provider "hcloud" {}

resource "hcloud_network" "om_nom" {
  name     = "hw-network"
  ip_range = "10.0.0.0/16"
}

resource "hcloud_network_subnet" "nibble_nom" {
  network_id   = hcloud_network.om_nom.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.0.0/16"
}

resource "hcloud_ssh_key" "main" {
  name       = "hw-key"
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKfZomykKksrX8ZUdHkPVsPd2bAiKdEMVURP6dfNSkwi feblokas@febarch"
}


resource "hcloud_firewall" "main" {
  name = "hw-firewall"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["2.29.159.209/32"]
  }
}

resource "hcloud_server" "node1" {
  name         = "node1"
  image        = "ubuntu-24.04"
  server_type  = "cx23"
  location     = "hel1"
  ssh_keys     = [hcloud_ssh_key.main.id]
  firewall_ids = [hcloud_firewall.main.id]
  public_net {
    ipv4_enabled = true
    ipv6_enabled = false
  }
  network {
    subnet_id = hcloud_network_subnet.nibble_nom.id
    ip        = "10.0.0.2"
    alias_ips = []
  }
}

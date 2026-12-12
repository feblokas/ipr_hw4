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

resource "hcloud_server" "node1" {
  name        = "node1"
  image       = "ubuntu-24.04"
  server_type = "cx23"
  location    = "hel1"
  user_data   = file("init.sh")

  public_net {
    ipv4_enabled = false
    ipv6_enabled = false
  }

  network {
    subnet_id = hcloud_network_subnet.nibble_nom.id
    ip        = "10.0.0.3"
    alias_ips = []
  }
}

resource "hcloud_server" "node2" {
  name        = "node2"
  image       = "ubuntu-24.04"
  server_type = "cx23"
  location    = "hel1"
  user_data   = file("init.sh")

  public_net {
    ipv4_enabled = false
    ipv6_enabled = false
  }

  network {
    subnet_id = hcloud_network_subnet.nibble_nom.id
    ip        = "10.0.0.4"
    alias_ips = []
  }
}




resource "hcloud_load_balancer" "omnom_balancer" {
  name               = "balancer"
  load_balancer_type = "lb11"
  location           = "hel1"

  algorithm {
    type = "round_robin"
  }
}

resource "hcloud_load_balancer_network" "attachment" {
  load_balancer_id = hcloud_load_balancer.omnom_balancer.id
  subnet_id        = hcloud_network_subnet.nibble_nom.id
  ip               = "10.0.0.2"
}

resource "hcloud_load_balancer_target" "target1" {
  type             = "server"
  load_balancer_id = hcloud_load_balancer.omnom_balancer.id
  server_id        = hcloud_server.node1.id
  use_private_ip   = true

  depends_on = [hcloud_load_balancer_network.attachment]
}

resource "hcloud_load_balancer_target" "target2" {
  type             = "server"
  load_balancer_id = hcloud_load_balancer.omnom_balancer.id
  server_id        = hcloud_server.node2.id
  use_private_ip   = true

  depends_on = [hcloud_load_balancer_network.attachment]
}

resource "hcloud_load_balancer_service" "omnom_balancer_service" {
  load_balancer_id = hcloud_load_balancer.omnom_balancer.id
  protocol         = "http"
  listen_port      = 80
  destination_port = 80

  health_check {
    protocol = "http"
    port     = 80
    interval = 10
    timeout  = 5
    retries  = 3

    http {
      path         = "/"
      status_codes = ["200"]
    }
  }
}

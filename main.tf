terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

variable "project_id" {
  type        = string
  description = "ID do projeto Google Cloud com faturamento ativo"
}
variable "zone" {
  type    = string
  default = "us-central1-a"
}

provider "google" {
  project = var.project_id
  zone    = var.zone
}

resource "random_id" "suffix" {
  byte_length = 4
}
resource "random_password" "panel" {
  length  = 36
  upper   = false
  lower   = true
  numeric = true
  special = false
}
locals {
  name   = "pega-oferta-${random_id.suffix.hex}"
  region = join("-", slice(split("-", var.zone), 0, 2))
}

resource "google_compute_network" "network" {
  name                    = local.name
  auto_create_subnetworks = false
}
resource "google_compute_subnetwork" "subnet" {
  name          = local.name
  region        = local.region
  network       = google_compute_network.network.id
  ip_cidr_range = "10.42.0.0/24"
}
resource "google_compute_address" "public" {
  name   = local.name
  region = local.region
}
resource "google_compute_firewall" "web" {
  name          = "${local.name}-web"
  network       = google_compute_network.network.name
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  target_tags   = [local.name]
  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
}
resource "google_compute_instance" "app" {
  name         = local.name
  machine_type = "e2-medium"
  zone         = var.zone
  tags         = [local.name]
  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 30
    }
  }
  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
    access_config {
      nat_ip = google_compute_address.public.address
    }
  }
  metadata = {
    "block-project-ssh-keys" = "true"
    "pega-painel-senha"      = random_password.panel.result
  }
  metadata_startup_script = <<-SCRIPT
    #!/bin/bash
    set -euo pipefail
    M=http://metadata.google.internal/computeMetadata/v1
    getmeta() { curl -fsS -H 'Metadata-Flavor: Google' "$M/$1"; }
    IP="$(getmeta instance/network-interfaces/0/access-configs/0/external-ip)"
    HOST="$${IP//./-}.sslip.io"
    SENHA="$(getmeta instance/attributes/pega-painel-senha)"
    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT
    curl -fsSL 'https://raw.githubusercontent.com/aetherdev00/pega-oferta-google-cloud-teste/4e42443868836a6269a8ac4368e003a7321dbda7/app.tar.gz' -o "$TMP/app.tar.gz"
    echo 'acbc8fa0083ee60508e17913d030fc359101312820e022bfe580e9f5394f3f48  '"$TMP/app.tar.gz" | sha256sum -c -
    echo '${filebase64("${path.module}/provisionar-vm.sh")}' | base64 -d > "$TMP/provisionar.sh"
    bash "$TMP/provisionar.sh" "$TMP/app.tar.gz" "$HOST" "$SENHA"
    unset SENHA
  SCRIPT
  depends_on              = [google_compute_firewall.web]
}
output "painel" {
  value = "https://${replace(google_compute_address.public.address, ".", "-")}.sslip.io/instalar"
}
output "usuario" {
  value = "cliente"
}
output "senha_painel" {
  value     = random_password.panel.result
  sensitive = true
}

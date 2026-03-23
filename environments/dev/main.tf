resource "google_service_account" "example_instance" {
  account_id   = "example-instance-sa"
  display_name = "Example Instance Service Account"
  project      = var.gcp.project
}

resource "google_project_iam_member" "example_instance_logging" {
  project = var.gcp.project
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.example_instance.email}"
}

resource "google_project_iam_member" "example_instance_monitoring" {
  project = var.gcp.project
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.example_instance.email}"
}

resource "google_compute_instance" "example" {
  name                      = "example-instance"
  project                   = var.gcp.project
  zone                      = "${var.gcp.region}-a"
  machine_type              = "e2-micro"
  allow_stopping_for_update = true
  tags                      = ["allow-ssh"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = "default"
    access_config {
      // Ephemeral external IP
    }
  }

  service_account {
    email  = google_service_account.example_instance.email
    scopes = ["cloud-platform"]
  }
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "allow-iap-ssh"
  project = var.gcp.project
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  # IAP TCP forwarding IP range
  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["allow-ssh"]
}

resource "google_compute_firewall" "allow_icmp" {
  name    = "allow-icmp"
  project = var.gcp.project
  network = "default"

  allow {
    protocol = "icmp"
  }

  source_ranges = ["10.128.0.0/9"]
}

resource "google_project_iam_audit_config" "all_services" {
  project = var.gcp.project
  service = "allServices"

  audit_log_config {
    log_type = "ADMIN_READ"
  }

  audit_log_config {
    log_type = "DATA_READ"
  }

  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

# ─── Administrative Tunneling via Google IAP ──────────────────────────────────
# Permits secure administrative access (SSH/RDP) only via Google Identity-Aware Proxy.
# No public IPs or open port 22/3389 rules are exposed to the public internet.
resource "google_compute_firewall" "allow_iap" {
  name      = "${var.project_name}-${var.environment}-allow-iap-ingress"
  network   = google_compute_network.this.name
  direction = "INGRESS"
  priority  = 100

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["iap-managed"]

  allow {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }
}

# ─── Public Web Traffic Ingress ───────────────────────────────────────────────
resource "google_compute_firewall" "allow_public_web" {
  name      = "${var.project_name}-${var.environment}-allow-public-web"
  network   = google_compute_network.this.name
  direction = "INGRESS"
  priority  = 200

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["public-load-balancer"]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
}

# ─── Ingress Rules for Isolated Databases ─────────────────────────────────────
# Allow app nodes in private subnets to reach database engines (MySQL, PG, MSSQL)
resource "google_compute_firewall" "allow_db_from_private" {
  name      = "${var.project_name}-${var.environment}-allow-db-from-private"
  network   = google_compute_network.this.name
  direction = "INGRESS"
  priority  = 300

  source_ranges = [var.private_subnet_cidr]
  target_tags   = ["database"]

  allow {
    protocol = "tcp"
    ports    = ["1433", "5432", "3306"]
  }
}

# ─── Egress Deny Rules (Zero-Egress Database Subnet) ──────────────────────────
# Deny database nodes from sending outbound connections to the internet.
resource "google_compute_firewall" "deny_db_egress_internet" {
  name      = "${var.project_name}-${var.environment}-deny-db-egress-internet"
  network   = google_compute_network.this.name
  direction = "EGRESS"
  priority  = 1000

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["database"]

  deny {
    protocol = "all"
  }
}

# Ensure database nodes can still egress internally within the private subnet to respond to queries
resource "google_compute_firewall" "allow_db_egress_private" {
  name      = "${var.project_name}-${var.environment}-allow-db-egress-private"
  network   = google_compute_network.this.name
  direction = "EGRESS"
  priority  = 900

  destination_ranges = [var.private_subnet_cidr]
  target_tags        = ["database"]

  allow {
    protocol = "all"
  }
}

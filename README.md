# Google Cloud Super Secure VPC Terraform Module

This repository contains a modular Terraform configuration to provision a highly secure Virtual Private Cloud (VPC) network in Google Cloud Platform (GCP). It follows standard GCP security guidelines for custom networking, subnet isolation, Identity-Aware Proxy (IAP) administrative jump-box routing, Private Google Access (PGA), restrictive stateful firewalls, Customer-Managed Encryption Keys (CMEK), and secure log storage.

---

## ─── Security Controls & Architecture ───────────────────────────────

```mermaid
graph TD
    subgraph VPC [Secure GCP VPC Network - Custom Mode]
        subgraph Public_Subnet [Public Subnet - Load Balancers/Cloud Router]
            Router[Cloud Router]
            NAT[Cloud NAT]
            FW_Public[Public Firewall Rules]
        end

        subgraph Private_Subnet [Private Subnet - Workloads]
            PGA[Private Google Access Enabled]
            Compute[Compute Engine / GKE Nodes]
            FW_Private[Private Firewall Rules]
        end

        subgraph Database_Subnet [Database Subnet - Isolated]
            SQL[Cloud SQL / Backend Services]
            FW_DB[Database Firewall Rules - Egress Denied to Internet]
        end
    end

    Internet((Public Internet)) <--> GCLB[Cloud Load Balancer]
    GCLB <--> Private_Subnet
    Private_Subnet --> Router
    Router --> NAT
    NAT --> Internet

    %% Secure administrative access
    IAP[Google IAP IP Range: 35.235.240.0/20] -.-> |Secure Tunneling - Port 22/3389| Compute
    Compute --> SQL

    %% Logging & Storage
    VPC -.-> FlowLogs[VPC Flow Logs]
    FlowLogs -.-> Storage[Encrypted Cloud Storage Bucket]
```

### Core Security Design:
1.  **Custom Mode VPC**:
    *   Automatic subnet creation is disabled (`auto_create_subnetworks = false`) to prevent default routes and wide IP range allocations across all GCP regions.
2.  **Tiered Subnet Zoning**:
    *   **Public Subnet**: For load balancers and Cloud Router NAT Gateways.
    *   **Private Subnet**: For application compute workloads (Compute Engine, GKE). Egress is handled outbound-only via Cloud NAT.
    *   **Database Subnet**: For stateful databases. It has no routes to the internet or NAT Gateways, blocking external exfiltration paths.
3.  **Private Google Access (PGA)**:
    *   Enabled (`private_ip_google_access = true`) on all subnets. This permits virtual machines with only private IP addresses to securely query Google APIs (Cloud Storage, Secret Manager, Cloud KMS, BigQuery) without traffic exiting to the public internet.
4.  **Network Firewalls (Least Privilege)**:
    *   **Public Ingress Firewall**: Allows external HTTP/HTTPS (ports 80/443) only for resources marked with specific load-balancer tags.
    *   **IAP Access Ingress**: Permits secure administration (SSH/RDP) strictly from Google Identity-Aware Proxy (IAP) CIDR range `35.235.240.0/20`. VMs do not need public IP addresses or open public SSH ports.
    *   **Database Ingress/Egress**: Allows SQL/PostgreSQL/MySQL ingress strictly from the private subnet range, and blocks all egress to the public internet (`0.0.0.0/0`).
5.  **Audited Traffic Logs**:
    *   VPC Flow Logs are enabled on all subnets, with configurable sampling rates and interval cycles.
    *   Logs are archived in a highly secure, encrypted Cloud Storage bucket.
6.  **Customer-Managed Encryption Keys (CMEK)**:
    *   Includes a regional Cloud KMS KeyRing and CryptoKey with automatic 90-day rotation, used to encrypt log buckets, database volumes, and VM disks.
    *   Enforces uniform bucket-level access and blocks all public access to log storage.

---

## ─── Getting Started ────────────────────────────────────────────────

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/downloads) (>= 1.5.0)
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) installed and authenticated:
  ```bash
  gcloud auth application-default login
  ```

### File Structure
- `providers.tf`: Google and Google-Beta provider declarations.
- `variables.tf`: Input configurations (project ID, regions, subnet CIDRs).
- `main.tf`: VPC network, subnets, Cloud Router, and Cloud NAT configurations.
- `firewalls.tf`: Restrictive ingress and egress firewall rules.
- `kms.tf`: Cloud KMS KeyRing and CMEK storage integrations.
- `logs.tf`: Cloud Storage bucket setup for Flow Log archival.
- `outputs.tf`: Exports VPC IDs, subnets, and KMS key IDs.

### Usage

1.  **Initialize the configuration**:
    ```bash
    terraform init
    ```

2.  **Plan the deployment**:
    ```bash
    terraform plan -var="project_id=YOUR_PROJECT_ID" -var="region=asia-south1"
    ```

3.  **Apply and provision**:
    ```bash
    terraform apply -var="project_id=YOUR_PROJECT_ID" -var="region=asia-south1"
    ```

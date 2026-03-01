# GCP Secure Auto-Scaling Architecture

A robust, enterprise-grade cloud computing implementation demonstrating elastic auto-scaling and strict security perimeters on Google Cloud Platform (GCP). 

This project goes beyond spinning up a simple virtual machine by utilizing **Instance Templates** and **Managed Instance Groups (MIGs)** to create a highly available, fault-tolerant web architecture. It enforces a "Defense in Depth" network strategy and automated workload-based scaling.

## 🏗️ Architecture Overview

<img width="1024" height="559" alt="image" src="https://github.com/user-attachments/assets/21d835c1-bdc6-48f2-83f7-1a9a67f9cc3a" />


The architecture is designed to handle fluctuating web traffic dynamically while ensuring administrative access remains isolated from the public internet.

### Key Features
* **Stateless Compute Blueprint:** Utilizes an immutable Instance Template with an embedded bash startup script for zero-touch provisioning of Apache web servers.
* **Elastic Auto-Scaling:** A Managed Instance Group monitors CPU utilization, automatically provisioning new instances when load exceeds 60%, and scaling in when demand subsides.
* **Defense in Depth Security:** * Replaces default Compute Engine permissions with a custom, restricted Identity and Access Management (IAM) Service Account.
  * Disables default open SSH access.
  * Mandates administrative tunneling exclusively through Google's Identity-Aware Proxy (IAP).
* **Cost Optimization:** Implements "Scale to Zero" capabilities to preserve the architectural framework without incurring idle compute charges.

---

## 🛠️ Technology Stack
* **Cloud Provider:** Google Cloud Platform (GCP)
* **Compute:** Compute Engine, Instance Templates, Managed Instance Groups (MIGs)
* **Networking:** Virtual Private Cloud (VPC), Cloud Firewalls, Identity-Aware Proxy (IAP)
* **Security:** IAM Custom Service Accounts
* **Automation:** Bash (Startup Scripts)
* **Testing:** `stress` workload generator

---

## 🚀 Implementation Guide

If you wish to replicate this environment, follow these steps in your GCP Console.

### Phase 1: Security Foundation
1. **IAM Configuration:** Create a custom service account (e.g., `web-app-sa`) granting only the permissions necessary for logging and metric reporting (Principle of Least Privilege).
2. **VPC Firewall Rules:**
   * Delete the inherently insecure `default-allow-ssh` rule.
   * Create `allow-ssh-iap`: Allow TCP port 22 strictly from the GCP IAP IP range (`35.235.240.0/20`).
   * Create `allow-http-web`: Allow TCP port 80 from `0.0.0.0/0`, applied exclusively via the network tag `allow-web`.

### Phase 2: Compute Infrastructure
1. **Create an Instance Template (`web-app-template-v1`):**
   * **Machine Type:** `e2-micro` (ideal for controlled load testing).
   * **Networking:** Attach the `allow-web` network tag.
   * **Security:** Attach the custom `web-app-sa` service account.
   * **Automation:** Inject the following startup script to provision the server on boot:
     ```bash
     #!/bin/bash
     apt-get update
     apt-get install -y apache2 stress
     systemctl start apache2
     systemctl enable apache2
     echo "<html><body><h1>Auto-Scaled Web Server Running</h1></body></html>" > /var/www/html/index.html
     ```

2. **Deploy the Managed Instance Group (`web-app-mig`):**
   * Link to the previously created Instance Template.
   * **Autoscaling Policy:** Target CPU utilization of `60%`.
   * **Capacity:** Minimum 1 instance, Maximum 3 instances.
   * **Initialization Period:** 60 seconds.

---

## 🧪 Validation and Testing (Simulating Load)

To verify the auto-scaler, you must trigger an artificial CPU spike.

1. Navigate to **Compute Engine > VM Instances**.
2. Securely connect to the active instance via the **SSH** button (tunneled via IAP).
3. Execute the stress test to maximize the CPU for 5 minutes:
   ```bash
   stress --cpu 4 --timeout 300

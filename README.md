# Production-Grade Terraform Remote Backend

## 📖 Project Overview

This project solves the "Chicken and Egg" problem of Infrastructure as Code: **How do you use Terraform to manage the state file that tracks your infrastructure?**

By default, Terraform stores state locally (`terraform.tfstate`), which is dangerous for teams and production environments (risk of data loss, no locking, no collaboration). This project bootstraps a secure **Remote Backend** on AWS using S3 for storage and DynamoDB for state locking.

## 🏗 Architecture

The infrastructure consists of two critical components:

1. **AWS S3 Bucket:** Stores the `terraform.tfstate` file.
* *Features:* Versioning enabled (for rollback/recovery) and Server-Side Encryption (AES-256) for security.


2. **AWS DynamoDB Table:** Handles **State Locking**.
* *Features:* Uses a `LockID` primary key to prevent two developers (or CI/CD pipelines) from running `terraform apply` simultaneously and corrupting the state.



## 🚀 The "Chicken and Egg" Strategy

Since Terraform cannot store its state in an S3 bucket that doesn't exist yet, this project uses a **Two-Pass Deployment** strategy:

1. **Pass 1 (Local State):** Terraform is initialized locally to provision the S3 Bucket and DynamoDB Table. The state file is temporarily stored on the local machine.
2. **Pass 2 (Migration):** A `backend "s3"` block is added to the code. Terraform is re-initialized, and the local state is automatically migrated to the new S3 bucket.

## 🛠️ Prerequisites

* **Terraform** (v1.0+)
* **AWS CLI** (configured with Administrator credentials)
* **Ubuntu/Linux Environment**

## 💻 Usage Guide

### 1. Initialize & Provision (Pass 1)

First, comment out the `backend "s3"` block in `main.tf` if it exists. Then run:

```bash
terraform init
terraform apply

```

* **Output:** Creates the S3 Bucket (`joy-tf-state-2026`) and DynamoDB Table (`terraform-locks`).

### 2. Migrate to Remote (Pass 2)

Uncomment or add the backend configuration in `main.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "joy-tf-state-2026"
    key            = "global/s3/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

```

Then, force the migration:

```bash
terraform init

```

* **Prompt:** Terraform will ask: *"Do you want to copy existing state to the new backend?"*
* **Action:** Type `yes`.

### 3. Verify

Delete the local `terraform.tfstate` file. Run a plan to ensure Terraform can read from S3:

```bash
rm terraform.tfstate
terraform plan

```

If successful, Terraform will refresh the state from S3 and show `No changes`.

## 🧠 Key Concepts Learned

* **State Locking:** Preventing race conditions in IaC.
* **State Migration:** Moving state from local to cloud without downtime.
* **S3 Security:** Encryption at rest and versioning for disaster recovery.
* **Bootstrapping:** Using Terraform to manage Terraform's own infrastructure.


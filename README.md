# GCP GenAI Platform — Terraform Monorepo

> **Portfolio showcase.** This repository is an anonymised version of production Terraform infrastructure originally built for a confidential client. All project IDs, organisation names, and credential references have been replaced with generic placeholders. The architecture, patterns, and engineering decisions are real.

---

## Overview

This monorepo consolidates the Terraform code for **five independent GCP microservices** that together form a production-grade **GenAI agent platform** on Google Cloud. Each microservice was originally maintained in its own repository; this repo merges them into a single, coherently managed workspace and resolves the resulting Terraform state drift.

The platform powers two conversational AI agents — a **customer-facing shopping assistant** and a **dealer-facing advisory agent** — both built on **Vertex AI Agent Engine (Reasoning Engines)** and deployed via **Cloud Run**.

---

## Architecture

```
environments/
└── dev/
    ├── main.tf              # Root module — wires all child modules together
    ├── variables.tf         # All input variable declarations
    ├── terraform.tfvars.example  # Safe, anonymised example values
    ├── moved.tf             # State drift reconciliation — API services
    └── shopping_moved.tf    # State drift reconciliation — shopping agents

modules/
├── service-api/             # Reusable Cloud Run API service + Cloud Run Jobs + Scheduler
├── gateway-pair/            # Dual-gateway (customer + dealer) Cloud Run services
├── shopping-agent/          # Vertex AI agent + BigQuery telemetry pipeline
├── agent-engines/           # Vertex AI Reasoning Engine provisioning + CI/CD triggers
└── service-gateway/         # Standalone Cloud Run service gateway
```

### High-Level Service Map

```
┌─────────────────────────────────────────────────────────┐
│                      GCP Project                        │
│                                                         │
│  ┌──────────────┐    ┌──────────────┐                  │
│  │  Customer    │    │   Dealer     │   gateway-pair   │
│  │  Gateway     │    │   Gateway    │   module         │
│  │ (Cloud Run)  │    │ (Cloud Run)  │                  │
│  └──────┬───────┘    └──────┬───────┘                  │
│         │                  │                           │
│         └────────┬─────────┘                           │
│                  ▼                                      │
│  ┌───────────────────────────────┐                     │
│  │   Vertex AI Reasoning Engine   │  agent-engines     │
│  │   (Agent Builder / ADK)        │  module            │
│  └───────┬──────────────┬────────┘                     │
│           │              │                              │
│     ┌─────┘        ┌─────┘                             │
│     ▼               ▼                                  │
│  ┌──────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Primary  │  │   Dealer     │  │   Vehicle    │     │
│  │  Search  │  │   Search     │  │   Lookup     │     │
│  │   API    │  │    API       │  │    API       │     │
│  └──────────┘  └──────────────┘  └──────────────┘     │
│                    service-api module (×3)              │
│                                                         │
│  ┌──────────────────────────────────────────────┐      │
│  │  BigQuery Telemetry Pipeline                  │      │
│  │  Cloud Logging → Logging Bucket → BQ Dataset  │      │
│  │  (shopping-agent module)                      │      │
│  └──────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────┘
```

---

## Modules

### `modules/service-api`
Generic, reusable Cloud Run v2 service module. Provisions:
- **Cloud Run v2 Service** with Secret Manager-backed environment variables
- **Cloud Run v2 Job** for scheduled data refresh tasks (e.g. DB seeding, embeddings)
- **Cloud Scheduler** to trigger jobs on a cron schedule
- **Secret Manager** secrets with dynamic `for_each` — avoids repetitive resource blocks
- **Artifact Registry** repository for container images
- **Cloud Build trigger** connected to GitHub for CI/CD

### `modules/gateway-pair`
Provisions a matched pair of API gateways (customer-facing + dealer-facing) as a single logical unit:
- Two **Cloud Run v2 Services** sharing one Artifact Registry repository
- **Google Cloud Model Armor** integration for LLM safety guardrails
- **reCAPTCHA Enterprise** bot protection
- **Firestore** database for session state
- **BigQuery** analytics dataset
- **Cloud Build** trigger for shared gateway container image

### `modules/shopping-agent`
Full infrastructure stack for a Vertex AI-powered shopping agent:
- **Service Account** with scoped IAM roles for Vertex AI, Discovery Engine, Speech API, etc.
- **Secret Manager** secrets (JWT, API keys)
- **GCS bucket** for structured agent logs
- **BigQuery** analytics dataset with partitioned tables (`turns`, `feedback`, BigQuery views)
- **BigQuery** telemetry dataset with **Cloud Logging linked dataset** for GenAI telemetry
- **Cloud Logging sink** routing `gen_ai.client.inference.operation.details` logs to a dedicated logging bucket
- **BigQuery Connection** (Cloud Resource) granting BQ access to the GCS logs bucket
- **Cloud Build trigger** for automated agent deployment

### `modules/agent-engines`
Provisions **Vertex AI Reasoning Engines** (Agent Engine / Agent Builder):
- Registers reasoning engine resources in `us-central1`
- Creates **Cloud Build triggers** to deploy agent code on push to the configured branch
- Wires agent service accounts and log bucket outputs from the `shopping-agent` module

### `modules/service-gateway`
Lightweight Cloud Run v2 service module for a standalone HTTP gateway, used as a routing/proxy layer.

---

## Key Engineering Highlights

### 1. Monorepo Consolidation
Five independently-managed Terraform repositories were merged into this single workspace. Each service that previously had its own `provider`, `backend`, and resource blocks now shares common configuration via reusable modules with `for_each` iteration.

### 2. Terraform State Drift Resolution
Merging the repos required refactoring resource addresses (e.g. `google_secret_manager_secret.api_key` → `google_secret_manager_secret.secrets["api_key"]`). Rather than destroying and recreating live infrastructure, **35+ `moved {}` blocks** were written across `moved.tf` and `shopping_moved.tf` to migrate the Terraform state in-place with zero downtime.

### 3. Dynamic `for_each` Module Patterns
All repeatable infrastructure (secrets, IAM bindings, Cloud Run services) uses `for_each` over input maps, keeping modules DRY and the environment configuration entirely data-driven via `terraform.tfvars`.

### 4. BigQuery + Cloud Logging Telemetry Pipeline
The `shopping-agent` module provisions a full observability stack: GenAI inference logs flow from **Cloud Logging → dedicated Logging Bucket → BigQuery Linked Dataset**, enabling SQL-queryable AI telemetry without manual export jobs.

### 5. Google Cloud Model Armor
The gateway-pair module integrates **Model Armor** (Google's LLM guardrail service) to enforce content safety policies on agent responses — an early adoption of a then-preview GCP service.

### 6. Vertex AI Reasoning Engine (Agent Engine)
The `agent-engines` module uses `google_vertex_ai_reasoning_engine` resources to register and manage **Vertex AI Agent Engine** deployments, enabling version-controlled, Terraform-managed AI agent lifecycle management.

---

## Repository Structure

```
.
├── .gitignore
├── .terraform.lock.hcl
├── providers.tf                          # Root provider (google)
├── versions.tf                           # Provider version constraints
├── variables.tf                          # All root variable declarations
├── outputs.tf                            # Root outputs
│
├── environments/
│   └── dev/
│       ├── main.tf                       # Instantiates all modules
│       ├── variables.tf                  # Dev-environment variables
│       ├── versions.tf                   # Backend + provider version pins
│       ├── outputs.tf                    # Dev environment outputs
│       ├── moved.tf                      # State migration — API services
│       ├── shopping_moved.tf             # State migration — shopping agents
│       └── terraform.tfvars.example      # ← Copy to terraform.tfvars and fill in
│
└── modules/
    ├── service-api/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── gateway-pair/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── shopping-agent/
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   ├── recaptcha.tf
    │   ├── telemetry_tables.tf
    │   └── embedded/                     # BigQuery schema JSON files
    ├── agent-engines/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── service-gateway/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| IaC | Terraform ≥ 1.9 |
| Cloud Provider | Google Cloud Platform (GCP) |
| Compute | Cloud Run v2 |
| AI / ML | Vertex AI Agent Engine (Reasoning Engines), Discovery Engine |
| Data | BigQuery, Cloud Logging, Cloud Storage |
| Security | Secret Manager, Model Armor, reCAPTCHA Enterprise, IAM |
| CI/CD | Cloud Build (GitHub-connected triggers) |
| Auth | Azure AD (OIDC), JWT, API keys |
| Messaging | Firestore (session state) |
| Scheduling | Cloud Scheduler |

---

## Getting Started

### Prerequisites
- Terraform ≥ 1.9
- `gcloud` CLI authenticated (`gcloud auth application-default login`)
- A GCP project with billing enabled
- GitHub connection configured in Cloud Build

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/ajitraidits9878/terraform-gcp-genai-platform.git
cd terraform-gcp-genai-platform

# 2. Copy and fill in the example tfvars
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
# Edit terraform.tfvars with your real GCP project ID and values

# 3. Initialise Terraform
cd environments/dev
terraform init

# 4. Plan
terraform plan

# 5. Apply
terraform apply
```

> **Note:** `terraform.tfvars` is in `.gitignore` and must never be committed. It contains real project IDs and API keys.

---

## State Management Notes

If you are migrating existing GCP resources into this workspace (as was done in the original project), the `moved.tf` and `shopping_moved.tf` files provide reference examples of how to reconcile state drift using Terraform's `moved {}` block without destroying live infrastructure.

---

## License

MIT — feel free to use this as a reference for structuring your own GCP Terraform workspaces.

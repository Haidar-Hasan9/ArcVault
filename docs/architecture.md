# ArcVault Triage Pipeline – Architecture

## System Overview

A cloud‑native, agent‑assisted intake automation built on **n8n** (self‑hosted via Docker), triggered by a webhook that simulates inbound customer requests. Each request is classified, enriched, and routed to simulated downstream queues using **Groq’s fast LLM inference**.

## Data Flow

1.  **Ingestion** – A POST webhook receives `{source, message}`. n8n extracts both fields.
2.  **AI Classification & Enrichment** – A single call to `llama-3.1-8b-instant` via Groq classifies the message, assigns priority/confidence, extracts entities, writes a summary, and determines the routing destination.
3.  **Processing** – A JavaScript Code node parses the LLM’s JSON, normalizes the confidence score, applies escalation rules, and enriches the record with a timestamp.
4.  **Routing** – A Switch node splits the flow into:
      - **Normal Queue** → `https://webhook.site/ccbac63f-cf08-4c20-a7b9-ce3f173a492a` (for standard requests) [1]
      - **Escalation Queue** → `https://webhook.site/3b001910-80a5-4ae9-8a30-c4fa062c5983` (for flagged requests) [2]
5.  **Output** – Each record is POSTed as JSON to the appropriate webhook.site inbox, simulating a live downstream system.

## Routing Logic

| LLM Classification | Destination Queue | Example |
|-------------------|-------------------|--------|
| Bug Report | Engineering | 403 login error |
| Feature Request | Product | Bulk export for audit logs |
| Billing Issue | Billing | Overcharge on invoice |
| Technical Question | IT/Security | SSO/Okta setup |
| Incident/Outage | Engineering | Dashboard down for multiple users |

The LLM sets `routing_destination` directly, based on rules given in the prompt. This was a deliberate choice to keep the workflow simple; in production, routing would be decoupled into a Code node to audit and override LLM decisions.

## Escalation Logic

A record is flagged for human review if **any** of the following is true:

-   **Confidence score < 70%** (low‑confidence LLM output)
-   **Keyword match:** Contains “outage,” “down for all users,” “multiple users affected,” “billing error,” or billing‑related terms like “invoice,” “charge,” “contract rate,” “overcharged,” “wrong charge”

Escalated records go to a separate webhook.site inbox, simulating a human‑review queue. The threshold of 70% and the keyword list were chosen conservatively to minimise false negatives for critical issues.

## Production‑Scale Changes

-   **Queue & storage:** Replace webhook.site with a persistent message queue (e.g., RabbitMQ, Kafka) and a DB (PostgreSQL) for record keeping.
-   **Retry & error handling:** Add exponential backoff, dead‑letter queues, and alerts for failed LLM calls.
-   **Latency:** Groq already provides sub‑second inference. Caching common request patterns (e.g., outage reports) would reduce API calls.
-   **Security:** Encrypt PII (account IDs, invoice numbers) at rest; add API authentication beyond the simple webhook.
-   **Cost:** Use a cheaper model (e.g., `llama-3.2-3b`) for simple classification; reserve larger models for complex enrichment. Batch processing during off‑peak hours.

## Phase 2 (One More Week)

-   **Multi‑channel ingestion:** Email parser, web form connector, Slack integration.
-   **Feedback loop:** Allow receiving teams to correct misclassifications; feed corrections back as few‑shot examples.
-   **Dashboard & analytics:** Track triage accuracy, response times, and escalation rates.
-   **Multi‑language support:** Add language detection and translation for global teams.
-   **Human‑in‑the‑loop UI:** A simple review screen for escalated items, integrated into the workflow.

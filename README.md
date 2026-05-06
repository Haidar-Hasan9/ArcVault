# ArcVault AI Intake & Triage Pipeline

## Project Overview
The **ArcVault AI Intake & Triage Pipeline** is an automated agentic workflow designed to streamline the processing of unstructured customer communications for a B2B software company. By leveraging Large Language Models (LLMs), the system automatically ingests raw messages from various sources (email, web forms, support portals), classifies them by category and priority, enriches the data with key entities, and routes them to the appropriate department queues. This solution eliminates manual sorting errors, ensures rapid response to critical incidents, and provides a structured data foundation for downstream business processes.

## Project Structure
The project is organized to support a modular, scalable AI workflow:

```text
ArcVault/
├── data/                       # Sample data and output records
│   ├── sample_inputs.json      # The 5 synthetic test cases with PowerShell commands
│   ├── processed_outputs.json  # Final structured JSON results
│   └── processed_outputs.csv   # CSV version for easy Google Sheets import
├── testing/                    # Testing utilities
│   └── test_commands.ps1       # Robust PowerShell script for automated testing
├── workflows/                  # Workflow orchestration files
│   └── arcvault_workflow.json  # n8n workflow export
├── .env.example                # Environment variables template (API keys)
├── .gitignore                  # Git ignore file
└── README.md                   # Project overview and setup instructions
```

## Implementation Steps

### Phase 1: Environment Setup
1.  **Orchestration Tooling:** Initialize a self-hosted or cloud-based **n8n** instance.
2.  **API Integration:** Configure credentials for LLM providers (e.g., OpenAI, Gemini, or Groq).
3.  **Storage Setup:** Prepare a persistent destination for outputs, such as a **Google Sheet** or a local JSON database.

### Phase 2: Workflow Development
1.  **Ingestion (Step 1):** Create a Webhook or "Watched Folder" trigger to receive raw message payloads.
2.  **Classification (Step 2):** Implement an LLM node to assign `Category`, `Priority`, and `Confidence Score`.
3.  **Enrichment (Step 3):** Add a secondary LLM step to extract account IDs, invoice numbers, and core issues.
4.  **Routing Logic (Step 4):** Build conditional branching to map classifications to queues (Engineering, Billing, Product, IT/Security).

### Phase 3: Reliability & Escalation
1.  **Escalation Flagging (Step 6):** Implement logic to detect low-confidence scores (<70%) or high-urgency keywords (e.g., "outage").
2.  **Structured Output (Step 5):** Format the final payload into a clean JSON record with a 2-3 sentence summary.

### Phase 4: Testing & Documentation
1.  **Validation:** Run the five synthetic sample inputs through the pipeline and verify output accuracy.
2.  **Documentation:** Finalize the architecture write-up and prompt documentation as per Valsoft requirements.

## Testing the Workflow
To test the workflow, you can use the robust PowerShell script provided in `testing/test_commands.ps1`.

1.  Open `testing/test_commands.ps1` and replace `YOUR_WEBHOOK_URL` with your actual n8n **Production Webhook URL**.
2.  Ensure your n8n workflow is **Activated** (toggled to "On").
3.  Drag and drop the `test_commands.ps1` file into your PowerShell terminal and press **Enter**.
4.  Verify the output in your `webhook.site` or the configured destination.

*Note: For manual testing, individual commands are also available in `data/sample_inputs.json`.*

## Key Features
*   **Agentic Intelligence:** Uses LLMs to make decisions on routing and priority.
*   **Automated Escalation:** Built-in safety nets for ambiguous or high-risk requests.
*   **Structured Data:** Converts messy text into machine-readable JSON and CSV for CRM/ERP integration.
*   **Scalable Design:** Easily extensible to new categories or communication channels.

## References
[1] Normal Queue Webhook: https://webhook.site/ccbac63f-cf08-4c20-a7b9-ce3f173a492a
[2] Escalation Queue Webhook: https://webhook.site/3b001910-80a5-4ae9-8a30-c4fa062c5983

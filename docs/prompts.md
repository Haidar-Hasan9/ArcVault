# Prompt Documentation – ArcVault Triage

## 1. Classification & Enrichment Prompt

System role: **User message only** (no separate system message).

```
You are an intelligent triage assistant for ArcVault, a B2B software company.

A customer has sent the following message. Analyze it and return a structured JSON object.

MESSAGE:
{{raw_message}}

SOURCE:
{{source}}

Instructions:
1. Classify into ONE category: Bug Report, Feature Request, Billing Issue, Technical Question, or Incident/Outage
2. Assign Priority: High, Medium, or Low
3. Give a Confidence Score (0-100)
4. Extract: core_issue (one sentence), identifiers: extract any account IDs, invoice numbers, error codes, or usernames mentioned - return empty array if none, urgency_signal (short phrase)
5. Write human_summary: 2-3 sentences for the receiving team
6. Set routing_destination: Engineering (Bug Report or Incident/Outage), Billing (Billing Issue), Product (Feature Request), IT/Security (Technical Question)

Return ONLY this JSON, no extra text:
{
  "category": "",
  "priority": "",
  "confidence_score": 0,
  "core_issue": "",
  "identifiers": [],
  "urgency_signal": "",
  "routing_destination": "",
  "human_summary": ""
}
```

**Model:** `llama-3.1-8b-instant` on Groq  
**Temperature:** 0.1  
**Max tokens:** 500

---

## 2. Design Decisions

-   **Single call for classification + enrichment:** Combines two logical steps into one API call to reduce latency and cost. The model is powerful enough to handle multiple tasks in one go, as long as the output schema is well-specified.
-   **JSON-only output enforcement:** Explicit instruction removes the need for complex parsing. The code node strips occasional ```json fences as a safety net.
-   **Routing logic embedded in prompt:** The LLM is told the exact mapping rules so it can populate `routing_destination` directly, reducing post-processing.
-   **Low temperature (0.1):** Keeps outputs deterministic and consistent across runs, important for a production triage pipeline.
-   **Max tokens 500:** More than enough for the required JSON; prevents runaway generation.
-   **Identifiers as array:** Helps downstream systems consume structured data; the code node joins them with commas for presentation.

## 3. Trade-offs

-   **Single call means no independent grading of classification vs. enrichment.** If classification confidence is low, the enrichment may also suffer. A production system might use two separate calls with chained fallback logic.
-   **No few-shot examples:** The prompt relies entirely on the model’s (good) zero-shot ability. Adding 2–3 examples would improve edge‑case handling but increase token usage and prompt complexity.
-   **Routing logic in the prompt:** Convenient but brittle. A separate, auditable rules engine (as we have in the code node for escalation) would be more transparent.

## 4. What I’d Change with More Time

-   Add few-shot examples for ambiguous cases (e.g., “I can’t log in” could be a Bug or Technical Question).
-   Separate classification and enrichment into two LLM calls for finer control and independent confidence scoring.
-   Introduce a system prompt (“You are an expert triage analyst…”) instead of a single user message for clearer role setting.
-   Experiment with structured output modes (like JSON mode in newer APIs) to eliminate parsing entirely.

# ArcVault Triage Pipeline - PowerShell Test Commands
# Replace 'YOUR_WEBHOOK_URL' with your actual n8n webhook URL before running.

$webhookUrl = "YOUR_WEBHOOK_URL"

# Normal Queue Webhook: https://webhook.site/ccbac63f-cf08-4c20-a7b9-ce3f173a492a
# Escalation Queue Webhook: https://webhook.site/3b001910-80a5-4ae9-8a30-c4fa062c5983

# Test Case 1: Bug Report (Email) -> Normal Queue
$body1 = @{ source = "Email"; message = "Hi, I tried logging in this morning and keep getting a 403 error. My account is arcvault.io/user/jsmith. This started after your update last Tuesday." }
Invoke-RestMethod -Uri $webhookUrl -Method Post -Body ($body1 | ConvertTo-Json) -ContentType 'application/json'

# Test Case 2: Feature Request (Web Form) -> Normal Queue
$body2 = @{ source = "Web Form"; message = "We'd love to see a bulk export feature for our audit logs. We're a compliance-heavy org and this would save us hours every month." }
Invoke-RestMethod -Uri $webhookUrl -Method Post -Body ($body2 | ConvertTo-Json) -ContentType 'application/json'

# Test Case 3: Billing Issue (Support Portal) -> Escalation Queue
$body3 = @{ source = "Support Portal"; message = "Invoice #8821 shows a charge of $1,240 but our contract rate is $980/month. Can someone look into this?" }
Invoke-RestMethod -Uri $webhookUrl -Method Post -Body ($body3 | ConvertTo-Json) -ContentType 'application/json'

# Test Case 4: Technical Question (Email) -> Normal Queue
$body4 = @{ source = "Email"; message = "I'm not sure if this is the right place to ask, but is there a way to set up SSO with Okta? We're evaluating switching our auth provider." }
Invoke-RestMethod -Uri $webhookUrl -Method Post -Body ($body4 | ConvertTo-Json) -ContentType 'application/json'

# Test Case 5: Incident/Outage (Web Form) -> Escalation Queue
$body5 = @{ source = "Web Form"; message = "Your dashboard stopped loading for us around 2pm EST. Checked our end - it's definitely on yours. Multiple users affected." }
Invoke-RestMethod -Uri $webhookUrl -Method Post -Body ($body5 | ConvertTo-Json) -ContentType 'application/json'

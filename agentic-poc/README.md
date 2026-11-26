# SAPC Agent Console: Agentic AI proof of concept

A clickable proof of concept for the **Security Analysis and Prediction Center** concept report. It demonstrates the full loop from a natural-language question to a dispatched operational action, with human approval and an audit trail.

> **Demo scope:** all data is synthetic, generated in the browser. Agent reasoning is simulated by a deterministic intent engine so the demo runs offline and gives the same result every time. See *Path to production* for the real architecture.

## Run it

Open `index.html` in Chrome or Edge. No server or install is needed (an internet connection loads the chart and PDF libraries from cdnjs).

`app.html` is the source. Run `./build.sh` after editing it to regenerate `index.html`.

## Demo script (about 8 minutes)

The numbered chips under the chat box run these steps in order:

| # | Say | What management sees | Concept capability |
|---|-----|----------------------|--------------------|
| 1 | *Compare accident rates this quarter against the previous quarter* | Agent trace (Orchestrator → Data Agent → Dashboard Agent → QA), then a live dashboard on template `SAPC-STD-v1` | Conversational dashboard generation, standard template |
| 2 | *Create a calculated item called Injury Rate = injuries / accidents \* 100* | New ƒ KPI tile and table column | Natural-language calculated items (SAS Viya style) |
| 3 | *Add weather conditions to the analysis* | Catalog finds `MET_DM.WEATHER_OBS`, Data Agent joins it, weather-risk page appears | Autonomous retrieval from an accessible source |
| 4 | *Include driver licence history for drivers involved* | Policy check denies direct access, ticket `DRQ-…` opened with Data Governance | Restricted data triggers a provisioning ticket |
| 5 | *What are the key problems in this data?* | Hotspot page: Zones A, B, C, worst corridor, zone × hour heatmap | Challenge identification |
| 6 | *How can we reduce accidents in these zones toward zero?* | 4 ranked options with impact, cost and confidence. Click **Approve & dispatch** on Option 1, **Reject** another with a reason | Prescriptive recommendations, human-in-the-loop |
| — | (after approval) | Operations tab: directive *“Deploy 2 additional patrol units to Street A…”* moves Transmitted → Acknowledged → In execution | Direct operational dispatch |
| 7 | *Save this as 'Hotspot Review'* (or *Add this as a page to Traffic Safety Overview*) | Library tab shows the saved or extended dashboard | Flexible storage |
| 8 | *Export this dashboard as PDF* | A4 landscape PDF downloads | Exportability |

Finish on the **Audit log** tab. Every approval, rejection, dispatch, data request and save is listed with actor, time and a chained hash.

Optional extras:
- Switch **Signed in as** to *Data Analyst* and try to approve. The action is blocked and the attempt is logged.
- Type free-form requests such as *Show thefts by time of day*, *Compare incidents this month vs last month*, or *Fatality Rate = fatalities divided by accidents times 1000*.

## What is real and what is simulated

| Area | In this POC | In production |
|------|-------------|---------------|
| Language understanding | Keyword/regex intent router | LLM orchestrator agent with tool calling |
| Data | ~10k synthetic incidents and daily weather, generated in the browser | SAS Viya CAS tables or the data warehouse, accessed through governed APIs |
| Dashboards | Fixed template rendered with Chart.js | Same template pattern, rendered in SAS Visual Analytics (via the VA REST API) or a web front end |
| Data Agent / catalog | Hard-coded catalog with one accessible and several restricted sources | Data catalog lookup (e.g. SAS Information Catalog) plus role-based access policy |
| Tickets | Stored in page memory | ServiceNow / Jira / internal ITSM API |
| Recommendations | Playbook rules ranked by impact × confidence ÷ cost | LLM plus playbook, grounded in historical intervention outcomes |
| Dispatch | Simulated acknowledgements | Integration with the operations / CAD system via message queue |
| Audit | In-memory hash chain | Append-only store (WORM / immutable log) |
| Identity | Role picker | SSO with directory groups |

## Path to production

1. **Orchestrator agent:** an LLM with tools `query_data`, `build_dashboard(spec)`, `create_calc_item`, `request_data`, `recommend`, `dispatch`. The dashboard spec JSON used here (`kpis`, `widgets`, `sources`) becomes the contract the LLM fills in, which keeps the template consistent.
2. **Data Agent:** a separate agent with read-only credentials, limited to catalogued sources. Anything classified as restricted goes through the ticket path and is never queried directly.
3. **Governance layer:** approval rules per action type and role, mandatory reasons for rejection, and an immutable audit log.
4. **Execution rules:** a mapping from approved recommendation type to target unit and message format (e.g. `EXR-PATROL-01` → Patrol Command).
5. **Pilot:** one domain (traffic accidents), one zone set, read-only dispatch to begin with (notifications, no automatic tasking), then widen.

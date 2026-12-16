# BOB_WORKFLOW.md — Bob-Native Generation Guide

This document explains **step by step** how Bob replaces every tool in the original
YAMAHA_GEN_FS pipeline. No Python, no Node.js, no external scripts required.

---

## Tool Replacement Map

| Original Tool | What It Did | Bob Replacement |
|---|---|---|
| `python-docx` | Built `.docx` with headings, tables, images | `office_edit` via `office-insights` skill |
| `matplotlib` | Drew flowchart PNGs programmatically | Mermaid `flowchart TD` → `mermaid.ink` API → PNG |
| `Puppeteer + Mermaid.js` | Rendered Mermaid swimlanes to PNG via headless browser | Same `mermaid.ink` API — no browser needed |
| `mermaid.ink` REST API | Rendered ERD diagrams | Same — still used directly |
| `openpyxl` | Read `Program listing.xlsx` for call matrix | `office_read mode:text` on the Excel file |
| `run_all_phases_v*.py` | Post-fix TOC, em-dash encoding, metadata, H4 heading demotion | `office_edit` handles these at document level |
| `zipfile + xml.etree` | Raw `.docx` XML manipulation | Not needed — `office_edit` is semantic |

---

## Step-by-Step: Generate One Functional Spec

### Prerequisites
- `01_SOURCE_FILE\` — contains the module's RPG, CL, DDS source members
- `02_LIBRARY\` — contains the full library dump (for Appendix A ✅/❌ checks)
- `04_INPUTS\` — contains the Program listing Excel/CSV (for Section 18 / Appendix D)

---

### STEP 1 — Load the office-insights skill

Bob must load this skill before any `office_edit` call:

```
use_skill("office-insights")
```

This loads the full `office_edit` path syntax, property names, and format-specific rules.

---

### STEP 2 — Read and analyse all source files

Use `read_file` with a focused query on each file:

```
read_file("01_SOURCE_FILE\MMSRC.PROGNAME",
  context_focus_query="F-specs, subroutines, CALL statements, *INxx indicators")
```

For the Program listing matrix:
```
office_read("04_INPUTS\Program listing.xlsx", mode="text")
```

Repeat for every source member. Build the analysis in context before writing the document.

---

### STEP 3 — Generate diagrams as PNG

For each flowchart (cashier session, return process, transaction flow, etc.):

**A. Write the Mermaid code:**
```mermaid
flowchart TD
    A([Start]) --> B{Validate Cashier?}
    B -->|Found| C[Check Status]
    B -->|Not Found| D[Error: Invalid Cashier]
    ...
```

**B. Render via mermaid.ink — IMPORTANT: force TLS 1.2, save as .jpg (API returns JPEG):**
```powershell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$mermaid = "flowchart TD`n    A([Start]) --> B{...}"
$encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($mermaid))
Invoke-WebRequest -Uri "https://mermaid.ink/img/$encoded" -OutFile "05_OUTPUT\diagrams\cashier_session.jpg" -UseBasicParsing
```

> **Warning:** `mermaid.ink` returns JPEG data regardless of the URL extension.
> Always save files with a `.jpg` extension — saving as `.png` will cause `office_edit`
> to reject the file with a "magic bytes indicate JPEG" error.

Save all images to `05_OUTPUT\diagrams\` (or the module-specific diagrams subfolder).

**C. Resize and embed images — standard sizes to fit A4 page body (max ~24.7cm tall):**

| Diagram type | Recommended width | Recommended height | Align |
|---|---|---|---|
| Swimlane (3+ lanes, tall) | 16cm | 20cm | center |
| Flowchart TD (routing flow) | 14cm | 20cm | center |
| Component/Call hierarchy (graph LR) | 16cm | 12cm | center |
| ERD diagram | 17cm | 18cm | center |

**After embedding, ALWAYS resize and centre-align — do not rely on the default dimensions:**
```json
// Resize after embed (use paraId from the add result):
{"command":"set","path":"/body/p[@paraId=XXXXXXXX]/r[1]","props":{"width":"16cm","height":"20cm"}}
// Centre-align the paragraph:
{"command":"set","path":"/body/p[@paraId=XXXXXXXX]","props":{"align":"center"}}
```

> These two `set` calls must be in a **separate batch** after the `add image` call,
> because the `add` must commit first to establish the paraId.

---

### STEP 4 — Build the .docx (22 sections)

**A. Create the document:**
```
office_edit path:"05_OUTPUT\docx\{PRIMARY}_Complete_Functional_Specification.docx"
  operation:batch
  ops:[
    {"command":"add","parent":"/body","type":"paragraph","props":{"text":"PROGRAM_NAME","style":"Title"}},
    {"command":"add","parent":"/body","type":"paragraph","props":{"text":"Complete Functional Specification","style":"Subtitle"}},
    ...
  ]
```

**B. Add sections with headings + tables (batch per section):**

Each of the 22 sections follows this pattern:
```json
[
  {"command":"add","parent":"/body","type":"paragraph","props":{"text":"1  Executive Summary","style":"Heading1"}},
  {"command":"add","parent":"/body","type":"paragraph","props":{"text":"[summary text]"}},
  {"command":"add","parent":"/body","type":"table","props":{"rows":[
    ["Source File","Lines","Type","Purpose"],
    ["MMSRC.POS563","456","RPG IV","..."]
  ]}}
]
```

**C. Embed a diagram image (Section 5 / Section 19 / Section 21) — 3-step pattern:**

> Images must be embedded, resized, and centred in **separate calls** — the paraId
> from the `add` result is required for the subsequent `set` calls.

**Step C1 — Embed (single call, note the paraId in the result):**
```
office_edit operation:add query:"/body" after:"/body/p[N]"
  props:'{"type":"image","src":"05_OUTPUT\\diagrams\\cashier_session.jpg"}'
```
Result will say: `Added image at /body/p[@paraId=XXXXXXXX]`

**Step C2 — Resize + centre (separate batch using the paraId):**
```json
[
  {"command":"set","path":"/body/p[@paraId=XXXXXXXX]/r[1]","props":{"width":"16cm","height":"20cm"}},
  {"command":"set","path":"/body/p[@paraId=XXXXXXXX]","props":{"align":"center"}}
]
```

**Standard sizes by diagram type:**
| Diagram type | Width | Height |
|---|---|---|
| Swimlane (3+ lanes) | 16cm | 20cm |
| Flowchart TD (routing/process flow) | 14cm | 20cm |
| Component / Call hierarchy (graph LR) | 16cm | 12cm |
| ERD diagram | 17cm | 18cm |

**D. Appendix B — Source code (landscape section):**
```json
[
  {"command":"add","parent":"/body","type":"section_break","props":{"orientation":"landscape"}},
  {"command":"add","parent":"/body","type":"paragraph","props":{"text":"Appendix B — Source Code Listing","style":"Heading1"}},
  {"command":"add","parent":"/body","type":"table","props":{
    "style":"monospace","background":"#F5F5F5","border":"thin",
    "rows":[["   1  H DFTACTGRP(*NO) ACTGRP(*CALLER)"],["   2  ..."],...]}},
  {"command":"add","parent":"/body","type":"section_break","props":{"orientation":"portrait"}}
]
```

---

### STEP 5 — Set document metadata

After building all sections:
```
office_edit path:"05_OUTPUT\docx\{PRIMARY}_Complete_Functional_Specification.docx"
  operation:set
  query:"/core"
  props:{
    "title":"Yamaha Music IT AS-IS Study",
    "subject":"Functional Specification — Legacy Code Reverse Engineering",
    "creator":"Bob Reverse Engineering Agent",
    "created":"2026-07-16T00:00:00Z"
  }
```

---

## Diagram Types Reference

| Diagram | Mermaid Type | Used In Section |
|---|---|---|
| Cashier session validation | `flowchart TD` | Section 5, Section 21 |
| Programme call hierarchy | `graph LR` | Section 18, Section 19 |
| Transaction header entry flow | `flowchart TD` | Section 5 |
| Sales return process | `flowchart TD` | Section 5 |
| Full POS swimlane | `flowchart TD` with subgraphs | Section 5 |
| Db2 ERD (entities) | `erDiagram` | ERD document |

---

## mermaid.ink API — Quick Reference

| Format | URL Pattern |
|---|---|
| PNG (default) | `https://mermaid.ink/img/<base64_encoded_mermaid>` |
| SVG | `https://mermaid.ink/svg/<base64_encoded_mermaid>` |
| Dark theme | Append `?theme=dark` |
| White background | Append `?bgColor=white` |

**PowerShell encoding snippet:**
```powershell
$code = Get-Content "diagram.mmd" -Raw
$bytes = [System.Text.Encoding]::UTF8.GetBytes($code)
$b64 = [System.Convert]::ToBase64String($bytes)
Invoke-WebRequest "https://mermaid.ink/img/$b64" -OutFile "output.png"
```

---

## Prompts Reference (in 00_PROMPTS\)

| Prompt File | Version | Produces | Run For |
|---|---|---|---|
| `prompt-convert-logical-v2.txt` | v2.1 | 22-section `.docx` functional spec | Every module |
| `RPG-Reverse-Engineering-Prompt.md` | v2.0 | 11-section Confluence wiki `.md` | Optional |
| `prompt-user-stories.txt` | v3.0 | Agile user stories + BR catalogue `.md` | Optional |
| `DB2_ERD_Generation_Prompt.md` | v1.0 | Db2 ERD `.docx` with 5 domain views | ERD track only |

---

## Checklist Before Starting a New Module

- [ ] Source members placed in `01_SOURCE_FILE\`
- [ ] Library dump placed in `02_LIBRARY\`
- [ ] Program listing matrix placed in `04_INPUTS\`
- [ ] Placeholders in `prompt-convert-logical-v2.txt` updated: `[MODULE]`, `[PRIMARY]`, `[CONTROLLER]`, `[SCREEN]`, `[LIBRARY]`, `[PATH_TO_LIBRARY]`
- [ ] `office-insights` skill loaded before any `office_edit` call
- [ ] `05_OUTPUT\diagrams\` and `05_OUTPUT\docx\` folders exist

---

## Known Limitations vs. python-docx

| Feature | Status | Notes |
|---|---|---|
| Portrait body → landscape Appendix B | ⚠️ Needs verification | `office_edit` section orientation — confirm path with `office-insights` skill |
| Table of Contents (auto-updating) | ✅ Supported | `office_edit` generates proper `TOC` field codes natively |
| Em-dash encoding | ✅ Not an issue | Bob writes proper Unicode directly — no post-fix needed |
| Document metadata | ✅ Supported | `office_edit set /core` |
| Embedded PNG images | ✅ Supported | `office_edit add image` |
| Mermaid diagrams | ✅ Supported | Via `mermaid.ink` API |

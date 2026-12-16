# BOB_GEN_FS — Bob-Native IBM i Reverse Engineering Project

A Bob-native replication of the YAMAHA_GEN_FS reverse engineering pipeline.
Generates complete IBM i (AS/400) functional specification `.docx` documents and
Confluence wiki `.md` files from RPG/CL/DDS source code — **no Python, no Node.js needed**.

---

## Folder Layout

```
BOB_GEN_FS\
├── 00_PROMPTS\                   Canonical generation prompts (module-agnostic)
│   ├── prompt-convert-logical-v2.txt   → 22-section .docx functional spec  [PRIMARY]
│   ├── RPG-Reverse-Engineering-Prompt.md → 11-section Confluence wiki .md  [optional]
│   ├── prompt-user-stories.txt         → Agile user stories .md/.csv       [optional]
│   └── DB2_ERD_Generation_Prompt.md    → Db2 ERD .docx (5 domain views)   [optional]
├── 01_SOURCE_FILE\               PUT MODULE SOURCE HERE (RPG / CL / DDS members)
├── 02_LIBRARY\                   PUT FULL LIBRARY DUMP HERE (for Appendix A ✅/❌)
├── 03_SCHEMA\                    PUT TABLE DDL HERE (*.sql — ERD track only)
├── 04_INPUTS\                    PUT Program listing matrix here (Excel/CSV)
├── 05_OUTPUT\
│   ├── diagrams\                 Generated PNG diagrams (via mermaid.ink)
│   └── docx\                     Generated .docx files
├── AGENTS.md                     Project rules and Bob workflow overview
├── BOB_WORKFLOW.md               Detailed step-by-step generation guide (READ THIS)
└── README.md                     This file
```

---

## Which Prompt Produces What

| Prompt | Output | Goes to |
|---|---|---|
| `prompt-convert-logical-v2.txt` (v2.1) | `{PRIMARY}_Complete_Functional_Specification.docx` | `05_OUTPUT\docx\` |
| `RPG-Reverse-Engineering-Prompt.md` (v2.0) | `{MODULE}-Business-Rules-Wiki.md` | `05_OUTPUT\` |
| `prompt-user-stories.txt` (v3.0) | `{MODULE}_User_Stories.md` | `05_OUTPUT\` |
| `DB2_ERD_Generation_Prompt.md` (v1.0) | `Db2_ERD_Complete_Specification.docx` | `05_OUTPUT\docx\` |

---

## Setup Workflow (New Module)

1. **Drop source members** into `01_SOURCE_FILE\` (RPG, CL, DDS files)
2. **Drop library dump** into `02_LIBRARY\` (the BIBASSRC equivalent)
3. **Drop program listing** into `04_INPUTS\` (caller→callee matrix, Excel or CSV)
4. *(ERD only)* Drop table `.sql` files into `03_SCHEMA\`
5. **Open each prompt** in `00_PROMPTS\`, fill in `[PLACEHOLDER]` values (see legend below)
6. **Tell Bob:** "Generate the functional spec for [MODULE] — follow BOB_WORKFLOW.md"
7. Bob will: load `office-insights` skill → read sources → build diagrams → assemble `.docx`
8. Find your deliverables in `05_OUTPUT\`

---

## Placeholder Legend

Fill these values inside the prompts before running:

| Placeholder | Meaning | Example |
|---|---|---|
| `[MODULE]` | Module/functional area name | `POS Header Entry` |
| `[PRIMARY]` | Main RPG program name | `POS561` |
| `[CONTROLLER]` | CL controller program | `POS561CL` |
| `[SCREEN]` | Main DDS display file | `POS561FM` |
| `[DETAIL_SCREEN]` | Secondary DDS file (if any) | `POS562FM` |
| `[DETAIL]` | Secondary RPG program (if any) | `POS562` |
| `[FUNCTIONAL AREA]` | Business area label | `POS Header Entry` |
| `[LIBRARY]` | IBM i library name | `MMSRC` |
| `[PATH_TO_LIBRARY]` | Local path to library dump | `02_LIBRARY\` |
| `[lines]` / `N` | Line count of source file | `1232` |

---

## How Bob Replaces the Original Python/Node.js Tools

| Original (YAMAHA_GEN_FS) | Bob Replacement | Detail |
|---|---|---|
| `python-docx` | `office_edit` + `office-insights` skill | Builds `.docx` with headings, tables, images natively |
| `matplotlib` PNGs | Mermaid → `mermaid.ink` API → PNG | `execute_command` with PowerShell curl |
| `Puppeteer + Mermaid.js` | Same `mermaid.ink` API | No browser needed |
| `openpyxl` | `office_read mode:text` | Reads Program listing.xlsx |
| `run_all_phases_v*.py` | Not needed | `office_edit` writes correct XML from the start |
| `zipfile + xml.etree` | Not needed | `office_edit` is semantic, not raw XML |

---

## Document Structure (22 Sections + Appendices)

Every generated `.docx` follows this exact structure:

| # | Section | # | Section |
|---|---|---|---|
| 1 | Executive Summary | 12 | Data Flow |
| 2 | Programme Overview | 13 | User Interface Analysis |
| 3 | Functional Specification | 14 | Reports |
| 4 | Logical Application Structure | 15 | External Interfaces |
| 5 | Process Flow (+ PNG diagrams) | 16 | Error Handling |
| 6 | Decision Logic | 17 | Security |
| 7 | State Transitions | 18 | Programme Call Hierarchy |
| 8 | Business Rules | 19 | Component Dependency Diagram |
| 9 | Validation Rules | 20 | Logical Architecture |
| 10 | Business Objects | 21 | Mermaid Diagrams (Embedded PNG) |
| 11 | Database Analysis | 22 | Technical Observations |
| Appendix A | Dependency Inventory (A.1–A.6) | Appendix B | Landscape Source Code Listing |

---

## Diagram Types Generated

| Diagram | Mermaid Syntax | Section |
|---|---|---|
| Cashier session validation flowchart | `flowchart TD` | §5, §21 |
| Programme call hierarchy tree | `graph LR` | §18, §19 |
| Transaction header entry flow | `flowchart TD` | §5 |
| Sales return process flow | `flowchart TD` | §5 |
| Full POS swimlane (Cashier/Supervisor/System) | `flowchart TD` with subgraphs | §5 |
| Db2 ERD (5 domain views) | `erDiagram` | ERD doc |

---

## Key Rules (from prompt-convert-logical-v2.txt)

> **DO NOT GUESS** — Every statement in the document must be traceable to the supplied
> source code. If something cannot be determined, write: *"Unable to determine from source code."*

- Fixed-format RPG columns 1–80 have specific meanings — never reformat source in Appendix B
- `*INxx` indicators drive conditional logic — trace every set/reset point
- External dependencies: only ✅ if source is in `02_LIBRARY\`; otherwise ❌ Missing
- Source code in Appendix B: verbatim, landscape, Consolas 9pt, bordered table, auto line numbers

---

## Notes

- Read `BOB_WORKFLOW.md` for the full step-by-step generation procedure
- Read `AGENTS.md` for project rules and Bob tool mapping
- The prompts are module-agnostic — only the `[PLACEHOLDER]` values change per module
- The illustrative examples in the prompts (US-001, BR-001, Appendix D sample matrix)
  are from the reference module — replace them with your module's actual data

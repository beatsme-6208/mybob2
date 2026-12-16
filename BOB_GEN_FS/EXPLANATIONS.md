# Project File Explanations

> Generated: 2026-12-15  
> Purpose: Plain-language explanations of key project markdown files

---

## GUIDED_WORKFLOW.md

**File:** `00_PROMPTS\GUIDED_WORKFLOW.md`

### What It Is

This file is a **master prompt** for a guided, step-by-step reverse-engineering workflow. You copy its contents and paste them into Bob (in **IBM i Developer mode**) to kick off an interactive session. Bob then acts as a guided assistant, asking you one question at a time to produce documentation for one Yamaha AS/400 module at a time.

### The 6-Step Flow

```
Step 1  -->  Select Functional Area
Step 2  -->  Confirm the Module
Step 2.5 --> Choose Source Retrieval Method (Live AS/400 or Local Files)
Step 3  -->  Retrieve Source Programs (auto, no input needed)
Step 4  -->  Select What to Generate
Step 5  -->  Run Generation (one deliverable at a time)
Step 6  -->  Completion Summary
```

### Step-by-Step Breakdown

**Step 1 - Select Functional Area**
Bob asks you to pick one of 6 functional areas (e.g. Music School Administration, Sales, Finance). Each area covers a range of modules (52 total across all areas).

**Step 2 - Confirm the Module**
Bob shows the module list for your area and asks you to pick a module number. It then shows a confirmation summary (area, module name, output folder) and asks you to confirm.

**Step 2.5 - Choose Source Retrieval Method**

| Option | Method | Requires |
|---|---|---|
| A | Live AS/400 via search_qsys + read_member | IBM i Developer mode + active connection |
| B | Local flat files via glob + read_file | Pre-extracted files in workspace |

**Step 3 - Retrieve Source Programs**
Bob does this automatically (no program names needed from you):
1. Reads YAMAHA_MODULE_REFERENCE.md to find the key programs for your module
2. Maps them to roles: CONTROLLER, PRIMARY, SCREEN, DETAIL, DETAIL_SCREEN
3. Confirms which files exist and retrieves them
4. Expands the call tree -- scans every CALL/CALLP in the controller and primary program, then retrieves all callee programs too (this is what produces a full 40-file analysis)

**Step 4 - Select What to Generate**

| # | Output | File |
|---|---|---|
| 1 | Functional Specification | [PRIMARY]_Complete_Functional_Specification.docx |
| 2 | Business Rules Wiki | [MODULE]-Business-Rules-Wiki.md |
| 3 | User Stories and BR Inventory | [MODULE]_User_Stories.md |
| 4 | Db2 ERD Diagrams | [MODULE]_ERD.md |
| 5 | All of the above | -- |

Note: Option 4 (ERD) requires Option 1 to be completed first.

**Step 5 - Run Generation**
For each selected option Bob applies a dedicated sub-prompt:
- Option 1 --> prompt-convert-logical-v2.txt
- Option 2 --> RPG-Reverse-Engineering-Prompt.md
- Option 3 --> prompt-user-stories.txt
- Option 4 --> DB2_ERD_Generation_Prompt.md

For the Functional Specification, Bob also renders Mermaid diagrams (using mermaid.ink via PowerShell) and embeds them as .jpg images in the .docx.

**Step 6 - Completion Summary**
Bob lists all generated deliverables, reminds you to save them to `05_OUTPUT\[Area]\[Module]\`, and asks if you want to continue with another module.

### Key Rules Enforced by the Workflow

1. One question at a time -- Bob never jumps ahead
2. Never skips steps -- even if a file is missing, it confirms explicitly
3. No guessing -- program names are always looked up from the reference file or the live system
4. ASCII only -- no Unicode characters in any output
5. One module per session -- finish all deliverables before moving to the next module

**In short:** This is a hands-free orchestration prompt. Once pasted into Bob, it drives the entire reverse-engineering pipeline from source retrieval through document generation with minimal input from you.

---

## YAMAHA_MODULE_REFERENCE.md

**File:** `YAMAHA_MODULE_REFERENCE.md`

### What It Is

The **master index / lookup table** for the entire reverse-engineering project. It maps the 52 functional modules of the Yamaha Music (Asia) AS/400 system to their actual source program names on the live IBM i server. Think of it as the project's "table of contents" that bridges human-readable module names to real AS/400 program identifiers.

### What It Contains

**1. System Architecture (top section)**
Describes how the system starts up -- from the signon program YMAGUY --> library list setup (YMALIBL) --> dynamic menu driver (MENDRV) --> main menu (YMAMN1). This is context for understanding what you are reverse-engineering.

**2. The 52 Module Table (the core section)**
Organised across 6 functional areas, each module row has 4 columns:

| Column | Purpose |
|---|---|
| # | Module sequence number (01-52) |
| Module Name | Human-readable name (e.g. "School Fee Term Table") |
| Primary MMSRC Families | The program name prefixes to search for on AS/400 (e.g. SGM, SPM) |
| Key Programs | The specific program names Bob should retrieve (e.g. SGM560CL, SGM560, SGM560FM) |

**3. POS Orchestrator Call Chain**
A detailed tree showing how POS561CL (the most complex module) chains ~30 sub-programs together -- a pre-built reference so Bob does not have to trace the entire call tree from scratch.

**4. Source File Inventory**
A table of the 7 source files in BIBASSRC with member counts (~26,700 total members), so Bob knows which source file to search for a given program family.

**5. Program Family Summary**
Every 3-letter prefix (like POS, SGM, ARR) mapped to which module number it belongs to -- useful for quickly identifying which area a program belongs to.

### How the Workflow Uses It

In GUIDED_WORKFLOW.md Step 3.1, Bob is instructed to read this file and find the row matching the selected module number, then extract the Key Programs and Primary MMSRC Families columns.

The flow works like this:

```
User picks Module 04
  --> Bob reads YAMAHA_MODULE_REFERENCE.md
  --> Finds row 04: School Fee Term Table
  --> Extracts Key Programs: SGM560CL, SGM560, SGM560FM ...
  --> Retrieves source from live AS/400 or local files
  --> Generates documentation
```

Without this file, Bob would have to guess or ask you for every program name. With it, Bob can automatically know which programs to fetch for any of the 52 modules -- no guessing required.

### In Summary

It is the single source of truth that maps:

> "I want to document Module 04" --> "these are the exact AS/400 program members you need to pull"

It is not executable -- it is pure reference data that makes the entire guided workflow self-sufficient.

---

*End of explanations.*

# Month-End Exam Receipt Listing

## Entity Relationship Diagram (Business View)

> **Module:** Month-End Exam Receipt Listing (SPM798CL / SPM798)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, OPTIONS (read via MENU16); SPM798FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number passed to the batch job |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the print job queue for the listing job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: user number, year/month, summary flag, detail flag, schedule, job queue |
| EXAM_RECEIPT | Unable to determine from source code | Unable to determine from source code | The examination fee receipt records that the batch job SPM799JQ lists for the requested year/month |

Note: this module writes no data file. The only "record" it creates is the
parameter set (REPORT_JOB_REQUEST) handed to the batch job, plus the job
schedule attributes.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT : "year and month selection scopes the receipt records read"

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
        numeric USER_LEVEL
        numeric SCHOOL_NO
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    REPORT_JOB_REQUEST {
        string USER_NO
        string YEAR_MONTH
        string SUMMARY_FLAG
        string DETAIL_FLAG
        string SCHEDULE_DATE
        string SCHEDULE_TIME
        string JOB_QUEUE
    }

    EXAM_RECEIPT {
        string RECORD_LAYOUT
    }
```

The single attribute of EXAM_RECEIPT is a placeholder: the physical file and
its layout are not staged, so no field names are claimed (see section 6).

## 3. Entity Definitions

### 3.1 USER (resolved by SGM580; no physical file in this module)

The signed-in AS/400 user. Resolved at entry by the access check SGM580
(user group 'SCH', minimum access level 1, program name 'SPM798').

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (read by the controller) |
| INTERNAL_USER_NO | numeric 5 0 | Internal user number returned by the access check; passed to the batch job |
| USER_LEVEL | numeric 1 0 | User access level returned by the access check |
| SCHOOL_NO | numeric 3 0 | School number returned by the access check (not used further by the staged module source) |

### 3.2 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, conditional chain,
close); no MENUCTL field is referenced by name anywhere in the staged
program, except that the file's two same-named control lines (CTLCTR, CTLSCR)
are merged with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 21) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.3 SYSTEM_OPTION (OPTIONS)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder). File definition staged (OPTIONS.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO | numeric | Option number; 8228 = print job queue name for the listing job (per the controller comment) |
| OPTION_VALUE | char 10 | The option-table value stored into the job-queue variable (in the staged MENU16 source the field stored is the one labelled alarm-queue-name) |

The business meaning of option 8228 is maintained outside this module's
source.

### 3.4 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SPM799JQ.
No record is written to any file; the values travel as job parameters plus
the job schedule attributes.

| Field | Type | Business meaning |
|---|---|---|
| USER_NO | char 5 | Internal user number (numeric-to-character conversion in the controller) |
| YEAR_MONTH | char 6 | The reporting year and month as entered (yyyymm) |
| SUMMARY_FLAG | char 1 | Summary By School,Exam Grade listing requested (X or blank) |
| DETAIL_FLAG | char 1 | Detail By School,Payer,Exam Grade listing requested (X or blank) |
| SCHEDULE_DATE | char 6 | Job start date (only when a schedule is given) |
| SCHEDULE_TIME | char 6 | Job start time (only when a schedule is given) |
| JOB_QUEUE | char 10 | Target print job queue name (from option 8228) |

### 3.5 EXAM_RECEIPT (physical file Unable to determine from source code)

The examination fee receipt records that the batch job SPM799JQ reads and
lists for the requested year and month. The physical file is referenced only
indirectly (by a program whose source is not staged), so its name and layout
are Unable to determine from source code. The single diagram attribute
RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is read once when the screen program starts; its two same-named control lines populate the screen control lines |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each Accept by the user creates one report job request carrying that user's internal number and selections |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- EXAM_RECEIPT | One-to-many | The requested year/month scopes the set of exam receipt records the batch job reads and lists (the receipt file itself is not staged) |

## 5. Key Design Notes

1. **Pure request-and-submit module.** This module writes no data file at
   all: no master update, no working file, no scratch member. The only
   "record" is the parameter set handed to the batch job, plus the job
   schedule attributes. (This is simpler than sibling listing modules such as
   S649, which create per-user working-file members for school/code
   selections.)
2. **The batch job owns the data access.** All reading of exam receipt data
   happens in SPM799JQ, which is not staged; the EXAM_RECEIPT entity is shown
   as a logical consumer with an undetermined layout.
3. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source.
4. **Single access gate.** Authorization happens once at entry (SGM580, user
   group 'SCH', minimum level 1, program 'SPM798'); the screen program
   receives the internal user number but does not use it, so no per-record or
   per-school authorization is visible in the staged source.
5. **No foreign-key enforcement anywhere.** The menu control read, the option
   lookup, and the job submission are all unenforced lookups; all validation
   in the module is user-input validation on the screen.

## 6. Known Gaps and Migration Notes

- **SPM799JQ is not staged.** The physical exam receipt file, its layout, and
  the school scoping of the listing cannot be documented; the EXAM_RECEIPT
  entity is therefore a placeholder (Unable to determine from source code).
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not
  found for this build); the system-date fetch/conversion behaviour they
  provide is inferred, not verifiable from staged source.
- **Staged file definitions:** MENUCTL.pf and OPTIONS.pf are staged in
  _SUBPROGRAMS; SPM798FM.DSPF is staged with this module. No other file
  definitions are involved in the staged source.
- **Menu control key:** the file is externally described and chained without
  any visible key field; the key used for the chain is Unable to determine
  from source code.
- **Migration notes:** on a modern platform this module becomes a thin
  request form plus a scheduled batch submission; the shared date utilities
  (DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, SGM525, IDATE) map
  directly to native date/time handling, and the option-8228 job-queue
  lookup maps to a configuration setting.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing); Business View v2 standard |

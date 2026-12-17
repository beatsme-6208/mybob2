# Update Student Relief Details
## Business Rules Wiki

**Module:** Update Student Relief Details
**Primary Program:** SST212
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Allows staff to update the relief teacher and payment details on student medical leave records that have been approved (status 'A') or already updated (status 'U'). Part of the Student Leave Application family, created 08/01/2026. No CLP -- direct RPG call. No SGM580 authentication. User identity and school resolved from MENUPRF and SCHUALL1. Update action delegated to SST213.

**Note:** Part of the Student Leave Application family (SST205-SST216), all created Dec 2025 -- Jan 2026 by Janice Tay / TAYLH.

| Program | Type | Purpose |
|---|---|---|
| SST212 | RPG OPM | Main relief update list screen; routes to SST207 (enquiry) or SST213 (update) |
| SST207 | RPG OPM | Leave detail enquiry (option 'I') |
| SST213 | RPG OPM | Performs relief detail update (option 'U') |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST212 (direct call, no CLP) |

No SGM580 authentication. School authority checked via SGM527.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View Approved Leave Applications and Update Relief Details | P0 |
| US-002 | Review Leave Record Before Updating | P1 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number from MENUPRF -> SCHUALL1.

### BR-002: School Authority Check via SGM527
After school entry/change, SGM527 verifies the user has authority for that school.

### BR-003: Filter Criteria
School, date from/to (DDMMYYYY), leave type (default MC), day code (optional). Day code validated against SZDAYC via TBLF04.

### BR-004: Subfile Shows Status 'A' and 'U' Records
SSTLVDL1 keyed by school + leave date, filtered for status 'A' (Approved) or 'U' (Updated). These are records where relief details need to be or have been entered.

### BR-005: Date From Auto-Populated
If Date From is zero, system finds the first 'A' or 'U' record from SSTLVDL1 for the school and sets Date From to that leave date.

### BR-006: Option 'I' Calls SST207 (Enquiry)
Selecting 'I' calls SST207 with the application number for read-only enquiry.

### BR-007: Option 'U' Calls SST213 (Update)
Selecting 'U' calls SST213 with the application number. SST213 allows entry of relief teacher and payment details, setting status to 'U' (Updated) on completion.

### BR-008: Date Range Mandatory and Validated
Same date validation as SST208/SST210 (ERR 01-09).

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST212 called directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Auto-populate Date From from first A or U record if zero]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL1 status A and U]
    J --> K[Display subfile SCRN2]
    K --> L{User selects}
    L -- I Enquiry --> M[Call SST207]
    M --> K
    L -- U Update --> N[Call SST213 app#]
    N --> O[Reload subfile]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

Same as SST208/SST210 (school, date range, day code validations, ERR 01-09).

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | Direct call; user identity from MENUPRF |
| School selection | SGM527 school authority check |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Leave Detail L1 | SSTLVDL1 | Read | School + Leave Date |
| Student Master Index | SSTMSX | Read | Student number |
| Store Reference | TBLSTR | Read | School number |
| School-User Allocation | SCHUALL1 | Read | User number |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

ERR 01-09: same set as SST208/SST210.

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST207 | Leave detail enquiry | Available |
| SST213 | Relief update execution | Available |
| SGM526 | School search | Available |
| SGM527 | School authority | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| SST213 source not analysed | Exact fields updated in SSTLVD on relief update not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

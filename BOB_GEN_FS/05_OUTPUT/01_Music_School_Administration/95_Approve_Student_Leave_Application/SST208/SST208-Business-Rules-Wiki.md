# Approve Student Leave Application
## Business Rules Wiki

**Module:** Approve Student Leave Application
**Primary Program:** SST208
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Allows school staff to approve student medical leave applications with status 'W' (Waiting). Part of the Student Leave Application family, created 06/01/2026. No CLP -- direct RPG call. No SGM580 authentication. User identity and school resolved from MENUPRF and SCHUALL1. Uses same filter screen pattern as SST210 and SST212. Approval action delegated to SST209.

**Note:** Part of the Student Leave Application family (SST205-SST216), all created Dec 2025 -- Jan 2026 by Janice Tay / TAYLH.

| Program | Type | Purpose |
|---|---|---|
| SST208 | RPG OPM | Main approval list screen; routes to SST207 (enquiry) or SST209 (approve) |
| SST207 | RPG OPM | Leave detail enquiry (option 'I') |
| SST209 | RPG OPM | Performs the approval action (option 'A') |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST208 (direct call, no CLP) |

No SGM580 authentication. School authority checked via SGM527.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View Waiting Leave Applications and Approve | P0 |
| US-002 | View Leave Record Detail Before Approving | P1 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number from MENUPRF -> SCHUALL1.

### BR-002: School Authority Check via SGM527
After school entry/change, SGM527 verifies the user has authority for that school.

### BR-003: Filter Criteria Same as SST210
School, date from/to (DDMMYYYY), leave type (default MC), day code (optional). Day code validated against SZDAYC via TBLF04.

### BR-004: Subfile Shows Status 'W' Records Only
SSTLVDL2 keyed by status + school + leave date, status filter set to 'W'.

### BR-005: Option 'I' Calls SST207 (Enquiry)
Selecting 'I' on a subfile row calls SST207 with the application number.

### BR-006: Option 'A' Calls SST209 (Approve)
Selecting 'A' on a subfile row calls SST209 with the application number. SST209 sets status to 'A' (Approved). After SST209 returns, subfile is reloaded.

### BR-007: Date Range Mandatory and Validated
Same date validation as SST210 (ERR 01-09).

### BR-008: Date From Auto-Populated
If Date From is zero at start, the program finds the earliest 'W' record for the school from SSTLVDL2 and sets Date From to that record's leave date.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST208 called directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Set defaults: MC, current month dates]
    D --> E[Auto-populate Date From from first W record if zero]
    E --> F[Display SCR01 filter screen]
    F --> G{User action}
    G -- KA Exit --> H[End]
    G -- KB Search School SGM526 --> I[Check authority SGM527]
    I --> F
    G -- Enter filter --> J[Validate school, dates, day code]
    J --> K[Load subfile SSTLVDL2 status W]
    K --> L[Display subfile SCRN2]
    L --> M{User selects}
    M -- I Enquiry --> N[Call SST207 app#]
    N --> L
    M -- A Approve --> O[Call SST209 app#]
    O --> P[Reload subfile NEWOPT]
    P --> L
    M -- KA Exit --> H
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

Same as SST210 (school, date range, day code).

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
| Student Leave Detail L2 | SSTLVDL2 | Read | Status + School + Leave Date |
| Student Master Index | SSTMSX | Read | Student number |
| Store Reference | TBLSTR | Read | School number |
| School-User Allocation | SCHUALL1 | Read | User number |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

Same as SST210: ERR 01-09 (school, date, day code validations).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST207 | Leave detail enquiry | Available |
| SST209 | Approval execution | Available |
| SGM526 | School search | Available |
| SGM527 | School authority | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| SST209 source not analysed | Fields updated in SSTLVD on approval not fully documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

# SH Authorise Payment Req/Confirm
## Business Rules Wiki

**Module:** SH Authorise Payment Req/Confirm
**Primary Program:** SST214
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Allows the School Head to authorise relief payment requests for student medical leave records with status 'U' (Updated). Part of the Student Leave Application family, created 12/01/2026. Amended 15/09/2026 to change status label to 'SH Authorise For Payment Req/Confirm' and add logic to set status 'P' if relief pay flag is 'N'. No CLP -- direct RPG call. No SGM580 authentication. User identity and school resolved from MENUPRF and SCHUALL1. Authorisation action delegated to SST215.

**Note:** Part of the Student Leave Application family (SST205-SST216), all created Dec 2025 -- Jan 2026 by Janice Tay / TAYLH. This program was amended 15/09/2026.

| Program | Type | Purpose |
|---|---|---|
| SST214 | RPG OPM | Main SH authorisation list screen; routes to SST207 (enquiry) or SST215 (authorise) |
| SST207 | RPG OPM | Leave detail enquiry (option 'I') |
| SST215 | RPG OPM | Performs SH authorisation (option 'S') |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST214 (direct call, no CLP) |

No SGM580 authentication. School authority checked via SGM527.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authorise Relief Payment Request | P0 |
| US-002 | Review Leave Detail Before Authorising | P1 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number from MENUPRF -> SCHUALL1.

### BR-002: School Authority Check via SGM527
After school entry/change, SGM527 verifies the user has authority for that school.

### BR-003: Filter Criteria
School, date from/to (DDMMYYYY), leave type (default MC), day code (optional). Day code validated against SZDAYC via TBLF04.

### BR-004: Subfile Shows Status 'U' Records Only
SSTLVDL2 keyed by status + school + leave date, status filter set to 'U' (Updated by relief update step).

### BR-005: Date From Auto-Populated
If Date From is zero, system finds the first 'U' record for the school from SSTLVDL2.

### BR-006: Option 'I' Calls SST207 (Enquiry)
Selecting 'I' calls SST207 with the application number for read-only enquiry.

### BR-007: Option 'S' Calls SST215 (Authorise)
Selecting 'S' calls SST215 with the application number. SST215 performs school head authorisation. After SST215 returns, subfile is reloaded.

### BR-008: Amendment 15/09/2026 -- Relief Pay Flag
If relief pay flag = 'N', SST215 changes status to 'P' (Processed, no payment required) instead of the payment request flow. Otherwise status becomes 'S' (SH Authorised).

### BR-009: Date Range Mandatory and Validated
Same date validation as other family members (ERR 01-09).

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST214 called directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Auto-populate Date From from first U record if zero]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL2 status U]
    J --> K[Display subfile SCRN2]
    K --> L{User selects}
    L -- I Enquiry --> M[Call SST207]
    M --> K
    L -- S Authorise --> N[Call SST215 app#]
    N --> O[Reload subfile]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

Same as SST212/SST208/SST210 (ERR 01-09).

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | Direct call; user identity from MENUPRF |
| School selection | SGM527 school authority check |
| Authorisation | Intended for School Head role (no programmatic role check in SST214 itself) |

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

ERR 01-09: same set as other family members (school, date, day code validations).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST207 | Leave detail enquiry | Available |
| SST215 | SH authorisation execution | Available |
| SGM526 | School search | Available |
| SGM527 | School authority | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| SST215 source not analysed | Exact fields updated in SSTLVD on authorisation not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

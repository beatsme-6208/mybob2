# Void Student Leave Application
## Business Rules Wiki

**Module:** Void Student Leave Application
**Primary Program:** SST210
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Allows school staff to void student medical leave applications with status 'W' (Waiting). Part of the Student Leave Application family, created 06/01/2026. No CLP -- direct RPG call. No SGM580 authentication. User identity and school resolved from MENUPRF and SCHUALL1. Uses the same filter screen pattern as SST208 and SST212.

**Note:** Part of the Student Leave Application family (SST205-SST216), all created Dec 2025 -- Jan 2026 by Janice Tay / TAYLH.

| Program | Type | Purpose |
|---|---|---|
| SST210 | RPG OPM | Void leave application -- changes status to 'V' |
| SST207 | RPG OPM | Enquiry of leave detail (option 'I') |
| SST211 | RPG OPM | Performs the actual void action (option 'V') |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST210 (direct call, no CLP) |

No SGM580 authentication. School authority checked via SGM527.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View Waiting Leave Applications and Void | P0 |
| US-002 | Confirm School Authority Before Voiding | P1 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number from MENUPRF -> SCHUALL1.

### BR-002: School Authority Check via SGM527
After school entry/change, SGM527 verifies the user has authority to access that school's records.

### BR-003: Filter Criteria
Filter by school, date from/to (DDMMYYYY), leave type (default MC), day code (optional). Day code validated against SZDAYC table via TBLF04.

### BR-004: Subfile Shows Status 'W' Records Only
SSTLVDL2 (leave detail logical 2) is used, keyed by status + school + leave date. Status filter is set to 'W' (Waiting). Only waiting records are eligible for void.

### BR-005: Option 'I' Calls SST207 (Enquiry)
Selecting 'I' on a subfile row calls SST207 with the application number. SST207 displays full detail of the selected leave record.

### BR-006: Option 'V' Calls SST211 (Void)
Selecting 'V' on a subfile row calls SST211 with the application number. SST211 performs the status change to 'V' (Voided). After SST211 returns, subfile is reloaded.

### BR-007: Date Range Mandatory and Validated
Date From and Date To must be entered and in DDMMYYYY format. Date To must be >= Date From.

### BR-008: Read-Only Subfile Display
The subfile is read-only. All modifications happen through SST211.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST210 called directly] --> B[Resolve user# and school# from MENUPRF SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Set defaults: MC, current month dates]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Check authority SGM527]
    H --> E
    F -- Enter filter --> I[Validate school, dates, day code]
    I --> J[Load subfile SSTLVDL2 status W]
    J --> K[Display subfile SCRN2]
    K --> L{User selects}
    L -- I Enquiry --> M[Call SST207 with app#]
    L -- V Void --> N[Call SST211 with app#]
    N --> O[Reload subfile]
    O --> K
    L -- KA Exit --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule |
|---|---|
| School Number | Required; must exist in TBLSTR; user must have authority (SGM527) |
| Date From | Required; DDMMYYYY format |
| Date To | Required; DDMMYYYY format; >= Date From |
| Day Code | Optional; validated against SZDAYC table if entered |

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

| Error | Message |
|---|---|
| ERR 01 | Please enter school number. |
| ERR 02 | Please enter valid School number. |
| ERR 03 | You are not authorised to access this school. |
| ERR 04 | Please enter a valid day code. |
| ERR 05 | Date From must be entered. |
| ERR 06 | Date From must be in DDMMYYYY format. |
| ERR 07 | Date To must be entered. |
| ERR 08 | Date To must be in DDMMYYYY format. |
| ERR 09 | Date To must be >= Date From. |

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST207 | Leave detail enquiry | Available |
| SST211 | Void action execution | Available |
| SGM526 | School search | Available |
| SGM527 | School authority check | Available |
| DATE10 / DAT507 | Date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | Table lookup | Available (MMSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| SST211 source not analysed | Exact void logic (fields updated in SSTLVD) not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

# Student Leave Application Enquiry
## Business Rules Wiki

**Module:** Student Leave Application Enquiry
**Primary Program:** SST206
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Read-only enquiry for student medical leave applications. Displays leave records for a school within a date range. Part of the Student Leave Application family (SST205-SST216), created 05/01/2026. No CLP -- direct RPG call. No SGM580 authentication. User identity and school resolved from MENUPRF and SCHUALL1.

**Note:** This is part of a family of 7 related programs: SST205, SST206, SST208, SST210, SST212, SST214, SST216. All created Dec 2025 -- Jan 2026 by Janice Tay / TAYLH. No CLPs -- direct RPG calls.

| Program | Type | Purpose |
|---|---|---|
| SST206 | RPG OPM | Main leave application enquiry by date range |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST206 (direct call, no CLP) |

No SGM580 authentication. User school resolved via MENUPRF -> SCHUALL1. School 150 (EDU/Head office) is treated as an all-schools view (school name replaced with DSC,1 description).

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View Student Leave Applications by Date Range | P0 |
| US-002 | Filter by School, Date Range, Leave Type, and Day | P1 |

---

## Section 4: Business Rules

### BR-001: User Identity from MENUPRF
User ID from system job data. User school number resolved by chaining MENUPRF then SCHUALL1.

### BR-002: School 150 is All-Schools View
If the user's school is 150 (EDU head office), school number is set to 0 and store name is replaced with the DSC,1 description.

### BR-003: School Search via SGM526
Cmd02 allows user to search for a different school using SGM526. User must have authority for the selected school.

### BR-004: School Access Authority Check via SGM527
After school selection, SGM527 is called to verify the user has authority to access that school.

### BR-005: Leave Type Defaults to MC
Leave type (ZLLVTY) defaults to 'MC' on startup.

### BR-006: Date Defaults to Current Month
Date from defaults to start of current month; date to defaults to current date (from DATE10).

### BR-007: Subfile Filtered by SSTLVDL1
Leave records read from SSTLVDL1 (leave detail logical 1) keyed by school and leave date. Filter by: date range, day code, and leave type. All statuses included (read-only enquiry).

### BR-008: Day Code Validated via TBLF04
If a day code filter is entered, it is validated against the SZDAYC table via TBLF04.

### BR-009: Date Range Validated
Date From and Date To must be entered, in DDMMYYYY format. Date To must be >= Date From.

### BR-010: Read-Only Enquiry
No create, update, or delete.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST206 called directly] --> B[Resolve user# from MENUPRF, school# from SCHUALL1]
    B --> C[Get system date DATE10 and DAT507]
    C --> D[Set defaults: leave type MC, dates to current month]
    D --> E[Display SCR01 filter screen]
    E --> F{User action}
    F -- KA Exit --> G[End]
    F -- KB Search School SGM526 --> H[Validate school SGM527]
    H --> E
    F -- Enter filter and Enter --> I[Validate school, date range, day code]
    I --> J[Load subfile from SSTLVDL1 by school and date range]
    J --> K[Display subfile SCR2]
    K --> L{Roll or Cmd}
    L -- Roll --> K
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
| Date To | Required; DDMMYYYY format; must be >= Date From |
| Day Code | Optional; if entered, validated against SZDAYC table (TBLF04) |
| Leave Type | Optional; defaults to MC |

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
| Student Master Index | SSTMSX | Read | Student number (name lookup) |
| Screen Control | MENUCTL | Read | Record 1 |
| User Profile | MENUPRF | Read | User ID |
| School-User Allocation | SCHUALL1 | Read | User number |
| Store Reference | TBLSTR | Read | School number |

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

Note: ERR array declared as 20 elements x 60 chars; also a DSC array of 1 element x 30 chars for all-schools label.

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM526 | School search | Available |
| SGM527 | School authority check | Available |
| DATE10 | System date | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| TBLF04 | Table lookup (day code) | Available (MMSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete subfile display columns undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

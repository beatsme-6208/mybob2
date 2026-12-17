# On Demand Lesson Enquiry
## Business Rules Wiki

**Module:** On Demand Lesson Enquiry
**Primary Program:** SST961
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module displaying On Demand lesson schedules. No CLP wrapper; called directly. The user's default school is retrieved from SCHUALL1 at startup via MENUPRF. Created 19/06/2013.

| Program | Type | Purpose |
|---|---|---|
| SST961 | RPG OPM | Main subfile enquiry; no CLP; uses SSTMTFL2 and SSTMTFL4; created 19/06/2013 |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST961 (direct call, no CLP) |

No authentication. Direct call.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View On Demand Lesson Schedule by School | P0 |
| US-002 | Filter Lessons by Course or Student | P1 |

---

## Section 4: Business Rules

### BR-001: No Authentication
SST961 is called directly with no CLP or SGM580.

### BR-002: User Default School from SCHUALL1
Terminal user ID chained to MENUPRF to get user number; then SCHUALL1 chained to get default school (WTRNUM).

### BR-003: Store Name from TBLSTR
School/store name displayed from TBLSTR.

### BR-004: Class Type Filter for On Demand
WCMTYP = 'D' used as key into SGMCLM (class master by type).

### BR-005: Subfile from SSTMTFL2 and SSTMTFL4
SSTMTFL2 (logical 2) and SSTMTFL4 (logical 4, renamed as WSTMTFL4) are used for different access paths.

### BR-006: Course Unit from SGMCCU and Class from SGMCLM
Course and class details retrieved for subfile display.

### BR-007: Student Name from SSTMSX
Student name retrieved from SSTMSX for each row.

### BR-008: Read-Only Enquiry
No create, update, or delete.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST961 called directly] --> B[Open MENUCTL get header]
    B --> C[Chain MENUPRF get user#]
    C --> D[Chain SCHUALL1 get default school]
    D --> E[Get current date DATE10]
    E --> F[Display filter screen]
    F --> G{Input}
    G -- Cmd01=Exit --> H[End]
    G -- Filter --> I[Load subfile SSTMTFL2/SSTMTFL4]
    I --> J[Display subfile]
    J --> K{Roll or Cmd}
    K --> J
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules
No field-level validation (read-only).

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | None (direct call) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| On Demand Movement L2 | SSTMTFL2 | Read | - |
| On Demand Movement L4 | SSTMTFL4 | Read | - |
| Class Master (logical) | SGMCLM | Read | Class Type + School |
| Student Name Xref | SSTMSX | Read | Student Number |
| Course Unit Master | SGMCCU | Read | Course Unit |
| Store Reference | TBLSTR | Read | Store Number |
| School User Access | SCHUALL1 | Read | User + Default flag |
| Menu User Profile | MENUPRF | Read | User ID |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages
Full error messages require complete source analysis (ERR array 12 elements x 60 chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current date with century | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| No authentication | Unrestricted access |
| Full RPG source not fully analysed | Complete filter/display logic undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

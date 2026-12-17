# Class Enquiry By End Month
## Business Rules Wiki

**Module:** Class Enquiry By End Month
**Primary Program:** SGM688CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module displaying active classes filtered by end month. Created 22/12/2015 as a new enquiry complementing SGM611 (which was renamed when this was created). Uses SGMCLSL3 (class master logical 3) keyed by end month.

| Program | Type | Purpose |
|---|---|---|
| SGM688CL | CL Controller | SGM580 auth (SCH, min level 1); calls SGM688 with INNBR and STRNUM |
| SGM688 | RPG OPM | Main class end month subfile enquiry |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SGM688CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SGM688'). Terminates if CANCOD != 'OK'.

Note: MTDFLG is declared in the CLP as 'Y' but NOT passed to SGM688 (the CLP only passes INNBR and STRNUM). SGM688 is called without MTDFLG.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Classes by End Month | P0 |
| US-002 | Filter by School and End Month Range | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SGM688'. Terminates if CANCOD != 'OK'.

### BR-002: Subfile from SGMCLSL3 (Keyed by End Month)
Active class records loaded from SGMCLSL3 (class master logical 3, keyed by end month). Class details from SGMCLS; schedule from SGMCLJ; teacher from STCMST; course from SGMCCU/SGMCCUL2/SGMCCTL1; school from TBLSTR.

### BR-003: School and End Month Filter
User enters school (INNUMA/STRNUM) and an end month range to filter the class list.

### BR-004: Subfile Page Size
Subfile control from SGM688FM. Page size from complete source analysis required.

### BR-005: Read-Only Enquiry
No create, update, or delete.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SGM688CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SGM688 called INNBR STRNUM]
    E --> F[Display filter screen]
    F --> G{Input}
    G -- Cmd01=Exit --> D
    G -- Filter --> H[Load subfile SGMCLSL3 by end month]
    H --> I[Display subfile]
    I --> J{Roll or Cmd}
    J --> I
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules
No field-level validation found (read-only).

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Class Master L3 | SGMCLSL3 | Read | End Month key |
| Class Master | SGMCLS | Read | Class Number |
| Class Schedule | SGMCLJ | Read | Class Number |
| Teacher Master | STCMST | Read | Teacher Number |
| Course Unit | SGMCCU / SGMCCUL2 | Read | Course Unit |
| Course Code L1 | SGMCCTL1 | Read | Course Short Name |
| Store Reference | TBLSTR | Read | Store Number |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages
Full error messages require complete source analysis (ERR array 15 elements x 60 chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete filter/display logic undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

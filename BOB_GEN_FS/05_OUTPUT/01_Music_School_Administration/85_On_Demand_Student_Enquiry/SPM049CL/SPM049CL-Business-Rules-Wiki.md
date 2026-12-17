# On Demand Student Enquiry
## Business Rules Wiki

**Module:** On Demand Student Enquiry
**Primary Program:** SPM049CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module that displays On Demand student movement records. The CLP supports both standalone and called-from-other-program modes, passing student number, student type, class number, and a calling flag (CALFLG) to SPM049. Created 13/11/2009.

| Program | Type | Purpose |
|---|---|---|
| SPM049CL | CL Controller | SGM580 auth (SCH, min level 1); calls SPM049 with extended parameters |
| SPM049 | RPG OPM | Main subfile enquiry for On Demand students |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SPM049CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SPM049'). Terminates if CANCOD != 'OK'.

The CLP declares STUDN, TYPE, CLS#, and CALFLG parameters (all defaulting to zero/blank), allowing other programs to call SPM049CL with pre-populated values.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View On Demand Students | P0 |
| US-002 | Filter On Demand Students by Type or Class | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SPM049'. Terminates if CANCOD != 'OK'.

### BR-002: Parameters Allow Called vs Standalone Mode
Added 19/02/2003: STUDN and TYPE parameters allow caller programs to pre-populate the student and type. CALFLG differentiates standalone vs called enquiry mode. When called standalone, all params are zero/blank.

### BR-003: Authorised School Check
Added 13/01/2012: Changed to call check authorise school, includes check for sales team/staff file.

### BR-004: Subfile Loads from SSTMTF
On demand student movement records are loaded from SSTMTF (a movement file). Class info from SGMCLM, student name from SSTMSX, course from SGMCCU, store from TBLSTR.

### BR-005: Void and Cancel Records Excluded
Added 29/07/2010: Records with Void or Cancel status are excluded from the subfile. All other statuses are included.

### BR-006: Subfile Load Logic Changed 08/09/2015
Subfile load logic (LDSFLE) was changed on 08/09/2015.

### BR-007: Read-Only Enquiry
No create, update, or delete operations.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SPM049CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SPM049 called with INNBR STUDN TYPE CLS# CALFLG]
    E --> F[Display filter screen]
    F --> G{Input}
    G -- Cmd01=Exit --> D
    G -- Filter params --> H[Load subfile SSTMTF excluding Void/Cancel]
    H --> I[Display subfile]
    I --> J{Command or Roll}
    J -- Roll --> K[Next page]
    K --> I
    J -- Cmd01 --> D
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

No field-level validation found (read-only enquiry). Authorised school check performed.

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| View On Demand records | Authorised school check (added 13/01/2012) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| On Demand Movement | SSTMTF | Read | - |
| Class Master (logical) | SGMCLM | Read | Class Number |
| Student Name Xref | SSTMSX | Read | Student Number |
| Store Reference | TBLSTR | Read | Store Number |
| Course Unit Master | SGMCCU | Read | Course Unit |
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
| Full RPG source not fully analysed | Complete subfile filter and display logic not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

# Student Master Enquiry
## Business Rules Wiki

**Module:** Student Master Enquiry
**Primary Program:** SST645CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module that displays student master information. School staff can search for a student and view their master record details. Access is limited to schools the user is authorised for. Added 27/07/2022: access is blocked for students with manually inactive global membership (EMBSTS='I') unless the user has special authority (SST645A in SCHPAL).

| Program | Type | Purpose |
|---|---|---|
| SST645CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST645 with user number |
| SST645 | RPG OPM | Main read-only enquiry; displays student master record |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST645CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST645'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Student Master Record | P0 |
| US-002 | Search for a Student | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST645'. Terminates if CANCOD != 'OK'.

### BR-002: Access Restricted to Authorised Schools
Added 09/04/2003: Student records are filtered by schools the user is authorised to access.

### BR-003: Inactive Membership Blocks Access (Added 27/07/2022)
If the student's global membership (ECMMBR EMBSTS='I'), access is blocked unless the user has special authority (SST645A in SCHPAL). Users with YCHPSL from SCHPAL can override.

### BR-004: Read-Only Enquiry
This module is read-only. No create, update, or delete operations are performed.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST645CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SST645 called]
    E --> F[Get system date DATE10]
    F --> G[Check SCHPAL for special authority]
    G --> H[Display enquiry screen]
    H --> I{Input}
    I -- Cmd01=Exit --> J[End]
    I -- Student search --> K[Retrieve SSTMST ECMMBR]
    K --> L{EMBSTS=I and no special auth}
    L -- Yes --> M[Block access]
    L -- No --> N[Display student master data]
    N --> H
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Notes |
|---|---|---|
| Membership status | EMBSTS='I' blocks access without special authority | Added 27/07/2022 |
| School | Access limited to user's authorised schools | Added 09/04/2003 |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| View inactive member | Requires SST645A special authority in SCHPAL |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read | Student Number |
| Student Movement | SSTMTM | Read | Student + Class |
| Class Master | SGMCLS | Read | Class Number |
| Global Membership | ECMMBR | Read | Member Number |
| Member Cross-Reference | MKTCIDL1 | Read | Source + Reference |
| School User Access | SCHUALL1 | Read | User + Default flag |
| Special Access | SCHPAL | Read | Program name |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

Full error message enumeration requires complete source analysis (ERR array 15 elements x 60 chars).

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete field-by-field display rules not documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

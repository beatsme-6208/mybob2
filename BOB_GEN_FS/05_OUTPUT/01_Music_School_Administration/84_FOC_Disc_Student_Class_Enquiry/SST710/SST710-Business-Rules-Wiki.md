# FOC/Disc Student Class Enquiry
## Business Rules Wiki

**Module:** FOC/Disc Student Class Enquiry
**Primary Program:** SST710
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module displaying FOC (Free of Charge) and discounted student class records. The program is called directly with no CLP wrapper. It presents a subfile of student movement records with FOC/Discount status, with search capabilities by school, course code, and active month, or by student number. Created 11/12/2008.

| Program | Type | Purpose |
|---|---|---|
| SST710 | RPG OPM | Main subfile enquiry; no CLP wrapper; direct call |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST710 (direct call, no CLP) |

No authentication. Called directly.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View FOC/Disc Student Class List by School/Course/Month | P0 |
| US-002 | View FOC/Disc Student Class List by Student Number | P0 |

---

## Section 4: Business Rules

### BR-001: No Authentication
SST710 is called directly. No SGM580 or other authentication.

### BR-002: Two Search Modes
*IN41 = school/course/active month search mode. *IN42 = student number search mode. Keys toggle between the two modes via function key.

### BR-003: User Default School from SCHUALL1
The terminal user's default school is retrieved from SCHUALL1 at startup.

### BR-004: Store Name from TBLSTR
The school/store name is retrieved from TBLSTR using the school number for display.

### BR-005: Subfile Loads from SSTMTM/SSTMTML2
Student movement records with FOC or discount status are loaded. SSTMTML2 (logical 2) is used for student number search mode.

### BR-006: Class Details from SGMCLS/SGMCLSL1
Class information is retrieved from SGMCLS; SGMCLSL1 is used for alternate key access.

### BR-007: Teacher Information from SGMCLJ/SGMCLJL1
Teacher assignment is retrieved from SGMCLJ; SGMCLJL1 is used for alternate key access.

### BR-008: Course Code from SGMCCU/SGMCCTL1
Course unit number and course code short name are retrieved from SGMCCU; SGMCCTL1 (logical) is used for course name lookup.

### BR-009: Read-Only Enquiry
No create, update, or delete operations.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST710 called directly] --> B[Get user default school SCHUALL1]
    B --> C[Get store name TBLSTR]
    C --> D[Get current date DAT508]
    D --> E[Display SCRN1 filter screen]
    E --> F{Input}
    F -- Cmd01=Exit --> G[End]
    F -- IN41 School/Course/Month --> H[Load subfile from SSTMTM by school/course/month]
    F -- IN42 Student# --> I[Load subfile from SSTMTML2 by student number]
    H --> J[Display SCRN2 subfile]
    I --> J
    J --> K{Command or Roll}
    K -- RollUp/Down --> L[Load next/prev page]
    L --> J
    K -- Cmd01 --> G
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

No specific field-level validation found (read-only enquiry). Filter fields (school, course, month, student number) are used as search keys.

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | None (direct call, no authentication) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Movement | SSTMTM | Read | Student + Class + Date |
| Student Movement L2 | SSTMTML2 | Read | Student Number |
| Class Master | SGMCLS | Read | Class Number |
| Class Master L1 | SGMCLSL1 | Read | Alternate key |
| Class Teacher | SGMCLJ | Read | Class Number |
| Class Teacher L1 | SGMCLJL1 | Read | Alternate key |
| Course Unit Master | SGMCCU | Read | Course Unit |
| Course Code Control L1 | SGMCCTL1 | Read | Course Short Name |
| Student Discount | SSTDSH | Read | Student Number |
| Student Master | SSTMST | Read | Student Number |
| Menu User Profile | MENUPRF | Read | User ID |
| Store Reference | TBLSTR | Read | Store Number |
| School User Access | SCHUALL1 | Read | User + Default flag |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

Full error messages require complete source analysis (ERR array 10 elements x 60 chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Get current date | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| No authentication | Unrestricted access |
| Exact filter logic requires full RPG source analysis | Complete filter documentation pending |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

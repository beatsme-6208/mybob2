# FOC/Disc Student Class Enquiry
## Complete Functional Specification

**Module:** FOC/Disc Student Class Enquiry
**Primary Program:** SST710
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Status:** Draft

---

## Table of Contents
1. Executive Summary
2. Scope
3. Business Context
4. User Roles and Permissions
5. System Architecture
6. Program Inventory
7. Screen Descriptions
8. Business Rules
9. User Stories
10. Process Flow
11. Component Architecture
12. Data Model
13. Validation Rules
14. Error Messages
15. External Dependencies
16. Security
17. Performance Considerations
18. Modification History
19. Known Gaps and Risks
20. Appendix A - Dependency Table

---

## Section 1: Executive Summary
FOC/Disc Student Class Enquiry (SST710) displays a subfile of FOC (Free of Charge) and discounted student class enrolments. Created 11/12/2008 as a direct-call RPG with no CLP wrapper or authentication. Supports two search modes: by school/course/active month (*IN41) or by student number (*IN42).

---

## Section 2: Scope
**In scope:** Read-only display of FOC/discounted student movement records.
**Out of scope:** Modifications, registrations, FOC/discount management.

---

## Section 3: Business Context
Provides a consolidated view of complimentary and discounted enrolments for administrative oversight and reporting.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | No authentication; direct call |

---

## Section 5: System Architecture
SST710 is a standalone RPG with no CLP. Called directly by menu or by other programs. Uses two logical files for two search modes.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SST710 | RPG OPM | Standalone FOC/Disc subfile enquiry |

---

## Section 7: Screen Descriptions
SCRN1: Filter screen (school, course, active month, student). SCRN2: Subfile of FOC/disc class records.
(green-screen title: 'FOC/DISC STUDENT CLASS ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | No authentication | SST710-Business-Rules-Wiki.md |
| BR-002 | Two search modes via IN41/IN42 | SST710-Business-Rules-Wiki.md |
| BR-003 | Default school from SCHUALL1 | SST710-Business-Rules-Wiki.md |
| BR-004 | Store name from TBLSTR | SST710-Business-Rules-Wiki.md |
| BR-005 | Subfile from SSTMTM/SSTMTML2 | SST710-Business-Rules-Wiki.md |
| BR-006 | Class details from SGMCLS/SGMCLSL1 | SST710-Business-Rules-Wiki.md |
| BR-007 | Teacher from SGMCLJ/SGMCLJL1 | SST710-Business-Rules-Wiki.md |
| BR-008 | Course from SGMCCU/SGMCCTL1 | SST710-Business-Rules-Wiki.md |
| BR-009 | Read-only enquiry | SST710-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | View FOC/Disc Student Class List by School/Course/Month | SST710-User-Stories.md |
| US-002 | View FOC/Disc Student Class List by Student Number | SST710-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST710 direct call] --> B[Get default school SCHUALL1]
    B --> C[Get store name TBLSTR]
    C --> D[DAT508 current date]
    D --> E[Display SCRN1 filter]
    E --> F{Input}
    F -- Cmd01 --> Z[End]
    F -- IN41 filter --> G[Load subfile from SSTMTM by school/course/month]
    F -- IN42 student# --> H[Load subfile from SSTMTML2 by student]
    G --> I[Display SCRN2 subfile]
    H --> I
    I --> J{Roll or Cmd01}
    J -- Roll --> K[Next/prev page]
    K --> I
    J -- Cmd01 --> Z
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST710 --> DAT508
    SST710 --> DAT507
    SST710 --> SSTMTM[(Student Movement)]
    SST710 --> SSTMTML2[(Student Movement L2)]
    SST710 --> SGMCLS[(Class Master)]
    SST710 --> SGMCLJ[(Class Teacher)]
    SST710 --> SGMCCU[(Course Unit)]
    SST710 --> SGMCCTL1[(Course Code L1)]
    SST710 --> SSTDSH[(Student Discount)]
    SST710 --> SSTMST[(Student Master)]
    SST710 --> TBLSTR[(Store Reference)]
    SST710 --> SCHUALL1[(School User Access)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Student Movement | SSTMTM | Read | Student + Class + Date |
| Student Movement L2 | SSTMTML2 | Read | Student Number |
| Class Master | SGMCLS / SGMCLSL1 | Read | Class Number |
| Class Teacher | SGMCLJ / SGMCLJL1 | Read | Class Number |
| Course Unit | SGMCCU | Read | Course Unit |
| Course Code L1 | SGMCCTL1 | Read | Course Short Name |
| Student Discount | SSTDSH | Read | Student Number |
| Student Master | SSTMST | Read | Student Number |
| Store Reference | TBLSTR | Read | Store Number |
| School User Access | SCHUALL1 | Read | User + Default flag |

---

## Section 13: Validation Rules
No field-level validation (read-only). Filter fields used as search keys.

---

## Section 14: Error Messages
Full messages require complete source analysis (ERR array 10 x 60).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current date | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

---

## Section 16: Security
No authentication. Unrestricted access.

---

## Section 17: Performance Considerations
Subfile loads from SSTMTM. For large schools with many FOC/disc students, page load may be slow without filtering.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 11/12/2008 | Janice Tay | Program created |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| No authentication | Unrestricted access to FOC/disc data |
| Filter logic requires full source analysis | Complete subfile filtering not documented |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| DAT508 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

# Student Details Enquiry
## Complete Functional Specification

**Module:** Student Details Enquiry
**Primary Program:** SST825CL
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
Student Details Enquiry (SST825CL) is a read-only module for viewing detailed student information including class history. Access is restricted to authorised schools. Since 27/07/2022, manually inactive global membership blocks access unless the user holds SST604A special authority in SCHPAL.

---

## Section 2: Scope
**In scope:** Read-only detailed display of student and class history data.
**Out of scope:** Any modifications to student records.

---

## Section 3: Business Context
Provides a comprehensive student view for school staff needing more detail than the standard master enquiry.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH); authorised schools |
| Special Authority (SST604A) | Can view inactive member records |

---

## Section 5: System Architecture
SST825CL authenticates and calls SST825 without additional parameters. All logic in SST825.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SST825CL | CL | Controller: auth then call SST825 |
| SST825 | RPG OPM | Main read-only detailed enquiry |

---

## Section 7: Screen Descriptions
Enquiry screen showing student details and class history.
(green-screen title: 'STUDENT DETAILS ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SST825CL-Business-Rules-Wiki.md |
| BR-002 | Access restricted to authorised schools via SCHUAL | SST825CL-Business-Rules-Wiki.md |
| BR-003 | Inactive membership blocks access without SST604A | SST825CL-Business-Rules-Wiki.md |
| BR-004 | User number retrieved from MENUPRF | SST825CL-Business-Rules-Wiki.md |
| BR-005 | Read-only enquiry | SST825CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and View Student Details | SST825CL-User-Stories.md |
| US-002 | Browse Student Class History | SST825CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST825CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SST825 called]
    D --> E[MENUPRF user number lookup]
    E --> F[SCHUAL access level]
    F --> G[SCHPAL SST604A special access]
    G --> H[Display enquiry screen]
    H --> I{Input}
    I -- Cmd01 --> Z
    I -- Student# --> J[Retrieve SSTMST SSTMTM ECMMBR]
    J --> K{EMBSTS=I no special auth}
    K -- Yes --> L[Block]
    L --> H
    K -- No --> M[Display details]
    M --> H
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST825CL --> SGM580
    SST825CL --> SST825[SST825 RPG]
    SST825 --> MENUPRF[(Menu User Profile)]
    SST825 --> SCHUAL[(School User Access)]
    SST825 --> SCHPAL[(Special Access)]
    SST825 --> SSTMST[(Student Master)]
    SST825 --> SSTMTM[(Student Movement)]
    SST825 --> SGMCLS[(Class Master)]
    SST825 --> ECMMBR[(Global Membership)]
    SST825 --> MKTCIDL1[(Member Xref)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read | Student Number |
| Student Movement | SSTMTM | Read | Student + Class + Date |
| Class Master | SGMCLS | Read | Class Number |
| Global Membership | ECMMBR | Read | Member Number |
| Menu User Profile | MENUPRF | Read | User ID |
| School User Access | SCHUAL | Read | User Number |
| Member Cross-Reference | MKTCIDL1 | Read | Source + Reference |
| Special Access | SCHPAL | Read | Program 'SST604A' |

---

## Section 13: Validation Rules
Access control via ECMMBR EMBSTS and SCHPAL (SST604A).

---

## Section 14: Error Messages
Full messages require complete source analysis (ERR array 15 x 60).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |

---

## Section 16: Security
SGM580 auth. School-level restriction via SCHUAL. Special authority SCHPAL for inactive override.

---

## Section 17: Performance Considerations
Read-only. Performance depends on SSTMTM size for students with long class history.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 22/02/2007 | Janice Tay | Program created (noted in header) |
| 27/07/2022 | TAYLH | Block view for inactive membership; SST604A special authority |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| Full field display logic not enumerated | Complete screen docs require full source analysis |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

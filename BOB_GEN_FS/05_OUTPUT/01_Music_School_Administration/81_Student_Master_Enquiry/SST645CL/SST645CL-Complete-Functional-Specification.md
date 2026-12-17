# Student Master Enquiry
## Complete Functional Specification

**Module:** Student Master Enquiry
**Primary Program:** SST645CL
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
Student Master Enquiry (SST645CL) is a read-only module for viewing student master information. It restricts access to schools the user is authorised for. Since 27/07/2022, manually inactive global membership blocks access unless the user has special authority (SST645A in SCHPAL).

---

## Section 2: Scope
**In scope:** Read-only display of student master data.
**Out of scope:** Any create, update, or delete operations.

---

## Section 3: Business Context
School staff use this module to look up student information without risk of accidental modification.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Minimum level 1 (SGM580 SCH); authorised schools only |
| Special Authority (SST645A) | Can view inactive member records |

---

## Section 5: System Architecture
SST645CL authenticates and calls SST645. All display logic is in SST645.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SST645CL | CL | Controller: auth then call SST645 |
| SST645 | RPG OPM | Main read-only enquiry |

---

## Section 7: Screen Descriptions
Single enquiry screen displaying student master fields. Full field details require complete RPG source analysis.
(green-screen title: 'STUDENT MASTER ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SST645CL-Business-Rules-Wiki.md |
| BR-002 | Access restricted to authorised schools | SST645CL-Business-Rules-Wiki.md |
| BR-003 | Inactive membership blocks access without SST645A | SST645CL-Business-Rules-Wiki.md |
| BR-004 | Read-only enquiry - no modifications | SST645CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and View Student Master Record | SST645CL-User-Stories.md |
| US-002 | Search for a Student | SST645CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST645CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SST645 called]
    D --> E[Check SCHPAL SST645A special access]
    E --> F[Display enquiry screen]
    F --> G{Input}
    G -- Cmd01 --> Z
    G -- Student# --> H[Retrieve SSTMST ECMMBR]
    H --> I{EMBSTS=I and no special auth}
    I -- Yes --> J[Block access]
    J --> F
    I -- No --> K[Display student master data]
    K --> F
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST645CL --> SGM580
    SST645CL --> SST645[SST645 RPG]
    SST645 --> DATE10
    SST645 --> DAT507
    SST645 --> SSTMST[(Student Master)]
    SST645 --> SSTMTM[(Student Movement)]
    SST645 --> ECMMBR[(Global Membership)]
    SST645 --> MKTCIDL1[(Member Xref)]
    SST645 --> SCHUALL1[(School User Access)]
    SST645 --> SCHPAL[(Special Access)]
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
| Member Cross-Reference | MKTCIDL1 | Read | Source 'C' + Student |
| School User Access | SCHUALL1 | Read | User + Default flag |
| Special Access | SCHPAL | Read | Program 'SST645A' |

---

## Section 13: Validation Rules
Access control via ECMMBR EMBSTS and SCHPAL.

---

## Section 14: Error Messages
Full error messages require complete source analysis (ERR array 15 x 60).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| DATE10 | Current date | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

---

## Section 16: Security
SGM580 auth. School-level access restriction. Special authority SCHPAL for inactive member override.

---

## Section 17: Performance Considerations
Read-only; no write operations. Performance depends on SSTMST file size.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 09/04/2003 | TeeCH | Allow access by authorised school only |
| 22/02/2012 | Janice Tay | Added SCHUAL check for sales team/staff access |
| 27/07/2022 | TAYLH | Block view for inactive membership; added SST645A special authority |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| Full field display logic not enumerated | Complete screen field documentation requires source analysis |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| DATE10 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

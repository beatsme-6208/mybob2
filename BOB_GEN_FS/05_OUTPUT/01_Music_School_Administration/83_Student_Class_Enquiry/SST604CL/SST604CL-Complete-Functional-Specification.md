# Student Class Enquiry
## Complete Functional Specification

**Module:** Student Class Enquiry
**Primary Program:** SST604CL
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
Student Class Enquiry (SST604CL) displays a subfile of a student's class enrolment history with payment indicators (FOC, Discount, GIRO), financial data (deposit, bad debt), and links to related enquiries (bounced cheque, bad debt, payment, on-demand class). The module has no authentication in the CLP and is called by many other programs as a sub-enquiry with pre-populated parameters.

---

## Section 2: Scope
**In scope:** Read-only subfile display of student class history and financial indicators.
**Out of scope:** Modifications, registrations, or payment processing.

---

## Section 3: Business Context
SST604 is one of the most widely called enquiry programs in the system. It serves as the standard view for a student's class history across registration, adjustment, and enquiry workflows.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | No authentication; direct call |
| Special Authority (SST604A) | Can view inactive member records |

---

## Section 5: System Architecture
SST604CL passes parameters (student, class, startdt, MTDFLG='M') to SST604. All logic is in SST604. When called from other programs, those programs populate student/class/startdt to pre-select.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SST604CL | CL | Thin caller: no auth, pass MTDFLG='M' |
| SST604 | RPG OPM | Main subfile class history enquiry |
| SST609 | RPG OPM | Student payment enquiry (sub-call) |
| SGM663 | RPG OPM | On demand class enquiry (sub-call) |

---

## Section 7: Screen Descriptions
SCRN1: Student selection. SCRN2: Subfile of class movements with financial indicators.
(green-screen title: 'STUDENT CLASS ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | No SGM580 auth in CLP | SST604CL-Business-Rules-Wiki.md |
| BR-002 | MTDFLG='M' passed | SST604CL-Business-Rules-Wiki.md |
| BR-003 | Inactive membership blocks without SST604A | SST604CL-Business-Rules-Wiki.md |
| BR-004 | Subfile from SSTMTM | SST604CL-Business-Rules-Wiki.md |
| BR-005 | FOC/Discount indicators | SST604CL-Business-Rules-Wiki.md |
| BR-006 | GIRO status and start month | SST604CL-Business-Rules-Wiki.md |
| BR-007 | LMS email (added 14/04/2025) | SST604CL-Business-Rules-Wiki.md |
| BR-008 | e-Statement LAST sent date (added 01/08/2025) | SST604CL-Business-Rules-Wiki.md |
| BR-009 | Bad debt display Cmd 12 (added 03/08/2021) | SST604CL-Business-Rules-Wiki.md |
| BR-010 | Bounced/invalid cheque Cmd 11 | SST604CL-Business-Rules-Wiki.md |
| BR-011 | Other membership SSFRA displayed | SST604CL-Business-Rules-Wiki.md |
| BR-012 | NRIC last 4 chars only (added 15/07/2019) | SST604CL-Business-Rules-Wiki.md |
| BR-013 | Deposit amount displayed | SST604CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | View Student Class Enrolment History | SST604CL-User-Stories.md |
| US-002 | View Class Details and Payment Status | SST604CL-User-Stories.md |
| US-003 | Access Linked Enquiry Functions | SST604CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST604CL no auth] --> B[Call SST604 MTDFLG=M]
    B --> C[MENUPRF user lookup SCHPAL SST604A]
    C --> D[SCRN1 student selection]
    D --> E{Input}
    E -- Cmd01 --> Z[End]
    E -- Student# --> F[Load SCRN2 subfile from SSTMTM]
    F --> G{EMBSTS=I or J no auth}
    G -- Yes --> H[Block]
    H --> D
    G -- No --> I[Display subfile]
    I --> J{Command or option}
    J -- Cmd 11 --> K[Bounced/Invalid chq]
    J -- Cmd 12 --> L[Bad debt detail]
    J -- Row option --> M[SST609 or SGM663]
    K --> I
    L --> I
    M --> I
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST604CL --> SST604[SST604 RPG]
    SST604 --> MENUPRF[(Menu User Profile)]
    SST604 --> SCHPAL[(Special Access)]
    SST604 --> SSTMST[(Student Master)]
    SST604 --> SSTMTM[(Student Movement)]
    SST604 --> SGMCLS[(Class Master)]
    SST604 --> ECMMBR[(Global Membership)]
    SST604 --> SSTDSH[(Student Discount)]
    SST604 --> SST609
    SST604 --> SGM663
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
| Student Discount | SSTDSH | Read | Student Number |
| Other Membership | SSTMSY | Read | Student Number |
| Payment Master | SPMPSY | Read | - |
| Menu User Profile | MENUPRF | Read | User ID |
| Special Access | SCHPAL | Read | Program 'SST604A' |

---

## Section 13: Validation Rules
Access control via ECMMBR EMBSTS ('I'/'J') and SCHPAL (SST604A).

---

## Section 14: Error Messages
Full messages require complete source analysis (ERR array 10 x 60).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SST609 | Student payment enquiry | Available |
| SGM663 | On demand class enquiry | Available |

---

## Section 16: Security
No CLP-level authentication. Special authority SCHPAL for inactive access.

---

## Section 17: Performance Considerations
Subfile loads all movement records for the student from SSTMTM. Students with long history may require paging.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 08/01/2001 | Janice Tay | Program created |
| 17/02/2003 | TAYLH | Add SGMCLJL1 for teacher lookup |
| 27/05/2003 | TAYLH | Add FOC/Discount indicator |
| 07/10/2003 | TAYLH | Add Cmd 11 bounced cheque enquiry; get student name from param |
| 17/02/2004 | TAYLH | Add GIRO status |
| 14/05/2004 | TAYLH | Show NIRC/Tel home/Pager/Deposit |
| 14/09/2004 | TAYLH | Add GIRO start month in subfile |
| 14/12/2004 | TAYLH | FOC/Disc course fee check |
| 14/03/2006 | TAYLH | Remove course unit enq; add FOC/DSC details |
| 12/09/2006 | TAYLH | Function key: teacher to OS enquiry |
| 10/07/2008 | TAYLH | Change screen header |
| 15/12/2008 | TAYLH | Add check if call flag 'S' stop inq master |
| 11/11/2009 | TAYLH | Add on demand class in subfile |
| 09/01/2010 | TAYLH | On demand class enquiry to SGM663 |
| 30/07/2012 | TAYLH | Add param WDSCAM in SST609 |
| 30/06/2016 | TAYLH | Display other membership SSFRA/Hometeam |
| 15/07/2019 | TAYLH | Display last 4 chars of NRIC |
| 03/08/2021 | TAYLH | Bad debt amount display; Cmd 12 |
| 27/07/2022 | TAYLH | Inactive membership block; SST604A special authority |
| 01/02/2023 | TAYLH | Amend subfile load logic |
| 14/04/2025 | TAYLH | LMS email (*IN15) |
| 01/08/2025 | TAYLH | e-Statement email (*IN17) |
| 27/10/2025 | TAYLH | Rename e-statement to e-statement LAST sent |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| No authentication in CLP | Direct caller or terminal users have unrestricted access |
| MTDFLG usage requires full RPG analysis | Modify mode vs enquiry mode not fully documented |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SST609 | Payment enquiry | BIBASSRC/SCSRC | Available |
| SGM663 | On demand class enquiry | BIBASSRC/SCSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

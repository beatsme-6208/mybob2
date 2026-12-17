# On Demand Student Enquiry
## Complete Functional Specification

**Module:** On Demand Student Enquiry
**Primary Program:** SPM049CL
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
On Demand Student Enquiry (SPM049CL) displays On Demand student movement records from SSTMTF, excluding Void and Cancel statuses. The CLP supports both standalone and called-from-other-program modes via STUDN, TYPE, CLS#, and CALFLG parameters. Created 13/11/2009.

---

## Section 2: Scope
**In scope:** Read-only display of On Demand student movement records.
**Out of scope:** Modifications, registrations, or payment processing.

---

## Section 3: Business Context
On Demand courses (also called SSTMTF records) are lesson-based courses with flexible scheduling. This enquiry provides a consolidated view of such enrolments.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH); authorised school check |

---

## Section 5: System Architecture
SPM049CL authenticates then calls SPM049 with extended parameters. All logic in SPM049.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SPM049CL | CL | Controller: auth then call SPM049 |
| SPM049 | RPG OPM | Main On Demand student subfile enquiry |

---

## Section 7: Screen Descriptions
Subfile screen displaying On Demand student records.
(green-screen title: 'ON DEMAND STUDENT ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SPM049CL-Business-Rules-Wiki.md |
| BR-002 | STUDN TYPE CLS# CALFLG for called vs standalone | SPM049CL-Business-Rules-Wiki.md |
| BR-003 | Authorised school check (added 13/01/2012) | SPM049CL-Business-Rules-Wiki.md |
| BR-004 | Subfile from SSTMTF | SPM049CL-Business-Rules-Wiki.md |
| BR-005 | Void/Cancel excluded (added 29/07/2010) | SPM049CL-Business-Rules-Wiki.md |
| BR-006 | Load logic changed 08/09/2015 | SPM049CL-Business-Rules-Wiki.md |
| BR-007 | Read-only enquiry | SPM049CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and View On Demand Students | SPM049CL-User-Stories.md |
| US-002 | Filter On Demand Students by Type or Class | SPM049CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SPM049CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SPM049 called with params]
    D --> E[Display filter screen]
    E --> F{Input}
    F -- Cmd01 --> Z
    F -- Filter --> G[Load subfile SSTMTF excl Void/Cancel]
    G --> H[Display subfile]
    H --> I{Roll or Cmd}
    I --> H
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SPM049CL --> SGM580
    SPM049CL --> SPM049[SPM049 RPG]
    SPM049 --> SSTMTF[(On Demand Movement)]
    SPM049 --> SGMCLM[(Class Master)]
    SPM049 --> SSTMSX[(Student Name Xref)]
    SPM049 --> TBLSTR[(Store Reference)]
    SPM049 --> SGMCCU[(Course Unit)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| On Demand Movement | SSTMTF | Read | - |
| Class Master | SGMCLM | Read | Class Number |
| Student Name Xref | SSTMSX | Read | Student Number |
| Course Unit | SGMCCU | Read | Course Unit |
| Store Reference | TBLSTR | Read | Store Number |

---

## Section 13: Validation Rules
Authorised school check; Void/Cancel exclusion.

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
SGM580 auth. School-level authorisation check.

---

## Section 17: Performance Considerations
Subfile from SSTMTF. Load logic changed 08/09/2015 for performance.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 13/11/2009 | Tee Chong Hong | Program created |
| 11/01/2010 | Tee Chong Hong | Differentiate calling vs standalone mode |
| 29/07/2010 | Janice Tay | Include all except Void/Cancel |
| 13/01/2012 | Janice Tay | Change to call check authorised school |
| 08/09/2015 | TAYLH | Change subfile load logic |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| Full RPG not fully analysed | Complete display logic not documented |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

# Class Master Enquiry
## Complete Functional Specification

**Module:** Class Master Enquiry
**Primary Program:** SGM602CL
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
Class Master Enquiry (SGM602CL) provides a read-only subfile for searching class master records. The CLP passes CLNUM=99999999 to prevent class selection by option 'X', enforcing enquiry-only use from the menu. Created 01/03/2001; last updated 26/06/2020.

---

## Section 2: Scope
**In scope:** Read-only search and display of class master data.
**Out of scope:** Modifications to class records (see class master maintenance).

---

## Section 3: Business Context
Staff use this module to look up class details including schedule, teacher, course, and status without risk of modification.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH) |
| Authorised user | Required to view On Demand class type |

---

## Section 5: System Architecture
SGM602CL authenticates and calls SGM602 with STRNUM and CLNUM=99999999. All logic in SGM602.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SGM602CL | CL | Controller: auth then call SGM602 |
| SGM602 | RPG OPM | Main class search subfile enquiry |

---

## Section 7: Screen Descriptions
Subfile screen displaying class records with schedule, teacher, course, type, and status.
(green-screen title: 'CLASS MASTER ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SGM602CL-Business-Rules-Wiki.md |
| BR-002 | CLNUM=99999999 disables row selection | SGM602CL-Business-Rules-Wiki.md |
| BR-003 | Two search modes IN41/IN42 | SGM602CL-Business-Rules-Wiki.md |
| BR-004 | Class schedule from SGMCLJ/SGMCLJL1 | SGM602CL-Business-Rules-Wiki.md |
| BR-005 | Month filter selects class by actual start month | SGM602CL-Business-Rules-Wiki.md |
| BR-006 | Course code and class type added 13/12/2010 | SGM602CL-Business-Rules-Wiki.md |
| BR-007 | KIOSK class count added 31/05/2019 | SGM602CL-Business-Rules-Wiki.md |
| BR-008 | Read-only enquiry | SGM602CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Search for a Class by School/Course/Month/Day | SGM602CL-User-Stories.md |
| US-002 | Search for a Class by School/Class Number | SGM602CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SGM602CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SGM602 STRNUM CLNUM=99999999]
    D --> E[Display filter screen]
    E --> F{Input}
    F -- Cmd01 --> Z
    F -- IN41 filter --> G[Load subfile by school/course/month/day]
    F -- IN42 filter --> H[Load subfile by school/class#]
    G --> I[Display subfile]
    H --> I
    I --> F
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SGM602CL --> SGM580
    SGM602CL --> SGM602[SGM602 RPG]
    SGM602 --> SGMCLS[(Class Master)]
    SGM602 --> SGMCLM[(Class Master Logical)]
    SGM602 --> SGMCLJ[(Class Schedule)]
    SGM602 --> SGMCLJL1[(Class Schedule L1)]
    SGM602 --> STCMST[(Teacher Master)]
    SGM602 --> SGMCCT[(Course Code)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Class Master | SGMCLS | Read | Class Number |
| Class Master Logical | SGMCLM / SGMCLML1 | Read | Various |
| Class Schedule | SGMCLJ / SGMCLJL1 | Read | Class Number |
| Teacher Master | STCMST | Read | Teacher Number |
| Course Code | SGMCCT | Read | Course Code |

---

## Section 13: Validation Rules
No field-level validation (read-only). Two search modes.

---

## Section 14: Error Messages
Error message 10 prompts cancellation of class master maintenance (09/05/2002).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |

---

## Section 16: Security
SGM580 auth. On Demand class type restricted to authorised users.

---

## Section 17: Performance Considerations
Subfile loads from SGMCLS. For large schools, month filter significantly reduces result set.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 01/03/2001 | Janice Tay | Program created |
| 05/04/2002 | TAYLH | Fetch SGMCLJ once; month filter; active/inactive class logic |
| 25/09/2003 | TAYLH | Change error message |
| 13/12/2010 | TAYLH | Add course code and class type; On Demand restriction |
| 08/02/2012 | TAYLH | Change authorised schools calling program |
| 31/05/2019 | TAYLH | Add KIOSK class count |
| 26/06/2020 | TAYLH | Amend program logic |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| Full RPG not fully analysed | Complete display logic undocumented |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

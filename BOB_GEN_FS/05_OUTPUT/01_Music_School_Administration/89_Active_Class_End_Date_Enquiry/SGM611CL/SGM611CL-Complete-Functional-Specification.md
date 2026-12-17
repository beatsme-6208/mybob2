# Active Class End Date Enquiry
## Complete Functional Specification

**Module:** Active Class End Date Enquiry
**Primary Program:** SGM611CL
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
Active Class End Date Enquiry (SGM611CL) displays active classes with their end dates. MTDFLG='Y' passed from the CLP allows authorised users to update end dates. The CLP creates a WRKSST session work file because SGM611 may internally call SGM600. Created 24/01/2002.

---

## Section 2: Scope
**In scope:** View active class end dates; optionally update end dates.
**Out of scope:** Creating or deleting class records.

---

## Section 3: Business Context
Monitoring class end dates helps school staff plan transitions and class renewals.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH) |
| Authorised user (I/M level) | Can update class end dates |

---

## Section 5: System Architecture
SGM611CL authenticates, creates WRKSST, and calls SGM611 with MTDFLG='Y'. SGM611 may internally call SGM600.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SGM611CL | CL | Controller: auth, WRKSST, call SGM611 |
| SGM611 | RPG OPM | Main class end date enquiry/update |
| SGM600 | RPG OPM | Class master maintenance (called internally if needed) |

---

## Section 7: Screen Descriptions
Subfile screen displaying active classes with end dates.
(green-screen title: 'ACTIVE CLASS END DATE ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SGM611CL-Business-Rules-Wiki.md |
| BR-002 | WRKSST created before call | SGM611CL-Business-Rules-Wiki.md |
| BR-003 | MTDFLG='Y' allows modify mode | SGM611CL-Business-Rules-Wiki.md |
| BR-004 | Subfile from SGMCLSL2 | SGM611CL-Business-Rules-Wiki.md |
| BR-005 | Student count checked if end date = 0 | SGM611CL-Business-Rules-Wiki.md |
| BR-006 | End month selection flag (added 01/09/2015) | SGM611CL-Business-Rules-Wiki.md |
| BR-007 | WRKSST cleared after call | SGM611CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and View Active Class End Dates | SGM611CL-User-Stories.md |
| US-002 | Update a Class End Date | SGM611CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SGM611CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[MBRGET ADDMBR WRKSST]
    D --> E[SGM611 INNBR STRNUM MTDFLG=Y]
    E --> F[View/update end dates]
    F --> G[DLTOVR ZAPMBR WRKSST]
    G --> Z
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SGM611CL --> SGM580
    SGM611CL --> MBRGET
    SGM611CL --> ADDMBR
    SGM611CL --> ZAPMBR
    SGM611CL --> SGM611[SGM611 RPG]
    SGM611 --> SGMCLSL2[(Class Master L2)]
    SGM611 --> SGMCLS[(Class Master)]
    SGM611 --> SGMCLJ[(Class Schedule)]
    SGM611 --> STCMST[(Teacher Master)]
    SGM611 --> TBLSTR[(Store Reference)]
    SGM611 --> SSTMTML2[(Student Movement L2)]
    SGM611 --> SGM600
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Class Master L2 | SGMCLSL2 | Read | - |
| Class Master | SGMCLS | Read | Class Number |
| Class Schedule | SGMCLJ | Read | Class Number |
| Teacher Master | STCMST | Read | Teacher Number |
| Course Unit | SGMCCU / SGMCCUL1 | Read | Course Unit |
| Store Reference | TBLSTR | Read | Store Number |
| Student Movement L2 | SSTMTML2 | Read | - |

---

## Section 13: Validation Rules
End date update requires 'I' or 'M' authority. Full validation requires complete source analysis.

---

## Section 14: Error Messages
Error msg 10 (added 05/09/2002) prompts cancellation of class master maintenance. ERR array 15 x 60.

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| MBRGET | Member name generator | Not confirmed in BIBASSRC |
| ADDMBR | Work file create | Not confirmed in BIBASSRC |
| ZAPMBR | Work file clear | Not confirmed in BIBASSRC |
| SGM600 | Class master maintenance | Available |

---

## Section 16: Security
SGM580 auth. 'I'/'M' authority for end date update.

---

## Section 17: Performance Considerations
SGMCLSL2 (active class logical) limits results to active classes. Pagination via subfile.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 24/01/2002 | Janice Tay | Program created |
| 05/09/2002 | TAYLH | Add error msg 10 for class maintenance cancellation |
| 05/12/2003 | TAYLH | Check student count if end date = 0 |
| 10/11/2008 | TAYLH | Add MTDFLG; allow direct call with 0 user/store; remove school required |
| 01/09/2015 | TAYLH | Add flag for end month selection mode |
| 28/12/2015 | TAYLH | Rename heading (new SGM688 created) |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| MBRGET / ADDMBR / ZAPMBR not confirmed | Program failure risk |
| Full RPG not fully analysed | Complete update logic undocumented |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| MBRGET | Member name generator | BIBASSRC | Not confirmed |
| ADDMBR | Work file create | BIBASSRC | Not confirmed |
| ZAPMBR | Work file clear | BIBASSRC | Not confirmed |
| SGM600 | Class master maintenance | BIBASSRC/SCSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

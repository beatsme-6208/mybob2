# On Demand Lesson Enquiry
## Complete Functional Specification

**Module:** On Demand Lesson Enquiry
**Primary Program:** SST961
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
On Demand Lesson Enquiry (SST961) displays a subfile of On Demand lesson records (class type 'D'). No CLP wrapper or authentication. User's default school derived from SCHUALL1. Created 19/06/2013.

---

## Section 2: Scope
**In scope:** Read-only display of On Demand lesson records.
**Out of scope:** Modifications, registrations.

---

## Section 3: Business Context
On Demand lessons are individually scheduled lessons for On Demand course types. This module provides visibility into scheduled lesson records.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | No authentication; direct call |

---

## Section 5: System Architecture
SST961 is a standalone RPG. No CLP. Direct call.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SST961 | RPG OPM | Main On Demand lesson subfile enquiry |

---

## Section 7: Screen Descriptions
Subfile screen displaying On Demand lesson records.
(green-screen title: 'ON DEMAND LESSON ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | No authentication | SST961-Business-Rules-Wiki.md |
| BR-002 | Default school from SCHUALL1 via MENUPRF | SST961-Business-Rules-Wiki.md |
| BR-003 | Store name from TBLSTR | SST961-Business-Rules-Wiki.md |
| BR-004 | Class type 'D' filter via SGMCLM | SST961-Business-Rules-Wiki.md |
| BR-005 | Subfile from SSTMTFL2 and SSTMTFL4 | SST961-Business-Rules-Wiki.md |
| BR-006 | Course from SGMCCU; student name from SSTMSX | SST961-Business-Rules-Wiki.md |
| BR-007 | Read-only enquiry | SST961-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | View On Demand Lesson Schedule by School | SST961-User-Stories.md |
| US-002 | Filter Lessons by Course or Student | SST961-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST961 direct call] --> B[MENUCTL header]
    B --> C[MENUPRF user# SCHUALL1 default school]
    C --> D[DATE10 current date]
    D --> E[Display filter screen]
    E --> F{Input}
    F -- Cmd01 --> Z[End]
    F -- Filter --> G[Load subfile SSTMTFL2/L4]
    G --> H[Display subfile]
    H --> F
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST961 --> DATE10
    SST961 --> MENUPRF[(Menu User Profile)]
    SST961 --> SCHUALL1[(School User Access)]
    SST961 --> TBLSTR[(Store Reference)]
    SST961 --> SSTMTFL2[(On Demand L2)]
    SST961 --> SSTMTFL4[(On Demand L4)]
    SST961 --> SGMCLM[(Class Master)]
    SST961 --> SSTMSX[(Student Name Xref)]
    SST961 --> SGMCCU[(Course Unit)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| On Demand Movement L2 | SSTMTFL2 | Read | - |
| On Demand Movement L4 | SSTMTFL4 | Read | - |
| Class Master | SGMCLM | Read | Class Type + School |
| Student Name Xref | SSTMSX | Read | Student Number |
| Course Unit | SGMCCU | Read | Course Unit |
| Store Reference | TBLSTR | Read | Store Number |
| School User Access | SCHUALL1 | Read | User + Default flag |
| Menu User Profile | MENUPRF | Read | User ID |

---

## Section 13: Validation Rules
No field-level validation (read-only).

---

## Section 14: Error Messages
Full messages require complete source analysis (ERR array 12 x 60).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current date | Available (CTLSRC) |

---

## Section 16: Security
No authentication.

---

## Section 17: Performance Considerations
Subfile from SSTMTFL2/L4. No filters applied server-side beyond class type.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 19/06/2013 | Janice Tay | Program created |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| No authentication | Unrestricted access |
| Full RPG not fully analysed | Complete display logic undocumented |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| DATE10 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

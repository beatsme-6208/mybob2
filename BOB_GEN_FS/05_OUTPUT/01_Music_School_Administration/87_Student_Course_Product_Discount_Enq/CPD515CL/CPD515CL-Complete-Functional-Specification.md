# Student Course Product Discount Enquiry
## Complete Functional Specification

**Module:** Student Course Product Discount Enquiry
**Primary Program:** CPD515CL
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
Student Course Product Discount Enquiry (CPD515CL) displays CPD header and detail records, allowing staff to review course-linked product discounts for students. Created 18/10/2011. Passes course code (initially blank) and user number to CPD515.

---

## Section 2: Scope
**In scope:** Read-only display of CPD records.
**Out of scope:** Modifications to discount records.

---

## Section 3: Business Context
Course Product Discounts are discounts applied to students for specific courses. This enquiry allows review of such discount applications.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH) |

---

## Section 5: System Architecture
CPD515CL authenticates, retrieves group profile, and calls CPD515 with CRS and INNBR.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| CPD515CL | CL | Controller: auth, group profile, call CPD515 |
| CPD515 | RPG OPM | Main CPD subfile enquiry |

---

## Section 7: Screen Descriptions
Subfile screen displaying CPD records. Page size 14.
(green-screen title: 'STUDENT COURSE PRODUCT DISCOUNT ENQUIRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | CPD515CL-Business-Rules-Wiki.md |
| BR-002 | Group profile retrieved via RTVUSRPRF GRPPRF | CPD515CL-Business-Rules-Wiki.md |
| BR-003 | Subfile page size 14 | CPD515CL-Business-Rules-Wiki.md |
| BR-004 | Subfile from CPDHDRL2 and CPDDTL/CPDDTLJ1 | CPD515CL-Business-Rules-Wiki.md |
| BR-005 | INVMST and SGMCCUL1 for display data | CPD515CL-Business-Rules-Wiki.md |
| BR-006 | Two search key modes KEY01/KEY02 | CPD515CL-Business-Rules-Wiki.md |
| BR-007 | Read-only enquiry | CPD515CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and View Course Product Discounts | CPD515CL-User-Stories.md |
| US-002 | Filter Discounts by Course Code | CPD515CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[CPD515CL] --> B[SGM580 auth RTVUSRPRF GRP]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[CPD515 called CRS INNBR]
    D --> E[Display filter screen]
    E --> F{Input}
    F -- Cmd01 --> Z
    F -- Filter --> G[Load subfile CPDHDRL2 CPDDTL]
    G --> H[Display subfile 14 rows]
    H --> F
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    CPD515CL --> SGM580
    CPD515CL --> CPD515[CPD515 RPG]
    CPD515 --> DAT508
    CPD515 --> CPDHDRL2[(CPD Header)]
    CPD515 --> CPDDTL[(CPD Detail)]
    CPD515 --> INVMST[(Invoice Master)]
    CPD515 --> SGMCCUL1[(Course Unit L1)]
    CPD515 --> SGMCCU[(Course Unit)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| CPD Header | CPDHDRL2 | Read | - |
| CPD Detail | CPDDTL / CPDDTLJ1 | Read | - |
| Invoice Master | INVMST | Read | Invoice Number |
| Course Unit L1 | SGMCCUL1 | Read | Course Short Name |
| Course Unit | SGMCCU | Read | Course Unit |

---

## Section 13: Validation Rules
No field-level validation (read-only).

---

## Section 14: Error Messages
Full messages require complete source analysis (ERR array 20 x 70).

---

## Section 15: External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| DAT508 | Current date | Available (CTLSRC) |

---

## Section 16: Security
SGM580 auth. Group profile also retrieved (impact on filtering unclear without full analysis).

---

## Section 17: Performance Considerations
14-row pages. Performance depends on CPDHDRL2 size.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 18/10/2011 | Tee Chong Hong | Program created |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| Full RPG not fully analysed | Complete display logic undocumented |
| Group profile impact unclear | Needs full source trace |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| DAT508 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

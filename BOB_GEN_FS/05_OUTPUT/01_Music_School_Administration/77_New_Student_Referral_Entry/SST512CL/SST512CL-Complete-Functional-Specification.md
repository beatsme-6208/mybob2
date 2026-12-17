# New Student Referral Entry
## Complete Functional Specification

**Module:** New Student Referral Entry
**Primary Program:** SST512CL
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

New Student Referral Entry (SST512CL) records referral links between new students and the referring party. The module validates that the student, class, and course all meet the referral scheme criteria before writing the referral record. The referral scheme started 1 April 2010. The referral payout amount is configured via system option 8294. If the student is genuinely new (no active classes), the referral is recorded via SST513 (new) or SST514 (amend).

---

## Section 2: Scope

**In scope:**
- Authentication and access control
- Entry and validation of new student referral records
- Referral commission course eligibility check
- New student status check using system-configured termination day window

**Out of scope:**
- Automatic payment of referral commission
- Referral reports (see SST516 for enquiry, SST517 for payment)

---

## Section 3: Business Context

Yamaha Music runs a referral scheme where existing students or staff can refer new students for a commission. This module records the initial referral entry and verifies eligibility. The referral is linked to the student's movement record for a specific class. Commission payment is processed separately via SST517.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH group) |

---

## Section 5: System Architecture

SST512CL is a simple CL controller that authenticates the user and calls SST512 with the user number. All business logic is in SST512. Add/amend is delegated to SST513/SST514.

---

## Section 6: Program Inventory

| Program | Type | Lines | Purpose |
|---|---|---|---|
| SST512CL | CL | 32 | Controller: auth then call SST512 |
| SST512 | RPG OPM | 544 | Main referral entry and validation |
| SST513 | RPG OPM | - | Add new referral record |
| SST514 | RPG OPM | - | Amend referral record |
| SST516 | RPG OPM | - | Search existing referrals (Cmd 04) |
| SST604 | RPG OPM | - | Student class enquiry (Cmd 03) |
| SST501 | RPG OPM | - | Student search popup (Cmd 02) |
| SST510 | RPG OPM | - | Validate class start date |

---

## Section 7: Screen Descriptions

SCRN1: Main referral entry screen - student number, class number, class start date, course code display, school name.
SCRN2: Holding screen shown when referral amount not configured.

(green-screen title: 'STUDENT REFERRAL ENTRY')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SST512CL-Business-Rules-Wiki.md |
| BR-002 | Referral amount from OPTIONS 8294 controls entry access | SST512CL-Business-Rules-Wiki.md |
| BR-003 | Terminated student window from OPTIONS 8295 | SST512CL-Business-Rules-Wiki.md |
| BR-004 | Scheme start date: 01/04/2010 | SST512CL-Business-Rules-Wiki.md |
| BR-005 | Student number mandatory | SST512CL-Business-Rules-Wiki.md |
| BR-006 | Student must exist in SSTMSX | SST512CL-Business-Rules-Wiki.md |
| BR-007 | Class number mandatory | SST512CL-Business-Rules-Wiki.md |
| BR-008 | Class start date mandatory and valid | SST512CL-Business-Rules-Wiki.md |
| BR-009 | Class must be active in SGMCLM | SST512CL-Business-Rules-Wiki.md |
| BR-010 | Movement record must exist in SSTMTM | SST512CL-Business-Rules-Wiki.md |
| BR-011 | Course must be in SGMCRF referral commission table | SST512CL-Business-Rules-Wiki.md |
| BR-012 | Student must not have SSRPFL='P' | SST512CL-Business-Rules-Wiki.md |
| BR-013 | Student must be genuinely new (no other active class) | SST512CL-Business-Rules-Wiki.md |
| BR-014 | SGM527 school authority check (added 21/02/2012) | SST512CL-Business-Rules-Wiki.md |
| BR-015 | Add vs amend logic (SST513 vs SST514) | SST512CL-Business-Rules-Wiki.md |
| BR-016 | Student required before Cmd 03 class search | SST512CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and View Referral Amount | SST512CL-User-Stories.md |
| US-002 | Search for a Student and Class | SST512CL-User-Stories.md |
| US-003 | Enter a New Student Referral | SST512CL-User-Stories.md |
| US-004 | Search Existing Referral Records | SST512CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST512CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SST512 called]
    D --> E[Get option 8294 referral amount]
    E --> F{RFRAMT=0}
    F -- Yes --> G[SCRN2 holding - exit only]
    F -- No --> H[Check SGMCRF exists]
    H --> I[Display SCRN1]
    I --> J{Input}
    J -- Cmd01 --> Z
    J -- Cmd02 --> K[SST501 student search]
    K --> I
    J -- Cmd03 --> L{Student entered}
    L -- No --> M[ERR,06]
    L -- Yes --> N[SST604 class enquiry]
    N --> I
    J -- Cmd04 --> O[SST516 referral search]
    O --> I
    J -- Cmd07 --> P[Full validation]
    P --> Q{Valid}
    Q -- No --> I
    Q -- Yes --> R{ADDFLG=A}
    R -- Add --> S[SST513]
    R -- Amend --> T[SST514]
    S --> I
    T --> I
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST512CL --> SGM580
    SST512CL --> SST512[SST512 RPG]
    SST512 --> SST501
    SST512 --> SST604
    SST512 --> SST516
    SST512 --> SST510
    SST512 --> SST513
    SST512 --> SST514
    SST512 --> SGM525
    SST512 --> SGM527
    SST512 --> DAT507
    SST512 --> DAT508
    SST512 --> SSTMSX[(Student Name Xref)]
    SST512 --> SSTMTM[(Student Movement)]
    SST512 --> SGMCLM[(Class Master)]
    SST512 --> SGMCRF[(Referral Commission)]
    SST512 --> SSTRFR[(Student Referral)]
    SST512 --> OPTIONS[(System Options)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Student Name Cross-Reference | SSTMSX | Read | Student Number |
| Student Movement | SSTMTM | Read | Student + Class + Date |
| Class Master (logical) | SGMCLM | Read | Class Number |
| Referral Commission | SGMCRF | Read | Course + School |
| Student Referral | SSTRFR | Read | Student Number |
| Course Unit Master | SGMCCU | Read | Course Unit |
| Course Code Control | SGMCCT | Read | Course Code |
| Store Reference | TBLSTR | Read | Store Number |
| System Options | OPTIONS | Read | Option Number |

---

## Section 13: Validation Rules

Refer to Section 6 of SST512CL-Business-Rules-Wiki.md for the complete validation rules table (16 rules, ERR,01-ERR,16).

---

## Section 14: Error Messages

Refer to Section 9 of SST512CL-Business-Rules-Wiki.md for the complete error message table (ERR,01 through ERR,16).

---

## Section 15: External Dependencies

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SST501 | Student search popup | Available |
| SST604 | Student class enquiry | Available |
| SST513 | Add referral | Available |
| SST514 | Amend referral | Available |
| SST516 | Search referrals | Available |
| SST510 | Validate class start date | Available |
| SGM525 | Date format validation | Available |
| SGM527 | User authority check | Available |
| DAT507 / DAT508 | Date utilities | Available (CTLSRC) |

---

## Section 16: Security

SGM580 authentication with SCH group, minimum level 1. School-level authority also checked via SGM527 when processing.

---

## Section 17: Performance Considerations

SGMCRF is scanned sequentially for each referral validation. For large commission tables, this may be slow. All reads are keyed except SGMCRF sequential read.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 29/03/2010 | TeeCH | Program created; referral scheme started 01/04/2010 |
| 21/02/2012 | Janice Tay | Added SGM527 school authority check; removed SCHUAL file dependency |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| Referral scheme start date hardcoded | Cannot process pre-2010 entries |
| TRMDAY = 0 (option 8295 not set) behaviour not fully documented | May allow or block terminated students unexpectedly |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| SST501 | Student search | BIBASSRC/SCSRC | Available |
| SST604 | Class enquiry | BIBASSRC/SCSRC | Available |
| SST513 | Add referral | BIBASSRC/SCSRC | Available |
| SST514 | Amend referral | BIBASSRC/SCSRC | Available |
| SST516 | Search referrals | BIBASSRC/SCSRC | Available |
| SST510 | Validate class start | BIBASSRC/SCSRC | Available |
| SGM525 | Date format check | BIBASSRC/SCSRC | Available |
| SGM527 | Authority check | BIBASSRC/SCSRC | Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATCHG | Date change | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE05 | Date arithmetic | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT505 | Date utility | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

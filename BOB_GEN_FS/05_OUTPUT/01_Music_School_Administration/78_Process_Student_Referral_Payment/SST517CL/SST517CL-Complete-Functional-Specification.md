# Process Student Referral Payment
## Complete Functional Specification

**Module:** Process Student Referral Payment
**Primary Program:** SST517CL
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

Process Student Referral Payment (SST517CL) confirms student referral commission payouts for the current or previous month, depending on where in the month the system is run relative to the teacher payroll cutoff date. It prints a report for authorisation and for HRD to enter into the EASYPAY payroll system. The processing month is determined by SGMTRD (teacher payroll dates table). The actual payout and report are handled by SST518.

---

## Section 2: Scope

**In scope:**
- Authentication and access control
- Determination of referral processing month based on payroll cutoff date
- Triggering payout processing and report printing via SST518

**Out of scope:**
- Referral entry (see SST512CL)
- Referral enquiry (see SST516CL)
- EASYPAY payroll system integration (manual HRD process)

---

## Section 3: Business Context

Referral commission payouts follow the teacher payroll cycle. If processed before the payroll cutoff day, the payout is for the current month. If processed after the cutoff, it is deferred to the next month. This ensures the payout aligns with the monthly payroll run. The printed report is forwarded to HRD for EASYPAY entry.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Min level 1 (SGM580 SCH group) |

---

## Section 5: System Architecture

SST517CL authenticates and calls SST517. SST517 reads the payroll date, determines the processing month, and calls SST518 when Cmd 07 is pressed. SST518 performs all actual payout and printing.

---

## Section 6: Program Inventory

| Program | Type | Lines | Purpose |
|---|---|---|---|
| SST517CL | CL | 31 | Controller: auth then call SST517 |
| SST517 | RPG OPM | 105 | Determine processing month; display screen; call SST518 |
| SST518 | RPG OPM | - | Process payout and print report for HRD/EASYPAY |

---

## Section 7: Screen Descriptions

SCRN1: Main confirmation screen showing the determined processing month. Cmd 01 = exit. Cmd 07 = process payout.

(green-screen title: 'STUDENT REFERRAL PAYMENT PROCESSING')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SST517CL-Business-Rules-Wiki.md |
| BR-002 | SGMTRD must have payroll date for current month | SST517CL-Business-Rules-Wiki.md |
| BR-003 | Processing month pushed to next if past payroll day | SST517CL-Business-Rules-Wiki.md |
| BR-004 | Year boundary rollover handled via +88 arithmetic | SST517CL-Business-Rules-Wiki.md |
| BR-005 | Cmd 07 calls SST518 to process and print | SST517CL-Business-Rules-Wiki.md |
| BR-006 | Report is for HRD/EASYPAY payroll entry | SST517CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and Determine Referral Processing Month | SST517CL-User-Stories.md |
| US-002 | Confirm Referral Payout and Print Report | SST517CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST517CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SST517 called]
    D --> E[DAT508 current date - DAT507 convert]
    E --> F[Chain SGMTRD with CURYM]
    F --> G{Found}
    G -- No --> H[ERR,01 on SCRN1]
    G -- Yes --> I{TEMDD > PDAY}
    I -- Yes --> J[REFMTH = next month]
    I -- No --> K[REFMTH = current month]
    J --> L[Display SCRN1]
    K --> L
    L --> M{Input}
    M -- Cmd01 --> Z
    M -- Cmd07 --> N[Call SST518 INNUMB REFMTH]
    N --> L
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST517CL --> SGM580
    SST517CL --> SST517[SST517 RPG]
    SST517 --> DAT507
    SST517 --> DAT508
    SST517 --> SGMTRD[(Teacher Payroll Date)]
    SST517 --> MENUCTL[(Screen Header)]
    SST517 --> SST518
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Teacher Payroll Date | SGMTRD | Read | Year/Month |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 13: Validation Rules

| Field | Rule | Error |
|---|---|---|
| Payroll date record | SGMTRD must have record for current CURYM | ERR,01 |

---

## Section 14: Error Messages

| Number | Text | Trigger |
|---|---|---|
| ERR,01 | Payroll Date is not exist in TABLE, please check ! | SGMTRD not found for current year/month |

---

## Section 15: External Dependencies

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SST518 | Payout processor and report printer | Available |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT508 | Current date | Available (CTLSRC) |
| SGMTRD | Teacher payroll dates | Available |
| MENUCTL | Screen header | Available |

---

## Section 16: Security

SGM580 authentication with SCH group, minimum level 1.

---

## Section 17: Performance Considerations

SST517 itself is very lightweight (105 lines). Performance depends on SST518 which handles all payout and printing work.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 11/07/2001 | TeeCH | Program created |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| SST518 not analysed in this document | Full payout and report logic undocumented here |
| Year rollover +88 arithmetic | Relies on YYYYMM format; would fail if date format changes |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| SST518 | Payout and print | BIBASSRC/SCSRC | Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SGMTRD | Teacher payroll dates | BIBASSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

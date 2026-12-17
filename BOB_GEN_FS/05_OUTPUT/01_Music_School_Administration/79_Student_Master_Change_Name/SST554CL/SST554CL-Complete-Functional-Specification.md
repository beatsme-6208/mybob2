# Student Master Change Name
## Complete Functional Specification

**Module:** Student Master Change Name
**Primary Program:** SST554CL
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

Student Master Change Name (SST554CL) allows school staff to correct a student's name when it was entered incorrectly at the time of registration. Due to the sensitive nature of name changes (they affect the global membership profile and cross-system records), strict restrictions apply: only the original creator may change the name, and only on the day the record was created. The module uses concurrent access locks (ECMLCK, SSTLCK) to prevent conflicts, and calls ECM605CL to synchronise the full customer profile after the update.

---

## Section 2: Scope

**In scope:**
- Authentication and access control
- Student name correction (first, last, other name)
- Validation of same-day, same-creator restriction
- Single-profile restriction
- Concurrent access lock management
- Profile synchronisation via ECM605CL

**Out of scope:**
- Changing names after the creation date
- Changing other student attributes (see student master maintenance)
- Multi-profile members

---

## Section 3: Business Context

Name spelling errors occur at the point of student registration. This module provides a tightly controlled window (same day, same staff) to correct the error before the record propagates further into billing, payroll, and e-commerce systems. The restriction prevents unauthorised name changes on established student records.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator (Record Creator) | Minimum level 1 (SGM580 SCH); same-day same-creator restriction |

---

## Section 5: System Architecture

SST554CL authenticates and calls SST554 with user number and student number. All logic is in SST554. ECM605CL is called as a sub-program to sync the customer profile.

---

## Section 6: Program Inventory

| Program | Type | Lines | Purpose |
|---|---|---|---|
| SST554CL | CL | 37 | Controller: auth, call SST554 |
| SST554 | RPG OPM | 529 | Main name change logic with locking |
| ECM605CL | CL | - | Customer profile synchronisation |
| DEV500 | RPG/CL | - | Record lock notification dialog |

---

## Section 7: Screen Descriptions

SCRN1: Search screen - student number and name display. Cmd 01 = exit. Cmd 02 = student search.
SCRN2: Name change screen - surname, given name, other name input. Cmd 01 = cancel. Cmd 07 = save.

(green-screen title: 'STUDENT MASTER CHANGE NAME')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SST554CL-Business-Rules-Wiki.md |
| BR-002 | Student number mandatory | SST554CL-Business-Rules-Wiki.md |
| BR-003 | Student must exist in SSTMST | SST554CL-Business-Rules-Wiki.md |
| BR-004 | Student must have single valid profile | SST554CL-Business-Rules-Wiki.md |
| BR-005 | Record must have been created today | SST554CL-Business-Rules-Wiki.md |
| BR-006 | Only the creator may change the name | SST554CL-Business-Rules-Wiki.md |
| BR-007 | Surname mandatory on SCRN2 | SST554CL-Business-Rules-Wiki.md |
| BR-008 | Given name mandatory on SCRN2 | SST554CL-Business-Rules-Wiki.md |
| BR-009 | Update SSTMST, ECMMBR, SSTMSX | SST554CL-Business-Rules-Wiki.md |
| BR-010 | ECM605CL called after update (added 29/07/2011) | SST554CL-Business-Rules-Wiki.md |
| BR-011 | ECMMLG logging commented out | SST554CL-Business-Rules-Wiki.md |
| BR-012 | SSTLCK written with sequence from option 8241 | SST554CL-Business-Rules-Wiki.md |
| BR-013 | ECMLCK prevents concurrent access | SST554CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and Search for a Student | SST554CL-User-Stories.md |
| US-002 | Change Student Name with Eligibility Check | SST554CL-User-Stories.md |
| US-003 | Handle Concurrent Access Locks | SST554CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST554CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[SST554 SCRN1 display]
    D --> E{Input}
    E -- Cmd01 --> Z
    E -- Cmd02 --> F[SST501 student search]
    F --> D
    E -- Student# entered --> G[Validate SSTMST SSMSCD=today SSMSCM=user]
    G --> H[Validate MKTCIDL1 single profile]
    H --> I[CHKMEM lock check]
    I --> J{Locked by other}
    J -- Yes --> K[DEV500 dialog or ERR,10]
    J -- No --> L[Write SSTLCK and ECMLCK - SCRN2]
    L --> M{SCRN2 input}
    M -- Cmd01=Cancel --> N[Delete ECMLCK release SSTLCK]
    N --> D
    M -- Cmd07=Save --> O[Validate SURNM GIVENM]
    O --> P{Valid}
    P -- No --> L
    P -- Yes --> Q[Update SSTMST ECMMBR SSTMSX]
    Q --> R[Call ECM605CL]
    R --> S[Delete ECMLCK release SSTLCK]
    S --> D
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST554CL --> SGM580
    SST554CL --> SST554[SST554 RPG]
    SST554 --> SST501
    SST554 --> ECM605CL
    SST554 --> DEV500
    SST554 --> DAT507
    SST554 --> DAT508
    SST554 --> SSTMST[(Student Master)]
    SST554 --> SSTMSX[(Student Name Xref)]
    SST554 --> MKTCIDL1[(Member Cross-Ref)]
    SST554 --> ECMMBR[(Global Membership)]
    SST554 --> ECMLCK[(Member Lock)]
    SST554 --> SSTLCK[(Student Lock)]
    SST554 --> OPTIONS[(System Options)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read/Update | Student Number |
| Student Name Cross-Reference | SSTMSX | Read/Update | Student Number |
| Member Cross-Reference | MKTCIDL1 | Read | Source 'C' + Student Number |
| Global Membership | ECMMBR | Read/Update | Member Number |
| Member Lock | ECMLCK | Read/Write/Delete | Member Number |
| Student Lock | SSTLCK | Read/Write/Delete | Student Number |
| System Options | OPTIONS | Read/Update | Option Number |

---

## Section 13: Validation Rules

Refer to Section 6 of SST554CL-Business-Rules-Wiki.md for the complete validation rules table (10 rules, ERR,01-ERR,10).

---

## Section 14: Error Messages

Refer to Section 9 of SST554CL-Business-Rules-Wiki.md for the complete error message table (ERR,01 through ERR,10).

---

## Section 15: External Dependencies

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SST501 | Student search popup | Available |
| ECM605CL | Profile synchronisation | Available |
| DEV500 | Record lock dialog | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT508 | Current date | Available (CTLSRC) |

---

## Section 16: Security

SGM580 authentication with SCH group, minimum level 1. Additional business-level restriction: same-day, same-creator only.

---

## Section 17: Performance Considerations

MKTCID is read sequentially to count member profiles. For students with many linked records this could be slow; however, the single-profile restriction means this is typically a very short loop.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 26/08/2009 | TeeCH | Program created |
| 06/01/2010 | TeeCH | Fixed error indicator ON/OFF issue |
| 29/07/2011 | TeeCH | Added call to ECM605CL to update rest of profile |
| 04/01/2021 | TAYLH | Recompile due to ECM605CL changes |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| ECMMLG logging commented out | No audit trail of name changes |
| Restriction to same day makes legitimate late corrections impossible | Operational workaround needed |
| ECM605CL not fully analysed | Unknown side effects of profile sync |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| SST501 | Student search | BIBASSRC/SCSRC | Available |
| ECM605CL | Profile sync | BIBASSRC/SCSRC | Available |
| DEV500 | Lock dialog | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | Date conversion | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | Current date | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

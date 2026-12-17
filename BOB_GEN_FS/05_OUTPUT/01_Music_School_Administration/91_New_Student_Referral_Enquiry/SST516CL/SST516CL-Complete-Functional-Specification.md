# New Student Referral Enquiry
## Complete Functional Specification

**Module:** New Student Referral Enquiry
**Primary Program:** SST516CL
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

This document provides the complete functional specification for the New Student Referral Enquiry module (SST516CL). It describes authentication, the referral record search and selection, and the return of key output values to the calling program.

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST516CL (CL controller) + SST516 (RPG OPM) |
| Module Type | Read-only enquiry with output parameter return |
| Authentication | SGM580 (SCH, min level 1, PRGNM='SST516') |
| Created | 01/04/2010 |
| Source Lines | CLP: ~34 lines; RPG: not fully analysed |
| AS/400 Library | BIBASSRC / SCSRC |

**Note:** This module is a read-only enquiry. On selection, it returns STD#, CLS#, SDATE to the calling context. No data is created, updated, or deleted.

---

## Section 3: Business Context

This module was created on 01/04/2010 as part of the New Student Referral scheme (see also SST512CL and SST517CL). It allows staff to search and identify referral records and pass the selected record's key data back to the calling context for downstream processing.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Calling Program or Menu] --> B[SST516CL]
    B --> C[SGM580 Authentication]
    C --> D[SST516 RPG]
    D --> E[SSTRFR Referral Master]
    D --> F[FARSLSP Referral Student Link]
    D --> G[MENUCTL Screen Control]
    D --> H[DAT508 Date Utility]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST516CL | CL | Controller. Calls SGM580 for auth. Calls SST516 with STD#, CLS#, SDATE output params. |
| SST516 | RPG OPM | Main referral search subfile program. Returns selected referral data. |
| SGM580 | RPG OPM | Authentication service (Available) |
| DAT508 | Utility | Date with century retrieval (Available, CTLSRC) |

---

## Section 6: Parameters

| Parameter | Direction | Type | Description |
|---|---|---|---|
| STD# | Out | Numeric (8,0) | Selected student number |
| CLS# | Out | Numeric (8,0) | Selected class number |
| SDATE | Out | Numeric (8,0) | Selected start date |

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST516CL invoked] --> B[SGM580 auth SCH min level 1]
    B --> C{CANCOD}
    C -- not OK --> D[Terminate]
    C -- OK --> E[Call SST516 with STD# CLS# SDATE]
    E --> F[Get system date from DAT508]
    F --> G[Display filter screen]
    G --> H{User action}
    H -- KA Exit --> D
    H -- Search criteria --> I[Load subfile from SSTRFR and FARSLSP]
    I --> J[Display page of 14 rows]
    J --> K{User selects X on row}
    K -- X selected --> L[Move referral# to INCDE, set KG, return params]
    K -- Roll --> J
    L --> D
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative of each rule see [`SST516CL-Business-Rules-Wiki.md`](SST516CL-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required (SCH, min level 1) |
| BR-002 | Referral records loaded from SSTRFR and FARSLSP |
| BR-003 | Subfile page size is 14 |
| BR-004 | Selection returns STD#, CLS#, SDATE to caller via output params |
| BR-005 | Date with century retrieved from DAT508 |
| BR-006 | Read-only enquiry -- no data modification |

---

## Section 9: User Stories

For full user story details see [`SST516CL-User-Stories.md`](SST516CL-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Search Referral Records | P0 |
| US-002 | Select Referral Record and Return Key Values | P1 |
| US-003 | Navigate Results | P2 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCRN1 | Filter screen for referral search criteria |
| SCRN2 | Subfile displaying matching referral records (page size 14) |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Referral | SSTRFR | Read | Primary referral data source |
| Referral Student Link | FARSLSP | Read | Links referral to student |
| Screen Control | MENUCTL | Read | Screen header (system/company name) |

---

## Section 12: Validation Rules

No field-level input validation identified (read-only search enquiry).

---

## Section 13: Error Handling

ERR array 15 elements x 60 chars. Full error message text requires complete source analysis.

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication Program | SGM580 |
| User Group | SCH (School) |
| Minimum Level | 1 |
| Program Reference | SST516 |
| Action on Failure | Terminate immediately |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| Authentication | SGM580 | Available | Called by CLP |
| Student Referral | SSTRFR | Available | Referral master |
| Referral Student Link | FARSLSP | Available | Student link file |
| Screen Control | MENUCTL | Available (CTLSRC) | Screen header |
| Date Utility | DAT508 | Available (CTLSRC) | Date with century |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 01/04/2010 | Tee Chong Hong | Program created |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete search, display, and output logic undocumented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| New Student Referral Entry | SST512CL | Creates the referral records queried here |
| Process Student Referral Payment | SST517CL | Processes referral payout |

---

## Section 19: Assumptions

- SSTRFR is keyed by referral code or student number.
- STD#, CLS#, SDATE are set to zero if no selection is made (user exits with KA).

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SST516 | BIBASSRC/SCSRC | Available |
| SSTRFR | BIBASSRC | Available |
| FARSLSP | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

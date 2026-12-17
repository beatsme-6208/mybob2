# New Student Referral Enquiry
## Business Rules Wiki

**Module:** New Student Referral Enquiry
**Primary Program:** SST516CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

Read-only enquiry for new student referrals. Allows school staff to search referral records and select one to return its student number, class number, and start date to the calling context. Created 01/04/2010 as part of the student referral scheme.

| Program | Type | Purpose |
|---|---|---|
| SST516CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST516 with output params |
| SST516 | RPG OPM | Main referral search subfile; returns STD#, CLS#, SDATE as output |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST516CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST516'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Search Referral Records | P0 |
| US-002 | Select Referral Record and Return Key Values | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST516'. Terminates if CANCOD != 'OK'.

### BR-002: Referral Search from SSTRFR
Referral records loaded from SSTRFR (referral master), supplemented by FARSLSP. Keyed by student/referral code.

### BR-003: Subfile Page Size 14
Page size hardcoded to 14 (SCRNSZ = 14).

### BR-004: Selection Returns Output Parameters
When user selects a record (option X), the referral number is moved into INCDE, command key set to 'KG', and the program terminates returning STD#, CLS#, SDATE to the caller.

### BR-005: Date with Century from DAT508
Current date retrieved with century from DAT508 for screen display.

### BR-006: Read-Only Enquiry
No create, update, or delete.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST516CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SST516 called with STD# CLS# SDATE params]
    E --> F[Load screen header from MENUCTL]
    F --> G[Display filter screen SCRN1]
    G --> H{User action}
    H -- KA Exit --> D
    H -- Search criteria entered --> I[Load subfile from SSTRFR]
    I --> J[Display subfile SCRN2]
    J --> K{Selection}
    K -- X on row --> L[Move referral# to INCDE, set KG, return]
    K -- Roll --> J
    L --> D
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

No field-level validation found (read-only search).

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Referral | SSTRFR | Read | Referral code |
| Referral Student Link | FARSLSP | Read | Student/referral key |
| Screen Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

ERR array 15 elements x 60 chars. Full error message text requires complete source analysis.

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| DAT508 | Date with century | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete search and selection logic undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

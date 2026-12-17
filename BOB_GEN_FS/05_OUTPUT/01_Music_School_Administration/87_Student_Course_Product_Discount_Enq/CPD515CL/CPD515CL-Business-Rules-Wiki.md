# Student Course Product Discount Enquiry
## Business Rules Wiki

**Module:** Student Course Product Discount Enquiry
**Primary Program:** CPD515CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module displaying student course product discount records. The CLP retrieves the user's group profile (&GRP) via RTVUSRPRF and passes the course code (&CRS, initially blank) and user number to CPD515. Created 18/10/2011. The subfile displays CPD (Course Product Discount) records.

| Program | Type | Purpose |
|---|---|---|
| CPD515CL | CL Controller | SGM580 auth (SCH, min level 1); retrieves group profile; calls CPD515 |
| CPD515 | RPG OPM | Main subfile enquiry for course product discounts |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | CPD515CL |

Authentication: SGM580 (SCH, min level 1, program ref 'CPD515'). Terminates if CANCOD != 'OK'.

The CLP also retrieves the user's group profile (&GRP) via RTVUSRPRF with GRPPRF parameter. &CRS is blank by default (can be pre-populated by calling programs).

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Course Product Discounts | P0 |
| US-002 | Filter Discounts by Course Code | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'CPD515'. Terminates if CANCOD != 'OK'.

### BR-002: Group Profile Retrieved
RTVUSRPRF called with GRPPRF(&GRP) to retrieve the user's group profile. This is passed to CPD515 as INCDE along with INNBR (user number).

### BR-003: Subfile Page Size Is 14
SCRNSZ = 14. The subfile displays up to 14 rows per page.

### BR-004: Subfile from CPDHDRL2 and CPDDTL/CPDDTLJ1
CPD header records (CPDHDRL2) and detail records (CPDDTL / CPDDTLJ1) are loaded for the subfile.

### BR-005: Invoice and Course Unit References
Invoice master (INVMST) and course unit logical (SGMCCUL1) are referenced for display data.

### BR-006: Two Search Key Modes
KEY array (2 elements x 30 chars) and SL (selector) used for two-mode search: KEY01 and KEY02 for different sort/filter modes.

### BR-007: Read-Only Enquiry
No create, update, or delete operations.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[CPD515CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[CPD515 called with CRS and INNBR]
    E --> F[Get current date DAT508]
    F --> G[Display filter screen]
    G --> H{Input}
    H -- Cmd01=Exit --> D
    H -- Filter --> I[Load subfile CPDHDRL2 CPDDTL]
    I --> J[Display subfile]
    J --> K{Roll or Cmd}
    K --> J
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules
No field-level validation found (read-only). Filter on course code.

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| CPD Header | CPDHDRL2 | Read | - |
| CPD Detail | CPDDTL | Read | - |
| CPD Detail J1 | CPDDTLJ1 | Read | - |
| Invoice Master | INVMST | Read | - |
| Course Unit Logical | SGMCCUL1 | Read | Course Short Name |
| Course Unit Master | SGMCCU | Read | Course Unit |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages
Full error messages require complete source analysis (ERR array 20 elements x 70 chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| DAT508 | Current date | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Complete display logic undocumented |
| GRP parameter usage not fully traced | Group profile impact on data filtering unknown |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

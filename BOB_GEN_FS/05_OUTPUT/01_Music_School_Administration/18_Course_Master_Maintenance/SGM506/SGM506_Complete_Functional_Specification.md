# SGM506 -- Course Master Maintenance
## Complete Functional Specification

**Module:** Course Master Maintenance
**Primary Program:** SGM506CL / SGM506
**CSV S No:** 18
**Version:** 1.0
**Date:** December 2026
**Status:** Draft

---

## Table of Contents

1. [Module Overview](#1-module-overview)
2. [Business Context](#2-business-context)
3. [System Architecture](#3-system-architecture)
4. [Source File Inventory](#4-source-file-inventory)
5. [Process Flow](#5-process-flow)
6. [Screen Layouts](#6-screen-layouts)
7. [Validation Rules](#7-validation-rules)
8. [Database Design](#8-database-design)
9. [External Dependencies](#9-external-dependencies)
10. [Business Rules Summary](#10-business-rules-summary)
11. [Error Messages](#11-error-messages)
12. [Modification History](#12-modification-history)
13. [Known Gaps and Limitations](#13-known-gaps-and-limitations)
14. [Appendix A - Dependency Availability](#appendix-a---dependency-availability)
15. [Appendix B - Source Member Summary](#appendix-b---source-member-summary)

---

## 1. Module Overview

**Menu Description:** Course Master Maintenance

**Purpose:** This module maintains the Course Master file (SGMCCT). Each course record defines the full course identity including its 4-level classification (base, sub-base, category, sub-category from SGMBSE), course short name, description, payment type, fee term code, maximum level, course type, MOE registration flag, and an optional royalty vendor number.

**Mode:** Full maintenance -- add, update. Delete function was permanently removed in April 2014 (source comment: 'Remove <DELETE> function').

**Access Control:** Authenticated via SGM580. Minimum access level 1.

---

## 2. Business Context

The Course Master is the core reference record for all course-related operations. It defines the classification of each course within the Yamaha hierarchy, the payment model (monthly, term, etc.), the fee term calendar, and regulatory registration status. All course units are linked to a course master record. The module ensures that every classification combination is validated against the Course Base Classification table before saving.

---

## 3. System Architecture

```
SGM506CL (Controller CLP)
  |-- SGM580 (School User Authentication)
  |-- SGM506 (Main Maintenance RPG)
        |-- SGM507 (Course Code Search Popup -- SCRN1)
        |-- SGM539 (Course Base Classification Search -- SCRN2 Cmd02)
        |-- SGM561 (Fee Term Code Search -- SCRN2 Cmd03)
        |-- SGM533 (Course Base Existence Validation)
        |-- AP0002 (AP Vendor Search -- SCRN2 Cmd04)
        |-- SBMPGM (Batch Job Submission -- Cmd05 print)
        |-- DATE10 (System date with century)
        |-- DAT507 (Date Format Conversion)
        |-- TBLF03 (Table Field Popup -- course type, payment type, MOE)
        |-- TBLF04 (Table Field Validation -- via TBLFLD direct)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow -- SCRN1 course code entry through SCRN2 detail maintenance.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph.*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy from SGM506CL.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Course Master with related classification and reference entities.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM506CL | CLP | 31 | Controller -- auth via SGM580, calls SGM506 with &INNBR |
| SGM506 | RPG OPM | 806 | Main maintenance -- SCRN1 short name entry, SCRN2 full detail edit |
| SGM506FM | DDS DSPF | 223 | SCRN1 (short name) + SCRN2 (full detail) |
| SGMCCT | DDS PF | ~25 | Course Master file (key: SGCNUM 6,0; logical SGMCCTL1 keyed by SGCSNM) |
| SGMBSE | DDS PF | ~20 | Course Base Classification (4-level composite key) |
| SGMFTM | DDS PF | 14 | School Fee Term Table |
| APSUPP | DDS PF | ~15 | AP Supplier (royalty vendor) |
| TBLFLD | DDS PF | ~8 | Reference Table Fields (payment type, course type, MOE flag) |
| GLCNTL | DDS PF | ~8 | GL Control (company number) |
| SCHUSR | DDS PF | 12 | School User Master (audit name resolution) |

---

## 5. Process Flow

### 5.1 Startup

1. SGM506CL authenticates via SGM580. On failure, the program exits.
2. SGM506 chains MENUCTL (key=1) for school header. Calls DATE10 for current date with century. Reads GLCNTL for company number. Initialises all working fields.

### 5.2 Screen 1 -- Course Short Name Entry (DDS record format: SCRN1)

(green-screen title: 'SGM506-1', screen title: 'Maintain Course Master Code')

The user enters a course short name (8A). The system chains SGMCCTL1 (logical on SGMCCT keyed by short name) to retrieve the course number and description.

- **Cmd 01 (Return):** Exits the program.
- **Cmd 03 (Search):** Calls SGM507 (Course Code Search). If a name is returned, the system jumps to XX to retrieve the full record.
- **Cmd 05 (Print):** Calls SBMPGM to submit SGM508 (batch course print).
- **Cmd 09 (Add):** Sets ADDFLG='A', initialises SCRN2 fields, calls GETINF (default reference lookups), and jumps to TAG02 (SCRN2).
- **Roll Up / Roll Down:** Navigates SGMCCTL1 (short name logical) sequentially.
- **Cmd 07 (Accept):** Validates the entered short name, retrieves the full record, and displays SCRN2.

### 5.3 Screen 2 -- Course Detail Entry (DDS record format: SCRN2)

(green-screen title: 'SGM506-2', screen title: 'Maintain Course Master Code')

Fields: Course Short Name (8A), Course Number (output), Base/Sub-Base/Category/Sub-Category numbers (3,0 each), Course Description (40A), Course Payment Type (1A), Fee Term Code (2,0), Course Maximum Level (2,0), Course Type (2A), MOE Registered Flag (1A), Royalty Vendor No (6,0). Audit: Created By/Date/Time, Updated By/Date/Time.

- **Cmd 01 (Return):** Returns to SCRN1.
- **Cmd 02 (Base Search):** Calls SGM539 (Course Base Classification Search) to populate the 4 classification numbers.
- **Cmd 03 (Fee Term Search):** Calls SGM561 (Fee Term Code Search) to select a fee term.
- **Cmd 04 (Royalty Search):** Calls AP0002 (AP Vendor Search) to select a royalty vendor.
- **Cmd 07 (Accept):** Validates all fields; on success, updates (UPDATR) or creates (WRITE) the SGMCCT record. For add mode, the new course number is auto-assigned (SETGT *HIVAL then READP on SGMCCT; last number + 1, or 1 if empty).

---

## 6. Screen Layouts

### SCRN1 -- Course Short Name Entry

| Row | Col | Content |
|---|---|---|
| 2 | 18 | 'Maintain Course Master Code' |
| 8 | 10 | 'Course Short Name..:' + CRSTNM (input 8A) |
| 8 | 40 | CRSDSC (description output) |
| 22 | 2 | 'Cmd 01 = Return', 'Cmd 05 = Print', 'Cmd 09 = Add' |
| 22 | 29 | 'Cmd 03 = Srch Crse Short Name' |

### SCRN2 -- Course Detail

| Row | Col | Content |
|---|---|---|
| 4 | 6 | 'Course Short Name...:' + CRSTNM (editable in add, protected in change) |
| 4 | 40 | 'Course Number......:' + CRSNUM (output) |
| 5 | 6 | 'Course Base Number..:' + BSENUM + SBSNUM |
| 7 | 6 | 'Category Number.....:' + CATNUM + SCTNUM |
| 9 | 6 | 'Course Description..:' + CRSDSC (input) |
| 10 | 6 | 'Course Type.........:' + CRSTYP + '?' |
| 11 | 6 | 'Course Payment Type.:' + CSPAYT + '?' |
| 12 | 6 | 'Fee Term Code.......:' + FEETRM + FTDESC |
| 13 | 6 | 'Course Maximum Level:' + CSMAXL |
| 14 | 6 | 'MOE Registered Flag.:' + CRSMOE + '?' |
| 15 | 6 | 'Royalty Vendor No...:' + CSROYN + CSROYM |

---

## 7. Validation Rules

| # | Field | Rule | Error |
|---|---|---|---|
| V-001 | Base Number | Must not be zero | ERR,1 |
| V-002 | Sub-Base Number | Must not be zero | ERR,2 |
| V-003 | Category Number | Must not be zero | ERR,3 |
| V-004 | Sub-Category Number | Must not be zero | ERR,4 |
| V-005 | Course Description | Must not be blank | ERR,14 |
| V-006 | Course Short Name | Must not be blank (on SCRN1) | ERR,21 |
| V-007 | Course Short Name | Must exist in SGMCCTL1 (on SCRN1 accept) | ERR,22 |
| V-008 | Course Type | Must not be blank | ERR,8 |
| V-009 | Course Type | Must be a valid TBLFLD code (SGCTYP) | ERR,18 |
| V-010 | Course Payment Type | Must not be blank | ERR,6 |
| V-011 | Course Payment Type | Must be a valid TBLFLD code (SGCPTY) | ERR,15 |
| V-012 | Fee Term Code | Must not be zero | ERR,11 |
| V-013 | Fee Term Code | Must exist in SGMFTM | ERR,17 |
| V-014 | Fee Term/Payment | Monthly course (payment='M') must have multiple months term | ERR,19 |
| V-015 | Fee Term/Payment | Term course (payment='T') must not use 1-month term | ERR,20 |
| V-016 | Course Max Level | Must not be zero | ERR,7 |
| V-017 | MOE Flag | Must not be blank | ERR,9 |
| V-018 | MOE Flag | Must be a valid TBLFLD code (SGCREG) | ERR,16 |
| V-019 | Royalty Vendor | If non-zero, must exist in APSUPP | ERR,10 |
| V-020 | 4-level Classification | Must exist in SGMBSE (via SGM533) | ERR,13 |

---

## 8. Database Design

### SGMCCT -- Course Master File
Key: SGCNUM (6,0 course number, auto-assigned). Logical SGMCCTL1 keyed by SGCSNM (8A short name).

| Field | Business Name |
|---|---|
| SGCNUM | Course Number (auto-assigned sequential) |
| SGCSNM | Course Short Name (8A, unique via logical) |
| SGCDSC | Course Description |
| SGBNUM | Base Number |
| SGBSBS | Sub-Base Number |
| SGBCAT | Category Number |
| SGBSCT | Sub-Category Number |
| SGCPTY | Course Payment Type |
| SGCFTM | Fee Term Code |
| SGCMLV | Course Maximum Level |
| SGCTYP | Course Type |
| SGCREG | MOE Registered Flag |
| SGCROY | Royalty Vendor Number |
| Audit fields | Created/Updated date, time, user |

### SGMBSE -- Course Base Classification
4-level composite key: Base + Sub-Base + Category + Sub-Category. Each combination defines one node in the classification hierarchy.

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM507 | BIBASSRC/SCSRC | Available |
| SGM539 | BIBASSRC/SCSRC | Available |
| SGM561 | BIBASSRC/SCSRC | Available |
| SGM533 | BIBASSRC/SCSRC | Available |
| AP0002 | BIBASSRC/MMSRC | Not confirmed in SCSRC -- check availability |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SCHUSR | BIBASSRC/SCSRC | Available |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Delete function was permanently removed in April 2014 |
| BR-002 | Course number is auto-assigned sequentially on add (last in SGMCCT + 1) |
| BR-003 | The 4-level classification (base/sub-base/category/sub-category) must exist in SGMBSE |
| BR-004 | Monthly payment type requires a fee term with more than 1 month |
| BR-005 | Term payment type requires a fee term with exactly 1 month |
| BR-006 | Course short name must be unique (enforced application-side via SGMCCTL1) |
| BR-007 | Course type, payment type, and MOE flag are validated against the TBLFLD reference table |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| ERR,1 | Course Base Number cannot be zero ! |
| ERR,2 | Course Sub-Base Number cannot be zero ! |
| ERR,3 | Course Category cannot be zero ! |
| ERR,4 | Course Sub-Category cannot be zero ! |
| ERR,5 | Course Short Name cannot be blank ! |
| ERR,6 | Course Payment Type must not be blank ! |
| ERR,7 | Course Maximum Level must not be zero ! |
| ERR,8 | Course Type must not be blank ! |
| ERR,9 | MOE Registered Flag must not be blank ! |
| ERR,10 | AP Vendor record not exist ! |
| ERR,11 | Fee Term Code must be blank ! |
| ERR,13 | Course Base record not exist ! |
| ERR,14 | Course Description cannot be blank ! |
| ERR,15 | Course Payment Type not exist, please check ! |
| ERR,16 | MOE Flag not exist, please check ! |
| ERR,17 | Fee Term Code not exist, please check ! |
| ERR,18 | Course Type not exist, please check ! |
| ERR,19 | Fee Term Code not correct for Monthly course ! |
| ERR,20 | Fee Term Code not correct for Term Course ! |
| ERR,21 | Course Code must not be blank ! |
| ERR,22 | Course Short Name not exist ! |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 14/03/2000 | TEECH | Initial creation |
| 16/01/2013 | TEECH | Allow '?' search for course type to come before payment type validation |
| 22/04/2014 | TEECH | Remove Delete function permanently |

---

## 13. Known Gaps and Limitations

- AP0002 (AP Vendor Search) source library was not confirmed; it may be in MMSRC or FASRC.
- ERR,11 says 'Fee Term Code must be blank' but the validation at that point checks FEETRM == 0. This message text appears incorrect -- it should likely say 'Fee Term Code must not be zero'.
- The short name uniqueness check on SCRN1 (SGMCCTL1 chain) is application-level; there is no UNIQUE key constraint on the logical file.
- SCRN2 short name is protected in change mode (N35 DDS indicator -- the ADDFLG='A' sets indicator 35).

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM507 | BIBASSRC/SCSRC | Available |
| SGM539 | BIBASSRC/SCSRC | Available |
| SGM561 | BIBASSRC/SCSRC | Available |
| SGM533 | BIBASSRC/SCSRC | Available |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |

---

## Appendix B -- Source Member Summary

All source members were pre-staged locally in `01_SOURCE_FILE\SGM506_Course_Master\`.
No live AS400 downloads were required for this module.

# SPM172 -- Cash Refund Enquiry
## Complete Functional Specification

**Module:** School Cash Refund Enquiry
**Primary Program:** SPM172 (no CLP controller; called directly)
**CSV S No:** 15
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

**Menu Description:** Cash Refund Enquiry

**Purpose:** This module provides a read-only enquiry screen for cash refund transactions. The user enters a date range (from/to), optionally filters by student or payer number, and optionally filters by refund type. A subfile displays matching refund records. The user may select an individual record (option 'I') to drill into SPM957 for full refund details.

**Mode:** Read-only enquiry with subfile display and drill-down.

**Access Control:** No CLP controller; SPM172 is called directly. The program retrieves the IBM i user ID from the System Data Structure (SDS) and resolves it via MENUPRF. School access is enforced via SGM527 for each individual refund record in the subfile load.

---

## 2. Business Context

School administrators need to review cash refunds processed by the school. This enquiry allows filtering by date range, student/payer identity, and refund type (student refund vs non-student refund). Each row in the results list shows the refund date, school code, reference number, refund type, name, amount, and approval date/name. Selecting a row opens a detailed view via SPM957.

---

## 3. System Architecture

```
SPM172 (Main Enquiry RPG -- called directly, no CLP)
  |-- MENUPRF (resolve user ID to numeric user#)
  |-- SGM527 (School Access Check -- per row)
  |-- SST501 (Student Number Search Popup)
  |-- SPM512 (Payer Number Search Popup)
  |-- SGM525 (Date Validity Check)
  |-- DAT507 (Date Format Conversion)
  |-- DAT508 (Get current date)
  |-- DAT512 (Build 8-digit YYYYMMDD from century+6-digit)
  |-- SST508 (Get Student/Payer Name)
  |-- TBLF03 (Payer Type Popup)
  |-- TBLF04 (Payer Type Validation)
  |-- SPM957 (Refund Detail Drill-down -- called on 'I' selection)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow -- search criteria entry, subfile load, and drill-down.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph.*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy for SPM172.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Cash Refund transactions with related entities.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SPM172 | RPG OPM | ~518 | Main enquiry -- subfile load, date range filter, school access check per row |
| SPM172FM | DDS DSPF | ~127 | SCRN2 (SFL rows) + SCRN1 (SFLCTL) + SCRN3 (error/footer bar) |
| SPM512 | RPG OPM | ~100 | Payer number search popup |
| SPM512FM | DDS DSPF | ~60 | Display file for SPM512 |
| SPM957 | RPG OPM | ~200 | Refund detail drill-down (called on 'I' selection) |
| SPM957FM | DDS DSPF | ~100 | Display file for SPM957 |

---

## 5. Process Flow

### 5.1 Startup

1. SPM172 opens MENUCTL (key=1) for school header text. Resolves IBM i user ID via MENUPRF to get numeric user number (INUSR#).
2. DAT508 is called to get the current date. DAT507 converts to YMD (WSYSD). The default From Date is set to the first day of the current month; the default To Date is set to the current system date.
3. The subfile is cleared and NEWOPT subroutine is called to perform the initial data load.

### 5.2 Screen 1 -- Search Criteria (DDS record format: SCRN1)

(green-screen title: 'SPM172', screen title: 'School Cash Refund Enquiry')

The user enters: From Date (XFRDAT), To Date (XTODAT), Reference number (WTNUMB, optional), Type (WTTYPE, optional -- '1'=Student, '0'=Non-Student).

- **Cmd 01 (Return):** Exits the program.
- **Cmd 02 (Student#):** Calls SST501 to search for a student number. Sets type to '1'.
- **Cmd 03 (Payer#):** Calls SPM512 to search for a payer number. Sets type to '0'.
- **Cmd 04 (Type Search):** '?' in the type field triggers TBLF03 popup (partition STTYPE) for type selection.
- **Cmd 06 (Initially On):** Shows/hides the scroll-last button on the subfile.
- **Cmd 07 (Accept):** Validates all fields and loads/reloads the subfile.
- **Cmd 08 (Load More):** Loads the next page of results.

### 5.3 Subfile Row Selection

The subfile (SCRN2) shows up to 10 rows per page. Each row shows: Date, School code, Reference number, Type ('1'=Student, '0'=Non-Student), Name, Amount, Approval status.

Entering 'I' in the selection field for a row calls SPM957 with the internal transaction number (YPFNUM) for a detailed drill-down view.

### 5.4 Subfile Load (LDSFLE Subroutine)

LDSFLE reads ARTENDL4 sequentially from the From Date key:
1. Skips records with transaction type not 35 or tender type not 1 (not cash).
2. Skips records where the customer number does not match the filter (if a number was entered).
3. Calls SGM527 with the user number and school code to check whether the user may see this school's records. Records for inaccessible schools are skipped.
4. Calls DAT512 to convert the century+6-digit date to YYYYMMDD (YDDAT8).
5. Chains SPMPYHL3 to get the payment reference header (transaction count key YDTCNT).
6. If a type filter is set, skips records that do not match the type.
7. Chains SPMRFHL1 to get the refund header (approval number and approver).
8. Chains SSTMST (type '1') or SPMPAY (type '0') to resolve the name via SST508.

---

## 6. Screen Layouts

### SCRN1 -- Search Criteria (SFLCTL)

| Row | Col | Content |
|---|---|---|
| 1 | 2 | 'SPM172' |
| 1 | 19 | CTLCTR (school name) |
| 1 | 70 | SYSDAT (current date) |
| 2 | 19 | 'School Cash Refund Enquiry' |
| 4 | 2 | 'Refund Date:' + XFRDAT (input from) + 'To' + XTODAT (input to) |
| 5 | 2 | 'Reference#.:' + WTNUMB (input) + WTNUMT (name output) |
| 6 | 2 | 'Type.......:' + WTTYPE (input) + '?' + WTTYPT (description) |
| 8 | 1 | Column headings: Sel / Date / Sch / # / Type / Name / Amount / By |

### SCRN2 -- Subfile Row (SFL)

Each row: SEL (1A input), Date (YDDDAT8), School (YTDSTR 3-digit), Reference number (YTNUMB), Type (YTTYPE), Name (YTNAME 24A), Amount (YDAMNT), Approval date/name (YPFADT).

---

## 7. Validation Rules

| # | Field | Rule | Error |
|---|---|---|---|
| V-001 | From Date | Must not be zero | ERR,1: 'From Date must be entered.' |
| V-002 | From Date | Must be >= 01/01/2001 | ERR,11: 'From Date must be >= 01/01/2001.' |
| V-003 | From Date | Must be a valid date | ERR,2: 'From Date is not valid.' |
| V-004 | To Date | Must not be zero | ERR,3: 'To Date must be entered.' |
| V-005 | To Date | Must be a valid date | ERR,4: 'To Date is not valid.' |
| V-006 | To Date | Must be >= From Date | ERR,5: 'To Date must be >= From Date.' |
| V-007 | To Date | Must not be > system date | ERR,6: 'To Date must be <= System Date.' |
| V-008 | Refund Type | If entered, must be a valid code from TBLFILE STTYPE | ERR,9: 'Student/Payer Type is invalid.' |
| V-009 | Student/Payer # | If entered, must exist in SSTMST (type '1') or SPMPAY (type '0') | ERR,10: 'Student/Payer # is invalid.' |

---

## 8. Database Design

### ARTENDL4 -- AR Tender Logical (read by date range, filtered by transaction type 35 and tender type 1)
Key includes: TDCENT (century) + TDDATE (6-digit date). Fields: TDTRAN (transaction type), TDTEND (tender type), TDCUST (customer number), TDSTR (school code), TDAMNT (amount).

### SPMPYHL3 -- SPM Payment Header Logical
Key: TDTCNT (transaction count). Fields: STTYPE (payer type), SPHNUM, SPHTRM.

### SPMRFHL1 -- SPM Refund Header Logical
Key: SPHTRM (school) + SPHNUM (number). Fields: SPFNUM, SPFADN (approver).

### SSTMST -- Student Master (read by student number)

### SPMPAY -- Payment Master (non-student payers)

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM527 | BIBASSRC/SCSRC | Available |
| SST501 | BIBASSRC/SCSRC | Available |
| SPM512 | BIBASSRC/SCSRC | Available |
| SPM957 | BIBASSRC/SCSRC | Available |
| SST508 | BIBASSRC/SCSRC | Available |
| SGM525 | BIBASSRC/SCSRC | Available |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT512 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Only cash refund transactions (type 35, tender type 1) are shown |
| BR-002 | The user may only see refunds for schools they are authorised to access (checked per row via SGM527) |
| BR-003 | From Date must be on or after 01/01/2001 |
| BR-004 | To Date must not exceed the system date |
| BR-005 | To Date must be greater than or equal to From Date |
| BR-006 | The 'I' selection opens a detailed refund view (SPM957) for the selected record |
| BR-007 | Search results filter by student/payer number and type if entered |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| ERR,1 | From Date must be entered. |
| ERR,2 | From Date is not valid. |
| ERR,3 | To Date must be entered. |
| ERR,4 | To Date is not valid. |
| ERR,5 | To Date must be >= From Date. |
| ERR,6 | To Date must be <= System Date. |
| ERR,7 | Please enter student/payer number. |
| ERR,8 | Student/Payer type must be entered. |
| ERR,9 | Student/Payer Type is invalid. |
| ERR,10 | Student/Payer # is invalid. |
| ERR,11 | From Date must be >= 01/01/2001. |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 24/10/2019 | TAYLH (Janice Tay) | Initial creation |

---

## 13. Known Gaps and Limitations

- SPM172 has no CLP controller; it must be called with the user's context already set up. Access to individual schools is enforced per-row via SGM527, not at the program entry level.
- ERR,7 (please enter student/payer number) and ERR,8 (type must be entered) are defined but no explicit validation path was found in the visible RPG for these; they may be triggered in edge cases not covered in the read portion.
- The subfile SFLSIZ is 11 (10 visible + 1 overflow); only 10 records per page are displayed.

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM527 | BIBASSRC/SCSRC | Available |
| SST501 | BIBASSRC/SCSRC | Available |
| SPM512 | BIBASSRC/SCSRC | Available |
| SPM957 | BIBASSRC/SCSRC | Available |
| SST508 | BIBASSRC/SCSRC | Available |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT512 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03/TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |

---

## Appendix B -- Source Member Summary

All source members were pre-staged locally in `01_SOURCE_FILE\SPM_Cash_Refund_Enquiry\`.
No live AS400 downloads were required for this module.

# SGM599 -- Teacher Payroll/Royalty Dates Maintenance
## Complete Functional Specification

**Module:** Teacher Payroll/Royalty Processing Dates Maintenance
**Primary Program:** SGM599CL / SGM599
**CSV S No:** 13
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

**Menu Description:** Tchr Payroll/Royalty Dates Maint

**Purpose:** This module maintains the Teacher Payroll and Royalty Processing Dates table (SGMTRD). One record is allowed per year-month (YYYYMM). Each record defines the day-of-month on which teacher payroll processing occurs and the day-of-month on which royalty processing occurs for that month. These dates drive the teacher adjustment scheduling system.

**Mode:** Full maintenance -- add new month records, update day fields, delete future-month records. Only one record per month is allowed.

**Access Control:** Authenticated via SGM580 (School User Authentication). Minimum access level 1 is enforced. The CLP comment reads 'Retrieve Education User ID', suggesting this is an EDU-group function.

---

## 2. Business Context

Teacher payroll processing and royalty calculation require specific cut-off dates for each month. These dates are set here in advance. Any changes to dates are only allowed for future months and only when no teacher adjustment records already exist for that month. The same restriction applies to deletion.

The screen also provides a print function (SCRN3 print prompt) to produce a report of all payroll/royalty processing dates via SGM502.

---

## 3. System Architecture

```
SGM599CL (Controller CLP)
  |-- SGM580 (School User Authentication)
  |-- SGM599 (Main Maintenance RPG)
        |-- SGM585 (Teacher Payroll/Royalty Date Search)
        |-- SGM525 (Date Validity Check DDMMYYYY)
        |-- SGM502 (Print Payroll/Royalty Dates report)
        |-- DAT508 (Get current date DDMMYYYY)
        |-- DAT507 (Date Format Conversion)
        |-- DAT506 (Year Range Validation)
        |-- STCPRHL1 (Teacher Payroll Record logical -- lock check)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow from SCRN1 through SCRN2 and SCRN3 with all command paths.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph.*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy from SGM599CL.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Teacher Payroll/Royalty Processing Dates with related entities.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM599CL | CLP | 31 | Controller -- auth via SGM580, calls SGM599 with &INNBR |
| SGM599 | RPG OPM | ~614 | Main maintenance -- SCRN1 month entry, SCRN2 day entry, SCRN3 print prompt |
| SGM599FM | DDS DSPF | ~209 | SCRN1 (month display), SCRN2 (day entry + audit), SCRN3 (print prompt) |
| SGMTRD | DDS PF | ~20 | Teacher Payroll/Royalty Processing Dates (key: SGMYMN 6,0 YYYYMM) |
| SCHUSR | DDS PF | 12 | School User Master (audit name resolution) |
| STCPRHL1 | DDS LF | ~5 | Teacher Payroll Record logical (lock check by SCHYR) |

---

## 5. Process Flow

### 5.1 Startup

1. SGM599CL authenticates via SGM580. On failure, the program exits without displaying any screen.
2. SGM599 chains MENUCTL (key=1) for school header text.
3. DAT508 is called to get the current date (DDMMYYYY). DAT507 converts to YMD (CURDTE). The current year-month (CURYM=YYYYMM) is extracted.
4. INITV subroutine initialises all working fields to zero.

### 5.2 Screen 1 -- Month Entry (DDS record format: SCRN1)

(green-screen title: 'SGM599-1', screen title: 'Payroll/Royalty Processing Dates Entry')

The user enters the processing year-month (YYYYMM format). The system retrieves the existing record for that month (if any) and displays the computed payroll date and royalty date.

- **Cmd 01 (Return):** Exits the program.
- **Cmd 02 (Search):** Calls SGM585 to search and select an existing month record. If selected, the program jumps to TAG02 to display SCRN2.
- **Cmd 05 (Print List):** Opens SCRN3 for the print year selection.
- **Cmd 09 (Add Record):** Validates that SCHYR is not zero, that no existing record exists for that month (ERR,10 if one exists), and that the month is not in the past (ERR,05). If valid, branches to TAG02 for SCRN2.
- **Roll Up / Roll Down:** Navigates SGMTRD sequentially, computing payroll and royalty dates for each month.

### 5.3 Screen 2 -- Day Entry (DDS record format: SCRN2)

(green-screen title: 'SGM599-2', screen title: 'Payroll/Royalty Processing Dates Entry')

Shows the year-month, the teacher payroll processing day (day of month), the royalty processing day (day of month), computed full dates (displayed in DD/MM/YYYY format), a description field, and audit fields (created and updated user/date/time).

- **Cmd 01 (Return):** Returns to SCRN1 without saving.
- **Cmd 07 (Accept):** Validates the day entries. If the existing record's dates are in the past or a teacher payroll adjustment record exists for the month, the fields are protected (indicator 13 or 14). On success, updates the SGMTRD record (or creates if new).
- **Cmd 24 (Delete):** Allowed only when: the record exists AND no teacher payroll adjustment record exists for the month (*IN13 OFF). Deletes the SGMTRD record and returns to SCRN1 with confirmation message ERR,11.

### 5.4 Screen 3 -- Print Prompt (DDS record format: SCRN3)

(green-screen title: 'SGM599-3', screen title: 'Print Payroll/Royalty Processing Dates')

The user enters a 4-digit year (optional; blank = all records). After Cmd 07 (Accept), SGM525 and DAT506 validate the year. If valid, SGM502 is called (batch report). ERR,07 confirms print submitted.

---

## 6. Screen Layouts

### SCRN1 -- Month Entry

| Row | Col | Content |
|---|---|---|
| 1 | 65 | 'Date:' + SCDATE |
| 2 | 18 | 'Payroll/Royalty Processing Dates Entry' |
| 6 | 15 | 'Processing Dates For..........:' + SCHYR (YYYYMM input) |
| 10 | 15 | 'Teacher Payroll Processing Date:' + TPDATE (output) |
| 13 | 15 | 'Royalty Processing Date........:' + RYDATE (output) |
| 22 | 2 | 'Cmd 01 = Return', 'Cmd 05 = Print List', 'Cmd 09 = Add Record' |
| 23 | 2 | 'Cmd 07 = Accept', 'Cmd 02 = Tchr/Royalty Dates Srch' |

### SCRN2 -- Day Entry

| Row | Col | Content |
|---|---|---|
| 4 | 13 | 'Processing Yr/Mth.......:' + SCHYR (output) |
| 6 | 13 | 'Teacher Payroll Day.....:' + TPPDAY (input) + TPDATE (output) |
| 8 | 13 | 'Royalty Processing Day..:' + RYPDAY (input) + RYDATE (output) |
| 10 | 13 | 'Description.:' + DESC (editable) |
| 13 | 13 | 'Record Created ID / Name:' + CRTID + CRTNAM |
| 14 | 13 | 'Record Created Date/Time:' + CRTDTE + CRTTIM |
| 16 | 13 | 'Record Updated ID / Name:' + UPDID + UPDNAM |
| 17 | 13 | 'Record Updated Date/Time:' + UPDDTE + UPDTIM |
| 22 | 61 | 'Cmd 24 = Delete Rec' |

---

## 7. Validation Rules

| # | Field | Rule | Error |
|---|---|---|---|
| V-001 | Year-Month | Must not be zero | ERR,1 |
| V-002 | Year-Month | Must be a valid date (day 01) | ERR,6 / DAT506 error |
| V-003 | Year-Month (Add) | Must not exist already | ERR,10 |
| V-004 | Year-Month (Add) | Must not be a past month | ERR,5 |
| V-005 | Teacher Payroll Day | Day must be valid within the month | ERR,4 |
| V-006 | Royalty Day | Day must be valid within the month | ERR,4 |
| V-007 | Delete | No teacher payroll adjustment records may exist for the month | Indicator 13 blocks Cmd 24 |
| V-008 | Update | Cannot change past dates | Indicator 13/14 protects fields |

---

## 8. Database Design

### SGMTRD -- Teacher Payroll/Royalty Processing Dates
| Field | Type | Description |
|---|---|---|
| SGMYMN | 6,0 | Year-Month (YYYYMM) -- primary key |
| SGMPRD | 2,0 | Teacher payroll processing day (day of month) |
| SGMRYD | 2,0 | Royalty processing day (day of month) |
| SGMDSC | 60A | Description |
| SGMCDT/SGMCTI/SGMCID | Audit | Created date/time/user |
| SGMUDT/SGMUTI/SGMUID | Audit | Updated date/time/user |

### STCPRHL1 -- Teacher Payroll Record (logical, keyed by SCHYR)
Read-only reference to determine whether teacher payroll adjustment records exist for a given month. Used as a lock guard for update and delete.

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM585 | BIBASSRC/SCSRC | Available |
| SGM525 | BIBASSRC/SCSRC | Available |
| SGM502 | BIBASSRC/SCSRC | Available |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT506 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SCHUSR | BIBASSRC/SCSRC | Available |
| STCPRHL1 | BIBASSRC/SCSRC | Available |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Only one record allowed per year-month (enforced application-side via Add check) |
| BR-002 | Records can only be added for future months (not current or past) |
| BR-003 | Records can only be updated or deleted if no teacher payroll adjustment records exist for the month |
| BR-004 | Records can only be updated or deleted if the computed dates are still in the future |
| BR-005 | Day values are validated as valid dates within the specified month |
| BR-006 | The print function can print all records (blank year) or a specific year |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| ERR,1 | Payroll/Royalty Yr/Mth cannot be blanK ! |
| ERR,2 | Teacher Payroll Processing Day must not be Blank ! |
| ERR,3 | Royalty Processing Day must not be blank ! |
| ERR,4 | Payroll/Royalty Day input is invalid, try again ! |
| ERR,5 | Payroll/Royalty Date not allowed for Past Date ! |
| ERR,6 | Payroll/Royalty Yr/Mth is invalid, try again ! |
| ERR,7 | Teacher Payroll/Royalty Processing Dates Printing Completed! |
| ERR,9 | Payroll/Royalty Dates record not exist, <F9> to ADD ! |
| ERR,10 | Payroll/Royalty Processing rec exist, <ADD> not allowed ! |
| ERR,11 | Record <Deleted> successful ........ |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 28/07/2005 | TEECH | Initial creation |

---

## 13. Known Gaps and Limitations

- ERR,2 (Teacher Payroll Day blank) and ERR,3 (Royalty Day blank) are defined but no explicit blank-check is coded in the visible RPG source. The day validation (ERR,4) via SGM525 implicitly handles this if day 0 is passed as an invalid date.
- The STCPRHL1 access is a key-chained lookup (key = SCHYR). If multiple teacher payroll adjustment types share the same year-month key, the first found triggers protection; this is by design.

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM585 | BIBASSRC/SCSRC | Available |
| SGM525 | BIBASSRC/SCSRC | Available |
| SGM502 | BIBASSRC/SCSRC | Available |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT506 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## Appendix B -- Source Member Summary

All source members were pre-staged locally in `01_SOURCE_FILE\SGM599_Teacher_Payroll_Dates\`.
No live AS400 downloads were required for this module.

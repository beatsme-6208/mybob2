# SGM618 -- School OPTIONS Maintenance (O&M)
## Complete Functional Specification

**Module:** School OPTIONS Maintenance for Operations and Management
**Primary Program:** SGM618CL / SGM618
**CSV S No:** 12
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

**Menu Description:** School OPTIONS Maint. for O&M

**Purpose:** This module allows school users (EDU group) to view and modify a specific subset of the system OPTIONS file. Only option codes with OPTSYS='SCH' are accessible. The screen presents a subfile (page of options at a time) showing the option number, description, current status/value, and input fields for the new value. Each option type may be a text value (Y/N flag), a numeric value, or a description field.

**Mode:** Subfile maintenance -- read all accessible option codes and allow selective update.

**Access Control:** Authenticated via SGM580 (School User Authentication). Group profile is retrieved. School program access level is checked via SCHPAL (key 'SGM618').

---

## 2. Business Context

The OPTIONS file contains system-wide control parameters. School administrators need to adjust certain parameters without requiring a system administrator. This module provides a tightly scoped interface that exposes only the school-relevant option codes (prefix SCH). Examples include:

- Option 8251: A Y/N flag controlling a school percentage setting.
- Option 8258: Numeric -- maximum months an EDU user may backdate student movements (1-24).
- Options 8282-8285: Numeric -- days allowed for exam, studio, miscellaneous refunds.
- Option 8202: Numeric -- registration amount.
- Options 8302-8310: Numeric -- various operational parameters added from 2016 onwards.
- Option 8237: Numeric -- cash limit (reinstated in August 2024 after prior removal).
- Option 8238: Numeric -- added October 2025.

---

## 3. System Architecture

```
SGM618CL (Controller CLP)
  |-- SGM580 (School User Authentication)
  |-- SGM618 (Main Maintenance RPG -- subfile)
        |-- DATGET (Get current date DDMMYYYY)
        |-- DATCHG (Change date format SYS/YMD)
        |-- DATE10 (System date with century)
        |-- SCHPAL (School Program Access Level -- access check)
        |-- SCHUALL1 (School User Access Level logical -- user level)
        |-- MENUPRF (Menu User Profile -- resolve user number)
        |-- CHG001 (Change Log Writer)
```

**Diagram 1 -- Process Flow:**

![Process Flow](diagrams/fig1_process_flow.jpg)

*Figure 1: Process flow -- subfile load and update cycle.*

**Diagram 2 -- Component Graph:**

![Component Graph](diagrams/fig2_component_graph.jpg)

*Figure 2: Component dependency graph.*

**Diagram 3 -- Call Hierarchy:**

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

*Figure 3: Call hierarchy from SGM618CL.*

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- OPTIONS with related entities.*

---

## 4. Source File Inventory

**Downloaded from IBM i:** No new downloads required. All source files were already staged locally.

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM618CL | CLP | 29 | Controller -- auth via SGM580 (retrieves group profile), calls SGM618 |
| SGM618 | RPG OPM | 386 | Subfile maintenance -- loads OPTIONS rows, validates, updates, writes audit |
| SGM618FM | DDS DSPF | 95 | SCRN2 (SFL rows) + SCRN1 (SFLCTL) + SCRN3 (error/footer bar) |

---

## 5. Process Flow

### 5.1 Startup

1. SGM618CL retrieves the current IBM i user profile (RTVUSRPRF) including the group profile (&GRP).
2. SGM580 is called with user group 'SCH', minimum level 1, program 'SGM618'. On failure, the program exits.
3. SGM618 opens MENUCTL (chain key=1 for school name).
4. DATGET and DATCHG are called to obtain the system date in YMD format. DATE10 is then called for the century-inclusive date.
5. MENUPRF is chained on USERID to resolve the numeric user number (INUSR#).
6. SCHUALL1 is chained on INUSR# to obtain the user's school access level (SCHALN).
7. SCHPAL is opened and chained on 'SGM618' to retrieve the minimum access level for this program (YCHPCL). If SCHPAL chain fails, YCHPCL defaults to 9 (maximum restriction).

### 5.2 Subfile Load

The program iterates through the array of option codes (OPT array -- 16 codes as of the latest amendment). For each code:
1. CHAIN OPTIONS on the option code.
2. If the option exists, call LDSFLE subroutine to add a row to the subfile (SCRN2).
3. Indicators *IN70 (alpha), *IN71 (numeric), *IN72 (description) are set based on the option code to control which input field type is active and displayed/protected.

After loading, SCRN1 (SFLCTL) is written and EXFMT SCRN1 accepts user input.

### 5.3 Accept and Update Loop

After the user presses Cmd 07 (Accept), the program reads each subfile record via READC SCRN2:
1. For each changed row, SAVER subroutine is called.
2. SAVER chains the OPTIONS record. If changed values are found (NEWVAL, SNDES1, NEWNUM differ from stored values), CHG001 is called to write an audit log.
3. The OPTIONS record is updated with the new values via UPDATR.

Cmd 01 (Return) exits without saving. Option 8258 has an additional range check: value must be between 1 and 24 (validation subroutine VALID called during READC loop via EXSR VALID).

### 5.4 Scroll and Roll

Cmd 06 (Drop) triggers SFLDROP to show/hide the existing-record format. Roll keys (ROLLUP 88 / ROLLDOWN 89) are not used -- the subfile is single-page (SFLSIZ=16, SFLPAG=8).

---

## 6. Screen Layouts

### SCRN1 -- Subfile Control (SFLCTL)

(green-screen title: 'SGM618', DDS record format: SCRN1)

| Row | Col | Content |
|---|---|---|
| 1 | 2 | 'SGM618' |
| 1 | 20 | CTLCTR (school name) |
| 1 | 70 | SYSDAT (current date) |
| 2 | 20 | 'Selected Options Maintenance' |
| 4 | 2 | Column headings: Opt / Description / Sts / Value |
| 22-23 | 2 | Footer: Cmd 01 Return, Cmd 07 Accept, Cmd 06 Existing Record, Roll Keys |

### SCRN2 -- Subfile Row (SFL)

Each row shows: SNOPT (option code, output), SNDES1 (description, editable), status (CTLQST, CTLQNV output), and input fields NEWVAL (alpha) / NEWNUM (numeric) depending on the option type.

---

## 7. Validation Rules

| # | Option | Rule | Error |
|---|---|---|---|
| V-001 | 8251 | Value must be 'Y' or 'N' | MSG,2: 'Please enter Y or N.' |
| V-002 | 8258 | Value must be >= 1 | MSG,4: 'Please enter >=1 for no. of month allowed for student movement.' |
| V-003 | 8258 | Value must be <= 24 | MSG,5: 'No. of months allowed for student movement cannot be > 24.' |

---

## 8. Database Design

### OPTIONS -- System Options File
Key: OPTSYS (3A system code) + OPTKEY (4,0 option number).
Relevant fields: CTLQST (1A string value), CTLQNV (10,3 numeric value), CTLQDS (60A description), CTLCHG (8,0 last change date).

### SCHPAL -- School Program Access Level
Key: SCHPGM (8A program name). Field: SCHPCL (access level required).

### SCHUALL1 -- School User Access Level (logical on SCHUAL)
Key: SCHUSN (user number). Field: SCHALN (access level).

### MENUPRF -- Menu User Profile
Key: MENUSR (user ID). Field: MENUSR (numeric user number).

---

## 9. External Dependencies

| Program/File | Source | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| DATGET | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATCHG | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| CHG001 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SCHPAL | BIBASSRC/SCSRC | Available |
| SCHUALL1 | BIBASSRC/SCSRC | Available |

---

## 10. Business Rules Summary

| BR | Rule |
|---|---|
| BR-001 | Only option codes with OPTSYS='SCH' are shown; non-SCH codes are never accessible |
| BR-002 | The user's school access level must meet the minimum set in SCHPAL for program 'SGM618' |
| BR-003 | Option 8251 accepts only Y or N as values |
| BR-004 | Option 8258 (backward month limit) must be in the range 1-24 |
| BR-005 | Each changed option value is individually audit-logged via CHG001 before the OPTIONS record is updated |
| BR-006 | The description field (CTLQDS) is editable on-screen and is audited if changed |

---

## 11. Error Messages

| # | Message Text |
|---|---|
| MSG,1 | Percentage figure cannot be greater than 100 %. |
| MSG,2 | Please enter Y or N. |
| MSG,3 | Please enter Description. |
| MSG,4 | Please enter >=1 for no. of month allowed for student movement. |
| MSG,5 | No. of months allowed for student movement cannot be > 24. |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 04/06/2003 | TEECH (Tee Chong Hong) | Initial creation (copied from DEV544) |
| 25/02/2005 | TAYLH (Janice Tay) | Added option 8258 from screen (EDU backward month limit) |
| 28/08/2007 | TEECH | Added option 8282 (student master minimum age control) |
| 05/10/2007 | TEECH | Added options 8283, 8284, 8285 (refund days -- exam, studio, misc) |
| 04/10/2010 | TEECH | Added option 8202 (registration amount) |
| 18/08/2016 | TAYLH | Added options 8303, 8306-8309 |
| 13/02/2017 | TAYLH | Added option 8310 |
| 18/01/2022 | TAYLH | Added option 8237 (cash limit) |
| 23/07/2024 | TAYLH | Removed option 8237 (SA request) |
| 01/08/2024 | TAYLH | Reinstated option 8237 (Stephen request) |
| 22/10/2025 | TAYLH | Added option 8238 (AFD/SSR request by Stephen) |

---

## 13. Known Gaps and Limitations

- MSG,1 (percentage > 100) is defined but no option code currently triggers it in the current source; it may be a legacy message from DEV544.
- MSG,3 (please enter description) is defined but no VALID subroutine check triggers it currently.
- The SCHPAL access level check: if SCHPAL chain fails (YCHPCL=9), no user (level <= 8) can proceed, effectively locking the screen. This is a potential misconfiguration risk.

---

## Appendix A -- Dependency Availability

| Program/File | Library | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| DATGET | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATCHG | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| CHG001 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SCHPAL | BIBASSRC/SCSRC | Available |
| SCHUALL1 | BIBASSRC/SCSRC | Available |

---

## Appendix B -- Source Member Summary

All 3 source members were pre-staged locally in `01_SOURCE_FILE\SGM618_School_Options_Maintenance\`.
No live AS400 downloads were required for this module.

# Exam Grade Incentive Generate Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam Grade
Incentive Generate Enq module (SXM716, module S499) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning migration
or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module is a read-only enquiry over the exam grade incentive rate master: it lists the
rate records (per exam, with validity window, per-student percentage/amount and last
update date), filtered by exam code and by record status (Active / Inactive).

**Screen reference:** SCRN1 (Exam Code + Status inputs with name/description displays),
SCRN2 (13-row result subfile: Exam, Description, Exam YM From/To, % per Student, Amount,
Date), SCRN3 (footer with "Roll Keys to Page") -- confirmed from local read of
01_SOURCE_FILE\SXM716_Exam_Grade_Incentive_Generate_Enq\SXM716FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

| Property | Value |
|---|---|
| Module Name | Exam Grade Incentive Generate Enq |
| Primary Program | SXM716 |
| Controller | None (no CLP staged) |
| Screen File | SXM716FM |
| DDS Record Formats | SCRN1 (search screen + subfile control), SCRN2 (result subfile rows), SCRN3 (footer) |
| Primary Database Files | SXMGIT (incentive rate master) |
| Reference Files | MENUCTL, MENUPRF, SGMEXML1 (exam name), TBLF03/TBLF04 (status table SZSTSF) |
| Business Area | Music School Administration -- Teacher Payroll / Exam Grade Incentive |

The module supports: filtering by exam code (blank = all), filtering by status ('A' Active
default, 'I' Inactive, '?' prompts the full status table), and paging with the roll keys.
There is no selection or write action -- the subfile rows carry no input fields.

---

## 2. How to Access This Module

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. The program resolves the signed-in user's internal number
from the user-menu profile file at startup but applies no further access filtering to the
listed rate records.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM716-User-Stories.md.

- **US-001:** Browse the incentive rate master
- **US-002:** Filter by exam code
- **US-003:** Filter by record status (active / inactive)
- **US-004:** Page through long result lists
- **US-005:** Return to the menu without changing anything

---

## 4. Business Rules

### BR-001: No Controller -- Read-Only Enquiry

**Rule:** No CLP is staged. The menu calls SXM716 directly. The program performs no
SGM580-style check; it only resolves the user's internal number (MENUPRF chain on the user
profile; zero when unregistered). All file access is read-only -- the module cannot change
any record.

Source: SXM716.RPG lines 33-35 (MENUPRF chain); file specifications (all DISK, no output
operations in the staged source).

---

### BR-002: Default Status Is 'A' (Active) With a Table-Driven Description

**Rule:** On startup the status field defaults to 'A'; its description is read from the
status description table (TBLF04 on table 'SZSTSF', value 'A'). The exam-code name display
defaults to "(Blank for all)" whenever the exam code is blank.

Source: SXM716.RPG lines 56-64 (WSTS='A', TBLNAM='SZSTSF', TBLF04 call).

---

### BR-003: Exam Code Filter

**Rule:** A blank exam code lists all rate records. A non-blank code is chained against
the exam master (SGMEXML1): a hit shows the exam name beside the field; a miss shows the
error text and returns to the top. In the list itself, when a code is entered only records
with that exam code are read (the file is positioned on the code).

Source: SXM716.RPG lines 80-91 (validation chain, ERR,1 on miss), lines 162-165 (LDSFLE
code filter).

---

### BR-004: Status Filter -- 'A' Shows Rates Active This Month

**Rule:** With status 'A' a rate record is listed only when its validity window covers the
current system year/month: records whose end month (SGTEYM) is earlier than the current
month AND not zero are skipped, and records whose start month (SGTSYM) is later than the
current month are skipped.

Source: SXM716.RPG lines 167-173 (skip tests on SGTEYM and SGTSYM vs CURYM).

---

### BR-005: Status Filter -- 'I' Shows Records Outside the Active Rule (as coded)

**Rule:** With status 'I' the program skips, exactly as the conditional chain evaluates:
records whose end month is zero AND whose start month has not yet been reached (the combined
condition "(current <= start AND current >= end) OR current <= start AND end = 0"). In
plain terms: not-yet-started open-ended rates are hidden; records with an end month set are
listed. The exact intent of the compound condition cannot be stated more precisely than the
source proves.

Source: SXM716.RPG lines 175-182 (compound IFLE/ANDGESGTEYM/ORLE/ANDEQ0 chain).

---

### BR-006: Status Input '?' Prompts the Status Table

**Rule:** Typing '?' in the status field calls TBLF03 on table 'SZSTSF' to list/validate
the allowed status values; a returned non-blank value becomes the filter, and the matching
description (TBLF04) is shown beside the field. A blank status simply redisplays the
current description.

Source: SXM716.RPG lines 94-115 (WSTS='?' branch, TBLF03 and TBLF04 calls).

---

### BR-007: Result Row Content

**Rule:** Each listed rate shows: exam code, exam name (resolved on SGMEXML1, blank on
miss), start month (YYYYMM), end month (YYYYMM), per-student percentage, per-student
amount, and the last-update date converted from YMD to DMY display via DAT507. Rows are
written to a 13-row subfile (12 data rows per page + control); the roll keys page the
list.

Source: SXM716.RPG lines 184-207 (row build, name chain, DAT507 date conversion);
SXM716FM.DSPF SCRN2/SCRN1 (SFLSIZ 14, SFLPAG 13, ROLLUP on N55).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Incentive Generate Enq] --> B[Direct call -- no CLP wrapper]
    B --> C[Startup: user number, system date, default status A]
    C --> D[SCRN1: Exam Code and Status inputs]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Enter or change --> G{Exam code valid?}
    G -- miss --> H[Error shown, reload] --> D
    G -- ok or blank --> I{Status value}
    I -- question mark --> J[TBLF03 status prompt] --> D
    I -- A or I or blank --> K[Read rate master with filters]
    K --> L{Status filter}
    L -- A --> M[List rates whose window covers current month]
    L -- I --> N[List rates per the inactive rule]
    M --> O[Show subfile with name, window, percent, amount, update date]
    N --> O
    O --> D
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Exam Code (when not blank) | Chain on exam master SGMEXML1 | Error text shown, screen reloads |
| V-002 | SCRN1 | Status = '?' | TBLF03 validation of table SZSTSF | Blank/invalid value leaves filter unchanged |

---

## 7. Data Entities

### Exam Grade Incentive Rate Master (SXMGIT)

**Purpose:** One record per exam incentive rate: exam code (SGTEXM), validity window
(SGTSYM/SGTEYM months), per-student percentage (SGTPRA), per-student amount (SGTPSA), last
update date (SGTUDT). Read sequentially / positioned on exam code. Definition not staged.

### Exam Master (SGMEXML1)

**Purpose:** Exam code -> exam name (SXMNAM) for the display. Definition not staged.

### Reference Files

- **MENUCTL:** screen text. Staged in _SUBPROGRAMS.
- **MENUPRF:** user profile -> internal user number. Staged in _SUBPROGRAMS.
- **TBLF03 / TBLF04:** table value prompt / description lookup for table 'SZSTSF'.
  Available (MMSRC).
- **SXM716FM:** display file (staged in this folder).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 / DAT507 | System date / format conversion | Available (CTLSRC) |
| TBLF03 | Status value prompt ('?') | Available (MMSRC) |
| TBLF04 | Status description lookup | Available (MMSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMGIT | Read (SETLL/READ) | Rate master; the only business file read |
| SGMEXML1 | Read (CHAIN) | Exam name |
| MENUCTL | Read (CHAIN) | Screen text |
| MENUPRF | Read (CHAIN) | User -> internal number |

---

## 9. Security and Authorization

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. The internal user number is resolved but not used to
filter the listed rate records (the enquiry is system-wide).

---

## 10. Error Messages

Compile-time tables: TXT ("(Blank for all)" -- name-display default) and ERR (2 texts).

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Status input is not VALID." | Declared for status errors; in the staged source it is ALSO shown on an invalid EXAM CODE (chain miss on SGMEXML1) -- see Known Gaps |
| ERR,2 | "From Exam Month must be in YYYYMM format." | Declared; not assigned in staged source |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| ERR,1 wording reused for exam-code errors | An invalid exam code shows "Status input is not VALID." -- a misleading message (the ERR table supplies only two texts). | BR-003 |
| ERR,2 unused | "From Exam Month must be in YYYYMM format." is declared but never shown -- suggests a month filter was planned or removed. | -- |
| 'I' status rule is opaque | The compound conditional for status 'I' is hard to read; documented exactly as coded. Migration should confirm intent. | BR-005 |
| SXMGIT / SGMEXML1 definitions not staged | Field lists are limited to fields the program references. | -- |

---

## 12. Considerations for Modernisation

1. **Fix the error mapping** so an invalid exam code gets its own message.
2. **Confirm the 'I' status semantics** with the business before migrating.
3. **Replace the sequential scan** with a keyed/paged query.
4. **Retire or use ERR,2** depending on whether a month filter is required.

---

*End of SXM716 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM716_Exam_Grade_Incentive_Generate_Enq\SXM716FM.DSPF*
*Business rules traced to local staged source: SXM716.RPG*
*Document standard: Business View v2 | December 2026*
# YMS Tchr Token Pay Generate Dt Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the YMS
Teacher Token Pay Generate Date Enquiry module (STC893) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

STC893 is a **read-only enquiry** over the YMS Teacher Token Incentive Generate Date
table (STCTPT). The user enters (or accepts the default) a "Start at Process Month"
(YYYYMM). The program positions at that month and loads a one-page subfile (15 rows) of
subsequent generate-date records, showing for each: Process Month, Process Item Day,
Item Start Month, End Month, Number of Months, Process (update) Date, Updated Time, and
Updated By (user name resolved from the School User Master). The screen has no
maintenance capability of any kind -- Cmd01 (Return) is the only command.

**DDS screen references:** SCRN1 (control record: title "YMS Tchr Token Incentive
Generate - Dt Enq", "Start at Process Month" input, subfile column headers), SCRN2
(subfile detail rows), SCRN3 (footer record: system title + "Cmd 01 = Return") --
confirmed from local read of
01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893FM.DSPF.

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

The module displays the Teacher Token Incentive generate-date records: for each
processing month, the program date details, the incentive item's start month, end
month, number of months, and who last updated the record (and when).

Key behaviours:

- **Default month:** on open, the "Start at Process Month" field defaults to the
  current system year-month (system date divided by 100, i.e. YYYYMM).
- **Load:** the program positions in the generate-date file at the entered month and
  reads forward sequentially, loading up to 15 records onto the subfile (page size 15
  of subfile size 16, KEEP). Reading continues to end-of-file -- there is no "only
  from this month" boundary beyond the positioning.
- **Change month:** typing a new value into "Start at Process Month" (the CHANGE field,
  indicator 02) reloads the subfile from the new month.
- **Cmd01 (Return)** exits the program.
- The subfile is display-only: there are no selectable fields and no maintenance.

| Property | Value |
|---|---|
| Module Name | YMS Tchr Token Pay Generate Dt Enq |
| Primary Program | STC893 |
| Controller | None -- no CLP wrapper (see Security section) |
| Screen File | STC893FM |
| DDS Record Formats | SCRN1 (subfile control), SCRN2 (subfile detail, SFL), SCRN3 (footer) |
| Primary Database File | STCTPT -- YMS Teacher Token Incentive Generate Date table (read-only) |
| Related Files | MENUCTL (System Control), SCHUSR (School User Master, name resolution) |
| Business Area | Music School Administration -- Teacher Payroll / Token Incentive (YMS) |
| Created | Janice Tay, 19/09/2024 |

---

## 2. How to Access This Module

This module is accessed from the YMS Teacher Payroll / Token administration area of
the Music School Administration menu. The exact menu option number was not confirmed
from source code.

**No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority.** The staged folder contains only STC893.RPG
and STC893FM.DSPF; there is no STC893CL member.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers the YMS Tchr Token Pay Generate Dt Enq option |
| 3 | Select the option; the menu job calls STC893 directly |
| 4 | The program reads the screen title from System Control (MENUCTL) and the system date |
| 5 | The generate-date enquiry screen opens with the subfile pre-loaded from the current year-month |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC893-User-Stories.md.

- **US-001:** View token incentive generate-date records from the current month
- **US-002:** Start the listing at a chosen process month
- **US-003:** See who last updated each generate-date record and when
- **US-004:** Exit the enquiry (Cmd01)

---

## 4. Business Rules

### BR-001: No CLP Wrapper -- Direct Call

**Rule:** The module has no controller CLP. The menu job calls STC893 directly;
authorisation is enforced by the calling menu and IBM i object authority. There is no
application-level school-user check (no SGM580 call anywhere in the source).

Source: staged folder 01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\
contains only STC893.RPG and STC893FM.DSPF; no CALL to SGM580 exists in STC893.RPG.

---

### BR-002: Start Month Defaults to the Current System Year-Month

**Rule:** At startup the system date is obtained (screen date with century via DAT508,
converted to YYYYMMDD via DAT507), then divided by 100 to give the current year-month,
which becomes the default "Start at Process Month".

Source: STC893.RPG lines 29-44 (DAT508/DAT507 calls; WSYSDT DIV 100 -> WTTPYM).

---

### BR-003: Listing Is Positioned at the Start Month and Read Forward to End-of-File

**Rule:** The program positions (SETLL) in the generate-date file at the entered
start month and reads every record from that position forward until end-of-file,
loading at most one page (15 rows) onto the subfile. The listing is therefore
"from the chosen month onward", capped at 15 rows per load; there is no paging key or
Cmd08/scroll facility in the program.

Source: STC893.RPG lines 76-86 (NEWOPT: SETLL STCTPT WTTPYM; clear subfile; LDSFLE),
lines 90-123 (LDSFLE: READ loop with indicator 55 for EOF; WRITESCRN2 per record).

---

### BR-004: One Page of 15 Rows, Kept on Screen

**Rule:** The subfile holds 16 entries of which 15 display per page (SFLSIZ 0016,
SFLPAG 0015, KEEP). The first record of the page is highlighted as the current record
(SFLRCDNBR from RRN). There is no roll/page command in the program, so only the first
15 records from the start month are visible.

Source: STC893FM.DSPF lines 37-42 (SFLDSP/SFLCLR/SFLSIZ/SFLPAG/SFLRCDNBR); STC893.RPG
lines 53, 114-121 (RRN counting, WRITESCRN2, current-record number).

---

### BR-005: Changing the Start Month Reloads the Listing

**Rule:** The "Start at Process Month" field is the screen CHANGE field (indicator
02). Any change to it causes the subfile to be cleared and reloaded from the new
month.

Source: STC893FM.DSPF line 33 (CHANGE(02)); STC893.RPG lines 58-61 (DO on 02 ->
EXSR NEWOPT -> GOTO START).

---

### BR-006: Updated-By Name Is Resolved from the School User Master

**Rule:** Each row's "Updated By" column shows the user NAME looked up from the School
User Master (SCHUSR) by the record's update-user-number field. If the lookup fails, the
column is left blank.

Source: STC893.RPG lines 110-112 (YTTUIT blanked; CHAIN SCHUSR on update-user; on
success move user name).

---

### BR-007: Update Date Is Displayed in DD/MM/YYYY

**Rule:** The stored update date (YYYYMMDD) is converted to DD/MM/YYYY via DAT507 for
display; the stored update time is displayed as stored.

Source: STC893.RPG lines 102-108 (DAT507 YMD -> DMY; update-time move).

---

### BR-008: Read-Only Enquiry -- No Selection or Maintenance

**Rule:** The subfile rows are output-only; the screen defines no selectable/check
field. The program's "was there a selection" test branches both lead back to the
screen loop, so even a hypothetical selection produces no action. The only command is
Cmd01 (Return). No writes to any file occur anywhere in the program.

Source: STC893FM.DSPF (SCRN2 fields all 'O' output-only, no CHECK/CSLFNW); STC893.RPG
lines 63-67 (N51 test -> GOTO START in both branches), line 51 (KA -> END).

---

### BR-009: No Validation of the Entered Start Month

**Rule:** The entered start month is NOT format-validated (no SGM525, no range check,
no year-range check). It is used directly as the positioning key. A zero or
out-of-range value simply positions the file (SETLL) and the read returns whatever
records fall at/after that key position (or none).

Source: STC893.RPG (no validation calls on WTTPYM anywhere; only DAT508/DAT507 are
called, both at startup for the system date).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open STC893] --> B[Read screen title from MENUCTL]
    B --> C[Get system date via DAT508 and DAT507]
    C --> D[Default start month to current YYYYMM]
    D --> E[NEWOPT: position at start month in STCTPT]
    E --> F[LDSFLE: read forward up to 15 records]
    F --> G[Resolve updated-by name from SCHUSR per row]
    G --> H[Display subfile screen]
    H --> I{User action}
    I -->|Change start month| E
    I -->|Enter without change| H
    I -->|Cmd01| J[Exit program]
```

---

## 6. Validation Rules

| # | Field / Action | Rule | Error Shown |
|---|---|---|---|
| -- | (none) | The module performs NO field validation | n/a |

Note: The start month is not validated (BR-009). The screen has no error line and the
program defines no error messages.

---

## 7. Data Entities

- **Teacher Token Incentive Generate Date record** (STCTPT) -- central read-only table:
  process month, process item day, item start month, end month, number of months, and
  update audit fields. Definition NOT staged (see Known Gaps).
- **System Control** (MENUCTL) -- screen title/footer text.
- **School User Master** (SCHUSR) -- resolves the record's update-user number to a name.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Screen system date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD -> DMY) | Available (CTLSRC) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STCTPT | Read (keyed positioning + sequential read) | Generate-date records |
| MENUCTL | Read | Screen title/footer text |
| SCHUSR | Read | Updated-by name resolution |

---

## 9. Security and Authorization

- **No CLP wrapper.** The module is called directly from the menu/job; authorisation is
  enforced by the calling menu and IBM i object authority.
- **No SGM580 (or any other) authorisation call** exists in STC893.
- The module is read-only, so it poses no data-change risk.

---

## 10. Error Messages

None. The program defines no error table and the display file has no error line
(footer SCRN3 shows only the system title and "Cmd 01 = Return").

---

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Detail |
|---|---|---|
| G1 | STCTPT definition not staged | Field names/types inferred from RPG usage and DDS column headers only; physical key layout: Unable to determine from source code. |
| G2 | Dead selection code | The "subfile not empty" test (N51) leads back to the screen loop in BOTH branches (STC893.RPG lines 63-67); any intended detail/selection behaviour cannot be determined from source code. |
| G3 | No paging | Only the first 15 records from the start month load; no page-down or scroll exists in the program. |
| G4 | No start-month validation | Arbitrary values are accepted; out-of-range keys simply yield few or no rows. |
| G5 | No application-level authorisation | Read-only exposure risk is limited, but access control relies on menu configuration. |

---

## 12. Considerations for Modernisation

- Simple read-only enquiry: straightforward to replace with a query/screen; the business
  content is the STCTPT row layout plus the SCHUSR name lookup.
- Add real paging and month-range filtering if the 15-row cap proves limiting.
- The dead selection branch (G2) suggests a detail screen may have been intended;
  confirm with business owners.
- Only two shared utilities are used (DAT508, DAT507) -- minimal dependency footprint.

---

*End of STC893 Business Rules Wiki -- Business View v2.0*
*Sources: 01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893.RPG, STC893FM.DSPF; shared utilities per 01_SOURCE_FILE\_SUBPROGRAMS\*
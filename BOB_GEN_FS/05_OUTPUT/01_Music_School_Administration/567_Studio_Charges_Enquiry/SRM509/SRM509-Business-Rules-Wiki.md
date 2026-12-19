# Studio Charges Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Studio
Charges Enquiry module (SRM509) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lists studio booking charge records (the Studio Booking Charge Table). From
the listing the user can either select a charge number (returned to a calling program)
or drill into the charge details -- the per-store booking rate rows with start and end
dates -- in a companion detail screen (SRM510). Charge rows are filtered by a status
choice (Active / Inactive / All) and, when a status is chosen, by whether the charge's
booking period covers today's date.

**DDS screen references (SRM509FM):** SCRN1 (control: "Start at Charge Number", status
choice), SCRN2 (subfile detail rows), SCRN3 (overlay: footer, command-key labels, error
message line). **Companion SRM510FM:** SCRN1/SCRN2/SCRN3 for the charge detail screen.
Confirmed from local reads of 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\.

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

The Studio Charges Enquiry module ("Search For Studio Charge Number" on screen) lists
the studio booking charge table: one row per charge number, showing the charge number,
student indicator, group/individual indicator, purpose, instrument department short
name, instrument model description, minimum booking hours, header description, and
charge status.

The controller (SRM509CL) performs a standard school-user authority check (SGM580,
' SCH', minimum level 1, program name 'SRM509') before opening the screen.

Key capabilities:

- **Browse** the charge table from a starting charge number (up to 12 visible rows per
  page).
- **Filter by status:** A (Active), I (Inactive), or blank (All). With a status chosen,
  only charges whose booking detail periods make them valid/invalid today are listed.
- **Select a charge number** ('X' in the Sel column) -- the charge number is returned to
  the calling program.
- **Drill into details** ('I' in the Sel column) -- opens the companion detail screen
  (SRM510, "Search For Charge Number Information") listing the charge's per-store
  booking rates, store numbers, hour indicators, and start/end dates.
- **Cmd01** ends the enquiry.

| Property | Value |
|---|---|
| Module Name | Studio Charges Enquiry |
| S Number | S567 |
| Primary Program | SRM509 |
| Controller | SRM509CL |
| Companion Program | SRM510 (charge detail enquiry) |
| Screen Files | SRM509FM (SCRN1/SCRN2/SCRN3), SRM510FM (SCRN1/SCRN2/SCRN3) |
| Primary Database Files | SGMSRH (Booking Charge Header), SGMSRD (Booking Charge Detail) |
| Related Files | INVDPT (Instrument Department), MENUCTL (System Control) |
| Business Area | Music School Administration -- Studio / Room Booking |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (Studio area; exact
option number not confirmed from source code). The controller runs a standard school
user authority check before the screen opens.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Studio Charges Enquiry |
| 3 | Select the option |
| 4 | SRM509CL retrieves the user id (RTVUSRPRF) and calls SGM580 with the 'SCH' user type, minimum level 1, and program name 'SRM509' |
| 5 | If SGM580 returns anything other than 'OK', the controller ends without opening the screen |
| 6 | On 'OK', SRM509CL calls SRM509 passing the user's school number and a zero starting charge number |
| 7 | The charge listing opens, positioned at the first charge number, with the status filter defaulting to Active |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SRM509-User-Stories.md.

- **US-001:** Open the studio charge enquiry through the menu (authorised)
- **US-002:** Browse studio booking charges from a starting charge number
- **US-003:** Filter the listing by charge status (Active / Inactive / All)
- **US-004:** Select a charge number for a calling program
- **US-005:** Drill into a charge's booking detail rows
- **US-006:** Page through the listings
- **US-007:** Exit the enquiry

---

## 4. Business Rules

### BR-001: The Controller Enforces School-User Authority Before Opening the Screen

**Rule:** SRM509CL retrieves the calling user profile, then calls the shared authority
check SGM580 with user type 'SCH', the user id, minimum level 1, the user's school
number (initially zero), a program name of 'SRM509', and a two-character cancel code
field. If the cancel code is not 'OK', the controller ends immediately and the screen
never opens.

Source: SRM509CL.clp lines 26-29 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: The Menu Entry Passes the User's School and a Zero Starting Charge Number

**Rule:** The controller calls SRM509 with two parameters: the school number set by the
authority check, and a starting charge number initialised to zero. The listing therefore
opens at the first charge number in the table.

Source: SRM509CL.clp lines 9 (DCL &CHRG# TYPE(*DEC) LEN(6 0) -- no VALUE, defaults to zero), 35 (CALL PGM(SRM509) PARM(&INNBR &CHRG#)).

### BR-003: The Status Filter Must Be A, I, or Blank

**Rule:** The "Sel All/Active/Inactive rec" field accepts only 'A' (Active), 'I'
(Inactive), or blank (All). Any other value shows the error message "Status must be A,
I or Blank." on the screen (message line, red, protected) and the listing is not
reloaded until the value is corrected. The default at entry is 'A' (Active).

Source: SRM509.rpg lines 50-51 (MOVEL 'A' XRHSTS default), 62-69 (validation: IFNE *BLANK ANDNE 'A' ANDNE 'I' -> ERROR = ERR,1, indicator 21, GOTO START); ERR table line 282 (message 01 text); DSPF line 68 (XRHSTS) and line 92 (ERROR at row 22).

### BR-004: Organisation Charges Are Never Listed

**Rule:** Charge records whose student indicator is blank are "organisation" charges and
are skipped during page loads -- they never appear in the listing.

Source: SRM509.rpg lines 191-194 (inside LDSFLE: "If Organisation charge (SRHSTU = 0), skip rec"; SRHSTU IFEQ *BLANK GOTO READER).

### BR-005: Status Filtering Uses the Charge's Booking Period Against Today

**Rule:** When a status is chosen, each charge's detail (booking) rows are examined and
the header is listed only when at least one detail row matches the status definition:

- **Active (A):** the charge is listed only if it has a detail row whose booking period
  covers today -- start date on or before today and end date on or after today. A blank
  end date is treated as "no end" (open-ended).
- **Inactive (I):** the charge is listed only if it has a detail row whose booking
  period does NOT cover today (start date after today, or end date before today).
- **Blank (All):** the charge is listed unconditionally, without examining its details.

The "covers today" test uses the system date in year-month-day format, obtained by
converting the DATE10 date.

Source: SRM509.rpg lines 43-48 (WSYSD built from DATE10 + DAT507 DMY to YMD), lines 203-233 (LDSFLE: blank -> found; 'A' -> detail loop requires a period covering WSYSD; 'I' -> detail loop requires a period NOT covering WSYSD), lines 213-215 (zero end date rewritten as 99999999 before comparison).

### BR-006: Each Listed Row Resolves Department and Instrument Model Descriptions

**Rule:** Each row displays the instrument department short name, looked up from the
instrument department table using the header's instrument department code (plus zeroed
qualifier fields); if the lookup fails, the department field is left blank. The
instrument model code is translated to its description through the shared table lookup
utility (table 'STIMOD'); if the code is not found in the table, the description is
left blank.

Source: SRM509.rpg lines 253-254 (KEYDPT CHAIN INVDPT, DPTSHT to WTIDPT when found), lines 257-268 (TBLNAM 'STIMOD', TBLVAL = STIMOD, CALL TBLF04; TBLDSC to WTIMOT, blanked when TBLYN is not 'Y').

### BR-007: Selecting 'X' Returns the Charge Number to the Caller and Ends

**Rule:** Marking a row 'X' and pressing Enter places that row's charge number in the
second entry parameter and ends the program -- the calling program receives the selected
charge number. When opened from the menu, the returned value is not used by the
controller (the screen simply closes).

Source: SRM509.rpg lines 29-30 (entry PARM INNUMA, XNNUMB), 101-105 (SEL IFEQ 'X' -> Z-ADD WRHNUM XNNUMB, GOTO END); SRM509CL.clp line 35 (no use of the returned value).

### BR-008: Marking 'I' Opens the Charge Detail Screen

**Rule:** Marking a row 'I' ("Enquiry Details") and pressing Enter opens the companion
detail program SRM510 for that charge, in enquiry mode. The detail program is called
only when the charge's student indicator is not blank. After the detail screen returns,
the selection mark is cleared, the charge number parameter is reset to zero, and the
mode flag is blanked, and the listing continues.

For charges with a blank student indicator the detail call is not made (the older
alternative call to another program is commented out of the source), so 'I' has no
visible effect for such rows in the current code.

Source: SRM509.rpg lines 106-134 (SEL IFEQ 'I' -> clear mark, UPDATE row, INNUMB = WRHNUM, INNUMC = 0, INCDEF = 'I'; WRHSTU IFNE *BLANK -> CALL 'SRM510' PARM(...); reset INNUMB/INCDEF; ELSE branch contains only the commented-out 'RM530' call).

### BR-009: Detail Screen Lists the Charge's Booking Rows With Status and Date Filters

**Rule:** The detail screen (SRM510) lists the booking detail rows for the selected
charge number: store number, hour indicator, start date, end date, and hourly booking
rate, plus the header's minimum booking hours. It offers the same A / I / blank status
choice (default 'A'). Rows are included according to their end date relative to today:
for Active, rows whose end date is zero (open-ended, always shown) or on/after today;
for Inactive, only rows with a non-zero end date in the past (a row is skipped when its
end date is zero or on/after today); for blank, rows are listed unconditionally. Dates
are shown in day/month/year format.

Source: SRM510.rpg lines 64-71 (mode flag 60; XRHSTS default 'A'), lines 162-182 (READ SGMSRD; 'A' skip when end date non-zero and before today; 'I' skip when end date zero or on/after today), lines 192-202 (DAT507 YMD to DMY for display dates).

### BR-010: The Detail Screen Can Return a Selected Detail Row to Its Caller

**Rule:** In maintenance mode (mode flag 'M', used by calling maintenance programs), the
Sel column on the detail screen is active: marking a detail row and pressing Enter
returns, to the caller, the row's charge number, store number, hour indicator, and start
date. In enquiry mode (mode flag 'I', the path from SRM509), the Sel column is
protected and no row can be selected.

Source: SRM510.rpg lines 30-32 (OUTCDD/OUTNME/INCDEF parameters), 63-68 (flag 60 set when mode is 'I'), 107-113 (SEL 'X' -> INNUMB = XRHNUM, INNUMC = XTDSTR, OUTCDD = SRDHRI, OUTNME = SRDSDT, GOTO END), lines 114-117 (any other mark is cleared), SRM510FM.dspf lines 16-20 (SEL CHECK/DSPATR on indicator 60) and line 79 (charge number field protected in enquiry mode).

### BR-011: Paging Is Forward-Only and Bounded

**Rule:** Both screens page forward with the Roll-Up key only (no roll-down). The
header listing loads remaining charge rows as they are read (the original page-size
loop is commented out of the source); the detail listing loads up to 12 rows per page
load and stops at end of the charge's rows.

Source: SRM509.rpg line 33 and lines 183/271-274 (old "DO SCRNSZ" page loop commented out; *IN55 read-until-end-of-file loop), DSPF lines 31-34 (SFLSIZ(13)/SFLPAG(12), ROLLUP(03) only); SRM510.rpg lines 40-41 (SCRNSZ = 12), 210 (SCRCTR CABLT SCRNSZ -> stop page), SRM510FM.dspf lines 43-46.

### BR-012: Cmd01 Exits Each Screen

**Rule:** Cmd01 (End) on either screen ends that program and returns to the caller
(the detail screen returns to the header listing; the header listing returns to the
menu/caller with no selection unless 'X' was used).

Source: SRM509.rpg line 60 (KA GOTO END); SRM510.rpg line 84 (KA GOTO END); DSPF CF01 on both files.

### BR-013: The Module Is Read-Only

**Rule:** The module performs no insert, update, or delete of charge data. The only
write to a screen row is clearing a user's selection mark after it has been acted on.

Source: SRM509.rpg (no UPDATE/DELETE/INSERT file operations on SGMSRH/SGMSRD; only UPDAT SCRN2 at lines 108 and 116); SRM510.rpg (same pattern, lines 115-116).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option] --> B[SRM509CL: RTVUSRPRF + SGM580 SCH check, program SRM509]
    B -- cancel code not OK --> C[End, screen never opens]
    B -- OK --> D[Call SRM509 with school number and zero charge number]
    D --> E[Status defaults to A; position at starting charge number; load listing]
    E --> F[Charge listing screen]
    F --> G{User action}
    G -- invalid status + Enter --> H[Show error: Status must be A, I or Blank] --> F
    G -- change start number or status + Enter --> I[Reposition and reload listing] --> F
    G -- Roll-Up --> J[Load more charge rows] --> F
    G -- mark X + Enter --> K[Return charge number to caller, end]
    G -- mark I + Enter --> L{Student indicator not blank}
    L -- no --> F
    L -- yes --> M[Open SRM510 detail screen for that charge, enquiry mode]
    M --> N[Detail rows: store, hour ind, start/end dates, hourly rate; A/I/blank filter]
    N --> O{User action on detail screen}
    O -- Cmd01 --> F
    O -- change status + Enter --> P[Reload detail rows] --> N
    O -- Roll-Up --> Q[Load next page of detail rows] --> N
    G -- Cmd01 --> R[End enquiry]
```

Narrative:

1. The menu calls SRM509CL, which runs the SGM580 school-user check for program
   'SRM509'; only an 'OK' cancel code proceeds.
2. SRM509 opens positioned at the starting charge number (zero from the menu), with the
   status filter defaulting to Active; rows are loaded skipping organisation charges
   and applying the status/period filter.
3. The user browses, changes the start number or status, pages forward, selects a charge
   ('X'), or drills into details ('I').
4. The detail screen (SRM510) lists the charge's booking rows filtered by its own
   status choice; Cmd01 returns to the header listing.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SRM509 SCRN1 | Status field (Sel All/Active/Inactive rec) | Value must be 'A', 'I', or blank | Error line at row 22 (red, protected) shows "Status must be A, I or Blank."; the screen is redisplayed without reloading |
| V-002 | SRM510 SCRN1 | Status field (Sel All/Active/Inactive rec) | Same field; invalid values are not re-validated in SRM510's code (no validation block found) | No explicit message; the row filter compares against the given value (an unexpected value matches no filter branch, so all rows are listed: the 'A'/'I' branches are skipped) |

Source: SRM509.rpg lines 62-69 and ERR table line 282; SRM510.rpg (no equivalent validation block present in source).

---

## 7. Data Entities

### Booking Charge Header (SGMSRH)

**Purpose:** One record per studio booking charge: charge number, student indicator,
group/individual indicator, purpose, instrument department code, instrument model code,
description, minimum booking hours, charge status, and audit fields. The physical
definition is staged (SGMSRH.pf). Read-only in this module.

### Booking Charge Detail (SGMSRD)

**Purpose:** Booking rows under a charge: charge number, store number, hours indicator,
start date, end date, booking rate, and audit fields. The physical definition is staged
(SGMSRD.pf); a staged logical (SGMSRDL1.lf) orders rows by store number, start date
(descending), charge number. Read-only in this module.

### Instrument Department (INVDPT)

**Purpose:** Lookup of instrument department short names by department code. Read-only
(chain). File definition not staged: full layout is Unable to determine from source
code; the department short-name field (DPTSHT) is provable from usage.

### System Control (MENUCTL)

**Purpose:** Screen header (centred system name) and footer (screen title). Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SRM509CL | Controller; SGM580 authority gate; launches SRM509 | This module (staged) |
| SGM580 | School user authority check (type 'SCH', min level 1, PRGNM 'SRM509') | Available (CTLSRC) |
| SRM509 | Main charge listing program | This module (staged) |
| SRM510 | Charge detail enquiry (companion; also callable by maintenance programs in 'M' mode) | This module (staged) |
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Date format conversions (screen date to YMD; row dates YMD to DMY) | Available (CTLSRC) |
| TBLF04 | Lookup-table description resolution (table 'STIMOD' instrument model) | Available (MMSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMSRH | Read (SETLL + READ + CHAIN) | Charge headers; definition staged |
| SGMSRD | Read (SETLL + READE; chain in SRM510) | Booking detail rows; definition staged |
| INVDPT | Read (CHAIN) | Department short name; definition not staged |
| MENUCTL | Read (CHAIN) | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 school-user authority check in SRM509CL: user type 'SCH', minimum level 1, program name 'SRM509', user's school number; non-'OK' cancel code aborts before the screen |
| Access level | Minimum level 1 enforced by SGM580; per-school scoping: the school number set by SGM580 is passed as the first parameter (no further per-school filtering of charge rows is coded in the listing) |
| Write authority | None -- the module is read-only |
| Delete | No delete function |
| Companion program | SRM510 has no CLP of its own and no authority check; it is reached only from SRM509 (enquiry mode) or from maintenance programs (mode 'M') |

---

## 10. Error Messages

| ID | Screen | Text | Trigger |
|---|---|---|---|
| 01 | SRM509 SCRN3 row 22 (ERROR field, red, protected) | Status must be A, I or Blank. | Status field holds a value other than A, I, or blank when Enter is pressed |

No other messages are defined or sent by the staged source. SRM510 defines no message
table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| 'I' drill-down limited to studio (student) charges | Charges with a blank student indicator cannot be drilled into (the alternative program call is commented out); 'I' has no effect for them. | BR-008 |
| Status semantics differ between the two screens | On the header screen, 'A'/'I' means "has at least one detail row whose period covers / does not cover today"; on the detail screen the test is applied per row (end date vs today). A charge may appear Active while showing zero rows in some edge cases: behaviour is exactly as coded and may surprise users. | BR-005, BR-009 |
| No page-size bound on the header listing | The original page-size loop is commented out; the header listing reads until end of file on the first load (subfile holds the last rows written). On a large table the first screen fill is unbounded. | BR-011 |
| INVDPT definition not staged | The instrument department lookup layout cannot be fully confirmed; only the short-name field used is provable. | BR-006 |
| School parameter passed but not used in row filtering | The school number from the authority check is passed as the first parameter, but the listing does not filter charge rows by school; all non-organisation charges are visible to any authorised school user. | BR-002 |
| Detail selection only in maintenance mode | From the enquiry path, detail rows cannot be selected; selection ('X') only works for callers using mode 'M'. | BR-010 |

---

## 12. Considerations for Modernisation

1. **Reinstate a page-size bound** on the header listing (or implement true paging) so
   the first screen load is bounded.
2. **Unify the status semantics** between the header and detail screens, or document
   them explicitly for users.
3. **Decide the 'I' behaviour for non-studio charges** -- currently it does nothing; the
   old alternative call (RM530) is commented out.
4. **Recover the INVDPT file definition** from the live system before migration.
5. **Replace shared utilities** (DATE10, DAT507, TBLF04) with native date handling and
   configuration-table lookups.
6. **Consider per-school scoping** of visible charges if the business intends the
   school parameter to restrict data.

---

*End of SRM509 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local reads of 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509FM.dspf and SRM510FM.dspf*
*Business rules traced to local staged source: SRM509CL.clp, SRM509.rpg, SRM510.rpg, SRM509FM.dspf, SRM510FM.dspf, SGMSRH.pf, SGMSRD.pf, SGMSRDL1.lf*
*Document standard: Business View v2 | December 2026*

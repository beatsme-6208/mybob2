# SRM509 -- Studio Charges Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A / 12.5 |

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Studio Charges Enquiry module (S567) lets school administration users search the
studio booking charge table ("Search For Studio Charge Number"). The listing shows one
row per charge number (student/group-purpose indicators, instrument department,
instrument model, minimum booking hours, description, status). The user can filter by
status (Active / Inactive / All, where the choice is evaluated against each charge's
booking date ranges), select a charge number (returned to a calling program), or drill
into the charge's booking detail rows in the companion screen SRM510 ("Search For Charge
Number Information"), which lists per-store booking rates, store numbers, hour
indicators, and start/end dates.

The controller (SRM509CL) performs a standard school-user authority check (SGM580,
user type 'SCH', minimum level 1, program name 'SRM509') before opening the screen. The
module is read-only.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SRM509CL.clp | CL source (controller) | 37 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509CL.clp |
| SRM509.rpg | OPM RPG (main listing) | 282 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509.rpg |
| SRM509FM.dspf | Display file DDS | 92 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509FM.dspf |
| SRM510.rpg | OPM RPG (companion detail enquiry) | 230 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM510.rpg |
| SRM510FM.dspf | Display file DDS | 111 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM510FM.dspf |
| SGMSRH.pf | Physical file DDS (charge header) | 19 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SGMSRH.pf |
| SGMSRD.pf | Physical file DDS (charge detail) | 18 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SGMSRD.pf |
| SGMSRDL1.lf | Logical file DDS (detail) | 4 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SGMSRDL1.lf |

### 1.2 Scope

In scope: the charge listing, the status filter, selection ('X'), detail drill-down
('I' to SRM510), SRM510's listing and its selection return in maintenance mode, the
SGM580 authority gate, and the reference reads (MENUCTL, INVDPT, TBLF04, DATE10,
DAT507). Out of scope: the maintenance programs that write the charge tables; the
commented-out RM530 alternative drill-down (no source staged); the calling programs
that use the returned charge number or detail row values.

---

## 2. Program Overview

### 2.1 SRM509CL (CL controller)

Header: "CLP to Studio Booking Charge Table", written 24 Feb 2011 by TeeCH. Retrieves
the calling user profile (RTVUSRPRF), calls SGM580 with PARM('SCH', user, min level 1,
school number, user level, PRGNM 'SRM509', cancel code, structure number, spell level);
if the cancel code is not 'OK' the program ends. Otherwise it calls SRM509 with the
school number and a zero (uninitialised-to-zero default) charge number.

### 2.2 SRM509 (OPM RPG main listing)

Header: "Studio Booking Charge Rate Search", created by Janice Tay 30/10/2000, notes
"Studio Booking Charge Header/Details"; modified 11/04/24 TAYLH "Load Studio charge
table by fee status" (the current fee-status loading logic, date conversion, 'I'
drill-down via SRM510, and row fields marked 11044 in the source).

- File control: SRM509FM (display, KINFDS/INFDS keyboard subfile), MENUCTL (UC),
  SGMSRH (keyed), SGMSRD (keyed), INVDPT (keyed); ERR message array (1 x 60).
- Entry: PLIST with two parameters -- school number (5) and charge number (6,0).
- Main loop (START tag): display footer overlay (SCRN3), EXFMT SCRN1, clear error line;
  branch on Cmd01 (end), status validation, field change (reload), Roll-Up (load more),
  then selection scan for 'X' (return charge number) and 'I' (open SRM510 detail).
- Subroutines: NEWOPT (position and first load), LDSFLE (load charge rows with status
  and period filtering, department/model description resolution).

### 2.3 SRM509FM (display file)

Three record formats: SCRN1 (subfile control: SFLSIZ(13)/SFLPAG(12), CF01, ROLLUP(03),
CHANGE(02), SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51, "Start at Charge Number" input
with the starting-charge description, status choice with hint), SCRN2 (subfile rows:
Sel, charge number, indicators, department, model description, description, min hours,
status), SCRN3 (overlay: footer, 'Cmd 01 = End', 'I-Enquiry Details', 'X - Select
Code', 'Roll Keys to Page', and the 60-character ERROR line at row 22). MSGLOC(24).

### 2.4 SRM510 (companion detail enquiry)

Header: "Search For Studio Booking Charge Details", created by Janice Tay 30/10/2000;
history: 22/02/01 TAYLH; 05/11/07 "Add status to allow user select rec by sts; set
screen to 1st line"; 27/11/07 "setll to wrhnum before load file"; 15/01/08 "check inq
or mtd, if mtd allow to chg chrg no.; chg page size to 12".

- Entry: six parameters -- user/school number (5), charge number (6,0), school number
  (3), hour indicator (1, output), start date (8, output), mode (1: I-Enq / M-Mtd).
- Lists SGMSRD rows for the selected charge (SETLL at the charge number), filtered by
  its own A/I/blank status choice against the row end date; up to 12 rows per page;
  in maintenance mode ('M') the Sel column is active and an 'X' mark returns the row's
  charge number, store number, hour indicator, and start date to the caller.
- Subroutines: NEWOPT, LDSFLE, INITDT (zero the working row fields).

### 2.5 SRM510FM (display file)

SCRN1 (subfile control: SFLSIZ(13)/SFLPAG(12), CF01, ROLLUP(03), CHANGE(02); "Start at
Charge Number" protected in enquiry mode; header description; status choice with hint),
SCRN2 (subfile rows: Sel, charge number, indicators, department, model, min hours,
school number, hour indicator, start/end dates, hourly rate), SCRN3 (overlay: footer,
'Cmd 01 = End', 'X - Select rec' (hidden in enquiry mode), 'Roll Keys to Page').
MSGLOC(24).

### 2.6 SGMSRH.pf / SGMSRD.pf / SGMSRDL1.lf (file definitions)

SGMSRH: unique physical file "Booking Charge Header", record RSGMSRH, key SRHNUM.
SGMSRD: unique physical file "Booking Charge Detail", record RSGMSRD, key SRHNUM +
STDSTR + SRDHRI + SRDSDT. SGMSRDL1: logical over SGMSRD, key STDSTR, SRDSDT (descending),
SRHNUM. Full field tables in Section 9A.

---

## 3. Functional Specification

### 3.1 Controller and authority

1. SRM509CL retrieves the user id and calls SGM580 ('SCH' user type, minimum level 1,
   program name 'SRM509'). A non-'OK' cancel code ends the program before any screen.
2. On success, SRM509 is called with the user's school number and a zero charge number.

### 3.2 Startup (SRM509)

1. The MENUCTL header is read and closed.
2. The screen date is obtained from DATE10; the YMD form is built via DAT507 for the
   period comparisons.
3. The status filter defaults to 'A' (Active).
4. The file is positioned at the starting charge number (zero = first record) and the
   first listing load runs.

### 3.3 Header listing and filters

- Rows are read from SGMSRH starting at the positioning point.
- Organisation charges (blank student indicator) are skipped.
- Status filtering: blank -> include unconditionally; 'A' -> include only if at least
  one detail row's booking period covers today; 'I' -> include only if at least one
  detail row's period does not cover today (a zero end date is treated as 99999999 for
  the comparison).
- Each listed row resolves the instrument department short name (INVDPT chain, blank on
  failure) and the instrument model description (TBLF04 table 'STIMOD', blank on
  failure).

### 3.4 Selection ('X') and detail drill-down ('I')

- 'X': the row's charge number is placed in the second entry parameter and the program
  ends (the calling program receives the charge number; the menu controller does not
  use the returned value).
- 'I': the mark is cleared, and if the charge's student indicator is not blank, SRM510
  is called in enquiry mode for that charge (school parameter zero). For a blank
  student indicator nothing happens in the current code (the older alternative call is
  commented out). After SRM510 returns, the working charge number is reset to zero and
  the mode flag blanked, and the listing continues.

### 3.5 Detail screen (SRM510)

1. Positioned at the selected charge number; the header description is resolved once.
2. Detail rows are listed (store number, hour indicator, start date, end date, booking
   rate) with the header's minimum booking hours; the status choice (default 'A')
   filters rows by end date vs today: 'A' keeps rows with zero or on/after-today end
   dates; 'I' keeps only rows with a non-zero past end date; blank keeps all.
3. Dates display in day/month/year (DAT507 YMD to DMY).
4. Pages of up to 12 rows (Roll-Up, forward only).
5. In maintenance mode ('M') an 'X' mark returns charge number, store number, hour
   indicator, and start date to the caller; in enquiry mode ('I') the Sel column is
   protected. Cmd01 returns to the caller (the charge listing).

### 3.6 Exit

Cmd01 ends SRM509 (returns to the menu/caller) and SRM510 (returns to the listing).

---

## 4. Logical Application Structure

| Layer | Component | Role |
|---|---|---|
| Entry | SRM509CL | Menu entry; SGM580 authority gate; passes school + zero charge |
| Presentation | SRM509FM (SCRN1/SCRN2/SCRN3) | Charge listing: start number, status choice, subfile, error line |
| Presentation | SRM510FM (SCRN1/SCRN2/SCRN3) | Detail listing: charge number, status choice, subfile |
| Control | SRM509 main loop (START tag) | Dispatch: end / validate / reload / page / select / drill-down |
| Control | SRM510 main loop (SCR1 tag) | Dispatch: end / reload / page / select |
| Processing | SRM509 NEWOPT, LDSFLE | Position and load header rows with status/period filter and name resolution |
| Processing | SRM510 NEWOPT, LDSFLE, INITDT | Position and load detail rows with row-level status filter |
| Data | SGMSRH, SGMSRD, INVDPT, MENUCTL | Charge header, charge detail, instrument department, system control |
| Utilities | DATE10, DAT507, TBLF04, SGM580 | Date with century, date conversions, lookup-table description, authority check |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SRM509CL, which runs the SGM580 school-user check for program
   'SRM509'; only an 'OK' cancel code proceeds to SRM509 with the user's school number
   and a zero starting charge number.
2. SRM509 reads the system header, obtains today's date, defaults the status filter to
   Active, positions at the starting charge number, and loads charge rows (skipping
   organisation charges; applying the status/period filter; resolving department and
   instrument model descriptions).
3. The screen waits. An invalid status value shows the error line. A field change
   re-positions and reloads. Roll-Up loads more rows. 'X' returns the charge number and
   ends. 'I' opens SRM510 for the row (studio charges only).
4. SRM510 lists the charge's booking rows filtered by its own status choice (up to 12
   per page). In maintenance mode a selected row is returned to the caller; Cmd01
   returns to the charge listing.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| # | Decision | Condition | True Action | False Action | Source |
|---|---|---|---|---|---|
| D-01 | Authority check passed | SGM580 cancel code = 'OK' | Call SRM509 | End controller | SRM509CL.clp line 29 |
| D-02 | Status value valid | XRHSTS is blank, 'A', or 'I' | Continue (reload on change) | Show error message 01; redisplay | SRM509.rpg lines 62-69 |
| D-03 | Cmd01 pressed | KA indicator on (both programs) | Return to caller | Continue | SRM509.rpg line 60; SRM510.rpg line 84 |
| D-04 | Field change | Indicator 02 on (both) | EXSR NEWOPT; redisplays | Continue | SRM509.rpg lines 76-79; SRM510.rpg lines 87-90 |
| D-05 | Roll-Up key | Indicator 03 on (both) | EXSR LDSFLE; redisplays | Continue | SRM509.rpg lines 84-87; SRM510.rpg lines 93-96 |
| D-06 | Subfile has rows | Indicator 51 on (both) | Scan rows for marks | Redisplay (no detail records) | SRM509.rpg line 92; SRM510.rpg line 99 |
| D-07 | Row marked X | SEL = 'X' | SRM509: return charge number, end; SRM510: return row values, end | Continue | SRM509.rpg lines 101-105; SRM510.rpg lines 107-113 |
| D-08 | Row marked I (SRM509 only) | SEL = 'I' | Open SRM510 if student indicator not blank; else nothing | Continue | SRM509.rpg lines 106-134 |
| D-09 | Organisation charge | Header student indicator blank | Skip record | Continue filtering | SRM509.rpg lines 192-194 |
| D-10 | Status matches header (SRM509) | Status not blank and differs from header status | Skip record | Continue | SRM509.rpg lines 196-199 |
| D-11 | Active/Inactive period test (SRM509) | Per status branch on detail rows | Include header when at least one detail row matches | Skip header | SRM509.rpg lines 203-233 |
| D-12 | Row period test (SRM510) | 'A': end date non-zero and before today -> skip; 'I': end date zero or on/after today -> skip | Row listed | Row skipped | SRM510.rpg lines 168-182 |
| D-13 | Read restriction (SRM510) | Maintenance mode flag off | READE restricted to the selected charge | READ unpositioned (sequential) | SRM510.rpg lines 164-165 |

---

## 7. State Transitions

Both programs are read-only; there are no persisted state changes. In-memory states:

| State (SRM509) | Entered By | Left By |
|---|---|---|
| Initialisation / first load | Program start (post authority check) | Listing displayed |
| Listing displayed | NEWOPT or LDSFLE complete | User action (end / error / change / page / X / I) |
| Detail screen open | 'I' selection with non-blank student indicator | SRM510 returns (Cmd01 or selection) |
| Returning to caller | Cmd01 or 'X' selection | -- |

| State (SRM510) | Entered By | Left By |
|---|---|---|
| Initialisation / first load | Call from SRM509 or a maintenance program | Detail listing displayed |
| Detail listing displayed | NEWOPT or LDSFLE complete | User action (Cmd01 / change / page / X in M mode) |
| Returning row to caller | 'X' selection (maintenance mode) | -- |

---

## 8. Business Rules

(Full content from SRM509-Business-Rules-Wiki.md section 4.)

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

## 9. User Stories

(Full content from SRM509-User-Stories.md.)

### US-001 | Open the Studio Charge Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Studio Charges Enquiry from the menu,
**so that** I can look up studio booking charges and their rates.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller retrieves my user profile
  and calls the shared authority check with user type 'SCH', minimum level 1, and
  program name 'SRM509'.
- Given the authority check does not return 'OK', then the program ends and the screen
  does not open.
- Given the authority check returns 'OK', then the charge listing opens at the first
  charge number with the status filter defaulting to Active.

**Business Rules Covered:** BR-001, BR-002, BR-003

### US-002 | Browse Studio Booking Charges From a Starting Charge Number

**As a** school administration user,
**I want to** list studio booking charges starting from a charge number,
**so that** I can review the charges available for studio booking.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing starts at the first charge number (the
  controller passes zero) and shows: charge number, student indicator, group/individual
  indicator, purpose, instrument department short name, instrument model description,
  minimum booking hours, description, and charge status.
- Given I enter a starting charge number and press Enter, then the listing re-positions
  at that number and reloads from there.
- Given a charge has a blank student indicator (an organisation charge), then it is
  never listed.
- Given a charge's department or instrument model cannot be resolved, then the
  corresponding description fields are left blank (no error).

**Business Rules Covered:** BR-002, BR-004, BR-006

### US-003 | Filter the Listing by Charge Status

**As a** school administration user,
**I want to** see only Active, only Inactive, or All charge records,
**so that** I find charges that are currently usable (or have expired).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the status field blank, then all (non-organisation) charges are listed
  without checking their booking periods.
- Given I enter 'A', then a charge is listed only if at least one of its booking detail
  rows covers today (start date on or before today, end date on or after today or
  open-ended).
- Given I enter 'I', then a charge is listed only if at least one of its booking detail
  rows does NOT cover today.
- Given I enter any other value and press Enter, then the message "Status must be A, I
  or Blank." appears in red at row 22 and the listing is not reloaded.

**Business Rules Covered:** BR-003, BR-005

### US-004 | Select a Charge Number for a Calling Program

**As a** school administration user working inside another studio program,
**I want to** pick a charge number from this listing,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High (for this module); the calling
programs are out of scope

#### Acceptance Criteria

- Given I key 'X' in the Sel column of a charge row and press Enter, then that charge
  number is returned to the caller and the module ends.
- Given I mark more than one row, then only the first (top-most) marked row's charge
  number is returned.
- Given the module was opened from the menu, then the returned value is not used by the
  menu controller (the screen simply closes).

**Business Rules Covered:** BR-007

### US-005 | Drill Into a Charge's Booking Detail Rows

**As a** school administration user,
**I want to** open the detail screen for a charge,
**so that** I can see which stores book the charge, at what hourly rate, and for which
date ranges.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key 'I' in the Sel column of a charge row whose student indicator is not
  blank and press Enter, then the detail screen ("Search For Charge Number Information")
  opens for that charge, listing the store number, hour indicator, start date, end
  date, and hourly booking rate for each booking row, plus the minimum booking hours
  from the charge header.
- Given I key 'I' on a charge whose student indicator is blank, then no detail screen
  opens (the current code has no drill-down path for such charges).
- Given the detail screen opens, then its status field defaults to 'A'; 'A' lists rows
  whose end date is open-ended or on/after today, 'I' lists only rows with a past end
  date, and blank lists all rows.
- Given I change the status field on the detail screen and press Enter, then the detail
  rows reload with the new filter.
- Given I press Cmd01 on the detail screen, then I return to the charge listing with my
  earlier scroll position restored (the mark I used is cleared).

**Business Rules Covered:** BR-008, BR-009, BR-012

### US-006 | Page Through the Listings

**As a** school administration user,
**I want to** page forward through the charge listing and the detail listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key on the charge listing, then further charge rows are
  loaded from the current position.
- Given I press the Roll-Up key on the detail screen, then the next page (up to 12
  rows) of booking detail rows is loaded.
- Given I want to page backward, then no roll-down key exists on either screen (I must
  reload from a starting number).

**Business Rules Covered:** BR-011

### US-007 | Exit the Enquiry

**As a** school administration user,
**I want to** close the enquiry (or the detail screen) at any time,
**so that** I can return to the menu or to the charge listing.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 on the charge listing, then the enquiry ends and control returns
  to the menu (no charge number is returned to the controller).
- Given I press Cmd01 on the detail screen, then the detail screen closes and the charge
  listing is redisplayed.

**Business Rules Covered:** BR-012

---

## 9A. Embedded ERD (Business View)

(Full content from SRM509-ERD.md. Physical field lists come from the staged file
definitions SGMSRH.pf, SGMSRD.pf, SGMSRDL1.lf.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Booking Charge Header | SGMSRH | SCSRC | Charge number (unique) | Central -- listed from the starting charge number; source of the returned charge number on selection |
| Booking Charge Detail | SGMSRD | SCSRC | Charge number + store + hours indicator + start date (unique); logical SGMSRDL1: store, start date descending, charge number | Drilled into on 'I'; used for the status/period filter of the header listing |
| Instrument Department | INVDPT | SCSRC | Instrument department code (+ qualifier fields; definition not staged) | Department short name per header row |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BOOKING_CHARGE_HEADER {
        numeric ChargeNumber PK
        string StudentIndicator
        string GroupIndividualIndicator
        string Purpose
        numeric InstrumentDeptCode FK
        string InstrumentModelCode
        string Description
        numeric MinBookingHours
        string ChargeStatus
    }
    BOOKING_CHARGE_DETAIL {
        numeric ChargeNumber FK
        numeric StoreNumber
        string HoursIndicator
        numeric StartDate
        numeric EndDate
        numeric BookingRate
    }
    INSTRUMENT_DEPARTMENT {
        numeric DepartmentCode PK
        string DepartmentShortName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    BOOKING_CHARGE_HEADER ||--o{ BOOKING_CHARGE_DETAIL : "has booking rows for"
    BOOKING_CHARGE_HEADER }o--|| INSTRUMENT_DEPARTMENT : "billed under instrument dept"
    SYSTEM_CONTROL ||--o{ BOOKING_CHARGE_HEADER : "screen header for"
```

### 9A.3 Booking Charge Header (SGMSRH)

**Purpose:** One record per studio booking charge. Staged definition: unique file,
record RSGMSRH "Booking Charge Header", keyed on SRHNUM. Read-only in this module
(SETLL + READ for the listing; CHAIN for the starting-charge description and in SRM510
for the header description).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Charge Number | SRHNUM | Numeric 6,0 | PK (K SRHNUM) | Returned to the caller on 'X' selection; SETLL key |
| Student Indicator | SRHSTU | Character 1 | -- | Blank = organisation charge (skipped in listing); non-blank = studio (student) charge with drill-down |
| Group/Individual Indicator | SRHGRP | Character 1 | -- | Displayed in the Grp/Ind column |
| Purpose | SRHUSG | Character 1 | -- | Displayed in the Usage column |
| Instrument Department Code | STIDPT | Numeric 3,0 | -- | Used (with zeroed qualifiers) to chain the Instrument Department table |
| Instrument Model Code | STIMOD | Character 3 | -- | Translated to a description via the shared table lookup (table 'STIMOD') |
| Description | SRHDSC | Character 40 | -- | Charge description; also shown for the starting charge on SCRN1 |
| Min Booking Hours | SRHHRS | Numeric 5,2 | -- | Minimum booking hours; shown on header rows and the detail screen |
| Charge Status | SRHSTS | Character 1 | -- | A / I (compared against the user's status filter) |
| GL Interface Number | SGLNUM | Numeric 6,0 | -- | Not used by this module |
| Created Date | SRHCDT | Numeric 8,0 | -- | Audit; not used by this module |
| Created Time | SRHCTI | Numeric 6,0 | -- | Audit; not used |
| Created By | SRHCID | Numeric 5,0 | -- | Audit; not used |
| Updated Date | SRHUDT | Numeric 8,0 | -- | Audit; not used |
| Updated Time | SRHUTI | Numeric 6,0 | -- | Audit; not used |
| Updated By | SRHUID | Numeric 5,0 | -- | Audit; not used |

### 9A.4 Booking Charge Detail (SGMSRD)

**Purpose:** Booking rows under a charge: the store, the booking date range, the hours
indicator, and the hourly rate. Staged definition: unique file, record RSGMSRD
"Booking Charge Detail", keyed on SRHNUM + STDSTR + SRDHRI + SRDSDT.

Staged logical SGMSRDL1 (record RSGMSRD, PFILE SGMSRD): key store number, start date
(descending), charge number.

Read-only in this module: SRM509 uses SETLL/READE by charge number for the status
filter; SRM510 uses SETLL/READE by charge number for the detail listing.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Charge Number | SRHNUM | Numeric 6,0 | PK part 1 (K) | Links the row to its charge header |
| Store Number | STDSTR | Numeric 3,0 | PK part 2 (K); LF key 1 | Store where the booking applies; returned to maintenance callers on selection |
| Hours Indicator | SRDHRI | Character 1 | PK part 3 (K) | Shown per row; returned to maintenance callers on selection |
| Start Date | SRDSDT | Numeric 8,0 | PK part 4 (K); LF key 2 (descending) | YYYYMMDD; booking period start; returned to maintenance callers on selection |
| End Date | SRDEDT | Numeric 8,0 | -- | YYYYMMDD; zero = open-ended; drives the Active/Inactive filtering |
| Booking Rate | SRDRAT | Numeric 7,2 | -- | Hourly booking rate shown on the detail screen |
| Created Date | SRDCDT | Numeric 8,0 | -- | Audit; not used by this module |
| Created Time | SRDCTI | Numeric 6,0 | -- | Audit; not used |
| Created By | SRDCID | Numeric 5,0 | -- | Audit; not used |
| Updated Date | SRDUDT | Numeric 8,0 | -- | Audit; not used |
| Updated Time | SRDUTI | Numeric 6,0 | -- | Audit; not used |
| Updated By | SRDUID | Numeric 5,0 | -- | Audit; not used |

### 9A.5 Instrument Department (INVDPT)

**Purpose:** Lookup of instrument department short names. Read-only (CHAIN) in this
module, keyed by the header's instrument department code plus three zeroed qualifier
fields (store/class qualifiers per the call-site key list).

> **Gap:** the INVDPT file source is not staged. Only the fields provable from SRM509.RPG
> usage are listed below; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Department Short Name | DPTSHT | Character 8 | Displayed in the Dept column of the header listing |
| Instrument Department Code | STIDPT (chain key) | Numeric 3,0 | Chain key (with three zeroed qualifier fields) |

### 9A.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screens. Accessed as a single control record (chain on key 1) by both SRM509 and SRM510.
Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

### 9A.7 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Booking Charge Detail | Booking Charge Header | SGMSRD -> SGMSRH | Many-to-one, read-only | Confirmed (unique key on SRHNUM in the detail file) | Each booking row belongs to one charge. The header listing walks SGMSRH and examines the matching SGMSRD rows (SETLL/READE by charge number) to apply the status filter. |
| R-002 | Booking Charge Header | Instrument Department | SGMSRH -> INVDPT | Many-to-one, read-only, best effort | Confirmed (usage); file layout unconfirmed | The department short name is resolved per header row; a failed chain leaves the field blank. |
| R-003 | Booking Charge Header | System Control | SGMSRH -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once per program start. |

### 9A.8 Key Design Notes

| Note | Detail |
|---|---|
| Header/detail one-to-many | SGMSRH (unique by charge number) to SGMSRD (unique by charge number + store + hours indicator + start date). The staged logical SGMSRDL1 orders details by store, start date descending, charge number -- used by other programs; this module reads by the physical key. |
| Organisation vs studio charges | A blank student indicator on the header marks an organisation charge; such rows are excluded from the listing and have no drill-down. |
| Period-based status filtering | Active/Inactive is derived at runtime from the detail rows' start/end dates against the system date; zero end date = open-ended (treated as 99999999 for the header-level test). |
| Best-effort name resolution | Department short name (INVDPT chain) and instrument model description (TBLF04 table 'STIMOD') both fall back to blank when the lookup fails. |
| Read-only module | No inserts, updates, or deletes in SRM509 or SRM510; the only row writes are clearing selection marks. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts the screen date to YMD for comparisons and row dates to DMY for display. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SRM509 SCRN1 | Status field (Sel All/Active/Inactive rec) | Value must be 'A', 'I', or blank | Error line at row 22 (red, protected) shows "Status must be A, I or Blank."; the screen is redisplayed without reloading |
| V-002 | SRM510 SCRN1 | Status field (Sel All/Active/Inactive rec) | Same field; invalid values are not re-validated in SRM510's code (no validation block found) | No explicit message; the row filter compares against the given value (an unexpected value matches no filter branch, so all rows are listed: the 'A'/'I' branches are skipped) |

Source: SRM509.rpg lines 62-69 and ERR table line 282; SRM510.rpg (no equivalent validation block present in source).

---

## 11. Business Objects

| Business Object | Physical Representation | Used As |
|---|---|---|
| Studio booking charge (row) | SGMSRH record + resolved department/model descriptions | Listed; selectable ('X'); drill-down target ('I') |
| Booking detail row | SGMSRD record + converted dates | Detail listing; row selection in maintenance mode |
| Starting charge number | Entry parameter (6,0) | Positions the listing; zero = first record |
| Selected charge number | Entry parameter (output) | Returned to caller on 'X' |
| Selected detail row values | SRM510 output parameters (charge, store, hour indicator, start date) | Returned to maintenance callers |
| Status choice | Screen field (1 char: A / I / blank) | Filters the listing (both screens) |
| System header text | MENUCTL control record | Screen header and footer |
| Instrument model description | TBLF04 table 'STIMOD' | Row decoration |

---

## 12. Database Analysis

### 12.1 SGMSRH -- Booking Charge Header

Unique physical file (staged definition), record RSGMSRH, keyed on SRHNUM (charge
number). Read in SRM509 with SETLL at the starting charge number, forward READ for
listing, and CHAIN for the starting-charge description; CHAIN in SRM510 for the header
description. Full field table in 9A.3.

### 12.2 SGMSRD -- Booking Charge Detail

Unique physical file (staged definition), record RSGMSRD, keyed on SRHNUM + STDSTR +
SRDHRI + SRDSDT. Read in SRM509 with SETLL/READE by charge number (status filter);
read in SRM510 with SETLL/READE by charge number (detail listing). Full field table in
9A.4.

### 12.3 SGMSRDL1 -- Booking Charge Detail (logical)

Logical file over SGMSRD (staged definition): key STDSTR, SRDSDT (descending), SRHNUM.
Not referenced by SRM509/SRM510 source (they read the physical key); staged for
completeness.

### 12.4 INVDPT -- Instrument Department

Keyed file (definition not staged). CHAINed in SRM509 by the department code plus
three zeroed qualifier fields; the department short name is displayed when found.
Full layout: Unable to determine from source code.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BOOKING_CHARGE_HEADER {
        numeric ChargeNumber PK
        string StudentIndicator
        string GroupIndividualIndicator
        string Purpose
        numeric InstrumentDeptCode FK
        string InstrumentModelCode
        string Description
        numeric MinBookingHours
        string ChargeStatus
    }
    BOOKING_CHARGE_DETAIL {
        numeric ChargeNumber FK
        numeric StoreNumber
        string HoursIndicator
        numeric StartDate
        numeric EndDate
        numeric BookingRate
    }
    INSTRUMENT_DEPARTMENT {
        numeric DepartmentCode PK
        string DepartmentShortName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    BOOKING_CHARGE_HEADER ||--o{ BOOKING_CHARGE_DETAIL : "has booking rows for"
    BOOKING_CHARGE_HEADER }o--|| INSTRUMENT_DEPARTMENT : "billed under instrument dept"
    SYSTEM_CONTROL ||--o{ BOOKING_CHARGE_HEADER : "screen header for"
```

---

## 13. Data Flow

1. Menu -> SRM509CL -> SRM509: school number and zero starting charge number.
2. SGM580 -> SRM509CL: cancel code and the user's school number (authority gate).
3. MENUCTL -> both screens: centred system name (header), screen title (footer).
4. DATE10 -> both programs: current date with century; DAT507 -> YMD working date and
   DMY display dates.
5. SGMSRH -> header subfile: charge rows from the positioning point (organisation
   charges skipped; status/period filtered).
6. SGMSRD -> filter + detail subfile: booking rows per charge (period test in SRM509;
   row listing in SRM510).
7. INVDPT -> header subfile: department short name per row (best effort).
8. TBLF04 (table 'STIMOD') -> header subfile: instrument model description per row
   (best effort).
9. Header subfile -> caller: on 'X', the charge number in the second entry parameter.
10. Detail subfile -> maintenance caller: on 'X' (mode 'M'), charge number, store
    number, hour indicator, start date.

---

## 14. User Interface Analysis

### 14.1 SRM509 SCRN1 (subfile control)

- Row 1: 'SRM509' tag, centred system name; 'Date:' label and current date (top right).
- Row 2: '    Search For Studio Charge Number     ' (RI); 'Time:' and time of day.
- Row 4: 'Start at Charge Number.:' -- the 6-digit starting charge input (turquoise,
  change-detects); the starting charge's description (pink) beside it.
- Row 5: 'Sel All/Active/Inactive rec:' -- the 1-character status input with the hint
  '(A-Active rec, I-Inactive rec, Blank-All)'; highlighted/protected (red) while an
  error is displayed.
- Rows 7-8: column headers: Sel, Charge Number, Stu Typ, Grp/Ind, Usage, Dept,
  Model/Type, Description, Min. Hour, Act/Inact.
- Subfile: SFLSIZ(13), SFLPAG(12); SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51.
- Keys: CF01 (Cmd01 = End), ROLLUP(03) on indicator 55 off, CHANGE(02).

### 14.2 SRM509 SCRN2 (subfile detail row)

Fields per row: Sel (1 char, checkbox), Charge Number (6,0, pink, edit code 4), Student
Indicator (1, yellow), Grp/Ind (1), Usage (1, yellow), Instrument Dept short name (8,
blue), Instrument Model description (13, blue), Model code (3, turquoise), Description
(20), Min Booking Hours (5,2, pink, edit code 3), Charge Status (1, red).

### 14.3 SRM509 SCRN3 (overlay)

- Row 22: ERROR line (60 chars, red, output) -- the status validation message.
- Row 23: screen footer title (MENUCTL).
- Row 24: 'Cmd 01 = End'; 'I-Enquiry Details' (blue, column 19); 'X - Select Code'
  (yellow, column 41); 'Roll Keys to Page' (column 63).

Messages display at line 24 (MSGLOC(24)); CHGINPDFT(CS).

### 14.4 SRM510 SCRN1 (subfile control)

- Row 1: 'SRM510' tag, centred system name; 'Date:' and current date.
- Row 2: ' Search For Charge Number Information   ' (RI); 'Time:' and time of day.
- Row 4: 'Start at Charge Number.....:' -- the charge number (protected and hidden in
  enquiry mode, turquoise in maintenance mode); the header description (pink) beside it.
- Row 5: 'Sel All/Active/Inactive rec:' with the hint '(A-Active, I-Inactive,
  Blank-All)'; highlighted while an error is displayed.
- Rows 8-9: column headers for the detail rows.
- Subfile: SFLSIZ(13), SFLPAG(12); same indicator scheme as SRM509FM.
- Keys: CF01, ROLLUP(03), CHANGE(02).

### 14.5 SRM510 SCRN2 (subfile detail row)

Fields per row: Sel (1 char; CHECK/protected per the mode indicator), Charge Number
(6,0), Student Indicator, Grp/Ind, Usage, Dept (3,0), Model (3, turquoise), Min Hours
(3,2, pink), School Number (3,0, yellow), Hour Indicator (1), Start Date (8,0, DMY
words), End Date (8,0, DMY words), Hourly Rate (5,2, white, edit code 3).

### 14.6 SRM510 SCRN3 (overlay)

- Row 23: screen footer title (MENUCTL).
- Row 24: 'Cmd 01 = End'; 'X - Select rec' (yellow, hidden in enquiry mode); 'Roll
  Keys to Page'.

---

## 15. Reports

Both display files are declared with the PRINT keyword, but no printer file is attached
and no report program is called. Printing of the listings is therefore not part of this
module's behaviour: Unable to determine from source code beyond the PRINT keyword
declaration.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called Program | Purpose | Where Staged / Availability |
|---|---|---|---|
| SRM509CL | SGM580 | School user authority check (type 'SCH', min level 1, PRGNM 'SRM509') | Available (CTLSRC) |
| SRM509CL | SRM509 | Launch the charge listing (school + zero charge) | This module |
| SRM509 | DATE10 | Current date with century | Available (CTLSRC) |
| SRM509 | DAT507 | Date conversion (screen date DMY to YMD) | Available (CTLSRC) |
| SRM509 | TBLF04 | Lookup-table description (table 'STIMOD' instrument model) | Available (MMSRC) |
| SRM509 | SRM510 | Charge detail enquiry (enquiry mode 'I') | This module |
| SRM510 | DATE10 | Current date with century | Available (CTLSRC) |
| SRM510 | DAT507 | Date conversions (screen date to YMD; row dates YMD to DMY) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SRM509FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SRM509 |
| SRM510FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SRM510 |

---

## 17. Error Handling

- SRM509 defines one message (ERR 1 x 60): message 01 "Status must be A, I or Blank."
  shown in the protected red ERROR line (row 22) with indicator 21 while the status
  field is invalid; the message line is cleared at the start of each screen cycle.
- No ERR monitor, no message sends, no other message table in SRM509, SRM510, or
  SRM509CL.
- File-open and read/chain errors on SGMSRH/SGMSRD/INVDPT/MENUCTL would be handled by
  the operating system's default handling: exact operator-visible behaviour is Unable to
  determine from source code (no coding controls it).
- The INVDPT chain and TBLF04 lookup failures are silently treated as "no description".

---

## 18. Security

- CLP-level authentication: SGM580 school-user check in SRM509CL (user type 'SCH',
  minimum level 1, program name 'SRM509', user's school number); a non-'OK' cancel code
  aborts before the screen opens.
- No in-program authority checks in SRM509/SRM510.
- The school number from the authority check is passed to SRM509 but is not used to
  filter charge rows (all non-organisation charges are visible to any authorised school
  user).
- SRM510 has no CLP and no authority check of its own; it is reached from SRM509 or
  from maintenance programs.
- The module is read-only; no write or delete authority is exercised.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Music School Administration menu] --> CL[SRM509CL]
    CL --> A[SGM580 authority check]
    CL --> RPG[SRM509]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> T4[TBLF04 lookup STIMOD]
    RPG --> RPG2[SRM510 detail]
    RPG2 --> D10
    RPG2 --> D507
    MCP[Maintenance programs, not staged] -. mode M call .-> RPG2
    RPG --> F1[SGMSRH read]
    RPG --> F2[SGMSRD read]
    RPG --> F3[INVDPT read]
    RPG --> F4[MENUCTL read]
    RPG2 --> F2
    RPG2 --> F1
    RPG2 --> F4
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (not staged) | -- | SRM509CL |
| 1 | SRM509CL | Menu | SGM580, SRM509 |
| 2 | SRM509 | SRM509CL | DATE10, DAT507, TBLF04, SRM510 |
| 3 | SRM510 | SRM509 / maintenance programs | DATE10, DAT507 |
| 4 | DATE10 / DAT507 / TBLF04 / SGM580 | as above | -- |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SRM509CL controller] --> AUTH[SGM580]
    CL --> RPG[SRM509 main listing]
    RPG --> DSP1[SRM509FM display SCRN1/SCRN2/SCRN3]
    RPG --> L1[SGMSRH charge header]
    RPG --> L2[SGMSRD charge detail]
    RPG --> L3[INVDPT instrument department]
    RPG --> UC[MENUCTL system control]
    RPG --> U1[DATE10]
    RPG --> U2[DAT507]
    RPG --> U3[TBLF04]
    RPG --> RPG2[SRM510 detail enquiry]
    RPG2 --> DSP2[SRM510FM display SCRN1/SCRN2/SCRN3]
    RPG2 --> L1
    RPG2 --> L2
    RPG2 --> UC
    RPG2 --> U1
    RPG2 --> U2
```

---

## 21. Logical Architecture

Classic OPM enquiry with a two-level drill-down: a CL entry stub runs the standard
SGM580 school authority gate and passes the user's school number; the RPG listing
program owns its display file (keyboard-input subfile), performs positioned reads on
the keyed charge header, derives Active/Inactive membership at runtime from the
detail file's date ranges, decorates rows with reference lookups (department short
name, instrument model description), and hands off to a companion detail program for
the per-store booking rows. The detail program doubles as a selection popup for
maintenance callers (mode 'M'). No partitions, no ILE boundaries, no spooled output.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 / 12.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate. SRM509 is ~282 lines with a GOTO-driven main loop and a status/period filter
nested inside the page-load subroutine (header read -> detail SETLL/READE scan per
header). SRM510 is ~230 lines with a similar loop plus a page counter. Complexity comes
from indicator-driven control (02, 03, 13, 21, 50, 51, 55, 60, 61, 65, 97, 99, KA) and
the two-level date logic.

### 23.2 Notable Patterns

- Standard SGM580 school-authority gate in the CLP (PRGNM 'SRM509', MINLVL 1).
- Runtime status derivation: the stored header status is only a per-row comparison
  value; Active/Inactive listing membership is computed from the detail date ranges
  against today.
- Best-effort reference resolution (INVDPT chain, TBLF04 table) with blank fallbacks.
- Keyboard-input subfiles (KINFDS/KSFILE) on both screens for direct mark detection.
- Dual-mode companion program: SRM510 serves both enquiry (from SRM509) and
  maintenance (mode 'M') callers with different selection behaviour.

### 23.3 Missing Documentation

- INVDPT file definition not staged; full layout undocumented.
- STIMOD lookup-table contents not staged.
- RM530 (the commented-out alternative drill-down for non-studio charges) not staged;
  its behaviour is undocumented here.
- No menu definition staged; the menu option number and menu-level access control
  cannot be confirmed.
- The '11044' (11/04/24) change reworked the fee-status loading; the prior logic is no
  longer visible in the active code.

### 23.4 Commented-out / removed code

- SRM509.rpg: `Z-ADD 12 SCRNSZ 30` (page size, 11044), the `1 DO SCRNSZ` page loop, the
  `N55 DO` wrapper, `Z-ADD RRN SFSTRT`, the `Z-ADD SRHNUM XNNUMB`/`Z-ADD SRHNUM INNUMB`
  selection stores (replaced by WRHNUM-based), `CALL 'SRM530'` and the `SRHSTU` test
  (replaced by WRHSTU) -- all replaced by the 11/04/24 fee-status loading logic.
- SRM510.rpg: `Z-ADD 50 SCRNSZ 30` (line 40, superseded by `Z-ADD 12 SCRNSZ` on the
  next line); the `KEYDTL SETLL SGMSRD` (charge + school key list, commented out and
  replaced by charge-only `WRHNUM SETLL SGMSRD` on 15/01/08); the `Z-ADD 1 SFSTRT` in
  ENDDTL (commented out on 15/01/08, superseded by `Z-ADD RRN SFSTRT` from 05/11/07).
- Column-note (verified by byte-level read): in the staged SRM510.rpg the '-' and '|'
  characters on lines 87-96 sit in the free-form sequence/annotation columns (4-5),
  NOT in the comment-flag column (column 6 in this file, where comment lines carry
  '*'). The field-change (02) and roll-up (03) handlers of SRM510 are therefore LIVE
  code: the detail screen reloads on field change and pages forward on Roll-Up (up to
  12 rows per page load).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Availability | Access |
|---|---|---|---|
| SGMSRH | SCSRC | Available (staged: SGMSRH.pf) | Read (SETLL + READ + CHAIN) |
| SGMSRD | SCSRC | Available (staged: SGMSRD.pf) | Read (SETLL + READE) |
| SGMSRDL1 | SCSRC | Available (staged: SGMSRDL1.lf) | Not referenced by module source |
| INVDPT | SCSRC | Not found (definition not staged; usage proves key + DPTSHT) | Read (CHAIN) |
| MENUCTL | CTLSRC | Available (CTLSRC) | Read (CHAIN) |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SRM509CL | Available (this module, staged) | Controller with SGM580 gate |
| SRM509 | Available (this module, staged) | Main listing |
| SRM510 | Available (this module, staged) | Detail enquiry / selection popup |
| SGM580 | Available (CTLSRC) | School user authority check |
| DATE10 | Available (CTLSRC) | Current date with century |
| DAT507 | Available (CTLSRC) | Date conversions |
| TBLF04 | Available (MMSRC) | Lookup-table description resolution |
| RM530 | Not found (call commented out of source) | Legacy alternative drill-down (no source staged) |

### A.3 Display Files

| File | Availability | Formats |
|---|---|---|
| SRM509FM | Available (this module, staged) | SCRN1, SCRN2, SCRN3 |
| SRM510FM | Available (this module, staged) | SCRN1, SCRN2, SCRN3 |

### A.4 Printer Files

None.

### A.5 Summary

5 database files (4 staged definitions, 1 usage-proven only), 3 programs of this module,
4 shared utilities (SGM580, DATE10, DAT507, TBLF04), 2 display files, 0 printer files.
"Not found": INVDPT definition, RM530 (commented-out legacy call).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SRM509CL.clp | 37 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509CL.clp |
| SRM509.rpg | 282 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509.rpg |
| SRM509FM.dspf | 92 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM509FM.dspf |
| SRM510.rpg | 230 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM510.rpg |
| SRM510FM.dspf | 111 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SRM510FM.dspf |
| SGMSRH.pf | 19 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SGMSRH.pf |
| SGMSRD.pf | 18 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SGMSRD.pf |
| SGMSRDL1.lf | 4 | 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\SGMSRDL1.lf |

Full text is in the staged source folder listed above; this document quotes only the
lines needed as rule evidence.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial functional specification generated from staged source (Business View v2 prompt) |
| 2.0 | December 2026 | Business View v2 standard: menu-name titles, business-language prose, UPPER_SNAKE business-term ERD entities, embedded full Business Rules / User Stories / ERD (sections 8/9/9A) |

---

## Appendix D: Program Call Matrix

### D.1 SRM509CL.clp

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School user authority check (PRGNM 'SRM509', min level 1) | Available (CTLSRC) |
| SRM509 | Launch the charge listing with school + zero charge | This module (staged) |

### D.2 SRM509.rpg

| Call Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Screen date DMY to YMD (period comparisons) | Available (CTLSRC) |
| TBLF04 | Instrument model description (table 'STIMOD') | Available (MMSRC) |
| SRM510 | Charge detail enquiry (mode 'I', school parameter zero) | This module (staged) |

### D.3 SRM510.rpg

| Call Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date with century | Available (CTLSRC) |
| DAT507 | Screen date to YMD; row dates YMD to DMY | Available (CTLSRC) |

No other CALL statements exist in the staged source.

---

*End of SRM509 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source under 01_SOURCE_FILE\SRM509_Studio_Occupancy_Enquiry\; unprovable behaviour marked "Unable to determine from source code."*

# Teacher Leave Enquiry By Date
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Teacher Leave Enquiry By Date** module
(STC775CL / STC775 / STC775FM). It is written for business users, auditors and analysts. All
statements are traceable to the staged source files listed in section 8 and in the Functional
Specification.

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

Teacher Leave Enquiry By Date lets a school administration user list all relief-leave records
recorded against a chosen teacher within a chosen date range. The user can narrow the list by
class number, applied day code and leave type, and can open the detail of any listed leave
application. The module is enquiry-only: it does not create or change leave records; it only
displays relief-leave records and (via a called detail program) their leave-application detail.

Source: STC775.RPG header (program description "Teacher Leave Enquiry By Date", written
31 Oct 2014, amended 14 Apr 2015 and 13 May 2015).

## 2. How to Access This Module

- The module is reached from the school administration menu system. The CLP wrapper
  (STC775CL) authenticates the caller through SGM580 and then starts the interactive program.
- On entry the program displays the menu control strip, the current system date/time, the
  enquiry screen with a list of up to 10 relief-leave records per page, and the standard
  command line help ("Cmd 01 = Return", "Cmd 02 = Search Teacher#", "'I' - Views Detail").

Source: STC775CL.CLP lines 21-27; STC775FM.DSPF SCRN1/SCRN3 layouts.

## 3. User Stories

- US-001: List a teacher's relief leave by date range
- US-002: Filter the list by class, day code and leave type
- US-003: Search for a teacher by number
- US-004: View the detail of a listed leave application
- US-005: Be blocked from viewing rows outside your authorised school

See `STC775-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (STC775CL) obtains the signed-on user profile, then calls SGM580 with the
'SCH' (school) check, the user profile, minimum level 1 and program name 'STC775'. If the
authority check does not return 'OK', the module ends without starting the enquiry program.
Source: STC775CL.CLP lines 21-27 (RTVUSRPRF, CALL SGM580, IF CANCOD NE 'OK' GOTO END).

### BR-002: The module works both standalone and when embedded
The enquiry program accepts two parameters: a teacher number and a call flag. A blank flag
means it was started from its own CLP (interactive mode, teacher search command available);
the flag 'I' means another program called it and the teacher-search command is suppressed.
Source: STC775.RPG lines 46-58 (*ENTRY PLIST, XFLG IFEQ 'I' SETON 60).

### BR-003: A valid teacher number is mandatory
The teacher number entered (or passed in) must exist in the teacher master file. If the
teacher is not found, error message 01 "Please enter valid teacher number." is shown and the
screen restarts.
Source: STC775.RPG lines 167-175 (CHAIN STCMST, 99 error path), ERR table line 474.

### BR-004: Day-code filter is optional but must be valid
The applied day filter may be left blank. Typing '?' requests the list of valid day codes from
the SZDAYC table. Any entered day code must exist in the SZDAYC table and be flagged active;
otherwise error 03 "Please eneter a valid day code" (sic) is shown.
Source: STC775.RPG lines 186-217 (TBLF03 list call, TBLF04 validation, TBLYN check), ERR line 476.

### BR-005: Date From is mandatory and must be a valid DDMMYYYY date
The applied date range must start on a date that is entered and is a valid calendar date in
DDMMYYYY format (validated by the SGM525 date-check utility). Errors 05 and 06 apply.
Source: STC775.RPG lines 219-244, ERR lines 478-479; SGM525 header comment.

### BR-006: Date To is mandatory and must be a valid DDMMYYYY date
The end of the date range must be entered and be a valid calendar date in DDMMYYYY format.
Errors 07 and 08 apply.
Source: STC775.RPG lines 246-270, ERR lines 480-481.

### BR-007: Date To must not be earlier than Date From
If the end date is earlier than the start date, errors 09 "Date To must be >= Date From." are
shown together (indicators 25 and 26) and the screen restarts.
Source: STC775.RPG lines 271-275 (WTODTE IFLT WFRDTE, SETON 2526), ERR line 482.

### BR-008: Leave-type filter is optional but listable
The leave-type filter may be blank. Typing '?' requests the list of valid leave types from the
SAPLVT table. The entered value is remembered for the next screen refresh.
Source: STC775.RPG lines 278-292 (TBLF03 call on '?', MOVELZAPLVT XAPLVT).

### BR-009: Class-number filter is optional
If a class number is entered it is matched exactly against the relief records; non-matching
records are skipped during subfile loading.
Source: STC775.RPG lines 389-392 (ZCCLS# IFNE SCCLS# ANDNE 0 -> skip).

### BR-010: Voided relief records are never shown
Relief records carrying class status 'V' (voided) are skipped when the subfile is loaded.
Source: STC775.RPG lines 385-387 (SCRSTS IFEQ 'V' GOTO NXTREC).

### BR-011: Only records whose relief date falls inside the range are listed
Records are read in relief-date order starting at Date From; reading stops as soon as a record
with a leave-applied date later than Date To is reached. (Amended 14 Apr 2015: the upper
bound test uses the leave-applied date, not the relieve date.)
Source: STC775.RPG lines 363-365 (SETLL on teacher number + Date From), 380-383 (14045 amendment, SCLADT IFGT WTODTE LEAVE).

### BR-012: Rows outside the user's authorised school are protected
For each displayed record the program calls SGM527 to check the signed-on user's access to the
record's school. If the user is not authorised, the row is shown in protected mode (indicator
62: protected, blue) and cannot be selected for detail.
Source: STC775.RPG lines 412-424 (SGM527 call, OUTCD1 IFNE 'Y' -> SETON 62); STC775FM.DSPF SCRN2 lines 18-23 (N62/62 DSPATR).

### BR-013: Detail is shown only for a selected row entered as 'I'
On a listed row the user types 'I' to view detail. The program clears the selection marker,
updates the subfile and calls program STC732 with the user number, the leave-application
number and the application sequence.
Source: STC775.RPG lines 317-326 (SEL IFEQ 'I', CALL STC732).

### BR-014: Results are paged ten rows at a time
The subfile holds 10 detail rows per page; the roll-up command (Cmd 03) moves to the next page
when more records exist, and is suppressed at end of file.
Source: STC775FM.DSPF SCRN1 (SFLSIZ(0011) SFLPAG(0010), ROLLUP(03) under N55); STC775.RPG LDSFLE (RRN counter, SFSTRT reset).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via STC775CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Initialize default date range and screen]
    C --> D{User command}
    D -- Cmd01 Return --> Z
    D -- Cmd02 Search --> E[Call STC501 teacher search]
    E --> F[Validate teacher, day code, dates, leave type]
    D -- Enter --> F
    F -- error --> C
    F -- valid --> G[Load subfile from relief leave file by teacher and date range]
    G --> H{Row checks: voided, class, day, leave type}
    H -- skip --> G
    H -- show --> I{SGM527 school access check}
    I -- not authorised --> J[Row protected, not selectable]
    I -- authorised --> K[Row selectable]
    J --> L{Row marked with I}
    K --> L
    L -- yes --> M[Call STC732 detail for leave application]
    M --> C
    L -- no --> N{More pages}
    N -- yes --> G
    N -- no --> C
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Teacher number | Must exist in teacher master (STCMST) | 01 Please enter valid teacher number. |
| Class number | Optional; exact-match filter on relief records | -- |
| Applied day | Optional; '?' lists SZDAYC; value must be an active day code | 03 Please eneter a valid day code |
| Date From | Mandatory; valid DDMMYYYY calendar date | 05 / 06 |
| Date To | Mandatory; valid DDMMYYYY calendar date; must be >= Date From | 07 / 08 / 09 |
| Leave type | Optional; '?' lists SAPLVT | -- |

Error messages come from the ERR table compiled into the program (STC775.RPG lines 473-482)
and are displayed on the help line of the control record (STC775FM.DSPF SCRN3, ERROR field).

## 7. Data Entities

- **Teacher Master** (STCMST) -- teacher identification; teacher name resolved via SST508.
- **Teacher Relief Leave** (STCRELLA) -- relief leave records keyed by teacher number and date; the enquiry result set.
- **Course-Unit Leave Application** (STCAPL) -- leave-application detail (leave type, application date) linked by application number.
- **Menu Control** (MENUCTL) and **Menu Profile** (MENUPRF) -- menu strip control and signed-on user number.
- **System Tables** SZDAYC (day codes) and SAPLVT (leave types) via TBLF03/TBLF04.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DATE10 | Current screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| DAT512 | Date build with century handling | Available (CTLSRC) |
| DATE06 | Month/day difference calculation | Available (CTLSRC) |
| SGM525 | Date format validity check | Available |
| SST508 | Teacher name lookup | Available |
| TBLF03 / TBLF04 | Table list / table validate (SZDAYC, SAPLVT) | Available (MMSRC) |
| STC501 | Teacher number search screen (Cmd 02) | Available |
| SGM527 | Authorised school access check per row | Available |
| STC732 | Leave-application detail viewer (row 'I') | Not found |
| MENUCTL / MENUPRF files | Menu control and user profile | Available |

### Database Files Used

| File | Use |
|---|---|
| STCMST | Teacher master -- existence check and class-teacher lookup |
| STCRELLA | Teacher relief leave records -- enquiry result set |
| STCAPL | Leave applications -- leave type and application date enrichment |
| MENUCTL, MENUPRF | Menu strip, signed-on user number |

## 9. Security and Authorization

- Controller CLP: RTVUSRPRF obtains the signed-on user, then SGM580 is called with 'SCH',
  the user profile, MINLVL = 1 and PRGNM = 'STC775'. Exit unless CANCOD = 'OK'.
- Row level: SGM527 is called for every displayed record (user number + record school); rows
  for schools the user is not authorised for are displayed protected (blue, not selectable).
- The module is read-only; it writes no records.

Source: STC775CL.CLP lines 21-27; STC775.RPG lines 412-424.

## 10. Error Messages

| No. | Message (verbatim, source spelling) |
|---|---|
| 01 | Please enter valid teacher number. |
| 02 | Please eneter a valid course unit |
| 03 | Please eneter a valid day code |
| 04 | Please eneter a valid class status or blank. |
| 05 | Date From must be entered. |
| 06 | Date From must be in DDMMYYYY format. |
| 07 | Date To must be entered. |
| 08 | Date To must be in DDMMYYYY format. |
| 09 | Date To must be >= Date From. |

Messages 02 and 04 exist in the ERR table but are not raised by any logic path in the current
source; they are legacy remnants of a related screen.

## 11. Known Gaps and Business Risks

- **STC732 is not staged** in `01_SOURCE_FILE\` and has no entry in the sub-program README.
  The detail viewer called when a row is marked 'I' cannot be documented; its behaviour is
  "Unable to determine from source code." beyond the parameters passed (user number,
  application number, application sequence).
- **SST508 is staged as a placeholder** (3-line stub pointing to BIBASSRC/SCSRC/SST508.RPG).
  Teacher-name lookup behaviour is taken from the call interface only.
- The default Date To value is computed through date utilities (DAT512 / DATE06) with month
  arithmetic that cannot be fully interpreted without those utilities' internals; the exact
  default end date is "Unable to determine from source code."
- Error messages 02 and 04 are unreachable in current logic (see section 10).
- Source contains spelling errors ("eneter") preserved verbatim above.

## 12. Considerations for Modernisation

- The date-range defaulting logic (month-arithmetic via DAT512/DATE06) is fragile and hard to
  follow; replace with explicit date arithmetic.
- The embedded-mode flag ('I') couples STC775 to an unknown calling program; document or
  remove the coupling.
- Row-level authority is re-checked per displayed row via SGM527; consider caching per school
  per session.
- Error message texts should be corrected and moved to a message file.
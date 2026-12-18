# Exam Royalty Payable Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Royalty Payable Enquiry module (SXM658CL/SXM658, S No S490) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a search/browse listing over the Exam Royalty file (SXMRYT), grouped by
exam grade. It lists royalty rate records starting from an optional "Start from Exam
Grade" code, filtered by a Record Status filter (A = Active, I = Inactive, blank = All),
and supports two row actions: 'I' opens a full-detail popup ("Exam Royalty Payable
Detail", screen SXM658-2) showing the complete royalty record including create/update
audit fields; 'X' returns the selected exam grade number and effective date to the
calling program -- but only when the module was invoked in "call-by-method" mode
(flag 'M'); from the menu (flag 'I') the 'X' action is disabled.

**DDS screen references:** SCRN1 (control record: grade code and record-status input
fields, column headers), SCRN2 (subfile detail rows), SCRN3 (overlay: footer, command
and selection labels, error line), SCRN4 (full-detail popup) -- confirmed from local
read of 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658FM.DSPF.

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

The Exam Royalty Payable Enquiry module lists exam royalty rate records. Each row shows:
the exam grade number, the grade description, the syllabus character, the royalty start
and end dates (an end date of zero displays as '99999999', meaning open-ended), the
charge-type character, the royalty rate (amount), and the currency code.

The user can:

- start from a known exam grade code (blank = start from the beginning of the grade
  file),
- filter by record status relative to today's system date:
  - 'A' (Active) = only records whose end date has NOT passed (records already ended
    are skipped; the not-yet-started check is commented out in the staged source),
  - 'I' (Inactive) = only records that are NOT currently in effect (records whose
    date range covers today are skipped),
  - blank (All) = no filtering,
- view a row's full detail ('I') in a popup screen,
- select a row ('X') to return the exam grade number and effective date to the caller
  (only in call-by-method mode, flag 'M').

The listing reads the Exam Grade Master file (SGMGRDL1) in sequence from the positioned
grade code, and for each grade reads its royalty records (SXMRYT) in sequence, applying
the status filter per record.

| Property | Value |
|---|---|
| Module Name | Exam Royalty Payable Enquiry |
| S No | S490 (duplicate pair: same program also issued as S453) |
| Primary Program | SXM658 |
| Controller | SXM658CL |
| Screen File | SXM658FM (record formats SCRN1, SCRN2, SCRN3, SCRN4) |
| Primary Database File | SXMRYT -- Exam Royalty (keyed: grade number + effective date) |
| Related Files | SGMGRDL1 (exam grade master, sequential listing), SGMGRD (grade description), SCHUSR (user names), MENUCTL (system control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. It can also be invoked
directly by calling programs in "call-by-method" mode (flag 'M'), which enables the 'X'
selection action.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | SXM658CL retrieves the current user profile and calls SGM580 with group 'SCH', program name 'SXM658', minimum level 1 |
| 3 | If the security check fails (cancel code not 'OK'), the controller ends without calling the program |
| 4 | The controller calls SXM658 with three parameters: exam grade code (0), effective date (0), flag 'I' |
| 5 | The royalty enquiry listing opens |

Authentication pattern: same SGM580 pattern as the other Exam modules -- group 'SCH',
PRGNM = 'SXM658', MINLVL = 1, cancel-code gate.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM658-User-Stories.md.

- **US-001:** Reach the royalty enquiry through the menu (with security check)
- **US-002:** Browse royalty records with a record-status filter
- **US-003:** Start the listing from a specific exam grade code
- **US-004:** View the full detail of a royalty record ('I')
- **US-005:** Select a royalty record for the calling program ('X', method mode only)
- **US-006:** Exit the module (Cmd01)

---

## 4. Business Rules

### BR-001: The Controller Enforces a Security Check Before Launch

**Rule:** SXM658CL retrieves the running user profile and calls SGM580 with group
'SCH', the user id, minimum level 1, and program name 'SXM658'. If the returned cancel
code is not 'OK', the controller ends -- the enquiry program is never called.

**Business Impact:** Access to royalty information is controlled by the shared Exam
security program; only users meeting the group/level criteria for SXM658 can open the
module.

Source: SXM658CL.CLP lines 22-25 (RTVUSRPRF; CALL PGM(SGM580) PARM('SCH' &ASUSR
&MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF CANCOD <> 'OK' GOTO END).

---

### BR-002: The Module Has Two Call Modes -- Menu Browse and Call-by-Method

**Rule:** The single-character flag parameter selects the mode. 'M' (call-by-method):
indicator 11 is set, the on-screen help "X - Sel Rec" becomes visible, and marking a
row 'X' + Enter returns that row's exam grade number and effective date to the caller
through the first two parameters, then ends the module. 'I' (menu / enquiry): indicator
11 stays off, the 'X' help is hidden, and 'X' marks are silently cleared -- selection is
disabled. The menu controller always passes 'I' with grade code 0 and date 0.

Source: SXM658.RPG lines 23-26 (PARM QXMGNU 60, QXYEDT 80, QFLG 1 'I' or 'M'), lines
48-51 (QFLG IFEQ 'M' -> SETON 11 "CallByMtd"), lines 94-102 (SEL 'X' AND *IN11 ->
QXMGNU = YXMGNU, QXYEDT = YXYEDT, END); DSPF SCRN3 line 102 ('X - Sel Rec' gated on
indicator 11); SXM658CL.CLP line 6 (FLAG VALUE 'I').

---

### BR-003: The Record Status Filter Accepts Only A, I, or Blank

**Rule:** The "Record Status" field accepts 'A' (Active), 'I' (Inactive), or blank
(All). Any other character raises the error "Please key in A=Active, I-Inactive or
Blank only !" on the red error line and redisplays the screen without reloading. The
field initialises to 'A'.

Source: SXM658.RPG lines 45 (MOVEL 'A' WSTS), 64-70 (validation against
*BLANK/'A'/'I', else ERR,1 + SETON 22, GOTO START); O-spec line 276 (ERR entry 01);
DSPF row 5 hint "( A=Active, I=Inactive, Blank=All - )".

---

### BR-004: Active Filter Shows Records Whose End Date Has Not Passed

**Rule:** With filter 'A', a royalty record is skipped (not listed) when its end date
is earlier than today's system date -- i.e. records that have already ended are hidden.
The companion check that would also hide records not yet started (start date after
today) is commented out in the staged source (modification marker 22036), so future-
dated records ARE listed under 'A'. With filter 'I', the logic is inverted: records
whose date range covers today (start date on or before today AND end date on or after
today) are skipped -- only records not currently in effect are listed. Blank lists
everything. An open-ended record (end date zero) is treated as ending '99999999' and
therefore never expires.

Source: SXM658.RPG lines 155-159 (SXYNDT = 0 -> YXYNDT = 99999999), 161-174 (WSTS 'A':
YXYNDT IFLT SYSDT8 -> skip [active]; the YXYEDT IFGT SYSDT8 line is commented out;
WSTS 'I': YXYEDT IFLE SYSDT8 AND YXYNDT ANDGESYSDT8 -> skip).

---

### BR-005: Each Listed Row Shows Grade, Syllabus, Date Range, Type, Rate, Currency

**Rule:** Each row shows: the exam grade number (hidden field carried for selection),
the grade number's short name (red, resolved from the grade master record being read),
the grade description (25 chars), the syllabus character, the royalty start date and end
date (converted from year-month-day to day/month/year for display), the charge-type
character, the royalty rate (6-digit amount with 2 decimal places via edit code), and
the currency code.

Source: SXM658.RPG lines 143-145 (YXMGNU/YXMGDS/YXMGNM from SGMGRDL1), lines 176-196
(DAT507 conversions; YXYAMT/SXYSYL/SXYTYP/SXYCUR moves; WRITESCRN2); DSPF SCRN2 field
positions.

---

### BR-006: The Listing Reads Grade-by-Grade from the Positioned Grade Code

**Rule:** On start and after any search-field change, the listing positions on the
"Start from Exam Grade" code: the grade file is set-less-than-loaded at that code (the
matching grade, if any, is included; its number is displayed next to the input field).
The loader then reads grades forward in sequence and, for each grade, reads its royalty
records forward in sequence, writing one subfile row per surviving record. Grades with
no matching royalty records contribute no rows. The display subfile holds 14 rows and
shows 13 per page.

Source: SXM658.RPG lines 120-133 (NEWOPT: CHAIN SGMGRDL1 by GRDCDE 99; N99 INCDE =
SXMGNU else 0; SETLL SGMGRDL1 by GRDCDE; subfile clear; LDSFLE), lines 137-204 (LDSFLE:
READ SGMGRDL1 loop with nested READE SXMRYT loop; no page-cap counter in code); DSPF
lines 42-43 (SFLSIZ(0014), SFLPAG(0013)).

---

### BR-007: 'I' Opens the Full Royalty Detail Popup

**Rule:** Marking a row 'I' and pressing Enter opens the "Exam Royalty Payable Detail"
popup (screen SXM658-2, record format SCRN4) for the first 'I'-marked row processed:
the royalty record is re-chained by grade number + effective date, the grade description
is resolved from the grade master (blank when the grade record is missing), the charge
type is translated to its description via the shared table lookup TBLF04 (shown only
when the table entry is valid), the grade level and syllabus are displayed, and the
create/update audit trail is resolved: creator id, updater id, and their user names are
looked up from the staff/user file (SCHUSR); create and update dates/times are
converted to day/month/year for display. Cmd01 closes the popup back to the list.

Source: SXM658.RPG lines 87-92 (scan: SEL 'I' -> EXSR DSPDTL), lines 208-270 (DSPDTL:
ROYKEY chain SXMRYT; CHAIN SGMGRD 99 -> WXMGDS/YXMGNM or blanks; TBLF04 call -> YXYTYT
when TBLYN = 'Y'; YXYLVL/WXYSYL/YXYTYP/YXYCUR/WXYAMT moves; DAT507 on SXYCDT/SXYUDT;
CHAIN SCHUSR 88 -> YXYCIT; CHAIN SCHUSR 89 -> YXYUIT; EXFMT SCRN4).

---

### BR-008: 'X' Selection Returns Grade Number and Date to the Caller (Method Mode Only)

**Rule:** In method mode (flag 'M') the FIRST 'X'-marked row has its exam grade number
and effective date moved to the return parameters, the mark is cleared and the row
updated, and the program ends. In enquiry mode (flag 'I') 'X' marks are cleared without
action (the catch-all "clear any non-blank mark" branch handles them). If no row is
marked, the screen redisplays.

Source: SXM658.RPG lines 94-107 (SEL 'X' AND *IN11 -> return + END; SEL IFNE *BLANK ->
clear + update), lines 82 (N51 empty-subfile gate).

---

### BR-009: The System Date Is Resolved Once at Startup

**Rule:** At startup the module obtains the current date with century (DAT508) and
converts it to year-month-day numeric form for the status comparisons (DAT507). The
comparison date is fixed for the session; it is not re-resolved per page or action.

Source: SXM658.RPG lines 34-43 (CALL DAT508 PARM SCDATE; CALL DAT507 SCDATE
'DMY'->'YMD' -> SYSDT8).

---

### BR-010: The Module Is Read-Only

**Rule:** Every database file is opened input-only. The module writes, updates, and
deletes nothing -- its only side effects are returning parameters to a caller and
displaying screens.

Source: SXM658.RPG F-specs lines 9-16 (all file specifications end with IF = input
only).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu or calling program] --> B[SGM580 security check group SCH]
    B -- cancel code not OK --> Z[Controller ends, program not called]
    B -- OK --> C[SXM658: mode from flag, I = enquiry, M = method]
    C --> D[Resolve system date, status filter A, position on grade code]
    D --> E[Load listing: read grades, read royalty records, apply status filter]
    E --> F[SCRN1/SCRN2: royalty listing opens]
    F --> G{User action}
    G -- Cmd01 --> H[Program ends]
    G -- Edit grade code or status, Enter --> I[Validate status, reposition, reload] --> F
    G -- Enter, no changes --> K{Subfile empty?}
    K -- yes --> F
    K -- no --> L{Scan rows for marks}
    L -- I on a row --> M[Open detail popup SCRN4, return from popup] --> F
    L -- X on a row, method mode --> N[Return grade number and date via parameters, end]
    L -- X on a row, enquiry mode --> O[Clear mark, redisplay] --> F
```

Narrative:

1. The controller runs the SGM580 security check (group 'SCH', program 'SXM658',
   minimum level 1); on success it calls SXM658 with grade code 0, date 0, flag 'I'.
2. The program resolves the system date, sets the status filter to 'A', and loads the
   listing from the positioned grade code.
3. The user filters by record status, edits the start grade, marks rows: 'I' views the
   detail popup; 'X' selects (method mode only).

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Record Status field | Must be 'A', 'I', or blank | Error line shows "Please key in A=Active, I-Inactive or Blank only !"; screen redisplays without reloading |

No other validation. The "Start from Exam Grade" code is not checked for existence (a
code with no grade record simply starts the listing from the next grade; the display
field next to it shows 0). The Sel column uses check validation (invalid entries raise
the system error indicator). All reference lookups (grade description, charge type,
user names) are best-effort blanks.

---

## 7. Data Entities

### Exam Royalty (SXMRYT)

**Purpose:** The central data store: one record per royalty rate entry, keyed by exam
grade number + effective (start) date. Fields provable from this module's source:
grade number (SXYGRN/SXMGNU), effective start date (SXYEDT), effective end date (SXYNDT,
zero = open-ended), royalty rate/amount (SXYAMT), syllabus character (SXYSYL), charge
type (SXYTYP), currency (SXYCUR), grade level (SXYLVL), create id/date/time (SXYCID/
SXYCDT/SXYCTI), update id/date/time (SXYUID/SXYUDT/SXYUTI). Full physical layout:
Unable to determine from source code (file source is not staged).

### Exam Grade Master Listing (SGMGRDL1)

**Purpose:** Exam grade master used for sequential listing: grade number (SXMGNU) and
grade description (SXMGDS/SXMGNM). Read sequentially from the positioned grade code.
Full layout: Unable to determine from source code.

### Exam Grade Master (SGMGRD)

**Purpose:** Grade master keyed by grade number; supplies the description shown in the
detail popup (blank when the grade record is missing). Full layout: Unable to determine
from source code.

### Staff/User File (SCHUSR)

**Purpose:** Resolves user ids to names (SCHNAM) for the create/update audit trail on
the detail popup. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM658CL | Controller (SGM580 check + launch with grade 0 / date 0 / flag 'I') | This module |
| SXM658 | Main enquiry program | This module |
| SGM580 | Shared security check (called by the controller) | Available |
| DAT508 | Retrieve current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (CTLSRC) |
| TBLF04 | Shared table lookup (charge type description) | Available (MMSRC; staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMRYT | Read (SETLL/READE per grade; chain on grade + date) | Primary entity; definition not staged |
| SGMGRDL1 | Read (SETLL + sequential READ from grade code) | Listing driver; definition not staged |
| SGMGRD | Read (chain by grade number) | Detail-popup description; definition not staged |
| SCHUSR | Read (chain by user id) | Audit-trail names; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header/footer; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 in the controller: group 'SCH', program 'SXM658', minimum level 1; cancel code must be 'OK' or the program is not called |
| Access level | Controlled by the user's level against SXM658 within group 'SCH' |
| Write authority | None -- the module only reads |
| Delete | No delete function |
| Selection authority | The 'X' return action works only in method mode (flag 'M'); the menu path disables it |

---

## 10. Error Messages

| Code | Text | Trigger |
|---|---|---|
| 01 | Please key in A=Active, I-Inactive or Blank only ! | Record Status field holds a character other than A, I, or blank |

The message displays on the 60-character red error line at row 22 of the list screen
(SCRN3 overlay). No other messages are defined. File-level or message-queue errors would
fall through to operating system default handling: Unable to determine from source code
(no monitoring is coded).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Active filter is one-sided | Under 'A', only expired records (end date before today) are hidden; future-dated records are still listed because the not-yet-started check is commented out in the staged source (marker 22036). | BR-004 |
| Detail screen grade-code field never populated | The detail popup's "Exam Grade Code" display field (YXYGRD) has no value moved into it in the staged source -- it always shows zero. | BR-007 |
| Charge-type table lookup uses a quoted literal | The TBLF04 call passes the literal text SXYTYP as the table name (quoted move), not the field's runtime value; the charge-type description may therefore never resolve. Whether production behaves this way: Unable to determine from source code. | BR-007 |
| Primary file definitions missing | SXMRYT, SGMGRDL1, SGMGRD are not staged; complete layouts and keys cannot be confirmed. | BR-004 to BR-007 |
| Subfile capacity vs record volume | The loader writes every matching record with no page-cap in code; the subfile holds 14 rows. If more than 14 records match from the start point, behaviour at the write boundary is not coded: Unable to determine from source code. The overlay shows "Roll Keys to Page" text but no roll key is declared in the staged screen file. | BR-006 |
| Zero end-date display | Records with an open-ended end date show '99999999' in the raw comparison field; the displayed (converted) end date shows the conversion of zero: Unable to determine from source code how DAT507 renders it. | BR-004, BR-005 |

---

## 12. Considerations for Modernisation

1. **Decide the Active-filter intent**: reinstate or remove the commented-out
   not-yet-started check (22036) so 'A' means what users expect.
2. **Fix the charge-type lookup**: the quoted 'SXYTYP' literal should almost certainly
   be the field value; verify against the live system.
3. **Populate the detail-screen grade code** (YXYGRD) or remove the field.
4. **Bound the listing load**: add explicit paging or a row cap instead of relying on
   subfile capacity; declare the roll keys the overlay text advertises.
5. **Recover the file definitions** (SXMRYT, SGMGRDL1, SGMGRD) from the live system
   before migration.
6. **Replace shared date utilities** (DAT508, DAT507) with native IBM i RPG IV date
   handling.

---

*End of SXM658 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658FM.DSPF*
*Business rules traced to local staged source: SXM658.RPG, SXM658CL.CLP, SXM658FM.DSPF, plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS (SCHUSR.pf, MENUCTL.pf, DAT508.rpg, TBLF04.rpg)*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S453 document set (S-No 453 -> 490) per rule 10.1, December 2026*

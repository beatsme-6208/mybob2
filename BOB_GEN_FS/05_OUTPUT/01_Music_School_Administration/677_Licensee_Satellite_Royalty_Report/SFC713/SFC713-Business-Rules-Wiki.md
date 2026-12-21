# Licensee/Satellite Royalty Report

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business behaviour of the
**Licensee/Satellite Royalty Report** module (menu S677). The module is an
interactive selection screen for one of six royalty reports covering a single
Licensee/Satellite (franchise) and one royalty-processing year/month. On
acceptance the screen calls the report producer **SFC714CL** synchronously, in
the same interactive job. SFC714CL is **not staged**: the report content,
layout and file selection are "Unable to determine from source code."

The content is derived strictly from the staged source:

- `SFC713CL.CLP` (controller, 31 lines)
- `SFC713.RPG` (selection screen program, 173 lines, 47 column-7 comment
  lines, 0 column-7 change-dash lines)
- `SFC713FM.DSPF` (display file, 83 lines, 1 record format: SCRN1)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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
13. Modification History

## 1. System Overview

Licensees and Satellites are franchised music-school operations whose royalty
payments are processed monthly by the franchise (SFC) part of the system. This
module is the print-request front end for their royalty reports. The user
enters:

- **Royalty Processing Yr/Mth** (YYYYMM) -- the royalty month to report on;
- **Licensee/Satellite Id** (1-3 digit franchise id) -- the franchise;
- **Report Type** (1-6):
  1. Royalty By Classes Detail
  2. Royalty By Course Listing
  3. Royalty By Location By Base (Summary)
  4. Royalty By Location By Item Yr/Mth (Summary)
  5. Royalty By Class#, Item Yr/Mth          (legend visible only when allowed)
  6. Royalty By Satellite Course Listing     (legend visible only when allowed)

Report types 5 and 6 exist for franchise "100": their on-screen legend lines
appear only when the current user has a royalty record for franchise id 100 in
the royalty file SFRUAL (program comment: "Allow to print Royalty By Satellite
Course Listing").

The panel validates the entry and, on F7 (Cmd 07 = Accept), calls SFC714CL
with the franchise id, the year/month and the report type; the program then
ends. One accepted request per invocation -- there is no loop back after the
report call. Nothing is printed or spooled by this program itself: the printed
output is entirely SFC714CL's responsibility, and its source is not staged
("Unable to determine from source code.").

The module writes no files. It is read-only plus one outbound call.

| Program | Type | Purpose |
|---|---|---|
| SFC713CL | CL controller | Standard school-user access check (SGM580, group 'SCH', min level 1, program name 'SFC713'); calls SFC713 in-job. No batch job is submitted |
| SFC713 | Interactive RPG | One selection screen (SCRN1): collect and validate franchise, Yr/Mth, report type; call SFC714CL on accept |
| SFC713FM | Display file | The selection screen |
| SFC714CL | Report producer (called in-job) | Source not staged: report generation, output and file scope are Unable to determine from source code |

## 2. How to Access This Module

The module is offered as menu option "Licensee/Satellite Royalty Report" (S No
677) in the Music School Administration menu (source: module table derived from
Menu and Programs - 16122026 SCH_Fritz.csv; exact menu number not confirmed
from source). The menu calls the controller `SFC713CL`.

**Controller-level access check:** the controller retrieves the signed-on user
profile and calls the shared check program `SGM580` with user group `'SCH'`,
minimum access level `1`, program name `'SFC713'`. If the check does not
return 'OK' the controller ends immediately -- the user never sees the screen.
There is no password-prompt ('AP') variant in this controller. The PRGNM value
'SFC713' matches the called program exactly (no cross-naming quirk).

## 3. User Stories

Full stories (with acceptance criteria) are in SFC713-User-Stories.md and are
embedded verbatim in the Complete Functional Specification (section 9).

| Story | Title | Business rules |
|---|---|---|
| US-01 | Open the royalty report screen as an authorised school user | BR-001, BR-002 |
| US-02 | Choose a Licensee/Satellite I am entitled to | BR-004, BR-005, BR-006 |
| US-03 | Choose the royalty month to report on | BR-007, BR-008 |
| US-04 | Choose one of the six royalty report types | BR-009, BR-010 |
| US-05 | See satellite-course options only when entitled | BR-003 |
| US-06 | Accept and get the report produced | BR-011, BR-012 |
| US-07 | Leave the screen cleanly, or refresh it | BR-013 |

## 4. Business Rules

### BR-001 -- Entry is allowed only to authorised school users

The controller calls the shared authority program `SGM580` with user group
'SCH' (school user), the signed-on profile, minimum access level 1, and
program name 'SFC713'. The check verifies the user exists in the school user
master, has a school access level, and that the level meets the program's own
required level; any failure shows the check program's own message and the
controller exits without running the screen (SFC713CL.CLP lines 20-23;
SGM580.rpg source, available in _SUBPROGRAMS).

### BR-002 -- The internal user number is the identity carried into the screen

`SGM580` returns the internal school user number (the user master record
number) in parameter 4; the controller passes it to `SFC713` as its only
parameter (`INNUMB`). Every franchise-access check on the screen is keyed by
this user number -- a user can only work with franchises that have royalty
records allocated to that user number (SFC713CL.CLP lines 21, 29;
SFC713.RPG lines 30-31; SGM580.rpg lines 33-41, 62-64).

### BR-003 -- Report types 5 and 6 are unlocked by a "franchise 100" royalty record

At program start the royalty file `SFRUAL` is chained with key (user number,
franchise id 100). When that record exists, internal flag 17 turns on: the two
legend lines "5. Royalty By Class#, Item Yr/Mth" and "6. Royalty By Satellite
Course Listing" become visible on the screen, and report-type validation runs
through the "flag 17 on" branch. When the record does not exist, the two
legend lines stay hidden (SFC713.RPG lines 33-36, 47-50; SFC713FM.DSPF lines
79-83). Note the caveat in BR-009: validation still accepts 5 or 6 when the
flag is off.

### BR-004 -- A Licensee/Satellite Id must be entered

A zero (blank) franchise id is rejected with "Franchise ID cannot be zero !"
and the field is highlighted for re-entry (SFC713.RPG lines 98-101).

### BR-005 -- The franchise must be allocated to the user's royalty records

With a non-zero franchise id, the royalty file `SFRUAL` is chained by
(user number, franchise id). No record means the user is not entitled to that
franchise: "You are not authorised to access this Id.Pls check." is shown and
the field is highlighted (SFC713.RPG lines 102-109). The exact record layout
of SFRUAL is not staged -- "Unable to determine from source code." beyond the
chained key.

### BR-006 -- The franchise must exist in the franchise master

The franchise id is then chained in the franchise master `SFCMST`. A miss is
rejected with "Franchise ID doest not exist,pls check !" (sic, verbatim) and
the franchise-name display is cleared. A hit makes the franchise description
(`SFFRDS`, 40 characters) appear beside the id in pink -- the display field
shares the name of the field read from SFCMST; the master file layout itself
is not staged (SFC713.RPG lines 111-117; SFC713FM.DSPF lines 70-76).

### BR-007 -- The royalty month is mandatory

A blank (zero) "Royalty Processing Yr/Mth" is rejected with "Royalty
Processing Yr/Mth must not be blank !" and the field is highlighted
(SFC713.RPG lines 76-80).

### BR-008 -- Only the month part of the year/month is validated

The last two digits (the MM part) must be 1-12: greater than 12 gives "Month
cannot be greater than 12 !", zero gives "Month cannot be equal to 0 !". The
year part is never checked (any 4-digit year passes, including 0000), the
value is not proven to be a real calendar date through a date service, and
**future months are accepted** -- unlike the sibling programs SFC712 and
SFC703, this screen has no "not allow for future month" check. What SFC714CL
does with a future or impossible year is "Unable to determine from source
code." (SFC713.RPG lines 84-96; compare the staged SFC712.RPG/SFC703.RPG
message lists).

### BR-009 -- Report Type is mandatory and must be 1 to 6

Blank (zero) report type gives "Report Type must not be blank !". The allowed
set is exactly {1,2,3,4,5,6} on either availability branch: when franchise-100
availability is off, any other value gives "Report Type must be 1 to 6 only !"
(ERR,3); when it is on, out-of-range values give the same text through ERR,8.
Because both branches allow the identical set, types 5 and 6 also pass
validation when their legend lines are hidden -- visibility is cosmetic only
(SFC713.RPG lines 119-145).

### BR-010 -- Validation runs on every pass except the F1 exit

After each screen return the program resets the error line and indicators
21-27, honours F1, then validates Yr/Mth, franchise and report type in that
order -- regardless of which key (Enter, F2, F3, F5, F9) was pressed. So even
a "refresh" press surfaces the first failed rule's message, and the user can
never see a clean re-display of an invalid form (SFC713.RPG lines 70-145).

### BR-011 -- F7 (Cmd 07) is the only action key; it calls the report producer in-job

With all checks passed, pressing F7 copies the franchise id to a 3-character
field and the Yr/Mth to a 6-character field and calls `SFC714CL` with
(franchise id, year/month, report type). Any other key simply re-displays the
screen. There is no loop after the call -- one accepted request per screen
run (SFC713.RPG lines 147-162). What SFC714CL then does (spooled output,
further batch submission, spool file names) is "Unable to determine from
source code." -- the member is not staged.

### BR-012 -- No batch job is submitted by this module's controller

`SFC713CL` contains no SBMJOB, no job-queue lookup, no MSGJOBQ confirmation
and no work-member handling: the whole module runs inside the interactive job,
and the report call is a plain in-job CALL. This differs from the family of
report controllers (e.g. SPM122CL) that schedule a JQ batch job. Whether
SFC714CL internally submits a batch job cannot be verified from staged source.

### BR-013 -- F1 (Cmd 01 = Return) leaves immediately, without validation

F1 jumps straight to program end: no validation, no message, no report call.
The controller then just ends. F2/F3/F5/F9 are enabled function keys but have
no program logic -- they fall into the validate-and-redisplay loop. The screen
also defines roll-up/roll-down keys ("Roll keys To Page") although the display
file has only the one format and the program never acts on roll keys
(SFC713.RPG line 74; SFC713FM.DSPF lines 9-20, 34, 45, 48).

### BR-014 -- Screen identity comes from shared tables and system date

The control-centre caption (CTLCTR) and footer legend (CTLSCR) are taken from
MENUCTL record 1; the 56+2 character title is hard-coded on the form ("SFC713"
at top-left, "Licensee/Satellite Royalty Report" at row 2). The date shown is
the system date **with century** (from utility DAT508, which reads the system
date record INVDAT record 1), displayed dd/mm/yyyy; the clock uses the display
file TIME built-in (SFC713.RPG lines 54-59; SFC713FM.DSPF lines 22-44).

### BR-015 -- The module is read-only

No file is written or updated by SFC713: SFCMST, SFRUAL and MENUCTL are all
input-only (F-specs "IF E"), and the display file is the only output device.
The only external effect is the CALL of SFC714CL (SFC713.RPG lines 16-19).

## 5. Process Flow

1. Menu option (S No 677) calls `SFC713CL`.
2. Controller: RTVUSRPRF -> CALL SGM580 ('SCH', min level 1, PRGNM 'SFC713');
   not 'OK' -> exit.
3. CALL `SFC713` passing the internal user number.
4. Start-up: franchise-100 availability test (SFRUAL key user+100 -> flag 17);
   zero-franchise prefetch of SFCMST (result unused); MENUCTL record 1
   captions; DAT508 system date; current-YM derivation (dead code, unused).
5. Screen loop (SCRN1): F1 exits. Any other key validates: Yr/Mth required ->
   month 1-12 -> franchise non-zero -> SFRUAL entitlement -> SFCMST existence
   -> report type required -> report type 1-6. Failures show one error line
   and re-display.
6. F7 with all checks clean: CALL `SFC714CL` (franchise id char 3, YYYYMM char
   6, report type) in-job; program ends (LR on).

```mermaid
flowchart TD
  A[Menu option S677] --> B[Controller SFC713CL]
  B --> C{SGM580 check group SCH level 1 PRGNM SFC713}
  C -->|not OK| Z[Exit no screen]
  C -->|OK| D[CALL SFC713 with internal user number]
  D --> E{SFRUAL record user and franchise 100 exists}
  E -->|yes| F[Flag 17 on -- options 5 and 6 legends shown]
  E -->|no| G[Options 5 and 6 legends hidden]
  F --> H[Screen loop SCRN1]
  G --> H
  H --> I{Key pressed}
  I -->|F1 Return| Y[End program no message]
  I -->|Enter F2 F3 F5 F9| J{Yr-Mth month range franchise entitlement franchise exists report type 1 to 6}
  J -->|first failure| K[Show error line and highlight field]
  K --> H
  J -->|all pass| H
  I -->|F7 Accept| L[CALL SFC714CL in-job with franchise and Yr-Mth and type]
  L --> Y
```

## 6. Validation Rules

Order of evaluation on each screen pass (first failure wins, then re-display):

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Royalty Processing Yr/Mth | not zero | ERR,1 / ind 21 |
| V2 | Yr/Mth month part (last 2 digits) | not greater than 12 | ERR,4 / ind 21 |
| V3 | Yr/Mth month part | not equal to 0 | ERR,5 / ind 21 |
| V4 | Licensee/Satellite Id | not zero | ERR,6 / ind 23 |
| V5 | Licensee/Satellite Id | SFRUAL record (user number, id) must exist | ERR,9 / ind 23 |
| V6 | Licensee/Satellite Id | must exist in SFCMST (else name cleared) | ERR,7 / ind 23 |
| V7 | Report Type | not zero | ERR,2 / ind 22 |
| V8 | Report Type, availability flag OFF | must be one of 1,2,3,4,5,6 | ERR,3 / ind 22 |
| V9 | Report Type, availability flag ON | must be 1..6 (same set) | ERR,8 / ind 22 |

Not validated anywhere: the year part of Yr/Mth (any value), future months,
whether the month has any royalty data at all, and the combination of a hidden
option (5/6) with an unauthorised user (see BR-003/BR-009 caveats).

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| School user (identity + access level) | MENUPRF / SCHUSR / SCHUAL / SCHPAL (all inside SGM580) | Authorisation at entry; supplies the internal user number |
| Franchise (Licensee/Satellite) | SFCMST (layout not staged) | Existence check + franchise description on screen |
| Franchise royalty record | SFRUAL (layout not staged) | Per-user franchise entitlement; the (user, 100) record unlocks report types 5/6 |
| Menu control | MENUCTL (record 1) | Screen header/footer captions |
| System date | INVDAT record 1 (via DAT508) | Display date with century |
| Report request | logical: (franchise id, YYYYMM, report type) -> SFC714CL | The hand-off; SFC714CL not staged |
| Screen file | SFC713FM | SCRN1 (DSPF, not an entity) |

Field-level detail is in the functional specification, sections 12 and 9A.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | Out (CALL, via CLP) | School-user authority gate; returns internal user number |
| SFC714CL | Out (CALL, in-job, from RPG) | The royalty report producer; **not staged** -- behaviour Unable to determine from source code |
| DAT508 | Out (CALL) | System date with century (itself uses INVDAT, DAT505, DATCHG) |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL, INVDAT | Read indirectly (inside SGM580 / DAT508) | Identity, authority, system date |
| No SBMJOB / MSGJOBQ / OPTIONS lookup | -- | The module never submits a batch job from the staged code |

## 9. Security and Authorization

- **Entry gate:** standard SGM580 school-user check, group 'SCH', minimum
  level 1, PRGNM 'SFC713' (exact match with the program name). Failure is
  presented by SGM580 itself; the controller silently ends.
- **Identity hand-off:** SGM580 returns the internal user number; SFC713
  receives it as its only parameter and keys all entitlement checks with it.
  A signed-on profile without a MENUPRF record never reaches the screen
  (SGM580 reports "School User not exist !").
- **Franchise-level control:** the entered franchise must appear in the user's
  SFRUAL royalty records (ERR,9 "You are not authorised to access this Id.")
  and in the franchise master SFCMST (ERR,7). This is the module's only
  data-scope control.
- **Weak spot:** availability of report types 5/6 (the franchise-100 record)
  is enforced on screen visibility only -- the range check accepts 5/6 for
  everyone (BR-009). Whether SFC714CL re-checks entitlement server-side is
  "Unable to determine from source code."

## 10. Error Messages

All nine messages of the in-program ERR message array (60-character lines; the
element number is the 2-digit suffix in the source tail):

| Ref | Text (verbatim from the ERR message list) |
|---|---|
| ERR,1 | Royalty Processing Yr/Mth must not be blank ! |
| ERR,2 | Report Type must not be blank ! |
| ERR,3 | Report Type must be 1 to 6 only ! |
| ERR,4 | Month cannot be greater than 12 ! |
| ERR,5 | Month cannot be equal to 0 ! |
| ERR,6 | Franchise ID cannot be zero ! |
| ERR,7 | Franchise ID doest not exist,pls check ! |
| ERR,8 | Report Type must be 1 to 6 only ! |
| ERR,9 | You are not authorised to access this Id.Pls check. |

Notes: ERR,3 and ERR,8 carry identical text on the two mutually-exclusive
availability branches; ERR,7 contains the source typos "doest"/"pls". The
message array is declared with 15 elements; only elements 1-9 are populated
and used.

## 11. Known Gaps and Business Risks

1. **SFC714CL not staged** -- the report half of the module (selection logic,
   print layout, any server-side entitlement re-check, any batch submission)
   is entirely "Unable to determine from source code."
2. **SFCMST and SFRUAL layouts not staged** -- field semantics beyond the
   chained keys (e.g. SFFRDS as the franchise description source, SFRUAL key
   completeness) are inferred from usage, not proven from DDS.
3. **Satellite-course gate is cosmetic** -- report types 5/6 are accepted by
   validation even when their legends are hidden (BR-009). An unauthorised
   but knowledgeable user can request type 5/6; safety then depends entirely
   on unstaged SFC714CL code.
4. **No future-month or real-date validation of Yr/Mth** (BR-008) -- unlike
   siblings SFC712/SFC703; a typo year (e.g. 201613 is blocked, 999912 is not)
   reaches the report producer.
5. **No royalty-data existence check for the chosen month** -- the user can
   request an empty report; behaviour "Unable to determine from source code."
6. Dead artifacts in the RPG: unused SDS fields QPROG/QPARMS/QJOBN/QUSER,
   unused HAVREC, an unused current-month derivation whose arithmetic does not
   even produce YYYYMM from the ddmm-yyyy screen date, an unused RTRKEY key
   list, and a start-up SFCMST chain with FID=0 whose result is never checked
   (functional specification section 23).
7. **One request per run** -- after F7 the program ends; producing reports for
   several franchises means repeating the whole screen (by design or accident:
   Unable to determine from source code.).

## 12. Considerations for Modernisation

- Replace the (user, franchise) SFRUAL existence test with an explicit
  entitlement service call, and enforce the satellite-course option (5/6) in
  the service layer, not by screen legend visibility.
- Validate Yr/Mth as a real YYYYMM and bound it (not future, sane year range)
  the way SFC712/SFC703 do.
- Keep the synchronous in-job production pattern only if reports are short;
  otherwise move production to a submitted job with confirmation (family
  SBMJOB + MSGJOBQ pattern).
- The nine error texts map 1:1 to field rules today -- a straightforward port
  to message files; fix the "doest"/"pls" typos at that time.

## 13. Modification History

Source header history (H-spec comments, verbatim dates):

| Date (as written) | By | Change |
|---|---|---|
| 31 Jan 2011 | TEECH | Written: "Print Licensee/Satellite Royalty Listig" (sic) |
| 10 Aug 2011 | TeeCH | "To include Book Used in the lisitng" (sic) -- not observable in this selection program |
| 040615 | TAYLH | Change Screen Layout |
| 160615 | (no name) | Add Satellite Course listing (matches the 5-char date-marked lines: KUAL/ZFID klist, N17/17 validation branches, DSPF option-6 legend) |
| 150616 | (no name) | Add report By Class#, Item Mth (matches the 15066-marked OREQ 5 / OREQ 6 lines) |

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC713CL.CLP 31 lines, SFC713.RPG 173 lines, SFC713FM.DSPF 83 lines); column-7 comment rule applied (47 comment lines, 0 dash lines; all marks in columns 1-6 treated as active code). |

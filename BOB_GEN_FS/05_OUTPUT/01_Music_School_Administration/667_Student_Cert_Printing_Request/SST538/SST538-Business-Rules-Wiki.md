# Student Cert. Printing Request
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S667 | Primary Program: SST538 | Controller: SST538CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Student Cert.
Printing Request** module (menu S667). The module is a single interactive
request panel: the user chooses a certificate type, a printing month
(YYYYMM), optionally one school/store, and optionally one course unit, then
presses F7 to hand the request to the background certificate-printing worker
program **SST539**. The panel itself performs the selection and validation
only -- it prints nothing and updates no data. What SST539 actually does with
the accepted request cannot be documented from source because SST539 is not
among the staged sources ("Unable to determine from source code.").

The content is derived strictly from the staged source:

- `SST538CL.CLP` (controller, 31 lines)
- `SST538.RPG` (request panel, 280 lines)
- `SST538FM.DSPF` (display file, 68 lines, 1 record format: SCRN1)
- shared utility members used through their staged sources: `SGM580`
  (authorization), `DATE10`, `DAT507`, `SGM525`, `DAT506`, `TBLF03`, `TBLF04`
  and the table files `TBLSTR`, `TBLFLD`, `MENUCTL`, `SGMCCUL1`
  (all staged under `01_SOURCE_FILE\_SUBPROGRAMS\`).

**Source completeness:** an earlier scan flagged the 280-line RPG as possibly
truncated (no main loop spotted, "output block before calculation specs").
A full line-by-line re-read disproves this: the member contains a complete
program -- entry parameter list (line 31), screen loop `START`/`EXFMT SCRN1`
(lines 56-58), validation, the call to SST539 (line 179), the exit tag with
`SETON LR`/`RETRN` (lines 199-201), three balanced subroutines (lines
206-220, 224-240, 244-264) and the error-message table after the calculation
specs (lines 267-279). The "block before the calculations" is the error
array declaration (E-spec, line 16), which is normal OPM spec order. The
module is documented as complete.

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

Student completion certificates are produced on request through a small chain
of certificate-printing menu programs. This module is the **request panel**:
it captures *what* should be printed and hands it to a worker program.

The panel collects four criteria:

- **Certificate Type** -- one character, mandatory, must exist in the shared
  value table `SGUCTY`; typing `?` in the field opens a pick list of the
  valid types; the description of a valid type is shown beside the field.
- **Printing YYYYMM** -- the single month the request covers, mandatory,
  must form a real month and fall in the system's configured year range.
- **School/Store** -- optional 3-digit number; blank (zero) means all
  schools; an entered number must exist in the school/store table and its
  name is then shown (blank shows "ALL SCH").
- **Course Unit Code** -- optional 8-character code; blank means all course
  units (shown as "ALL CRSE"); an entered code must exist in the course-unit
  master and its own certificate type must equal the chosen type, otherwise
  the request is rejected.

On F7 (the screen legend prints "Cmd 07 = Accept") the eight values --
type, month, school number and name, course unit code, course-unit internal
number and description, plus the number passed in by the controller -- are
passed to program **SST539**; the panel is then cleared and redisplayed so
another request can be entered in the same session. F1 ("Cmd 01 = Return")
ends the program. The exact certificate-printing behaviour behind SST539 is
"Unable to determine from source code."

## 2. How to Access This Module

The module is reached from the music-school menu as option **S667** with menu
text "Student Cert. Printing Request" (exact menu number and menu file:
Unable to determine from source code.). The menu runs the controller
`SST538CL`, which performs the standard school-user authorization check and
then calls the panel `SST538`.

**Authorization call.** `SST538CL` retrieves the signed-on user profile and
calls `SGM580` (school user authority check) with system code 'SCH', minimum
level 1 and program name 'SST538'; if the reply code is not 'OK' the
controller exits immediately without showing the panel
(SST538CL.CLP lines 20-23). This is the family standard pattern (compare
S651/SPM798), not the GETUSR variant used by the IU-family controllers.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9) and in
`SST538-User-Stories.md`:

- **US-001** As a school administration user, only authorized users should
  reach the certificate-request panel.
- **US-002** As a school administration user, I want to choose a valid
  certificate type, with help picking one and its description shown back.
- **US-003** As a school administration user, I want to give the single
  printing month (YYYYMM) and have bad months rejected.
- **US-004** As a school administration user, I want to cover all schools or
  one school of my choice.
- **US-005** As a school administration user, I want to narrow the request
  to one course unit, and only if that unit belongs to the chosen
  certificate type.
- **US-006** As a school administration user, F7 should release the complete
  request to the printing system and reset the screen for the next request.
- **US-007** As a school administration user, F1 should let me leave without
  raising any request.

## 4. Business Rules

### BR-001 -- Only authorized school users may enter
The controller takes the signed-on profile (`RTVUSRPRF`) and calls `SGM580`
with system code 'SCH', minimum user level 1 and program name 'SST538'. Any
reply code other than 'OK' ends the controller before the panel is shown.
Source: SST538CL.CLP lines 20-23, 29.

### BR-002 -- The panel loops; F1 returns and F7 is the only executing key
The screen redisplay (`START` tag, `EXFMT SCRN1`) repeats after every entry
and after every accepted request. `*INKA` (F1, "Cmd 01 = Return") jumps
straight to the exit; the hand-off to the printing worker is guarded by
"if F7 was not pressed go back to the screen" (`NKG GOTO START`), so F7
("Cmd 07 = Accept", CF07) is the only key that releases a request. No other
function key is enabled (only CF01 and CF07 in the display file).
Source: SST538.RPG lines 56-67, 177-197, 199-201; SST538FM.DSPF lines 9-10,
29-31.

### BR-003 -- The certificate type is mandatory
A blank certificate type is rejected with message 07 "Certificate Type must
not be blank !" and the field is prompted (indicator 25).
Source: SST538.RPG lines 71-75.

### BR-004 -- Typing '?' in the type field opens a pick list
With the type field equal to '?', the shared table-browse utility `TBLF03`
lists the values of table `SGUCTY` and the chosen code is copied into the
field; nothing chosen leaves the field blank (which then fails BR-005). A
red '?' hint is printed on the screen next to the field.
Source: SST538.RPG lines 77-88; SST538FM.DSPF line 65.

### BR-005 -- The certificate type must exist in the SGUCTY table
The type is looked up through `TBLF04` in table `SGUCTY`; a type that is not
in the table is rejected with message 08 "Certificate Type not valid !".
When the type is valid, its 35-character description is fetched into the
pink description field beside the entry. (TBLF04 additionally supplies a
table default when the code is blank, but a blank code never reaches this
step because BR-003 rejects it first.)
Source: SST538.RPG lines 89-94 and subroutine GETTYP lines 224-240.

### BR-006 -- The printing month is required
A zero/blank printing month is rejected with the first message in the table,
whose text reads "Student YYYYMM From must not be blank !" (message 01), and
the field is prompted (indicator 26). The screen labels the field "Printing
YYYYMM" -- the message wording is a leftover from the payroll template this
program was copied from (see section 11).
Source: SST538.RPG lines 98-101; message table lines 267-279;
SST538FM.DSPF lines 36, 41.

### BR-007 -- The printing month must form a real month
The YYYYMM value is turned into the first day of that month (day 01),
converted between internal date formats with `DAT507`, and calendar-checked
with `SGM525` (which validates day-of-month including leap years). A failure
gives message 04 "Year/Month must be in YYYYMM format.".
Source: SST538.RPG lines 102-126.

### BR-008 -- The printing year must be inside the configured year range
`DAT506` compares the year of the converted month with the from-year and
to-year held in the system-options file OPTIONS (control entries 9911/9912);
out-of-range values are rejected with the utility's own message ("Year MUST
be within <from> and <to>."), indicator 26.
Source: SST538.RPG lines 127-136; DAT506.rpg lines 31-64.

### BR-009 -- One month only: there is no "month to" criterion
The screen carries exactly one month field, and the second validation block
(commented "Validate Year and month TOOM") merely re-runs the year-range
check on the same converted from-month value. The messages "Student YYYYMM
To must not be blank !" (02), "Payroll YYYYMM To must not be earlier than
YYYYMM From !" (03) and "Course Unit must not be blank !" (09) are defined
but never triggered, and the payroll wording in message 03 confirms
copy-paste residue rather than missing functionality.
Source: SST538.RPG lines 139-150 and message table lines 267-279;
SST538FM.DSPF line 36 (single month field CYYMM).

### BR-010 -- School/store is optional; zero means all schools
If the school number is zero/blank, the scope is every school: the name area
is filled with the text "ALL SCH". No further school processing happens in
that mode.
Source: SST538.RPG lines 162-164.

### BR-011 -- An entered school must exist in the school/store table
A non-zero school number is chained in `TBLSTR` (the store/school table,
keyed by store number): a hit copies the school name into the display field;
a miss is rejected with message 06 "School Selected does not exist !"
(indicator 21). The acceptance path repeats the same lookup in subroutine
CHKSTR (found -> refresh the name and release the field protection; the
repeat is redundant because the first lookup already stops bad numbers --
and its not-found branch would show the wrong text, message 01; in practice
that branch is unreachable).
Source: SST538.RPG lines 152-160, 165-167 and subroutine CHKSTR lines
206-220.

### BR-012 -- The course unit is optional; blank means all course units
A blank course-unit code sets the description area to the text "ALL CRSE"
and no unit check is performed.
Source: SST538.RPG lines 169-171.

### BR-013 -- An entered course unit must exist and match the certificate type
A non-blank course-unit code is chained in `SGMCCUL1` (a logical over the
course-unit master SGMCCU, keyed by course-unit number): a code that does
not exist is rejected with message 05 "Course Unit selected does not exist !"
(indicator 23); a code that exists must carry the same certificate type as
the one selected on the screen, otherwise message 10 "Course Unit Code not
exist for Certificate Type !" is shown (indicator 23). On a match the
course-unit description is displayed in blue, and the course unit's internal
number appears in the numeric field below (that number is also part of the
request handed to the worker program).
Source: SST538.RPG lines 173-175 and subroutine GETDSC lines 244-264;
SST538FM.DSPF lines 56-68.

### BR-014 -- F7 hands the request to the printing worker and resets the panel
With every check passed and F7 pressed, program `SST539` is called with
eight parameters: certificate type, printing month (YYYYMM), school number,
school name (possibly "ALL SCH"), course-unit code, course-unit internal
number, course-unit description (possibly "ALL CRSE") and the 5-digit number
the controller passed into this program (always 0 as staged -- the controller
never modifies it). The screen fields are then cleared and the panel
redisplays for the next request. No confirmation message is shown by this
program; the worker itself may display something but that cannot be
confirmed from source. What SST539 does with the request -- jobs, spool
files, lists -- is "Unable to determine from source code."
Source: SST538.RPG lines 177-197; SST538CL.CLP lines 8, 29.

### BR-015 -- The module changes no data; F1 leaves nothing behind
All database access in this module is read-only (menu captions from MENUCTL,
school names from TBLSTR, course-unit data from SGMCCUL1, type values through
the table utilities). The program writes no records, submits no jobs and
spools nothing itself; F1 exits with the same zero footprint. The banner and
control lines of the panel come from menu-control record 1 of MENUCTL.
Source: SST538.RPG lines 7-11, 34-36 (file declarations and MENUCTL read),
64-67, 199-201; SST538FM.DSPF lines 13, 28.

## 5. Process Flow

1. Menu option S667 runs `SST538CL`: current user retrieved, `SGM580`
   ('SCH', level 1, 'SST538'); reply not 'OK' -> exit.
2. `SST538` starts: reads the MENUCTL caption record, gets the system date
   (`DATE10`, `DAT507`), starts the clock field, then displays SCRN1.
3. F1 -> exit. Otherwise every entry runs the validation sequence:
   certificate type (blank / '?'-browse / table validity + description),
   printing month (required / real month / year range), school
   (0 = ALL SCH, else must exist in TBLSTR), course unit
   (blank = ALL CRSE, else must exist in SGMCCUL1 and match the type).
   Any failure shows its message and redisplays.
4. F7 with a clean pass -> `CALL SST539` with the eight criterion
   parameters; fields cleared; screen loops back for the next request.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S667 Student Cert Printing Request] --> B[Controller SST538CL]
  B --> C{SGM580 reply OK}
  C -->|no| X[Exit without panel]
  C -->|yes| D[Panel SST538 display SCRN1]
  D --> E{Key}
  E -->|F1 return| Z[Exit no request]
  E -->|Enter or F7| F{Certificate type blank}
  F -->|yes| M7[Message 07] --> D
  F -->|no| G{Type question mark}
  G -->|yes| H[Browse SGUCTY pick list] --> I
  G -->|no| I{Type valid in SGUCTY}
  I -->|no| M8[Message 08] --> D
  I -->|yes| J{Printing month entered}
  J -->|no| M1[Message 01] --> D
  J -->|yes| K{Real month and year inside range}
  K -->|no| M4[Message 04 or range message] --> D
  K -->|yes| L{School number entered}
  L -->|no| N[Scope ALL SCH]
  L -->|yes| O{School exists in TBLSTR}
  O -->|no| M6[Message 06] --> D
  O -->|yes| P[Show school name]
  N --> Q{Course unit entered}
  P --> Q
  Q -->|no| R[Scope ALL CRSE]
  Q -->|yes| S{Unit exists and type matches}
  S -->|missing unit| M5[Message 05] --> D
  S -->|type mismatch| M10[Message 10] --> D
  S -->|ok| T[Show unit description and number]
  R --> U{F7 accept pressed}
  T --> U
  U -->|no| D
  U -->|yes| V[CALL SST539 with all criteria]
  V --> W[Clear fields] --> D
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Certificate Type | required | msg 07 / ind 25 |
| V2 | Certificate Type | '?' opens the SGUCTY value list (TBLF03) | -- |
| V3 | Certificate Type | must exist in table SGUCTY (TBLF04) | msg 08 / ind 25 |
| V4 | Printing YYYYMM | required | msg 01 / ind 26 |
| V5 | Printing YYYYMM | must be a real month (SGM525 on the first day) | msg 04 / ind 26 |
| V6 | Printing YYYYMM | year within OPTIONS range (DAT506) | utility message / ind 26 |
| V7 | School/Store | if entered, must exist in TBLSTR | msg 06 / ind 21 |
| V8 | Course Unit Code | if entered, must exist in SGMCCUL1 | msg 05 / ind 23 |
| V9 | Course Unit Code | if entered, its certificate type must equal the selected type | msg 10 / ind 23 |

All validations run on every Enter/F7 pass in the fixed order above; the
first failure stops the pass (the screen is redisplayed with that message).

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Certificate type list | TBLFLD (table 'SGUCTY', via TBLF03/TBLF04) | Valid type codes and their descriptions |
| School/store master | TBLSTR | School number -> school name; validates an entered school |
| Course unit master | SGMCCU read through logical SGMCCUL1 | Unit description and the certificate type each unit carries |
| Menu control | MENUCTL | Screen header/control caption lines (record 1) |
| System options | OPTIONS (read inside DAT506) | Allowed year range for the printing month |
| Screen file | SST538FM | SCRN1 (DSPF) |
| Printing request | (logical) | The eight values handed to SST539 -- no physical file in this module |

Field-level detail is in the functional specification (section 12) and the
ERD document.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Staged |
|---|---|---|
| SGM580 | School user authority check (controller) | yes (_SUBPROGRAMS) |
| DATE10 | System date with century | yes (_SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | yes (_SUBPROGRAMS) |
| SGM525 | Calendar validity of the printing month | yes (_SUBPROGRAMS) |
| DAT506 | Allowed year range (reads OPTIONS) | yes (_SUBPROGRAMS) |
| TBLF03 | Value-table browse ('?' pick list on SGUCTY) | yes (_SUBPROGRAMS) |
| TBLF04 | Value-table lookup (validity + description) | yes (_SUBPROGRAMS) |
| SST539 | Certificate-printing worker -- receives the accepted request | **not staged** |

### Database Files Used

MENUCTL (captions), TBLSTR (school validation/names), SGMCCUL1 -> SGMCCU
(course units), TBLFLD via the table utilities (certificate types), OPTIONS
via DAT506 (year range), SST538FM (screen). Read-only.

## 9. Security and Authorization

- **Entry check:** SGM580 with system code 'SCH', minimum level 1 and
  program name 'SST538'; a non-'OK' reply exits silently from the controller
  (SGM580 itself is responsible for any refusal messaging).
- **Inside the panel:** there is no per-user school filter -- any authorized
  user may name any school that exists in TBLSTR (contrast the S661 panel,
  which checks the user's personal school list). Blank = all schools is
  accepted without further check; enforcement, if any, lives in SST539
  ("Unable to determine from source code.").
- IBM i object authority guards direct calls to SST538/SST538CL.

## 10. Error Messages

| Ref | Text (verbatim from the message table) | Used? |
|---|---|---|
| 01 | Student YYYYMM From must not be blank ! | yes (V4); also in the unreachable CHKSTR branch |
| 02 | Student YYYYMM To must not be blank ! | no -- dead text |
| 03 | Payroll YYYYMM To must not be earlier than YYYYMM From ! | no -- dead text, payroll residue |
| 04 | Year/Month must be in YYYYMM format. | yes (V5) |
| 05 | Course Unit selected does not exist ! | yes (V8) |
| 06 | School Selected does not exist ! | yes (V7) |
| 07 | Certificate Type must not be blank ! | yes (V1) |
| 08 | Certificate Type not valid ! | yes (V3) |
| 09 | Course Unit must not be blank ! | no -- dead text |
| 10 | Course Unit Code not exist for Certificate Type ! | yes (V9) |

`DAT506` may additionally place its own 34-character utility message ("Year
MUST be within <from> and <to>.") in the error line (V6). The error line is
displayed highlighted and blinking at row 20.

## 11. Known Gaps and Business Risks

1. **SST539 not staged (the core gap).** Everything the "printing request"
   actually triggers -- report generation, spool files, per-student
   certificates, any confirmation shown to the user -- is
   "Unable to determine from source code."
2. **Completeness verified.** The earlier "possibly truncated" scan is
   disproved (see About This Document); nothing suggests missing sections in
   the staged RPG/CLP/DSPF trio.
3. **Payroll-template residue.** Messages 02, 03 and 09 are never triggered;
   message 03 literally says "Payroll YYYYMM To ..."; message 01's wording
   ("Student YYYYMM From") does not match the screen label "Printing YYYYMM".
   The redundant second year-range check (BR-009) belongs to the same
   residue. A modern rebuild should either restore a genuine From/To month
   pair or clean the leftovers -- business intent beyond the single month
   is Unable to determine from source code.
4. **Unreachable wrong-message branch.** In CHKSTR the not-found branch
   would show message 01 instead of 06 (BR-011); unreachable today, but a
   maintenance trap if the earlier check is ever removed.
5. **No user-level school filtering and no post-accept confirmation**
   (sections 9 and BR-014) -- users get no on-screen acknowledgement that
   the request was accepted.
6. **Course unit fields inferred.** SGMCCUL1 is a logical over SGMCCU, but
   the SGMCCU physical file is not staged; the course-unit internal number
   shown on screen is inferred to come from the chained record (the RPG
   never assigns it anywhere else).
7. **Table contents not staged.** The actual SGUCTY certificate-type codes
   and the OPTIONS year-range values are data, not source --
   Unable to determine from source code.
8. **Purpose of the passed-in number unknown.** The controller passes a
   5-digit number (always 0) through to SST539; its intended use is
   Unable to determine from source code.
9. TBLSTR is the retail "MMS Store Table" reused as the school master; the
   school-name display (40 characters) is wider than the stored name (30).

## 12. Considerations for Modernisation

- The panel is a clean example of a criteria-collection screen: keep the
  four criteria and their validations, replace the hand-off by a typed
  request record/queue consumed by a printing service (today the hand-off is
  eight positional CALL parameters into an undocumented program).
- Restore an explicit "request accepted" confirmation and, ideally, a
  request-number echo -- both are missing from the interactive contract.
- Clean the payroll-residue messages and either drop the second date check
  or implement the From/To month pair the dead texts hint at (business
  decision; the current code proves single-month scope only).
- The '?' browse + value-table lookup maps directly onto a dropdown backed
  by a code table; TBLF03/TBLF04/TBLFLD can be retired together.
- Year-range validation (DAT506/OPTIONS) can become an application-level
  configuration item.

## 13. Modification History

| Date | Change |
|---|---|
| 2002-06-05 | Program written (header: SST538, "Student Certificate Printing Request", TeeCH); display file last changed 2002-07-23 (TEECH, REL-V4R4M0). |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SST538CL.CLP 31 lines, SST538.RPG 280 lines, SST538FM.DSPF 68 lines); truncation concern investigated and disproved; no commented-out active code found (no column-7 '-' lines; one commented-out file declaration, GMCCTL1, at RPG line 10). |

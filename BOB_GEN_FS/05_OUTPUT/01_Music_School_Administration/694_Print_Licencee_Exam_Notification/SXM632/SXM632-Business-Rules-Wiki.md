# Print Licencee Exam Notification
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S694 | Primary Program: SXM632 | Controller: SXM632CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Print
Licencee Exam Notification** module (menu S694). The screen combines a
selection header (examination code with its name, examination period in
YYYYMM form, and a studio number) with a scrollable list of examination
schedule records for that exam in that period. Each row shows the schedule
batch, the exam date, the centre name and the number of candidates, plus a
per-row reporting time. The operator marks rows **X** (select for printing)
or **I** (view detail), uses Cmd 02 to search an exam code, Cmd 06 to
select all rows, and Cmd 07 (F7) to accept: for every selected row the
module calls the partner print program `SXM634CL` -- synchronously, in the
user's own job -- and then ends.

The screen title in the staged display file is "Licencee Lower Grade Exam
Notification" (SXM632FM.DSPF lines 58-59) and the RPG header comment reads
"Printing of Lower Grade Exam Notification for licencee centres" (SXM632.RPG
lines 10-11).

Two source boundaries matter for this document:

1. **The display file actually referenced by the program is `SXM632FMCF`**
   (SXM632.RPG file specification, line 21), which is **not staged**. The
   staged `SXM632FM.DSPF` is a base/related version: it carries the same
   program title ('SXM632'), the same three record formats (SCRN1 main
   screen, SCRN2 subfile, SCRN3 legends) and most field names, but it
   lacks several fields the program uses (see Known Gaps). Screen-layout
   statements in this document cite the staged file and are marked
   accordingly.
2. **This program writes no business file.** The print work is delegated to
   `SXM634CL` (F7, per selected row) and the detail view to `SXM635`
   (row marked I); neither source is staged, so what they do is "Unable to
   determine from source code."

The content is derived strictly from the staged source:

- `SXM632CL.CLP` (controller, 39 lines)
- `SXM632.RPG` (interactive program, 447 lines; 151 lines are column-7 `*`
  comment lines, 0 are column-7 `-` lines -- the rest is active code)
- `SXM632FM.DSPF` (display file, 120 lines; record formats SCRN2, SCRN1,
  SCRN3)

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

Exam notifications for licensee (franchise-run) centres are prepared on one
screen that acts as a print selector:

- **Header** -- system date and system time (yellow, lines 1-2 of the
  staged DSPF) and the programme captions from the central menu control
  file.
- **Selection fields** -- Examination Code plus its description (line 4,
  description shown in pink), Examination Period in YYYYMM form (line 5,
  with the on-screen hint "( YYYYMM )"), and Studio # (line 6, added
  14/6/19).
- **Schedule list (subfile, 11 rows per page)** -- each row shows: the
  selection flag (Sel), the schedule batch number, the exam date (displayed
  D/M/YYYY), the centre name, the candidate count and the reporting time in
  minutes. Five further fields are held on each row but not displayed
  (hidden fields in the staged DSPF: school group number, school number,
  calendar edition, centre number, schedule date in internal form).
- **Selection model** -- per row, `X` = select for printing, `I` = view
  detail; Cmd 06 marks every row of the current subfile pass with a
  non-zero batch number as X; Cmd 02 searches an examination code and
  rebuilds the list; the rollup key loads the next page (only while more
  schedule records remain); a change of the exam
  code, period or studio rebuilds the list (and clears all row marks).
- **Accept** -- Cmd 07 (F7, "Cmd 07 = Accept") calls the partner print
  program once per X row, in row order, with the row's batch, the row's
  reporting time and the studio number, and then the program ends.
- **Scope guard** -- only exams whose category code is LG, LP or AT (the
  program's GRD table) may be processed; anything else is rejected with
  "Printing is only allowed for Yamaha Lower Grade Examination!".
- The module runs entirely in the interactive job: the controller contains
  no SBMJOB, so nothing here runs as a batch job.
- The module writes no business data; the only writes in the program are
  updates to its own display subfile (the SEL flags).

## 2. How to Access This Module

- Menu: S694 -- Print Licencee Exam Notification.
- The controller `SXM632CL` performs the authorization before the screen
  ever appears:
  1. `RTVUSRPRF RTNUSRPRF(&ASUSR)` retrieves the signed-on user profile
     (CLP line 26).
  2. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
     &CANCOD &STRNUM &SPELVL)` where `&MINLVL = 1` (decimal 1 0) and
     `&PRGNM = 'SXM632'` (CLP lines 9, 16, 27-28). User group **SCH**,
     minimum access level **1**, and the program name matches the program
     actually called (`SXM632`) -- there is no cross-naming quirk in this
     module.
  3. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any other result
     ends the program before SXM632 is reached (CLP line 29).
  4. `CALL PGM(SXM632) PARM(&BATCH &RTIME &STDO#)` (CLP line 37). The
     controller passes `&BATCH` (decimal 8 0, value 0), `&RTIME` (decimal
     2 0, value 0) and `&STDO#` (character 8, **no initial value -- blank**).
     The internal user number returned by SGM580 (`&INNBR`) is **not**
     passed on: the partner programs never see the operator's user number
     from this call.
  5. The former two-parameter call is preserved as a comment above the
     active call: `/** 14/6/19  CALL PGM(SXM632) PARM(&BATCH &RTIME) **/`
     (CLP line 36), replaced when the studio parameter was added.
- The RPG program runs **in the interactive job** -- the CLP contains no
  `SBMJOB` and no `MSGJOBQ`; the print program is called synchronously
  from the RPG.

## 3. User Stories

Short summary (full stories with acceptance criteria are in the companion
User Stories document):

- As an exam administrator I can open the panel only with school-user
  rights, so that only authorized staff reach it.
- As an exam administrator I can key (or search) the exam, the period and
  the studio, so that the schedule list shows exactly the sessions I need.
- As an exam administrator I see each listed schedule with its date,
  centre and candidate count, so that I know what each notification covers.
- As an exam administrator I mark rows X or I, key per-row reporting times,
  so that I control exactly what is printed and what I inspect.
- As an exam administrator I get a precise message with the offending field
  highlighted when my data is wrong, so that I correct exactly the right
  field.
- As an exam administrator I press F7 to print the selected notifications
  and the run ends, so that a print run is a deliberate, closed action.

## 4. Business Rules

### BR-01 -- Access requires a passed school-user authorization

Only a user in school-user group **SCH** with access level at least **1**
for program **SXM632** reaches the screen. The controller calls `SGM580`
with the user group, minimum level, internal user number, user level,
program name, cancel code, school number and special level; if the returned
cancel code is not `OK` the controller ends immediately.

Evidence: SXM632CL.CLP lines 9, 16, 26-29.

### BR-02 -- The module runs entirely in the interactive job

The controller calls the RPG program directly and the RPG calls the print
program directly; there is no `SBMJOB`, no job-queue option lookup and no
spooled batch anywhere in the 39-line CLP. All screen activity and every
print call happen in the user's own job.

Evidence: SXM632CL.CLP (no SBMJOB/MSGJOBQ/MENU16 anywhere).

### BR-03 -- Screen captions come from the central menu control file

At start-up the program opens `MENUCTL`, chains record 1 (no miss handler)
and closes it; the two caption fields are referenced into the screen
(`CTLCTR` top line, `CTLSCR` bottom line, both REFFLD-referenced from
MENUCTL in the staged DSPF). If record 1 is missing the captions simply
display blank and the program continues.

Evidence: SXM632.RPG lines 59-61; SXM632FM.DSPF lines 53, 106.

### BR-04 -- The header shows the system date and time

At start-up the program calls `DATE10` to obtain the system date with
century (displayed yellow on line 1 of the staged DSPF) and the time is
shown on line 2 by the display file. The same date is also converted
DMY to YMD into a working value (`CURDTE`) whose only assignment is dead
code -- nothing reads it afterwards (see Known Gaps).

Evidence: SXM632.RPG lines 64-72; SXM632FM.DSPF lines 56-65.

### BR-05 -- The examination code is mandatory and must exist

A blank exam code is rejected with error 1 ("Exam Code must not be blanks
!"). A keyed code must be found in the exam master logical file
`SGMEXML1`; on a hit the exam number, the exam name (shown in pink) and
the school base number are loaded -- the base number is stored but never
used afterwards. A missing code is rejected with error 2 ("Exam Code does
not exist, please check !"). The exam number obtained here positions the
schedule search (SETLL), so the list contents are always scoped to the
keyed exam.

Evidence: SXM632.RPG lines 138-157 (validation), 100-110 (search path),
348 (SETLL on exam number).

### BR-06 -- Cmd 02 (F2) searches the examination code

Cmd 02 calls the exam search program `SXM505` with the exam code as an
in/out parameter. If the search returns a blank code, the name is cleared
and the screen is re-issued without validation. On a hit, the exam number,
name and school base number are loaded, the subfile is cleared, and the
schedule file is repositioned and reloaded from the start of that exam
number (the NEWOPT step calls the page loader); the screen is then
re-issued. A second list-load immediately afterwards (line 113) is
commented out. The source of `SXM505` is not staged, so its selection
behaviour is "Unable to determine from source code."

Evidence: SXM632.RPG lines 95-115.

### BR-07 -- Only exams of the lower-grade family may be processed

The exam number must exist in the exam category file `SXMECA` (chain by
exam number) and the exam's category must equal one of the three codes in
the program's GRD table: **LG**, **LP**, **AT**. A missing category record
or an out-of-set category is rejected with error 8 ("Printing is only
allowed for Yamaha Lower Grade Examination!"), which is used for both
failures. The business meaning of the LP and AT codes is "Unable to
determine from source code." (the module title and screen text identify
the family as the licensee lower-grade exams).

Evidence: SXM632.RPG lines 159-178 (guard), 444-447 (GRD table).

### BR-08 -- The exam period is mandatory, a valid calendar month, and within the allowed year range

The period is keyed as YYYYMM and passes three checks:

1. A zero period is rejected with error 3 ("Exam Period must not be blank
   !").
2. The program builds the first day of the period month (YYYYMM01 in
   internal form, converted to D/M/YYYY) and calls `SGM525`, the
   calendar-validity checker (month 01-12, day within month, leap-year
   aware). An invalid month -- for example a period whose month part is
   13-99 -- is rejected with error 4 ("Exam Period not valid, please check
   !").
3. `DAT506` checks the year of the period against the system option year
   range (option records 9911/9912 of the option file). On failure the
   utility's own message ("Year MUST be within ... and ...") is displayed
   in the error line and the screen is re-issued.

Evidence: SXM632.RPG lines 182-219; SGM525.rpg lines 25-48; DAT506.rpg
lines 33-64.

### BR-09 -- The studio number is mandatory

A blank studio number is rejected with error 11 ("Please enter Studio #.")
with the studio field highlighted. This check was added on 14/6/19 together
with the studio parameter. The controller declares its studio variable
without an initial value, so every session starts with a blank studio and
the operator must always key it before anything can be accepted.

Evidence: SXM632CL.CLP lines 21, 36-37; SXM632.RPG lines 55, 222-226;
SXM632FM.DSPF lines 95-100.

### BR-10 -- The schedule list shows only listed-status schedules of the keyed exam and period at known centres

One page (up to 11 rows) is loaded by positioning the schedule logical
file `SXMSDHL2` on the exam number and reading forward. A schedule record
is listed only when all of the following hold:

- its schedule status is `S`;
- the year-month part of its schedule date equals the keyed exam period;
- its centre number is found in the centre master `SFCMST` (the centre
  description is shown on the row; a record with an unknown centre is
  skipped).

The row's candidate count is the number of candidate detail records
(`SXMSDD`) for that schedule batch whose candidate status is `S`. The
exam date is converted from internal form to D/M/YYYY for display. The
meaning of status values other than `S` (for schedules and for candidates)
is "Unable to determine from source code."

Evidence: SXM632.RPG lines 361-426 (LDSFLE subroutine), 346-357 (NEWOPT).

### BR-11 -- Per-row selection codes: X selects, I views, anything else is rejected

On each pass over the subfile, a row whose selection flag is not X, I or
blank is rejected with error 5 ("Please key in X=SELECT and I=VIEW Detail
only !"), the row is highlighted, and the subfile position is parked on
that row.

Evidence: SXM632.RPG lines 261-269; SXM632FM.DSPF lines 110-114 (legends).

### BR-12 -- A reporting time is required on selected rows and is capped at 60 minutes

For every row with a non-blank selection flag: a zero reporting time is
rejected with error 9 ("Reporting Time must not be blank !"); a reporting
time greater than 60 is rejected with error 10 ("Reporting Time must not
be longer than 60 minutes !"). In both cases the row's time field is
highlighted and the subfile position is parked on the row.

Evidence: SXM632.RPG lines 274-289; SXM632FM.DSPF lines 29-31 (row time
field and highlight).

### BR-13 -- Cmd 06 (F6) selects all rows with a non-zero batch number

Cmd 06 walks the subfile and sets the selection flag to X on every row
whose batch number is non-zero (in practice every listed row, since the
batch number is the key of each schedule record). The pass then falls
through into the normal validation -- there is no direct return to the
screen after a select-all.

Evidence: SXM632.RPG lines 120-136 (KF block falls into "Validate Input").

### BR-14 -- I (view detail) delegates to the partner detail program

A row marked I is validated (reporting time rules of BR-12), then the
program sets its option flag to 1 and calls `SXM635` with the row's batch
number, the row's reporting time (passed as 20 positions) and the studio
number. The row's selection flag is then cleared and the screen is
re-issued. The source of `SXM635` is not staged, so the detail screen it
produces is "Unable to determine from source code."

Evidence: SXM632.RPG lines 292-304.

### BR-15 -- F7 (Cmd 07, Accept) prints per selected row and then ends the program

With F7 pressed and every row valid, the program walks the subfile again
and, for every row whose selection flag is X, calls `SXM634CL` with the
row's batch number, the row's reporting time and the studio number. The
call is synchronous and happens once per selected row, in subfile order,
inside the user's job. After the walk the program ends unconditionally --
even if no row was selected. A commented-out block (lines 328-329) that
would have ended the program after the first non-X row is dead. The source
of `SXM634CL` is not staged, so the notification layout and any status or
audit updates it performs are "Unable to determine from source code." No
return value from `SXM634CL` is inspected.

Evidence: SXM632.RPG lines 313-337 (KG block), 339-341 (END tag).

### BR-16 -- Changing the search fields or paging rebuilds the list

The staged DSPF declares `CHANGE(02)` and `ROLLUP(03)` on the main record.
A change of the exam code, period or studio (indicator 02) repositions the
schedule file on the exam number and reloads the first page. The rollup key
(indicator 03) loads the **next** page of the list -- the RPG comment reads
"LOAD NEXT PAGE" and the list read advances forward -- and the key is
available only while further schedule records remain (DSPF condition N55,
set when the schedule read runs out). The current subfile position is
tracked by the subfile start record-number field (SFSTRT), set from the
subfile location at each screen issue and from the last row number after
each page load. The subfile is cleared (SFLCLR, indicator 50) before every
rebuild, so the X/I marks and the per-row reporting-time entries made on
the previous list are lost when the list is rebuilt: the operator must
re-mark rows after start-up, after Cmd 02 and after every change of exam,
period or studio.

Evidence: SXM632FM.DSPF lines 39-40, 47-50; SXM632.RPG lines 86, 90, 229-242,
346-357, 361-426.

### BR-17 -- Errors are shown in the red line with field highlighting

Every rejection loads a 60-character message from the program's message
table (11 entries, numbers 1-11) into the red error line of the bottom
record, and switches on the indicators that highlight the offending field
(exam code, exam period, studio, or the row's time). Before every screen
issue the program clears the highlight indicators (21-26) and blanks the
error line, so no stale highlight survives. The year-range failure (BR-08)
displays the 34-character message produced by `DAT506` instead of a table
entry.

Evidence: SXM632.RPG lines 83-84 (clearing), 215-219 (DAT506 message),
433-443 (message table); SXM632FM.DSPF line 116 (error line).

### BR-18 -- This program writes no business record

Every file the program opens is input-only (the display file is the only
non-disk file). The only write-family opcodes in the active code update the
program's own display subfile (the SEL flags). All persistence, if any,
happens inside `SXM634CL` or `SXM635`, whose sources are not staged.

Evidence: SXM632.RPG lines 21-28 (file specifications), zero disk-file
WRITE/UPDAT/DELET opcodes in the active code.

## 5. Process Flow

1. Controller retrieves the user profile and calls SGM580 (group SCH,
   minimum level 1, program SXM632). Cancel code other than OK ends the
   run before the screen appears.
2. Controller calls SXM632 with batch 0, reporting time 0 and a blank
   studio number.
3. SXM632 loads the MENUCTL captions, takes the system date (DATE10) and
   converts it to internal form (DAT507), positions the schedule file on
   the (initial) exam number and loads the first page of the subfile.
4. The screen is issued: exam code, exam period, studio number, and the
   schedule list (up to 11 rows: batch, exam date, centre name, candidate
   count, time).
5. Function keys: Cmd 01 (F1) ends the program. Cmd 02 (F2) runs the exam
   code search (SXM505), fills code and name, rebuilds the list and
   returns to the screen without validating. Cmd 06 (F6) marks every
   non-zero batch row X, then falls through into validation.
6. On a plain Enter (or after Cmd 06), the program validates, in order:
   exam code keyed; exam code exists; exam number has a category of LG, LP
   or AT; period keyed; period a valid calendar month (SGM525); period
   year within the option range (DAT506); studio keyed.
7. Any failure loads the error text, highlights the field, and re-issues
   the screen with the keyed data kept.
8. When the header passes: a changed field (02) clears and rebuilds the
   list and returns; the rollup key (03) loads the next page (while more
   schedule records remain) and returns; an empty subfile simply returns.
9. Otherwise the program walks the subfile rows: invalid selection code
   gives error 5; a selected row with a blank or over-60 reporting time
   gives error 9/10; a row marked I is handed to SXM635 (view detail),
   its flag cleared, and the screen is re-issued.
10. With F7 (Cmd 07) the program walks the subfile again and calls
    SXM634CL once per X row (batch, time, studio), then ends the program.

```mermaid
flowchart TD
    A[CLP: RTVUSRPRF then SGM580 auth, group SCH, level 1, program SXM632] --> B{Cancel code is OK}
    B -- no --> Z0[Exit CLP, screen never shown]
    B -- yes --> C[Call SXM632 with batch 0, time 0, studio blank]
    C --> D[Load MENUCTL captions, DATE10 date, DAT507 to YMD, position schedule file, load page]
    D --> E[Issue screen: exam code, period, studio, schedule subfile]
    E --> F{Key pressed}
    F -- Cmd 01 F1 --> Z[End program]
    F -- Cmd 02 F2 --> G[SXM505 exam search, fill code and name, rebuild list] --> E
    F -- Cmd 06 F6 --> H[Mark every non-zero batch row as X] --> J
    F -- Cmd 03 rollup --> I[Load next page, while records remain] --> E
    F -- plain Enter --> J{Exam code keyed}
    J -- no --> M1[Error 01, highlight exam code] --> E
    J -- yes --> K{Exam code found in exam master}
    K -- no --> M2[Error 02] --> E
    K -- yes --> L{Category of exam is LG, LP or AT}
    L -- no --> M3[Error 08, lower grade only] --> E
    L -- yes --> N{Period keyed, valid month, year in range}
    N -- no --> M4[Error 03, 04 or year-range message] --> E
    N -- yes --> O{Studio number keyed}
    O -- no --> M5[Error 11] --> E
    O -- yes --> P{Field changed since last pass}
    P -- yes --> Q[Reposition and reload subfile] --> E
    P -- no --> R{Subfile has rows}
    R -- no --> E
    R -- yes --> S{Each row: selection is X or I or blank}
    S -- no --> M6[Error 05 on the row] --> E
    S -- yes --> T{Selected row: time keyed and 60 or less}
    T -- no --> M7[Error 09 or 10 on the row] --> E
    T -- yes --> U{Row marked I}
    U -- yes --> V[SXM635 view detail, clear row flag] --> E
    U -- no --> W{F7 pressed}
    W -- no --> E
    W -- yes --> X[For every X row: SXM634CL print with batch, time, studio]
    X --> Z
```

## 6. Validation Rules

All header checks run on every plain-Enter pass and after Cmd 06, in the
listed order; row checks run only when the subfile is not empty (BR-11 to
BR-13). "Ind." = the screen field highlighted when the rule fails.

| # | Rule | Failure message | Ind. | Source lines |
|---|---|---|---|---|
| V01 | Exam code keyed | ERR,01 | 21 | 138-142 |
| V02 | Exam code exists in exam master | ERR,02 | 21 | 144-151 |
| V03 | Exam number exists in exam category file | ERR,08 | 21 | 159-164 |
| V04 | Exam category is LG, LP or AT | ERR,08 | 21 | 166-178 |
| V05 | Exam period keyed | ERR,03 | 22 | 182-185 |
| V06 | Period is a valid calendar month (SGM525) | ERR,04 | 22 | 201-209 |
| V07 | Period year within option year range (DAT506) | DAT506 message | 22 | 211-219 |
| V08 | Studio number keyed | ERR,11 | 23 | 222-226 |
| V09 | Row selection code is X, I or blank | ERR,05 | 23 | 261-269 |
| V10 | Reporting time keyed (selected rows) | ERR,09 | 24 | 274-281 |
| V11 | Reporting time not greater than 60 (selected rows) | ERR,10 | 24 | 283-289 |

## 7. Data Entities

| Entity (business term) | Physical/logical file | How this module uses it |
|---|---|---|
| Menu control | MENUCTL (record 1) | Read: screen captions |
| Exam master | SGMEXML1 (logical) | Read: validate exam code, get exam number, name, school base number |
| Exam category | SXMECA | Read: the lower-grade family guard (category must be LG, LP or AT) |
| Exam schedule | SXMSDHL2 (logical) | Read: the listed rows (status, batch, date, centre); positioned on exam number |
| Exam candidate | SXMSDD | Read: candidate count per schedule batch (status S only) |
| Exam centre | SFCMST | Read: validate centre number, get centre description |
| Selection subfile | SXM632FMCF (display file referenced by the RPG; not staged) with staged base SXM632FM | The panel itself: header fields plus the 11-row schedule list |
| Year range option | OPTIONX (records 9911/9912, via DAT506) | Read: the allowed year window for the exam period |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called from | Parameters (order) | Role |
|---|---|---|---|
| SGM580 | SXM632CL line 27 | user group 'SCH', user profile, min level (1), internal no, user level, program name 'SXM632', cancel code, school no, special level | School-user authorization |
| DATE10 | SXM632.RPG line 64 | system date out (with century) | System date |
| DAT507 | SXM632.RPG lines 67, 194, 388 | in-date, in-form, out-form, out-date | Date format conversion |
| SXM505 | SXM632.RPG line 97 (Cmd 02) | exam code (in/out) | Exam code search -- source not staged |
| SGM525 | SXM632.RPG line 202 | date in, flag out | Calendar-date validity |
| DAT506 | SXM632.RPG line 212 | date in, flag out, 34-char message out | Year-range check against option records 9911/9912 |
| SXM635 | SXM632.RPG line 296 (row I) | batch (8), reporting time (20 positions), studio (8) | View detail -- source not staged |
| SXM634CL | SXM632.RPG line 323 (F7, per X row) | batch (8), reporting time (full field), studio (8) | Print the exam notification -- source not staged |

### Database Files Used

See the Data Entities table in section 7. All files are opened
input-only; the module writes nothing to disk.

## 9. Security and Authorization

- Pattern: **SGM580** (the standard school-user check), called from the CLP
  before the RPG program starts.
- Parameters: user group **SCH**, user profile (RTVUSRPRF), minimum level
  **1** (decimal 1 0), internal user number (out), user level (out), program
  name **'SXM632'**, cancel code (out), school number (out), special level
  (out).
- Cross-naming quirk: **none** -- the program name passed ('SXM632') matches
  the program actually called (SXM632).
- Denial: cancel code not `OK` ends the CLP immediately; the screen is never
  shown.
- In-program: no further authorization checks. Notably, the internal user
  number obtained by SGM580 is **not** passed to SXM632 (the controller
  passes batch, time and studio instead), so the partner programs SXM635
  and SXM634CL cannot identify the operator from this call path.
- The screen carries no record-selection authorization; everything listed
  is read-only master/schedule data plus the user's own keyed input.

## 10. Error Messages

The message table (SXM632.RPG lines 433-443) declares 15 entries but
defines 11; numbers 12-15 are absent from the staged source. Texts below
are verbatim from source, including original spelling and punctuation.

| # | Message (verbatim) | Status | Used at (RPG line) |
|---|---|---|---|
| 01 | Exam Code must not be blanks ! | ACTIVE | 140 |
| 02 | Exam Code does not exist, please check ! | ACTIVE | 148 |
| 03 | Exam Period must not be blank ! | ACTIVE | 183 |
| 04 | Exam Period not valid, please check ! | ACTIVE | 206 |
| 05 | Please key in X=SELECT and I=VIEW Detail only ! | ACTIVE | 264 |
| 06 | No Records available for select, please check ! | DEAD | never used |
| 07 | Please select only Lower Grade Examination ! | DEAD | never used (the category guard uses 08) |
| 08 | Printing is only allowed for Yamaha Lower Grade Examination! | ACTIVE | 161, 175 |
| 09 | Reporting Time must not be blank ! | ACTIVE | 276 |
| 10 | Reporting Time must not be longer than 60 minutes ! | ACTIVE | 284 |
| 11 | Please enter Studio #. | ACTIVE | 224 |

Two messages (06, 07) are defined but never raised by the active code.

## 11. Known Gaps and Business Risks

1. **The actual display file is not staged.** The F-spec references
   `SXM632FMCF`; the staged member is `SXM632FM`. The staged file matches
   the program's three record formats, title and most fields, but the
   program also uses fields that the staged file does not define (among
   them: the exam number, exam category, batch copy, year-month copy, page
   counter, saved/current record-number fields, the table-name and
   table-value key fields, the validity flag, the two date work fields,
   the option flag, the three category work fields, the converted system
   date, and the subfile location), and the detail call passes the
   reporting time as 20 positions while the staged row field is 2
   display-digits wide. The exact layout of SXM632FMCF is "Unable to
   determine from source code."
2. **Print and detail partners are not staged.** `SXM634CL` (the F7 print
   target) and `SXM635` (the I view target) are absent from staging: the
   notification layout, any audit/status updates, and the detail screen are
   "Unable to determine from source code." No return value from SXM634CL is
   inspected, so a failed or partial print is invisible to this program.
3. **Fragile subfile walking.** All three passes (Cmd 06 select-all, the
   Enter validation pass, and the F7 print pass) iterate `1 DO SAVRRN
   XRRN`, chaining subfile rows by relative record number. The counters
   (RRN, SAVRRN) accumulate across page loads: rollup appends rows after
   the existing ones instead of replacing the page, and the subfile is
   cleared (SFLCLR, indicator 50) only at start-up, after Cmd 02 and after
   a field change. The staged base display file holds SFLSIZ 12 / SFLPAG
   11, so rows written beyond 12 by a second page load have no home under
   the staged definition; with the actual SXM632FMCF unstaged, the
   multi-page behaviour is "Unable to determine from source code."
4. **Unconditional exit after F7.** The program ends after the F7 walk
   regardless of selection state or print outcome; the operator has no
   on-screen confirmation that printing completed.
5. **Status semantics are undocumented.** Only schedule status `S` and
   candidate status `S` are listed/counted; the meaning of other status
   values is "Unable to determine from source code." (no DDS staged).
6. **Initial list content is data-dependent.** The first page load runs
   with the exam-number field at its display-file initial value (unknown --
   field defined in SXM632FMCF); what the subfile shows before the operator
   keys an exam code is "Unable to determine from source code."
7. **Dead code of note.** The converted system date (CURDTE) is computed but
   never read; the KEYFDS key list (table name / table value) is defined but
   never used; the school base number (BASE#) is loaded from the exam master
   but never used; the AR/OUT/TEE tables are declared but never referenced;
   a SETOF/READC subfile-read block is commented out (lines 252-255); an
   ELSE/GOTO-END block inside the F7 walk is commented out (lines 328-329);
   messages 06 and 07 are never raised; ERR table entries 12-15 are
   undefined.
8. **The studio parameter is always passed blank.** The CLP declares its
   studio variable without an initial value and never assigns it, so every
   session begins at the "Please enter Studio #." prompt (BR-09).
9. **Sibling drift (S695, SXM636).** The sibling "Print Licencee Exam
   Schedule" module is a different design (single batch-number screen,
   print delegated to a CLP-launched batch job SXM637); the two share the
   family conventions and the slot-2 "not exist, please check !" message
   phrasing but no detectable code copy.
10. **Staging condition.** The staged SXM632.RPG contains 25 non-ASCII
    bytes confined to the sequence-number area (columns 1-6); none affect
    the active code columns. The CLP and DSPF are clean.

## 12. Considerations for Modernisation

- Reconcile the display file naming: resolve SXM632FM vs SXM632FMCF into a
  single staged, documented definition so the screen layout is provable.
- Replace the record-number subfile walking with a plain subfile read; the
  current from/to/by pattern with a shared key field is the module's
  biggest correctness unknown.
- Pass the authorized user identity to SXM635/SXM634CL (or re-authenticate
  inside them) so print/detail activity is attributable to the operator.
- Inspect the result of the print call and surface a completion or failure
  message instead of exiting silently.
- Move the 11-message table into a proper message file and retire the dead
  entries (06, 07, 12-15).
- Remove the dead fields, tables and key list (section 11.7) and document
  the schedule/candidate status codes and the LG/LP/AT category codes in
  the data dictionary.
- Add a miss handler (or a fallback caption) for the MENUCTL chain.
- Make the studio number explicit in the controller (initial value or
  prompt) rather than relying on a blank variable.

## 13. Modification History

Evidence comes from the source headers and in-line notes (no separate
history file is staged).

| Date (as recorded) | Author (as recorded) | Change | Evidence |
|---|---|---|---|
| 23 Feb 2011 | TeeCH | Program created ("Printing of Lower Grade Exam Notification for licencee centres") | RPG lines 8-11 |
| 08 Feb 2012 | TeeCH | "Remove logic to end loop when no records being selected." | RPG lines 13-16; the commented-out subfile-read block at lines 252-255 is the preserved remnant |
| 140619 (14/6/19) | TAYLH | Add studio number parameter: CLP variable + 3rd call parameter (old 2-parameter call kept as a comment) and the "Please enter Studio #." check in the RPG | CLP lines 3, 21, 36-37; RPG lines 55, 222-226, 299, 326; DSPF lines 95-100 |

The staged display file carries WDS/PW1/UT1 re-save stamps (20190614 TAYLH;
91/05/17 VINCENT REL-R03M00; same-day QPGMR REL-R08M00) -- legacy
regeneration markers, not code changes. No further change notes are
recorded in the staged source.

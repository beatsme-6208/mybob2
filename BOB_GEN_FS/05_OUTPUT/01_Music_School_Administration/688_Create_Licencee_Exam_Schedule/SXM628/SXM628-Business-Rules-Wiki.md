# Create Licencee Exam Schedule
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S688 | Primary Program: SXM628 | Controller: SXM628CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Create
Licencee Exam Schedule** module (menu S688). The screen is a single-entry
schedule form: the operator keys (or searches) an examination centre, exam
date, exam code, a session start/end time, up to three breaks (tea break 1,
lunch, tea break 2) and up to three examiners, presses Enter, and -- when
every check passes -- presses F7 ("Cmd 07 = Grouping/Accept") to hand the
schedule to a partner program which performs the actual creation.

The screen title is "Create Licencee New Examination Schedule"
(SXM628FM.DSPF lines 29-30) and the program's own header comment reads
"To Create Licencee New Examination Schedule" (SXM628.RPG line 5).

**This program writes no business file itself.** It opens the schedule file
`RSXMSDH` (renamed logical view `SDHL3`) but contains no write or update
opcode anywhere; the actual schedule creation is delegated to `SXM629CL` on
F7. The source of `SXM629CL` is not in the staged set, so what gets written
on F7 is "Unable to determine from source code." (see section 11).

The content is derived strictly from the staged source:

- `SXM628CL.CLP` (controller, 32 lines)
- `SXM628.RPG` (interactive program, 1233 lines; 331 lines are column-7 `*`
  comment lines, 0 are column-7 `-` lines -- the rest is active code)
- `SXM628FM.DSPF` (display file, 169 lines; one record format: SCRN1)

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

Examination schedules for licensee (franchise-run) schools are created on
this single form. One screen entry describes one examination session in one
studio of one centre on one date, with its timing structure and its
examiners:

- **Header** -- system date and time (yellow, line 1), the programme
  captions from the central menu control file.
- **What is examined where and when** -- Examination Centre (line 3),
  Examination Date (line 4), Examination Studio (line 5, forced),
  Examination Code plus its description (line 6).
- **Timing** -- Schedule Start/End Time (line 8), Tea Break 1 start/end
  (line 10), Lunch start/end (line 12), Tea Break 2 start/end (line 14), all
  in HHMM 24-hour form.
- **Examiners** -- up to three examiner number/type/name rows (lines
  16-18). The type column shows the examiner's category from the examiner
  register; the name is resolved from the teacher master or the licensee
  teacher file depending on that type.
- **Schedule Batch Status** (line 19) is displayed blank at all times -- the
  field is initialized but never assigned anywhere in the program.
- There is **no change and no delete path** on this screen: the only write
  path is F7, which hands the data to SXM629CL.
- The operator may enter every field by hand, or use the screen's function
  keys to search: F2 for an authorised exam store, F4 for the exam code,
  F5/F6/F8 for examiner 1/2/3. (The F3 legend "Cmd 03 = Srch Studio" is
  printed on the screen, but the corresponding program code is entirely
  commented out -- F3 does nothing.)
- After a successful F7, the screen is re-issued blank so the operator can
  key the next schedule in the same run.

## 2. How to Access This Module

- Menu: S688 -- Create Licencee Exam Schedule.
- The controller `SXM628CL` performs the authorization before the screen
  ever appears:
  1. `RTVUSRPRF RTNUSRPRF(&ASUSR)` retrieves the signed-on user profile
     (CLP lines 21).
  2. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
     &CANCOD &STRNUM &SPELVL)` where `&MINLVL = 1` (decimal 1 0) and
     `&PRGNM = 'SXM628'` (CLP lines 6, 14, 22-23). User group **SCH**,
     minimum access level **1**, and the program name matches the program
     actually called (`SXM628`) -- there is no cross-naming quirk in this
     module.
  3. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any other result
     ends the program before SXM628 is reached (CLP line 24).
  4. `CALL PGM(SXM628) PARM(&INNBR &ES#)` (CLP line 30). The internal user
     number returned by SGM580 is the only parameter the RPG program uses;
     `&ES#` is declared in the CLP without an initial value and the
     corresponding RPG parameter is never referenced -- dead.
- The RPG program runs **in the interactive job** -- the CLP contains no
  `SBMJOB`; nothing in this module runs as a batch job.

## 3. User Stories

Short summary (full stories with acceptance criteria are in the companion
User Stories document):

- As an exam administrator I can create a licensee examination schedule, so
  that an exam session is bookable with a centre, date, time structure and
  named examiners.
- As an exam administrator I get search assists (exam store, exam code,
  examiner), so that I do not have to remember internal numbers.
- As an exam administrator I am stopped -- with a precise message -- when
  the data is wrong, a schedule already overlaps, an examiner is missing,
  unauthorized, duplicated or already booked in another school, so that the
  schedule file stays clean.
- As an exam administrator I can schedule several sessions back to back:
  after an accepted schedule the screen blanks out for the next one.

## 4. Business Rules

### BR-01 -- Access requires a passed school-user authorization

Only a user in school-user group **SCH** with access level at least **1**
for program **SXM628** reaches the screen. The controller calls `SGM580`
with the user group, minimum level, internal user number, user level,
program name, cancel code, school number and special level; if the returned
cancel code is not `OK` the program ends.

Evidence: SXM628CL.CLP lines 6, 14, 21-24.

### BR-02 -- The module runs in the interactive job

The controller calls the RPG program directly; there is no `SBMJOB` and no
spooled output. All screen activity and the F7 hand-off happen in the user's
job.

Evidence: SXM628CL.CLP lines 30-31 (no SBMJOB anywhere in the 32-line CLP).

### BR-03 -- Screen captions come from the central menu control file

At start-up the program chains record 1 of `MENUCTL` to load the top and
bottom caption lines (`CTLCTR` at line 1 col 18, `CTLSCR` at line 21 col 2,
both `REFFLD`-referenced from MENUCTL). There is **no miss handler** on the
chain: if record 1 is missing the captions simply display blank and the
program continues -- it never exits on this condition.

Evidence: SXM628.RPG line 42; SXM628FM.DSPF lines 26-33.

### BR-04 -- The header shows the system date and time

At start-up the program calls `DATE10` to obtain the system date with
century (displayed yellow on line 1, `EDTWRD('  /  /    ')`) and takes the
system time with the `TIME` opcode (line 2, yellow). The same date is also
converted (DMY to YMD) into the working value `CURYMD` -- a conversion whose
only remaining consumer is dead code (see section 11).

Evidence: SXM628.RPG lines 46-56; SXM628FM.DSPF lines 38-46.

### BR-05 -- The examination centre is mandatory and must exist

The centre number is required; a blank/zero centre is rejected with error 1
("Examination Centre cannot be blank !"). A non-blank centre must be found
in the examination centre master `SFCMST`; the centre description is shown
in blue next to the number, and a missing centre is rejected with error 2
("Examination Centre not found, please check !").

Evidence: SXM628.RPG lines 326-338; SXM628FM.DSPF lines 74-78, 145.

### BR-06 -- The studio is forced to be the same as the centre

The studio number and its description are always set equal to the centre
number and centre description; the operator cannot key a different studio.
The old "search studio" path (screen legend "Cmd 03 = Srch Studio") is
entirely commented out, including the calls to `SXM533` and the lookups in
the studio files -- F3 does nothing, yet its legend is still printed on the
screen.

Evidence: SXM628.RPG lines 340-343 (force), lines 135-160 (commented-out
search block); SXM628FM.DSPF lines 83-86, 147.

### BR-07 -- The exam date is mandatory, must be a real calendar date, and must pass the system date check

Three consecutive checks on the keyed date (DD/MM/YYYY display form):

1. Zero date is rejected with error 3 ("Schedule Date cannot be blank !").
2. `SGM525` is called with the date; it returns flag `Y` when the date is
   not a valid calendar date (month not 01-12, or day not 1 to the maximum
   days of that month with leap years handled), which is rejected with error
   4 ("Invalid Date keyed in !"). `SGM525` is a format/validity checker --
   it does not compare the date against today.
3. `SST510` is called with the date and returns a flag plus a 40-character
   message; when the flag is `Y` the program displays SST510's own message
   in the error line. The exact restriction SST510 enforces is "Unable to
   determine from source code." (the staged copy of SST510 is a placeholder
   stub).

The passed-date rejection that used to exist here ("Schedule for passed
date is not allowed !", error 25) is commented out with the note
"Allow user input passed date TAYLH 4/12/03" -- back-dated schedules are
therefore accepted by this screen.

Evidence: SXM628.RPG lines 347-372 (checks), 383-390 (commented-out
passed-date check); SGM525.RPG lines 25-48 (date validity algorithm).

### BR-08 -- The exam code is mandatory and must exist

A blank exam code is rejected with error 7 ("Examination Code must not be
blank !"). A keyed code must be found in the exam master logical file
`SGMEXML1`; the exam number and exam name are then carried forward and the
name is shown in pink next to the code. A missing code is rejected with
error 8 ("Examination Code not found, please check !"). A commented-out
block that used to block fundamental exams (error 29) is dead -- see
section 11.

Evidence: SXM628.RPG lines 416-443 (checks), 426-435 (commented-out
fundamental-exam block).

### BR-09 -- No overlapping schedule may already exist for the same exam, centre and date

Before timing validation, the program positions to the schedule logical
file `SXMSDHL2` on the key (exam number, centre number, schedule YMD,
studio number) and reads forward. Every record whose status is `V` is
skipped; any other record whose session window overlaps the keyed window
(start-to-start / end-to-end containment or crossing in either direction)
is rejected with error 26 ("Duplicate Schedule for same school/studio,
please check !"), highlighting the centre, date, studio, exam and start-time
fields.

Source-observable risk: the read loop has no end condition short of end-of-
file and no re-filter on the key, so records of **other dates, exams or
centres** that merely overlap in clock time can also trigger error 26.

Evidence: SXM628.RPG lines 90-94 (key), 445-481 (loop).

### BR-10 -- Session start and end times are mandatory, in range, and in order

Start time zero is rejected with error 9; end time zero with error 10. Each
time must be in the range 0000-2359 with minutes 00-59 (violations give
error 18 "Invalid Time entered !"). The start time must be strictly before
the end time, else error 11 ("Schedule End Time must be later than Start
Time !").

Evidence: SXM628.RPG lines 483-533.

### BR-11 -- Tea Break 1 rules

- Enter start only, or end only: rejected with error 18 (partial entry).
- Start time, when present, must be in range with valid minutes (error 18).
- When present, the tea break 1 start must fall **strictly inside** the
  session (after session start and before session end); otherwise error 22
  ("The timing keyed in is out of range, please check !").
- Start present with end zero: rejected with error 13.
- End time, when present, must be in range with valid minutes (error 18).
- End must be strictly after the tea break 1 start (error 14 "Tea Break End
  Time must be later than Start Time !").
- End must be before the session end (error 22).

Evidence: SXM628.RPG lines 535-606.

### BR-12 -- Lunch break rules (with one missing check)

- Enter end only (start zero, end non-zero): rejected with error 18.
- Start time, when present: must be in range with valid minutes (error 18);
  must not be before the session start (error 22); must be after the tea
  break 1 end (error 22); must be before the session end (error 22).
- End time, when present: must be in range with valid minutes (error 18);
  must be strictly after the lunch start (error 17 "Lunch Break End Time
  must be later than Start Time !"); must be before the session end
  (error 22).
- **Missing check**: unlike tea breaks 1 and 2, there is no test for
  "lunch start present with lunch end zero". A half-entered lunch (start
  only) passes all checks and is handed to SXM629CL as-is. This is why
  error 16 ("Lunch Break End Time must not be blank !") is never raised.

Evidence: SXM628.RPG lines 608-682 (no `LBSTM <> 0 AND LBETM = 0` test
anywhere in the active code).

### BR-13 -- Tea Break 2 rules

- Enter start only, or end only: rejected with error 18.
- Start time, when present: must be in range with valid minutes (error 18);
  must be after the lunch end (error 22); must be before the session end
  (error 22); a start before the session start is rejected with error 18
  (not 22 -- a message/field inconsistency, see section 11).
- Start present with end zero: rejected with error 13.
- End time, when present: must be in range with valid minutes (error 18);
  must be strictly after the tea break 2 start (error 14); must be before
  the session end (error 22).

Evidence: SXM628.RPG lines 684-765.

### BR-14 -- Examiner 1 is mandatory and must exist

A blank examiner 1 number is rejected with error 19 ("Examiner Number must
not be blank !"). A keyed number must be found in the examiner register
`SXMENR`; the examiner's internal number and type are shown, and a missing
examiner is rejected with error 21 ("Examiner not exist, please check !").

Evidence: SXM628.RPG lines 769-787.

### BR-15 -- Examiner 2 is mandatory and must exist

Same rules as examiner 1: blank gives error 19 (highlighting the examiner 2
row), not found gives error 21.

Evidence: SXM628.RPG lines 828-846.

### BR-16 -- Examiner 3 is optional

If examiner 3 is blank the row is silently cleared and the rest of the
examiner-3 checks are skipped. If a number is keyed it must exist in
`SXMENR` (missing gives error 21) and it passes the same authorization and
duplicate checks as examiners 1 and 2.

Evidence: SXM628.RPG lines 885-933.

### BR-17 -- Examiner names are resolved by examiner type

For each named examiner the program reads the type from the examiner
register (`SXETTY`). Type `1` means a system teacher: the name is taken
from the teacher master `STCMST` (first/middle/last name parts of 12/16/16
characters). Any other type means a licensee teacher: the name is taken
from the licensee teacher file `SXMTCH` (name parts of 12/16/16
characters). In both cases the three parts are passed to `SST508` to build
the 40-character display name; when the referenced teacher record is not
found the name displays blank instead of an error.

Evidence: SXM628.RPG lines 793-817 (examiner 1), 852-876 (examiner 2),
907-931 (examiner 3).

### BR-18 -- Each examiner must be authorized to invigilate this exam for the schedule date

For each named examiner the program walks that examiner's invigilation
records in `SXMIVG` (positioned on the examiner number):

- A record whose end date is zero is treated as "no expiry" (99999999).
- Records whose date window does not cover the schedule date (schedule date
  on/after the end date, or on/before the start date) are ignored.
- For each remaining record, the grade code (`SXIGNU`) must exist in the
  grade master `SGMGRD`, and that grade's exam number must equal the exam
  number being scheduled.
- If no record satisfies all three conditions, the examiner is rejected with
  error 20 ("Examiner not allow to invigilate this exam, please check!").

Evidence: SXM628.RPG lines 1111-1161 (CHKNER subroutine), called at lines
822-824, 881-883, 937-941.

### BR-19 -- The same examiner may not appear twice in one schedule

Examiner 1 vs examiner 2, examiner 1 vs examiner 3, and examiner 2 vs
examiner 3 are compared; any equality is rejected with error 23
("Duplicate Examiner, please check !"), highlighting the two rows involved.

Evidence: SXM628.RPG lines 945-966.

### BR-20 -- An examiner may not already be booked in another school on that date

The program positions the schedule logical file `SXMSDHL3` (opened with key
schedule YMD) on the schedule date and reads forward. Records with status
`V` are skipped, and records of the **same school** are skipped (the clash
check is cross-school only). If any remaining record lists one of the
keyed examiners in its examiner 1/2/3 slots, the entry is rejected with
error 28 ("Examiner schedule clashes with other school,please check !").

Source-observable risk: as with the duplicate-schedule check, the loop runs
to end-of-file without re-filtering on the date key, so a booking in another
school on a **later date** can also trigger error 28.

Evidence: SXM628.RPG lines 96-97 (key), 968-1035 (loop).

### BR-21 -- Validation runs only on plain Enter

Every function-key handler (F2 search store, F4 search exam, F5/F6/F8
search examiner) ends with an unconditional jump back to the screen **before
reaching the validation block**. The full validation chain -- centre, date,
exam, duplicate schedule, times, examiners -- therefore executes only when
the operator presses Enter with no function key. The F7 test is the very
last check: the schedule is handed on only after everything else has
passed.

Evidence: SXM628.RPG lines 130, 181, 227, 274, 321 (handlers return to
START), 1041 (F7 test after all validations).

### BR-22 -- F7 creates the schedule through the partner program

With F7 pressed and all validations passed, the program calls `SXM629CL`
with seventeen parameters in this order: internal user number, centre,
studio, exam number, schedule date (still in the DD/MM/YYYY display form),
start time, end time, tea break 1 start/end, lunch start/end, tea break 2
start/end, examiners 1/2/3, and a 2-character command key.

- If the partner program returns the command key `KA`, the screen is
  re-issued with all data **retained** (operator can review or press F7
  again).
- Any other return (or a program that does not set the key) blanks the whole
  screen via the initialization routine, ready for the next schedule.

What SXM629CL actually writes, or which return values it produces, is
"Unable to determine from source code." (its source is not staged).

Evidence: SXM628.RPG lines 1043-1071 (call and return handling).

### BR-23 -- This program itself writes no business record

The file declaration `F RSXMSDH KRENAME SDHL3` exists, but the program
contains no `WRITE`, `UPDAT`, `DELET` or `CLEAR` opcode anywhere in its
active code (verified by a full opcode scan). SXM628 is a pure entry and
validation panel; all persistence happens inside SXM629CL.

Evidence: SXM628.RPG line 22 (declaration), zero write-family opcodes in
the active code.

### BR-24 -- Errors are shown in the red message line with field highlighting

Every error is raised by loading `ERROR,n` (30-character text from the
message table at the foot of the program) into the 60-character red field on
screen line 20, and by switching on the indicators that highlight the
offending field(s) (DSPF `PC` attribute). Before every screen issue the
program clears indicators 21 through 41 and blanks the error line, so no
stale highlight survives.

Evidence: SXM628.RPG lines 108-112 (clearing), 1205-1233 (message table);
SXM628FM.DSPF line 49 (error line), per-field indicator/PC attributes.

## 5. Process Flow

1. Controller retrieves the user profile and calls SGM580 (group SCH,
   minimum level 1, program SXM628). Cancel code other than OK ends the
   run.
2. Controller calls SXM628 with the internal user number.
3. SXM628 loads the MENUCTL captions, takes the system date and time, and
   initializes the screen fields to blank/zero.
4. The schedule entry screen is issued.
5. Function keys: F1 ends the program. F2 searches an authorised exam
   store (SXM526) and fills the centre. F4 searches the exam code (SXM505)
   and fills code and description. F5/F6/F8 search examiner 1/2/3 (SXM546)
   and fill number, type and name. Each returns directly to the screen
   without validating.
6. On plain Enter the program validates, in order: centre exists; date is
   blank-checked, calendar-validated (SGM525) and system-checked (SST510);
   exam code exists; no overlapping non-verified schedule (SXMSDHL2);
   session times required/in-range/in-order; tea break 1, lunch, tea break
   2 rules; examiner 1 required and existing; examiner 2 required and
   existing; examiner 3 optional, existing if keyed; each named examiner
   authorized for this exam on this date (SXMIVG + SGMGRD); no duplicate
   examiner; no cross-school examiner clash (SXMSDHL3).
7. Any failure loads the error text, highlights the field(s), and re-issues
   the screen with the keyed data kept.
8. When everything passes: without F7 the screen is re-issued (data kept);
   with F7 the program calls SXM629CL with all 17 values.
9. SXM629CL returns key KA: screen re-issued with data retained. Otherwise:
   the screen is blanked for the next schedule.
10. F1 ends the program.

```mermaid
flowchart TD
    A[CLP: RTVUSRPRF then SGM580 auth check group SCH level 1] --> B{Cancel code is OK}
    B -- no --> Z0[Exit CLP]
    B -- yes --> C[Call SXM628 with internal user number]
    C --> D[Load MENUCTL captions, system date/time, blank all fields]
    D --> E[Issue schedule entry screen]
    E --> F{Key pressed}
    F -- F1 Cmd 01 --> Z[End program]
    F -- F2 Cmd 02 --> G[SXM526 search authorised exam store, fill centre]
    F -- F4 Cmd 04 --> H[SXM505 search exam code, fill code and name]
    F -- F5/F6/F8 Cmd 05/06/08 --> I[SXM546 search examiner, fill number type name]
    G --> E
    H --> E
    I --> E
    F -- Enter --> J{Centre keyed and found in SFCMST}
    J -- no --> M1[Error 01 or 02, highlight centre] --> E
    J -- yes --> K{Date keyed, calendar valid, SST510 check passed}
    K -- no --> M2[Error 03, 04 or SST510 message] --> E
    K -- yes --> L{Exam code keyed and found in SGMEXML1}
    L -- no --> M3[Error 07 or 08] --> E
    L -- yes --> N{Overlapping non-verified schedule in SXMSDHL2}
    N -- yes --> M4[Error 26 duplicate schedule] --> E
    N -- no --> O{Session and break times valid}
    O -- no --> M5[Error 09 to 18 or 22] --> E
    O -- yes --> P{Examiners present, existing, authorised, unique, clash-free}
    P -- no --> M6[Error 19, 20, 21, 23 or 28] --> E
    P -- yes --> Q{F7 pressed}
    Q -- no --> E
    Q -- yes --> R[Call SXM629CL with 17 parameters]
    R --> S{Returned key is KA}
    S -- yes --> E
    S -- no --> T[Blank screen for next schedule] --> E
```

## 6. Validation Rules

All checks run only on plain Enter, in the listed order (BR-21). "Ind." =
the screen fields highlighted when the rule fails.

| # | Rule | Failure message | Ind. | Source lines |
|---|---|---|---|---|
| V01 | Centre number keyed | ERR,01 | 21 | 326-329 |
| V02 | Centre exists in SFCMST | ERR,02 | 21 | 331-337 |
| V03 | Exam date keyed | ERR,03 | 22 | 347-350 |
| V04 | Date is a valid calendar date (SGM525) | ERR,04 | 22 | 353-359 |
| V05 | Date passes SST510 system check (message from SST510) | ERRMSG | 22 | 362-369 |
| V06 | Exam code keyed | ERR,07 | 24 | 416-419 |
| V07 | Exam code exists in SGMEXML1 | ERR,08 | 24 | 421-442 |
| V08 | No overlapping non-verified schedule (same exam, centre, date, studio) | ERR,26 | 21 22 23 24 25 | 445-481 |
| V09 | Session start time keyed | ERR,09 | 25 | 483-487 |
| V10 | Session start time 0000-2359 | ERR,18 | 25 | 491-496 |
| V11 | Session start time minutes 00-59 | ERR,18 | 25 | 498-504 |
| V12 | Session end time keyed | ERR,10 | 26 | 506-510 |
| V13 | Session end time 0000-2359 | ERR,18 | 26 | 514-519 |
| V14 | Session end time minutes 00-59 | ERR,18 | 26 | 521-527 |
| V15 | Session start before session end | ERR,11 | 25 26 | 529-533 |
| V16 | Tea break 1 not half-entered | ERR,18 | 27 28 | 535-540 |
| V17 | Tea break 1 start 0000-2359 (when present) | ERR,18 | 27 | 544-550 |
| V18 | Tea break 1 start minutes 00-59 | ERR,18 | 27 | 552-558 |
| V19 | Tea break 1 start strictly inside session | ERR,22 | 25 26 27 | 560-567 |
| V20 | Tea break 1 not start-only | ERR,13 | 28 | 569-575 |
| V21 | Tea break 1 end 0000-2359 (when present) | ERR,18 | 28 | 579-585 |
| V22 | Tea break 1 end minutes 00-59 | ERR,18 | 28 | 587-593 |
| V23 | Tea break 1 end after tea break 1 start | ERR,14 | 27 28 | 595-599 |
| V24 | Tea break 1 end before session end | ERR,22 | 26 28 | 601-606 |
| V25 | Lunch not end-only | ERR,18 | 29 30 | 608-613 |
| V26 | Lunch start 0000-2359 (when present) | ERR,18 | 29 | 617-623 |
| V27 | Lunch start not before session start | ERR,22 | 29 30 | 625-630 |
| V28 | Lunch start minutes 00-59 | ERR,18 | 29 | 632-638 |
| V29 | Lunch start after tea break 1 end | ERR,22 | 28 29 | 640-644 |
| V30 | Lunch start before session end | ERR,22 | 26 29 | 646-651 |
| V31 | Lunch end 0000-2359 (when present) | ERR,18 | 30 | 655-661 |
| V32 | Lunch end minutes 00-59 | ERR,18 | 30 | 663-669 |
| V33 | Lunch end after lunch start | ERR,17 | 29 30 | 671-675 |
| V34 | Lunch end before session end | ERR,22 | 26 30 | 677-682 |
| V35 | (MISSING) Lunch not start-only -- no such check exists; error 16 is never raised | n/a | n/a | 608-682 (absence) |
| V36 | Tea break 2 not half-entered | ERR,18 | 31 32 | 684-689 |
| V37 | Tea break 2 start 0000-2359 (when present) | ERR,18 | 31 | 693-699 |
| V38 | Tea break 2 start minutes 00-59 | ERR,18 | 31 | 701-707 |
| V39 | Tea break 2 start after lunch end | ERR,22 | 30 31 | 709-713 |
| V40 | Tea break 2 start before session end | ERR,22 | 26 31 | 715-719 |
| V41 | Tea break 2 start not before session start (message mismatch: error 18) | ERR,18 | 25 31 | 721-726 |
| V42 | Tea break 2 not start-only | ERR,13 | 32 | 728-734 |
| V43 | Tea break 2 end 0000-2359 (when present) | ERR,18 | 32 | 738-744 |
| V44 | Tea break 2 end minutes 00-59 | ERR,18 | 32 | 746-752 |
| V45 | Tea break 2 end after tea break 2 start | ERR,14 | 31 32 | 754-758 |
| V46 | Tea break 2 end before session end | ERR,22 | 27 31 (indicator quirk) | 760-765 |
| V47 | Examiner 1 keyed | ERR,19 | 34 | 769-776 |
| V48 | Examiner 1 exists in SXMENR | ERR,21 | 34 | 778-787 |
| V49 | Examiner 2 keyed | ERR,19 | 35 | 828-835 |
| V50 | Examiner 2 exists in SXMENR | ERR,21 | 35 | 837-846 |
| V51 | Examiner 3 (when keyed) exists in SXMENR | ERR,21 | 36 | 891-901 |
| V52 | Examiner 1 authorized for this exam on this date | ERR,20 | 34 | 822-824, 1111-1161 |
| V53 | Examiner 2 authorized for this exam on this date | ERR,20 | 35 | 881-883, 1111-1161 |
| V54 | Examiner 3 (when keyed) authorized for this exam on this date | ERR,20 | 36 | 937-941, 1111-1161 |
| V55 | Examiner 1 not equal examiner 2 | ERR,23 | 34 35 | 945-950 |
| V56 | Examiner 1 not equal examiner 3 | ERR,23 | 34 36 | 952-958 |
| V57 | Examiner 2 not equal examiner 3 | ERR,23 | 35 36 | 960-966 |
| V58 | No examiner clash in another school on this date | ERR,28 | 34 / 35 / 36 | 968-1035 |

## 7. Data Entities

| Entity (business term) | Physical/logical file | How this module uses it |
|---|---|---|
| Menu control | MENUCTL (record 1) | Read: screen captions |
| Exam centre | SFCMST | Read: validate centre, get description |
| Exam (master) | SGMEXML1 (logical) | Read: validate exam code, get exam number and name |
| Teacher | STCMST | Read: examiner name when examiner type is 1 |
| Licensee teacher | SXMTCH | Read: examiner name for other examiner types |
| Examiner register | SXMENR | Read: validate examiners, get type |
| Examiner invigilation | SXMIVG | Read: authorization check (window + grade) |
| Grade master | SGMGRD | Read: grade-to-exam mapping in the authorization check |
| Exam schedule | SXMSDHL2 / SXMSDHL3 (logical views of the schedule file) | Read: duplicate-schedule and examiner-clash checks |
| Exam schedule (write target) | RSXMSDH (logical, renamed SDHL3) | Declared only -- no write/update opcode exists in this program |
| Schedule entry screen | SXM628FM (display file, SCRN1) | The panel itself |

## 8. External Interfaces

| Program | Called from | Parameters (order) | Role |
|---|---|---|---|
| SGM580 | SXM628CL line 22 | user group 'SCH', user profile, min level (1), internal no, user level, program name 'SXM628', cancel code, school no, special level | School-user authorization |
| DATE10 | SXM628.RPG line 46 | system date out (with century) | System date |
| DAT507 | SXM628.RPG lines 50, 374 | in-date, 'DMY', 'YMD', out-date | Date format conversion |
| SGM526 | SXM628.RPG line 121 (F2) | user no out 50, school no out 30 | Search authorised exam store (staged copy is a stub -- selection behaviour "Unable to determine from source code.") |
| SXM505 | SXM628.RPG line 167 (F4) | exam code (in/out) | Search exam code -- source not staged |
| SXM546 | SXM628.RPG lines 190, 236, 283 (F5/F6/F8) | examiner no (in/out), grade out, examiner start date out | Search examiner, returns number, grade, start date (grade and date are never used afterwards) |
| SST508 | SXM628.RPG (name builds) | three name parts in, 40-char name out | Name assembly (staged copy is a stub) |
| SGM525 | SXM628.RPG line 353 | date in, flag out | Calendar-date validity (month 01-12, day within month, leap-year aware) |
| SST510 | SXM628.RPG line 362 | date in, flag out, 40-char message out | System date restriction check (staged copy is a stub -- rule "Unable to determine from source code.") |
| SXM629CL | SXM628.RPG line 1045 (F7) | 17 parameters: user no, centre, studio, exam no, date (DD/MM/YYYY form), start, end, TB1 start, TB1 end, lunch start, lunch end, TB2 start, TB2 end, examiners 1-3, command key (2) | Performs the actual schedule creation -- source not staged |
| SXM533 | commented out (lines 137-141) | centre, studio, type, model (15) | Former studio search -- dead |

## 9. Security and Authorization

- Pattern: **SGM580** (the standard school-user check), called from the CLP
  before the RPG program starts.
- Parameters: user group **SCH**, user profile (RTVUSRPRF), minimum level
  **1** (decimal 1 0), internal user number (out), user level (out), program
  name **'SXM628'**, cancel code (out), school number (out), special level
  (out).
- Cross-naming quirk: **none** -- the program name passed ('SXM628') matches
  the program actually called (SXM628).
- Denial: cancel code not `OK` ends the CLP immediately; the screen is never
  shown.
- In-program: no further authorization checks. The user number obtained by
  SGM580 is passed to SXM526 (F2 store search) and to SXM629CL (F7), so the
  partner programs see the same authorized user.
- The screen carries no record-selection authorization; everything the user
  sees is read-only master data plus the user's own keyed input.

## 10. Error Messages

The message table (SXM628.RPG lines 1205-1233) defines 29 messages, numbers
in columns 71-72. Texts below are verbatim from source, including original
spelling and punctuation.

| # | Message (verbatim) | Status | Used at (RPG line) |
|---|---|---|---|
| 01 | Examination Centre cannot be blank ! | ACTIVE | 327 |
| 02 | Examination Centre not found, please check ! | ACTIVE | 334 |
| 03 | Schedule Date cannot be blank ! | ACTIVE | 348 |
| 04 | Invalid Date keyed in ! | ACTIVE | 357 |
| 05 | Examination Studio must not be blank ! | DEAD | commented out, 393 |
| 06 | Examination Studio not found, please check ! | DEAD | commented out, 410 |
| 07 | Examination Code must not be blank ! | ACTIVE | 417 |
| 08 | Examination Code not found, please check ! | ACTIVE | 439 |
| 09 | Schedule Start Time must not be blank ! | ACTIVE | 484 |
| 10 | Schedule End Time must not be blank ! | ACTIVE | 507 |
| 11 | Schedule End Time must be later than Start Time ! | ACTIVE | 530 |
| 12 | Tea Break Start Time must not be blank ! | DEAD | never used (partial entry uses 18) |
| 13 | Tea Break End Time must not be blank ! | ACTIVE | 571, 730 (start-only cases) |
| 14 | Tea Break End Time must be later than Start Time ! | ACTIVE | 596, 755 |
| 15 | Invalid Lunch Break Start Time ! | DEAD | never used |
| 16 | Lunch Break End Time must not be blank ! | DEAD | never used (the lunch start-only check is missing) |
| 17 | Lunch Break End Time must be later than Start Time ! | ACTIVE | 672 |
| 18 | Invalid Time entered ! | ACTIVE | 494, 502, 517, 525, 537, 548, 556, 583, 591, 610, 621, 636, 659, 667, 686, 697, 705, 723, 742, 750 |
| 19 | Examiner Number must not be blank ! | ACTIVE | 773, 832 |
| 20 | Examiner not allow to invigilate this exam, please check! | ACTIVE | 1142, 1148, 1154 |
| 21 | Examiner not exist, please check ! | ACTIVE | 784, 843, 898 |
| 22 | The timing keyed in is out of range, please check ! | ACTIVE | 564, 603, 628, 642, 648, 679, 711, 717, 762 |
| 23 | Duplicate Examiner, please check ! | ACTIVE | 947, 955, 963 |
| 24 | You are not authorised to access this school. | DEAD | commented out, 153 |
| 25 | Schedule for passed date is not allowed ! | DEAD | commented out, 387 |
| 26 | Duplicate Schedule for same school/studio, please check ! | ACTIVE | 458, 466, 474 |
| 27 | You are not authorised to access this school. | DEAD | no usage at all |
| 28 | Examiner schedule clashes with other school,please check ! | ACTIVE | 985, 990, 995, 1002, 1007, 1012, 1019, 1024, 1029 |
| 29 | Fundamental Exam Schedule is not allowd to create here ! | DEAD | commented out, 431 |

Nine messages (05, 06, 12, 15, 16, 24, 25, 27, 29) are defined but never
raised by the active code.

## 11. Known Gaps and Business Risks

1. **Persistence is outside the staged source.** SXM629CL (the F7 target) is
   not staged: which file is written, in what status, and which return keys
   it uses are "Unable to determine from source code." The program's only
   declared write-capable file, RSXMSDH, is never written by SXM628 itself.
2. **Back-dated schedules are accepted.** The passed-date rejection
   (error 25) was deliberately commented out on 4/12/03 ("Allow user input
   passed date TAYLH"). Whether that is safe depends entirely on checks
   inside SXM629CL -- untraceable here.
3. **Duplicate-schedule check over-scan.** The SXMSDHL2 read loop runs to
   end-of-file without re-testing the key, so records of other dates/exams/
   centres whose clock times overlap can false-fire error 26 (lines
   445-481).
4. **Examiner-clash check over-scan.** The same pattern on SXMSDHL3 means an
   examiner booked in another school on a later date can false-fire error
   28 (lines 968-1035).
5. **Lunch break half-entry passes.** Unlike both tea breaks, a lunch start
   without a lunch end is not rejected; the data reaches SXM629CL incomplete
   (section 4, BR-12). Error 16 exists for exactly this case but is never
   raised.
6. **Message/indicator mismatches.** Tea break 2 "start before session
   start" raises error 18 (the generic invalid-time text) instead of error
   22 (line 723). The tea break 2 end-time-out-of-range failure highlights
   indicators 27 and 31 instead of 26 and 32 (lines 761-762).
7. **Dead code of note.** Fully commented-out: the studio search (Cmd 03,
   lines 135-160), the studio validation (lines 392-414), the passed-date
   check (lines 383-390), the fundamental-exam check (lines 426-435), and a
   "VALIDATE ENTRIES" block that would list active exam applications into
   WRITERWRKEXM (lines 1081-1106). Active-but-unused: the TBLF03/TBLF04
   PLISTs, the RTRCAN/KEYSTR/TYPCDE/RTRSTD KLISTs, the QJOBN/QUSER SDS
   entries, the flags ADDFLG, YYMM, CURYMD (consumer dead), TTIME (DATE10
   timeout) and the ES# parameter. The screen field "Schedule Batch Status"
   (SCHSTS) is blanked at initialization but never assigned or read.
8. **Dead screen legend.** "Cmd 03 = Srch Studio" is printed (DSPF line
   147) but the function is gone; F3 does nothing.
9. **Stub dependencies.** The staged copies of SGM526, SST508 and SST510
   are 3-line placeholders; SXM505 and SXM629CL are absent. Their internal
   behaviour (F2 store list, name format, date-restriction rule, F7 write)
   is "Unable to determine from source code."
10. **Staging corruption.** 53 non-ASCII (U+FFFD) bytes sit in the sequence-
    number and comment areas of SXM628.RPG; none affect active code. The
    CLP and DSPF are clean.
11. **Unreferenced DSPF features.** ROLLUP(88)/ROLLDOWN(89) and PRINT are
    declared (lines 8-10) but the screen has no subfile; no page-up/
    page-down behaviour exists.

## 12. Considerations for Modernisation

- Rebuild the F7 hand-off as a real service call with a defined contract
  (fields, statuses, return codes); today the 17-parameter positional call
  to an un-staged CLP is the single biggest unknown in the module.
- Replace the two SETLL-to-EOF scans with proper keyed range queries (or
  indexed overlap queries) so the duplicate and clash checks test only the
  intended date/centre scope.
- Restore the missing lunch half-entry check (or remove error 16) and fix
  the two message/indicator mismatches.
- Move the 29-message table from the RPG source into a proper message file
  and fix the verbatim typos ("not allow to invigilate", "allowd", missing
  spaces) at the same time.
- Remove or re-purpose the dead F3 legend, the dead messages, the
  commented-out code blocks and the unused KLISTs/PLISTs/SDS entries.
- Add a miss handler (or a fallback caption) for the MENUCTL chain, and
  decide whether "Schedule Batch Status" is still a required display field.
- The DD/MM/YYYY date is passed to SXM629CL in display form while internal
  checks use YMD; a single canonical date type would remove that
  dual-representation.

## 13. Modification History

Evidence comes from the source headers and in-line notes (no separate
history file is staged).

| Date (as recorded) | Author (as recorded) | Change | Evidence |
|---|---|---|---|
| 2011-02-21 | TEECH | Program created ("To Create Licencee New Examination Schedule"); DSPF generated | RPG lines 2-5; DSPF line 1, 14 |
| 91/05/15 09:42:41 | VINCENT (REL-R03M00) | DSPF amended (year as recorded; system-clock era ambiguous) | DSPF lines 2, 11 |
| (same day) 13:19:47 | QPGMR (REL-R08M00) | DSPF regenerated | DSPF line 3, 12 |
| 4/12/03 (pre-creation note preserved in code) | TAYLH | Passed-date rejection commented out ("Allow user input passed date") | RPG lines 383-390 |

The 2003 note predates the recorded 2011 creation date; it is preserved in
the staged source as-is and may carry over from a predecessor program. No
further change notes are recorded in the staged source.

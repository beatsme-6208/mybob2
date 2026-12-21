# Student Class Act Cnt & GIRO Sts

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Student Class Act Cnt & GIRO Sts module
(menu S664: controller program SST969CL, interactive program SST969, batch
listing job SST970JQ) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request a printed listing of the active
student count per class together with the GIRO / direct-debit payment status
of the students, for a chosen year and month. The user picks the school scope
(one school, several schools through a multi-selection screen, or -- when left
blank -- every school the user is authorized for), enters the year and month,
optionally gives a run-at date and time, and accepts. The controller then
submits the batch listing job to the configured print job queue and announces
the submission. The screen itself only collects and validates the selection;
the listing is produced by the batch job.

Source basis: staged members SST969CL.CLP (90 lines), SST969.RPG (349 lines),
SST969FM.DSPF (75 lines) in
01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts, plus staged copies of
the called utilities in 01_SOURCE_FILE\_SUBPROGRAMS. No live system access was
used; wherever the staged source cannot prove a behaviour, the statement reads
exactly "Unable to determine from source code."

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

The "Student Class Act Cnt & GIRO Sts" menu (screen title: "Student Class Act
Count & GIRO Sts- List") is a request-and-submit listing module. The user
defines which schools the report must cover, for which year and month, and
whether the run should happen now or at a scheduled date and time. On accept,
the chosen schools are written to a per-run selection list, a batch job is
submitted to the configured print job queue, and the user sees a confirmation
that the job was queued.

| Program | Type | Purpose |
|---|---|---|
| SST969CL | CL controller | Access check (SGM580); create a fresh member of the school-selection work file (MBRGET/ADDMBR plus override); run the selection screen; delete the member on cancel; resolve the print job queue from system option 8228 (MENU16); submit or schedule the batch listing job SST970JQ; announce the submission (MSGJOBQ) |
| SST969 | Interactive RPG | One selection screen: collect and validate the school scope (single or multi), the year/month, and the optional run-at date/time; write the accepted school selection to the work file; return the accept or cancel outcome |
| SST969FM | Display file | The selection screen (green-screen identifier 'SST969', title "Student Class Act Count & GIRO Sts- List"); also declares a print portion that no staged output specification uses |
| SST970JQ | Batch listing program (job) | Produces the actual "Student Class Active Count & GIRO/Dep Status" listing from the school-selection list, the year/month and the multi-selection flag. Source not staged: content, layout and data scope are Unable to determine from source code |

The module updates no master data. Its only writes are to the scratch
school-selection work file (one member per run) and to the member-roll file
that hands out those member names.

## 2. How to Access This Module

This module is offered as menu option "Student Class Act Cnt & GIRO Sts" (S No
664) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SST969'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 664) | (option number not confirmed from source) | SST969CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST969-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Student Class Act Count & GIRO Status Selection Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Choose One School or Leave the Choice Open | P0 | BR-004, BR-005, BR-006, BR-007 |
| US-003 | Multi-Select Several Schools | P1 | BR-008 |
| US-004 | Choose the Year and Month for the Listing | P0 | BR-009, BR-010, BR-011 |
| US-005 | Run Immediately or Schedule the Run | P1 | BR-012 to BR-017 |
| US-006 | Accept the Selection and Have the Job Submitted and Announced | P0 | BR-018, BR-019, BR-020, BR-021 |
| US-007 | Cancel the Run Without Leaving Scratch Data | P0 | BR-022 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SST969'. If the check does not return OK, the controller ends
immediately: no work file, no screen, no job (the failure presentation is the
shared check program's own).

Source: SST969CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SST969'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: Every run gets a fresh, private school-selection list

Before the screen opens, the controller asks the member-roll program (MBRGET)
for the next member name, adds that member to the school-selection work file
WRKDLC (ADDMBR), and overrides the file to that member for the rest of the
run. The screen program and the multi-selection utility then see only this
run's list; the member name is finally passed to the batch job so it reads
exactly this run's selections.

Source: SST969CL.CLP -- CALL MBRGET, CALL ADDMBR ('WRKDLC' &MBR1), OVRDBF
FILE(WRKDLC) MBR(&MBR1); &MBR1 passed as the third parameter of the SST970JQ
job.

### BR-003: The screen identifies the run and the user context

At start-up the program resolves the signed-in user's internal user number
from the menu profile table (no match leaves it at zero), reads the menu
control record that supplies the two screen control lines, shows the system
date (with century) in the header, and displays the school name area with the
prompt "(Blank = all authorised schools)".

Source: SST969.RPG -- chain of the user profile (from the system user id) to
MENUPRF to obtain the user number; open/chain/close of MENUCTL; screen date
field built by DATE10; school name pre-set to description text 2 ("(Blank =
all authorised schools)").

### BR-004: The school number is optional and means "all authorized schools" when blank

Leaving the School field blank (zero) is valid: the school name area shows
"(Blank = all authorised schools)" and the report scope is every school the
user is authorized for. On accept, nothing is written to the school-selection
list and the multi-selection flag stays 'N' (see BR-018, BR-020).

Source: SST969.RPG -- school number zero test in the store-check subroutine
(name set to text 2, no existence/authority call); write routine writes only
when the school number is non-zero.

### BR-005: An entered school must exist in the school (store) table

If a school number is entered, it must be present in the school/store table
(TBLSTR); otherwise "School selected does not exist." is shown and the school
field is highlighted with the cursor placed on it. When found, the school's
name is displayed next to the number.

Source: SST969.RPG -- chain of the entered school number to TBLSTR; on
not-found message 01 and highlight indicator 21; on found the school name
field is filled from the table.

### BR-006: An entered school must be one the user is authorized for

After the existence check, the shared school-authority program (SGM527) is
called with the user's internal user number and the entered school number. If
it does not answer 'Y', "You are not authorised to access this school." is
shown and the school field is highlighted.

Source: SST969.RPG -- CALL 'SGM527' (user number, school number, yes/no
result); result not 'Y' loads message 02 with highlight indicator 21. SGM527
itself checks the school-authority table (SCHUAL) plus the sales-team/staff
and school-extension data (staged in _SUBPROGRAMS).

### BR-007: School validation runs only when not in multi-select mode

The existence and authority checks above are skipped while the screen is in
multi-selection mode (see BR-008); in that mode the School field is hidden
and protected and its name area shows "Multi-selected".

Source: SST969.RPG -- the store-check subroutine is executed only when the
multi-select lock indicator (22) is off; indicator 22 hides/protects the
school number field (DSPF DSPATR(ND)(PR) on 22).

### BR-008: Cmd 02 opens the standard multi-school selection screen

Cmd 02 (labelled "Cmd 02 = Multi School") calls the shared school
multi-selection utility (SST632), which lists the user's authorized schools
and lets the user mark several of them. When the user accepts with at least
one school marked, the utility has written the chosen schools into this run's
school-selection list and the flag comes back 'Y': the School field is then
locked out and the name area shows "Multi-selected". Returning from the
utility or accepting with nothing marked brings the flag back 'N' and restores
the normal School field.

Source: SST969.RPG -- Cmd 02 handler calls SST632 and branches on the
returned flag ('Y' sets the multi-select lock 22 and text 3 "Multi-selected",
otherwise clears the lock and restores text 2). SST632.rpg (staged,
_SUBPROGRAMS) -- writes the marked schools to WRKDLC on accept, clears the
selections on return, and returns 'Y' only when the list holds records; its
header notes "This program stores the selected Schools in the WRKDLC file.
(Multi-Member)".

### BR-009: A year and month must be entered for the listing

The Year/Month field (YYYYMM, displayed as YYYY/MM) is mandatory. If it is
left blank (zero), "Year/Month must not be blank." is shown and the field is
highlighted with the cursor placed on it.

Source: SST969.RPG -- zero test on the Year/Month field, message 07,
highlight indicator 23.

### BR-010: The year/month must form a real calendar month

The entered six-digit year/month is combined with day 01, converted to a
day/month/year date, and validated by the shared calendar-validity program
(SGM525). An impossible month (for example month 13) is rejected with
"Year/Month must be in YYYYMM format." and the field is highlighted.

Source: SST969.RPG -- Year/Month built into YYYYMM01, converted by DAT507
(year-month-day to day-month-year), validity checked by SGM525, message 08,
indicator 23.

### BR-011: The year/month must fall within the allowed year range

The derived first-of-month date is also checked by the shared year-range
utility (DAT506). Outside the allowed range, the utility's own message text is
shown on the error line and the field is highlighted.

Source: SST969.RPG -- DAT506 called on the derived month date with the error
line as its message parameter; on failure indicator 23 is set and the screen
is redisplayed.

### BR-012: No schedule requested means immediate run

When both the Run at Date and the Run at Time are blank (both zero -- this is
also the as-started state of the screen: neither field is pre-filled), all
schedule validation is skipped and the controller submits the batch job for
immediate processing.

Source: SST969.RPG -- the two fields are zeroed before the first screen
display, and the both-zero test jumps straight past the schedule checks;
SST969CL.CLP -- the immediate (unscheduled) SBMJOB branch.

### BR-013: A run-at time without a run-at date is invalid

If the Run at Time holds a value but the Run at Date is blank, "Invalid Run at
Date entered." is shown and the date field is highlighted.

Source: SST969.RPG -- Run at Date zero test (reached only when the skip test
was not taken, i.e. the time is non-zero), message 03, highlight indicator 24.

### BR-014: The run-at date must be a valid calendar date within the allowed year range

The Run at Date (entered as DD/MM/YYYY) is converted to the system six-digit
form (DAT505) and validated for calendar correctness by IDATE; on failure
"Invalid Run at Date entered." is shown. The date is additionally checked by
the year-range utility (DAT506); on failure the utility's own message is
shown. In both cases the date field is highlighted.

Source: SST969.RPG -- DAT505 converts the entered 8-digit date to a 6-digit
system date plus century; IDATE on the converted date (message 03); DAT506 on
the entered date (utility-supplied message shown on the error line);
indicator 24.

### BR-015: The run-at date cannot be before today

A Run at Date earlier than the current system date is rejected with "Run at
Date cannot be before Current Date." The comparison is made century first,
then date; today and later dates are accepted.

Source: SST969.RPG -- scheduled-century/scheduled-date pair compared against
the system century/date pair obtained at program start, message 04, highlight
indicator 24.

### BR-016: A run-at date requires a run-at time

If the Run at Date is present but the Run at Time is 0, "Run at Time can only
be 0 if the Run at Date is blank." is shown and the time field is highlighted.

Source: SST969.RPG -- Run at Time zero test after the date checks, message
05, highlight indicator 25.

### BR-017: The run-at time must be a valid time, and in the future when the date is today

The Run at Time must lie between 0 and 23:59:59; its minute component (the
value divided by 100) and second component (the last two digits) must each be
59 or less. If the Run at Date is today, the Run at Time must also be later
than the current system time. Otherwise "Invalid Run at Time entered." is
shown and the time field is highlighted.

Source: SST969.RPG -- range test below 0 or above 235959, minutes and seconds
component tests, and the same-day comparison against the system time, all
raising message 06 with indicator 25.

### BR-018: Accept records the chosen school for the listing job

On Cmd 07 (Accept Print) with every validation passed: in single-school mode
with a school entered, the school number is written (if not already present)
to this run's school-selection list with the department part left at zero,
and the multi-selection flag is set to 'Y'. In blank mode nothing is written
and the flag remains 'N' -- the listing covers all authorized schools. In
multi-select mode the list was already written by the multi-selection utility
(BR-008).

Source: SST969.RPG -- write routine: when the multi-select lock is off and
the school number is non-zero, set the flag to 'Y', copy the school number to
the store field of the work file, chain the work file by the school number and
add the record when it is not yet present.

### BR-019: Accept submits the batch listing job to the configured queue

The controller reads the print job queue name from system option 8228 (shared
option lookup MENU16) and submits the batch listing program SST970JQ as job
SST970JQ on that queue, passing the multi-selection flag, the year/month (as
text), and the school-selection member name.

Source: SST969CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, &JOBQ taken from
the returned option value; SBMJOB CMD(CALL PGM(SST970JQ) PARM(&MTRNUM &WYMC
&MBR1)) JOB(SST970JQ) JOBQ(&JOBQ).

### BR-020: A valid schedule makes the job start later; otherwise it runs now

If both the run-at date and the run-at time came back non-zero from the
screen, the job is submitted with those schedule attributes; in every other
case (including the blank-default immediate run) the identical job is
submitted without schedule attributes, so it is released as soon as the queue
allows.

Source: SST969CL.CLP -- IF &XRUNDT *NE 0 *AND &XRUNTM *NE 0 THEN SBMJOB ...
SCDDATE(&XSCHDT) SCDTIME(&XSCHTM), ELSE the same SBMJOB without schedule
attributes. (Branch direction verified against source: scheduled only when
both are set -- not inverted.)

### BR-021: The submission is announced to the user

After submission (immediate or scheduled), the controller calls the shared
job-queue message program (MSGJOBQ) with the job reference 'SST970JQ', so the
user sees a confirmation that the job was queued.

Source: SST969CL.CLP -- CALL MSGJOBQ PARM('SST970JQ') after the SBMJOB
branch; MSGJOBQ (staged) displays the message screen carrying the job name,
the system date and the standard control lines.

### BR-022: Return cancels and deletes this run's selection list

Cmd 01 (Return) at any time ends the module. The interactive program returns
the cancel outcome; the controller drops the work file override and deletes
this run's member from the school-selection work file (ZAPMBR). No job is
submitted.

Source: SST969.RPG -- Cmd 01 handler sets the command key to KA and returns;
SST969CL.CLP -- IF &KEY1 *EQ 'KA' THEN DLTOVR FILE(WRKDLC) and CALL ZAPMBR
('WRKDLC' &MBR1) then END.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Student Class Act Cnt & GIRO Sts" from the menu; the
   controller SST969CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SST969'). If the check does not return OK, the run ends silently.
3. The controller gets the next member name, adds it to the school-selection
   work file WRKDLC and overrides the file to it (a private scratch list for
   this run).
4. The selection screen opens: School (name area pre-set to "(Blank = all
   authorised schools)"), Year/Month, Run at Date and Run at Time (both
   blank), header shows the system date.
5. The user either types one school number (validated for existence and
   authority, school name echoed), or presses Cmd 02 to multi-select schools
   (the School field then locks and shows "Multi-selected"), or leaves School
   blank for all authorized schools.
6. The user enters Year/Month (mandatory, must be a real month within the
   allowed year range) and optionally a valid, non-past Run at Date with a
   valid Run at Time later than now when the date is today.
7. On any validation failure the message appears on the red error line, the
   affected field is highlighted with the cursor on it, and the screen is
   redisplayed.
8. On Cmd 07 (Accept Print) with everything valid, a single entered school is
   added to the run's selection list and the accept outcome returns to the
   controller.
9. The controller reads system option 8228 for the print job queue name and
   submits job SST970JQ -- scheduled when a run-at date and time were given,
   otherwise immediately -- passing the multi-selection flag, the year/month
   and the selection-list member name.
10. The job-queued confirmation (MSGJOBQ, reference 'SST970JQ') is displayed.
11. The batch job SST970JQ later produces the listing as spooled output
    (content and layout: Unable to determine from source code -- SST970JQ not
    staged).
12. Cmd 01 (Return) at any time before accepting ends the run and deletes the
    selection-list member; no job is submitted.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Student Class Act Cnt & GIRO Sts"] --> B["Controller SST969CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SST969"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["New WRKDLC member created and overridden for this run"]
    F --> G["Selection screen: School blank equals all authorised schools, Year/Month, Run at Date, Run at Time"]
    G --> H{"Cmd 01 Return pressed"}
    H -- "yes" --> I["Override dropped, run member deleted, no job submitted"]
    H -- "no" --> J{"Cmd 02 Multi School pressed"}
    J -- "yes" --> K["Multi-school selection utility SST632: marked schools written to run member"]
    K --> G
    J -- "no" --> L{"Cmd 07 Accept Print pressed"}
    L -- "no" --> M["Validation run: school exists and authorized, year-month valid, schedule valid"]
    M --> N{"Any validation failed"}
    N -- "yes" --> O["Error line shown, offending field highlighted, cursor placed there"]
    O --> G
    N -- "no" --> L
    L -- "yes" --> P["Single school added to run member when one was entered"]
    P --> Q["Print job queue read from system option 8228"]
    Q --> R{"Run at Date and Run at Time both entered"}
    R -- "yes" --> S["Submit batch job SST970JQ scheduled at run at date and time"]
    R -- "no" --> T["Submit batch job SST970JQ immediately"]
    S --> U["Job-queued confirmation shown via MSGJOBQ"]
    T --> U
    U --> V["End; batch job produces the listing"]
```

## 6. Validation Rules

All validations run in the interactive program; any failure loads the message
onto the screen error line, highlights the affected field and places the
cursor on it, and re-displays the screen. Accept is processed only after a
pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Entered school exists in the school (store) table | School number | "School selected does not exist."; School field highlighted |
| V2 | Entered school is authorized for the user | School number (SGM527 check) | "You are not authorised to access this school."; School field highlighted |
| V3 | Year/Month must be entered | Year/Month | "Year/Month must not be blank."; Year/Month highlighted |
| V4 | Year/month must form a real calendar month | Year/Month (with day 01) | "Year/Month must be in YYYYMM format."; Year/Month highlighted |
| V5 | Year/month within allowed year range | derived first-of-month date | message supplied by the shared year-range program; Year/Month highlighted |
| V6 | No run-at time without run-at date | Run at Date blank, Run at Time entered | "Invalid Run at Date entered."; Run at Date highlighted |
| V7 | Run at Date is a valid calendar date | Run at Date | "Invalid Run at Date entered."; Run at Date highlighted |
| V8 | Run at Date within allowed year range | Run at Date | message supplied by the shared year-range program; Run at Date highlighted |
| V9 | Run at Date not before today | Run at Date vs current date | "Run at Date cannot be before Current Date."; Run at Date highlighted |
| V10 | Run at Time required when Run at Date present | Run at Time 0 with Run at Date entered | "Run at Time can only be 0 if the Run at Date is blank."; Run at Time highlighted |
| V11 | Run at Time a valid hh:mm:ss value | Run at Time range and components | "Invalid Run at Time entered."; Run at Time highlighted |
| V12 | Same-day run-at time must be after now | Run at Date = today, Run at Time at or before system time | "Invalid Run at Time entered."; Run at Time highlighted |

Notes: (a) V1 and V2 run only when a school number was entered and the screen
is not in multi-select mode; (b) V6 to V12 are skipped entirely when both the
Run at Date and the Run at Time are zero (immediate run).

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User profile (MENUPRF) | Maps the signed-in AS/400 profile to the internal user number used by the authority checks; a user with no profile row carries user number 0 | read once at start |
| School / store (TBLSTR) | The school (store) master; used to confirm the entered school exists and to echo its name | read-only lookup |
| School access authority (SCHUAL, plus sales-team/staff and school-extension data via SGM527) | Which schools the user's internal number may access | read-only check via SGM527 |
| School-selection list (WRKDLC, one member per run) | Scratch list of the schools the listing must cover; written by this program (single school) or by the multi-select utility (several schools) | write on accept, read by the batch job |
| Menu control (MENUCTL) | Control record read once at start; the two same-named control lines fill the screen control lines | its broader contribution is Unable to determine from source code |
| Member roll (file behind MBRGET, member roll not staged) | Hands out the next member name for the selection list | written via MBRGET |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Multi-selection flag, year/month, selection-list member, schedule, job queue | passed to SST970JQ on accept |
| Student class activity and GIRO status records (physical files Unable to determine from source code) | The class-level active student counts and GIRO / direct-debit statuses the batch job lists | read only, by SST970JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST969CL | Access check (user group 'SCH', minimum level 1, program 'SST969') | Available (staged, _SUBPROGRAMS - SAVED) |
| MBRGET | SST969CL | Next member name from the member roll (MBRROLL, file not staged) | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| ADDMBR | SST969CL | Add the new member to WRKDLC (retry logic) | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| SST969 | SST969CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SST969CL | System option 8228 lookup (print job queue name) | Available (CTLSRC; staged with real content in the SST930 module folder) |
| ZAPMBR | SST969CL | Delete the run's WRKDLC member on cancel (retry logic) | Available (staged, _SUBPROGRAMS - full JDA-era source) |
| SST970JQ | SST969CL (SBMJOB) | Batch "Student Class Active Count & GIRO/Dep Sts" listing job | Not found |
| MSGJOBQ | SST969CL | Job-queued confirmation message | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SST632 | SST969 (Cmd 02) | Multi-school selection; writes marked schools to this run's WRKDLC member | Available (staged, _SUBPROGRAMS - SAVED, with SST632FM) |
| SGM527 | SST969 | School access authority check (user number, school number) | Available (staged, _SUBPROGRAMS - SAVED) |
| DATGET | SST969 | Retrieve the system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | SST969 (twice) | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | SST969 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SST969 (twice) | Date format conversion (YMD to DMY and back) | Available (CTLSRC; staged with real content) |
| SGM525 | SST969 | Calendar date validity check (8-digit) | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SST969 (twice) | Date year-range validation (supplies its own message) | Available (staged with real content) |
| DAT505 | SST969 | 8-digit to 6-digit date conversion with century | Available (staged with real content) |
| IDATE | SST969 | Calendar date validity check (6-digit system form) | Available (staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST969FM | SST969 | The selection screen (also declares a print portion that no staged output specification references) | Available (SCSRC) -- staged with this module |
| TBLSTR | SST969 (and SST632) | School/store master: existence check and name echo | Available; file definition staged (TBLSTR.pf in _SUBPROGRAMS, key STRNUM) |
| WRKDLC | SST969, SST632 (both), read by SST970JQ | School-selection list, one member per run (key: store + department) | Available; file definition staged (WRKDLC.pf in _SUBPROGRAMS) |
| MENUPRF | SST969 (and SST632) | AS/400 profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SST969 (and SST632) | Control record read once at start; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| TBLSTX | SST632, SGM527 | School extension (active-school flag); referenced only through those utilities | Not found (definition not staged; see _SUBPROGRAMS README) |
| SCHUAL | SGM527 | School access authority records | Available; definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by SST969CL) | Option 8228 = print job queue name | Available (CTLSRC); definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| MBRROLL | MBRGET | Member-name roll for work files | Not found (definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SST969' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter a single school | That school must exist (TBLSTR) and be authorized for the user (SGM527) | Message 02 on failure; the check is not re-run at accept time for the multi-select path (the utility performs its own checks) |
| Multi-select schools | The SST632 utility lists only authorized schools and checks each marked school via SGM527 (its source is staged) | Any per-school rejection presentation inside SST632 is its own |
| Blank school scope | No additional in-screen check | "All authorized schools" scope: whether the batch listing actually restricts rows to the user's authorized schools is Unable to determine from source code (SST970JQ not staged) |

Risk note: the listing covers class-level student activity and GIRO /
direct-debit status (financial) data. No per-school filter is visible in this
module's staged source beyond the entry gate and the entered-school checks; the
blank-scope enforcement lives in the unstaged batch job. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Eight of the fifteen table slots are defined and all eight are used
by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | School selected does not exist. | Entered school number not found in the school (store) table |
| 02 | You are not authorised to access this school. | SGM527 authority check fails for the entered school |
| 03 | Invalid Run at Date entered. | Run at Time given with Run at Date blank, or Run at Date not a valid calendar date |
| 04 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 05 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date present but Run at Time 0 |
| 06 | Invalid Run at Time entered. | Run at Time out of range, minute or second component above 59, or (for a same-day date) not after the current system time |
| 07 | Year/Month must not be blank. | Year/Month left blank |
| 08 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is displayed verbatim on the error
line when it flags a date. The description line shown in the school name area
when nothing is selected reads "(Blank = all authorised schools)"; after a
successful multi-selection it reads "Multi-selected".

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch listing program not staged | SST970JQ is not in staging: the report content, layout, source files (class activity and GIRO status data), and whether the listing is restricted to the user's authorized schools cannot be documented. | BR-019, BR-020; US-006 |
| Blank-scope authorization unverifiable | With School left blank the screen applies no school filter; enforcement for "all authorized schools" must live in the unstaged batch job. | BR-004; US-002, US-006 |
| Accepted runs leave their member behind | The selection-list member is deleted only on cancel (Cmd 01). After accept it persists for the batch job; any cleanup afterwards is inside the unstaged SST970JQ (Unable to determine from source code). | BR-002, BR-022; US-006, US-007 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-003, BR-010, BR-014, BR-015 |
| User number defaults to 0 | If the signed-in profile has no MENUPRF row, the internal user number is 0; the SGM527 authority check then runs with user number 0. Outcome: Unable to determine from source code. | BR-003, BR-006 |
| Unused key-list and unmatched screen fields | A store key list (user number plus store) is declared but the actual lookup uses the school number alone; the header Time field and the two control lines are output fields the staged program never assigns (control lines only fill if the menu control read succeeds). Harmless, as-coded. | BR-003, BR-005 |
| Display file declares a print portion | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listing is produced by the batch program. | US-001 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | BR-019; US-006 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SST970JQ** (the batch report generator) so the
   end-to-end report behaviour -- the class active-count and GIRO/direct-debit
   status logic and the school scoping -- is known and documented.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Retire the member-per-run scratch list**: a session table or spool
   parameter would replace the MBRGET/ADDMBR/ZAPMBR member roll mechanism and
   the leftover-member issue after accepted runs.
4. **Clarify the blank-scope authorization model**: decide and document
   whether "all authorized schools" filtering belongs in the request or in the
   report program, and make it testable.
5. **Clean up dead artefacts**: the unused store key list, the unassigned
   header Time field, and the unused print portion in the display file.
6. **Keep the schedule rules as business policy**: the paired run-at
   date/time rules (both or neither, not in the past, same-day time in the
   future) are consistent and can be lifted directly into a modern scheduler
   form.

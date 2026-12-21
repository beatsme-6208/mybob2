# Account Payable Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Account
Payable Listing module (SPM812) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user select which account payable reports to run, for which
school(s), with an optional minimum-amount filter, an optional scheduled run date and
time, and an optional email delivery of the data in Excel format. The selection is handed
to a controller that submits the report program (SPM813JQ) as a batch job named AP_RPT.

**DDS screen references:** SCRN1 (single record with all selection fields) -- confirmed
from local read of 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF.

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

The Account Payable Listing module ("Account Payable Reports As At" on screen) is a
selection screen that schedules the account payable report run. It does not print or
produce the reports itself; it collects the run parameters and hands them to a batch job.

The screen shows: the system date and title at the top; a School field (number plus
resolved name, with the hint "Blank = all authorised schools"); three report selection
flags; an "Additional Criteria" section with a minimum record amount; a "To receive data
in EXCEL format by email Y/N?" flag; and a "Run at Date" / "Run at Time" pair for
optional scheduling.

The three reports that can be marked (at least one is required):

| Flag | Screen label |
|---|---|
| Report 1 | 1. Details by School,Base, Course - Unit |
| Report 2 | 2. Summary By School, Item Month |
| Detail Report | 3. Detail by Student with Contact - Information |

School scope: the user can enter a single school number (validated against the School
Master and checked against the user's authorisation), use Cmd02 (Multi School) to open
the multi-school picker (SST632) and mark any number of authorised schools, or leave the
field blank to cover all schools the user is authorised for.

After a successful Accept, the controller submits the report program SPM813JQ as batch
job AP_RPT on the job queue configured in the system options table (question 8228),
either immediately or at the entered date/time, and then announces the job via the shared
message program MSGJOBQ.

| Property | Value |
|---|---|
| Module Name | Account Payable Listing |
| Primary Program | SPM812 |
| Controller | SPM812CL |
| Screen File | SPM812FM (record format SCRN1) |
| Primary Database Files | WRKDLC (selected-schools work file, multi-member) |
| Related Files | TBLSTR (School Master), MENUPRF (User Profile Preferences), MENUCTL (System Control) |
| Business Area | Music School Administration -- Account Payable |

---

## 2. How to Access This Module

This module is accessed from the Account Payable area of the Music School Administration
menu. The exact menu option number is Unable to determine from source code.

**Note:** unlike most modules in this family, the staged controller (SPM812CL) contains
NO program-level authentication call (no SGM580, no GETUSR). Entry control for this
module is therefore applied at the menu level; the exact menu-level control is Unable to
determine from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Account Payable Listing |
| 3 | Select the option |
| 4 | The controller creates a work-file member and opens the selection screen (no program-level auth gate in the staged source) |
| 5 | The "Account Payable Reports As At" screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SPM812-User-Stories.md.

- **US-001:** Open the account payable report selection screen
- **US-002:** Choose the school scope (single, multi, or all authorised)
- **US-003:** Select the reports, amount filter, and email download option
- **US-004:** Schedule the report run for a future date and time
- **US-005:** Accept the selection and have the report job submitted
- **US-006:** Cancel the run and have the temporary work file cleaned up

---

## 4. Business Rules

### BR-001: No Program-Level Entry Gate in the Staged Controller

**Rule:** The controller (SPM812CL) performs no school-user authentication call before
opening the selection screen. The staged source contains no SGM580 or GETUSR call in
either SPM812CL or SPM812.

**Business Impact:**
- Access to this module is controlled by the calling menu (menu-level authorisation).
- The menu-level control mechanism is Unable to determine from source code.
- The only user-specific security check performed is the per-school access authority
  check (BR-006) for a keyed school.

Source: SPM812CL.CLP lines 12-41 (PGM through CALL SPM812 -- no auth call present);
SPM812.RPG lines 43-62 (entry PLIST and mainline -- no auth call present).

---

### BR-002: Signed-In User Profile Resolves to an Internal User Number

**Rule:** On startup the module looks up the signed-in user profile in the User Profile
Preferences file (MENUPRF). If the profile is registered, its user number becomes the
internal user number used for the school access authority check; if the profile is not
registered, the internal user number is 0.

Source: SPM812.RPG lines 36-37 (USERID from system area), 58-60 (CHAIN MENUPRF by USERID;
not found -> internal user number 0; found -> internal user number = user number).

---

### BR-003: Screen Initial Values

**Rule:** When the screen opens: the title line shows "Account Payable Reports As At";
the School number is blank (zero) and the School name shows the hint "(Blank = all
authorised schools)"; the scope flag is "blank = all"; and the system date (with
century) is shown at the top right. The report flags, amount, download flag, and schedule
fields are left as the user will key them.

Source: SPM812.RPG subroutine INIT lines 325-358 (WTRNUM zero, WTRNAM = DSC,2, MTRNUM
'N', TITLE from the TTL constant, system date via DATGET/DATCHG/DATE10/DAT507) and
constants lines 360-365.

---

### BR-004: School Field Is Optional -- Blank Means All Authorised Schools

**Rule:** The School number may be left blank. When blank, the run covers all schools the
user is authorised for; the scope flag is set to "blank = all" and the hint "(Blank = all
authorised schools)" is shown. When a school number is keyed, it must pass the checks in
BR-005 and BR-006.

Source: SPM812.RPG subroutine CHKSTR lines 291-294 (school number zero -> name = DSC,2
hint) and WRTDTA lines 260-262 (school number zero -> scope flag 'N').

---

### BR-005: A Keyed School Must Exist in the School Master

**Rule:** When a school number is keyed (and the screen is not in multi-school mode), it
must exist in the School Master; its full name is then displayed next to the field.

**Business Impact:**
- Fail: "School selected does not exist." is shown and the School field is highlighted.

Source: SPM812.RPG lines 94 (CHKSTR only in non-multi mode), 296-304 (CHAIN TBLSTR; not
found -> ERR,1 + highlight 21, GOTO START; found -> name = school master name).

---

### BR-006: The User Must Be Authorised for the Keyed School

**Rule:** After a keyed school is found in the School Master, the shared school access
authority program SGM527 checks whether the signed-in user's internal user number is
authorised for that school (checking the user access level control and, failing that, the
sales team/staff area assignment where the school is active). If the user is not
authorised, the entry is rejected before anything else is validated.

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown and the School field is highlighted.

Source: SPM812.RPG lines 305-317 (MOVEL blank to the authority result, CALL SGM527 with
internal user number + school number, result not 'Y' -> ERR,2 + highlight 21, GOTO
START) and staged SGM527.rpg lines 55-79 (SCHUAL chain first; then MKTSLP chain-type
area with TBLSTX school-active check).

---

### BR-007: Cmd02 (Multi School) Opens the Multi-School Picker

**Rule:** Pressing Cmd02 (Multi School) opens the multi-school picker program SST632.
That picker lists the schools the user is authorised for and lets the user mark any
number of them with 'X'; its selection is written into the per-run work file (WRKDLC).

If SST632 returns that at least one school was selected:
- the scope flag becomes "multi-selected";
- the School number is cleared to blank and the School name shows "Multi-selected";
- the School fields become write-protected for the rest of the session (the user cannot
  then key a single school);
- the single-school validation (BR-005/BR-006) is skipped while write-protected.

If SST632 returns that nothing was selected:
- the scope flag becomes "blank = all";
- the School fields are released and the hint "(Blank = all authorised schools)" is shown.

Source: SPM812.RPG lines 77-91 (Cmd02: CALL SST632; 'Y' -> WTRNUM 0, WTRNAM blanked then
DSC,3, write-protect indicator 22 on; otherwise indicator 22 off, DSC,2, scope flag
'N'); staged SST632.rpg (picker: authorised-school listing, X marks, Cmd07 writes
selections to WRKDLC and returns 'Y' when any exist, 'N' otherwise; Cmd01 clears the
work file and returns 'N').

---

### BR-008: At Least One Report Must Be Selected

**Rule:** Of the three report flags (Report 1, Report 2, Detail Report), at least one
must be marked 'X'. The flags are passed unchanged to the report job.

**Business Impact:**
- Fail: "At least one report must be selected." is shown and all three report fields are highlighted.

Source: SPM812.RPG lines 97-103 (all three flags not 'X' -> highlights 27, 28, 25,
ERR,3, GOTO START).

---

### BR-009: The Excel Download Flag Must Be Y or N

**Rule:** The "To receive data in EXCEL format by email Y/N?" field must contain 'Y' or
'N' (blank is not accepted). The flag is passed unchanged to the report job.

**Business Impact:**
- Fail: "Please enter 'Y'-Yes or 'N'-No for download data." is shown and the field is highlighted.

Source: SPM812.RPG lines 106-111 (flag not 'Y' and not 'N' -> highlight 29, ERR,9, GOTO START).

---

### BR-010: Email Download Requires an Email Address in the Employee Master (Warning Only)

**Rule:** When the download flag is 'Y', the shared program SGM670 checks whether the
signed-in user has an email address in the employee master (the user is resolved to a
staff number via the User Profile Preferences, the company is taken from the company
control file, and the employee master is checked for a non-blank email). If no email
address is found, the error line is set to "You do not have email address in employee
master."

**Important (finding):** this check is NON-BLOCKING. After showing the message the
program continues with the schedule validation and will still accept the selection; the
download flag 'Y' is passed to the job regardless. Whether the job then delivers or
suppresses the email is Unable to determine from source code (SPM813JQ not staged).

Source: SPM812.RPG lines 113-121 (flag 'Y' -> CALL SGM670; result not 'Y' -> error line
cleared then ERR,10 set; NO GOTO START) and staged SGM670.rpg lines 19-39 (company from
GLCNTL first record, staff number from MENUPRF, SYSEMP chain, email non-blank -> 'Y').

---

### BR-011: Minimum Record Amount Filter Is Optional

**Rule:** The "Print Records With Amount >=" field (two decimals) is optional; 0 (or
blank, which is treated as 0) means all records. The value is passed to the report job,
where it is used to filter records by amount. How the report applies the filter is
Unable to determine from source code (SPM813JQ not staged).

Source: SPM812FM.DSPF lines 99-104 (label, field, "( 0 for all records )"); SPM812CL.CLP
lines 56, 61-62, 69-71 (amount converted to character and passed to SPM813JQ).

---

### BR-012: Run at Date and Time Are Both Optional -- Blank Means Run Now

**Rule:** The Run at Date and Run at Time fields are both optional. If both are blank
(zero), no schedule validation runs and the job is submitted immediately.

Source: SPM812.RPG lines 126-131 (both fields zero -> GOTO SKIP, bypassing all schedule
checks); SPM812CL.CLP lines 58, 69-72 (run at date zero -> immediate SBMJOB without
schedule date/time).

---

### BR-013: Run at Time Cannot Be Given Without a Run at Date

**Rule:** If the Run at Time is filled in but the Run at Date is blank, the entry is
rejected.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the Run at Date field is highlighted.

Source: SPM812.RPG lines 135-139 (date zero while the skip test failed -> highlight 31,
ERR,5, GOTO START).

---

### BR-014: Run at Date Must Be a Valid Calendar Date Within the Allowed Year Range

**Rule:** A non-blank Run at Date (keyed as DDMMYYYY) is converted to a 6-digit date
(DDMMYY plus century) by the shared program DAT505 and then validated as a real
calendar date by the shared program IDATE. A second shared program (DAT506) then checks
the year range; DAT506 writes its own message text into the error line when it rejects
the date.

**Business Impact:**
- Fail (IDATE): "Invalid Run at Date entered." is shown, field highlighted.
- Fail (DAT506): the message supplied by DAT506 is shown, field highlighted.

Source: SPM812.RPG lines 141-154 (DAT505 conversion, IDATE check, error 'Y' -> ERR,5 +
highlight 31) and lines 159-167 (DAT506 year range; error 'Y' -> DAT506 message moved to
error line + highlight 31).

---

### BR-015: Run at Date Must Not Be Before the Current Date

**Rule:** The validated Run at Date is converted to year-month-day (century plus 6-digit
date) and compared with the current system date. A date earlier than today is rejected.
Today and future dates are accepted (a future date schedules the job).

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the Run at Date field is highlighted.

Source: SPM812.RPG lines 169-191 (DATCHG to year-month-day; century less than current
century -> ERR,6; same century and date less than current date -> ERR,6).

---

### BR-016: Run at Time Rules (Range, Components, Not in the Past)

**Rule:** When a Run at Date is given, the Run at Time (keyed as 6 digits, HHMMSS) must:
(a) not be zero -- "Run at Time can only be 0 if the Run at Date is blank.";
(b) not exceed 23:59:59;
(c) have a minute component of 00-59 and a second component of 00-59; and
(d) if the Run at Date is today, not be earlier than the current system time.

**Known anomaly (finding):** the staged source computes the minute component as
(time divided by 100) and the second component as the WHOLE time value copied, with no
modulo. Read literally, condition (c) is only satisfied by time values 000001 to 000059
(i.e. 00:00:01 to 00:00:59); any time whose value is 60 or more is rejected by the
"second component greater than 59" test. The evident intent (consistent with every other
program in this template family) is minute = value 100 to 9999 / 100 remainder 100 and
second = value remainder 100. The live behaviour should be verified before relying on
scheduled times.

**Business Impact:**
- Fail (a): "Run at Time can only be 0 if the Run at Date is blank." (time highlighted)
- Fail (b) or (c): "Invalid Run at Time entered." (time highlighted)
- Fail (d): "Invalid Run at Time entered." (time highlighted)

Source: SPM812.RPG lines 195-199 (zero -> ERR,7), 201-206 (below 0 or above 235959 ->
ERR,8), 208-221 (minute = time DIV 100; second = whole time copied; either above 59 ->
ERR,8), 223-230 (date = today and time below system time -> ERR,8).

---

### BR-017: Accept Writes the Single Selected School into the Work File

**Rule:** On Accept, in single-school mode (not write-protected) with a school keyed, the
module marks the scope flag "multi-selected" (meaning: specific schools are recorded in
the work file) and writes the school into the per-run work file (WRKDLC) if it is not
already present there (the multi-school picker has already written its selections into
the same member). With a blank school, nothing is written and the scope flag stays
"blank = all" -- the job will then cover all schools the user is authorised for (the
filtering happens in the report job, Unable to determine from source code).

Source: SPM812.RPG subroutine WRTDTA lines 248-281 (not write-protected and school not
zero -> scope flag 'Y', work store = school, CHAIN WRKDLC, not found -> write; school
zero -> scope flag 'N') and SPM812CL.CLP lines 36-38 (the member is created and the file
overridden to it before the screen opens).

---

### BR-018: The Controller Submits the Report Job and Announces It

**Rule:** After the screen returns status 'OK', the controller: resolves the target job
queue from the system options table (question number 8228, via the shared program
MENU16, which returns the option's alpha value as the job queue name); converts the
amount to character; and submits the report program SPM813JQ as batch job named AP_RPT
on that queue, passing the three report flags, the scope flag, the work-file member
name, the amount, and the download flag. If a Run at Date was given, the job is
scheduled with that date and time; otherwise it runs immediately. After submission the
controller calls the shared message program MSGJOBQ with the message source 'AP_Rpt' to
announce the job to the user.

The contents of the reports and the internal behaviour of SPM813JQ are Unable to
determine from source code (SPM813JQ not staged). The meaning of options question 8228
is Unable to determine from source code (OPTIONS definition not staged).

Source: SPM812CL.CLP lines 51-73 (CHGVAR 8228, CALL MENU16, RUNQ = alpha value, amount
to character, scheduled or immediate SBMJOB CALL SPM813JQ ... JOB(AP_RPT) JOBQ, CALL
MSGJOBQ 'AP_Rpt'); staged MENU16.rpg (chain OPTIONS by question number, return the five
option fields).

---

### BR-019: Return (Cmd01) Cancels the Run and Cleans Up the Work File

**Rule:** Pressing Cmd01 (Return) at any point sets the status to 'KA' and ends the
screen program. The controller then deletes the temporary work-file member (ZAPMBR),
removes all file overrides, and ends without submitting anything.

Source: SPM812.RPG lines 69-72 (Cmd01 -> status 'KA', GOTO ENDPGM) and SPM812CL.CLP
lines 43-45, 75-77 (status 'KA' -> ZAPMBR on the WRKDLC member; then DLTOVR *ALL, ENDPGM).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Account Payable Listing] --> B[Controller: obtain a work-file member, add it to WRKDLC, override WRKDLC to it]
    B --> C[Screen opens: blank school with all-authorised hint, no report marked, no schedule]
    C --> D{User action}
    D -- Cmd01 Return --> Z1[Status KA: controller deletes the work-file member, removes overrides, ends, nothing submitted]
    D -- Cmd02 Multi School --> P1[SST632 picker: mark one or more authorised schools, selections written to the work-file member]
    P1 -- at least one marked --> P2[School field blanked and write-protected, label Multi-selected, scope multi-selected]
    P1 -- none marked --> P3[School field released, label Blank = all authorised schools, scope blank]
    P2 --> V
    P3 --> V
    V{School field valid}
    V -- multi mode, check skipped --> R
    V -- blank, accepted --> R
    V -- exists in School Master and user authorised --> R
    V -- not in School Master --> E1[Error: School selected does not exist, field highlighted] --> C
    V -- not authorised for school --> E2[Error: not authorised to access this school, field highlighted] --> C
    R{At least one report marked X}
    R -- no --> E3[Error: At least one report must be selected, report fields highlighted] --> C
    R -- yes --> D1{Download flag Y or N}
    D1 -- no --> E4[Error: enter Y or N for download, field highlighted] --> C
    D1 -- yes --> M{Download Y with no email in employee master}
    M -- yes --> W1[Warning shown: no email address, NOT blocking, continue]
    M -- no --> S
    W1 --> S
    S{Run at date and time both blank}
    S -- yes, immediate run --> A1
    S -- date blank, time given --> E5[Error: Invalid Run at Date, date highlighted] --> C
    S -- date given --> S1{Date a valid calendar date, in year range, not before today}
    S1 -- no --> E6[Error on run at date, date highlighted] --> C
    S1 -- yes --> T1{Time given}
    T1 -- no --> E7[Error: time can only be 0 if date is blank, time highlighted] --> C
    T1 -- yes --> T2{Time within range, components 00 to 59, not in the past if today}
    T2 -- no --> E8[Error: Invalid Run at Time, time highlighted] --> C
    T2 -- yes --> A1{Cmd07 Accept pressed}
    A1 -- Enter without accept --> C
    A1 -- yes --> A2[Single school written to work-file member if absent, status OK]
    A2 --> J{Controller: run at date given}
    J -- yes --> J1[SBMJOB SPM813JQ named AP_RPT to configured job queue with schedule date and time]
    J -- no --> J2[SBMJOB SPM813JQ named AP_RPT to configured job queue immediately]
    J1 --> J3[MSGJOBQ announces AP_Rpt, overrides removed]
    J2 --> J3
```

Narrative:

1. The user selects the module from the menu. SPM812CL obtains a new member name from
   the shared member utility, creates a member in the WRKDLC work file, and overrides
   WRKDLC to it. There is no program-level authentication gate in the staged controller.
2. SPM812 opens the "Account Payable Reports As At" screen with a blank school (hint:
   blank = all authorised schools), no reports marked, and no schedule.
3. The user sets the school scope (keyed school, Cmd02 multi-school, or blank), marks
   the reports, sets the amount filter, the email download flag, and optionally the run
   date/time. Every Enter runs the validation chain; any failure highlights the field and
   redisplays the screen.
4. Cmd07 (Accept) writes the single keyed school into the work-file member (when
   applicable) and returns status 'OK'. The controller resolves the job queue (options
   question 8228), submits SPM813JQ as batch job AP_RPT (scheduled or immediate), and
   announces it via MSGJOBQ. Cmd01 (Return) deletes the work-file member and ends.

---

## 6. Validation Rules

| ID | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | School (every Enter, unless multi mode) | Must exist in the School Master | "School selected does not exist." |
| V-002 | School (every Enter, unless multi mode) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Report flags (every Enter) | At least one of the three flags marked 'X' | "At least one report must be selected." |
| V-004 | Download flag (every Enter) | Must be 'Y' or 'N' | "Please enter 'Y'-Yes or 'N'-No for download data." |
| V-005 | Download flag = 'Y' | Email address in employee master (SGM670) | "You do not have email address in employee master." -- WARNING ONLY, not blocking |
| V-006 | Run at Date / Time | If time given, date must be given | "Invalid Run at Date entered." |
| V-007 | Run at Date | Must be a valid calendar date (IDATE) | "Invalid Run at Date entered." |
| V-008 | Run at Date | Must be within the allowed year range (DAT506) | Message supplied by DAT506 |
| V-009 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at Time | Must not be zero when a date is given | "Run at Time can only be 0 if the Run at Date is blank." |
| V-011 | Run at Time | Must be 00:00:00-23:59:59 with minute and second components 00-59 (as staged, see BR-016 anomaly) | "Invalid Run at Time entered." |
| V-012 | Run at Time | If date is today, must not be before the current system time | "Invalid Run at Time entered." |

---

## 7. Data Entities

### Selected-Schools Work File (WRKDLC)

**Purpose:** Multi-member work file holding the schools selected for the run. A member
is created per session by the controller (MBRGET/ADDMBR) and the file is overridden to
it. The multi-school picker (SST632) writes its marked schools there; a single keyed
school is written on Accept (WRTDTA) if not already present. On Cancel the member is
deleted (ZAPMBR); on Accept the member survives so the batch job can read it (the member
name is passed to SPM813JQ). Note the file's DDS name ("Delivery Charge Work File") and
charge fields are legacy from another purpose; only the store field is used here.
Staged at 01_SOURCE_FILE\_SUBPROGRAMS\WRKDLC.pf.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only here; used to validate the keyed
school and display its name. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

### User Profile Preferences (MENUPRF)

**Purpose:** Maps a user profile to an internal user number plus personal menu defaults.
Read-only here; used to resolve the internal user number for the SGM527 authority check.
Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name shown in the screen header and the footer
line. Read-only (single control record). Staged at
01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### System Options (OPTIONS) -- via MENU16

**Purpose:** Table of system questions. Question 8228 supplies the job queue name for
report jobs. Read-only via MENU16. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf; the
meaning of question 8228 is Unable to determine from source code.

### Authority and Reference Files Used by SGM527 / SST632 / SGM670

- **SCHUAL (User Access Level Control):** user number + store number -> access level.
  Read by SGM527 (staged in _SUBPROGRAMS\SCHUAL.pf). The F-spec in SPM812 is commented
  out (legacy residue).
- **MKTSLP (sales team/staff area assignment):** used by SGM527 when no direct SCHUAL
  row exists (chain-type area only, as currently active). Definition not staged:
  Unable to determine from source code.
- **TBLSTX (school business status):** school-active flag checked by SGM527 and by the
  SST632 picker listing. Definition not staged: Unable to determine from source code.
- **SYSEMP (employee master):** email address checked by SGM670. Definition not staged:
  Unable to determine from source code.
- **GLCNTL (company control):** first record supplies the company number used by SGM670.
  Staged at 01_SOURCE_FILE\_SUBPROGRAMS\GLCNTL.pf.
- **MBRROLL (member roll):** work-file member counter used by MBRGET. Definition not
  staged: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM812CL | Controller (work file setup, screen call, job submission) | This module |
| SPM812 | Main screen program | This module |
| SST632 | Multi-school picker (Cmd02); writes selections to WRKDLC | Available (staged in _SUBPROGRAMS\SST632.rpg) |
| SGM527 | School access authority check (keyed school) | Available (staged in _SUBPROGRAMS\SGM527.rpg) |
| SGM670 | Email-address check for Excel download (warning only) | Available (staged in _SUBPROGRAMS\SGM670.rpg) |
| DAT505 | Date conversion (DDMMYYYY to DDMMYY + century) | Available (staged in _SUBPROGRAMS\DAT505.rpg) |
| IDATE | Calendar date validation (JDA shared utility) | Available (staged in _SUBPROGRAMS\IDATE.rpg) |
| DAT506 | Date year-range validation (writes its own message) | Available (staged in _SUBPROGRAMS\DAT506.rpg) |
| DATCHG | Date format conversion (SYS to YMD) | Available (CTLSRC; staged as placeholder in _SUBPROGRAMS) |
| DATGET | Retrieve current system date | Available (CTLSRC; staged as placeholder in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| MBRGET | Obtain next available work-file member name | Available (staged in _SUBPROGRAMS\MBRGET.rpg per README) |
| ADDMBR | Add member to the WRKDLC work file | Available (staged in _SUBPROGRAMS\ADDMBR.clp per README) |
| ZAPMBR | Delete the work-file member on Cancel | Available (staged in _SUBPROGRAMS\ZAPMBR.clp per README) |
| MENU16 | Read system options question 8228 (job queue name) | Available (CTLSRC; staged in 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg) |
| MSGJOBQ | Announce the submitted job to the user | Available (CTLSRC; staged in _SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP) |
| SPM813JQ | The account payable report job itself (submitted in batch) | Not found |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| WRKDLC | Update (keyed; multi-member) | Selected schools; member created/overridden per session, deleted on Cancel |
| TBLSTR | Read | School validation and name |
| MENUPRF | Read | User profile to internal user number |
| MENUCTL | Read | Screen header/footer |
| OPTIONS | Read (via MENU16) | Job queue name for question 8228 |
| SCHUAL | Read (via SGM527) | Direct user-to-school access level |
| MKTSLP / TBLSTX | Read (via SGM527, SST632) | Area assignment and school-active status; definitions not staged |
| SYSEMP / GLCNTL | Read (via SGM670) | Employee email and company number |
| MBRROLL | Update (via MBRGET) | Member name counter |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in the staged controller (no SGM580 / GETUSR call); entry control is at the menu level (Unable to determine from source code) |
| Per-school authority | SGM527 checked for the keyed school (error 2); SST632 lists only authorised schools for multi-select; the report job is expected to filter to authorised schools when the scope is "all" (Unable to determine from source code, SPM813JQ not staged) |
| Internal user number | Resolved from MENUPRF at startup; 0 when the profile is unknown |
| Write authority | The screen program writes only to the WRKDLC work file (per-run member); the controller creates/deletes work-file members |
| Failure behaviour | No silent-exit auth gate exists; an unauthorised school entry is rejected on screen with an error message |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 60 characters
each).

| ID | Message Text | When Shown | Highlighted Field |
|---|---|---|---|
| ERR,1 | "School selected does not exist." | Keyed school not found in the School Master | School (indicator 21) |
| ERR,2 | "You are not authorised to access this school." | SGM527 rejects the keyed school | School (indicator 21) |
| ERR,3 | "At least one report must be selected." | None of the three report flags marked 'X' | Report 1, Report 2, Detail Report (27, 28, 25) |
| ERR,5 | "Invalid Run at Date entered." | Date blank while time given; or IDATE rejects the date | Run at Date (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at date earlier than the system date | Run at Date (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Time zero while a date is given | Run at Time (32) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range, bad components, or earlier than now when date is today | Run at Time (32) |
| ERR,9 | "Please enter 'Y'-Yes or 'N'-No for download data." | Download flag neither 'Y' nor 'N' | Download flag (29) |
| ERR,10 | "You do not have email address in employee master." | SGM670 finds no email and download flag is 'Y' | Download flag area (none set -- warning only) |

> **Note:** ERR,4 ("Please use 'X' only") is declared in the array but never assigned in
> the staged source of this program. The DAT506 year-range message is written by DAT506
> itself into the error line, not from this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report program not staged | SPM813JQ (the actual AP report job) is not in staging. What the three reports contain, how the amount filter and the "all schools" scope are applied, and what the Excel email delivery does when no email exists cannot be documented. | BR-011, BR-018, BR-010 |
| No program-level auth gate | SPM812CL performs no SGM580/GETUSR check, unlike the rest of this module family. If the menu-level control is weaker than for other modules, this module may be exposed. Verify the menu option's authorisation on the live system. | BR-001 |
| Email check is a warning, not a block | Selecting 'Y' for the Excel download with no email address shows a message but the selection is still accepted and the job is still submitted with 'Y'. The user may expect the download to be blocked. | BR-010 |
| Run-at-time decomposition anomaly | As staged, the minute/second component checks use the whole time value for the seconds test, so only times 00:00:01 to 00:00:59 can pass with a date. The intended rule (any HH:MM:SS with 00-59 components) differs. Shared template quirk across this program family. Verify live behaviour. | BR-016 |
| Work file repurposed | WRKDLC is named "Delivery Charge Work File" and carries charge fields from another purpose; only the store field is used here. Confusing for maintainers. | BR-017 |
| Options question 8228 undocumented | The job queue used for AP report jobs comes from system options question 8228 via MENU16; the question's description text is not staged. | BR-018 |
| Legacy residue | Commented-out SCHUAL F-spec, commented-out multi-school WRTDTA loop (replaced by the single-school write), unused (INUSR#, STRNUM) key list, declared-but-unused error message ERR,4, and the DDS screen text "Event performance reporting selection screen" (copy-paste residue) all remain in the staged source. | -- |

---

## 12. Considerations for Modernisation

1. **Add the standard entry gate.** Bring SPM812CL in line with the module family by
   adding the school-user authentication call (or document and accept the menu-level
   control).

2. **Make the email check blocking (or make it clearly informational).** Decide whether
   "download = Y with no email" should block the Accept or merely inform; the current
   behaviour is in between.

3. **Fix the time decomposition.** Replace the minute/second extraction with proper
   modulo arithmetic (or native time handling) so scheduled times other than
   00:00:01-00:00:59 work as intended.

4. **Recover or rebuild SPM813JQ.** The report job must be located or rewritten before
   any migration can guarantee identical reporting.

5. **Replace shared date utilities with built-in date handling.** DATGET, DATCHG, DATE10,
   DAT505, DAT506, DAT507, and IDATE can be replaced by native IBM i RPG IV date/time
   types.

6. **Clean up the legacy residue.** Remove the commented-out SCHUAL F-spec, the old
   multi-school WRTDTA loop, the unused key list, the unused error message, and the
   copy-pasted DDS screen text; rename or re-document the WRKDLC repurposing.

7. **Document options question 8228.** The job queue selection is invisible on the
   screen; a configuration reference for question 8228 would help operations.

---

*End of SPM812 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF*
*Business rules traced to local staged source: SPM812.RPG, SPM812CL.CLP, SPM812FM.DSPF, plus staged references TBLSTR.pf, MENUPRF.pf, MENUCTL.pf, WRKDLC.pf, OPTIONS.pf, SCHUAL.pf, GLCNTL.pf, SGM527.rpg, SGM670.rpg, SST632.rpg, DAT505.rpg, DAT506.rpg, MENU16.rpg, MBRGET.rpg, ADDMBR.clp, ZAPMBR.clp, MSGJOBQ.CLP*
*Document standard: Business View v2 | December 2026*

# Extract Students Recs By Postal Dis
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Extract
Students Recs By Postal Dis module (SST555) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (selection screen -- print dimension, school, student
intake From/To Yr/Mth, record status, postal sector printing selection) -- confirmed from
local read of SST555FM.

**Module shape:** The user marks exactly one print dimension (Course Base, Course Code, or
Course Unit), optionally gives a single school (otherwise a multi-school picker is forced),
gives a student intake period (From Yr/Mth to To Yr/Mth, YYYYMM), chooses active/inactive/
both student records, and chooses either "Print All Postal Sector" or "To Select Postal
Sector". The selection screens for the chosen dimension (and, if needed, the postal sectors)
open in sequence. The record writers (SST557/SST560/SST561) then run in the interactive
program and fill per-run work files. One background job (SST555JQ) is submitted immediately;
it calls the unstaged SST562, builds the e-mail message file and the CSV stream file, and
e-mails the CSV to a configured recipient.

**Staged source note:** Two staged folders exist for this module:
`01_SOURCE_FILE\SST555_Extract_Students_By_PostalDist\` (uppercase extensions) and
`01_SOURCE_FILE\SST555_Extract_Students_Recs_By_PostalDis\` (lowercase extensions). The
uppercase folder is the primary (newer) copy -- it carries the 031214 e-mail-address-check
modification stamps; the lowercase copy is near-identical but lacks those stamps. All facts
in this document are taken from the PRIMARY uppercase folder.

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

The Extract Students Recs By Postal Dis module lets an authorised user extract student
records grouped by postal district, for a chosen student intake period. The user picks ONE
of three grouping dimensions (by Course Base, by Course Code, or by Course Unit), scopes the
extract to one or more schools, and chooses the postal sectors to include (all of them, or a
hand-picked set). The resulting records are written to per-run work files during the
interactive run, and a background job assembles and e-mails the extracted data as a CSV.

| Property | Value |
|---|---|
| Module Name | Extract Students Recs By Postal Dis |
| S No | S530 |
| Primary Program | SST555 |
| Controller | SST555CL |
| Background Job | SST555JQ (staged) |
| Screen File | SST555FM |
| DDS Record Formats | SCRN1 (selection screen) |
| Dimension Writers | SST557 (Base), SST560 (Course), SST561 (Course Unit) -- not staged |
| Final Extract Step | SST562 (not staged) |
| Sector/Dimension Pickers | SST556, SST558, SST559, SST640 (not staged), SST632 (staged in _SUBPROGRAMS) |
| CSV/Email Helpers | DEV584, DEV568, SMLFTPC1 (not staged) |
| Business Area | Music School Administration |

The extracted data is delivered as an e-mail attachment. The CSV stream file is copied from
the per-run SCGIRX member as PC-ASCII with LF record delimiters and an ENQ (X'05') field
delimiter (not a comma), and the e-mail message body is copied from the per-run SGPOST1
member. The exact row layout of SCGIRX is defined by the unstaged writers, so the CSV column
list is Unable to determine from source code.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Extract
Students Recs By Postal Dis"). The exact menu option number was not confirmed from source
code.

The staged entry point (SST555CL) calls SGM580 with school code 'SCH', user profile, minimum
access level 1, and program name 'SST555'; if authentication does not return 'OK', the
program ends immediately. The screen (SST555) additionally requires the user to have an
e-mail address in the employee master (SGM670, active since 031214) before the selection can
be accepted. The former store-authorization check (SGM527) is commented out -- see BR-003.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Extract Students Recs By Postal Dis option (SGM580 authentication runs first) |
| 4 | The selection screen (SCRN1) opens -- Student Records defaults to A (active) |
| 5 | Mark X against exactly one of: Course Base / Course Code / Course Unit |
| 6 | Optionally enter a School number; leave blank to use the multi-school picker |
| 7 | Enter the Student Intake From Yr/Mth and To Yr/Mth (YYYYMM); choose the record status (blank/A/I) |
| 8 | Mark exactly one printing selection: Print All Postal Sector or To Select Postal Sector |
| 9 | Press Cmd07 (Accept) -- the dimension picker, (if needed) multi-school picker, (if needed) sector selection, and the record writer run in sequence |
| 10 | The background job SST555JQ is submitted immediately and a job queue notification is sent |

---

## 3. User Stories

### US-001: Open the Module and Pass the Access Checks

A user selects the module from the menu; the system authenticates the user (SGM580) and
requires a valid e-mail address (SGM670) before the selection can be accepted.

- The user must be authenticated with school code 'SCH' at minimum access level 1 for program SST555.
- The user must have an e-mail address in the employee master; otherwise the screen cannot be accepted (BR-002).

### US-002: Choose How the Records Are Grouped

The user marks exactly one print dimension: by Course Base, by Course Code, or by Course
Unit. The corresponding dimension selection screen then opens (BR-004, BR-011).

### US-003: Scope the Extract to Schools

The user either enters a single school (which must exist) or leaves the field blank, in which
case the multi-school picker (SST632) is forced and at least one school must be selected
(BR-005, BR-006).

### US-004: Choose the Intake Period, Record Status, and Postal Sectors

The user gives the student intake period (From/To Yr/Mth), chooses active, inactive, or both
student records, and chooses either all postal sectors or a hand-picked set (BR-007 to
BR-010, BR-012).

### US-005: Receive the Extracted Data by E-Mail

After accepting, the writers produce the records and a background job e-mails the CSV to the
configured recipient; no e-mail is sent when there is no data; a job queue message announces
completion (BR-014 to BR-019).

---

## 4. Business Rules

### BR-001: The User Is Authenticated Against School Code 'SCH' at Minimum Level 1

**Rule:** Before anything else, the controller retrieves the user profile and calls SGM580
with school code 'SCH', the user profile, minimum access level 1, program name 'SST555', and
receives back the user number, access level, authorized store, and special level. If SGM580
does not return 'OK', the program ends without showing any screen.

**Business Impact:**
- Users without school access at level 1 or above cannot open the module.
- The authorized store (&STRNUM) and special level (&SPELVL) returned by SGM580 are NOT
  passed on to SST555 or the background job in the staged source -- they are retrieved but
  unused downstream.

**Source:** SST555CL lines 42-45 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR
&USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' THEN(GOTO END)).

---

### BR-002: The User Must Have an E-Mail Address in the Employee Master

**Rule:** At screen start (and re-checked on every screen return), the system calls SGM670
with the user profile. If the result is not 'Y', the error "You do not have email address in
employee master." is displayed and the selection cannot be accepted.

**Business Impact:**
- Users without an e-mail address in the employee master can view the screen but can never
  submit the extract.
- This gate is active (modification 031214).

**Source:** SST555 lines 109-115 (startup: MOVE *BLANKS QDWNYN; CALL SGM670; IF QDWNYN IFNE
'Y' -> MOVEL ERR,15 ERROR) and lines 130-133 (on every return: IF QDWNYN IFNE 'Y' -> ERR,15,
GOTO START).

---

### BR-003: The Store-Authorization Check Is Disabled (Commented Out)

**Rule:** A former check (modification 18023) called SGM527 with the user number and the
entered school to test whether the user is authorized for that school. In the staged source
the SGM527 call and its error branch are commented out, leaving only the store-existence
check (BR-005). The error "You are not authorised to access this school." (ERR,14) is
therefore not reachable in the staged source.

**Business Impact:**
- Any authenticated user can extract for ANY school that exists -- there is no per-school
  restriction in the staged source.
- Whether the live system still enforces school authorization at the menu layer is Unable to
  determine from source code.

**Source:** SST555 lines 210-221 (MOVEL *BLANK OUTCDA; SGM527 call and IFEQ/ELSE branch
commented out; live code is the trailing ENDIF only).

---

### BR-004: Exactly One Print Dimension Must Be Marked With X

**Rule:** The user must mark the letter X against exactly one of the three dimensions:
Course Base (OPT1), Course Code (OPT2), or Course Unit (OPT3). A value other than X or
blank in any box is refused; zero boxes or two or more boxes marked is refused.

**Business Impact:**
- Fail (wrong mark): "Please select by 'X' !" -- the offending box highlighted.
- Fail (none or more than one marked): "Please select only One from the THREE listed !" --
  the marked box(es) highlighted.

**Source:** SST555 lines 139-198 (per-box IFNE *BLANK ANDNE 'X' -> ERR,13; six combination
tests -> ERR,01 with the appropriate indicator set).

---

### BR-005: A Single School, If Given, Must Exist and Is Written to the Per-Run File

**Rule:** If the user enters a school number, the number must exist in the store master
(TBLSTR); if it does, the store short name is displayed next to the field, and the store
number is written (update, replace if present) to the per-run WRKDLC member under the store
key. A blank school means the multi-school picker will be used (BR-006).

**Business Impact:**
- Fail: "School specified is not exist, please check !" -- school field highlighted.
- The per-run store selection carries the school scope into the pickers and writers.

**Source:** SST555 lines 200-229 (INSTR CHAINTBLSTR 98 -> ERR,11, indicator 24; on match
WTRNAM = STSHRT; then INSTR CHAINWRKDLC 87 -> WSTORE = INSTR, WRITER WRKDLC).

---

### BR-006: With No School Entered, the Multi-School Picker Is Forced and Must Return a Selection

**Rule:** In every dimension branch, if no school was entered (INSTR = 0), the multi-school
picker (SST632) is called. If the picker does not return 'Y' (a school selected), the error
"No School being selected, please check !" is shown and the screen is redisplayed.

**Business Impact:**
- A school scope (single or multiple) is always in force -- the extract can never run
  unscoped at the school level.
- SST632 is staged in _SUBPROGRAMS; its own selection mechanics are documented by its
  source.

**Source:** SST555 lines 377-385, 408-416, 462-470, 493-501, 547-555, 578-586 (INSTR IFEQ 0
-> CALL SST632 PARM *BLANK MSCH; MSCH IFNE 'Y' -> ERR,3, indicator 24, GOTO START).

---

### BR-007: The Student Intake From Yr/Mth Is Mandatory, Valid, and Within the Allowed Year Range

**Rule:** The From Yr/Mth must not be blank (zero). It must form a real calendar month (the
system builds a first-day date from the month and validates it), and it must fall within the
year range accepted by the shared year range validator (DAT506), which displays its own
message on failure.

**Business Impact:**
- Fail (blank): "Student Intake From Date must not be blank !"
- Fail (invalid month): "Intake From Date is not valid !"
- Fail (out of year range): the shared validator's own message.
- In every case the From field is highlighted.

**Source:** SST555 lines 233-271 (INYMFR IFEQ 0 -> ERR,04, indicator 25; month build via
DAT507; SGM525 validity -> ERR,7; DAT506 year range -> validator message).

---

### BR-008: The Student Intake To Yr/Mth Is Mandatory, Valid, In-Range, and Not Before the From Month

**Rule:** The To Yr/Mth is checked exactly like the From month (mandatory, valid calendar
month, within the allowed year range), and additionally must not be earlier than the From
month.

**Business Impact:**
- Fail (blank): "Student Intake To Date must not be blank !"
- Fail (invalid month): "Intake To Date is not valid !"
- Fail (out of year range): the shared validator's own message.
- Fail (To earlier than From): "Student Intake To Date cannot be earlier that From Date !"
  -- both month fields highlighted.

**Source:** SST555 lines 273-311 (INYMTO checks, ERR,05/ERR,8, indicator 26) and lines 313-317
(INYMFR IFGT INYMTO -> ERR,06, indicators 25+26).

---

### BR-009: Student Record Status Is Blank, A, or I -- With A Default of A

**Rule:** The Students Records field accepts blank (both active and inactive), 'A' (active),
or 'I' (inactive). Any other value is refused. The field is pre-set to 'A' at program start
(modification 17082; previously blank). Per the 17/08/2012 and 18/02/2013 modifications,
active/inactive is judged against the FIRST DAY of the To Yr/Mth: Active = student end date
>= 1st day of To Yr/Mth; Inactive = student end date < 1st day of To Yr/Mth.

**Business Impact:**
- Fail: "Please input 'A' or 'I' only !" -- status field highlighted.
- The screen shows the definitions and a pink advisory: "Note: If select all active &
  inactive students, pls specify school" -- this advisory is display text only; the staged
  code does not enforce a school when the status is blank.

**Source:** SST555 line 78 (MOVEL 'A' RECSTS, 17082); lines 321-327 (RECSTS validation,
ERR,09, indicator 27); program header lines 14-25 (active/inactive criteria); SST555FM lines
115-122 (screen text and note).

---

### BR-010: Exactly One Printing Selection Must Be Marked

**Rule:** The user must mark exactly one of the two printing selections: "Print All Postal
Sector" (SEL1) or "To Select Postal Sector" (SEL2). Both blank or both marked is refused.
(Unlike the dimension boxes, the selection boxes are tested for blank/non-blank only -- the
character entered is not required to be X.)

**Business Impact:**
- Fail: "Please select either one of the Printing Selection !" -- both selection boxes
  highlighted.

**Source:** SST555 lines 331-343 (SEL1 IFEQ *BLANK AND SEL2 IFEQ *BLANK -> ERR,10; SEL1
IFNE *BLANK AND SEL2 IFNE *BLANK -> ERR,10; indicators 28+29).

---

### BR-011: The Print Dimension Drives Which Selection Screen and Writer Runs

**Rule:** The marked dimension selects the path:
- Course Base: the school/dimension selection screen SST558 opens (with the user number); a
  return other than 'KG' reopens the main screen; the writer SST557 runs.
- Course Code: the course selection screen SST640 opens; a return other than 'Y' reopens the
  main screen; the writer SST560 runs.
- Course Unit: the course unit selection screen SST559 opens; a return other than 'Y'
  reopens the main screen; the writer SST561 runs.

All three writers receive the user number, From Yr/Mth, To Yr/Mth, and the record status.
The writers themselves are not staged.

**Business Impact:**
- The user is taken through the dimension's own selection screen (for example, picking which
  base or course to extract) before the records are written.
- What records each writer produces (filters, output fields, how WRKDEM/SCGIRX are filled)
  is Unable to determine from source code (writers not staged).

**Source:** SST555 lines 350-430 (Base branch: SST558, SST557), 436-516 (Course branch:
SST640, SST560), 521-601 (Course Unit branch: SST559, SST561).

---

### BR-012: All Postal Sectors vs a Hand-Picked Set

**Rule:**
- "Print All Postal Sector" (SEL1): the per-run postal list (WRKIMG) is cleared, then every
  postal sector in the postal table (MKTPSC) is copied into it (the sector description is
  moved to the list record's number field).
- "To Select Postal Sector" (SEL2): the sector selection screen SST556 opens (with the user
  number); a return other than 'KG' reopens the main screen. SST556 is not staged.

**Business Impact:**
- With "all sectors", the postal list is rebuilt from the postal table on every run.
- With "select sectors", the picked set is held for the writers; the exact mechanics of
  SST556 are Unable to determine from source code.

**Source:** SST555 lines 360-375 / 445-460 / 530-45 (clear WRKIMG; SETLL/READ MKTPSC,
MOVEL MSPDIS WCNUMB, WRITER WRKIMG) and lines 401-423 / 503-508 / 588-593 (SEL2 -> CALL
SST556).

---

### BR-013: One Background Job Is Submitted Immediately -- There Is No Scheduling

**Rule:** After the writers have run, the controller submits exactly one background job
(SST555JQ) with the per-run member name and the To Yr/Mth (numeric-to-character conversion,
modification 080812). The job is submitted with no schedule -- it starts immediately on the
menu-configured job queue. (This module has no run-at date/time fields, unlike the
enrolment download modules.)

**Business Impact:**
- The user cannot defer the run; the extract starts as soon as the user accepts.
- The pre-080812 submission (member name only) is preserved as a comment for reference.

**Source:** SST555CL lines 90-96 (commented old SBMJOB; CHGVAR &INYMTC VALUE(&INYMTO);
SBMJOB CALL PGM(SST555JQ) PARM(&MBR1 &INYMTC) JOB(SST555JQ) JOBQ(&JOBQ) -- no SCDDATE).

---

### BR-014: The Job Queue Name Comes From the Menu System (Option 8228)

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 8228 (via MENU16). The queue name is not hardcoded.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change.
- If the menu option value is missing or empty, the job queue resolution behaviour depends
  on MENU16 -- Unable to determine from source code.

**Source:** SST555CL lines 83-88 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &JOBQ = &CTLQAL).

---

### BR-015: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SST555JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the extract job completes.

**Source:** SST555CL line 98 (CALL MSGJOBQ PARM('SST555JQ')).

---

### BR-016: Seven Per-Run Work Members Isolate Concurrent Runs

**Rule:** The controller obtains a unique member name (MBRGET) and adds and overrides seven
per-run members: WRKBSE (by Course Base), WRKDPT (by Course Code), WRKTER (by Course Unit),
WRKDLC (by Store), WRKIMG (by Store Postal Code), WRKDEM (store student records), and
SCGIRX (store student records output). The background job re-overrides WRKDEM and SCGIRX to
the same member, adds/overrides its own SGPOST1 message member, and removes SGPOST1,
WRKDEM, and SCGIRX at the end.

**Business Impact:**
- Concurrent users do not interfere with each other: each run works on its own members.
- On cancel, the controller removes the five selection members (WRKBSE, WRKDLC, WRKTER,
  WRKDPT, WRKIMG); the WRKDEM and SCGIRX removals are commented out in the controller
  (080812) -- but since no job is submitted on cancel, those members are left in place until
  reused or purged. This is a minor storage-hygiene observation.

**Source:** SST555CL lines 51-73 (MBRGET; ADDMBR/OVRDBF x7), lines 100-107 (END1: DLTOVR
FILE(*ALL); ZAPMBR x5 live, x2 commented); SST555JQ lines 52-60 (OVRDBF WRKDEM/SCGIRX;
ADDMBR/OVRDBF SGPOST1) and lines 138-141 (END: DLTOVR; ZAPMBR SGPOST1/WRKDEM/SCGIRX).

---

### BR-017: The Final Extract Step (SST562) Runs in the Background Job

**Rule:** At the start of the background job, SST562 is called with the To Yr/Mth (the
parameter passed by the controller, modification 080812). SST562 is not staged.

**Business Impact:**
- The role of SST562 in preparing the final data (for example, filtering WRKDEM/SCGIRX by
  the To month) is Unable to determine from source code.

**Source:** SST555JQ lines 55-57 (CHGVAR &INYMTO VALUE(&INYMTC); CALL SST562 PARM(&INYMTO);
the pre-080812 no-parameter call is preserved as a comment).

---

### BR-018: No E-Mail Is Sent When There Is No Data

**Rule:** After the e-mail message stream file is copied, the job checks for the message ID
CPF2817 ("No records in file"). If it occurs, the job jumps to END -- the CSV copy, the
target lookups, and the e-mail are all skipped, and cleanup still runs.

**Business Impact:**
- When the extract produced no records, no e-mail is sent; the job cleans up and ends.

**Source:** SST555JQ line 79 (MONMSG MSGID(CPF2817) EXEC(GOTO CMDLBL(END)) after the SGPOST1
copy). Two further MONMSG CPF2817 statements appear after the CSV copy (lines 101 and 103);
the second has the GOTO END action.

---

### BR-019: The CSV and Message Are Copied to Stream Files and E-Mailed to a Configured Recipient

**Rule:** The job builds the e-mail via the unstaged helpers: DEV584 retrieves/creates the
message text (with a built-in default note explaining the house-type codes), DEV568 builds
the stream-file names, and the SGPOST1 member is copied to a CRLF-delimited fixed-length
message stream file, then the SCGIRX member is copied to a PC-ASCII, LF-delimited CSV stream
file with the ENQ (X'05') field delimiter and period decimal point. The e-mail message and
attachment targets are looked up from the menu system (options 0200 and 0214 via MENU55),
and SMLFTPC1 delivers the attachment. The menu comment says "optione# 200 & 214" (sic) but
the code reads 0200 and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- The CSV uses an ENQ character as the field separator rather than a comma -- recipients
  must handle that delimiter.
- SMLFTPC1, DEV584, DEV568, and the target semantics are Unable to determine from source
  code (not staged).
- The default e-mail note text (house-type legend: H=HDB, A=Aptment, C/K=Bldg,Condo,
  U=Walkup, S=Landed, B/G/P/W=ReferSingPost) is embedded in the job source with the
  original spelling.

**Source:** SST555JQ lines 43-46 (&MSGTX1 default), lines 62-79 (DEV584, DEV568 MSG 36,
CPYTOIMPF SGPOST1), lines 86-103 (DEV568 CSV 37, CPYTOIMPF SCGIRX with FLDDLM(X'05')),
lines 112-135 (MENU55 0200/0214, SMLFTPC1).

---

### BR-020: Cmd01 (Return) Cancels the Run and Removes the Selection Members

**Rule:** Pressing Cmd01 sets the command key to 'KA' and returns to the controller, which
removes the five selection work members (WRKBSE, WRKDLC, WRKTER, WRKDPT, WRKIMG) and clears
all file overrides. No job is submitted.

**Business Impact:**
- Cancelling at any point before acceptance discards the run cleanly; nothing is submitted.

**Source:** SST555 lines 124-127 (*INKA -> CMDKEY 'KA', GOTO END) and SST555CL lines 79-81,
100-107 (IF &CMDKEY = 'KA' THEN(GOTO END1); END1 cleanup).

---

## 5. Process Flow

1. The user selects Extract Students Recs By Postal Dis from the menu. The controller
   authenticates the user via SGM580 ('SCH', minimum level 1, program 'SST555'); on failure
   the program ends.
2. The controller obtains a unique member name (MBRGET) and creates and overrides seven
   per-run work members (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX), then
   calls SST555 with eleven parameters.
3. SST555 opens the MENUCTL system control record for the screen header, builds the system
   date with century (DATE10 + DAT507), chains the user preference record (MENUPRF) for the
   logged-on user (retrieving a user number used by the commented-out store check), and
   checks the e-mail address (SGM670) -- showing ERR,15 at startup if missing.
4. SCRN1 is displayed. The user marks one dimension (Base/Course/Course Unit), optionally
   gives a school, gives the From/To intake months, sets the record status (default A), and
   marks one printing selection (all sectors / select sectors).
5. On each screen return the system validates (in order): e-mail address present; each
   dimension box is X or blank; exactly one dimension marked; school exists (if entered) and
   is written to the per-run store file; From month mandatory/valid/in-range; To month
   mandatory/valid/in-range; To not before From; record status blank/A/I; exactly one
   printing selection.
   - Any failure: the relevant error message is shown and the offending field(s)
     highlighted; the screen is redisplayed.
6. **Cmd01 (Return):** the run is abandoned (CMDKEY = 'KA'); the controller removes the
   selection members and ends without submitting anything.
7. **Cmd07 (Accept), all validations passed:** the dimension branch runs:
   - Base: SST558 school/dimension selection; (all sectors: rebuild the postal list from the
     postal table) or (select sectors: SST556 selection screen); if no school was entered,
     the SST632 multi-school picker runs and must return a selection; the SST557 writer runs.
   - Course: SST640 course selection; same sector handling; SST560 writer.
   - Course Unit: SST559 course unit selection; same sector handling; SST561 writer.
8. SST555CL looks up the target job queue name from menu option value 8228 (MENU16),
   converts the To Yr/Mth to character, and immediately submits the background job
   SST555JQ (member name + To Yr/Mth).
9. SST555CL sends the job queue notification (MSGJOBQ, identifier "SST555JQ") and ends.
10. The background job SST555JQ re-overrides the WRKDEM and SCGIRX members, calls SST562
    (not staged) with the To Yr/Mth, creates the SGPOST1 message member, builds the message
    and CSV stream files (DEV584/DEV568 + CPYTOIMPF x2), and -- if records exist (CPF2817
    guard) -- looks up the e-mail targets (MENU55 options 0200/0214) and e-mails the CSV via
    SMLFTPC1.
11. At END the job clears all overrides and removes the SGPOST1, WRKDEM, and SCGIRX
    members.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Extract Students Recs By Postal Dis from menu] --> B[Controller SGM580 auth SCH min level 1]
    B -- not OK --> Z0[Program ends]
    B -- OK --> C[Seven per-run members created and overridden, SST555 called]
    C --> D[SCRN1 selection screen, record status defaults to A]
    D --> E{Cmd01 Return pressed}
    E -- yes --> F[CMDKEY KA, selection members removed, no job submitted]
    E -- no --> G{User has email address in employee master}
    G -- no --> D
    G -- yes --> H{Exactly one dimension marked X: Base, Course, or Course Unit}
    H -- no --> D
    H -- yes --> I{School valid when entered and written to per-run store file}
    I -- no --> D
    I -- yes --> J{From and To Yr/Mth valid, in range, To not before From}
    J -- no --> D
    J -- yes --> K{Record status blank, A, or I}
    K -- no --> D
    K -- yes --> L{Exactly one printing selection marked}
    L -- no --> D
    L -- yes --> M{Dimension branch}
    M -- Base --> N[SST558 school and base selection]
    M -- Course --> O[SST640 course selection]
    M -- Course Unit --> P[SST559 course unit selection]
    N --> Q{Printing selection}
    O --> Q
    P --> Q
    Q -- all sectors --> R[Postal list rebuilt from postal table into per-run WRKIMG]
    Q -- select sectors --> S[SST556 sector selection screen]
    R --> T{School entered}
    S --> T
    T -- no --> U[SST632 multi-school picker, must return a selection]
    T -- yes --> V[Writer runs: SST557 Base, SST560 Course, SST561 Course Unit]
    U -- none selected --> D
    U -- selected --> V
    V --> W[Controller looks up job queue from menu option 8228 via MENU16]
    W --> X[SBMJOB SST555JQ immediate, member name plus To Yr/Mth]
    X --> Y[MSGJOBQ notification SST555JQ, controller ends]
    Y --> AA[Job calls SST562 with To Yr/Mth, builds message and CSV stream files]
    AA --> AB{Records exist}
    AB -- no --> AC[CPF2817, e-mail skipped, cleanup]
    AB -- yes --> AD[MENU55 targets 200 and 214, SMLFTPC1 e-mails the CSV]
    AD --> AC
```

---

## 6. Validation Rules

| Order | Field / Condition | Check | Failure |
|---|---|---|---|
| 1 | E-mail address | Present in the employee master (SGM670) | ERR,15 "You do not have email address in employee master." -- no field highlight |
| 2 | Course Base / Course Code / Course Unit boxes | Each box is X or blank | ERR,13 "Please select by 'X' !" -- the box highlighted |
| 3 | Dimension combination | Exactly one of the three boxes marked | ERR,01 "Please select only One from the THREE listed !" -- the marked box(es) highlighted |
| 4 | School (entered) | Exists in the store master | ERR,11 "School specified is not exist, please check !" -- school highlighted |
| 5 | From Yr/Mth | Not zero (blank) | ERR,04 "Student Intake From Date must not be blank !" -- From highlighted |
| 6 | From Yr/Mth | Forms a valid calendar month | ERR,07 "Intake From Date is not valid !" -- From highlighted |
| 7 | From Yr/Mth | Within the allowed year range (DAT506) | Validator's own message verbatim -- From highlighted |
| 8 | To Yr/Mth | Not zero (blank) | ERR,05 "Student Intake To Date must not be blank !" -- To highlighted |
| 9 | To Yr/Mth | Forms a valid calendar month | ERR,08 "Intake To Date is not valid !" -- To highlighted |
| 10 | To Yr/Mth | Within the allowed year range (DAT506) | Validator's own message verbatim -- To highlighted |
| 11 | From vs To | To not earlier than From | ERR,06 "Student Intake To Date cannot be earlier that From Date !" -- both highlighted |
| 12 | Record status | Blank, A, or I only | ERR,09 "Please input 'A' or 'I' only !" -- status highlighted |
| 13 | Printing selection | Exactly one of the two boxes marked | ERR,10 "Please select either one of the Printing Selection !" -- both highlighted |
| 14 | Multi-school picker (no school entered) | The picker must return a selection | ERR,03 "No School being selected, please check !" -- school highlighted |
| 15 | Dimension/sector pickers | Must return their accept key (KG/Y) | No message -- the main screen is simply redisplayed |

All validations run on every screen return; highlights are cleared at the start of each
return. DAT506 failures do not use the local ERR array: the validator returns its own
message (up to 34 characters) which is copied verbatim into the ERROR field.

---

## 7. Data Entities

### System Control

MENUCTL (BIBASSRC/CTLSRC). Screen descriptions and footer shown on SCRN1. Chained read-only
at startup.

| Field | Business meaning |
|---|---|
| System Name Centred | Top-of-screen system name (CTLCTR) |
| Screen Footer | Bottom-of-screen footer (CTLSCR) |

### User Profile

*USRID (QSYS pseudo file). The logged-on IBM i user profile, used for SGM580 authentication
and the MENUPRF chain.

### User Preference

MENUPRF (BIBASSRC/CTLSRC; definition not staged). One preference record per user profile.
Chained read-only at startup; a 5-digit user number is retrieved but is referenced only by
the commented-out store check (BR-003).

### Store

TBLSTR (staged in _SUBPROGRAMS). The store master. Chained on the entered school number to
validate it (ERR,11 if missing) and to display the store short name (STSHRT). The per-run
store selection (WRKDLC) carries the chosen single store into the pickers and writers.

| Field | Business meaning |
|---|---|
| Store Number | 3-digit store code; chain key |
| Store Name / Short Name | Displayed on SCRN1 (short name, STSHRT) |

### Postal Sector

MKTPSC (definition not staged). The postal sector table. When "Print All Postal Sector" is
selected, every sector record is read and the sector description (MSPDIS) is copied into the
per-run postal list (WRKIMG).

| Field | Business meaning |
|---|---|
| Postal Sector Description (MSPDIS) | Copied into the per-run postal list record |

### Per-Run Work Files

Created by the controller (one member name shared by all seven files):

| File | Purpose (per the program header) | Used By |
|---|---|---|
| WRKBSE | Selection list by Course Base | SST558 / SST557 (pickers/writers not staged) |
| WRKDPT | Selection list by Course Code | SST640 / SST560 |
| WRKTER | Selection list by Course Unit | SST559 / SST561 |
| WRKDLC | Selection list by Store | Written by SST555 (single store); staged layout is the "Delivery Charge Work File" -- repurposed |
| WRKIMG | Postal list by Store Postal Code | Built by SST555 (all sectors) / SST556 (select sectors) |
| WRKDEM | Store student records | Written by the writers; re-overridden and removed by the job |
| SCGIRX | Store student records (output) | Written by the writers; copied to the CSV stream file by the job |
| SGPOST1 | E-mail message body | Created by the job; copied to the message stream file |

Definitions for WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, and SGPOST1 are not staged; the
field layouts are Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SST555 | SST555CL | Selection screen (11 parameters) | Available (staged in this module folder) |
| SST555JQ | SST555CL (SBMJOB) | Background job (2 parameters) | Available (staged in this module folder) |
| SGM580 | SST555CL | School user authentication ('SCH', min level 1) | Available (staged in _SUBPROGRAMS) |
| MBRGET | SST555CL | Next available work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST555CL (x7), SST555JQ (x1) | Add per-run member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST555CL (x5 live), SST555JQ (x3) | Remove per-run work member | Available (staged in _SUBPROGRAMS) |
| MENU16 | SST555CL | Job queue name lookup (option 8228) | Available (CTLSRC) |
| MSGJOBQ | SST555CL | Job queue completion notification | Available (CTLSRC) |
| DATE10 | SST555 | System date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST555 (x3) | Date format conversion (YMD<->DMY) | Available (staged in _SUBPROGRAMS) |
| SGM670 | SST555 | E-mail address check (ACTIVE gate) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST555 (x2) | Month validity (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST555 (x2) | Year range validation | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST555 (call commented out) | Store authorization check | Available (staged in _SUBPROGRAMS) -- NOT called (BR-003) |
| SST558 | SST555 (Base branch, x1) | School/base dimension selection | Not found |
| SST557 | SST555 (Base branch) | Record writer by Course Base | Not found |
| SST640 | SST555 (Course branch, x2) | Course dimension selection | Available (staged in _SUBPROGRAMS) |
| SST560 | SST555 (Course branch, x2) | Record writer by Course Code | Not found |
| SST559 | SST555 (Course Unit branch, x2) | Course unit dimension selection | Not found |
| SST561 | SST555 (Course Unit branch, x2) | Record writer by Course Unit | Not found |
| SST556 | SST555 (select-sector branches, x3) | Postal sector selection screen | Not found |
| SST632 | SST555 (no-school branches, x6) | Multi-school picker | Available (staged in _SUBPROGRAMS) |
| SST562 | SST555JQ | Final extract step (To Yr/Mth) | Not found |
| DEV584 | SST555JQ | E-mail/message text | Not found |
| DEV568 | SST555JQ (x2) | Document/stream-file names | Not found |
| SMLFTPC1 | SST555JQ | E-mail/FTP delivery | Not found |
| SMLFTPCL | SST555JQ (call commented out) | Former FTP helper | Not found (call commented out) |

### Database Files Used

| File | Library | Role | Availability |
|---|---|---|---|
| SST555FM | BIBASSRC/SCSRC | SCRN1 selection screen | Available (staged) |
| MENUCTL | BIBASSRC/CTLSRC | System control (header/footer) | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | User preference (user number; unused downstream) | Available (CTLSRC) -- definition not staged |
| TBLSTR | staged in _SUBPROGRAMS | Store master (school validation) | Available (staged) |
| MKTPSC | not staged | Postal sector table (all-sector list source) | Not found |
| WRKBSE | not staged | Per-run selection by Course Base | Not found |
| WRKDPT | staged in _SUBPROGRAMS | Per-run selection by Course Code ("Vendor/Dept/Sub Dept" layout, repurposed) | Available (staged) -- definition is a repurposed layout |
| WRKTER | not staged | Per-run selection by Course Unit | Not found |
| WRKDLC | staged in _SUBPROGRAMS | Per-run selection by Store ("Delivery Charge Work File" layout, repurposed) | Available (staged) -- definition is a repurposed layout |
| WRKIMG | not staged | Per-run postal list by Store Postal Code | Not found |
| WRKDEM | not staged | Per-run store student records | Not found |
| SCGIRX | not staged | Per-run store student records (CSV source) | Not found |
| SGPOST1 | not staged | Per-run e-mail message body | Not found |
| *USRID | QSYS | Logged-on user profile | Available (system) |

---

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in the controller with school code 'SCH', minimum access level 1, program 'SST555' | Active; the program ends if the result is not 'OK' (BR-001) |
| E-mail gate | SGM670 in SST555 at startup and on every return | Active (031214); blocks acceptance without an e-mail address (BR-002) |
| Store authorization | SGM527 check commented out (18023) | ERR,14 unreachable; no per-school restriction in the staged source (BR-003) |
| Record locking | No locking of business records -- SST555 chains the masters read-only; its writes are the per-run selection members (WRKDLC) and the per-run postal list (WRKIMG) | Job runs are isolated by per-run member names |
| File overrides | The controller creates/seven overrides and clears them (DLTOVR FILE(*ALL)) at the end on both paths; the job re-overrides WRKDEM/SCGIRX, creates SGPOST1, clears all overrides, and removes its three members | Per-run isolation throughout (BR-016) |
| Job queue | Target queue name from menu option value 8228 (MENU16) | Configuration, not code (BR-014) |
| E-mail targets | From menu options 0200/0214 (MENU55) | Configuration, not code (BR-019) |

---

## 10. Error Messages

All error messages are stored in a compile-time ERR array in SST555 (15 elements, 60
characters each, starting at element 1) and displayed in the ERROR field (row 22, columns
11-70, RED).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Please select only One from the THREE listed !" | Zero or two or more dimension boxes marked | The marked box(es) (*IN21/*IN22/*IN23 combinations) |
| ERR,2 | "School is not specify, pls input or <F2> to select school." | Defined but never referenced in the staged C-spec | (none) |
| ERR,3 | "No School being selected, please check !" | No school entered and the multi-school picker returned no selection | School (*IN24) |
| ERR,4 | "Student Intake From Date must not be blank !" | From Yr/Mth is zero | From (*IN25) |
| ERR,5 | "Student Intake To Date must not be blank !" | To Yr/Mth is zero | To (*IN26) |
| ERR,6 | "Student Intake To Date cannot be earlier that From Date !" | To earlier than From | From + To (*IN2526) |
| ERR,7 | "Intake From Date is not valid !" | From does not form a valid month | From (*IN25) |
| ERR,8 | "Intake To Date is not valid !" | To does not form a valid month | To (*IN26) |
| ERR,9 | "Please input 'A' or 'I' only !" | Record status is not blank/A/I | Status (*IN27) |
| ERR,10 | "Please select either one of the Printing Selection !" | Zero or two printing selections marked | Both selections (*IN2829) |
| ERR,11 | "School specified is not exist, please check !" | Entered school not in the store master | School (*IN24) |
| ERR,12 | "Multiple School Selected, do not need any input !" | Defined but never referenced in the staged C-spec | (none) |
| ERR,13 | "Please select by 'X' !" | A dimension box holds a value other than X or blank | The box (*IN21/*IN22/*IN23) |
| ERR,14 | "You are not authorised to access this school." | Defined; the SGM527 check that would display it is commented out (BR-003) | School (per the commented code) |
| ERR,15 | "You do not have email address in employee master." | SGM670 returns other than 'Y' (BR-002) | (none) |

Reachable: ERR,1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15 (12 of 15). Not referenced in live
code: ERR,2, ERR,12. Unreachable: ERR,14 (commented check).

DAT506 failures (From and To year ranges) do not use the local ERR array: the validator
returns its own message which is copied verbatim into the ERROR field.

**Background job error handling:** SST555JQ has one explicit guard -- MONMSG MSGID(CPF2817)
(no records in file) jumps to END and skips the CSV copy and e-mail. There is no
MONITOR/BEGMON around any CALL: if SST562, a DEV helper, or SMLFTPC1 terminates abnormally,
the remaining statements (including the cleanup) do not run. Detailed failure behaviour of
the unstaged programs is Unable to determine from source code.

---

## 11. Known Gaps and Business Risks

| Gap / Risk | Detail | Impact |
|---|---|---|
| Dimension pickers and writers not staged | SST556, SST557, SST558, SST559, SST560, SST561 are absent. | The dimension selection mechanics, the record selection criteria, and the WRKDEM/SCGIRX row layout (hence the CSV column list) are Unable to determine from source code. |
| Final extract step not staged | SST562 (called by the job with the To Yr/Mth) is absent. | Its role in the final data preparation is Unable to determine from source code. |
| E-mail helpers not staged | DEV584, DEV568, SMLFTPC1 are absent; the recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour and address handling are Unable to determine from source code. |
| Work file definitions missing | WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, MKTPSC definitions are not staged; WRKDLC/WRKDPT are staged but are repurposed layouts. | Field-level documentation of the per-run files is limited to what usage proves. |
| Store authorization disabled in staged source | The SGM527 check is commented out (BR-003); ERR,14 unreachable. | Any authenticated user can extract for any existing school in the staged source. |
| Unused auth results | SGM580 returns &STRNUM (authorized store) and &SPELVL (special level), but neither is passed downstream. | Whether authorization should have been enforced further is Unable to determine from source code. |
| Cancel leaves two work members | On cancel, the WRKDEM and SCGIRX member removals are commented out in the controller (080812); no job is submitted to clean them. | Members accumulate until reused or purged (minor storage hygiene). |
| Non-standard CSV delimiter | The CSV uses the ENQ (X'05') character as field delimiter rather than a comma (FLDDLM(X'05')). | Recipients must handle the control-character delimiter. |
| No scheduled runs | The job is always submitted immediately (no run-at date/time). | Large extracts always run at the moment of acceptance. |
| Advisory not enforced | The pink screen note "If select all active & inactive students, pls specify school" is display text only; the code does not enforce it. | Users can run both-active-and-inactive without a school (via the picker). |
| No error handling in batch | No MONITOR/BEGMON around the CALLED programs; an abnormal end skips the END cleanup (DLTOVR/ZAPMBR). | Work members/overrides may be left behind on abnormal ends. |

---

## 12. Considerations for Modernisation

1. **Restore or consciously retire the store-authorization check (BR-003).** Either
   re-implement the SGM527-equivalent check (so ERR,14 becomes reachable again) or document
   that school scoping is intentionally handled elsewhere.
2. **Pass the authorized store downstream or remove it.** SGM580 returns the user's
   authorized store, which is never used -- a modernisation could enforce per-user school
   scoping at the extract level.
3. **Standardise the CSV delimiter.** Moving from the ENQ control-character delimiter to a
   conventional comma (with quoting) would simplify downstream consumption.
4. **Recover the writer sources or re-document the CSV layout.** The five pickers/writers
   (SST556-SST561) and SST562 define the actual extract content; without them the delivered
   CSV cannot be fully specified.
5. **Decide the fate of the unused selection members on cancel.** Either restore the
   WRKDEM/SCGIRX ZAPMBR calls on the cancel path or rely on an explicit member-purge job.
6. **Add batch error containment.** A MONITOR/BEGMON around the helper calls in SST555JQ
   would guarantee the cleanup runs on abnormal ends.
7. **Offer scheduled runs.** The module submits immediately only; a run-at option (as in the
   sibling download modules) would allow deferring large extracts.
8. **Enforce or remove the "specify school" advisory.** Make the pink note a real
   validation (school required when record status is blank) or remove it to avoid
   confusion.

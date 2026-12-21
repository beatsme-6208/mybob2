# SST593 -- SMS To Cancel Exam Schedule

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S691 |
| Menu name | SMS To Cancel Exam Schedule |
| Entry program (CLP) | SST593CL |
| Interactive program | SST593 |
| Display file | SST593FM |
| Batch job program | none -- no job is submitted; the SMS build and send run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12.9 |

No rendered images are produced for this module (markdown-only build).

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full standalone Business Rules Wiki embedded)
9. User Stories (full standalone User Stories embedded)
9A. Embedded ERD (Business View) (full standalone ERD embedded)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

This module implements the "SMS To Cancel Exam Schedule" menu option (S691):
an authorized school user chooses an exam schedule batch -- by exam period
(defaulted to the current year/month), and optionally by exam code and by exam
centre -- and an SMS informing candidates that the exam schedule is cancelled
is sent for that batch.

On the screen (SST593) the user:

- sees the exam period defaulted to the current YYYYMM and can edit it;
- optionally searches an exam code with Cmd 02 (via the selection program
  SXM505) and/or enters an exam centre;
- sees a subfile of the matching exam schedule batches: exam date, exam code
  and name, centre name, batch number, start and end times, and the count of
  candidates of that batch that are still in an active status (candidate rows
  in status 'C' with an application in status 'A' or 'S');
- sees only batches whose count is greater than zero -- batches without any
  such candidate do not appear at all (this candidate-counted listing is the
  main difference from the sibling module S690);
- marks the row(s) to notify with X, and may open a row's detail view with I
  (via SXM542);
- accepts with Cmd 07 (which returns the first X-marked batch) or cancels
  with Cmd 01.

The CL wrapper (SST593CL) first performs the program access check via SGM580
with user group 'SCH', minimum access level 1 and PRGNM = 'SST593' -- the
module's own program name; there is no cross-naming quirk in this CLP. On a
cancel code other than 'OK' it ends silently without showing any screen. The
screen, the work-file setup, the SMS build (SST594) and the send (SST895) all
run in the user's interactive job: there is no SBMJOB and no MSGJOBQ anywhere
in the staged controller -- this module does not submit a batch job. On an OK
return from the screen, the controller allocates a free work member (MBRGET),
adds it to the SMS batch list file (WRKLBL) and to the SMS text file
(WRKFIL), adds the logical member (WRKLBLL1), overrides all three files to
that member with shared access, calls SST594 to build the SMS batch for the
selected batch, and -- when SST594 returns OK -- calls the shared SMS sender
SST895 (the same shared sender used by the sibling module S690). If the build
fails, the controller cleans up and re-displays the selection screen for a
retry. The controller always removes all file overrides and zaps the three
work members on every path after they are created.

The SMS content and the actual delivery live in SST594 and SST895, whose
sources are not staged: what SST594 assembles (per-candidate rows, per-
recipient text, mobile-number resolution, the hardcoded message template
number 52 noted in the screen program's header) and how SST895 delivers and
logs are all Unable to determine from source code. The module writes no master
data file; the only created data are the per-session work members, which are
destroyed at the end of every run.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SST593CL.CLP | 60 | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule\SST593CL.CLP |
| SST593.RPG | 369 | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule\SST593.RPG |
| SST593FM.DSPF | 115 | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule\SST593FM.DSPF |

Companion send members SST594 and SST895: Not found (no staged source
anywhere in 01_SOURCE_FILE). The search, detail and validator programs SXM505,
SXM542, SGM525 and DAT506: Not found.

Staged-file byte note: the staged SST593.RPG contains 32 non-ASCII bytes
(31 at column 5 and 1 at column 2 -- legacy SEU change markers in the
sequence-number area, so the affected lines remain active code, not comments;
ground truth verified: 369 lines, 94 column-7 '*' comment lines, 0 column-7
'-' lines). No document of this module reproduces those bytes. The staged CLP
and DSPF are byte-clean ASCII. All staged members use CRLF line endings and no
BOM.

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display
file, the validation logic, and the work-file setup and call orchestration,
all as traceable from the staged source. Out of scope (marked "Unable to
determine from source code" where relevant): the send programs SST594 and
SST895 (message assembly, mobile-number resolution, template 52, delivery,
logging), the search program SXM505, the detail program SXM542, the calendar
validator SGM525 and the year-range validator DAT506, SGM580's on-screen
failure presentation, and the internal layouts of the unstaged files
SXMSDHL3, SXMSDD, SXMEAP, SGMEXML1, SGMEXM, SFCSTR, WRKLBL, WRKLBLL1 and
WRKFIL.

## 2. Program Overview

### 2.1 SST593CL.CLP (CL wrapper, 60 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; on accept create and override the per-session work members; call the SMS builder SST594 and the shared sender SST895; clean up; retry on build failure |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SST593', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the module's own program name -- no cross-naming quirk |
| Files | none directly (overrides WRKLBL, WRKLBLL1, WRKFIL to the allocated member) |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SST593, IF/GOTO, CALL MBRGET, CALL ADDMBR (x2), CALL ADDLFMBR, OVRDBF (x3, SHARE(*YES)), CALL SST594, CALL SST895, DLTOVR FILE(*ALL), CALL ZAPMBR (x3) |

Declared variables: &MSGSRC (char 6), &MSGTYP (char 3), &REFSRC (char 1),
&MSGTX1 (char 256), &MSGTX2 (char 203), &MINLVL (1 0, value 1), &INNBR (5 0,
value 0), &SCH (3 0), &STRNUM (3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM
(char 8, value 'SST593'), &USRLVL (1 0), &CANCOD (char 2), &CANCO2 (char 2),
&CANCO3 (char 2), &BATCH (8 0), &MBR1 (char 8).

Flow (all in the user's interactive job; no SBMJOB, no MSGJOBQ): retrieve the
signed-in user (RTVUSRPRF, line 27); SGM580 access check (lines 28-29), GOTO
ENDALL unless &CANCOD = 'OK' (lines 30-31); SCREEN1 label: CALL SST593
PARM(&BATCH &CANCO2) (line 34) -- &BATCH is returned as the selected exam
batch (8 0), &CANCO2 as the screen outcome; GOTO ENDALL if &CANCO2 not 'OK'
(user cancelled or accepted without an X row -- no work member, no send).
Otherwise the START label: CALL MBRGET(&MBR1) for a free member name (line
38); CALL ADDMBR('WRKLBL' &MBR1); CALL ADDLFMBR('WRKLBLL1' 'WRKLBL' &MBR1);
CALL ADDMBR('WRKFIL' &MBR1); three OVRDBF overrides (WRKLBL, WRKLBLL1,
WRKFIL) to &MBR1 with SHARE(*YES) (lines 39-44). Then CALL SST594 PARM(&BATCH
&MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3) (lines 47-48) -- SST594
returns the message header and a status; IF &CANCO3 not 'OK' GOTO END (skip
the send). Otherwise CALL SST895 PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1
&MSGTX2) (lines 50-51). The END label (line 53): DLTOVR FILE(*ALL) and CALL
ZAPMBR for 'WRKLBLL1', 'WRKLBL' and 'WRKFIL' (lines 54-56); IF &CANCO3 not
'OK' GOTO SCREEN1 (re-display the selection screen for a retry, lines 57-58).
ENDALL (line 60): ENDPGM.

Structural note: unlike the sibling SST959CL (which carries a duplicated END
label), this CLP's labels (SCREEN1, START, END, ENDALL) are unique within the
staged listing, so the flow above is the flow as written.

There is no MONMSG, no return-code check on MBRGET/ADDMBR/ADDLFMBR/OVRDBF,
and no result check on SST895.

### 2.2 SST593.RPG (interactive program, OPM RPG, 369 lines)

| Attribute | Value |
|---|---|
| Header | PROGRAM NAME "SST953" (mislabeled -- matches neither the file name SST593 nor the menu; see section 23.2); DESCRIPTION "Send SMS to cancel Exam Schedule-Satellite"; DATE WRITTEN 25/05/2021; WRITTEN BY JANICE TAY; header note "Hard code message template number 52" |
| Type | OPM RPG (fixed format); 369 lines, 94 column-7 '*' comment lines, 0 column-7 '-' lines (no commented-out code); invalid high bytes at column 5 of 31 lines (plus 1 at column 2) are legacy change markers, not comment markers |
| Files | SST593FMCF (E WORKSTN, KINFDS INFDS, RRN KSFILE SCRN2 subfile), MENUCTL (I E UC, unkeyed), MENUPRF (I E K), SXMSDHL3 (I E K), SXMSDD (I E K), SXMEAP (I E K), SGMEXML1 (I E K), SGMEXM (I E K; a KRENAME F-spec at line 19 relates the names SGMEXM and GMEXML1), SFCSTR (I E K) |
| Arrays/structures | E table ERR (1 x 15 x 60) of screen messages, referenced ERR,1..ERR,9 via comma notation; INFDS DS with SFLLOC (378-379); DS TEMDAT(1-80)/TEMMM(1-60)/TEMDD(7-80) for the first-of-month date build (overlapping subfields -- see O1); SDS with USERID (254-263) |
| Entry parameters | WXSBCH (8 0, returned exam batch), WSTS (2, 'KA' on cancel / 'OK' on accept) -- matching the CL wrapper |
| Calls | DATE10, DAT507 (x3), SXM505, SGM525, DAT506, SXM542 |

Processing outline (all references to source lines of SST593.RPG):

1. Lines 40-42: OPEN/CHAIN(key 1, indicator 99 not tested)/CLOSE MENUCTL --
   the menu control record read once at start; not a gate.
2. Lines 44-46: CHAIN MENUPRF on the job user (USERID); on a miss (N95)
   INUSR# = MENUSR + 50, on a hit (95) INUSR# = 0. INUSR# is never referenced
   again (dead assignment, O2).
3. Lines 49-56: CALL DATE10 returns the current date with century (SCDATE for
   the screen); CALL DAT507 converts DMY to YMD; CURDTE (8 0) holds YYYYMMDD.
4. Lines 59-66: the exam period is defaulted to the current year/month:
   WEXMYM = CURDTE DIV 100; the selection window is derived: WEXSTD =
   WEXMYM x 100 + 1 (first day of the month), WEXEND = WEXSTD + 30.
5. Lines 68-70: KLIST KEYFDS (TBLNAM, TBLVAL) is defined but never referenced
   (dead, O2).
6. Lines 72-73: MOVEL 'KA' WSTS (initial outcome = cancel); EXSR NEWOPT loads
   the initial subfile.
7. Line 75 START tag; line 76 WRITE SCRN3 (the legend overlay); line 77 EXFMT
   SCRN1; line 78 MOVEA '000000' *IN,21 clears indicators 21-26; line 79
   blanks the error line; line 81 Z-ADD SFLLOC SFSTRT.
8. Lines 84-87: Cmd 01 (key KA): MOVEL 'KA' WSTS, GOTO END (cancel).
9. Lines 92-102: Cmd 02 (key KB, Search Exam): CALL SXM505 PARM WXMSNM
   (returns the exam number); blank WXMNAM; CHAIN SGMEXML1 -- on a hit (N95)
   copy SXMNAM to WXMNAM and SGBNUM to BASE#.
10. Lines 106-151: Validate Exam Period. WEXMYM zero -> ERR,1 + lock 21.
    Otherwise build the first-of-month date into TEMDAT (Z-ADD the year-month
    into TEMMM, then day 01 into TEMDD -- overlapping subfields, O1), convert
    to DMY (DAT507), SGM525 calendar check (bad -> ERR,2 + lock 21), DAT506
    year-range check (bad -> the utility's own message onto the error line +
    lock 21). On success the window WEXSTD/WEXEND is recomputed from the
    period (lines 145-150).
11. Lines 156-171: Validate Exam Code. Blank out WXMNAM, zero WXMNUM and
    BASE#; if WXMSNM is non-blank, CHAIN SGMEXML1 -- miss -> ERR,3 + lock 22;
    hit -> copy SXMNUM, SXMNAM and SGBNUM (BASE#).
12. Lines 174-183: Validate Exam Centre. Blank WFLOCD; if WXSSTR is non-zero,
    CHAIN SFCSTR -- miss -> ERR,8 + lock 23; hit -> copy SFLOCD to WFLOCD.
13. Lines 188-191: if the change indicator 02 is set (a field changed on
    screen), EXSR NEWOPT (reload the subfile) and GOTO START.
14. Line 200: N51 (no qualifying data) -> GOTO START (re-display empty).
15. Lines 205-237: subfile pass 1 (per-row). Zero WCNT and XRRN; DO 1..SAVRRN:
    CHAIN SCRN2 -- for each present row: an SEL other than I, X or blank is
    cleared, updated and flagged with ERR,6; SEL = 'I' sets OPT = '2' and
    CALL SXM542 (PARM YXSBCH, WRTIME 20, FRDTE 80, TODTE 80, BASE# 30, OPT 1,
    ETYPE 1), then clears and updates SEL; SEL = 'X' increments WCNT.
16. Line 239: NKG (Cmd 07 not pressed) -> GOTO START (re-display).
17. Lines 241-252: subfile pass 2 (accept). Zero YRRN; DO 1..SAVRRN: CHAIN
    SCRN2 -- the first row whose SEL = 'X' copies YXSBCH to WXSBCH, sets
    WSTS = 'OK' and GOTO END. If no X row is found the loop ends and the
    program falls through to the END tag with WSTS still 'KA' (no message 7
    is shown).
18. Lines 254-256: END tag: SETON LR, RETRN.
19. Lines 261-272: NEWOPT BEGSR: SETLL SXMSDHL3 at WEXSTD; zero RRN and
    SAVRRN; SETON 50; WRITE SCRN1 (indicator 50 -> SFLCLR); SETOF 50 51 55;
    EXSR LDSFLE.
20. Lines 276-354: LDSFLE BEGSR: SETOF 55; READ SXMSDHL3; DOW on the read --
    a row is listed only when its centre exists in SFCSTR, its centre status
    SXSSTS is not 'C', its date SXSDTE is on or before WEXEND, its exam
    matches WXMNUM when set, and its centre matches WXSSTR when set. Per
    listed row: fill YXSBCH, the display date VXSDTE (DAT507 YMD->DMY) and
    YXSDTE, the centre name YXSSTN (CHAIN SFCSTR), the exam code and name
    YXMSNM/YXMNAM (CHAIN SGMEXM on SXEXMN), the times YXSSTI/YXSETI, and
    CAND# = the count of SXMSDD rows for that batch with candidate status
    'C' whose application (SXMEAP) status is 'A' or 'S'. A row is written to
    the subfile only when CAND# is greater than zero. After the loop:
    Z-ADD 1 SFSTRT, Z-ADD RRN SAVRRN.
21. Lines 360-369: the message table block (the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section, not
    commented-out code) holding the nine message strings listed in section 17.

### 2.3 SST593FM.DSPF (display file, 115 lines)

Three records in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24),
file-level PRINT attribute unused by any output specification in the staged
program):

- SCRN2 (subfile, KEEP): the exam schedule rows, 12 held / 11 displayed
  (SFLSIZ(0012), SFLPAG(0011) defined on the control record). Columns: SEL
  (1A, B, 10,3, CHECK(ER), lock 23), VXSDTE (8Y0, O, 10,5, dd/mm/yyyy, blue),
  YXMSNM (8A, O, 10,16, yellow), YXMNAM (21A, O, 10,25), YXSSTN (8A, O, 10,47,
  pink), YXSBCH (8Y0, O, 10,56, blue), YXSSTI (4Y0, O, 10,65, yellow, hh:mm),
  YXSETI (4Y0, O, 10,71, red, hh:mm), CAND# (3Y0, O, 10,77, green); hold
  fields YXSSTR (3S0H) and YXSDTE (8S0H).
- SCRN1 (SFLCTL(SCRN2)): SFLSIZ(0012), SFLPAG(0011), CF01, CHANGE(02), CF07,
  CF02, KEEP, BLINK, OVERLAY; N50/N51 SFLDSP and SFLDSPCTL, 50 SFLCLR; SFSTRT
  (4S0H) SFLRCDNBR; 'SST593' (1,3); the CTLCTR control line (1,20, REFFLD
  CTLCTR MENUCTL); 'Date:' (1,65) and SCDATE (1,71); the reverse-video title
  ' SMS To Inform Exam Schedule Cancelled ' (2,20); 'Time:' (2,65) and the
  TIME named space (2,71, never filled -- O3); the two subfile header rows
  (8-9, columns Sel/Date/Name/Description/Centre/Batch#/Time/Time/No.Of);
  'Exam Period.......:' (4,4) with WEXMYM (6Y0, B, 4,24, lock 21) and
  '( YYYYMM )' (4,33); 'Exam Code.........:' (5,4) with WXMSNM (8A, B, 5,24,
  lock 22) and WXMNAM (5,33, pink); 'Exam Centre.......:' (6,4) with WXSSTR
  (3Y0, B, 6,24, lock 23) and WFLOCD (6,33, blue).
- SCRN3: KEEP; the CTLSCR control line (22,2, REFFLD CTLSCR MENUCTL);
  'Cmd 01 = Return' (23,2); '''I'' - View Details' (23,31, pink); ERROR
  (60A, O, 21,11, red); 'Cmd 07 = Accept' (23,64); 'Cmd 02 = Search Exam'
  (24,2); '''X'' - Sel rec to send SMS' (24,31, pink).

Command functions: CF01 (F1 = Cmd 01 Return, key KA), CF02 (F2 = Cmd 02
Search Exam, key KB), CF07 (F7 = Cmd 07 Accept, key KG) -- the key letters KA
/ KB / KG are the ones the staged RPG tests; the staged RPG contains no K-spec
indicator legend, so the F-key to key-letter mapping follows the DSPF command
functions (the conventional *INKA/*INKB/*INKG). CF03 and CF05 are not defined.
Indicator usage: 21 (Exam Period lock), 22 (Exam Code lock), 23 (Exam Centre
lock / SEL error), 50 (SFLCLR), 51 (subfile has data).

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Select an exam schedule batch (by period, optional exam code and centre) and have an SMS cancellation notice of that batch's exam schedule sent to its active candidates |
| Trigger | Menu S691 "SMS To Cancel Exam Schedule" (interactive, on demand) |
| Inputs | Exam period (YYYYMM, defaulted to current), exam code (via Cmd 02), exam centre, row markers I/X |
| Outputs | SMS batch built into per-session work files and handed to the shared SMS sender; on-screen subfile of candidate-counted exam schedule batches |
| Data written | none persistent; three per-session work members created and deleted each run |

### 3.1 Selection screen

The single interactive screen shows the control lines (menu name, date, time),
the exam period (defaulted to the current YYYYMM), the exam code and exam
centre fields (each with a name display next to it) and the subfile of
matching exam schedule batches. The legend screen (SCRN3, overlaid) shows the
command keys and the row keys and the 60-character error area. Every keypress
that the program does not specifically handle re-runs all validations and the
accept test, and reloads the subfile when a field changed (CHANGE indicator).

### 3.2 Exam code search (Cmd 02)

Cmd 02 opens the exam-code selection program SXM505, which returns a code into
the exam code field (its own screen and logic are Unable to determine from
source code -- not staged). The returned code is then chained into the exam
master to display the exam name and carry the school/base number.

### 3.3 Validation pass

On each pass the module validates, in order: exam period not blank; the
first-of-month date of the period is a real calendar date (SGM525); the period
year is within the configured range (DAT506); the exam code (if any) exists;
the exam centre (if any) exists. Each failure displays its message and locks
the offending field; the selection window (first day of the period month to
first day + 30 days) is recomputed from the validated period.

### 3.4 Subfile build

The subfile is filled by a sequential scan of the exam schedule header file
from the window start date, page by page (11 rows). A schedule row is kept
only if its centre exists, its centre status is not 'C', its exam date is on
or before the window end, and it matches the entered exam code and centre
(when set). For every kept row the module counts the batch's candidates (detail
rows in status 'C' whose application status is 'A' or 'S') and displays the
row only when the count is greater than zero.

### 3.5 Row actions

On each displayed row: I opens the batch detail view (SXM542, view-only
option); X marks the batch for the SMS; any other character resets the marker
with the "key in X or I" message. The marker is cleared and the row updated
after each action.

### 3.6 Accept and hand-off

On Cmd 07, the first X-marked row's batch number is returned to the
controller with status 'OK' and the screen program ends. The controller then
runs the work-file setup, the SMS build (SST594) and the send (SST895) as
described in section 2.1. With no X-marked row, the program ends with the
initial 'KA' status and the controller ends the job silently.

### 3.7 Controller build, send and cleanup

See section 2.1 for the full flow. Business effect: the accepted batch's SMS
cancellation message batch is assembled into a private work member and handed
to the shared SMS sender; the private work members are always removed again.
On a build failure the user is returned to the selection screen to retry.

## 4. Logical Application Structure

| Component | Layer | Responsibility |
|---|---|---|
| Calling menu | Entry | Presents S691; invokes SST593CL |
| SST593CL (CLP) | Controller | Access gate (SGM580); screen call; work-file lifecycle; build/send orchestration; cleanup; retry loop |
| SST593 (RPG) | Presentation + selection logic | Selection screen, validation, subfile build with candidate count, row actions, accept return |
| SST593FM (DSPF) | Presentation | Screen layout (3 record formats) and command keys |
| SXM505 / SXM542 | Helpers (Not found) | Exam code search popup / batch detail view |
| SGM525 / DAT506 | Validators (Not found) | Calendar validity / year range of the derived date |
| DATE10 / DAT507 | Date utilities (CTLSRC) | System date with century / format conversion |
| SST594 | SMS builder (Not found) | Assembles the message batch into the work files |
| SST895 | Shared SMS sender (Not found) | Delivery (and logging) of the assembled batch |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Work-file utilities (CTLSRC) | Member allocation, addition and removal |
| Data files (section 12) | Data | Exam schedule, candidates, applications, exam master, centre master, menu/user files, work files |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu invokes SST593CL. The controller gets the signed-in user and
   calls SGM580 (group 'SCH', minimum level 1, PRGNM 'SST593'). A non-OK
   cancel code ends the job immediately.
2. The controller calls the screen program SST593. The screen defaults the
   exam period to the current YYYYMM, loads the initial subfile (candidate-
   counted, window = first of month to first of month + 30) and waits.
3. The user edits the period / exam code / exam centre and presses Cmd 02
   (exam code search) as needed. Each pass validates the entries; failures
   lock the offending field with a message.
4. The user marks rows with X (view with I) and presses Cmd 07. If an X row
   exists, the first one's batch number and an OK status are returned;
   otherwise the program returns the initial cancel status.
5. On OK the controller allocates a free work member, adds it to WRKLBL
   (logical WRKLBLL1) and WRKFIL, overrides the three files to it (shared)
   and calls SST594 with the batch and the message header fields.
6. If SST594 returns OK the controller calls the shared SMS sender SST895;
   the delivery itself is outside the staged source.
7. The controller removes all file overrides and zaps the three work members.
   If the build had failed, it re-displays the selection screen (step 2) so
   the user can retry; otherwise it ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A["Menu S691: SMS To Cancel Exam Schedule (SST593CL)"] --> B["RTVUSRPRF: get signed-on user"]
  B --> C["CALL SGM580: school user access check, group SCH, min level 1, PRGNM SST593"]
  C --> D{"Access code OK"}
  D -- "no" --> Z1["ENDPGM: no screen, no action"]
  D -- "yes" --> E["CALL SST593: selection screen, batch and status returned"]
  E --> F{"Screen status"}
  F -- "not OK: F1 cancel or accept with no X row" --> Z2["ENDPGM"]
  F -- "OK: F7 with an X row" --> G["MBRGET free member; ADDMBR and ADDLFMBR; OVRDBF WRKLBL, WRKLBLL1, WRKFIL"]
  G --> H["CALL SST594: build SMS batch into work files"]
  H --> I{"SST594 status OK"}
  I -- "yes" --> K["CALL SST895: shared SMS sender, behaviour unstaged"]
  I -- "no" --> J["Cleanup: remove all overrides; delete 3 work members"]
  K --> J
  J --> L{"SST594 status"}
  L -- "OK" --> Z3["ENDPGM: done"]
  L -- "not OK" --> E
```

## 6. Decision Logic

| Decision | Source test | Outcomes |
|---|---|---|
| Access gate | SGM580 cancel code = 'OK' | yes: continue to screen; no: ENDPGM (silent) |
| Screen outcome | status field 'OK' or 'KA' | 'KA' (F1 or accept without X): ENDPGM; 'OK': work-file setup and build |
| Exam period blank | period field zero | yes: message 1 + lock field; no: continue validations |
| Period calendar validity | SGM525 on the first-of-month date | valid: continue year range; invalid: message 2 + lock field |
| Period year range | DAT506 on the derived date | in range: continue; out of range: DAT506 message + lock field |
| Exam code | code non-blank AND exists in exam master | blank: no filter; exists: filter + name shown; missing: message 3 + lock field |
| Exam centre | centre non-zero AND exists in centre master | blank: no filter; exists: filter + name shown; missing: message 8 + lock field |
| Row kept in subfile | centre exists, centre status not 'C', date within window, exam code filter met, centre filter met, candidate count greater than 0 | any fail: row skipped; all pass: row displayed |
| Row action | marker character | I: detail view (SXM542, view-only) then clear; X: counted for accept; other: reset + message 6 |
| Accept | F7 pressed AND at least one X row | yes: first X batch returned with 'OK'; no: end with 'KA' (silent) |
| Build result | SST594 status 'OK' | yes: call SST895, cleanup, end; no: cleanup, re-display selection screen |

## 7. State Transitions

States (logical, per run): AUTH_CHECK, SCREEN, VALIDATING, SELECTING,
ACCEPTED, WORKFILE_SETUP, BUILD, SEND, CLEANUP, DONE.

| From | Event | To |
|---|---|---|
| AUTH_CHECK | SGM580 not OK | DONE |
| AUTH_CHECK | SGM580 OK | SCREEN |
| SCREEN | F1 (Cmd 01) | DONE |
| SCREEN | F2 (Cmd 02) | VALIDATING (exam code search first) |
| SCREEN | field change / other key | VALIDATING |
| VALIDATING | any validation failure | SCREEN (field locked, message shown) |
| VALIDATING | validations pass, no F7 | SCREEN (subfile reloaded on change) |
| VALIDATING | validations pass, F7 with X row | ACCEPTED |
| VALIDATING | validations pass, F7 without X row | DONE (silent) |
| ACCEPTED | work members allocated and overridden | BUILD |
| BUILD | SST594 OK | SEND |
| BUILD | SST594 not OK | CLEANUP (then SCREEN -- retry) |
| SEND | SST895 called (return unchecked) | CLEANUP |
| CLEANUP | overrides removed, members zapped | DONE (or SCREEN on the retry path) |

No persistent state is kept between runs: the work members are created and
zapped within a single run, and no master file is written.
## 8. Business Rules

# SMS To Cancel Exam Schedule

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S691 |
| Menu name | SMS To Cancel Exam Schedule |
| Entry program (CLP) | SST593CL |
| Interactive program | SST593 |
| Display file | SST593FM |
| Batch job program | none -- no job is submitted; the SMS build and send run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule |
| Document date | 2026-12-21 |
| Companion module | S690 "SMS To Remind Licencee Exam Sched" (SST959) -- same screen-and-controller family; this module is the "cancel exam schedule" SMS variant with a candidate-counted listing |

---

## About This Document

This wiki describes, in business language, what the "SMS To Cancel Exam Schedule"
menu option (S691) does, the rules it enforces, and where its limits are. It is
written for business stakeholders and for the team that will replace or modernise
the AS/400 (IBM i) application. Every rule carries a source-evidence line pointing
at the staged source members (SST593CL.CLP, SST593.RPG, SST593FM.DSPF). Statements
that the staged source cannot prove are written exactly as "Unable to determine
from source code."

This module is a sibling of S690 (SST959, "SMS To Remind Licencee Exam Sched").
Both use the same controller pattern: an access check, one interactive selection
screen, a per-session work file, an SMS message-building program (SST594 here,
SST960 there) and a shared SMS sender (SST895 in both). The main business
differences in this module are: the listing only shows exam schedules that still
have at least one candidate (candidate count per batch, BR-010), the centre
status filter keeps every status except 'C' (whereas the sibling keeps only
'S'), and the SMS purpose is to inform candidates that the exam schedule is
cancelled (header note: hardcoded message template number 52).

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

This module lets an authorized school user send an SMS to the candidates of an
exam schedule batch to inform them that the exam schedule is cancelled.

The user picks the exam period (year/month) and optionally narrows the search by
exam code and exam centre. A subfile lists the matching exam schedule batches:
exam date, exam name, exam code, centre name, batch number, start and end times,
and the number of candidates of that batch that are still in an active status.
Batches without any such candidate do not appear in the list at all.

The user marks the row(s) to notify with X, may open a row's detail with I, and
accepts with Cmd 07. The batch number of the first X-marked row is handed back
to the controller, which then builds the SMS message batch for that batch (via
the message-building program SST594) into a private per-session work file and
hands the work file to the shared SMS sender (SST895). The actual SMS text and
delivery live in SST594 and SST895, whose sources are not staged: what is
assembled and how it is delivered is Unable to determine from source code.

The module writes no master data. It creates three per-session work file
members, and always removes them again before finishing. No other batch job is
submitted anywhere in the staged controller.

## 2. How to Access This Module

- Menu: Music School Administration, option S691 "SMS To Cancel Exam Schedule".
- The menu invokes the controller SST593CL, which first runs the standard
  school-user program access check (program SGM580) with the user group
  'SCH', minimum access level 1, and the program name 'SST593' (the module's
  own program name -- no cross-naming quirk).
- If the access check does not return 'OK', the module ends immediately without
  showing any screen.
- The selection screen (program SST593, display file SST593FM) is then shown.
  The screen header reads " SMS To Inform Exam Schedule Cancelled  " and shows
  the program tag 'SST593', the current date and time.
- All steps (screen, work file setup, message build, send) run in the user's
  own interactive job.

## 3. User Stories

See the standalone document `SST593-User-Stories.md` for full acceptance
criteria. Summary:

- US-001 | Enter the module securely (menu entry, access gate)
- US-002 | Browse exam schedule batches for an exam period
- US-003 | Narrow the list by exam code and exam centre
- US-004 | See, per batch, how many candidates are still active
- US-005 | Mark a batch to cancel-notify and confirm
- US-006 | View a batch's detail without selecting it
- US-007 | Retry when the SMS build fails
- US-008 | Leave the module without sending

## 4. Business Rules

### BR-001: Only authorized school users can reach the screen
Before any screen is shown, the controller retrieves the signed-in user and
calls the school-user access check (SGM580) with user group 'SCH', minimum
access level 1, inner-number 0 and program name 'SST593'. If the check does not
return 'OK', the controller ends the program immediately; no screen is shown
and no SMS is prepared.
Source: SST593CL.CLP lines 10-11, 27-31 (RTVUSRPRF; CALL PGM(SGM580)
PARM('SCH' ... &MINLVL=1 &INNBR=0 &PRGNM='SST593'); IF &CANCOD *NE 'OK'
GOTO ENDALL).

### BR-002: The exam period defaults to the current year/month
On entry, the system date (with century) is fetched and the exam period field
is defaulted to its YYYYMM part. The user may edit it; every validation rule in
this section re-runs each time the search action is performed.
Source: SST593.RPG lines 48-66 (DATE10 call; DAT507 conversion; exam-period
field = system date divided by 100; window start = period x 100 + 1, window
end = start + 30).

### BR-003: The exam period is required
If the exam period is zero (blank) when the search runs, the module displays
the message "Exam Period must not be blank." and locks the exam period field
(redisplay with the error indicator set).
Source: SST593.RPG lines 106-109 (exam period IFEQ *ZERO: error text 1,
SETON 21, GOTO START); SST593.RPG line 361 (message text 1).

### BR-004: The exam period must form a real calendar month
The module builds the first day of the entered month from the period (a
first-of-month date) and checks it with the shared calendar validator (SGM525).
If the derived date is not a valid calendar date, the message "Exam Period not
valid, please check." is displayed and the exam period field is locked. (As
staged, the date-build subfields overlap -- see Known Gaps; the intended
behaviour is to validate the first day of the entered month, as in the working
sibling modules.)
Source: SST593.RPG lines 27-31 (date-build subfields TEMDAT/TEMMM/TEMDD),
lines 111-133 (build first-of-month date; CALL SGM525; on failure error text
2 + lock).

### BR-005: The exam period year must be within the allowed year range
The derived first-of-month date is also checked with the shared year-range
validator (DAT506). If the year is outside the configured range, the
DAT506-supplied message (year range text) is displayed and the exam period
field is locked. The configured range itself is held by the utility and is
Unable to determine from source code (DAT506 not staged).
Source: SST593.RPG lines 134-143 (CALL DAT506 on the derived date; on failure
SETON 21 + re-display).

### BR-006: The search window is the period's first day plus 30 days
The listing covers exam dates from the first day of the period month to the
first day plus 30 days. Exam schedules dated after the end of that window are
not listed.
Source: SST593.RPG lines 59-66 and 145-150 (window start = period x 100 + 1;
window end = start + 30); lines 288-290 (row skipped when its exam date is
greater than the window end).

### BR-007: The exam code is optional and, if entered, must exist
Cmd 02 (Search Exam) runs the exam-code selection program (SXM505), which fills
the exam code field. If a code is present, it must exist in the exam master;
otherwise "Exam Code does not exist, please check." is displayed and the exam
code field is locked. A valid code restricts the listing to that exam code,
shows the exam name on the screen, and carries the code's school number for
the detail view.
Source: SST593.RPG lines 91-102 (CALL SXM505; chain to exam master) and
lines 154-171 (chain on exam code; miss: error text 3 + lock; hit: exam name,
school number); line 363 (message text 3); lines 292-295 (exam-code filter on
listing).

### BR-008: The exam centre is optional and, if entered, must exist
If an exam centre is entered, it must exist in the exam centre master;
otherwise "Exam centre not valid, please check." is displayed and the exam
centre field is locked. A valid centre restricts the listing to that centre
and shows the centre name on the screen.
Source: SST593.RPG lines 173-183 (chain on centre; miss: error text 8 + lock;
hit: centre name); line 368 (message text 8); lines 297-300 (centre filter on
listing).

### BR-009: The subfile lists matching exam schedule batches
The listing starts at the window start date in the exam schedule header file
and, row by row, keeps a schedule only if: its exam centre exists in the
centre master; its centre status is not 'C'; its exam date is on or before the
window end; it matches the exam code filter (if one is set); and it matches
the exam centre filter (if one is set). Each listed row shows the exam date,
exam code and name, centre name, batch number, start time, end time and the
candidate count.
Source: SST593.RPG lines 261-354 (NEWOPT/LDSFLE subroutines: sequential scan
from the window start; skip conditions at lines 281-300; field loading at
lines 302-324).

### BR-010: Only batches that still have an active candidate are listed
For every candidate row of a batch whose candidate status is 'C', the module
looks up the candidate's exam application and counts it when the application
status is 'A' or 'S'. A schedule row is displayed only when that count is
greater than zero -- batches with no such candidate are hidden entirely.
Source: SST593.RPG lines 325-347 (candidate-count loop over the detail file by
batch; application status check; row shown only when CAND# > 0).

### BR-011: Row actions are I (view) and X (select for SMS)
On each listed row the user may key I to open the batch detail (read-only,
via the detail program SXM542) or X to mark the batch for the SMS send. Any
other entry resets the row's marker and displays "Please key in X=SELECT and
I=VIEW Detail only." The view call passes an option flag meaning the detail is
for viewing only (selection is not allowed from that path).
Source: SST593.RPG lines 205-237 (per-row processing; invalid marker: error
text 6; 'I': option flag set and CALL SXM542; 'X': count); line 366 (message
text 6).

### BR-012: Accept returns the first X-marked batch; an empty selection ends silently
On Cmd 07 (Accept), the module scans the subfile for the first row marked X.
If found, the batch number of that row is returned to the controller together
with status 'OK'. If no row is marked X, the module ends without a selection
(status stays non-OK) and the controller ends the job. The message "No Records
available for select, please check." is defined in the program's message table
but is never displayed by the staged code, so an empty acceptance is not
flagged to the user.
Source: SST593.RPG lines 241-256 (second pass: first SEL = 'X' copies the batch
and sets status 'OK', GOTO END; otherwise SETON LR + RETRN); line 367 (message
text 7, never assigned); SST593CL.CLP lines 35-36 (non-OK ends the job).

### BR-013: Accept makes the controller build a per-session work file and call the SMS builder
After an 'OK' return, the controller obtains a free work member name (MBRGET),
adds it to the SMS batch list file (WRKLBL) as a logical member (WRKLBLL1) and
to the SMS message text file (WRKFIL), overrides all three files to that
member with shared access, and calls the SMS message builder SST594 with the
selected batch and the message header fields. What SST594 assembles (per-
candidate rows, per-recipient text, mobile-number resolution, the hardcoded
message template number 52 noted in the screen program's header) is Unable to
determine from source code (SST594 not staged).
Source: SST593CL.CLP lines 38-49 (MBRGET/ADDMBR('WRKLBL')/ADDLFMBR('WRKLBLL1'
'WRKLBL')/ADDMBR('WRKFIL')/three OVRDBF (SHARE(*YES)); CALL PGM(SST594)
PARM(&BATCH &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3)); SST593.RPG
header line 9 (template number 52 note).

### BR-014: A successful build is handed to the shared SMS sender
When the SMS builder returns 'OK', the controller calls the shared SMS sender
SST895 with the message header fields and the school number. SST895 is the
same shared sender used by the sibling module S690 and by other SMS modules.
Its source is not staged: the delivery mechanism, logging and the return
status (which the controller does not check) are Unable to determine from
source code.
Source: SST593CL.CLP lines 47-51 (IF &CANCO3 *NE 'OK' THEN GOTO END; CALL
PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2)); no
subsequent test of SST895's outcome in the staged CLP.

### BR-015: A failed build re-displays the selection screen for a retry
If the SMS builder does not return 'OK', the controller still performs the
cleanup (remove overrides, zap work members) and then goes back to the
selection screen so the user can adjust the selection and try again. The
module does not stop on a build failure.
Source: SST593CL.CLP lines 49 (GOTO END on non-OK), 53-58 (END cleanup; IF
&CANCO3 *NE 'OK' GOTO SCREEN1).

### BR-016: Every path after work-file creation ends with full cleanup
Whether the build succeeded or failed, the controller removes all file
overrides (DLTOVR FILE(*ALL)) and deletes the three work members (ZAPMBR on
WRKLBLL1, WRKLBL, WRKFIL) before the job ends. There is no MONMSG or other
error handler in the controller, so cleanup is guaranteed only when the
programs it calls return normally.
Source: SST593CL.CLP lines 53-60 (END label; ENDALL: ENDPGM; no MONMSG).

### BR-017: The user-profile lookup is computed but never used
The screen program chains the menu control file and the user preference file
for the signed-in user and derives an internal user number (menu user number
plus 50 when no preference record exists, otherwise zero). That value is never
referenced anywhere else in the program -- a dead assignment, apparently a
leftover of the program family this module was copied from.
Source: SST593.RPG lines 40-46 (CHAIN MENUCTL; CHAIN MENUPRF on the job user;
N95: Z-ADD menu-user plus 50; 95: Z-ADD 0); INUSR# is never read again in the
staged program.

### BR-018: The SMS content and delivery live outside the staged source
The screen program's header note records that the SMS message template number
is hardcoded (52). The template number, the message text, the per-recipient
mobile-number resolution, the delivery and the logging all live in the
unstaged programs SST594 and SST895: Unable to determine from source code.
Source: SST593.RPG header line 9 (NOTE: Hard code message template number 52);
SST594/SST895 have no staged source anywhere in 01_SOURCE_FILE.

### BR-019: The module runs entirely in the user's interactive job
There is no SBMJOB and no MSGJOBQ anywhere in the staged controller: the
selection screen, the work file setup, the message build and the send all run
in the user's own job. The module does not submit a batch job.
Source: SST593CL.CLP (full listing, 60 lines -- no SBMJOB, no MSGJOBQ).

### BR-020: The screen re-validates and reloads on every keystroke
All validations (period, code, centre) and the subfile reload re-run each time
the screen returns control (on every key the user presses that the program
does not specifically handle), and the accept test (F7) is also evaluated on
every pass. For large exam periods this means repeated full scans of the
schedule file on each keystroke.
Source: SST593.RPG lines 75-87 (START tag loop), 104-183 (validations inside
the loop), 239 (accept test NKG inside the loop).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A["Menu S691: SMS To Cancel Exam Schedule (SST593CL)"] --> B["RTVUSRPRF: get signed-on user"]
  B --> C["CALL SGM580: school user access check, group SCH, min level 1, PRGNM SST593"]
  C --> D{"Access code OK"}
  D -- "no" --> Z1["ENDPGM: no screen, no action"]
  D -- "yes" --> E["CALL SST593: selection screen, batch and status returned"]
  E --> F{"Screen status"}
  F -- "not OK: F1 cancel or accept with no X row" --> Z2["ENDPGM"]
  F -- "OK: F7 with an X row" --> G["MBRGET free member; ADDMBR and ADDLFMBR; OVRDBF WRKLBL, WRKLBLL1, WRKFIL"]
  G --> H["CALL SST594: build SMS batch into work files"]
  H --> I{"SST594 status OK"}
  I -- "yes" --> K["CALL SST895: shared SMS sender, behaviour unstaged"]
  I -- "no" --> J["Cleanup: remove all overrides; delete 3 work members"]
  K --> J
  J --> L{"SST594 status"}
  L -- "OK" --> Z3["ENDPGM: done"]
  L -- "not OK" --> E
```

## 6. Validation Rules

| # | Rule | When checked | Failure message (as worded in the program) |
|---|---|---|---|
| V1 | Access: signed-in user has school authority level at least 1 for program SST593 | before the screen, once per job | handled inside SGM580; the controller simply ends the job |
| V2 | Exam period is not blank | each search pass | "Exam Period must not be blank." |
| V3 | Exam period forms a valid calendar month (first-of-month date valid) | each search pass | "Exam Period not valid, please check." |
| V4 | Exam period year within the configured range | each search pass | message text supplied by DAT506 (range not staged) |
| V5 | Exam code, if entered, exists in the exam master | each search pass | "Exam Code does not exist, please check." |
| V6 | Exam centre, if entered, exists in the centre master | each search pass | "Exam centre not valid, please check." |
| V7 | Row marker is X or I only | per row, on accept pass | "Please key in X=SELECT and I=VIEW Detail only." |

Notes: the empty-selection message ("No Records available for select, please
check.") is defined but never shown (BR-012); two reporting-time messages are
defined but never used (they belong to the copied sibling's detail options).

## 7. Data Entities

Business names with the physical file name in parentheses. File layouts beyond
the fields used by this module are Unable to determine from source code (no
file DDS staged).

| Business entity | Physical file | Role in this module |
|---|---|---|
| Exam schedule batch (SXMSDHL3) | Exam schedule header listing view | source of the subfile rows: batch, exam code, centre, exam date, times |
| Exam candidate detail (SXMSDD) | Candidate detail rows per batch | candidate count per batch (status 'C') |
| Exam candidate application (SXMEAP) | Candidate application status | status 'A'/'S' counted per candidate |
| Exam master (SGMEXML1 / SGMEXM) | Exam code master and its listing view | exam code validation, exam name, school number |
| Exam centre (SFCSTR) | Exam centre master | centre validation, centre name, centre status, station name |
| Menu control (MENUCTL) | Menu control file | chained once on entry (no gate effect) |
| User preference (MENUPRF) | User preference file | chained on the job user; result unused (BR-017) |
| SMS batch list (WRKLBL / logical WRKLBLL1) | Per-session work file | SMS batch rows built by SST594 on accept; content not staged |
| SMS batch text (WRKFIL) | Per-session work file | Per-recipient message text built by SST594; content not staged |
| Display file (SST593FM) | Screen layout | 3 record formats: subfile rows, control screen, legend screen |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST593CL | School user access check (group SCH, min level 1, PRGNM 'SST593') | Available (staged; SCSRC) |
| SST593 | SST593CL | Interactive selection screen | Available (this module) |
| MBRGET | SST593CL | Free work member name for the session | Available (CTLSRC, staged in _SUBPROGRAMS) |
| ADDMBR | SST593CL | Add the work member to WRKLBL and to WRKFIL | Available (CTLSRC, staged in _SUBPROGRAMS) |
| ADDLFMBR | SST593CL | Add the logical member WRKLBLL1 | Available (CTLSRC, staged in _SUBPROGRAMS) |
| ZAPMBR | SST593CL | Delete the three work members at the end | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SST594 | SST593CL | SMS message builder for the selected batch | Not found |
| SST895 | SST593CL | Shared SMS sender | Not found |
| DATE10 | SST593 | System date with century | Available (CTLSRC) |
| DAT507 | SST593 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| SXM505 | SST593 | Exam code search popup (Cmd 02) | Not found |
| SGM525 | SST593 | Calendar validity of the derived first-of-month date | Not found |
| DAT506 | SST593 | Year-range check on the derived date | Not found |
| SXM542 | SST593 | Batch detail view for I-selected rows (view-only option) | Not found |

### Database Files Used

| File | Use |
|---|---|
| SXMSDHL3 | Exam schedule header listing view (subfile source, sequential scan from window start) |
| SXMSDD | Candidate detail per batch (counted) |
| SXMEAP | Candidate application status (A/S counted) |
| SGMEXML1 / SGMEXM | Exam code master (validation, name, school number) |
| SFCSTR | Exam centre master (validation, names, status) |
| MENUCTL | Menu control (chained once) |
| MENUPRF | User preference (chained on job user) |
| WRKLBL / WRKLBLL1 / WRKFIL | Per-session work files (created and deleted each run) |
| SST593FM | Display file (screen) |

## 9. Security and Authorization

- Authorization is enforced once, in the controller, by SGM580 with user group
  'SCH', minimum access level 1 and PRGNM = 'SST593' (the module's own
  program name -- no cross-naming quirk, unlike a few other family CLPs).
- The user profile is retrieved with RTVUSRPRF and passed to SGM580; the
  controller does not itself test the user against any group table.
- The screen program's own MENUPRF chain (BR-017) has no security effect.
- There is no per-record security in the staged code. One message text
  ("You are not authorised to access this exam centre records.") exists in the
  message table but is never displayed by the staged program.
- IBM i object authority over the files still applies at the OS level.
- SGM580's on-screen failure presentation is outside the staged source:
  Unable to determine from source code.

## 10. Error Messages

Screen message table (SST593.RPG lines 361-369; displayed in the 60-character
error area of the screen):

| # | Text (verbatim) | Used by |
|---|---|---|
| 1 | Exam Period must not be blank. | BR-003 (blank period) |
| 2 | Exam Period not valid, please check. | BR-004 (SGM525 failure) |
| 3 | Exam Code does not exist, please check. | BR-007 (unknown exam code) |
| 4 | Reporting Time must not be blank. | dead -- never assigned (leftover of the copied sibling) |
| 5 | Reporting Time must not be >= 60 minutes. | dead -- never assigned (leftover of the copied sibling) |
| 6 | Please key in X=SELECT and I=VIEW Detail only. | BR-011 (invalid row marker) |
| 7 | No Records available for select, please check. | dead -- defined but never assigned (BR-012) |
| 8 | Exam centre not valid, please check. | BR-008 (unknown centre) |
| 9 | You are not authorised to access this exam centre records. | dead -- never assigned |

Controller-level outcomes (no message text of their own in the staged CLP):
access check failure (silent end), screen cancel (silent end), build failure
(retry loop, BR-015).

## 11. Known Gaps and Business Risks

| # | Gap / risk | Note |
|---|---|---|
| G1 | SMS builder SST594 not staged | Message assembly, mobile-number resolution and template 52 usage are Unable to determine from source code |
| G2 | SMS sender SST895 not staged | Delivery, logging and the unchecked return status are Unable to determine from source code |
| G3 | Search/detail helpers SXM505, SXM542, SGM525, DAT506 not staged | Popup, detail-view and validator behaviours are Unable to determine from source code beyond the call interface |
| G4 | Empty acceptance is silent | No X row + F7 ends the job with no user feedback (message 7 is dead); a user can believe the SMS went out when nothing was selected |
| G5 | Duplicate program name in the header | The RPG header says "PROGRAM NAME: SST953", which matches neither the file (SST593) nor the menu; copy-adapt artifact -- see Technical Observations in the Functional Specification |
| G6 | Overlapping date-build subfields | As staged, the first-of-month subfields overlap (month spans columns 1-60, day spans columns 7-80 of the 80-digit date field), so writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The identical idiom exists in the working sibling modules (SST959/SFC809), so the staged layout is most likely a staging artifact; runtime behaviour: Unable to determine from source code |
| G7 | Centre status semantics | 'C' is excluded from the listing (row skip), while candidate detail status 'C' and application status 'A'/'S' are counted; the business meaning of the status letters is not documented in the staged source: Unable to determine from source code |
| G8 | No controller error handler | No MONMSG in the CLP: if MBRGET/ADDMBR/OVRDBF or a called program fails abnormally, the work members may be left behind (BR-016) |
| G9 | Dead code carried from the sibling | Unused user-profile assignment, unused key list, unused selection counter, dead message texts 4/5/7/9, unassigned detail parameters passed to SXM542 |
| G10 | Only the first X row is processed | When several rows are marked X, only the first one's batch is returned; the rest are silently ignored (no warning is shown) |

## 12. Considerations for Modernisation

1. **Expose the real SMS content and delivery.** The business-critical part of
   this module (what text the candidate receives, who it is sent to) lives in
   unstaged programs; any replacement must re-derive template 52 and the
   mobile-number resolution from the live system.
2. **Make the empty-selection case explicit.** Show the existing (currently
   dead) "No Records available for select" message when F7 is pressed without
   any X, and consider a confirmation step before sending a cancellation SMS.
3. **Replace the full-scan keystroke re-validation** (BR-020) with an explicit
   search action and cached results.
4. **Remove the dead code**: the unused user-profile assignment, the unused
   key list, the unused selection counter and the dead message texts (4, 5, 7,
   9), and fix the mislabelled program name in the header.
5. **Centralise SMS sending with logging and a checked return code**, and add
   a controller error handler (equivalent of MONMSG) so work members are
   cleaned up even on abnormal ends.
6. **Standardise the family.** S691/S690 (and the SFC809 sibling) share almost
   the entire program; a common "select exam schedule batch and send SMS"
   component with a purpose parameter would remove the per-module copies.

## 9. User Stories

# SMS To Cancel Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S691 |
| Menu name | SMS To Cancel Exam Schedule |
| Entry program (CLP) | SST593CL |
| Interactive program | SST593 |
| Display file | SST593FM |
| Batch job program | none -- no job is submitted; the SMS build and send run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule |
| Document date | 2026-12-21 |

---

## About This Document

This document captures the user-facing requirements of the "SMS To Cancel
Exam Schedule" menu option (S691) in business language, as traceable from the
staged source members (SST593CL.CLP, SST593.RPG, SST593FM.DSPF). Acceptance
criteria are testable against the staged code. Where the source cannot prove a
behaviour (notably inside the unstaged SMS builder SST594 and shared SMS
sender SST895), the criterion says exactly "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S691 -- SMS To Cancel Exam Schedule |
| Primary program | SST593 (interactive selection screen) |
| Controller | SST593CL (CL wrapper) |
| Menu | Music School Administration, S691 "SMS To Cancel Exam Schedule" |
| Access level | school user group 'SCH', minimum access level 1, checked by SGM580 with PRGNM 'SST593' |
| Source files | SST593CL.CLP (60 lines), SST593.RPG (369 lines), SST593FM.DSPF (115 lines) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Secure module entry | US-001 |
| Epic 2: Select the exam schedule batch to cancel-notify | US-002, US-003, US-004 |
| Epic 3: Confirm the cancellation SMS | US-005, US-006, US-007 |
| Epic 4: Leave the module safely | US-008 |

## How to Access This Module

From the Music School Administration menu, choose S691 "SMS To Cancel Exam
Schedule". The controller runs the school-user access check (SGM580, group
'SCH', minimum level 1, program name 'SST593') and, if the user is authorized,
displays the selection screen. The screen header reads " SMS To Inform Exam
Schedule Cancelled  " and shows the program tag 'SST593', the current date and
time, the command legend (Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 Accept;
row keys X = select, I = view detail), the exam period field (defaulted to the
current YYYYMM), the exam code and exam centre fields, and the subfile of
matching exam schedule batches.

## Epic 1: Secure module entry

### US-001 | Enter the module without authority

As a school administration user without the required program access,
I want the module to refuse entry silently,
so that no unauthorized person can inspect exam schedule data or send
cancellation SMS messages.

Acceptance criteria:

- Given the signed-in user has no 'SCH' authority at level 1 for program
  'SST593', when the menu option is chosen, then the module ends immediately:
  no screen is displayed and no SMS is prepared (controller ends on a cancel
  code other than 'OK' from SGM580). [SST593CL.CLP lines 27-31]
- Given an authorized user, when the menu option is chosen, then the
  selection screen is displayed in the user's own interactive job (no batch
  job is submitted). [SST593CL.CLP lines 34-44; no SBMJOB/MSGJOBQ in the CLP]

## Epic 2: Select the exam schedule batch to cancel-notify

### US-002 | Browse exam schedule batches for an exam period

As a school administration user,
I want to see the exam schedule batches of a given year/month in a subfile,
so that I can find the batch whose exam is being cancelled.

Acceptance criteria:

- On first display, the exam period field contains the current year/month
  (YYYYMM). [SST593.RPG lines 48-66]
- The subfile lists, from the exam schedule header file, every batch whose
  exam date falls between the first day of the period month and that first
  day plus 30 days, and whose centre exists in the centre master.
  [SST593.RPG lines 261-300]
- Each row shows: the exam date (formatted), the exam code, the exam name,
  the centre name, the batch number, the start time, the end time and the
  number of active candidates. [SST593.RPG lines 302-324; SST593FM.DSPF
  record format SCRN2, lines 14-31]
- Batches whose exam date is after the window end, whose centre status is
  'C', or whose centre does not exist, are not listed. [SST593.RPG lines
  281-290]
- The subfile is paginated at 11 rows (12 rows total). [SST593FM.DSPF lines
  36-37: SFLSIZ(0012), SFLPAG(0011)]
- When the exam period is blank, the message "Exam Period must not be
  blank." is shown and the exam period field is highlighted for correction.
  [SST593.RPG lines 106-109; message text line 361]
- When the entered period is not a real calendar month, the message "Exam
  Period not valid, please check." is shown. [SST593.RPG lines 111-133;
  message text line 362]
- When the period year is outside the allowed range, the shared year-range
  validator's message is shown. The configured range is Unable to determine
  from source code (DAT506 not staged). [SST593.RPG lines 134-143]

### US-003 | Narrow the list by exam code and exam centre

As a school administration user,
I want to filter the subfile by exam code and by exam centre,
so that I only see the batches that matter for the cancellation.

Acceptance criteria:

- Cmd 02 opens the exam-code search (program SXM505) and fills the exam code
  field; the search program's own behaviour is Unable to determine from
  source code (not staged). [SST593.RPG lines 91-94]
- If the exam code does not exist in the exam master, the message "Exam Code
  does not exist, please check." is shown and the exam code field is
  highlighted; the code is then ignored by the listing. [SST593.RPG lines
  158-165; message text line 363]
- If the exam code is valid, the exam name appears on the screen and only
  batches of that exam code are listed. [SST593.RPG lines 166-171, 292-295]
- If the exam centre does not exist, the message "Exam centre not valid,
  please check." is shown and the exam centre field is highlighted.
  [SST593.RPG lines 176-181; message text line 368]
- If the exam centre is valid, the centre name appears on the screen and
  only batches at that centre are listed. [SST593.RPG lines 182, 297-300]
- Leaving both filters blank lists all batches of the period window.
  [SST593.RPG lines 159, 175 (filters apply only when non-blank/non-zero)]

### US-004 | See which batches still have active candidates

As a school administration user,
I want the subfile to show only batches that still have at least one active
candidate, with a candidate count per row,
so that I do not waste an SMS on a batch nobody is registered for.

Acceptance criteria:

- For each batch, the module counts the candidate detail rows whose
  candidate status is 'C' and whose candidate application status is 'A' or
  'S'. [SST593.RPG lines 325-340]
- A schedule row is displayed only when that count is greater than zero;
  the count appears in the last column of the row. [SST593.RPG lines 342-347;
  SST593FM.DSPF line 30]
- The business meaning of the candidate and application status letters is
  Unable to determine from source code.

## Epic 3: Confirm the cancellation SMS

### US-005 | Mark batches and send the cancellation SMS

As a school administration user,
I want to mark the batch row(s) with X and confirm with Cmd 07,
so that the candidates of that batch are informed by SMS that the exam
schedule is cancelled.

Acceptance criteria:

- Keying X on a row marks the batch for the SMS; keying any character other
  than X or I resets the marker and shows "Please key in X=SELECT and I=VIEW
  Detail only." [SST593.RPG lines 207-237; message text line 366]
- On Cmd 07 with at least one X row, the batch number of the FIRST X-marked
  row is returned to the controller and the controller proceeds to build and
  send the SMS. [SST593.RPG lines 241-252; SST593CL.CLP lines 34-48]
- The controller allocates a private work member, adds it to the SMS batch
  list file (WRKLBL), its logical member (WRKLBLL1) and the SMS text file
  (WRKFIL), overrides all three to that member, and calls the SMS builder
  SST594 with the selected batch. [SST593CL.CLP lines 38-48]
- The SMS text, the per-recipient list and the mobile-number resolution
  (built by SST594, template number 52 per the header note) are Unable to
  determine from source code (SST594 not staged). [SST593.RPG header line 9]
- The actual delivery (shared sender SST895) and its logging are Unable to
  determine from source code (SST895 not staged); the controller does not
  check the sender's return status. [SST593CL.CLP lines 50-51]
- After every run that created work members, the controller removes all file
  overrides and deletes the three work members. [SST593CL.CLP lines 53-56]
- When several rows are marked X, only the first one is processed and the
  others are silently ignored (no warning is shown). [SST593.RPG lines 241-252]

### US-006 | View a batch's detail without selecting it

As a school administration user,
I want to open a row's detail with I,
so that I can confirm the batch (date, time, centre, candidates) before
deciding to send.

Acceptance criteria:

- Keying I on a row opens the batch detail view through program SXM542 with
  a view-only option (selection is not allowed from that path); the row's
  marker is cleared afterwards. The detail screen itself is Unable to
  determine from source code (SXM542 not staged). [SST593.RPG lines 219-232]
- The detail call receives the batch number, the user's school number
  context and a type flag; the report-time and from/to date parameters passed
  to it are not assigned in this program: what they evaluate to at runtime
  is Unable to determine from source code. [SST593.RPG lines 221-228]

### US-007 | Retry when the SMS build fails

As a school administration user,
I want to be taken back to the selection screen when the SMS build does not
succeed,
so that I can adjust the selection and try again without re-entering the
menu.

Acceptance criteria:

- If the SMS builder SST594 returns a status other than 'OK', the controller
  performs the work-file cleanup and re-displays the selection screen.
  [SST593CL.CLP lines 49, 53-58]
- The reason for the build failure is not shown by the staged controller:
  Unable to determine from source code (SST594 not staged).

## Epic 4: Leave the module safely

### US-008 | Leave the module without sending

As a school administration user,
I want to cancel with Cmd 01 (or leave without selecting anything),
so that no SMS is sent and no working data is left behind.

Acceptance criteria:

- Cmd 01 (Return) ends the module: the screen program returns a non-OK
  status and the controller ends the job. [SST593.RPG lines 83-87;
  SST593CL.CLP lines 35-36]
- Cmd 07 with no X-marked row also ends the module without sending -- and
  without any user feedback: the "No Records available for select, please
  check." message is defined in the program but is never displayed by the
  staged code. [SST593.RPG lines 241-256; message text line 367]
- No work members are created on these paths, and any created work members
  are always deleted before the job ends (on normal returns).
  [SST593CL.CLP lines 38-56; no MONMSG in the CLP]

## Known Gaps and Business Risks

| # | Gap / risk | Note |
|---|---|---|
| G1 | SMS builder SST594 not staged | Message assembly, mobile-number resolution and template 52 usage are Unable to determine from source code |
| G2 | SMS sender SST895 not staged | Delivery, logging and the unchecked return status are Unable to determine from source code |
| G3 | Search/detail helpers SXM505, SXM542, SGM525, DAT506 not staged | Popup, detail-view and validator behaviours are Unable to determine from source code beyond the call interface |
| G4 | Empty acceptance is silent | No X row + F7 ends the job with no user feedback; a user can believe the SMS went out when nothing was selected |
| G5 | Only the first X row is processed | Additional X-marked rows are silently ignored |
| G6 | Centre status semantics | 'C' excludes a centre from the listing; the meaning of the status letters (centre 'C', candidate 'C', application 'A'/'S') is not documented in the staged source: Unable to determine from source code |
| G7 | No controller error handler | If a helper program fails abnormally, work members may be left behind |
| G8 | Overlapping date-build subfields | As staged, the first-of-month date subfields overlap (month spans columns 1-60, day spans columns 7-80 of the 80-digit date field), so under literal column semantics the derived date would be invalid and every period rejected; the identical idiom exists in the working sibling modules, so this is most likely a staging artifact -- runtime behaviour: Unable to determine from source code |

## Considerations for Modernisation

1. **Show what will be sent before sending**: a preview of the SMS text and
   the recipient list for the selected batch would make a destructive
   communication (cancellation) safe to operate.
2. **Confirm the empty/only-first-row cases** with explicit messages (the
   dead "No Records available" text is already available for this purpose).
3. **Replace the full-scan keystroke re-validation** with an explicit search
   button and cached results.
4. **Centralise SMS sending with logging and a checked return code**, so the
   operator knows whether the send actually happened.
5. **Unify the S690/S691 family** (and the SFC809 sibling) into one shared
   "select exam schedule batch and send SMS" component parameterised by SMS
   purpose.

## 9A. Embedded ERD (Business View)

# SMS To Cancel Exam Schedule

## Entity Relationship Diagram (Business View)

> **Module:** SMS To Cancel Exam Schedule (SST593CL / SST593)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (module source, staged); BIBASSRC/CTLSRC
> (shared utilities, as applicable)
> **Physical Files:** SXMSDHL3, SXMSDD, SXMEAP, SGMEXML1, SGMEXM, SFCSTR,
> MENUPRF, MENUCTL (all read); WRKLBL, WRKLBLL1, WRKFIL (per-session work
> files, written by the unstaged build step); SST593FM (display file, not an
> entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| EXAM_SCHEDULE | SXMSDHL3 | Exam date (SETLL positions on the window start date; full key Unable to determine from source code) | The list of scheduled exam sessions; subfile source and filter set (centre exists, centre status not 'C', date inside the period window, optional exam code and centre match, at least one active candidate) |
| EXAM_CANDIDATE | SXMSDD | Batch number (SETLL/READE by the row's batch) | Candidate rows per exam batch; rows in status 'C' with an application in status 'A' or 'S' form the per-row candidate count |
| EXAM_CANDIDATE_APPLICATION | SXMEAP | Application number (chained by the candidate row's application number) | Candidate exam application status; 'A' or 'S' rows are the ones counted |
| EXAM_MASTER | SGMEXM (lookup via SGMEXML1) | Exam code (chained by the entered code and by the row exam number) | Exam code, name and base number; Cmd 02 lookup, code validation, row fill, detail parameters |
| EXAM_CENTRE | SFCSTR | Centre number (3 digits; same physical file the sibling module S690 documents as SCHOOL_MASTER) | Centre existence check, centre name fill, centre filter, centre status test |
| SMS_BATCH_LIST | WRKLBL (logical WRKLBLL1) | Unable to determine from source code (definition not staged) | Per-candidate SMS batch rows built by SST594 on accept |
| SMS_BATCH_TEXT | WRKFIL | Unable to determine from source code (definition not staged) | Per-recipient message text built by SST594 on accept |
| CANCEL_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection: the first X-marked batch plus the message header fields returned by SST594 |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| USER | MENUPRF | User profile (job user id) | Signed-in user resolved to an internal user number; result unused (dead assignment) |

Note: this module writes no master data file. The only "records" it creates
are the per-session work members of the three SMS work files, and those are
zapped by the controller at the end of every run. The actual content of
those work files is produced by SST594, which is not staged: Unable to
determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "one exam batch holds candidate rows"
    EXAM_CANDIDATE ||--o| EXAM_CANDIDATE_APPLICATION : "candidate row references its application"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "row exam code references the exam master"
    EXAM_SCHEDULE }o--|| EXAM_CENTRE : "row centre must exist in the centre master"
    EXAM_MASTER ||--o| CANCEL_REQUEST : "entered exam code filters the list"
    EXAM_CENTRE ||--o| CANCEL_REQUEST : "entered centre filters the list"
    USER ||--o| CANCEL_REQUEST : "one request per accepted run"
    MENU_CONTROL ||--o| CANCEL_REQUEST : "control record read once at start"
    CANCEL_REQUEST ||--o{ SMS_BATCH_LIST : "SST594 builds the batch rows for the accepted batch"
    CANCEL_REQUEST ||--|| SMS_BATCH_TEXT : "SST594 builds the message text"
    SMS_BATCH_LIST ||--o{ SMS_BATCH_TEXT : "list rows carry the recipient message"

    EXAM_SCHEDULE {
        numeric CENTRE_NO "SXSSTR 3 0, must exist in SFCSTR"
        date EXAM_DATE "SXSDTE 8 0, year month day, inside the period window"
        char CENTRE_STATUS "SXSSTS, rows with status C are skipped"
        numeric EXAM_NO "SXEXMN 6 0, matches the entered code when set"
        numeric BATCH_NO "SXSBCH 8 0, returned to the controller on accept"
        time START_TIME "SXSSTI 4 0"
        time END_TIME "SXSETI 4 0"
    }

    EXAM_CANDIDATE {
        numeric BATCH_NO "SETLL and READE key, matches the row batch"
        char CANDIDATE_STATUS "SXDSTS, only C rows are counted"
        numeric APPLICATION_NO "SXDAP#, chained into the application file"
    }

    EXAM_CANDIDATE_APPLICATION {
        numeric APPLICATION_NO_PK "chained by the candidate row"
        char APPLICATION_STATUS "SXESTS, A or S rows are counted"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the entered code and by the row exam number"
        string EXAM_NAME "SXMNAM, shown on screen and on each row"
        numeric BASE_NO "SGBNUM 3 0, passed to the detail program"
    }

    EXAM_CENTRE {
        numeric CENTRE_NO_PK "chained by the entered centre and by the row centre"
        char CENTRE_STATUS "SFSSTS, C rows are excluded from the list"
        string CENTRE_NAME "SFLOCD 40A, shown beside the centre field"
        string STATION_NAME "SFLOSN 8A, shown on each row"
    }

    SMS_BATCH_LIST {
        string CONTENT "built by SST594, Unable to determine from source code"
    }

    SMS_BATCH_TEXT {
        string CONTENT "built by SST594, Unable to determine from source code"
    }

    CANCEL_REQUEST {
        numeric BATCH_NO "8 0, first X-marked row"
        string MESSAGE_SOURCE "MSGSRC 6A, returned by SST594"
        string MESSAGE_TYPE "MSGTYP 3A, returned by SST594"
        string REFERENCE_SOURCE "REFSRC 1A, returned by SST594"
        numeric SCHOOL_NO "SCH 3 0, from the access check, passed on"
        string MESSAGE_TEXT_1 "MSGTX1 256A, returned by SST594"
        string MESSAGE_TEXT_2 "MSGTX2 203A, returned by SST594"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }

    USER {
        string USER_PROFILE_PK "job user id, resolved by CHAIN on MENUPRF"
        numeric INTERNAL_USER_NO "MENUSR plus 50 on a profile miss, assigned but never used"
    }
```

## 3. Entity Definitions

Types below are "as displayed/used" by the staged program (DSPF field sizes
and RPG PARM lengths). The full record layouts of the physical files are
Unable to determine from source code (no file DDS staged for any of them).

### 3.1 Exam Schedule (SXMSDHL3)

| Field | Type | Business meaning |
|---|---|---|
| EXAM_DATE | 8-digit date (YMD) | Exam date of the session; SETLL start key and window-end filter |
| CENTRE_NO | numeric (3 digits) | Exam centre of the session; must exist in the centre master |
| CENTRE_STATUS | character | Centre status; 'C' rows are skipped from the list (meaning: Unable to determine from source code) |
| EXAM_NO | numeric (6 digits) | Exam code of the session; matched against the entered exam code when set |
| BATCH_NO | numeric (8 digits) | Exam batch number; the returned selection on accept |
| START_TIME / END_TIME | 4-digit time | Session start and end times, shown on each row |

### 3.2 Exam Candidate (SXMSDD)

| Field | Type | Business meaning |
|---|---|---|
| BATCH_NO | numeric (8 digits) | Batch the candidate row belongs to (SETLL/READE key) |
| CANDIDATE_STATUS | character | Candidate status; only 'C' rows enter the count (meaning: Unable to determine from source code) |
| APPLICATION_NO | numeric | The candidate's exam application number; chained into the application file |

### 3.3 Exam Candidate Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| APPLICATION_NO | numeric (key) | Exam application number |
| APPLICATION_STATUS | character | Application status; 'A' or 'S' are the statuses counted as active candidates (meaning: Unable to determine from source code) |

### 3.4 Exam Master (SGMEXM, lookup via SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| EXAM_NO | numeric (key) | Exam code; chained by the entered code (validation) and by each row's exam number (name fill) |
| EXAM_NAME | character | Exam name; shown on the screen and on each row |
| BASE_NO | numeric (3 digits) | School/base number of the exam; carried to the detail program |

### 3.5 Exam Centre (SFCSTR)

| Field | Type | Business meaning |
|---|---|---|
| CENTRE_NO | numeric (3 digits, key) | Exam centre; chained by the entered centre (validation) and by each row's centre (name and status fill) |
| CENTRE_STATUS | character | Centre status; 'C' rows are excluded from the list (meaning: Unable to determine from source code) |
| CENTRE_NAME | character (40) | Centre name; shown beside the centre field |
| STATION_NAME | character (8) | Short station name; shown on each row |

### 3.6 SMS Batch List (WRKLBL, logical WRKLBLL1) and 3.7 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| (content) | Unable to determine from source code | Built by the unstaged program SST594 for the accepted batch; the controller only overrides the files to a private member and deletes them afterwards |

### 3.8 Cancel Request (logical parameter set, no physical file)

| Field | Type | Business meaning |
|---|---|---|
| BATCH_NO | numeric (8 digits) | First X-marked batch, returned by the screen program to the controller |
| MESSAGE_SOURCE / MESSAGE_TYPE / REFERENCE_SOURCE | character (6/3/1) | Message header fields returned by SST594 |
| SCHOOL_NO | numeric (3 digits) | School number from the access check; passed to the build and send steps |
| MESSAGE_TEXT_1 / MESSAGE_TEXT_2 | character (256/203) | Message text fields returned by SST594 |

### 3.9 Menu Control (MENUCTL) and 3.10 User (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE (MENUCTL) | same-named fields | Fills the screen control lines (menu name, date, time); chained once at start, miss indicator not tested |
| USER_PROFILE (MENUPRF) | job user id (10 characters, from the job description space) | Chained on the signed-in user |
| INTERNAL_USER_NO | numeric (5 digits) | Menu user number plus 50 on a profile miss, zero on a hit; never used afterwards (dead assignment) |

## 4. Relationship Descriptions

1. **EXAM_SCHEDULE to EXAM_CANDIDATE (1:N):** the candidate rows of a batch are
   located by a SETLL/READ on the batch number; the module stops reading at
   the first row of the next batch.
2. **EXAM_CANDIDATE to EXAM_CANDIDATE_APPLICATION (1:0..1):** each counted
   candidate row carries an application number that is chained into the
   application file; a missing application row simply does not count.
3. **EXAM_SCHEDULE to EXAM_MASTER (N:1):** the row's exam number is chained
   into the exam master to display the exam code and name; the entered exam
   code is validated the same way.
4. **EXAM_SCHEDULE to EXAM_CENTRE (N:1):** the row's centre is chained into
   the centre master for the name, the station name and the status test; the
   entered centre is validated the same way.
5. **CANCEL_REQUEST to SMS_BATCH_LIST / SMS_BATCH_TEXT (1:N / 1:1):** the
   accepted batch drives the build performed by SST594 into the two work
   files; the exact content and granularity are Unable to determine from
   source code.
6. **USER / MENU_CONTROL to CANCEL_REQUEST:** read once per run; neither has
   a gate effect on the selection itself (access gating happens in the
   controller via SGM580, outside these entities).

## 5. Key Design Notes

- **Candidate-counted listing:** unlike the sibling module S690 (which lists
  every row in status 'S' of the schedule file), S691 counts, per batch, the
  candidate rows in status 'C' whose application status is 'A' or 'S', and
  displays a batch only when that count is greater than zero. This is the
  main data-model difference from S690: it opens the additional file SXMEAP.
- **Centre status filter direction:** S691 skips schedule rows whose centre
  status is 'C' (keep all others); the sibling S690 (SST959) keeps only rows
  in status 'S'. The business meaning of the status letters is not
  documented in the staged source: Unable to determine from source code.
- **Work-file pattern:** the per-session member (from MBRGET) is added to
  three files (WRKLBL as a logical member WRKLBLL1 plus WRKFIL), overridden
  with shared access, and zapped at the end -- the standard family pattern
  for handing a message batch to the shared SMS sender SST895.
- **No master writes:** the module never updates a master file; the SMS
  cancellation notice is a communication, not a data change. Whether the
  candidate records themselves are updated (e.g. application status changed)
  by SST594 or SST895 is Unable to determine from source code.

## 6. Known Gaps and Migration Notes

- File DDS for SXMSDHL3, SXMSDD, SXMEAP, SGMEXML1, SGMEXM, SFCSTR, WRKLBL,
  WRKLBLL1 and WRKFIL is not staged: full record layouts, key definitions and
  field types are Unable to determine from source code; only the fields the
  staged program touches are documented here.
- SST594 and SST895 are not staged: the work-file content contract between
  the controller and the send step is undocumented here.
- The status letters ('C', 'A', 'S') carry business meaning that is not
  documented in the staged source.
- Migration should treat the work-file hand-off as an internal API: the
  replacement must preserve the member allocation (MBRGET/ADDMBR/ADDLFMBR)
  and cleanup (ZAPMBR) pattern or replace it with a transactional equivalent.
- The candidate-count filter (SXDSTS = 'C' and application 'A'/'S') must be
  re-verified against the live status definitions before any rebuild.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | 2026-12-21 | First Business View v2 ERD for S691 (SST593), built from staged source; module is a sibling of S690 (SST959) with an additional candidate-application entity (SXMEAP) |

## 10. Validation Rules

| # | Rule | When checked | Failure message (as worded in the program) |
|---|---|---|---|
| V1 | Access: signed-in user has school authority level at least 1 for program SST593 | before the screen, once per job | handled inside SGM580; the controller simply ends the job |
| V2 | Exam period is not blank | each search pass | "Exam Period must not be blank." |
| V3 | Exam period forms a valid calendar month (first-of-month date valid) | each search pass | "Exam Period not valid, please check." |
| V4 | Exam period year within the configured range | each search pass | message text supplied by DAT506 (range not staged) |
| V5 | Exam code, if entered, exists in the exam master | each search pass | "Exam Code does not exist, please check." |
| V6 | Exam centre, if entered, exists in the centre master | each search pass | "Exam centre not valid, please check." |
| V7 | Row marker is X or I only | per row, on the row-processing pass | "Please key in X=SELECT and I=VIEW Detail only." |

Notes: the empty-selection message ("No Records available for select, please
check.") is defined but never shown (BR-012 / O7); two reporting-time messages
are defined but never used (they belong to the copied sibling's detail
options). Validation runs on every keystroke, not only on an explicit search
action (O12).

## 11. Business Objects

| Business object | Realisation | Notes |
|---|---|---|
| Exam schedule batch | Row of SXMSDHL3 | The selectable unit: batch number, exam code, centre, exam date, start/end times |
| Exam candidate | Row of SXMSDD | Counted per batch (status 'C' with active application) |
| Exam candidate application | Row of SXMEAP | Status 'A' or 'S' counts as active |
| Exam master entry | Row of SGMEXM (via SGMEXML1) | Exam code, name, base number |
| Exam centre | Row of SFCSTR | Centre number, name, station name, status |
| Cancel request | Logical parameter set (batch + message header fields) | The accepted selection handed from the screen to the controller to the build step |
| SMS batch list row / SMS text | Content of WRKLBL (WRKLBLL1) / WRKFIL | Built by SST594; Unable to determine from source code |
| Work member | Member name from MBR1 | Allocated per run, added to three files, zapped at the end |

## 12. Database Analysis

### 12.1 Exam schedule header listing view (SXMSDHL3)

Read-only, keyed access: SETLL positions on the window start date, then
sequential READ to the end of qualifying rows. Fields used: exam date (scan
key and window filter), centre number (chain into SFCSTR), centre status
('C' skip), exam number (filter and master lookup), batch number (returned on
accept; key for the candidate count), start/end times (display). The full
record layout and key definition are Unable to determine from source code (no
file DDS staged).

### 12.2 Exam candidate detail (SXMSDD)

Read-only: SETLL/READ by the row's batch number, until the first row of the
next batch. Fields used: batch number (key), candidate status ('C' rows enter
the count), application number (chain into SXMEAP). Layout beyond these fields:
Unable to determine from source code.

### 12.3 Exam candidate application (SXMEAP)

Read-only: CHAIN by the candidate row's application number. Fields used:
application status ('A' or 'S' counted as active). This file is the data-model
addition relative to the sibling module S690. Layout beyond these fields:
Unable to determine from source code.

### 12.4 Exam master (SGMEXM, lookup view SGMEXML1)

Read-only: CHAIN by exam code -- both for the entered code (validation, name,
base number) and for each row's exam number (row fill). A KRENAME F-spec (line
19) relates the record names SGMEXM and GMEXML1 within the staged listing.
Fields used: exam code (key), exam name, base/school number. Full layout:
Unable to determine from source code.

### 12.5 Exam centre master (SFCSTR)

Read-only: CHAIN by centre number -- for the entered centre (validation, name)
and for each row's centre (station name, status). Fields used: centre number
(key, 3 digits), status ('C' excluded from the list), centre name (40), station
name (8). Full layout: Unable to determine from source code.

### 12.6 Menu control (MENUCTL)

Opened, chained once with key 1 (miss indicator 99 not tested) and closed.
Same-named fields fill the screen control lines. Not a security gate.

### 12.7 User preference (MENUPRF)

Chained on the job user id from the system description space. The result (menu
user number plus 50 on a miss, zero on a hit) is assigned to an internal user
number that is never used again (dead assignment, O2).

### 12.8 SMS work files (WRKLBL / WRKLBLL1 / WRKFIL)

Per-session work files. The controller allocates a member name (MBRGET), adds
it to WRKLBL (logical member WRKLBLL1) and WRKFIL, overrides all three to that
member with shared access, and zaps all three at the end of every run. The
content (SMS batch rows and message text) is produced by the unstaged SST594:
Unable to determine from source code.

### 12.9 Display file (SST593FM)

Not a data entity; documented in section 2.3 and section 14.

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, diagram, entity definitions, relationships,
key design notes) is embedded in section 9A. The diagram source is repeated
here for the database analysis section:

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "one exam batch holds candidate rows"
    EXAM_CANDIDATE ||--o| EXAM_CANDIDATE_APPLICATION : "candidate row references its application"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "row exam code references the exam master"
    EXAM_SCHEDULE }o--|| EXAM_CENTRE : "row centre must exist in the centre master"
    EXAM_MASTER ||--o| CANCEL_REQUEST : "entered exam code filters the list"
    EXAM_CENTRE ||--o| CANCEL_REQUEST : "entered centre filters the list"
    USER ||--o| CANCEL_REQUEST : "one request per accepted run"
    MENU_CONTROL ||--o| CANCEL_REQUEST : "control record read once at start"
    CANCEL_REQUEST ||--o{ SMS_BATCH_LIST : "SST594 builds the batch rows for the accepted batch"
    CANCEL_REQUEST ||--|| SMS_BATCH_TEXT : "SST594 builds the message text"
    SMS_BATCH_LIST ||--o{ SMS_BATCH_TEXT : "list rows carry the recipient message"

    EXAM_SCHEDULE {
        numeric CENTRE_NO "SXSSTR 3 0, must exist in SFCSTR"
        date EXAM_DATE "SXSDTE 8 0, year month day, inside the period window"
        char CENTRE_STATUS "SXSSTS, rows with status C are skipped"
        numeric EXAM_NO "SXEXMN 6 0, matches the entered code when set"
        numeric BATCH_NO "SXSBCH 8 0, returned to the controller on accept"
        time START_TIME "SXSSTI 4 0"
        time END_TIME "SXSETI 4 0"
    }

    EXAM_CANDIDATE {
        numeric BATCH_NO "SETLL and READE key, matches the row batch"
        char CANDIDATE_STATUS "SXDSTS, only C rows are counted"
        numeric APPLICATION_NO "SXDAP#, chained into the application file"
    }

    EXAM_CANDIDATE_APPLICATION {
        numeric APPLICATION_NO_PK "chained by the candidate row"
        char APPLICATION_STATUS "SXESTS, A or S rows are counted"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the entered code and by the row exam number"
        string EXAM_NAME "SXMNAM, shown on screen and on each row"
        numeric BASE_NO "SGBNUM 3 0, passed to the detail program"
    }

    EXAM_CENTRE {
        numeric CENTRE_NO_PK "chained by the entered centre and by the row centre"
        char CENTRE_STATUS "SFSSTS, C rows are excluded from the list"
        string CENTRE_NAME "SFLOCD 40A, shown beside the centre field"
        string STATION_NAME "SFLOSN 8A, shown on each row"
    }

    SMS_BATCH_LIST {
        string CONTENT "built by SST594, Unable to determine from source code"
    }

    SMS_BATCH_TEXT {
        string CONTENT "built by SST594, Unable to determine from source code"
    }

    CANCEL_REQUEST {
        numeric BATCH_NO "8 0, first X-marked row"
        string MESSAGE_SOURCE "MSGSRC 6A, returned by SST594"
        string MESSAGE_TYPE "MSGTYP 3A, returned by SST594"
        string REFERENCE_SOURCE "REFSRC 1A, returned by SST594"
        numeric SCHOOL_NO "SCH 3 0, from the access check, passed on"
        string MESSAGE_TEXT_1 "MSGTX1 256A, returned by SST594"
        string MESSAGE_TEXT_2 "MSGTX2 203A, returned by SST594"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }

    USER {
        string USER_PROFILE_PK "job user id, resolved by CHAIN on MENUPRF"
        numeric INTERNAL_USER_NO "MENUSR plus 50 on a profile miss, assigned but never used"
    }
```

## 13. Data Flow

1. **Entry data:** the signed-in user id (from the job) goes to SGM580; the
   returned school context (&SCH) is carried through the build and send steps.
2. **Selection data:** the user's exam period / exam code / exam centre are
   validated against SGMEXML1, SFCSTR, SGM525 and DAT506; valid values become
   the filter set for the subfile build.
3. **List data:** SXMSDHL3 (scan) + SFCSTR (name/status), SGMEXM (exam name),
   SXMSDD + SXMEAP (candidate count) feed the displayed subfile rows.
4. **Selection result:** the first X-marked batch number (WXSBCH) plus status
   'OK' are returned to the controller as the &BATCH field.
5. **Message build:** &BATCH + &SCH go into SST594; SST594 writes the SMS
   batch rows into the overridden WRKLBL/WRKLBLL1 member and the message text
   into the WRKFIL member, and returns the message header fields (&MSGSRC,
   &MSGTYP, &REFSRC, &MSGTX1, &MSGTX2) and a status. (Content details: Unable
   to determine from source code.)
6. **Send:** the header fields go into SST895, which consumes the overridden
   work files. (Delivery details: Unable to determine from source code.)
7. **Cleanup:** the overrides are removed and the three work members deleted;
   no master file is written at any point.

## 14. User Interface Analysis

### 14.1 Control screen (SCRN1)

| Field (business) | Type | Business meaning / rule |
|---|---|---|
| Program tag | fixed text 'SST593' (1,3) | Module identification |
| Control line (menu name, date, time) | from MENUCTL | Screen header context |
| System date | 8-digit date (1,71) | Current date with century (DATE10) |
| Title | ' SMS To Inform Exam Schedule Cancelled ' (2,20) | Reverse-video module title |
| Exam Period | 6-digit number, ( YYYYMM ) (4,24) | Input; defaulted to current; lock 21 on validation failure |
| Exam name display | 40-character text (5,33) | Name of the entered exam code |
| Exam Code | 8-character (5,24) | Input via Cmd 02; lock 22 on validation failure |
| Exam Centre | 3-digit number (6,24) | Input; lock 23 on validation failure |
| Centre name display | 40-character text (6,33) | Name of the entered centre |
| Subfile record pointer | hidden | Current subfile position |
| Command keys | F1 Return, F2 Search Exam (also the change trigger), F7 Accept | Per the legend screen |

### 14.2 Subfile rows (SCRN2)

| Column (business) | Type | Business meaning |
|---|---|---|
| Sel | 1-character (X / I) | Row action marker; CHECK(ER) edit code; lock 23 |
| Date | 8-digit date, displayed dd/mm/yyyy | Exam date of the session |
| Name | 8-character code | Exam code of the session |
| Description | 21-character text | Exam name |
| Centre | 8-character text | Centre (station) name |
| Batch# | 8-digit number | Exam batch number |
| Time (start) | 4-digit time | Session start time |
| Time (end) | 4-digit time | Session end time |
| No.Of (candidates) | 3-digit number | Active candidate count (status 'C' detail + 'A'/'S' application); the row exists only when greater than 0 |

### 14.3 Legend screen (SCRN3)

| Field (business) | Business meaning |
|---|---|
| Control line | Menu control context |
| Cmd 01 = Return | F1 leaves the module |
| 'I' - View Details | Row key opens the batch detail view |
| Error line (60 characters, red) | Validation / row-action messages |
| Cmd 07 = Accept | F7 confirms the X-marked selection |
| Cmd 02 = Search Exam | F2 opens the exam code search |
| 'X' - Sel rec to send SMS | Row key marks the batch for the SMS |

## 15. Reports

No printer file (PRTF) is staged for this module and the staged program
contains no printer output: the module is screen-only. The batch detail view
opened with I is produced by the unstaged program SXM542: Unable to determine
from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Call target | Called from | Purpose | Staging status |
|---|---|---|---|
| SGM580 | SST593CL | Access check (SCH, level 1, PRGNM 'SST593') | Available (SCSRC, staged) |
| SST593 | SST593CL | Selection screen | Available (this module) |
| MBRGET | SST593CL | Free work member name | Available (CTLSRC, staged) |
| ADDMBR | SST593CL | Add work member to WRKLBL / WRKFIL | Available (CTLSRC, staged) |
| ADDLFMBR | SST593CL | Add logical member WRKLBLL1 | Available (CTLSRC, staged) |
| SST594 | SST593CL | SMS message builder | Not found |
| SST895 | SST593CL | Shared SMS sender | Not found |
| ZAPMBR | SST593CL | Delete the work members | Available (CTLSRC, staged) |
| DATE10 | SST593 | System date with century | Available (CTLSRC) |
| DAT507 | SST593 | Date format conversion (x3) | Available (CTLSRC) |
| SXM505 | SST593 | Exam code search popup (Cmd 02) | Not found |
| SGM525 | SST593 | Calendar validity of the derived date | Not found |
| DAT506 | SST593 | Year-range check of the derived date | Not found |
| SXM542 | SST593 | Batch detail view (I rows, view-only) | Not found |

### 16.2 Display Files

| Display file | Used by | Records |
|---|---|---|
| SST593FM | SST593 | SCRN1 (control), SCRN2 (subfile rows), SCRN3 (legend) |

## 17. Error Handling

Screen message table (SST593.RPG lines 361-369; shown in the 60-character red
error area):

| # | Text (verbatim) | Used by |
|---|---|---|
| 1 | Exam Period must not be blank. | Blank exam period (lock 21) |
| 2 | Exam Period not valid, please check. | SGM525 calendar failure (lock 21) |
| 3 | Exam Code does not exist, please check. | Unknown exam code (lock 22) |
| 4 | Reporting Time must not be blank. | dead -- never assigned |
| 5 | Reporting Time must not be >= 60 minutes. | dead -- never assigned |
| 6 | Please key in X=SELECT and I=VIEW Detail only. | Invalid row marker |
| 7 | No Records available for select, please check. | dead -- defined, never assigned |
| 8 | Exam centre not valid, please check. | Unknown exam centre (lock 23) |
| 9 | You are not authorised to access this exam centre records. | dead -- never assigned |

Controller-level outcomes: access failure (silent end), screen cancel or empty
accept (silent end), build failure (silent retry loop). There is no MONMSG and
no return-code checking on the work-file helper calls (O4): an abnormal end in
a helper can leave work members behind. The sender SST895's return status is
not checked.

## 18. Security

- The access gate is SGM580 in the controller: user group 'SCH', minimum
  access level 1, program name 'SST593' (the module's own name -- no
  cross-naming quirk). A non-OK result ends the job before any screen or data
  access.
- The user id is obtained with RTVUSRPRF and passed to SGM580; no other
  user-level check exists in the staged source.
- The screen program's MENUPRF chain has no security effect (dead result,
  O2).
- The message "You are not authorised to access this exam centre records."
  (message 9) is defined but never displayed by the staged program; there is
  no per-record centre authorisation in the staged code.
- IBM i object authority over the files still applies at the OS level.
- SGM580's on-screen failure presentation: Unable to determine from source
  code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M["Calling menu (S691)"] --> CLP["SST593CL"]
  CLP --> AUTH["SGM580: access check (Available, SCSRC)"]
  CLP --> PGM["SST593: selection screen (this module)"]
  CLP --> W1["MBRGET / ADDMBR / ADDLFMBR: work member allocation (Available, CTLSRC)"]
  CLP --> BLD["SST594: SMS message builder (Not found)"]
  CLP --> SND["SST895: shared SMS sender (Not found)"]
  CLP --> W2["ZAPMBR: work member removal (Available, CTLSRC)"]
  PGM --> D10["DATE10 / DAT507: date utilities (Available, CTLSRC)"]
  PGM --> S505["SXM505: exam code search (Not found)"]
  PGM --> S525["SGM525: calendar validator (Not found)"]
  PGM --> D506["DAT506: year range validator (Not found)"]
  PGM --> S542["SXM542: batch detail view (Not found)"]
```

| Level | Program | Calls |
|---|---|---|
| 0 | Calling menu | SST593CL |
| 1 | SST593CL | SGM580, SST593, MBRGET, ADDMBR (x2), ADDLFMBR, SST594, SST895, ZAPMBR (x3) |
| 2 | SST593 | DATE10, DAT507 (x3), SXM505, SGM525, DAT506, SXM542 |
| 2 | (leaf helpers) | Sources not staged for SXM505, SXM542, SGM525, DAT506, SST594, SST895 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  CLP["SST593CL (controller)"] --> RPG["SST593 (selection screen)"]
  CLP --> SGM580["SGM580 (access)"]
  CLP --> WFU["MBRGET / ADDMBR / ADDLFMBR / ZAPMBR (work-file utilities)"]
  CLP --> SST594["SST594 (SMS builder, unstaged)"]
  CLP --> SST895["SST895 (SMS sender, unstaged)"]
  RPG --> DSPF["SST593FM (display file)"]
  RPG --> HEL["SXM505 / SGM525 / DAT506 / SXM542 (unstaged helpers)"]
  RPG --> DU["DATE10 / DAT507 (date utilities)"]
  RPG --> F1["SXMSDHL3 (schedule)"]
  RPG --> F2["SXMSDD (candidate detail)"]
  RPG --> F3["SXMEAP (candidate application)"]
  RPG --> F4["SGMEXML1 / SGMEXM (exam master)"]
  RPG --> F5["SFCSTR (exam centre)"]
  RPG --> F6["MENUCTL / MENUPRF (menu and user)"]
  SST594 --> W1["WRKLBL / WRKLBLL1 / WRKFIL (work files)"]
  SST895 --> W1
```

## 21. Logical Architecture

- **Presentation:** SST593 + SST593FM (single screen, subfile of 11 rows,
  legend overlay). All user interaction happens here.
- **Selection and validation logic:** inside SST593 (validation pass,
  candidate-counted subfile build, row actions, accept return).
- **Orchestration:** SST593CL (access gate, work-file lifecycle, build/send
  sequence, retry loop, cleanup).
- **Communication:** SST594 (message assembly) + SST895 (delivery) -- both
  outside the staged source; the hand-off contract is the three overridden
  work files plus the message header fields.
- **Data:** read-only use of the exam domain files; the only writes are the
  transient work members.

The module is one run of a standard family pattern (access check, selection
screen, private work member, build program, shared sender, cleanup) shared
with S690 (SST959/SST960) and the SFC809 sibling; the module-specific logic is
the candidate-counted listing (SXMSDD + SXMEAP) and the centre-status filter
direction (skip 'C').

## 22. Diagram Index

| Figure | Subject | Location |
|---|---|---|
| fig1 | Process flow | section 5.2 (also in the Business Rules Wiki, section 5) |
| fig2 | Component dependency | section 20 |
| fig3 | Program call hierarchy | section 19 |
| fig4 | ERD (Business View) | section 12.10 and section 9A |

## 23. Technical Observations

### 23.1 Code Complexity

- SST593.RPG: 369 lines, one PLIST, two BEGSR subroutines (NEWOPT, LDSFLE),
  a nine-entry E-message table, one keyed subfile; straightforward but with
  a full re-validation on every keystroke (O12).
- SST593CL.CLP: 60 lines, four labels, no exception handling; the retry loop
  (build failure back to SCREEN1) is the only non-linear path.
- Overall complexity: low; the risk profile is dominated by the unstaged
  helpers (O5) and the dead code carried from the sibling (O2, O7).

### 23.2 Notable Patterns

- **Copy-adapt lineage (O6):** the staged program is a near line-for-line
  copy of the sibling SST959 (S690) with the candidate-counted listing added.
  Evidence: the header says "PROGRAM NAME: SST953" (matching neither the file
  name SST593 nor the menu), the description says "Send SMS to cancel Exam
  Schedule-Satellite" (written 25/05/2021, JANICE TAY), the hardcoded-template
  note (52 here vs 29 in SST959), and identical validation/flow line sequences.
  The DSPF carries old A*%%TS audit lines from 91/05/17 (user VINCENT) under
  the 2021-05-25 (TAYLH) update -- the form was adapted from an older screen.
- **Standard family work-file pattern:** MBRGET -> ADDMBR/ADDLFMBR -> OVRDBF
  (SHARE(*YES)) -> build -> send -> DLTOVR -> ZAPMBR, identical to S690.
- **Keystroke-driven re-processing:** validations, subfile reload and the
  accept test all run inside the EXFMT loop (O12).

### 23.3 Missing Documentation

- Six called programs have no staged source: SST594, SST895, SXM505, SXM542,
  SGM525, DAT506 (all "Not found" in Appendix A).
- No file DDS is staged for any of the nine data files: layouts, keys and
  status-letter meanings ('C', 'A', 'S') are undocumented (Unable to
  determine from source code).
- The staged RPG has no K-spec indicator legend; the F-key to key-letter
  mapping (F1=KA, F2=KB, F7=KG) follows the DSPF command functions.
- The DAT506 configured year range and SGM525's calendar rules are not
  reproducible from the staged source.

### 23.4 Commented-out / removed code

- **0 column-7 '-' lines**: no commented-out code in the staged SST593.RPG
  (ground truth: 369 lines, 94 column-7 '*' comment lines, 0 column-7 '-'
  lines). The 'O* T A B L E S' banner and the '**' marker line (lines 358-360)
  are structural markers of the E-message table, not commented-out code.
- **Legacy change markers (O8):** 32 non-ASCII bytes in the staged RPG (31 at
  column 5, 1 at column 2) are invalid high bytes in the sequence-number area
  -- legacy SEU change marks; per the fixed-format rule they do not make the
  affected lines comments. No document of this module reproduces those bytes.
- **Dead message texts (O7):** messages 4, 5 (Reporting Time -- details of the
  copied sibling), 7 (No Records available) and 9 (centre authorisation) are
  defined but never assigned by the staged code.
- **Dead assignments (O2):** INUSR# (MENUPRF result), the KEYFDS KLIST, and
  the WCNT selection counter (incremented on X rows but never tested) are
  computed and never used; the unassigned WRTIME/FRDTE/TODTE fields are passed
  to SXM542 as-is.
- **Unfilled named space (O3):** the TIME named space at (2,71) of SCRN1 is
  never filled by the staged program.
- **Staged CLP/DSPF:** no commented-out code (CL uses no comment markers in
  the staged listing; DSPF A*-lines are source-level annotations).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role in this module | Record layout |
|---|---|---|
| SXMSDHL3 | Exam schedule header listing view (subfile source) | Unable to determine from source code (no DDS staged) |
| SXMSDD | Exam candidate detail per batch (counted) | Unable to determine from source code (no DDS staged) |
| SXMEAP | Exam candidate application (status counted) | Unable to determine from source code (no DDS staged) |
| SGMEXML1 / SGMEXM | Exam master (validation and fill) | Unable to determine from source code (no DDS staged) |
| SFCSTR | Exam centre master (validation, names, status) | Unable to determine from source code (no DDS staged) |
| MENUCTL | Menu control (screen control lines) | Available (staged utility file) |
| MENUPRF | User preference (dead lookup) | Available (staged utility file) |
| WRKLBL / WRKLBLL1 | SMS batch list work file (per-session member) | Built/consumed by unstaged SST594/SST895 |
| WRKFIL | SMS message text work file (per-session member) | Built/consumed by unstaged SST594/SST895 |

### A.2 Programs

| Program | Called from | Mark |
|---|---|---|
| SST593 | SST593CL | Available |
| SGM580 | SST593CL | Available |
| MBRGET | SST593CL | Available (CTLSRC) |
| ADDMBR | SST593CL | Available (CTLSRC) |
| ADDLFMBR | SST593CL | Available (CTLSRC) |
| ZAPMBR | SST593CL | Available (CTLSRC) |
| DATE10 | SST593 | Available (CTLSRC) |
| DAT507 | SST593 | Available (CTLSRC) |
| SST594 | SST593CL | Not found |
| SST895 | SST593CL | Not found |
| SXM505 | SST593 | Not found |
| SXM542 | SST593 | Not found |
| SGM525 | SST593 | Not found |
| DAT506 | SST593 | Not found |

Notes: MBRGET, ADDMBR, ADDLFMBR and ZAPMBR are staged in
01_SOURCE_FILE\_SUBPROGRAMS with real content and are listed in the
_subprograms inventory as CTLSRC (the project rule "library UNKNOWN" for these
four utilities is superseded by that staging for this build). SST594 and
SST895 are shared with the sibling module S690 (SST960/SST895 there) but have
no staged source anywhere in 01_SOURCE_FILE.

### A.3 Display Files

| Display file | Used by | Mark |
|---|---|---|
| SST593FM | SST593 | Available (staged in this module's folder) |

### A.4 Printer Files

None -- no printer file is referenced by the staged source.

### A.5 Summary

- Source files staged for this module: 3 (CLP, RPG, DSPF).
- Data files referenced: 9 (all read-only except the three per-session work
  files).
- Programs called: 14 distinct targets -- 8 Available (1 module, 1 SCSRC, 6
  CTLSRC), 6 Not found (SST594, SST895, SXM505, SXM542, SGM525, DAT506).
- Display files: 1 (staged). Printer files: 0. Batch job submission: none.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST593CL.CLP | 60 | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule\SST593CL.CLP |
| SST593.RPG | 369 | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule\SST593.RPG |
| SST593FM.DSPF | 115 | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule\SST593FM.DSPF |

The full text of each member is in the staged source folder above; the line
references used throughout this document are to those staged files. Byte
note: the staged RPG carries 32 legacy change-marker bytes (non-ASCII) that no
document of this module reproduces; the CLP and DSPF are byte-clean ASCII.

## Appendix C: Prompt Version History

| Version | Date | Standard | Note |
|---|---|---|---|
| 2.0 | 2026-12-21 | v2 Business View (S401-S450 shared standard, binding via the S601-S765 batch spec) | Fresh build for S691 (batch 10); no previous writers on this module; sibling S690 (SST959) used only as a structural cross-reference |

## Appendix D: Program Call Matrix

### D.1 Calls from SST593CL.CLP

| Call target | Purpose | Where staged |
|---|---|---|
| SGM580 | Access check (SCH, level 1, PRGNM 'SST593') | _SUBPROGRAMS (SCSRC) |
| SST593 | Selection screen | this module's folder |
| MBRGET | Free work member name | _SUBPROGRAMS (CTLSRC) |
| ADDMBR | Add member to WRKLBL / WRKFIL | _SUBPROGRAMS (CTLSRC) |
| ADDLFMBR | Add logical member WRKLBLL1 | _SUBPROGRAMS (CTLSRC) |
| SST594 | SMS message builder | Not found |
| SST895 | Shared SMS sender | Not found |
| ZAPMBR | Delete the three work members | _SUBPROGRAMS (CTLSRC) |

### D.2 Calls from SST593.RPG

| Call target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | CTLSRC (confirmed available) |
| DAT507 | Date format conversion (3 call sites) | CTLSRC (confirmed available) |
| SXM505 | Exam code search popup (Cmd 02) | Not found |
| SGM525 | Calendar validity of the derived first-of-month date | Not found |
| DAT506 | Year-range check of the derived date | Not found |
| SXM542 | Batch detail view (I rows, view-only option) | Not found |

# SST959 -- SMS To Remind Licencee Exam Sched

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S690 |
| Menu name | SMS To Remind Licencee Exam Sched |
| Entry program (CLP) | SST959CL |
| Interactive program | SST959 |
| Display file | SST959FM |
| Batch job program | none -- no job is submitted; the SMS build and send run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12 |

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

This module implements the "SMS To Remind Licencee Exam Sched" menu option
(S690): an authorized school user chooses an exam schedule batch -- by exam
period (defaulted to the current year/month), and optionally by exam code and
by exam centre -- and an SMS reminder of that batch's exam schedule is sent
to its candidates.

On the screen (SST959) the user:

- sees the exam period defaulted to the current YYYYMM and can edit it;
- optionally searches an exam code with Cmd 02 (via the selection program
  SXM505) and/or enters an exam centre;
- sees a subfile of the matching exam schedules: exam date, exam code and
  name, centre name, batch number, start and end times, and the count of
  candidates in "S" status for that batch;
- marks the row(s) to remind with X, and may open a row's detail view with I
  (via SXM542);
- accepts with Cmd 07 (which returns the first X-marked batch) or cancels
  with Cmd 01.

The CL wrapper (SST959CL) first performs the program access check via SGM580
with user group 'SCH', minimum access level 1 and PRGNM = 'SST959' -- the
program's own name; there is no cross-naming quirk in this CLP. On a cancel
code other than 'OK' it ends silently without showing any screen. The screen,
the work-file setup, the SMS build (SST960) and the send (SST895) all run in
the user's interactive job: there is no SBMJOB and no MSGJOBQ anywhere in the
staged controller -- this module does not submit a batch job. On an OK return
from the screen, the controller allocates a free work member (MBRGET), adds it
to the SMS batch list file (WRKLBL) and to the SMS text file (WRKFIL), adds
the logical member (WRKLBLL1), overrides all three files to that member with
shared access, calls SST960 to build the SMS batch for the selected batch, and
-- when SST960 returns OK -- calls the shared SMS sender SST895 (the same
shared sender used by the sibling module S616 "To Inform GIRO Deduction
Fail"). The controller always removes all file overrides and zaps the three
work members on every path after they are created.

The SMS content and the actual delivery live in SST960 and SST895, whose
sources are not staged: what SST960 assembles (per-candidate rows,
per-recipient text, mobile-number resolution, the hardcoded message template
number 29 noted in the screen program's header) and how SST895 delivers and
logs are all Unable to determine from source code. The module writes no master
data file; the only created data are the per-session work members, which are
destroyed at the end of every run.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SST959CL.CLP | 59 | 01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched\SST959CL.CLP |
| SST959.RPG | 357 | 01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched\SST959.RPG |
| SST959FM.DSPF | 117 | 01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched\SST959FM.DSPF |

Companion send members SST960 and SST895: Not found (no staged source
anywhere in 01_SOURCE_FILE). The search and detail programs SXM505 and SXM542:
Not found.

Staged-file byte note: the staged SST959.RPG contains 32 non-ASCII bytes
(invalid high bytes at column 5 of 32 lines -- legacy SEU change markers in
the sequence-number area, so the affected lines remain active code, not
comments; ground truth verified: 357 lines, 91 column-7 '*' comment lines, 0
column-7 '-' lines). Those bytes have been replaced with '~' in the Appendix B
listing to keep this document ASCII-only; they are the only deviation from the
raw staged bytes. The staged CLP and DSPF are byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display
file, the validation logic, and the work-file setup and call orchestration,
all as traceable from the staged source. Out of scope (marked "Unable to
determine from source code" where relevant): the send programs SST960 and
SST895 (message assembly, mobile-number resolution, template 29, delivery,
logging), the search program SXM505 and the detail program SXM542,
SGM580's on-screen failure presentation, and the internal layouts of the
unstaged files SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM, SFCSTR, WRKLBL, WRKLBLL1
and WRKFIL.

## 2. Program Overview

### 2.1 SST959CL.CLP (CL wrapper, 59 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; on accept create and override the per-session work members; call the SMS builder SST960 and the shared sender SST895; clean up |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SST959', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none directly (overrides WRKLBL, WRKLBLL1, WRKFIL to the allocated member) |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SST959, IF/GOTO, CALL MBRGET, CALL ADDMBR (x2), CALL ADDLFMBR, OVRDBF (x3, SHARE(*YES)), CALL SST960, CALL SST895, DLTOVR FILE(*ALL), CALL ZAPMBR (x3) |

Declared variables: &MSGSRC (char 6), &MSGTYP (char 3), &REFSRC (char 1),
&MSGTX1 (char 256), &MSGTX2 (char 203), &MINLVL (1 0, value 1), &INNBR (5 0),
&SCH (3 0), &STRNUM (3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8,
value 'SST959'), &USRLVL (1 0), &CANCOD (char 2), &CANCO2 (char 2), &CANCO3
(char 2), &BATCH (8 0), &MBR1 (char 8).

Flow (all in the user's interactive job; no SBMJOB, no MSGJOBQ): retrieve the
signed-in user (RTVUSRPRF); SGM580 access check, GOTO ENDALL unless &CANCOD =
'OK'; CALL SST959 PARM(&BATCH &CANCO2) -- &BATCH is returned as the selected
exam batch (8 0), &CANCO2 as the screen outcome; GOTO ENDALL if &CANCO2 not
'OK' (user cancelled -- no work member, no send). Otherwise the START label:
CALL MBRGET(&MBR1) for a free member name; CALL ADDMBR('WRKLBL' &MBR1); CALL
ADDLFMBR('WRKLBLL1' 'WRKLBL' &MBR1); CALL ADDMBR('WRKFIL' &MBR1); three
OVRDBF overrides (WRKLBL, WRKLBLL1, WRKFIL) to &MBR1 with SHARE(*YES). Then
CALL SST960 PARM(&BATCH &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3)
-- SST960 returns the message header and a status; IF &CANCO3 not 'OK' GOTO
END (skip the send). Otherwise CALL SST895 PARM(&MSGSRC &MSGTYP &SCH &REFSRC
&MSGTX1 &MSGTX2). The END label: DLTOVR FILE(*ALL) and CALL ZAPMBR for
'WRKLBLL1', 'WRKLBL' and 'WRKFIL'. ENDALL: ENDPGM.

Structural quirk (observation O6): the label END appears twice -- at line 53
(the cleanup block: DLTOVR + three ZAPMBR calls) and again at line 59 (a
second ENDPGM). In CL a label name must be unique within a program, so the
staged listing as shown cannot be the exact compiled form; the first END (the
cleanup) is the live target of the GOTO and the fall-through, and the second
END: ENDPGM at line 59 is unreachable dead code as written. The flow is
documented as: both the OK and the build-failed paths converge on the END
cleanup, then end.

There is no MONMSG, no return-code check on MBRGET/ADDMBR/ADDLFMBR/OVRDBF, and
no result check on SST895.

### 2.2 SST959.RPG (interactive program, OPM RPG, 357 lines)

| Attribute | Value |
|---|---|
| Header | PROGRAM NAME SST959; DESCRIPTION "SMS to remind Licencee Exam Schedule - Scr1"; DATE WRITTEN 11/10/2012; WRITTEN BY JANICE TAY; header note "Hard code message template number 29" |
| Type | OPM RPG (fixed format); 357 lines, 91 column-7 '*' comment lines, 0 column-7 '-' lines (no commented-out code); invalid high bytes in column 5 of 32 lines are legacy change markers, not comment markers |
| Files | SST959FMCF (E WORKSTN, KINFDS INFDS, RRN KSFILE SCRN2 subfile), MENUCTL (I E UC, unkeyed), MENUPRF (I E K), SXMSDHL3 (I E K), SXMSDD (I E K), SGMEXML1 (I E K), SGMEXM (I E K; a KRENAME F-spec at line 18 relates the names SGMEXM and GMEXML1), SFCSTR (I E K) |
| Arrays/structures | E table ERR (1 x 15 x 60) of screen messages, referenced ERR,1..ERR,9 via comma notation; INFDS DS with SFLLOC (378-379); DS TEMDAT(1-80)/TEMMM(1-60)/TEMDD(7-80) for the first-of-month date build (overlapping subfields -- see O1); SDS with USERID (254-263) |
| Entry parameters | WXSBCH (8 0, returned exam batch), WSTS (2, 'KA' on cancel / 'OK' on accept) -- matching the CL wrapper |
| Calls | DATE10, DAT507 (x3), SXM505, SGM525, DAT506, SXM542 |

Processing outline (all references to source lines of SST959.RPG):

1. Lines 39-41: OPEN/CHAIN(key 1, indicator 99 not tested)/CLOSE MENUCTL --
   the menu control record read once at start; not a gate.
2. Lines 43-45: CHAIN MENUPRF on the job user (USERID); on a hit INUSR# =
   MENUSR (5 0), on a miss INUSR# = 0. INUSR# is never referenced again
   (dead assignment, O2).
3. Lines 48-56: CALL DATE10 returns the current date with century (SCDATE for
   the screen); CALL DAT507 converts DMY to YMD; CURDTE (8 0) holds YYYYMMDD.
4. Lines 58-65: the exam period is defaulted to the current year/month:
   WEXMYM = CURDTE DIV 100; the selection window is derived: WEXSTD =
   WEXMYM x 100 + 1 (first day of the month), WEXEND = WEXSTD + 30.
5. Lines 67-69: KLIST KEYFDS (TBLNAM, TBLVAL) is defined but never referenced
   (dead, O2).
6. Lines 71-72: MOVEL 'KA' WSTS (initial outcome = cancel); EXSR NEWOPT loads
   the initial subfile.
7. Line 74 START tag; line 75 WRITE SCRN3 (the legend overlay); line 76 EXFMT
   SCRN1; line 77 MOVEA '000000' *IN,21 clears indicators 21-26; line 78
   blanks the error line; line 80 Z-ADD SFLLOC SFSTRT.
8. Lines 83-86: Cmd 01 (key KA): MOVEL 'KA' WSTS, GOTO END (cancel).
9. Lines 91-101: Cmd 02 (key KB, Search Exam): CALL SXM505 PARM WXMSNM
   (returns the exam number); blank WXMNAM; CHAIN SGMEXML1 -- on a hit (N95)
   copy SXMNAM to WXMNAM and SGBNUM to BASE#.
10. Lines 105-150: Validate Exam Period. WEXMYM zero -> ERR,1 + lock 21.
    Otherwise build the first-of-month date into TEMDAT (Z-ADD the year-month
    into TEMMM, then day 01 into TEMDD -- overlapping subfields, O1), convert
    to DMY (DAT507), SGM525 calendar check (bad -> ERR,2 + lock 21), DAT506
    year-range check (bad -> the utility's own message onto the error line +
    lock 21). On success the window WEXSTD/WEXEND is recomputed from the
    period.
11. Lines 153-170: Validate Exam Code. Blank out WXMNAM, zero WXMNUM and
    BASE#; if WXMSNM is non-blank, CHAIN SGMEXML1 -- miss -> ERR,3 + lock 22;
    hit -> copy SXMNUM, SXMNAM and SGBNUM (BASE#).
12. Lines 172-182: Validate Exam Centre. Blank WFLOCD; if WXSSTR is non-zero,
    CHAIN SFCSTR -- miss -> ERR,8 + lock 23; hit -> copy SFLOCD to WFLOCD.
13. Lines 187-190: if the change indicator 02 is set (a field changed on
    screen), EXSR NEWOPT (reload the subfile) and GOTO START.
14. Line 199: N51 (no qualifying data) -> GOTO START (re-display empty).
15. Lines 204-236: subfile pass 1 (per-row). Zero WCNT and XRRN; DO 1..SAVRRN:
    CHAIN SCRN2 -- for each present row: an SEL other than I, X or blank is
    cleared, updated and flagged with ERR,6; SEL = 'I' sets OPT = '2' and
    CALL SXM542 (PARM YXSBCH, WRTIME 20, FRDTE 80, TODTE 80, BASE# 30, OPT 1,
    ETYPE 1), then clears and updates SEL; SEL = 'X' increments WCNT.
16. Line 238: NKG (Cmd 07 not pressed) -> GOTO START (re-display).
17. Lines 240-251: subfile pass 2 (accept). Zero YRRN; DO 1..SAVRRN: CHAIN
    SCRN2 -- the first row whose SEL = 'X' copies YXSBCH to WXSBCH, sets
    WSTS = 'OK' and GOTO END.
18. Lines 253-255: END tag: SETON LR, RETRN.
19. Lines 260-271: NEWOPT BEGSR: SETLL SXMSDHL3 at WEXSTD; zero RRN and SAVRRN;
    SETON 50; WRITE SCRN1 (indicator 50 -> SFLCLR); SETOF 50 51 55; EXSR LDSFLE.
20. Lines 275-342: LDSFLE BEGSR: SETOF 55; READ SXMSDHL3; DOW on the read -- a
    row is listed only when its school exists in SFCSTR, its status SXSSTS =
    'S', its date SXSDTE is on or before WEXEND, its exam matches WXMNUM when
    set, and its school matches WXSSTR when set. Per listed row: fill YXSBCH,
    the display date VXSDTE (DAT507 YMD->DMY) and YXSDTE, the centre name
    YXSSTN (CHAIN SFCSTR), the exam code and name YXMSNM/YXMNAM (CHAIN SGMEXM
    on SXEXMN), the times YXSSTI/YXSETI, and CAND# = the count of SXMSDD rows
    for that batch with status 'S'. On the first row SETON 51; WRITE SCRN2 per
    row. After the loop: Z-ADD 1 SFSTRT, Z-ADD RRN SAVRRN.
21. Lines 344-357: the message table block (the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section, not
    commented-out code) holding the nine message strings listed in section 17.

### 2.3 SST959FM.DSPF (display file, 117 lines)

Three records in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24),
file-level PRINT attribute unused by any output specification in the staged
program):

- SCRN2 (subfile, KEEP): the exam schedule rows, 12 held / 11 displayed
  (SFLSIZ(0012), SFLPAG(0011)). Columns: SEL (1A, B, 10,3, CHECK(ER), lock 23),
  VXSDTE (8Y0, O, 10,5, dd/mm/yyyy, blue), YXMSNM (8A, O, 10,16, yellow),
  YXMNAM (21A, O, 10,25), YXSSTN (8A, O, 10,47, pink), YXSBCH (8Y0, O, 10,56,
  blue), YXSSTI (4Y0, O, 10,65, yellow, hh:mm), YXSETI (4Y0, O, 10,71, red,
  hh:mm), CAND# (3Y0, O, 10,77, green); hold fields YXSSTR (3S0H) and YXSDTE
  (8S0H).
- SCRN1 (SFLCTL(SCRN2)): SFLSIZ(0012), SFLPAG(0011), CF01, CF07, CF02,
  CHANGE(02), KEEP, BLINK, OVERLAY; N50/N51 SFLDSP and SFLDSPCTL, 50 SFLCLR;
  SFSTRT (4S0H) SFLRCDNBR; 'SST959' (1,3); the CTLCTR control line (1,20,
  REFFLD CTLCTR MENUCTL); 'Date:' (1,65) and SCDATE (1,71); the reverse-video
  title '  SMS To Remind Licencee Exam Schedule  ' (2,20); 'Time:' (2,65) and
  the TIME named space (2,71, never filled -- O3); the two subfile header
  rows (8-9); 'Exam Period.......:' (4,4) with WEXMYM (6Y0, B, 4,24, lock 21)
  and '( YYYYMM )' (4,33); 'Exam Code.........:' (5,4) with WXMSNM (8A, B,
  5,24, lock 22) and WXMNAM (5,33, pink); 'Exam Centre.......:' (6,4) with
  WXSSTR (3Y0, B, 6,24, lock 23) and WFLOCD (6,33, blue).
- SCRN3: KEEP; the CTLSCR control line (22,2, REFFLD CTLSCR MENUCTL);
  'Cmd 01 = Return' (23,2); '''I'' - View Details' (23,31, pink); ERROR (60A,
  O, 21,11, red); 'Cmd 07 = Accept' (23,64); 'Cmd 02 = Search Exam' (24,2);
  '''X'' - Sel rec to send SMS' (24,31, pink).

Command functions: CF01 (F1 = Cmd 01 Return, *INKA), CF02 (F2 = Cmd 02 Search
Exam, *INKB), CF07 (F7 = Cmd 07 Accept, *INGK). CF03 and CF05 are not defined,
so *INKC and *INKE can never be set by the screen. Indicator usage: 21 (Exam
Period lock), 22 (Exam Code lock), 23 (Exam Centre lock / SEL error), 50
(SFLCLR), 51 (subfile has data).

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Select an exam schedule batch (by period, optional exam code and centre) and have an SMS reminder of that batch's exam schedule sent to its candidates |
| Trigger | Menu option "SMS To Remind Licencee Exam Sched" (S690) |
| Entry | SST959CL (authenticates via SGM580 and calls SST959) |
| Inputs | Exam period (6-digit YYYYMM, defaulted to current), exam code (8A, optional, via Cmd 02), exam centre (3-digit, optional), row selection marks (X = select, I = view detail) |
| Outputs | On accept: the selected exam batch (8 0) returned to the controller; the controller builds the SMS batch (SST960) and sends it (SST895) into the per-session work files; no spooled report |
| Files written | none (master); per-session work members of WRKLBL, WRKLBLL1, WRKFIL (created and destroyed by the controller) |
| Files read | SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM, SFCSTR, MENUPRF, MENUCTL (+ INVDAT via DATE10, OPTIONX via DAT506, and the second-level reads of the unstaged send programs) |
| Programs called | SGM580, SST959, MBRGET, ADDMBR, ADDLFMBR, SST960, SST895, ZAPMBR (controller); DATE10, DAT507, SXM505, SGM525, DAT506, SXM542 (screen) |
| Batch job | No -- no SBMJOB and no MSGJOBQ in the staged controller; the build and send run synchronously in the user's interactive job |

Feature list:

1. Access-gated single selection screen (BR-001).
2. All work in-job, no batch job (BR-002).
3. User profile lookup at start (result unused) (BR-003).
4. Exam period defaulted to the current year/month, driving a fixed
   selection window (BR-004).
5. Period, exam code and exam centre validation on every screen pass
   (BR-005 to BR-008).
6. Subfile of matching exam schedules rebuilt on any field change, with
   per-batch candidate counts (BR-009).
7. Selection column: X (select), I (view detail), blank (BR-010).
8. Cmd 07 returns the first X-marked batch; Cmd 01 cancels (BR-011, BR-012).
9. On accept the controller creates the per-session work files and calls the
   message builder (BR-013).
10. The shared SMS sender is called only when the build succeeded (BR-014).
11. The controller always cleans up the work files (BR-015).
12. The SMS content and template are defined outside the staged members
    (BR-016).

## 4. Logical Application Structure

Three-layer structure typical of the Yamaha request-and-send family:

1. Controller layer -- SST959CL: authentication (SGM580), orchestration,
   work-member allocation (MBRGET/ADDMBR/ADDLFMBR), overrides (OVRDBF), the
   build call (SST960), the send call (SST895) and cleanup (DLTOVR +
   ZAPMBR).
2. Presentation/validation layer -- SST959 + SST959FM: one screen; all data
   reads are existence/authorization checks and display enrichment; no
   master-file writes.
3. Send layer -- SST960 (build) and SST895 (send, shared): receive the
   accepted batch (and, from SST960, the message header) against the
   overridden work files; produce and deliver the SMS. Unable to determine
   from source code (neither is staged).

| Component | Kind | Responsibility |
|---|---|---|
| SST959CL | CL | Gate, launch, allocate work members, build, send, clean up |
| SST959 | OPM RPG | Screen loop, period/code/centre validation, subfile load, X/I handling, accept/cancel key |
| SST959FM | DSPF | Screen layout, CF01/CF02/CF07, field locks 21-23, subfile SCRN2 |
| SST960 | send step (build) | Build the SMS batch and message header for the selected batch (not staged) |
| SST895 | shared sender | Deliver (and log) the SMS (not staged) |
| Shared utilities | CL/RPG | SGM580 auth; MBRGET/ADDMBR/ADDLFMBR/ZAPMBR work members; DATE10/DAT507/SGM525/DAT506 dates; SXM505 code search; SXM542 detail |

## 5. Process Flow

### 5.1 Numbered Flow

1. Menu invokes SST959CL.
2. RTVUSRPRF + SGM580 ('SCH', level 1, 'SST959'); a non-OK cancel ends the
   run silently.
3. CALL SST959: MENUCTL control read; MENUPRF user-number lookup; DATE10/
   DAT507 date setup; period defaulted to the current year/month; the
   subfile loaded for the period window.
4. EXFMT SCRN1; the user edits the period, searches a code (Cmd 02, via
   SXM505) and/or enters a centre.
5. Every keypress: KA cancels first; otherwise the period, code and centre
   validations run in source order (any field change reloads the subfile); on
   failure the message shows, the field locks, the screen re-displays.
6. Per row: an invalid mark is cleared with ERR,6; I opens the detail
   program SXM542; X marks the row.
7. Cmd 07 (F7) with an X-marked row returns the first X batch and WSTS =
   'OK'; Cmd 07 with no X, or any other key, re-displays or cancels.
8. Back in the CLP: a non-OK return ends the run (no work member, no send);
   otherwise MBRGET/ADDMBR/ADDLFMBR allocate and override the work members,
   SST960 builds the batch, and SST895 sends when SST960 returned OK.
9. The controller removes all overrides and zaps the three work members,
   then ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S690: SMS To Remind Licencee Exam Sched"] --> B["Controller SST959CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SST959"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no send"]
    D -- "yes" --> F["Screen SST959: period defaulted to current YYYYMM, subfile loaded for the period window"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: non-OK status, nothing sent"]
    G -- "no" --> I["Validate period, exam code, exam centre; rebuild subfile on any field change"]
    I -- "validation fails" --> J["Error message shown, affected field locked, re-display"]
    J --> F
    I -- "pass" --> K{"Cmd 07 Accept with an X-selected row"}
    K -- "no X selected" --> H
    K -- "yes" --> L["First X batch returned to controller with status OK"]
    L --> M["Create and override per-session work members WRKLBL, WRKLBLL1, WRKFIL"]
    M --> N["CALL SST960 with the selected batch: build SMS batch and message header"]
    N --> O{"SST960 status OK"}
    O -- "no" --> P["Skip send, go to cleanup"]
    O -- "yes" --> Q["CALL SST895 shared SMS sender with the message header: behaviour Unable to determine from source code"]
    Q --> P
    P --> R["Cleanup: remove overrides, zap work members, end"]
```

## 6. Decision Logic

Key conditional decisions, in execution order:

| Decision | Condition | True path | False path |
|---|---|---|---|
| Access granted | &CANCOD = 'OK' from SGM580 | run screen | end silently (ENDALL) |
| Screen outcome | &CANCO2 = 'OK' after SST959 returns | allocate work members | end (ENDALL, no send) |
| Period entered | WEXMYM not zero | continue period checks | ERR,1 + lock 21, re-display |
| Real month | SGM525 accepts the first-of-month date | continue year range | ERR,2 + lock 21, re-display |
| Year in range | DAT506 returns no error | recompute window | DAT506 message + lock 21, re-display |
| Code entered | WXMSNM not blank | CHAIN SGMEXML1 | skip code filter |
| Code exists | SGMEXML1 chain hit | name and base filled | ERR,3 + lock 22, re-display |
| Centre entered | WXSSTR not zero | CHAIN SFCSTR | skip centre filter |
| Centre exists | SFCSTR chain hit | centre name filled | ERR,8 + lock 23, re-display |
| Field changed | change indicator 02 set | EXSR NEWOPT (reload subfile) | continue |
| Subfile empty | indicator 51 not set | re-display (START) | process rows |
| Row mark valid | SEL is I, X or blank | handle I or X | clear mark + ERR,6 |
| Row detail | SEL = 'I' | CALL SXM542, clear mark | continue |
| Row selected | SEL = 'X' | increment WCNT | continue |
| Accepted | indicator KG (F7) set | find first X row, return batch + OK | re-display (START) |
| Build succeeded | &CANCO3 = 'OK' from SST960 | CALL SST895 | skip send, cleanup |

The subfile load (LDSFLE) is a full sequential pass from the window start
date: each SXMSDHL3 record is tested against the school master, the status,
the window end, the exam filter and the centre filter, and only qualifying
records are written to the subfile. Because there is no capacity guard, a
large qualifying set is not limited to the 12-row subfile (O11).

## 7. State Transitions

The module is a single-screen request followed by a synchronous send; its
state model:

| State | Trigger | Next state |
|---|---|---|
| ENTRY | menu invocation | AUTH |
| AUTH | SGM580 cancel not OK | END (silent) |
| AUTH | SGM580 OK | SCREEN (defaults and subfile computed first) |
| SCREEN (awaiting input) | any key | VALIDATING |
| VALIDATING | validation error | SCREEN (message + field locks) |
| VALIDATING | valid, key KA | JOB_CHECK (with 'KA') |
| VALIDATING | valid, field changed | SCREEN (subfile reloaded) |
| VALIDATING | valid, other key than KG and KA | SCREEN |
| VALIDATING | valid, key KG with an X row | JOB_CHECK (with 'OK' + batch) |
| JOB_CHECK | outcome 'KA' | END (no work member, no send) |
| JOB_CHECK | outcome 'OK' | WORKFILES (MBRGET + ADDMBR/ADDLFMBR + OVRDBF) |
| WORKFILES | SST960 returns OK | SEND (CALL SST895) then CLEANUP |
| WORKFILES | SST960 returns not OK | CLEANUP (skip send) |
| SEND | SST895 returns (result unchecked) | CLEANUP |
| CLEANUP | DLTOVR + ZAPMBR done | END |

No persistent state is kept between runs: the work members are created and
zapped within a single run, and no master file is written.

## 8. Business Rules

# SMS To Remind Licencee Exam Sched

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the SMS To Remind Licencee Exam Sched
module (menu S690: controller program SST959CL, interactive program SST959,
display file SST959FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorised school user choose an exam schedule batch --
by exam period, and optionally by exam code and by exam centre -- and have
an SMS reminder of the exam schedule sent to the candidates of that batch.
The staged selection screen collects and validates the choice and hands the
selected exam batch to the controller; the controller then creates a
per-session work file, calls the message-building program SST960 for that
batch, and, when that program returns success, calls the shared SMS sender
SST895. Neither SST960 nor SST895 is staged, so the message-construction and
actual-SMS-sending half of the module is documented only as far as the call
wiring in the staged controller proves.

Source basis: staged members SST959CL.CLP (59 lines), SST959.RPG (357
lines), SST959FM.DSPF (117 lines) in
01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence area (columns 1-5) carries house
change markers that are stored as invalid high bytes in the staged copy
(each renders as a replacement character; the Complete Functional
Specification Appendix B listing shows them as '~'). Those markers are not comment markers;
a line is a comment only when column 7 is '*'. Ground truth verified for
SST959.RPG: 357 lines, 91 comment lines (column 7 = '*'), 0 commented-out
code lines (column 7 = '-').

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

The SMS To Remind Licencee Exam Sched menu option reminds exam candidates
about their upcoming licencee exam schedule by SMS. The user is presented
with a single selection screen. The exam period is defaulted to the current
year/month and can be edited; an exam code can be looked up with a search
command; an exam centre (school) can optionally be entered to restrict the
list. A list of matching exam schedules is then shown, each row carrying the
exam date, the exam code and name, the centre name, the batch number, the
exam start and end times, and the number of candidates in "S" status for
that batch. The user marks the row(s) to be reminded with X, may open a
detail view of a row with I, and accepts with Cmd 07.

On accept, the controller sets up a private work file for the session,
passes the selected exam batch to the message-building program SST960, and,
when that program returns OK, passes the assembled message header and work
file to the shared SMS sender SST895 (the same shared sender used by the
sibling SMS module S616 "To Inform GIRO Deduction Fail"). The screen legend
states the intent directly: "'X' - Sel rec to send SMS".

| Program | Type | Purpose |
|---|---|---|
| SST959CL | CL controller | access check (SGM580); run the selection screen; on accept create and override the per-session work members; call SST960 to build the SMS batch; call the shared SMS sender SST895 when SST960 returns OK; clean up (remove overrides, zap members) |
| SST959 | Interactive RPG | one selection screen: default and validate the exam period, exam code and exam centre; load the subfile of matching exam schedules with per-batch candidate counts; return the first X-selected batch or a cancel outcome |
| SST959FM | Display file | the selection screen (title "SMS To Remind Licencee Exam Schedule"); the subfile of exam schedules; legends Cmd 01 = Return, Cmd 02 = Search Exam, Cmd 07 = Accept, 'I' = View Details, 'X' = Sel rec to send SMS |
| SST960 | SMS message builder (called by the controller) | builds the SMS batch for the selected exam batch into the work files and returns the message header fields. Source not staged: content is Unable to determine from source code |
| SST895 | Shared SMS sender (called by the controller) | the actual SMS delivery (and logging, per the sibling module's screen notice). Source not staged: behaviour is Unable to determine from source code |

The module performs no update to any master file: it is a select-and-send
module. The staged screen program is read-only with respect to all master
files; the work files used by the send step are created and destroyed by the
controller for each session.

## 2. How to Access This Module

This module is offered as menu option "SMS To Remind Licencee Exam Sched"
(S No 690) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SST959'); a user who fails the check never sees the
screen. All subsequent work -- work file setup, message build, send -- runs
in the same interactive job: no batch job is submitted and no job-queue
announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 690) | (option number not confirmed from source) | SST959CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST959-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the SMS To Remind Licencee Exam Sched Selection Screen | P0 | BR-001, BR-002, BR-003, BR-004 |
| US-002 | Choose the Exam Period and Optional Filters | P0 | BR-005, BR-006, BR-007, BR-008 |
| US-003 | See the Matching Exam Schedules | P0 | BR-009 |
| US-004 | View an Exam Schedule in Detail | P1 | BR-010 |
| US-005 | Select the Exam Batch and Accept, or Cancel | P0 | BR-010, BR-011, BR-012 |
| US-006 | Have the SMS Reminder Built and Sent Automatically | P0 | BR-013, BR-014, BR-015, BR-016 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SST959'. If the check does not return OK, the controller ends
immediately: no screen, no send, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name --
no cross-naming quirk.

Source: SST959CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SST959'; IF &CANCOD *NE 'OK' THEN GOTO ENDALL.

### BR-002: All work runs in the user's interactive job (no batch job)

Unlike listing modules that submit batch jobs, this controller never
submits a job: the selection screen, the work file setup, the message build
(SST960) and the send (SST895) all run in the user's own job. There is no
SBMJOB and no MSGJOBQ call anywhere in the staged controller.

Source: SST959CL.CLP -- no SBMJOB/MSGJOBQ statements; sequential CALL
PGM(SST959), then MBRGET/ADDMBR/ADDLFMBR and three OVRDBF overrides, then
CALL PGM(SST960), then CALL PGM(SST895).

### BR-003: The screen program resolves the user's internal user number (result unused)

At start, the screen program reads the menu control file (control record
chained; a miss does not stop the run -- the result indicator is never
tested) and looks up the signed-in user in the menu profile file. If the
user profile is not in the menu profile file, the internal user number field
is set from the menu profile user-number field; if it is found, the field is
set to zero. Either way, the field is never used anywhere else in the staged
program -- it is a dead assignment (apparently a leftover of a
user-preference feature), and the branch directions are reported exactly as
coded.

Source: SST959.RPG -- OPEN/CHAIN/CLOSE MENUCTL (miss indicator 99 never
tested); USERID CHAIN MENUPRF; on miss the profile user-number field is
copied into the internal number field, on hit zero is stored; the field is
not referenced again.

### BR-004: The exam period is defaulted to the current year/month and drives a fixed selection window

The exam period (six digits, YYYYMM) is defaulted to the current system
year/month at start. The selection window is derived from the period: from
the first day of that month to the first day plus 30 days. Whenever the
(possibly user-edited) period is valid, the window is recomputed from it;
when the period is invalid, the previous window values remain in place.

Source: SST959.RPG -- system date with century (DATE10) converted DMY to
YMD (DAT507); period default = system year/month (system date DIV 100);
window start = period x 100 + 1; window end = start + 30; the window is
recomputed in the period-valid branch on every pass.

### BR-005: The exam period is mandatory, must form a real month, and must be within the allowed year range

On every screen pass: a blank period is rejected with "Exam Period must not
be blank." A period that does not form a real calendar month (the
first-of-month date is built from it and checked by the shared calendar
validity program SGM525) is rejected with "Exam Period not valid, please
check." A period whose year is outside the configured allowed range (shared
year-range utility DAT506, which writes its own message text, "Year MUST be
within ... and ...", onto the error line) is rejected the same way with the
utility's own text shown instead of a program message. On any failure the
period field is locked and the screen re-displays.

Source: SST959.RPG -- zero test (message 1, lock indicator 21);
first-of-month construction (day 01), SGM525 validity (message 2, lock
indicator 21); DAT506 year range with the utility writing its message to
the error field (lock indicator 21).

### BR-006: Cmd 02 searches the exam code through the exam selection program

Cmd 02 (Search Exam, F2) calls the exam code selection program SXM505,
which returns the exam number into the screen field; the screen then blanks
the exam name and chains the exam master lookup file (SGMEXML1) by the
returned number. When the lookup finds the code, the program pre-fills the
exam name and the base number from the master record; when the lookup does
not find it, nothing is copied and the entered code is simply left on the
screen -- the code re-validation on the next screen pass (BR-007) then
rejects it. SXM505 is not staged: the selection screen it presents is
Unable to determine from source code.

Source: SST959.RPG -- key KB block: CALL 'SXM505' PARM WXMSNM; MOVEL blanks
to the name field; CHAIN SGMEXML1; the found (N95) branch copies the name
and base number from the master record.

### BR-007: An entered exam code must exist in the exam master

If an exam code is present, it is chained to the exam master lookup file on
every screen pass. A miss is rejected with "Exam Code does not exist,
please check." and the code field is locked. A hit fills the exam name and
the base number displayed on the screen; the base number is later passed to
the detail program. When no code is entered, the exam filter is simply not
applied to the list.

Source: SST959.RPG -- blank check, CHAIN SGMEXML1, miss branch message 3 +
lock indicator 22; hit branch copies the exam number, name and base number
into the screen fields.

### BR-008: An entered exam centre must exist in the school master

The exam centre (school number) is optional. When it is entered (non-zero),
it is chained to the school master on every screen pass; a miss is rejected
with "Exam centre not valid, please check." and the centre field is locked;
a hit fills the centre name displayed beside the field. When no centre is
entered, the centre filter is not applied to the list.

Source: SST959.RPG -- zero test, CHAIN SFCSTR, miss branch message 8 + lock
indicator 23; hit branch copies the school name.

### BR-009: The subfile of matching exam schedules is rebuilt whenever any input field changes

Whenever any input field is changed (the display file's change indicator),
the list is reloaded: the schedule file is positioned at the window start
date and scanned sequentially. A schedule row is listed only when all of
the following hold: its school exists in the school master; its schedule
status is 'S'; its date is on or before the window end (period first day +
30 days); and, when an exam code has been entered, the row's exam matches
the entered code; and, when an exam centre has been entered, the row's
school matches the entered centre. Each listed row shows: the exam date
(dd/mm/yyyy), the exam code and name (from the exam master), the centre
name (from the school master), the batch number, the exam start and end
times, and the candidate count -- the number of candidate records in 'S'
status for that batch in the candidate file.

Source: SST959.RPG -- change-indicator block re-enters the reload
subroutine; SETLL on the window start date; per-row school chain, status
test, date test, exam filter and centre filter; row fill including the
candidate count loop (only status 'S' rows counted).

### BR-010: The selection column accepts X (select), I (view detail) or blank

On every screen pass each subfile row's selection column is checked:
anything other than X, I or blank is cleared (the row is updated) and
"Please key in X=SELECT and I=VIEW Detail only." is shown. An 'I' opens the
exam schedule detail program SXM542 for that row, passing the batch, the
reporting time, the from and to dates, the base number, a one-character
option set to '2' (view, selection not allowed) and the exam type; the
selection mark is then cleared. SXM542 is not staged: what the detail view
shows is Unable to determine from source code. An 'X' marks the row for the
SMS reminder (it is counted internally).

Source: SST959.RPG -- per-row chain loop; invalid-mark branch (message 6,
clear, update); 'I' branch (option '2', CALL 'SXM542' with the seven
parameters, clear, update); 'X' counter.

### BR-011: Cmd 07 (Accept) hands back the first X-selected exam batch

On Cmd 07 (Accept, F7), the rows are walked in order and the first row still
marked 'X' determines the outcome: its batch number is returned to the
controller and the status is set to OK. If the user has marked several
rows, only the first selected row is returned (the internal count of X
marks is never used to accept more than one). If no row is marked 'X', the
program exits with the non-OK status and nothing is sent; the defined
message "No Records available for select, please check." is never raised
for this case.

Source: SST959.RPG -- key KG branch: row loop, first SEL = 'X' copies the
batch into the return field, sets status OK and returns; the X counter and
message 7 are defined but never assigned.

### BR-012: Cmd 01 (Return) cancels without sending

Cmd 01 (Return, F1) at any time ends the module with the non-OK status; the
controller then ends the run without creating work members or calling the
send programs.

Source: SST959.RPG -- key KA branch returns with the initial (non-OK)
status; SST959CL.CLP -- IF &CANCO2 *NE 'OK' THEN GOTO ENDALL.

### BR-013: Accept makes the controller build a per-session work file and call the message builder

After an OK return, the controller obtains a free member name (MBRGET),
adds it to the SMS batch list file (WRKLBL), adds it as the logical member
(WRKLBLL1) and to the message text file (WRKFIL), overrides all three files
to that member (shared), and calls the message-building program SST960 with
the selected batch. SST960 returns the message header fields (message
source, 6 chars; message type, 3 chars; reference source, 1 char; school
number, 3 digits; two message text fields, 256 and 203 chars) and a status.
If the status is not OK, the send step is skipped and the controller goes
straight to cleanup. What SST960 assembles -- the per-candidate rows, the
per-recipient message text, the recipient (mobile number) resolution, and
the hardcoded message template number 29 noted in the screen program's
header -- is Unable to determine from source code (SST960 not staged).

Source: SST959CL.CLP -- MBRGET/ADDMBR('WRKLBL')/ADDLFMBR('WRKLBLL1'
'WRKLBL')/ADDMBR('WRKFIL')/three OVRDBF (SHARE(*YES)); CALL PGM(SST960)
PARM(&BATCH &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3); IF
*NE 'OK' GOTO END. SST959.RPG header note: "Hard code message template
number 29".

### BR-014: The shared SMS sender is called only when the build succeeded

When SST960 returned OK, the controller calls the shared SMS sender SST895
with the returned message header (message source, type, school, reference
source, and the two text fields) against the overridden work files. SST895
is the same shared sender used by the sibling module S616 (To Inform GIRO
Deduction Fail), where the screen notice confirms that all sent SMS are
logged. The send and logging behaviour itself is Unable to determine from
source code (SST895 not staged); the controller does not check SST895's
result.

Source: SST959CL.CLP -- CALL PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH
&REFSRC &MSGTX1 &MSGTX2); no result check afterwards.

### BR-015: The controller always cleans up on every path after the work file was created

After the send step (or when the build failed), the controller removes all
file overrides and zaps the three work members, so the session leaves no
residue. The two early-exit paths (failed access check, or the screen
returning non-OK) occur before any member is created, so nothing needs
cleaning there.

Source: SST959CL.CLP -- END label: DLTOVR FILE(*ALL); ZAPMBR ('WRKLBLL1',
'WRKLBL', 'WRKFIL'); the early paths jump to ENDALL (ENDPGM) before the
member-creation block.

### BR-016: The SMS content and template are defined outside the staged members

The staged members contain no SMS text: the message template (the screen
program's header states template number 29 is hardcoded), the per-candidate
message assembly, the recipient (mobile number) resolution and the delivery
mechanism all live in SST960 and SST895, which are not staged: Unable to
determine from source code. The staged evidence for the send intent is the
screen legend "'X' - Sel rec to send SMS", the module name, and the
controller's SST960/SST895 call chain.

Source: SST959FM.DSPF legend lines; SST959CL.CLP call chain; SST960/SST895
not found in staging.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "SMS To Remind Licencee Exam Sched" from the menu; the
   controller SST959CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SST959'). If the check does not return OK, the run ends
   silently.
3. The selection screen program chains the menu control record, looks up
   the user profile, takes the system date, defaults the exam period to the
   current year/month, and loads the subfile of matching exam schedules for
   the period window.
4. The user confirms or edits the exam period, optionally searches an exam
   code (Cmd 02, via SXM505) and optionally enters an exam centre. Any
   field change rebuilds the subfile; every pass validates the period, the
   code and the centre, showing errors and locking the failing field.
5. The user marks row(s) with 'X' (select for SMS) and may mark a row 'I'
   to open its detail view (SXM542).
6. Cmd 07 (Accept) with at least one X mark returns the first X-selected
   exam batch to the controller with status OK. Cmd 01 (Return), or Cmd 07
   with no X mark, ends the screen with a non-OK status and nothing is
   sent.
7. On OK, the controller creates and overrides the per-session work
   members (WRKLBL/WRKLBLL1/WRKFIL) and calls SST960 with the selected
   batch; SST960 builds the SMS batch and returns the message header and a
   status.
8. If SST960 returned OK, the controller calls the shared SMS sender
   SST895 (behaviour: Unable to determine from source code). If SST960 did
   not return OK, the send step is skipped.
9. The controller removes all overrides and zaps the three work members,
   then ends.

```mermaid
flowchart TD
    A["Menu S690: SMS To Remind Licencee Exam Sched"] --> B["Controller SST959CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SST959"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no send"]
    D -- "yes" --> F["Screen SST959: period defaulted to current YYYYMM, subfile loaded for the period window"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: non-OK status, nothing sent"]
    G -- "no" --> I["Validate period, exam code, exam centre; rebuild subfile on any field change"]
    I -- "validation fails" --> J["Error message shown, affected field locked, re-display"]
    J --> F
    I -- "pass" --> K{"Cmd 07 Accept with an X-selected row"}
    K -- "no X selected" --> H
    K -- "yes" --> L["First X batch returned to controller with status OK"]
    L --> M["Create and override per-session work members WRKLBL, WRKLBLL1, WRKFIL"]
    M --> N["CALL SST960 with the selected batch: build SMS batch and message header"]
    N --> O{"SST960 status OK"}
    O -- "no" --> P["Skip send, go to cleanup"]
    O -- "yes" --> Q["CALL SST895 shared SMS sender with the message header: behaviour Unable to determine from source code"]
    Q --> P
    P --> R["Cleanup: remove overrides, zap work members, end"]
```

## 6. Validation Rules

All validations run in the screen program on every screen pass; a failure
loads the message onto the screen error line, locks the affected field, and
re-displays the screen. Accept (Cmd 07) takes effect only after a pass in
which every check succeeds and an X mark is present.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Exam period must be entered | Period blank | "Exam Period must not be blank."; period locked |
| V2 | Period forms a real calendar month | First-of-month date checked by SGM525 | "Exam Period not valid, please check."; period locked |
| V3 | Period year within allowed range | DAT506 on the derived date | Utility's own message ("Year MUST be within ... and ..."); period locked |
| V4 | Exam code exists (when entered) | Code not in exam master SGMEXML1 | "Exam Code does not exist, please check."; code locked |
| V5 | Exam centre exists (when entered) | School not in school master SFCSTR | "Exam centre not valid, please check."; centre locked |
| V6 | Selection column valid | Mark other than X, I or blank | "Please key in X=SELECT and I=VIEW Detail only."; mark cleared |

Note: the checks run in the order listed (V1-V3 on the period, V4 on the
code, V5 on the centre) on every keypress after the screen display -- not
only for Cmd 07 -- then the subfile row checks (V6 and the I/X handling),
and only then the Cmd 07 test itself.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Exam schedule (SXMSDHL3) | One row per scheduled exam session: school, date, status, exam, batch, start/end times | subfile source and filter set (BR-009); file definition not staged |
| Exam candidate (SXMSDD) | Candidate rows per exam batch with a status | per-row candidate count, status 'S' only (BR-009); file definition not staged |
| Exam master (SGMEXM, lookup via SGMEXML1) | Exam code, name, base number, reporting time, exam type | Cmd 02 lookup (BR-006), code validation (BR-007), row fill, detail parameters (BR-010); file definitions not staged |
| School master (SFCSTR) | School/centre number and name | centre validation (BR-008), row fill (BR-009); file definition not staged |
| SMS batch list (WRKLBL, logical WRKLBLL1) | Per-candidate SMS batch rows built by SST960 on accept | work file for the send step (BR-013/BR-014); content not staged |
| SMS batch text (WRKFIL) | Per-recipient message text built by SST960 on accept | work file for the send step; content not staged |
| Menu control (MENUCTL) | Control record read once at start | screen control line; not a gate (BR-003) |
| Menu profile (MENUPRF) | Signed-in user profile to internal user number | dead assignment (BR-003) |

## 8. External Interfaces

### Programs Called by This Module

Controller (SST959CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SST959') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SST959 | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MBRGET | Free work member name for the session | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDMBR | Add the work member to WRKLBL and to WRKFIL | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDLFMBR | Add the logical member WRKLBLL1 | Not found |
| SST960 | SMS message builder for the selected exam batch | Not found |
| SST895 | Shared SMS sender | Not found |
| ZAPMBR | Zap the three work members on cleanup | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |

Screen program (SST959):

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD at start; YMD to DMY for the period check and the row dates) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM505 | Exam code selection (Cmd 02) | Not found |
| SGM525 | Calendar date validity check (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |
| DAT506 | Date year-range validation (supplies its own message) | Available (staged with real content in _SUBPROGRAMS) |
| SXM542 | Exam schedule detail view ('I' mark) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST959FM | SST959 | The selection screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SXMSDHL3 | SST959 | Exam schedule rows (subfile source) | Not found (file definition not staged) |
| SXMSDD | SST959 | Candidate rows per batch (candidate count) | Not found (file definition not staged) |
| SGMEXML1 | SST959 | Exam master lookup by exam number | Not found (file definition not staged) |
| SGMEXM | SST959 | Exam master record (detail parameters) | Not found (file definition not staged) |
| SFCSTR | SST959 | School/centre master | Not found (file definition not staged) |
| MENUCTL | SST959 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| MENUPRF | SST959 | User profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| WRKLBL / WRKLBLL1 / WRKFIL | SST959CL (overrides); SST960, SST895 (use) | Per-session SMS work files | Not found (file definitions not staged; used by many staged SMS modules) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SST959' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter any exam centre | The school must exist in the school master | No per-school authorization check exists in the staged code; any existing centre can be entered, listed and selected |
| The send step itself | No password, ticket, or re-check in the staged source | The build (SST960) and send (SST895) programs are not staged: their internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SST959' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs
  in the user's interactive job.
- The menu control chain on the screen is not a gate (its miss indicator is
  never tested).
- The error text "You are not authorised to access this exam centre
  records." is defined in the program's message table but is never raised in
  the staged members; such a check would live in an unstaged program, if at
  all: Unable to determine from source code.
- Access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Exam Period must not be blank. | Period left blank |
| 2 | Exam Period not valid, please check. | The period does not form a real calendar month (SGM525 failure) |
| 3 | Exam Code does not exist, please check. | Entered code not in the exam master |
| 4 | Reporting Time must not be blank. | Defined, never raised in the staged members (reporting time belongs to the exam master / detail program) |
| 5 | Reporting Time must not be >= 60 minutes. | Defined, never raised in the staged members |
| 6 | Please key in X=SELECT and I=VIEW Detail only. | Invalid selection mark on a subfile row |
| 7 | No Records available for select, please check. | Defined, never raised: an accept with no X mark simply exits with the non-OK status |
| 8 | Exam centre not valid, please check. | Entered centre not in the school master |
| 9 | You are not authorised to access this exam centre records. | Defined, never raised in the staged members |

In addition, the shared year-range utility (DAT506) supplies its own message
text (pattern "Year MUST be within ... and ..." with the configured
from/to years inserted) for year-range failures; that text is displayed on
the screen error line.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| SMS send half not staged | SST960 (message build, template 29, per-candidate assembly, recipient resolution) and SST895 (delivery and logging) are not staged; every aspect of the send step is Unable to determine from source code | BR-013, BR-014, BR-016; US-006 |
| Detail/search programs not staged | SXM505 (exam code search) and SXM542 (schedule detail) are not staged; their screens and checks cannot be documented | BR-006, BR-010; US-002, US-004 |
| Master file definitions not staged | SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM and SFCSTR layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-006 to BR-009 |
| Only the first X mark is honoured | Several rows can be marked X, but the first one in row order is the only batch returned; the X count is computed but never used, and the "No Records available for select" message is never shown | BR-011; US-005 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | BR-005 to BR-008 |
| No page navigation on the subfile | The subfile holds 12 rows (11 displayed) and the reload walks the whole qualifying set, but no paging command is defined and the subfile record number is reset to the first row on each reload; rows beyond the first page are not reachable on screen | BR-009; US-003 |
| User profile result dead | The MENUPRF lookup result is assigned (miss: from the profile field; hit: zero) and never used; the MENUCTL chain is not a gate | BR-003 |
| Send result not checked | The controller does not check SST895's result; a failed send is invisible to this module as coded | BR-014; US-006 |
| No error handling around work file setup | No check after MBRGET/ADDMBR/ADDLFMBR/OVRDBF; a failed setup surfaces as a system message outside this module's control | BR-013; US-006 |
| Exam-period first-of-month construction overlaps | As staged, the date-build subfields overlap (TEMMM spans columns 1-60, TEMDD spans columns 7-80 of the 80-digit date field), so writing day 01 into TEMDD overwrites the year-month digits previously written into TEMMM; under literal column semantics the derived date would be 00000001 (invalid) and the validity check (message 2) would fail for every period. The identical idiom exists in the working sibling module SFC809 (680), so the staged layout is most likely a staging artifact and the live system treats the date as the first of the entered month. Actual runtime behaviour: Unable to determine from source code | BR-004, BR-005; US-002 |
| Staged RPG sequence-area markers corrupted | Columns 1-5 change markers are invalid bytes in the staged copy (shown as '~' in the Complete Functional Specification Appendix B); the logic was verified from column 7 onward (357 lines, 91 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SST960 and SST895** (or confirm SST895's behaviour
   from the sibling SMS modules) so the SMS pipeline -- template 29,
   per-candidate message assembly, recipient resolution, delivery and
   logging -- is documented before any replacement is scoped.
2. **Honour or restrict multi-selection**: either send all X-marked batches
   or force a single selection, and raise the existing "No Records available
   for select, please check." message when accept is pressed with no X.
3. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
4. **Remove the dead code**: the unused user-profile assignment, the
   untested menu-control chain, and the four never-raised messages (or
   implement the checks they describe, e.g. the centre authorization of
   message 9).
5. **Add paging** (or limit the reload to one page) so more than 11
   qualifying schedules can be selected.
6. **Check the result of the send program** and surface a send failure to
   the user.
7. **Replace the shared date utilities** (DATE10, DAT507, SGM525, DAT506)
   and the overlapping-subfield date construction with native IBM i date
   handling.

---

## 9. User Stories

# SMS To Remind Licencee Exam Sched

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the SMS To
Remind Licencee Exam Sched module (SST959CL/SST959) from the perspective of
the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | SMS To Remind Licencee Exam Sched (S690) |
| Primary Program | SST959 |
| Controller | SST959CL |
| Display file | SST959FM |
| Batch job program | none -- no job is submitted; all work (screen, SMS build, SMS send) runs in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- exam (SMS reminder of the licencee exam schedule to candidates) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST959CL.CLP, SST959.RPG, SST959FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Exam period, exam code, exam centre; the list of matching exam schedules |
| Epic 3: Exam Schedule Detail | US-004 | The 'I' mark opens the exam schedule detail view |
| Epic 4: Selecting and Accepting | US-005 | Mark the batch with X and accept, or cancel |
| Epic 5: SMS Build and Send | US-006 | Controller builds the SMS batch and hands it to the shared SMS sender |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"SMS To Remind Licencee Exam Sched" (S No 690; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SST959').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST959CL |

---

## Epic 1: Access

---

### US-001 | Open the SMS To Remind Licencee Exam Sched Selection Screen

**As a** school administration user,
**I want to** open the "SMS To Remind Licencee Exam Schedule" selection
screen,
**so that** I can arrange an SMS reminder of the licencee exam schedule for
a chosen exam period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SST959'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SST959', the title "SMS To Remind Licencee Exam Schedule", the current
  date, the "Exam Period.......:" label with "( YYYYMM )" beside the period
  field, the "Exam Code.........:" and "Exam Centre.......:" labels, and the
  legends 'Cmd 01 = Return', 'I - View Details', 'Cmd 07 = Accept',
  'Cmd 02 = Search Exam' and 'X - Sel rec to send SMS'.
- Given the screen opens, then the exam period is already filled with the
  current year and month (YYYYMM) and the subfile below already lists the
  exam schedules whose date falls in the period's selection window (from the
  first day of that month to the first day plus 30 days).
- Given the clock time is shown, note a source defect: the "Time:" area is
  never filled by the program and always displays blank (see Known Gaps).
- Given I am on the screen, then nothing is built or sent until I press Cmd
  07 (Accept) with at least one row marked X.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (user profile lookup, result unused), BR-004 (period
default and window) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** SMS To Remind Licencee Exam Schedule -- selection screen
(record SCRN1, 24 rows by 80 columns, with the SCRN2 subfile and the SCRN3
legend overlay). (green-screen title: 'SMS To Remind Licencee Exam Schedule')

Row 1 shows the program reference 'SST959' at column 3, a control line at
column 20, "Date:" at column 65 and the current date with century at column
71 (dd/mm/yyyy). Row 2 shows the reverse-video title at column 20, "Time:"
at column 65 and a time area at column 71 (never filled, see Known Gaps).
Rows 4-6 carry the three input fields (Exam Period, Exam Code, Exam Centre).
The red error line is at row 21; a second control line sits at row 22.
Command legends: 'Cmd 01 = Return' at row 23 column 2, 'I - View Details' at
row 23 column 31 (pink), 'Cmd 07 = Accept' at row 23 column 64,
'Cmd 02 = Search Exam' at row 24 column 2 and 'X - Sel rec to send SMS' at
row 24 column 31 (pink).

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Exam Period and Optional Filters

**As a** school administration user,
**I want to** set the exam period and optionally an exam code and an exam
centre,
**so that** the reminder targets exactly the exam schedule I mean.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open, then the exam period (six digits, YYYYMM) is
  mandatory: leaving it blank and pressing any key shows "Exam Period must
  not be blank." and the period field is locked.
- Given I enter a period that does not form a real calendar month, then
  "Exam Period not valid, please check." is shown and the period field is
  locked (the check builds the first day of that month and validates it
  with the shared calendar program).
- Given I enter a period whose year is outside the configured allowed range,
  then the year-range utility's own message ("Year MUST be within ... and
  ...") is shown and the period field is locked.
- Given I press Cmd 02 (Search Exam), then the exam code selection program
  (SXM505) opens; the code it returns is looked up in the exam master and,
  when found, the exam name and its base number are pre-filled beside the
  code field. (What SXM505 itself presents is Unable to determine from
  source code -- not staged.)
- Given I enter an exam code that is not in the exam master, then "Exam Code
  does not exist, please check." is shown and the code field is locked.
- Given I enter an exam centre (school number) that is not in the school
  master, then "Exam centre not valid, please check." is shown and the
  centre field is locked; a valid centre shows its name beside the field.
- Given any input field changes, then the list of exam schedules is
  reloaded for the new criteria (see US-003).

**Business Rules Covered:** BR-005 (period validation), BR-006 (Cmd 02
exam code search), BR-007 (code must exist), BR-008 (centre must exist) --
Business Rules Wiki section 4

#### User Interface

**Fields:** 'Exam Period.......:' with the 6-digit period at row 4 column 24
(locked in reverse video under the period error indicator) and "( YYYYMM )"
at column 33; 'Exam Code.........:' with the 8-character code at row 5 column
24 (locked under the code error indicator) and the exam name at column 33
(pink); 'Exam Centre.......:' with the 3-digit centre at row 6 column 24
(locked under the centre error indicator) and the centre name at column 33
(blue). Error text appears on the red line at row 21.

---

### US-003 | See the Matching Exam Schedules

**As a** school administration user,
**I want to** see the list of exam schedules matching my criteria,
**so that** I can choose which exam batch to remind.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is displayed (at open or after any field change), then
  the subfile is rebuilt: each exam schedule row within the period window
  (first day of the period month to first day plus 30 days) is listed only
  when its school exists in the school master, its schedule status is 'S',
  and -- when an exam code was entered -- its exam matches the code; and --
  when a centre was entered -- its school matches the centre.
- Given a row is listed, then it shows: the exam date (dd/mm/yyyy), the exam
  code and name (from the exam master), the centre name (from the school
  master), the batch number, the exam start and end times, and the number of
  candidates in "S" status for that batch.
- Given there are no matching schedules, then the subfile is empty and the
  screen simply re-displays.
- Given more than 11 schedules match, note a limitation: the subfile shows
  11 rows and no paging command is defined, so rows beyond the first page
  are not reachable on screen (see Known Gaps).

**Business Rules Covered:** BR-009 (subfile rebuild and filter set) --
Business Rules Wiki section 4

#### User Interface

**Subfile:** 11 display rows (12 held) at rows 10-20. Column headers (rows
8-9) label the columns: Sel, Exam Date, Exam Name, Exam Description / Centre,
Exam Batch#, Start Time, End Time, No.Of PP (candidates). Per row: the
selection column at column 3; the exam date (blue) at column 5; the exam
code (yellow) at column 16; the exam name at column 25; the centre name
(pink) at column 47; the batch number (blue) at column 56; the start time
(yellow, hh:mm) at column 65; the end time (red, hh:mm) at column 71; the
candidate count (green) at column 77.

---

## Epic 3: Exam Schedule Detail

---

### US-004 | View an Exam Schedule in Detail

**As a** school administration user,
**I want to** open the detail view of an exam schedule row with the 'I'
mark,
**so that** I can check the schedule details (reporting time, dates) before
deciding whether to remind its candidates.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the detail program
SXM542 is not staged)

#### Acceptance Criteria

- Given I mark a row's selection column with I and confirm, then the exam
  schedule detail program (SXM542) opens for that row, passed the row's
  batch number, the exam's reporting time and from/to dates, the exam base
  number, a one-character option meaning "view only, selection not allowed",
  and the exam type; the row's selection mark is then cleared.
- Given the detail program returns, then the screen is re-displayed with the
  rest of my input unchanged.
- Given the selection column holds anything other than X, I or blank, then
  the mark is cleared and "Please key in X=SELECT and I=VIEW Detail only."
  is shown.
- Note: what the detail view itself shows and checks is Unable to determine
  from source code (SXM542 not staged).

**Business Rules Covered:** BR-010 (selection column: X, I or blank) --
Business Rules Wiki section 4

#### User Interface

The selection column (row 10-20, column 3) is a one-character field that
shows the entered mark in error attribute when invalid (indicator 23). The
'I - View Details' legend is at row 23 column 31 in pink.

---

## Epic 4: Selecting and Accepting

---

### US-005 | Select the Exam Batch and Accept, or Cancel

**As a** school administration user,
**I want to** mark the exam schedule row(s) to remind with X and accept, or
return without sending,
**so that** I control exactly which exam batch receives the SMS reminder.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row with X, then the row is marked for the SMS reminder
  (the screen legend reads 'X - Sel rec to send SMS').
- Given I press Cmd 07 (Accept) with at least one row marked X, then the
  first X-marked row in row order determines the outcome: its batch number
  is passed to the controller and the run proceeds to the SMS build and send
  (see US-006).
- Given I mark several rows with X, note a limitation: only the first
  selected row is returned and acted on; the others are ignored (the
  internal count of X marks is never used; see Known Gaps).
- Given I press Cmd 07 with no row marked X, then the module ends with
  nothing sent; the defined message "No Records available for select, please
  check." is not shown for this case.
- Given I press Cmd 01 (Return) at any time, then the module ends without
  building or sending anything.
- Given all input fields are valid and I press any other key, then the
  screen simply re-displays.

**Business Rules Covered:** BR-010 (X mark), BR-011 (Cmd 07 returns the
first X batch), BR-012 (Cmd 01 cancels) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 23 column 64 and 'Cmd 01 = Return' at
row 23 column 2. The X mark is entered in the row's selection column and
stays displayed (subfile KEEP) until cleared or until the module ends.

---

## Epic 5: SMS Build and Send

---

### US-006 | Have the SMS Reminder Built and Sent Automatically

**As a** school administration user,
**I want the SMS reminder to be built and sent automatically after I
accept,
**so that** the candidates of the chosen exam batch are reminded of the
exam schedule without any further action from me.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the build
program SST960 and the sender SST895 are not staged)

#### Acceptance Criteria

- Given I accept with an X-marked batch, then the controller creates a
  private work member for this session, attaches it to the SMS batch list
  file, its logical file, and the SMS text file, and overrides all three to
  that member (shared access).
- Given the work files are ready, then the controller calls the message
  building program SST960 with the selected batch; SST960 assembles the SMS
  batch and returns the message header (message source, message type,
  reference source, school number, two message text fields) and a status.
  (What SST960 assembles -- per-candidate rows, per-recipient text, mobile
  number resolution, the hardcoded message template number 29 -- is Unable
  to determine from source code.)
- Given SST960 returned OK, then the controller calls the shared SMS sender
  SST895 (the same shared sender used by the sibling module S616 "To Inform
  GIRO Deduction Fail") with the returned message header. The actual
  delivery and its logging are Unable to determine from source code
  (SST895 not staged); the controller does not check the sender's result.
- Given SST960 did not return OK, then the send step is skipped and the
  controller goes straight to cleanup.
- Given the run has reached the cleanup point, then the controller always
  removes all file overrides and zaps the three work members, so the
  session leaves no residue.
- Given the access check or the screen returned non-OK earlier, then no work
  member is created and nothing needs cleaning up.

**Business Rules Covered:** BR-013 (work file + message build), BR-014
(shared sender on OK only), BR-015 (cleanup on every path), BR-016 (SMS
content defined outside the staged members) -- Business Rules Wiki section 4

#### User Interface

No further screen: the build and send happen in the background of the
user's interactive job after the screen is accepted. The user sees no
confirmation of a successful send in the staged source (see Known Gaps).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| SMS send half not staged | SST960 (message build, template 29, per-candidate assembly, recipient resolution) and SST895 (delivery and logging) are not staged; every aspect of the send step is Unable to determine from source code | US-006 |
| Detail/search programs not staged | SXM505 (exam code search) and SXM542 (schedule detail) are not staged; their screens and checks cannot be documented | US-002, US-004 |
| Master file definitions not staged | SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM and SFCSTR layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | US-003 |
| Only the first X mark is honoured | Several rows can be marked X, but the first one in row order is the only batch returned; the X count is computed but never used, and the "No Records available for select" message is never shown | US-005 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | US-002 |
| No page navigation on the subfile | The subfile holds 12 rows (11 displayed) and the reload walks the whole qualifying set, but no paging command is defined; rows beyond the first page are not reachable on screen | US-003 |
| Exam-period first-of-month construction overlaps | As staged, the date-build subfields overlap so that writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The same idiom exists in the working sibling module SFC809, so this is most likely a staging artifact; runtime behaviour is Unable to determine from source code | US-002 |
| Send result not checked | The controller does not check SST895's result; a failed send is invisible to the user as coded | US-006 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank | US-001 |

---

## Considerations for Modernisation

1. **Recover or rebuild SST960 and SST895** (or confirm SST895's behaviour
   from the sibling SMS modules) so the SMS pipeline -- template 29,
   per-candidate message assembly, recipient resolution, delivery and
   logging -- is documented before any replacement is scoped.
2. **Honour or restrict multi-selection**: either send all X-marked batches
   or force a single selection, and raise the existing "No Records available
   for select, please check." message when accept is pressed with no X.
3. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
4. **Remove the dead code**: the unused user-profile assignment, the
   untested menu-control chain, and the four never-raised messages (or
   implement the checks they describe, e.g. the centre authorization of
   message 9).
5. **Add paging** (or limit the reload to one page) so more than 11
   qualifying schedules can be selected.
6. **Check the result of the send program** and surface a send failure to
   the user.
7. **Replace the shared date utilities** (DATE10, DAT507, SGM525, DAT506)
   and the overlapping-subfield date construction with native IBM i date
   handling.

---

## 9A. Embedded ERD (Business View)

# SMS To Remind Licencee Exam Sched

## Entity Relationship Diagram (Business View)

> **Module:** SMS To Remind Licencee Exam Sched (SST959CL / SST959)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM, SFCSTR, MENUPRF,
> MENUCTL (all read); WRKLBL, WRKLBLL1, WRKFIL (per-session work files,
> written by the unstaged send step); SST959FM (display file, not an entity)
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
| EXAM_SCHEDULE | SXMSDHL3 | Exam date (SETLL positions on the window start date; full key Unable to determine from source code) | The list of scheduled exam sessions; subfile source and filter set (status 'S', date inside the period window, optional exam and centre match) |
| EXAM_CANDIDATE | SXMSDD | Batch number (SETLL/READE by the row's batch) | Candidate rows per exam batch; only rows in status 'S' are counted for the per-row candidate count |
| EXAM_MASTER | SGMEXM (lookup via SGMEXML1) | Exam number | Exam code, name and base number; Cmd 02 lookup, code validation, row fill, detail parameters |
| SCHOOL_MASTER | SFCSTR | School number (3 digits) | Centre existence check, centre name fill, centre filter |
| SMS_BATCH_LIST | WRKLBL (logical WRKLBLL1) | Unable to determine from source code (definition not staged) | Per-candidate SMS batch rows built by SST960 on accept |
| SMS_BATCH_TEXT | WRKFIL | Unable to determine from source code (definition not staged) | Per-recipient message text built by SST960 on accept |
| REMINDER_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection: the first X-marked batch plus the message header fields returned by SST960 |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| USER | MENUPRF | User profile (job user id) | Signed-in user resolved to an internal user number; result unused (dead assignment) |

Note: this module writes no master data file. The only "records" it creates
are the per-session work members of the three SMS work files, and those are
zapped by the controller at the end of every run. The actual content of
those work files is produced by SST960, which is not staged: Unable to
determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "one exam batch holds candidate rows"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "row exam number references the exam master"
    EXAM_SCHEDULE }o--|| SCHOOL_MASTER : "row school number must exist in the school master"
    EXAM_MASTER ||--o| REMINDER_REQUEST : "entered exam code filters the list"
    SCHOOL_MASTER ||--o| REMINDER_REQUEST : "entered centre filters the list"
    USER ||--o| REMINDER_REQUEST : "one request per accepted run"
    MENU_CONTROL ||--o| REMINDER_REQUEST : "control record read once at start"
    REMINDER_REQUEST ||--o{ SMS_BATCH_LIST : "SST960 builds one batch row per candidate"
    REMINDER_REQUEST ||--|| SMS_BATCH_TEXT : "SST960 builds the message text"
    SMS_BATCH_LIST ||--o{ SMS_BATCH_TEXT : "list rows carry the recipient message"

    EXAM_SCHEDULE {
        numeric SCHOOL_NO "SXSSTR 3 0, must exist in SFCSTR"
        date EXAM_DATE "SXSDTE 8 0, year month day"
        char STATUS "SXSSTS, only S rows are listed"
        numeric EXAM_NO "SXEXMN 6 0, matches the entered code when set"
        numeric BATCH_NO "SXSBCH 8 0, returned to the controller on accept"
        time START_TIME "SXSSTI 4 0"
        time END_TIME "SXSETI 4 0"
    }

    EXAM_CANDIDATE {
        numeric BATCH_NO "SETLL and READE key, matches the row batch"
        char STATUS "SXDSTS, only S rows counted"
    }

    EXAM_MASTER {
        numeric EXAM_NO_PK "chained by the entered code and by the row exam"
        string EXAM_NAME "SXMNAM, shown on screen and on each row"
        numeric BASE_NO "SGBNUM 3 0, passed to the detail program"
    }

    SCHOOL_MASTER {
        numeric SCHOOL_NO_PK "chained by the entered centre and by the row school"
        string CENTRE_NAME "SFLOCD 40A, shown beside the centre field"
        string STATION_NAME "SFLOSN 8A, shown on each row"
    }

    SMS_BATCH_LIST {
        string CONTENT "built by SST960, Unable to determine from source code"
    }

    SMS_BATCH_TEXT {
        string CONTENT "built by SST960, Unable to determine from source code"
    }

    REMINDER_REQUEST {
        numeric BATCH_NO "8 0, first X-marked row"
        string MESSAGE_SOURCE "MSGSRC 6A, returned by SST960"
        string MESSAGE_TYPE "MSGTYP 3A, returned by SST960"
        string REFERENCE_SOURCE "REFSRC 1A, returned by SST960"
        numeric SCHOOL_NO "SCH 3 0, returned by SST960"
        string MESSAGE_TEXT_1 "MSGTX1 256A, returned by SST960"
        string MESSAGE_TEXT_2 "MSGTX2 203A, returned by SST960"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }

    USER {
        string USER_PROFILE_PK "job user id, resolved by CHAIN on MENUPRF"
        numeric INTERNAL_USER_NO "MENUSR 5 0, assigned but never used"
    }
```

## 3. Entity Definitions

### 3.1 EXAM_SCHEDULE (SXMSDHL3)

Physical file SXMSDHL3, input, externally described, keyed. The program
positions with SETLL on the window start date (the first day of the entered
period month), so the exam date is the first key part; the remainder of the
key is Unable to determine from source code (definition not staged).
Referenced fields: SXSSTR (school number, 3 0), SXSSTS (schedule status,
1A), SXSDTE (exam date, 8 0, year-month-day), SXSBCH (batch number, 8 0),
SXEXMN (exam number, 6 0), SXSSTI (start time, 4 0), SXSETI (end time, 4 0).
Role: the sole source of the subfile list; a row is listed only when its
school exists in SFCSTR, its status is 'S', its date is on or before the
window end, and it matches the entered exam code and centre when those are
set.

### 3.2 EXAM_CANDIDATE (SXMSDD)

Physical file SXMSDD, input, externally described, keyed. SETLL and READE by
the batch number; each qualifying schedule row counts its candidates with a
SETLL/READE pass, incrementing the count only for rows whose status field
(SXDSTS) is 'S'. Definition Not found: no other fields are referenced by the
staged program.

### 3.3 EXAM_MASTER (SGMEXM / SGMEXML1)

Two access forms of the exam master: the lookup file SGMEXML1 (input,
externally described, keyed; CHAINed by the entered exam code) and the
record SGMEXM (input, externally described, keyed; CHAINed by each row's
exam number during the subfile load). Referenced fields: SXMNUM (exam
number, 6 0), SXMNAM (exam name), SGBNUM (base number, 3 0). The detail
program call additionally passes fields WRTIME, FRDTE, TODTE and ETYPE that
are not explicitly assigned anywhere in the staged member; they are
presumed to be exam master record fields (last populated by the CHAIN), but
their exact source and timing are Unable to determine from source code.
Definitions Not found.

### 3.4 SCHOOL_MASTER (SFCSTR)

Physical file SFCSTR, input, externally described, keyed by the 3-digit
school number. Referenced fields: SFLOCD (centre name, 40A, shown beside the
centre field), SFLOSN (station/centre name, 8A, shown on each subfile row).
Role: existence check for an entered centre, name fill, and the centre
filter in the subfile load (a row whose school has no SFCSTR record is
skipped). Definition Not found.

### 3.5 SMS_BATCH_LIST (WRKLBL / WRKLBLL1)

Per-session work files: the controller adds a freshly allocated member to
WRKLBL (and as the logical member WRKLBLL1) and overrides both to that
member with shared access. The rows are written by the message builder
SST960, which is not staged: the row layout and content are Unable to
determine from source code. The member is zapped by the controller on every
path after creation.

### 3.6 SMS_BATCH_TEXT (WRKFIL)

Per-session work file: the controller adds a freshly allocated member and
overrides it with shared access. Holds the per-recipient message text built
by SST960 (not staged): layout and content Unable to determine from source
code. Zapped by the controller on every path after creation.

### 3.7 REMINDER_REQUEST (no physical file -- logical parameter set)

The accepted selection handed to the send step: the batch number (8 0, the
first X-marked row) plus, returned by SST960, the message header -- message
source (6A), message type (3A), reference source (1A), school number (3 0),
message text 1 (256A) and message text 2 (203A) -- and the build status (2A).
This parameter set is the whole "record" of the module's output side.

### 3.8 MENU_CONTROL (MENUCTL)

Control file read once at start: OPEN, CHAIN on the literal key 1 (miss
indicator 99 never tested), CLOSE. Same-named fields merge into the display
file's control lines. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.9 USER (MENUPRF)

The signed-in job user is CHAINed to the menu profile file: on a hit the
internal user number (MENUSR, 5 0) is stored, on a miss zero is stored. The
stored value is never referenced again anywhere in the staged program (dead
assignment). Available (CTLSRC); definition staged (MENUPRF.pf in
_SUBPROGRAMS).

## 4. Relationship Descriptions

- EXAM_SCHEDULE to EXAM_CANDIDATE (one-to-many): one exam batch holds many
  candidate rows; the per-row candidate count is a live count of the batch's
  candidate rows in status 'S'.
- EXAM_SCHEDULE to EXAM_MASTER (many-to-one): each schedule row's exam
  number references the exam master; a row is filled with the exam code and
  name via CHAIN on the exam master during the subfile load.
- EXAM_SCHEDULE to SCHOOL_MASTER (many-to-one): each schedule row's school
  number must exist in the school master; rows whose school has no master
  record are skipped entirely.
- EXAM_MASTER to REMINDER_REQUEST (one-to-zero-or-one): when an exam code is
  entered, the list is restricted to rows of that exam; the entered code is
  the request's exam filter.
- SCHOOL_MASTER to REMINDER_REQUEST (one-to-zero-or-one): when a centre is
  entered, the list is restricted to rows of that school; the entered
  centre is the request's school filter.
- USER to REMINDER_REQUEST (one-to-zero-or-many): one request per accepted
  run by the signed-in user.
- MENU_CONTROL to REMINDER_REQUEST (one-to-zero-or-one): the control record
  is read once at start of every run.
- REMINDER_REQUEST to SMS_BATCH_LIST (one-to-many): on accept, SST960 builds
  the per-candidate batch rows into the overridden work member (content
  Unable to determine from source code).
- REMINDER_REQUEST to SMS_BATCH_TEXT (one-to-one): SST960 builds the message
  text into the overridden text member.
- SMS_BATCH_LIST to SMS_BATCH_TEXT (one-to-many): the list rows reference the
  recipient message text (structure Unable to determine from source code).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs and reads; no UPDATE, INSERT or DELETE appears anywhere in the
  staged source.
- The only created data are the three per-session work members, and the
  controller guarantees they are zapped on every path after creation
  (cleanup at the END label before the single ENDPGM pair).
- The selection window (first day of the period month to first day plus 30
  days) is the single positioning key for the subfile load; both the screen
  and the list share it.
- The candidate count is always derived at display time (SETLL/READE per
  batch); it is never stored.
- The send step (SST960/SST895) is the only writer to the work files, and
  both programs are outside the staged source: their entity-level effects
  are documented only as far as the controller's call wiring proves.

## 6. Known Gaps and Migration Notes

- File definitions SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM and SFCSTR are not
  staged: field lists beyond the names referenced by this program, and all
  key structures beyond the observed usage, are Unable to determine from
  source code.
- Work file definitions WRKLBL, WRKLBLL1 and WRKFIL are not staged; their
  row layouts are defined by the unstaged SST960.
- SST960, SST895, SXM505 and SXM542 are not staged: the message build, the
  send, the code search and the detail view cannot be documented.
- The detail parameters WRTIME, FRDTE, TODTE and ETYPE are not assigned in
  the staged member; their presumed origin (exam master record fields, last
  CHAINed) is a reading of the code, not a proven fact.
- Exam-period date construction: as staged, the subfields TEMMM (columns
  1-60) and TEMDD (columns 7-80) of the 80-digit date field overlap, so the
  day-01 write overwrites the year-month digits; the identical idiom in the
  working sibling module SFC809 suggests a staging artifact. Migration to
  native IBM i date handling removes the risk entirely.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched); Business View v2 standard |

---

## 10. Validation Rules

All validations run in the screen program on every screen pass after
EXFMT (they are not gated on the accept key -- O5); a failure loads the
message onto the red error line (row 21), sets the affected field lock
indicator, and re-displays the screen. The field lock indicators (21 Exam
Period, 22 Exam Code, 23 Exam Centre) are cleared before each display pass
(MOVEA '000000' *IN,21 after every EXFMT; the error line is blanked at the
same point).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Exam Period blank (zero) | Zero test | "Exam Period must not be blank." (ERR 1) | Exam Period (21) |
| V2 | Period forms a real calendar month | First-of-month date (day 01) built and checked by SGM525 | "Exam Period not valid, please check." (ERR 2) | Exam Period (21) |
| V3 | Period year within allowed range | DAT506 on the derived first-of-month date | message supplied by DAT506 ("Year MUST be within ... and ..." with the configured years) | Exam Period (21) |
| V4 | Exam Code exists (when entered) | CHAIN SGMEXML1 by the code | "Exam Code does not exist, please check." (ERR 3) | Exam Code (22) |
| V5 | Exam Centre exists (when entered) | CHAIN SFCSTR by the centre | "Exam centre not valid, please check." (ERR 8) | Exam Centre (23) |
| V6 | Selection column valid | Mark other than X, I or blank | "Please key in X=SELECT and I=VIEW Detail only." (ERR 6) | mark cleared (row updated) |

After V6, the accept test runs: if Cmd 07 (KG) was not pressed, the screen
simply re-displays; if it was, the first X-marked batch is returned with
status 'OK'. Cancel (Cmd 01 / KA) is handled before all of the above.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (SDS USERID, 254-263); internal user number INUSR# resolved from MENUPRF (5 0); SGM580 results stay inside the controller |
| Exam schedule | SXMSDHL3 row: school, date, status, exam number, batch, start/end times; the subfile source and filter set |
| Exam candidate | SXMSDD row per batch with a status; only status 'S' rows are counted |
| Exam master | SGMEXML1/SGMEXM row keyed by exam number: exam number, name, base number; source of the Cmd 02 lookup, code validation and row fill |
| School master | SFCSTR row keyed by the 3-digit school number: centre name (SFLOCD) and station name (SFLOSN) |
| Selection window | WEXSTD (first day of the period month) to WEXEND (+30 days); the SETLL key of the subfile load and the date filter |
| Run outcome | WSTS = 'KA' (cancel) or 'OK' (accept) plus WXSBCH (the selected 8-digit batch) |
| SMS request | The selected batch plus the message header returned by SST960: MSGSRC (6A), MSGTYP (3A), REFSRC (1A), SCH (3 0), MSGTX1 (256A), MSGTX2 (203A) and the build status |
| Work members | MBR1 (8A) member name allocated by MBRGET; added to WRKLBL/WRKFIL and as the WRKLBLL1 logical; zapped on cleanup |
| Menu control record | MENUCTL record read at start; same-named fields fill the screen control lines (O4) |

## 12. Database Analysis

The staged source reads eight files and writes none (the work files are
written only by the unstaged send step).

### 12.1 SST959FM (display file)

Workstation display file (F-spec E WORKSTN, file reference SST959FMCF,
KINFDS INFDS with RRN KSFILE SCRN2 for the subfile). Three records: SCRN2
(the subfile), SCRN1 (the control screen) and SCRN3 (the legend overlay). The
file-level PRINT attribute is referenced by no output specification in the
staged program.

### 12.2 SXMSDHL3 (exam schedule file)

Input, externally described, keyed. SETLL by the window start date (WEXSTD),
then a sequential READ; each record's school is CHAINed to SFCSTR, and the
status, date, exam and centre filters are applied. Referenced fields: SXSSTR
(3 0), SXSSTS (1A), SXSDTE (8 0, year-month-day), SXSBCH (8 0), SXEXMN (6 0),
SXSSTI (4 0), SXSETI (4 0). Definition Not found: beyond the referenced
fields the layout and full key are Unable to determine from source code.

### 12.3 SXMSDD (exam candidate file)

Input, externally described, keyed. SETLL and READE by the batch number
(YXSBCH); the per-row candidate count increments only for rows whose status
(SXDSTS) is 'S'. Definition Not found (no other fields referenced).

### 12.4 SGMEXML1 (exam master lookup)

Input, externally described, keyed. CHAINed by the exam code (WXMSNM) at
Cmd 02 time and again at validation time; on a hit SXMNUM (6 0), SXMNAM and
SGBNUM (3 0) are read. Definition Not found.

### 12.5 SGMEXM (exam master record)

Input, externally described, keyed. CHAINed by each subfile row's exam number
(SXEXMN) during the load to fill the row's exam code and name (SXMSNM,
SXMNAM). A KRENAME F-spec (line 18) relates the names SGMEXM and GMEXML1; the
exact physical-file mapping produced by KRENAME is a compile-time attribute
and is not further determinable from the staged source. Definition Not found.

### 12.6 SFCSTR (school master)

Input, externally described, keyed by the 3-digit school number. CHAINed for
the entered-centre validation, for the per-row centre-name fill (SFLOSN) and
as the first filter of the subfile load. Referenced fields: SFLOCD (40A),
SFLOSN (8A). Definition Not found.

### 12.7 MENUPRF (menu/user profile file)

Input, externally described, keyed. CHAIN on the job user profile (USERID,
254-263) returns MENUSR (5 0), the internal user number; the result is a dead
assignment (O2). Available (CTLSRC); definition staged (MENUPRF.pf in
_SUBPROGRAMS).

### 12.8 MENUCTL (menu control file)

Input, externally described (UC), unkeyed; OPEN/CHAIN(key 1, indicator 99
not tested)/CLOSE at start. Same-named CTLCTR / CTLSCR fields fill the screen
control lines (O4). Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS).

### 12.9 Work files WRKLBL / WRKLBLL1 / WRKFIL

Per-session work files used by the send step: the controller allocates a
member (MBRGET), adds it to WRKLBL and WRKFIL (ADDMBR) and as the WRKLBLL1
logical (ADDLFMBR), overrides all three (OVRDBF, SHARE(*YES)) and zaps the
members on cleanup. The row layouts are defined by the unstaged SST960:
Unable to determine from source code.

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

Second-level reads inside called utilities: INVDAT (DATE10), OPTIONX
(DAT506), and the files of the unstaged SXM505/SXM542/SST960/SST895.

## 13. Data Flow

```
Menu
  |
  v
SST959CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SST959', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no send)
  |
  |  CALL SST959 (&BATCH, &CANCO2)
  v
SST959 (screen loop)
  |  reads:  SST959FM (display), MENUPRF (user number), MENUCTL (control
  |          lines), SXMSDHL3 (subfile source), SFCSTR (centre checks +
  |          names), SGMEXML1 (code checks), SGMEXM (row exam fill), SXMSDD
  |          (candidate counts)
  |  writes: (none)
  |  calls:  DATE10, DAT507 (dates), SXM505 (code search), SGM525, DAT506
  |          (period checks), SXM542 (detail)
  |  returns: &CANCO2 = 'KA' (cancel) / 'OK' (accept), &BATCH = first X batch
  |
  v
SST959CL (continued)
  |  &CANCO2 <> 'OK' -> end (no work member, no send)
  |  MBRGET -> &MBR1
  |  ADDMBR (WRKLBL, &MBR1); ADDLFMBR (WRKLBLL1, WRKLBL, &MBR1);
  |  ADDMBR (WRKFIL, &MBR1)
  |  OVRDBF WRKLBL / WRKLBLL1 / WRKFIL -> &MBR1, SHARE(*YES)
  |  CALL SST960 (&BATCH, &MSGSRC, &MSGTYP, &REFSRC, &SCH, &MSGTX1, &MSGTX2,
  |               &CANCO3)
  |  &CANCO3 <> 'OK' -> cleanup (send skipped)
  |  CALL SST895 (&MSGSRC, &MSGTYP, &SCH, &REFSRC, &MSGTX1, &MSGTX2)
  |  END: DLTOVR FILE(*ALL); ZAPMBR x3
  |  end
  v
SST960 / SST895 (in-job, not staged)
      -> SMS batch build and send:
         Unable to determine from source code
```

## 14. User Interface Analysis

Screen SST959FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT(CS), MSGLOC(24), PRINT
attribute unused). Key mapping: *INKA = F1 = "Cmd 01 = Return", *INKB = F2 =
"Cmd 02 = Search Exam", *INGK = F7 = "Cmd 07 = Accept". Green-screen title:
'SMS To Remind Licencee Exam Schedule'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SST959' (col 3, white); CTLCTR control line (reverse video, col 20); 'Date:' (col 65); SCDATE 8Y0 dd/mm/yyyy (col 71, yellow high intensity) |
| 2 | title reverse video (col 20); 'Time:' (col 65); TIME named space (col 71, yellow high intensity) -- never written by the program (O3) |
| 4 | 'Exam Period.......:' (col 4); WEXMYM 6Y0 (col 24, EDTCDE(Z), reverse video + cursor under indicator 21); '( YYYYMM )' (col 33) |
| 5 | 'Exam Code.........:' (col 4); WXMSNM 8A (col 24, high intensity, cyan under indicator 21, reverse video + cursor under indicator 22); WXMNAM 40A exam name (col 33, pink) |
| 6 | 'Exam Centre.......:' (col 4); WXSSTR 3Y0 (col 24, EDTCDE(Z), reverse video + cursor under indicator 23); WFLOCD 40A centre name (col 33, blue) |
| 8-9 | Subfile column headers (Sel, Exam Date, Exam Name, Exam Centre, Exam Batch#, Start Time, End Time, No.Of candidates) |
| 10-20 | SCRN2 subfile rows: SEL (col 3), VXSDTE date (col 5, blue), YXMSNM exam code (col 16, yellow), YXMNAM exam name (col 25), YXSSTN centre name (col 47, pink), YXSBCH batch (col 56, blue), YXSSTI start time (col 65, yellow, hh:mm), YXSETI end time (col 71, red, hh:mm), CAND# (col 77, green) |
| 21 | ERROR 60A message line (col 11, red) |
| 22 | CTLSCR control line (col 2) |
| 23 | 'Cmd 01 = Return' (col 2); 'I - View Details' (col 31, pink); 'Cmd 07 = Accept' (col 64) |
| 24 | 'Cmd 02 = Search Exam' (col 2); 'X - Sel rec to send SMS' (col 31, pink) |

Behaviour notes: the SEL field is B (both in and out) with CHECK(ER), so an
invalid mark shows in the error attribute; KEEP is set on both the subfile
and the control screen, so marked rows stay displayed across passes. Error
indicators are cleared after every EXFMT, so a corrected re-entry shows no
stale locks. The subfile shows 11 rows (12 held) with no paging command (O11).

## 15. Reports

This module produces no report of its own: the display file's PRINT
attribute is unused, and the program contains no printer file and no output
specifications other than the message table block (section 17). The output of
the module is the SMS batch itself, built by SST960 into the per-session work
files and sent by SST895. Its content, per-recipient assembly, mobile-number
resolution, template 29, delivery mechanism and logging are all Unable to
determine from source code (SST960 and SST895 not staged). The only
report-related evidence in the staged source is the screen legend
"'X' - Sel rec to send SMS", the module name, the header note "Hard code
message template number 29", and the controller's SST960/SST895 call chain.

## 16. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST959CL | Access check (user group 'SCH', minimum level 1, program 'SST959') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SST959 | SST959CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MBRGET | SST959CL | Free work member name for the session | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDMBR | SST959CL | Add the work member to WRKLBL and to WRKFIL | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDLFMBR | SST959CL | Add the logical member WRKLBLL1 | Not found |
| SST960 | SST959CL | SMS message builder for the selected exam batch | Not found |
| SST895 | SST959CL | Shared SMS sender (also used by module S616) | Not found |
| ZAPMBR | SST959CL | Zap the three work members on cleanup | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| DATE10 | SST959 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | SST959 (x3) | Date format conversion (DMY to YMD at start; YMD to DMY for the period check and the row dates) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM505 | SST959 | Exam code selection (Cmd 02) | Not found |
| SGM525 | SST959 | Calendar date validity check (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |
| DAT506 | SST959 | Date year-range validation (supplies its own message) | Available (staged with real content in _SUBPROGRAMS) |
| SXM542 | SST959 | Exam schedule detail view ('I' mark) | Not found |

Second-level calls made by the staged utilities: DATE10 reads INVDAT; DAT506
reads OPTIONX; SGM525 has no file reads of note.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST959FM | SST959 | The selection screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SXMSDHL3 | SST959 | Exam schedule rows (subfile source) | Not found (file definition not staged) |
| SXMSDD | SST959 | Candidate rows per batch (candidate count) | Not found (file definition not staged) |
| SGMEXML1 | SST959 | Exam master lookup by exam number | Not found (file definition not staged) |
| SGMEXM | SST959 | Exam master record (row exam fill) | Not found (file definition not staged) |
| SFCSTR | SST959 | School/centre master | Not found (file definition not staged) |
| MENUPRF | SST959 | User profile to internal user number | Available (CTLSRC); definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SST959 | Control record read once at start | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| WRKLBL / WRKLBLL1 / WRKFIL | SST959CL (overrides); SST960, SST895 (use) | Per-session SMS work files | Not found (file definitions not staged) |

## 17. Error Handling

- Message presentation: all validation failures MOVEL the message from the
  ERR E-table (block at RPG lines 344-357; the 'O* T A B L E S' and '**'
  lines are the structural markers of the table section, not commented-out
  code) into the 60-char ERROR field shown red on row 21, then SETON the
  field lock indicator(s) and GOTO START. The message table holds 15 element
  slots but defines texts 1-9 only.
- Message inventory (verbatim, item number in parentheses): 1 "Exam Period
  must not be blank."; 2 "Exam Period not valid, please check."; 3 "Exam Code
  does not exist, please check."; 4 "Reporting Time must not be blank." (dead
  text); 5 "Reporting Time must not be >= 60 minutes." (dead text); 6
  "Please key in X=SELECT and I=VIEW Detail only."; 7 "No Records available
  for select, please check." (dead text); 8 "Exam centre not valid, please
  check."; 9 "You are not authorised to access this exam centre records."
  (dead text).
- Utility-supplied text: DAT506 places its own message ("Year MUST be within
  ... and ..." with the configured years) directly into the ERROR field;
  SGM580's rejection presentation is its own (not staged here).
- Unchecked conditions: the MENUCTL chain sets indicator 99 without testing
  it; the MENUPRF chain result (INUSR#) is assigned but never used; there is
  no file-status or program-status handling anywhere in the RPG.
- Controller: no MONMSG and no return-code checks around MBRGET/ADDMBR/
  ADDLFMBR/OVRDBF/SST960/SST895; a failed work-member setup surfaces as a
  system message outside this module's control, and a failed send is
  invisible to the user (O8).
- Recovery: the cleanup at the END label (DLTOVR FILE(*ALL) + three ZAPMBR
  calls) runs on every path after the work members are created; the two
  early-exit paths (failed access check, screen non-OK) precede member
  creation and need no cleanup.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SST959' -- its own name, so there is no cross-naming quirk like the
SWS556/SGM664 pattern seen in some sibling modules. Failure = silent end. The
signed-in user id is retrieved with RTVUSRPRF immediately before the check.
No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs in the
user's interactive job.

Layer 2 (data scope): the staged source contains no per-school
authorization: any existing centre can be entered, listed and selected, and
the menu-control chain on the screen is not a gate (its miss indicator is
never tested). The error text "You are not authorised to access this exam
centre records." (message 9) is defined in the program's message table but is
never raised in the staged members; such a check would live in an unstaged
program, if at all: Unable to determine from source code.

Layer 3 (send step): no password, ticket, or re-check in the staged source;
the build (SST960) and send (SST895) programs are not staged, and their
internal checks are Unable to determine from source code.

Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S690"] --> CLP["SST959CL"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SST959 interactive RPG"]
    CLP --> MBRGET["MBRGET free member name"]
    CLP --> ADDMBR["ADDMBR / ADDLFMBR work members"]
    CLP --> SST960["SST960 SMS build, not staged"]
    CLP --> SST895["SST895 shared SMS sender, not staged"]
    CLP --> ZAPMBR["ZAPMBR work member cleanup"]
    RPG --> DATE10["DATE10 date with century"]
    RPG --> DAT507["DAT507 date conversion, three times"]
    RPG --> SXM505["SXM505 exam code search, not staged"]
    RPG --> SGM525["SGM525 date validity"]
    RPG --> DAT506["DAT506 year range"]
    RPG --> SXM542["SXM542 schedule detail, not staged"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation"] --> CL["SST959CL CL wrapper"]
    CL --> R["SST959 interactive RPG"]
    CL --> U1["SGM580 access check"]
    CL --> U2["MBRGET / ADDMBR / ADDLFMBR work member setup"]
    CL --> B["SST960 SMS build, not staged"]
    CL --> S["SST895 shared SMS sender, not staged"]
    CL --> U3["ZAPMBR cleanup x3"]
    R --> F1["SST959FM display screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["MENUPRF user number"]
    R --> F4["SXMSDHL3 exam schedule rows"]
    R --> F5["SXMSDD candidate counts"]
    R --> F6["SGMEXML1 / SGMEXM exam master"]
    R --> F7["SFCSTR school master"]
    R --> U4["Date helpers: DATE10, DAT507, SGM525, DAT506"]
    R --> U5["SXM505 code search / SXM542 detail, not staged"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SST959FM) with three recognized
  commands (Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 Accept) and a 12-row
  subfile with a per-row selection column.
- Application logic: a single validated screen loop (SST959) that turns user
  input into an accepted request (exam batch, outcome status); all data
  access is read-only existence/authorization checking and display
  enrichment.
- Orchestration: the CL wrapper owns the access gate (SGM580), the work-
  member allocation (MBRGET/ADDMBR/ADDLFMBR), the overrides (OVRDBF), the
  build (SST960), the send (SST895) and the cleanup (DLTOVR + ZAPMBR). All of
  it runs in the user's interactive job.
- Send: the SMS batch build and the delivery happen synchronously in the same
  job in SST960 and SST895 (not staged): Unable to determine from source
  code.
- Lookup services: shared date utilities for the header and validation;
  MENUCTL for the screen control lines; SXM505/SXM542 for search and detail.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.10 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop with two subfile passes
  (357 staged lines, 91 column-7 '*' comments, 0 column-7 '-' lines -- no
  commented-out code), eight file references, two subroutines (NEWOPT,
  LDSFLE) and six utility calls. Complexity is low to moderate; the densest
  logic is the LDSFLE filter/fill pass and the two per-row CHAIN loops.
- The CL wrapper is the standard Yamaha SMS-module pattern (SGM580 gate,
  MBRGET/ADDMBR/ADDLFMBR work members, OVRDBF, build call, shared sender
  call, ZAPMBR cleanup), the same pattern as the sibling module S616 (SST955)
  but with no batch job: the build and send run in-job.

### 23.2 Notable Patterns and Defects

- O1 (overlapping date-build subfields): the first-of-month construction
  (lines 28-30, 110-121) uses TEMDAT (columns 1-80), TEMMM (columns 1-60)
  and TEMDD (columns 7-80) -- overlapping subfields. Z-ADD WEXMYM into TEMMM
  writes the year-month at columns 55-60, but the following Z-ADD 01 into
  TEMDD (columns 7-80) zeros columns 7-78, overwriting the year-month
  digits; under literal column semantics the derived date would be 00000001
  (invalid) and SGM525 would reject every period with message 2. The
  identical idiom exists in the working sibling module SFC809 (680), so the
  staged layout is most likely a staging artifact and the live system treats
  the date as the first of the entered month. Actual runtime behaviour:
  Unable to determine from source code.
- O2 (dead assignments): INUSR# (the MENUPRF user-number result) is assigned
  on both the hit and miss branches (lines 44-45) and never referenced
  again; the KLIST KEYFDS (lines 67-69) is defined and never used; the WCNT
  X-mark counter (lines 204, 233) is incremented but never read.
- O3 (Time area never filled): the display file's row-2 time area is the
  named space TIME (DSPF line 62). No program field named TIME is filled, so
  the area displays blank on every pass. Cosmetic defect; as-coded.
- O4 (MENUCTL chain populates the screen control lines): MENUCTL is OPENed,
  CHAINed under the literal key 1 with failure indicator 99 (not tested),
  and CLOSEd at start. Same-named fields merge with the display file's
  control lines (rows 1 and 22). The staged MENUCTL definition shows no key
  field; the chain key structure is Unable to determine from source code.
- O5 (validations run on every keypress): the accept-key test (NKG at line
  238) sits after all validations and both subfile passes; only the KA
  (cancel) branch precedes them. A plain Enter on an invalid screen
  therefore raises errors even though the user did not request acceptance.
- O6 (duplicate CLP label + double ENDPGM): the label END appears at line 53
  (cleanup: DLTOVR + three ZAPMBR) and again at line 59 (ENDPGM); ENDALL
  (line 58) is the ENDPGM the flow actually reaches. In CL a label name must
  be unique within a program, so the staged listing as shown cannot be the
  exact compiled form; the second END: ENDPGM is unreachable dead code as
  written. Flagged as a staging artifact or source defect.
- O7 (F7 with no selection silently cancels): Cmd 07 with no X-marked row
  falls out of the accept loop without setting WSTS to 'OK' and without
  raising message 7 ("No Records available for select, please check."), so
  the user sees no feedback and nothing is sent.
- O8 (send result not checked): the controller does not examine SST895's
  result; a failed build is skipped silently (no user message) and a failed
  send is invisible.
- O9 (no work-setup error handling): no return-code or MONMSG checks around
  MBRGET/ADDMBR/ADDLFMBR/OVRDBF; a failure surfaces as a system message
  outside the module's control.
- O10 (detail parameters not assigned): the SXM542 call (lines 220-227)
  passes WRTIME, FRDTE, TODTE and ETYPE, none of which is explicitly
  assigned in the staged member; they are presumed to be exam-master record
  fields (last populated by a CHAIN), so their values for the marked row are
  Unable to determine from source code.
- O11 (no subfile capacity guard): LDSFLE writes every qualifying row with
  no SFLSIZ(12)/SFLPAG(11) guard and no page navigation is defined; a period
  with more than 12 qualifying schedules overflows the subfile as coded
  (overflow behaviour: OPM default, Unable to determine from source code).
- O12 (dead message texts): messages 4, 5 (Reporting Time -- presumably
  enforced in the unstaged SXM542), 7 (no-records-for-select, see O7) and 9
  (exam-centre authorization, never raised) are defined but never referenced
  in the staged members; used: 1, 2, 3, 6, 8.
- O13 (unused PRINT attribute): SST959FM declares PRINT at file level, but
  no output specification in the staged program uses it; the message-table
  block (lines 344-357) is an E-table section, not print output.
- O14 (staged-file marker bytes): 32 non-ASCII bytes in SST959.RPG (invalid
  high bytes in column 5 of 32 lines) are legacy SEU change marks in the
  sequence-number area. Per the fixed-format rule they do not make any line
  a comment: all lines remain active code. Appendix B shows them as '~' to
  keep this document ASCII-only.
- O15 (indicator hygiene): MOVEA '000000' *IN,21 clears indicators 21-26
  after every EXFMT; 24-26 are never used. The subfile is cleared by
  indicator 50 (SFLCLR) inside NEWOPT on every reload.
- O16 (KRENAME F-spec): line 18 (F R SGMEXM KRENAME W GMEXML1) is a standard
  OPM file aliasing specification relating the exam-master names; the exact
  physical-file mapping it produces is a compile-time attribute, not further
  determinable from the staged source.

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST959CL | Program access check ('SCH', minimum level 1, 'SST959') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SST959CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SST959 | SST959CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| MBRGET | SST959CL | Free work member name | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDMBR | SST959CL | Add work members to WRKLBL and WRKFIL | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| ADDLFMBR | SST959CL | Add the logical member WRKLBLL1 | Not found |
| ZAPMBR | SST959CL | Zap the three work members on cleanup | Available (staged with real content in _SUBPROGRAMS; library UNKNOWN per project rule) |
| SST960 | SST959CL | SMS message builder for the selected exam batch | Not found |
| SST895 | SST959CL | Shared SMS sender (also used by module S616) | Not found |
| DATE10 | SST959 | Screen date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | SST959 (x3) | Date format conversion | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SXM505 | SST959 | Exam code selection (Cmd 02) | Not found |
| SGM525 | SST959 | Calendar date validity (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |
| DAT506 | SST959 | Year-range validation with its own message | Available (staged with real content in _SUBPROGRAMS) |
| SXM542 | SST959 | Exam schedule detail view ('I' mark) | Not found |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST959FM | SST959 | Selection screen (display file) | Available (SCSRC) -- staged with this module |
| SXMSDHL3 | SST959 | Exam schedule rows (subfile source) | Not found (definition not staged) |
| SXMSDD | SST959 | Candidate rows per batch (candidate count) | Not found (definition not staged) |
| SGMEXML1 | SST959 | Exam master lookup by exam number | Not found (definition not staged) |
| SGMEXM | SST959 | Exam master record (row exam fill) | Not found (definition not staged) |
| SFCSTR | SST959 | School/centre master | Not found (definition not staged) |
| MENUPRF | SST959 | User profile / user number | Available (CTLSRC); definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SST959 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| WRKLBL / WRKLBLL1 / WRKFIL | SST959CL, SST960, SST895 | Per-session SMS work files | Not found (definitions not staged; used by many staged SMS modules) |
| INVDAT | DATE10 (second level) | Internal date source of DATE10 | Not found (definition not staged) |
| OPTIONX | DAT506 (second level) | Year-range option rows | Not found (definition not staged) |

### A.3 Not-found summary

SST960 (the SMS message builder -- the build half of this module), SST895
(the shared SMS sender -- the send half), SXM505 (exam code search), SXM542
(schedule detail) and ADDLFMBR are not staged, as are the file definitions
SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM, SFCSTR, WRKLBL/WRKLBLL1/WRKFIL, INVDAT
and OPTIONX. Everything else this module calls is staged with real content
(MBRGET, ADDMBR and ZAPMBR are staged in _SUBPROGRAMS with full content;
their source library remains UNKNOWN per project rule).

## Appendix B: Source Code Listing

Staged folder: 01_SOURCE_FILE\SST959CL_SMS_To_Remind_Licencee_Exam_Sched.
Legacy SEU change-mark bytes (non-ASCII, column 5 of the RPG) are displayed
as '~' so that this document stays ASCII-only; every other byte is reproduced
as staged, including trailing blanks.

### B.1 SST959CL.CLP (59 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&MSGSRC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MSGTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&REFSRC) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(256)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(203)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&SCH)    TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST959')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CANCO2) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CANCO3) TYPE(*CHAR) LEN(2)
             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))
/*                                                                   */

             CALL       PGM(SST959) PARM(&BATCH &CANCO2)
             IF         COND(&CANCO2 *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))
/*                                                                   */
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKLBL' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKLBLL1' 'WRKLBL' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKFIL' &MBR1)
             OVRDBF     FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKLBLL1) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKFIL) MBR(&MBR1) SHARE(*YES)


             CALL       PGM(SST960) PARM(&BATCH &MSGSRC &MSGTYP +
                          &REFSRC &SCH &MSGTX1 &MSGTX2 &CANCO3)
             IF         COND(&CANCO3 *NE 'OK') THEN(GOTO CMDLBL(END))
             CALL       PGM(SST895) PARM(&MSGSRC &MSGTYP &SCH +
                          &REFSRC &MSGTX1 &MSGTX2)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKLBLL1' &MBR1)
             CALL       ZAPMBR ('WRKLBL' &MBR1)
             CALL       ZAPMBR ('WRKFIL' &MBR1)

 ENDALL:     ENDPGM
 END:        ENDPGM
```

### B.2 SST959.RPG (357 lines)

```
    ~H*****************************************************************
    ~H*  PROGRAM NAME  :  SST959                                      *
    ~H*  DESCRIPTION   :  SMS to remind Licencee Exam Schedule - Scr1 *
    ~H*  DATE WRITTEN  :  11/10/2012                                  *
    ~H*  WRITTEN BY    :  JANICE TAY                                  *
    ~H*                                                               *
    ~H*  Date   Name   Description                                    *
    ~H*---------------------------------------------------------------*
    ~H* NOTE:  Hard code message template number 29                   *
    ~H*****************************************************************
     FSST959FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FMENUCTL IF  E                    DISK                           UC
     FMENUPRF IF  E           K        DISK
     FSXMSDHL3IF  E           K        DISK
     FSXMSDD  IF  E           K        DISK
     FSGMEXML1IF  E           K        DISK
     F            RSGMEXM                           KRENAMEWGMEXML1
     FSGMEXM  IF  E           K        DISK
     FSFCSTR  IF  E           K        DISK
    ~F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    ~E*******************************************************
     IINFDS       DS
     I                                    B 378 3790SFLLOC
    ~I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
    ~I** USER ID
     I           SDS
     I                                      254 263 USERID
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           WXSBCH  80
     C                     PARM           WSTS    2
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
    ~C*
     C           USERID    CHAINMENUPRF              95
     C  N95                Z-ADDMENUSR    INUSR#  50
     C   95                Z-ADD0         INUSR#
     C***
    ~C* Get the screen system date with the century inclusive
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     Z-ADD0         WEXMYM
     C           CURDTE    DIV  100       WEXMYM
     C                     Z-ADD0         WEXSTD  80
     C                     Z-ADD0         WEXEND  80
     C           WEXMYM    MULT 100       WEXSTD
     C                     ADD  1         WEXSTD
     C                     Z-ADDWEXSTD    WEXEND
     C                     ADD  30        WEXEND
     C*
     C           KEYFDS    KLIST
     C                     KFLD           TBLNAM  6
     C                     KFLD           TBLVAL  6
     C*
     C                     MOVEL'KA'      WSTS
     C                     EXSR NEWOPT
     C*
    ~C           START     TAG
     C                     WRITESCRN3
     C                     EXFMTSCRN1                      SCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*
    ~C* Cmd 01 = Return
     C   KA                DO
     C                     MOVEL'KA'      WSTS
     C                     GOTO END
     C                     ENDDO
     C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*
    ~C* Cmd 02 = Search Exam Code
     C   KB                DO
     C                     CALL 'SXM505'
     C           WXMSNM    PARM           XXMSNM  8
     C*
     C                     MOVEL*BLANK    WXMNAM
     C           WXMSNM    CHAINSGMEXML1             95
     C  N95                DO
     C                     MOVELSXMNAM    WXMNAM
     C                     Z-ADDSGBNUM    BASE#   30
     C                     ENDDO
     C                     ENDDO
    ~C*
    ~C* Validate Exam Period
    ~C*
     C           WEXMYM    IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDWEXMYM    TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    ~C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    ~C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C                     Z-ADD0         WEXSTD  80
     C                     Z-ADD0         WEXEND  80
     C           WEXMYM    MULT 100       WEXSTD
     C                     ADD  1         WEXSTD
     C                     Z-ADDWEXSTD    WEXEND
     C                     ADD  30        WEXEND
     C                     ENDIF                           WEXMYM<>0
 ~    *
    ~C*
    ~C* Validate Exam Code
     C*                                                     RECORDS
     C                     MOVEL*BLANKS   WXMNAM
     C                     Z-ADD0         WXMNUM
     C                     Z-ADD0         BASE#
     C           WXMSNM    IFNE *BLANKS
     C           WXMSNM    CHAINSGMEXML1             90
     C   90                DO
     C                     MOVELERR,3     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDDO
     C  N90                DO
     C                     Z-ADDSXMNUM    WXMNUM  60
     C                     MOVELSXMNAM    WXMNAM
     C                     Z-ADDSGBNUM    BASE#
     C                     ENDDO
     C                     ENDIF
    ~C*
    ~C* Validate Exam Centre
     C                     MOVEL*BLANK    WFLOCD
     C           WXSSTR    IFNE *ZEROS
     C           WXSSTR    CHAINSFCSTR               90
     C   90                DO
     C                     MOVELERR,8     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C  N90                MOVELSFLOCD    WFLOCD
     C                     ENDIF
     C*
     C*-------------------------------------------------------
     C* NEW SEARCH FIELD ENTERED?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* ROLLUP KEY ACTIVATED, LOAD NEXT PAGE
     C*
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C  N51                GOTO START                       NO DETAIL
     C*                                                     RECORDS
     C*----------------------------------------------------------------
     C* PROCESS DETAIL RECORDS - FIND OUT IF ANY WERE SELECTED
     C*
     C                     Z-ADD0         WCNT    20
     C                     Z-ADD0         XRRN    50
     C           1         DO   SAVRRN    XRRN
     C           XRRN      CHAINSCRN2                57
     C           *IN57     IFEQ '0'
     C*
     C           SEL       IFNE 'I'
     C           SEL       ANDNE'X'
     C           SEL       ANDNE*BLANK
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
     C                     MOVELERR,6     ERROR
     C                     ENDIF
     C*
     C           SEL       IFEQ 'I'
     C                     MOVEL'2'       OPT     1        sel protected
     C                     CALL 'SXM542'
     C                     PARM           YXSBCH
     C                     PARM           WRTIME  20
     C                     PARM           FRDTE   80
     C                     PARM           TODTE   80
     C                     PARM           BASE#   30
     C                     PARM           OPT     1        can not sel
     C                     PARM           ETYPE   1
     C*
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
     C                     ENDIF
     C           SEL       IFEQ 'X'
     C                     ADD  1         WCNT
     C                     ENDIF
     C                     ENDIF
     C                     END                             END DO 99
     C*
     C  NKG                GOTO START
     C*
     C                     Z-ADD0         YRRN    50
     C           1         DO   SAVRRN    YRRN
     C*
     C           YRRN      CHAINSCRN2                98
     C           *IN98     IFEQ '0'
     C           SEL       IFEQ 'X'
     C                     Z-ADDYXSBCH    WXSBCH
     C                     MOVEL'OK'      WSTS
     C                     GOTO END
     C                     ENDIF
     C                     ENDIF
     C                     ENDDO                           SAVRRN
     C*
    ~C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*****************************************************************
     C* A NEW SELECTION OPTION WAS SPECIFIED SO GO AND REDISPLAY THE
     C* SUBFILE
     C*
     C           NEWOPT    BEGSR
     C*
     C           WEXSTD    SETLLSXMSDHL3
     C*
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C                     EXSR LDSFLE
     C*
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
     C                     SETOF                     55
     C                     READ SXMSDHL3                 55
     C           *IN55     DOWEQ'0'
     C           SXSSTR    CHAINSFCSTR               92
     C   92                GOTO NXTSDH
     C*
     C           SXSSTS    IFNE 'S'
     C                     GOTO NXTSDH
     C                     ENDIF
     C           SXSDTE    IFGT WEXEND
     C                     GOTO NXTSDH
     C                     ENDIF
     C           WXMNUM    IFNE *ZEROS
     C           WXMNUM    ANDNESXEXMN
     C                     GOTO NXTSDH
     C                     ENDIF
     C           WXSSTR    IFNE *ZEROS
     C           WXSSTR    ANDNESXSSTR
     C                     GOTO NXTSDH
     C                     ENDIF
     C*
     C                     Z-ADDSXSBCH    YXSBCH
     C                     Z-ADD0         VXSDTE
     C                     CALL 'DAT507'
     C                     PARM SXSDTE    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    VXSDTE
     C                     Z-ADDSXSDTE    YXSDTE
     C*
     C                     MOVEL*BLANKS   YXSSTN
     C           SXSSTR    CHAINSFCSTR               91
     C  N91                MOVELSFLOSN    YXSSTN
     C                     Z-ADDSXSSTR    YXSSTR
     C*
     C                     MOVEL*BLANKS   YXMSNM
     C                     MOVEL*BLANKS   YXMNAM
     C           SXEXMN    CHAINSGMEXM               91
     C  N91                MOVELSXMSNM    YXMSNM
     C  N91                MOVELSXMNAM    YXMNAM
     C*
     C                     Z-ADDSXSSTI    YXSSTI
     C                     Z-ADDSXSETI    YXSETI
     C*Count Number of candidates
     C                     Z-ADD0         CAND#
     C           YXSBCH    SETLLSXMSDD
     C           YXSBCH    READESXMSDD                   92
     C           *IN92     DOWEQ'0'
     C           SXDSTS    IFEQ 'S'
     C                     ADD  1         CAND#
     C                     ENDIF
     C           YXSBCH    READESXMSDD                   92
     C                     ENDDO
     C*
     C  N51                SETON                     51
     C                     ADD  1         RRN
     C                     MOVE *BLANK    SEL
     C                     WRITESCRN2
    ~C           NXTSDH    TAG
     C                     READ SXMSDHL3                 55
     C                     ENDDO
     C*
     C                     Z-ADD1         SFSTRT
     C                     Z-ADDRRN       SAVRRN
     C                     ENDSR
     C********************************************************************
    ~C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*
     O* T A B L E S
     O*=====================================================================
**
       Exam Period must not be blank.                        1
       Exam Period not valid, please check.                  2
       Exam Code does not exist, please check.               3
          Reporting Time must not be blank.                  4
    Reporting Time must not be >= 60 minutes.                5
       Please key in X=SELECT and I=VIEW Detail only.        6
     No Records available for select, please check.          7
       Exam centre not valid, please check.                  8
You are not authorised to access this exam centre records.   9
```

### B.3 SST959FM.DSPF (117 lines)

```
     A*%%TS  SD  20121012  112802  TAYLH       REL-V6R1M0  5761-WDS
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN2                     SFL
     A*%%TS  SD  20120921  171324  TAYLH       REL-V6R1M0  5761-WDS
     A                                      KEEP
     A            YXSSTR         3S 0H
     A            YXSDTE         8S 0H
     A            SEL            1A  B 10  3CHECK(ER)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A            VXSDTE         8Y 0O 10  5EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            YXMSNM         8A  O 10 16COLOR(YLW)
     A            YXMNAM        21A  O 10 25
     A            YXSSTN         8A  O 10 47COLOR(PNK)
     A            YXSBCH         8Y 0O 10 56EDTCDE(Z)
     A                                      COLOR(BLU)
     A            YXSSTI         4Y 0O 10 65COLOR(YLW)
     A                                      EDTWRD('  :  ')
     A            YXSETI         4Y 0O 10 71EDTWRD('  :  ')
     A                                      COLOR(RED)
     A            CAND#          3Y 0O 10 77EDTCDE(Z)
     A                                      COLOR(GRN)
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20121012  112802  TAYLH       REL-V6R1M0  5761-WDS
     A                                      SFLSIZ(0012)
     A                                      SFLPAG(0011)
     A                                      CF01
     A                                      CHANGE(02)
     A                                      CF07
     A                                      CF02
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  3'SST959'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 20REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 20'  SMS To Remind Licencee Exam Sche-
     A                                      dule  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A                                  9  3'X     Date     Name         Descri-
     A                                      ption     Centre     Batch# Time  T-
     A                                      ime  PP '
     A                                      DSPATR(UL)
     A                                      COLOR(WHT)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  4  4'Exam Period.......:'
     A                                      COLOR(WHT)
     A                                  8  3'Sel   Exam     Exam         Exam  -
     A                                                Exam              Start E-
     A                                      nd No.Of'
     A                                      COLOR(WHT)
     A                                  5  4'Exam Code.........:'
     A                                      COLOR(WHT)
     A            WXMSNM         8A  B  5 24
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      DSPATR(HI)
     A  21                                  COLOR(TRQ)
     A                                      DSPATR(UL)
     A            WEXMYM         6Y 0B  4 24EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                  4 33'( YYYYMM )'
     A            WXMNAM        40A  O  5 33COLOR(PNK)
     A                                  6  4'Exam Centre.......:'
     A                                      COLOR(WHT)
     A            WXSSTR         3Y 0B  6 24EDTCDE(Z)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A            WFLOCD        40A  O  6 33COLOR(BLU)
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20120925  104930  TAYLH       REL-V6R1M0  5761-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23 31'''I'' - View Details'
     A                                      COLOR(PNK)
     A            ERROR         60A  O 21 11COLOR(RED)
     A                                 23 64'Cmd 07 = Accept'
     A                                      COLOR(WHT)
     A                                 24  2'Cmd 02 = Search Exam'
     A                                      COLOR(WHT)
     A                                 24 31'''X'' - Sel rec to send SMS'
     A                                      COLOR(PNK)
```

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 357 lines, 91 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SST959CL | Outbound call | Program access check ('SCH', minimum level 1, 'SST959') |
| SST959 | SST959CL | Outbound call | Interactive entry program (this module); returns the selected batch and the outcome |
| MBRGET | SST959CL | Outbound call | Free work member name |
| ADDMBR | SST959CL (x2) | Outbound call | Add the member to WRKLBL and to WRKFIL |
| ADDLFMBR | SST959CL | Outbound call | Add the logical member WRKLBLL1 |
| SST960 | SST959CL | Outbound call | Build the SMS batch; returns the message header and a status. Program Not found in staging |
| SST895 | SST959CL | Outbound call | Shared SMS sender; result not checked. Program Not found in staging |
| ZAPMBR | SST959CL (x3) | Outbound call | Zap the WRKLBLL1, WRKLBL and WRKFIL members on cleanup |
| DATE10 | SST959 | Outbound call | Screen date with century |
| DAT507 | SST959 (x3) | Outbound call | Date format conversions (start, period check, row dates) |
| SXM505 | SST959 | Outbound call | Exam code selection (Cmd 02). Program Not found in staging |
| SGM525 | SST959 | Outbound call | Calendar validity of the derived first-of-month date |
| DAT506 | SST959 | Outbound call | Year-range validation; supplies its own message text |
| SXM542 | SST959 | Outbound call | Exam schedule detail view ('I' mark). Program Not found in staging |

No SBMJOB and no MSGJOBQ in this module: the build and send run
synchronously in the user's interactive job.

### D.2 File I/O

| File | Program(s) | Access |
|---|---|---|
| SST959FM | SST959 | EXFMT SCRN1; WRITE/UPDAT SCRN2; WRITE SCRN3 |
| MENUPRF | SST959 | CHAIN (job user) |
| MENUCTL | SST959 | OPEN / CHAIN (key 1) / CLOSE at start |
| SXMSDHL3 | SST959 | SETLL (window start date) + sequential READ in LDSFLE |
| SFCSTR | SST959 | CHAIN (entered centre, row school, row name fill) |
| SGMEXML1 | SST959 | CHAIN (exam code) at Cmd 02 and at validation |
| SGMEXM | SST959 | CHAIN (row exam number) in LDSFLE |
| SXMSDD | SST959 | SETLL + READE (batch) for the candidate count |
| WRKLBL / WRKLBLL1 / WRKFIL | SST959CL (overrides); SST960, SST895 (use) | MBRGET + ADDMBR/ADDLFMBR + OVRDBF SHARE(*YES); ZAPMBR on cleanup |

Total CALL statements traced: 11 in SST959CL (SGM580, SST959, MBRGET,
ADDMBR x2, ADDLFMBR, SST960, SST895, ZAPMBR x3) and 8 in SST959 (DATE10,
DAT507 x3, SXM505, SGM525, DAT506, SXM542), all synchronous; no asynchronous
job submission.
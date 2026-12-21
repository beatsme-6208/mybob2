# SFC809 -- Licensee/Satellite PayLst - Email

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S680 |
| Menu name | Licensee/Satellite PayLst - Email |
| Entry program (CLP) | SFC809CL |
| Interactive program | SFC809 |
| Display file | SFC809FM |
| Batch job program | SFC809JQ (submitted job name PAY_LIST) |
| Source staged folder | 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email |
| Document date | 2026-12-20 |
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

This module implements the "Licensee/Satellite PayLst - Email" menu option
(S680): the monthly Licensee/Satellite teacher pay list is requested on one
selection screen and then produced -- and optionally delivered by e-mail as a
PDF attachment -- by a submitted batch job. On the screen the user chooses:

- a licensee/satellite id range (Id From / Id To), defaulted to the first and
  last id the user is authorized for in the licensee user access list
  (SFRUAL) and validated field by field against that list and against the
  licensee/satellite master (SFCMST),
- the teacher payroll year/month (six digits), validated as mandatory, a real
  calendar month, inside the configured year range, not in the future, and
  backed by at least one payroll/royalty period record (SFLPRD) inside the
  chosen id range,
- optionally a one-character PDF flag: marking X requests the report "To
  receive report in PDF format through E-mail attachment ... To both sender
  and Teacher who has email address" (verbatim screen captions). This option
  is only offered when the shared e-mail check SGM670 finds an e-mail address
  for the signed-in user in the employee master (SYSEMP).

The CL wrapper (SFC809CL) first performs the program access check via SGM580
with user group 'SCH', minimum access level 1 and PRGNM = 'SFC809' -- the
program's own name; there is no cross-naming quirk in this CLP. On a cancel
code other than 'OK' it ends silently without showing any screen. The
interactive work (screen, defaults, all validation) runs in-job inside the
controller's call to SFC809. On accept (Cmd 07, key KG) the wrapper looks up
the job queue name from system option 8228 (via MENU16) and submits a batch
job: YES, this module uses SBMJOB -- CMD(CALL PGM(SFC809JQ) PARM(id-from
id-to year-month pdf-flag)) JOB(PAY_LIST) JOBQ(the option-8228 queue),
always immediately (no schedule keywords), followed by the job-queued
announcement via MSGJOBQ ('SFC809JQ').

The pay list itself and the entire e-mail delivery mechanism live in
SFC809JQ, whose source is not staged: how the list is laid out, how the PDF
is created, which mail service sends it, how teacher addresses are resolved,
and what happens on failure are all Unable to determine from source code.
The module writes no data file (no working files, no logs).

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SFC809CL.CLP | 67 | 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email\SFC809CL.CLP |
| SFC809.RPG | 260 | 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email\SFC809.RPG |
| SFC809FM.DSPF | 72 | 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email\SFC809FM.DSPF |

Companion batch member SFC809JQ: Not found (no staged source anywhere in
01_SOURCE_FILE).

Staged-file byte note: the staged SFC809.RPG contains 26 non-ASCII bytes
(0x9A at column 5 of 24 lines, 0x98 at column 1 of lines 103 and 242 --
legacy SEU change markers in columns 1-6, so the lines are active code) and
the staged SFC809FM.DSPF contains 1 (0x9A at column 5 of line 6). Those
bytes have been replaced with '~' in the Appendix B listings to keep this
document ASCII-only; they are the only deviations from the raw staged bytes.
The staged CLP is byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display
file, the validation logic, and the job submission logic, all as traceable
from the staged source. Out of scope (marked "Unable to determine from
source code" where relevant): the batch program SFC809JQ (listing layout,
PDF creation, e-mail sending, recipient resolution, failure handling),
SGM580's on-screen failure presentation, and the internal data of the
unstaged files SFCMST, SFRUAL, SFLPRD and SYSEMP.

## 2. Program Overview

### 2.1 SFC809CL.CLP (CL wrapper, 67 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; resolve job queue; submit the batch job; announce submission |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SFC809', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SFC809, IF/GOTO, CHGVAR, CALL MENU16, SBMJOB (SFC809JQ, JOB(PAY_LIST), JOBQ from option 8228), CALL MSGJOBQ |

Declared variables: &MINLVL (1 0, value 1), &INNBR (5 0), &STRNUM (3 0),
&SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value 'SFC809'), &USRLVL
(1 0), &CANCOD (char 2), &KEY1 (char 2), &PYYMM (6 0) and &PYYMMC (char 6),
&JOBQ (char 10), &PDF (char 1), the six MENU16 option fields (&CTLQS 4 0,
&CTLQDS 60, &CTLQST 1, &CTLQNV 10 3, &CTLQED 1, &CTLQAL 10) and the
id-range staging variables (&FIDFR/&FIDTO 3 0 with character twins &FIDFRC/
&FIDTOC char 3).

Flow: retrieve the signed-in user (RTVUSRPRF); SGM580 access check, GOTO END
unless &CANCOD = 'OK'; CALL SFC809 PARM(&FIDFR &FIDTO &PYYMM &PDF &KEY1) --
the four input parameters are passed uninitialized (the RPG re-zeroes the id
range and descriptions itself; the PDF flag and key start blank); GOTO END if
&KEY1 = 'KA' (user cancelled -- no job). Otherwise set the option number to
8228, CALL MENU16, take &JOBQ from the option's alpha value, convert the
accepted numerics to character (PYYMMC, FIDFRC, FIDTOC), SBMJOB
CMD(CALL PGM(SFC809JQ) PARM(&FIDFRC &FIDTOC &PYYMMC &PDF)) JOB(PAY_LIST)
JOBQ(&JOBQ), then CALL MSGJOBQ PARM('SFC809JQ') and END. There is no
monitor, no return-code check on MENU16 or SBMJOB, and no scheduling.

Note the two names of the same job: the job runs as PAY_LIST while the
confirmation message is issued under the program reference 'SFC809JQ'.

### 2.2 SFC809.RPG (interactive program, OPM RPG, 260 lines)

| Attribute | Value |
|---|---|
| Header | PROGRAM NAME SFC809; DATE WRITTEN 15/04/2020; WRITTEN BY TAYLH; DESCRIPTION "Licensee/Satellite Teacher Payroll Listing" |
| Type | OPM RPG (fixed format); 260 lines, 54 column-7 '*' comment lines, 0 column-7 '-' lines (no commented-out code); change marks in columns 1-6 mark lines 103 (START tag) and 242 (END tag) as recently edited but active |
| Files | SFC809FMCF (E WORKSTN display), SFCMST / SFRUAL / MENUPRF / SFLPRD (I, externally described, keyed), MENUCTL (I, UC, opened explicitly) |
| Arrays/structures | E table ERR (1 x 15 x 60) of screen messages, referenced ERR,01..ERR,15 via comma notation; SDS with QPROG, QPARMS, QJOBN, QUSER; DS TEMDAT/TEMMM/TEMDD for month-to-date building |
| Entry parameters | WFIDFR (3 0), WFIDTO (3 0), WYYMM (6 0), WPDF (1), XCMDKY (2) -- matching the CL wrapper |
| Calls | DAT508, DAT507 (x2), SGM670, SGM525, DAT506 (startup and validation helpers) |

Processing outline (all references to source lines of SFC809.RPG):

1. Lines 53-55: CHAIN MENUPRF on the job user (QUSER); miss sets INUSR# = 0,
   hit sets INUSR# = MENUSR.
2. Lines 56-58: OPEN/CHAIN(key 1, indicator 99 not tested)/CLOSE MENUCTL --
   its same-named CTLCTR/CTLSCR fields feed the screen control lines.
3. Lines 62-73: DAT508 returns the current date with century (SCDATE for the
   screen); TIME stores the clock time into TTIME (never displayed, see
   observation O2); DAT507 converts the date to YMD; the leading six digits
   become CURYM (current YYYYMM).
4. Lines 74-93: defaults. Id range and descriptions are zeroed/blanked; if
   INUSR# is non-zero, a SETLL/READE pass over SFRUAL sets WFIDFR to the
   first authorized id and WFIDTO to the last, then CHAINs SFCMST for both
   ends to pre-fill WFRDSC/WTODSC.
5. Lines 95-101: SETOF 18; CALL SGM670; result 'Y' (the user has an e-mail
   address) SETON 18 -- indicator 18 governs whether the PDF "Additional
   Feature" block is visible/editable on the screen.
6. Line 103 START tag; line 105 EXFMT SCRN1; line 106 MOVEA '000000' *IN,21
   clears indicators 21-26 (25-26 unused) and line 107 blanks the error line
   after every display pass.
7. Lines 110-113: Cmd 01 (key KA): set XCMDKY='KA', GOTO END (cancel).
8. Lines 116-135: Id From checks (zero -> ERR,05/lock 23; CHAIN SFRUAL key
   KUAL1 = INUSR#+WFIDFR miss -> ERR,08/lock 23; CHAIN SFCMST miss ->
   ERR,07/lock 23 with description blanked, hit refreshes WFRDSC).
9. Lines 138-158: Id To checks, symmetric (ERR,06 mandatory, ERR,08 not
   authorised, ERR,07 not valid; lock 24).
10. Lines 161-165: range order: WFIDTO less than WFIDFR -> ERR,09, locks 23
    and 24.
11. Lines 168-206: year/month: zero -> ERR,03/lock 21; otherwise build
    TEMDAT = WYYMM appended with day 01 (an 8-digit year-with-century
    first-of-month date), DAT507 YMD->DMY into ZYYMM, SGM525 calendar check
    (bad -> ERR,02/lock 21), DAT506 year-range check (bad -> the utility's
    message onto the error line, lock 21).
12. Lines 208-212: WYYMM above CURYM -> ERR,01 (future month), lock 21.
13. Lines 214-219: WPDF not blank and not 'X' -> ERR,04, lock 22.
14. Lines 221-236: SETOF 11; SETLL SFLPRD key KLPRD = WYYMM+WFIDFR; READE
    with partial key WYYMM; each record with SFLLID above WFIDTO ends the
    scan (GOTO ENDPRD), otherwise indicator 11 (records found) is set; after
    the loop, N11 -> ERR,10 ("Payroll/Royalty records not found, please
    check !"), lock 21.
15. Line 238: if key KG (Cmd 07) is NOT set, GOTO START (re-display -- note
    this happens after all validations, so every keypress runs them);
    line 240 sets XCMDKY='KG'; END tag sets LR and returns.
16. Lines 246-260: the message table block: the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section (not
    commented-out code), followed by the eleven message strings 01-11 listed
    in section 17.

### 2.3 SFC809FM.DSPF (display file, 72 lines)

Single display record SCRN1 in a 24x80 file (DSPSIZ(24 80 *DS3),
CHGINPDFT(CS), file-level PRINT attribute unused by any output specification
in the staged program). Command functions defined: CF01 and CF07 only. Key
mapping used by the program: *INKA = F1 (Cmd 01 = Return), *INGK = F7
(Cmd 07 = Accept Print); the row-22 legends show exactly those two.

| Row | Content |
|---|---|
| 1 | 'SFC809' (col 3), CTLCTR control line (40A, reverse video, col 18), 'Date.:' (col 63), SCDATE date-with-century output (8Y0, dd/mm/yyyy edit word, col 70) |
| 2 | Title ' Licensee/Satellite Teacher Payroll List' (reverse video, col 18, split across two DDS lines as 'Payrol-'/'l List'), 'Time.:' (col 63), TIME named-space output (col 70) -- never filled by the program (O2) |
| 7 | 'Id.....' label 'Id From.....:' (col 18), WFIDFR 3Y0 input (col 32, EDTCDE(Z), reverse-image+cursor under indicator 23), WFRDSC 40A description (col 36) |
| 9 | 'Id To.......:' (col 18), WFIDTO 3Y0 input (col 32, indicator 24), WTODSC 40A description (col 36) |
| 11 | 'Teacher Payroll YYYYMM.:' (col 18), WYYMM 6Y0 input (col 43, EDTCDE(Z), indicator 21) |
| 13-15 | Indicator-18 block: 'Additional Feature:' (underline, yellow, col 18), WPDF 1A input (row 14, col 18; protected and blue under N18, underline/TRQ under 18; error lock 22), pink captions 'To receive report in PDF format through E-mail attachment' (row 14) and 'To both sender and Teacher who has email address' (row 15) |
| 20 | ERROR 60A message line (red, high intensity, col 11) |
| 21 | CTLSCR control line (78A, col 2) |
| 22 | 'Cmd 01 = Return' (col 2), 'Cmd 07 = Accept Print' (red, col 59) |

Indicator usage in the display file: 21 (WYYMM lock), 22 (WPDF lock), 23
(WFIDFR lock), 24 (WFIDTO lock), 18 / N18 (PDF block shown/hidden), KA and
KG consumed via CF01/CF07.

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Request the monthly Licensee/Satellite teacher pay list for an authorized id range and payroll month, with an optional PDF e-mail delivery flag, by submitting batch job SFC809JQ |
| Trigger | Menu option "Licensee/Satellite PayLst - Email" (S680) |
| Entry | SFC809CL (authenticates via SGM580 and calls SFC809) |
| Inputs | Id From (3-digit), Id To (3-digit), Teacher Payroll YYYYMM (6-digit), PDF flag (X or blank) |
| Outputs | One submitted batch job (SFC809JQ, job PAY_LIST) on the option-8228 job queue; a job-queued message; the pay list and e-mails are produced by the batch job (not staged) |
| Files written | none |
| Files read | SFCMST, SFRUAL, MENUPRF, SFLPRD, MENUCTL (+ OPTIONS via MENU16, GLCNTL/MENUPRF/SYSEMP via SGM670, INVDAT via DAT508, OPTIONX via DAT506) |
| Programs called | SGM580, SFC809, DAT508, DAT507, SGM670, SGM525, DAT506, MENU16, SFC809JQ (asynchronous, via SBMJOB), MSGJOBQ |
| Batch job | Yes -- SBMJOB CMD(CALL PGM(SFC809JQ) ... PARM(id-from id-to year-month pdf-flag)) JOB(PAY_LIST) JOBQ(option 8228), immediate (no SCDDATE/SCDTIME); announcement via MSGJOBQ('SFC809JQ') |

Feature list:

1. Access-gated single selection screen (BR-001).
2. Id range defaulted from the user's SFRUAL authorizations and re-validated
   per accept (BR-002 to BR-005).
3. Range order enforcement (BR-006).
4. Payroll month mandatory, real-month, year-range, not-in-future checks
   (BR-007, BR-008).
5. E-mail-option gating on the user's own e-mail presence (SGM670) (BR-009)
   and X-only flag rule (BR-010).
6. Payroll/royalty data-existence scan of SFLPRD within the id range
   (BR-011).
7. Accept on Cmd 07 only; Cancel on Cmd 01; other keys re-display after
   validation (BR-012, BR-015).
8. Immediate job submission to the configured queue with announcement
   (BR-013, BR-014); the pay list production and e-mail sending are the
   unstaged batch job's responsibility (BR-016).

## 4. Logical Application Structure

Three-layer structure typical of the Yamaha request-and-submit family:

1. Controller layer -- SFC809CL: authentication (SGM580), orchestration,
   option lookup (MENU16), SBMJOB, announcement (MSGJOBQ).
2. Presentation/validation layer -- SFC809 + SFC809FM: one screen; all data
   reads are existence/authorization checks and display enrichment; no
   writes.
3. Batch layer -- SFC809JQ: receives the accepted parameters; produces the
   pay list and performs the e-mail delivery. Unable to determine from
   source code (not staged).

| Component | Kind | Responsibility |
|---|---|---|
| SFC809CL | CL | Gate, launch, submit, announce |
| SFC809 | OPM RPG | Screen loop, defaults, 13 validations, accept/cancel key |
| SFC809FM | DSPF | Screen layout, CF01/CF07, field locks 21-24, PDF block 18 |
| SFC809JQ | batch | List production + PDF e-mail delivery (not staged) |
| Shared utilities | CL/RPG | SGM580 auth; DAT508/DAT507/SGM525/DAT506 dates; SGM670 e-mail presence; MENU16 option lookup; MSGJOBQ announcement |

## 5. Process Flow

### 5.1 Numbered Flow

1. Menu invokes SFC809CL.
2. RTVUSRPRF + SGM580 ('SCH', level 1, 'SFC809'); non-OK cancel ends the
   run silently.
3. CALL SFC809: MENUPRF user-number lookup; MENUCTL control read; DAT508/
   DAT507 date setup; SFRUAL/SFCMST defaulting of the id range; SGM670
   e-mail gate for the PDF block.
4. EXFMT SCRN1; user edits ids, month, PDF flag.
5. Every keypress: KA cancels first; otherwise the 13 validations run in
   source order; on failure the message shows, the field locks, the screen
   re-displays. Without F7 the screen re-displays even when valid; F7 ends
   with XCMDKY='KG'.
6. Back in the CLP: KA ends the run (no job); otherwise MENU16 option 8228
   gives the job queue, SBMJOB submits PAY_LIST (SFC809JQ) with the four
   character parameters, MSGJOBQ announces.
7. SFC809JQ produces the list and sends the PDF e-mails: Unable to
   determine from source code.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee/Satellite PayLst - Email"] --> B["Controller SFC809CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC809"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["SFC809 start: user number from MENUPRF, id range defaulted from SFRUAL, PDF option offered only when the user has an email address per SGM670"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "validation fails" --> J["Error message shown, affected field locked, screen re-displayed"]
    J --> F
    I -- "no, other key" --> K["Screen re-displayed after validation"]
    K --> F
    I -- "yes, all checks pass" --> L["Accept outcome KG returned to controller"]
    L --> M["Job queue read from system option 8228 via MENU16"]
    M --> N["SBMJOB: program SFC809JQ as job PAY_LIST, immediate, id range plus year/month plus PDF flag"]
    N --> O["Job-queued confirmation shown by MSGJOBQ"]
    O --> P["Batch job produces the pay list and sends PDF by email: Unable to determine from source code"]
```

## 6. Decision Logic

Key conditional decisions, in execution order:

| Decision | Condition | True path | False path |
|---|---|---|---|
| Access granted | &CANCOD = 'OK' from SGM580 | run screen | end silently |
| User number known | QUSER found in MENUPRF | INUSR# = MENUSR | INUSR# = 0 (no defaults; per BR-002 id entry then depends on SFRUAL content under user 0) |
| Defaults applied | INUSR# not zero | SETLL/READE SFRUAL, first id to WFIDFR, last id to WFIDTO, descriptions from SFCMST | skip defaults |
| PDF block offered | SGM670 returns 'Y' | SETON 18 (block visible, WPDF editable) | stay off (field protected, captions hidden) |
| Cancel | indicator KA set after EXFMT | XCMDKY='KA', return | continue validations |
| Id From valid | non-zero, SFRUAL hit, SFCMST hit | description refreshed | ERR,05/08/07 + lock 23, re-display |
| Id To valid | non-zero, SFRUAL hit, SFCMST hit | description refreshed | ERR,06/08/07 + lock 24, re-display |
| Range ordered | WFIDTO not below WFIDFR | continue | ERR,09 + locks 23 and 24, re-display |
| Month entered | WYYMM not zero | continue | ERR,03 + lock 21, re-display |
| Real month | SGM525 accepts the first-of-month date | continue year range | ERR,02 + lock 21, re-display |
| Year in range | DAT506 returns no error | continue future check | DAT506 message + lock 21, re-display |
| Not future | WYYMM not above CURYM | continue PDF flag check | ERR,01 + lock 21, re-display |
| Flag legal | WPDF blank or 'X' | continue existence scan | ERR,04 + lock 22, re-display |
| Records exist | SFLPRD scan finds at least one record with the month and id within range (indicator 11) | continue accept test | ERR,10 + lock 21, re-display |
| Accepted | indicator KG set | XCMDKY='KG', return | re-display (START) |
| Controller submit | &KEY1 not 'KA' after return | MENU16 8228, SBMJOB PAY_LIST, MSGJOBQ | end |

The SFLPRD scan is a partial-key sequential pass: SETLL positions at
(WYYMM, WFIDFR); READE on the month reads onward; the first record whose
SFLLID exceeds WFIDTO ends the loop (tag ENDPRD). Indicator 11 therefore
means "at least one payroll/royalty row exists inside the requested range";
a month that has rows only outside the range correctly yields ERR,10.

## 7. State Transitions

The module is a single-screen request; its state model:

| State | Trigger | Next state |
|---|---|---|
| ENTRY | menu invocation | AUTH |
| AUTH | SGM580 cancel not OK | END (silent) |
| AUTH | SGM580 OK | SCREEN (defaults computed first) |
| SCREEN (awaiting input) | any key | VALIDATING |
| VALIDATING | validation error | SCREEN (message + field locks) |
| VALIDATING | valid, key KA | JOB_CHECK (with KA) |
| VALIDATING | valid, other key than KG and KA | SCREEN |
| VALIDATING | valid, key KG | JOB_CHECK (with KG) |
| JOB_CHECK | key KA | END (no job) |
| JOB_CHECK | key KG | SUBMITTED (MENU16 + SBMJOB PAY_LIST + MSGJOBQ) |
| SUBMITTED | MSGJOBQ done | END |
| (batch) SUBMITTED | queue releases job | BATCH_RUN (SFC809JQ: Unable to determine from source code) |

No persistent state is kept between runs: nothing is written, no work file
or member is created.

## 8. Business Rules

# Licensee/Satellite PayLst - Email

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee/Satellite PayLst - Email
module (menu S680: controller program SFC809CL, interactive program SFC809,
batch job program SFC809JQ) in plain business language. It is one of four
module documents; the companion documents are the User Stories, the ERD, and
the Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request a Licensee/Satellite teacher
payroll listing for a chosen teacher-payroll year/month and a range of
licensee/satellite identifiers. The request can optionally be marked so the
pay list is delivered as a PDF file by e-mail attachment instead of (or in
addition to) printed output -- but only the request itself is collected by
this module. The actual listing production and the e-mail sending happen in
the batch job SFC809JQ, whose source is not staged.

Source basis: staged members SFC809CL.CLP (67 lines), SFC809.RPG (260 lines),
SFC809FM.DSPF (72 lines) in
01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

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

The Licensee/Satellite PayLst - Email menu option supports the monthly
distribution of licensee/satellite teacher payroll lists. The user chooses a
range of licensee/satellite identifiers (defaulted to the full range the user
is authorized for), the teacher payroll year/month, and -- if the user has an
e-mail address registered in the employee master -- optionally marks a
one-character PDF flag. On accept, the controller submits the batch job
SFC809JQ to the configured job queue; the batch job produces the pay list and
performs the e-mail delivery. The screen legend states the intent directly:
the PDF option is "To receive report in PDF format through E-mail attachment"
and it goes "To both sender and Teacher who has email address".

| Program | Type | Purpose |
|---|---|---|
| SFC809CL | CL controller | Access check (SGM580); run the selection screen; resolve the job queue from system option 8228; submit the batch job SFC809JQ (job name PAY_LIST) immediately; announce the submission (MSGJOBQ) |
| SFC809 | Interactive RPG | One selection screen: default and validate the licensee/satellite id range against the user's access list, validate the payroll year/month, gate the PDF e-mail option on the user having an e-mail address, and return the accept or cancel outcome |
| SFC809FM | Display file | The selection screen (title "Licensee/Satellite Teacher Payroll List"); defines command keys F1 (Cmd 01 = Return) and F7 (Cmd 07 = Accept Print) |
| SFC809JQ | Batch job program | Submitted as job PAY_LIST; produces the pay list and performs the e-mail delivery. Source not staged: content, layout, spool handling, PDF conversion and mail mechanism are Unable to determine from source code |

The module performs no updates to any master or working file: it is a pure
request-and-submit module.

## 2. How to Access This Module

This module is offered as menu option "Licensee/Satellite PayLst - Email"
(S No 680) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC809'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 680) | (option number not confirmed from source) | SFC809CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC809-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licensee/Satellite PayLst - Email Selection Screen | P0 | BR-001, BR-002 |
| US-002 | Choose the Authorized Licensee/Satellite Id Range | P0 | BR-003, BR-004, BR-005, BR-006 |
| US-003 | Choose the Teacher Payroll Year/Month | P0 | BR-007, BR-008, BR-011 |
| US-004 | Optionally Request PDF E-mail Delivery of the Pay List | P1 | BR-009, BR-010 |
| US-005 | Accept the Selection or Cancel the Run | P0 | BR-012, BR-015 |
| US-006 | Have the Pay List Job Submitted and Announced Automatically | P0 | BR-013, BR-014, BR-016 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC809'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller
itself (the failure presentation is the shared check program's own).

Source: SFC809CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SFC809'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: The screen program resolves the user's internal user number from the menu profile file

Independently of the controller's access check, the screen program looks up
the signed-in user profile (system user) in the menu profile file MENUPRF to
obtain the internal user number. If the user profile is not in MENUPRF, the
internal user number is taken as 0, and no licensee id defaulting takes
place; with user number 0 no licensee id passes the access-list check of
BR-004/BR-005 unless the access file happens to contain rows under user
number 0 (the data content of SFRUAL is not staged: Unable to determine from
source code).

Source: SFC809.RPG -- QUSER (user profile) CHAIN MENUPRF; on miss the user
number is zeroed, otherwise it is set from the MENUSR (user number) field.

### BR-003: The licensee/satellite id range is defaulted to the user's authorized range

When the user has a non-zero internal user number, the screen reads the
licensee user access list (SFRUAL) for all licensee ids authorized to that
user and defaults "Id From" to the first authorized id and "Id To" to the
last, then pre-fills the two description fields from the licensee/satellite
master.

Source: SFC809.RPG -- user number non-zero branch: SETLL/READE loop over
SFRUAL keyed by the user number; first read id into Id From (only while it is
still zero), every read id into Id To; CHAIN SFCMST for both ends to fill
the description fields.

### BR-004: Id From is mandatory, authorized, and must exist

On every accept attempt: a blank (zero) Id From is rejected with "Licensee/
Satellite Id From must be entered." An Id From that the user is not authorized for (no row in
the licensee user access list for this user number and id) is rejected with
"You are not authorised to access this Id.Pls check." An id not present in
the licensee/satellite master is rejected with "Licensee/Satellite Id not
valid Id." In each case the Id From field is locked and the screen
re-displays. A successful master hit refreshes the description shown next to
the field.

Source: SFC809.RPG -- zero test (message 05), CHAIN SFRUAL by key list
(user number, Id From) (message 08), CHAIN SFCMST (message 07, description
blanked on miss, refreshed from SFFRDS on hit), lock indicator 23.

### BR-005: Id To is mandatory, authorized, and must exist

The same three checks run for Id To: mandatory ("Licensee/Satellite Id To
must be entered."), authorized on the access list ("You are not authorised to
access this Id.Pls check."), and present in the master ("Licensee/Satellite
Id not valid Id."). The Id To field is locked on failure.

Source: SFC809.RPG -- zero test (message 06), CHAIN SFRUAL by key list
(user number, Id To) (message 08), CHAIN SFCMST (message 07), lock
indicator 24.

### BR-006: Id To must not be lower than Id From

If Id To is less than Id From, the screen shows the (misworded) message
"Licensee/Satellite Id To must >= Licensee/Satellite Id To." -- its intended
meaning, clear from the test, is that Id To must be greater than or equal to
Id From -- and both id fields are locked.

Source: SFC809.RPG -- Id To less-than Id From test, message 09, lock
indicators 23 and 24.

### BR-007: The teacher payroll year/month is mandatory, must form a real month, and must be within the allowed year range

The six-digit "Teacher Payroll YYYYMM" value is mandatory ("Printing Year /
Month must not be blank !"). The program builds the first day of that month
(day 01) as a full date, converts it to day/month/year form, and validates
it as a real calendar date (shared routine SGM525; invalid gives "Year/Month
must be in YYYYMM format."). The year is then checked against the configured
allowed year range (shared utility DAT506, which reads range option rows and
supplies its own message "Year MUST be within  and     ."). On any of these
failures the year/month field is locked.

Source: SFC809.RPG -- zero test (message 03); year/month multiplied into an
eight-digit first-of-month date (day 01), DAT507 YMD to DMY conversion,
SGM525 validity (message 02), DAT506 year range (utility message on the
error line), lock indicator 21.

### BR-008: A future payroll month is refused

A year/month greater than the current system year/month is rejected with
"Payroll YYYYMM not allow for future month !" and the field is locked. Past
and current months are accepted at this step (existence of payroll data is
checked separately, BR-011).

Source: SFC809.RPG -- year/month compared against the current system
year/month (leading six digits of the converted system date), message 01,
lock indicator 21.

### BR-009: The PDF e-mail option is offered only to users who have an e-mail address

At program start the module calls the shared e-mail check utility SGM670,
which reads the company number from the company control file, resolves the
signed-in user profile to a staff number via the menu profile file, and
checks the employee master (SYSEMP) for a non-blank e-mail address. Only if
the user has one does the screen reveal the "Additional Feature" block: the
PDF flag field and the pink captions "To receive report in PDF format
through E-mail attachment" and "To both sender and Teacher who has email
address". Without an e-mail address the flag field stays protected
(uneditable and shown in blue) and the captions are hidden -- so such a user
cannot request e-mail delivery at all.

Source: SFC809.RPG -- SETOF 18, CALL SGM670, result 'Y' then SETON 18;
SFC809FM.DSPF -- indicator-18-conditioned caption lines and WPDF field,
N18 protected (DSPATR(PR)); SGM670.rpg (staged) -- GLCNTL company number,
MENUPRF staff number, SYSEMP e-mail presence.

### BR-010: The PDF flag accepts only X

The PDF flag must be blank or 'X'; any other character is rejected with
"Please select by 'X' only." and the flag field is locked.

Source: SFC809.RPG -- flag not blank and not 'X' test, message 04, lock
indicator 22.

### BR-011: Payroll/royalty data must exist for the requested month and id range

Before accepting, the program scans the licensee monthly payroll/royalty
period file (SFLPRD) for records of the requested year/month whose licensee
id lies within Id From..Id To. If none exist, "Payroll/Royalty records not
found, please check !" is shown and the year/month field is locked. (The
first matching record with an id beyond Id To ends the scan; the message
then means "no records within the requested id range".)

Source: SFC809.RPG -- SETLL by key list (year/month, Id From), partial-key
READE loop over the month's records, stop when the record id exceeds Id To,
found indicator 11; no record found gives message 10, lock indicator 21.

### BR-012: Cmd 07 accepts after full validation; any other key re-displays

The screen only accepts (returns the accept outcome) on Cmd 07 = Accept
Print (F7) once every rule above has passed. Pressing Cmd 01 = Return (F1)
cancels (BR-015). Pressing Enter or any other key runs all the validations
above first and then simply re-displays the screen (so even a plain Enter on
a fully valid screen re-displays rather than accepting).

Source: SFC809.RPG -- key-KA block first (cancel), then validations, then
"not key KG then GOTO START"; accept sets the returned command key to KG;
SFC809FM.DSPF -- CF01/CF07 and the row-22 legends.

### BR-013: Accept makes the controller submit the pay list job immediately

After an accept, the controller looks up the configured job queue name from
system option 8228 (via the shared option-lookup program MENU16, reading the
OPTIONS table's alpha value) and submits the batch program SFC809JQ as job
PAY_LIST on that queue. The job is always submitted for immediate
processing -- there is no schedule option on this screen. The id range, the
year/month, and the PDF flag are passed to the job as character-form
parameters (id from 3-char, id to 3-char, year/month 6-char, PDF flag 1-char).

Source: SFC809CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, &JOBQ from the
option alpha value; numeric-to-character conversions; SBMJOB
CMD(CALL PGM(SFC809JQ) PARM(&FIDFRC &FIDTOC &PYYMMC &PDF)) JOB(PAY_LIST)
JOBQ(&JOBQ); no SCDDATE/SCDTIME keywords anywhere in the CLP.

### BR-014: The submission is announced to the user

After submission the controller calls the shared job-queue message program
(MSGJOBQ) with the program reference 'SFC809JQ', so the user sees a
confirmation that the job was queued.

Source: SFC809CL.CLP -- CALL MSGJOBQ PARM('SFC809JQ') after the SBMJOB,
before ENDPGM.

### BR-015: Return cancels without submitting anything

Cmd 01 = Return at any time ends the module. The interactive program returns
the cancel outcome 'KA' to the controller, which ends immediately; no job is
submitted. The module holds no temporary data that needs cleaning up (no
working files are used by this module).

Source: SFC809.RPG -- Cmd 01 handler sets the command key to KA and returns;
SFC809CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END.

### BR-016: The pay list production and the e-mail sending happen in the batch job

The interactive module only collects and validates the request and submits
the job. Producing the payroll listing, generating the PDF, sending the
e-mail attachments (to the sender and to teachers with e-mail addresses),
and deciding spool handling all belong to SFC809JQ, which is not staged:
every aspect of the send step is Unable to determine from source code. The
staged evidence for the e-mail intent is the screen captions quoted in
BR-009, the PDF flag passed to the job, and the module name itself.

Source: SFC809CL.CLP -- SBMJOB of SFC809JQ with the PDF flag among its
parameters; SFC809JQ not found in staging.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee/Satellite PayLst - Email" from the menu; the
   controller SFC809CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC809'). If the check does not return OK, the run ends silently.
3. The selection screen program resolves the user's internal user number
   (MENUPRF), defaults the licensee id range to the user's authorized range
   (SFRUAL, descriptions from SFCMST), and calls the e-mail check (SGM670)
   to decide whether the PDF e-mail option is offered.
4. The user confirms or edits Id From / Id To, enters the teacher payroll
   year/month, optionally marks the PDF flag with X, and presses Cmd 07
   (Accept Print); Cmd 01 (Return) cancels.
5. On Cmd 07 the screen validates the id range (mandatory, authorized,
   existing, ordered), the year/month (mandatory, real month, year range,
   not future), the PDF flag (X only), and the existence of payroll/royalty
   records for the month and id range (SFLPRD). On any failure the message
   is shown, the affected field is locked, and the screen re-displays.
6. On a fully passing accept, the screen returns the accept outcome 'KG' to
   the controller.
7. The controller reads system option 8228 for the job queue name and
   submits job PAY_LIST (program SFC809JQ) to it immediately, then displays
   the job-queued confirmation (MSGJOBQ).
8. The batch job SFC809JQ produces the pay list and performs the PDF e-mail
   delivery (how: Unable to determine from source code -- SFC809JQ not
   staged).

```mermaid
flowchart TD
    A["Menu option: Licensee/Satellite PayLst - Email"] --> B["Controller SFC809CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC809"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Screen start: user number from MENUPRF, id range defaulted from SFRUAL, PDF option offered only when the user has an email address per SGM670"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "validation fails" --> J["Error message shown, affected field locked, screen re-displayed"]
    J --> F
    I -- "no, other key" --> K["Screen re-displayed after validation"]
    K --> F
    I -- "yes, all checks pass" --> L["Accept outcome KG returned to controller"]
    L --> M["Job queue read from system option 8228 via MENU16"]
    M --> N["SBMJOB: program SFC809JQ as job PAY_LIST, immediate, id range plus year/month plus PDF flag"]
    N --> O["Job-queued confirmation shown by MSGJOBQ"]
    O --> P["Batch job produces the pay list and sends PDF by email: Unable to determine from source code"]
```

## 6. Validation Rules

All validations run in the interactive program on every screen pass; a
failure loads the message onto the screen error line, locks the affected
field(s), and re-displays the screen. Accept (Cmd 07) takes effect only after
a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Id From must be entered | Id From zero | "Licensee/Satellite Id From must be entered."; Id From locked |
| V2 | Id From authorized for the user | Key (user number, Id From) not in SFRUAL | "You are not authorised to access this Id.Pls check."; Id From locked |
| V3 | Id From exists in the master | Id From not in SFCMST | "Licensee/Satellite Id not valid Id."; Id From locked |
| V4 | Id To must be entered | Id To zero | "Licensee/Satellite Id To must be entered."; Id To locked |
| V5 | Id To authorized for the user | Key (user number, Id To) not in SFRUAL | "You are not authorised to access this Id.Pls check."; Id To locked |
| V6 | Id To exists in the master | Id To not in SFCMST | "Licensee/Satellite Id not valid Id."; Id To locked |
| V7 | Id To not below Id From | Id To less than Id From | message 09 (misworded, see BR-006); both id fields locked |
| V8 | Year/Month must be entered | Year/Month zero | "Printing Year / Month must not be blank !"; Year/Month locked |
| V9 | Year/month forms a real calendar month | First-of-month date checked by SGM525 | "Year/Month must be in YYYYMM format."; Year/Month locked |
| V10 | Year within allowed range | DAT506 on the derived first-of-month date | message supplied by the shared year-range utility; Year/Month locked |
| V11 | No future payroll month | Year/Month above current year/month | "Payroll YYYYMM not allow for future month !"; Year/Month locked |
| V12 | PDF flag is X or blank | Flag not blank and not X | "Please select by 'X' only."; PDF flag field locked |
| V13 | Payroll/royalty records exist for month and id range | No SFLPRD record with the month and an id within range | "Payroll/Royalty records not found, please check !"; Year/Month locked |

Note: the checks run in the order listed (V1, V2, V3 on Id From; then V4-V6
on Id To; then V7; then V8-V11 on the year/month; then V12; then V13), and
they run for every keypress after the screen display, not only for Cmd 07
(the Cmd 07 test itself comes last, after V13).

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Menu profile (MENUPRF) | The signed-in user profile -> internal user number (MENUSR) | resolved at screen start; drives id defaulting and the access-list checks |
| Licensee user access list (SFRUAL) | Rows pairing an internal user number with an authorized licensee/satellite id (SFULID) | id defaulting (BR-003) and authorization (BR-004/005); file definition not staged |
| Licensee/satellite master (SFCMST) | One row per licensee/satellite id with its 40-character description (SFFRDS) | existence check and description display; file definition not staged |
| Licensee monthly payroll/royalty period file (SFLPRD) | One row per (year/month, licensee id) for which payroll/royalty processing exists | existence check before accept (BR-011); file definition not staged |
| Employee master (SYSEMP, via SGM670) | Staff e-mail address (EMPMAL) checked to gate the PDF option | BR-009; file definition not staged |
| Menu control (MENUCTL) | Control record read once at start (chain key 1); its two same-named control lines fill the screen control lines | its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the target job queue for the pay list job | read-only lookup |
| Report job request (no physical file -- parameter set) | Id From, Id To, year/month, PDF flag, job queue | passed to SFC809JQ on accept; nothing is written to disk by this module |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC809CL | Access check (user group 'SCH', minimum level 1, program 'SFC809') | Available (staged, _SUBPROGRAMS) |
| SFC809 | SFC809CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| DAT508 | SFC809 | Current date with century (day/month/year) for the screen header | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| DAT507 | SFC809 (twice) | Date format conversion (DMY to YMD at start; YMD to DMY for the month check) | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| SGM670 | SFC809 | E-mail check: does the signed-in user have an e-mail address (gates the PDF option) | Available (staged, _SUBPROGRAMS) |
| SGM525 | SFC809 | Calendar date validity check (day/month/year) | Available (staged, _SUBPROGRAMS) |
| DAT506 | SFC809 | Date year-range validation (supplies its own message) | Available (staged, _SUBPROGRAMS) |
| MENU16 | SFC809CL | System option 8228 lookup (job queue name) | Available (staged, SST930 module folder) |
| SFC809JQ | SFC809CL (SBMJOB) | Batch pay list production and e-mail delivery job | Not found |
| MSGJOBQ | SFC809CL | Job-queued confirmation message | Available (CTLSRC; staged, _SUBPROGRAMS) |

Second-level calls inside staged utilities (not called by this module
directly): DAT508 calls DATCHG and reads INVDAT; DAT506 reads OPTIONX;
SGM670 reads GLCNTL, MENUPRF and SYSEMP; MENU16 reads OPTIONS.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC809FM | SFC809 | The selection screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SFCMST | SFC809 | Licensee/satellite master (existence check, description) | Not found (file definition not staged; a field layout cannot be documented) |
| SFRUAL | SFC809 | Licensee user access list (defaults and per-id authorization) | Not found (file definition not staged; used by many staged SFC-family programs) |
| SFLPRD | SFC809 | Licensee monthly payroll/royalty period file (data-existence check) | Not found (file definition not staged) |
| MENUPRF | SFC809 (also SGM670) | User profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC809 | Control record read once at start; its two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC809' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Use a licensee/satellite id | A row in the licensee user access list (SFRUAL) pairing the user's internal user number with that id | Enforced twice per accept (Id From and Id To); also determines the defaulted range |
| Request PDF e-mail delivery | The signed-in user must have an e-mail address in the employee master (SGM670) | The flag field is protected (uneditable) without one; no further in-program check exists on the flag itself |
| The submitted job itself | No password, ticket, or re-check in the staged source | What the batch job does with the parameters is Unable to determine from source code (SFC809JQ not staged) |

Note the double identity resolution: the controller authenticates with SGM580
(school user master world) but does not pass its internal user number to the
screen program; the screen program independently resolves the internal user
number from MENUPRF. A user authorized by SGM580 but absent from MENUPRF
reaches the screen but cannot pass any id check (user number 0), as far as
the staged source shows.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Text is verbatim from the source, including the defects noted.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Payroll YYYYMM not allow for future month ! | Year/Month above the current year/month |
| 02 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 03 | Printing Year / Month must not be blank ! | Year/Month left blank |
| 04 | Please select by 'X' only. | PDF flag holds anything other than blank or X |
| 05 | Licensee/Satellite Id From must be entered. | Id From left blank (zero) |
| 06 | Licensee/Satellite Id To must be entered. | Id To left blank (zero) |
| 07 | Licensee/Satellite Id not valid Id. | Id not present in the licensee/satellite master |
| 08 | You are not authorised to access this Id.Pls check. | Id not on the user's access list (SFRUAL) |
| 09 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. | Id To below Id From (the second "To" is a source wording defect; "From" is meant) |
| 10 | Payroll/Royalty records not found, please check ! | No SFLPRD record for the month within the id range |
| 11 | Teacher# is not valid. | Never referenced by the program -- dead message text |

In addition, the shared year-range utility (DAT506) supplies its own message
text (pattern "Year MUST be within  and     ." with the configured from/to
years inserted) for year-range failures; that text is displayed verbatim on
the screen error line.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch job not staged -- the e-mail half is undocumented | SFC809JQ is not in staging. How the pay list is produced, how the PDF is created, how the e-mail is actually sent (mail service, recipients, teacher address lookup) and what happens on send failure are all Unable to determine from source code. | BR-013, BR-016; US-006 |
| Master file definitions not staged | SFCMST, SFRUAL and SFLPRD layouts are not in staging; field lists beyond the names referenced by this program cannot be documented. | BR-003 to BR-006, BR-011 |
| Time field never filled | The screen shows "Time.:" at row 2 with an output field, but the program stores the clock time into a different variable name, so the time area is always blank. Cosmetic defect; as-coded behaviour reported as-is. | US-001 |
| Message 09 misworded | The id-order message reads "Id To must >= Id To" -- the second word should be "From". Users see a nonsense sentence for a clear rule. | BR-006 |
| Message 11 dead | "Teacher# is not valid." is defined but never shown by this program (the screen takes no teacher number). | US-002, US-003 |
| Enter runs the validations | Every keypress after display (including plain Enter) runs all thirteen checks before the Cmd 07 test; a plain Enter on an invalid screen shows errors even though the user did not request acceptance. | BR-012 |
| No error handling around job submission | Neither the MENU16 option lookup nor the SBMJOB has an error check in the controller; if the job cannot be queued, the user only sees what MSGJOBQ subsequently reports. | BR-013, BR-014; US-006 |
| Job name differs from program name | The submitted job runs on the name PAY_LIST while the confirmation message is issued for 'SFC809JQ'; job-log searches must know both names. | BR-013, BR-014 |
| Option 8228 undocumented | The job queue comes from system option 8228 (OPTIONS alpha value); the option's maintenance and description are outside this module's source. | BR-013 |
| PDF gate checks the requester, not the teachers | The staged code only checks that the requesting user has an e-mail address; whether each teacher in the range has an address is decided (if at all) in the unstaged batch job. | BR-009, BR-016 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC809JQ** (the batch list/e-mail generator) so the
   end-to-end delivery behaviour -- PDF creation, mail service, recipient
   resolution for senders and teachers, error retry -- is known and
   documented before any replacement is scoped.
2. **Fix the screen cosmetics**: fill the Time field (or remove it), correct
   the message 09 wording, and delete the dead message 11.
3. **Run accept-only validations on accept**: gate the thirteen checks (and
   the payroll-existence scan) behind Cmd 07 instead of running them on
   every keypress.
4. **Unify identity resolution**: the controller authenticates via SGM580
   while the screen program re-resolves the user number from MENUPRF; a
   modern design would resolve the user once and pass it through.
5. **Add error handling** around the option-8228 lookup and the SBMJOB, and
   consider naming the job after its program for easier operations.
6. **Replace the shared date utilities** (DAT508, DAT507, SGM525, DAT506)
   with native IBM i date handling.

---

## 9. User Stories

# Licensee/Satellite PayLst - Email

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite PayLst - Email module (SFC809CL/SFC809) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite PayLst - Email (S680) |
| Primary Program | SFC809 |
| Controller | SFC809CL |
| Batch job program | SFC809JQ (submitted as job PAY_LIST) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite payroll |
| Primary Users | Licensee/satellite administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC809CL.CLP, SFC809.RPG, SFC809FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Licensee/satellite id range, teacher payroll year/month |
| Epic 3: E-mail Delivery Option | US-004 | The gated PDF e-mail delivery request |
| Epic 4: Accepting or Cancelling | US-005 | Accept after full validation, or cancel |
| Epic 5: Job Submission | US-006 | Controller submission of the batch pay list job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licensee/Satellite PayLst - Email" (S No 680; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SFC809').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC809CL |

---

## Epic 1: Access

---

### US-001 | Open the Licensee/Satellite PayLst - Email Selection Screen

**As a** licensee/satellite administration user,
**I want to** open the "Licensee/Satellite Teacher Payroll List" selection
screen,
**so that** I can arrange the monthly teacher pay list run for the
licensees/satellites I look after.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC809'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SFC809', the title "Licensee/Satellite Teacher Payroll List", the current
  date, the labels "Id From.....:", "Id To.......:" and
  "Teacher Payroll YYYYMM.:", the legends 'Cmd 01 = Return' and
  'Cmd 07 = Accept Print', and -- if I have an e-mail address in the employee
  master -- the "Additional Feature:" block with its pink captions explaining
  PDF delivery by e-mail attachment.
- Given my user number is known in the menu profile file and I am authorized
  for one or more licensee/satellite ids, then the Id From and Id To fields
  arrive pre-filled with my first and last authorized ids and their
  descriptions.
- Given the clock time is shown, note a source defect: the "Time.:" area is
  never filled by the program and always displays blank (see Known Gaps).
- Given I am on the screen, then nothing is printed or sent until I press
  Cmd 07 (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (user number
resolution), BR-003 (id range defaulting), BR-009 (PDF option offering) --
Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(record SCRN1, 24 rows by 80 columns). (green-screen title: 'Licensee/
Satellite Teacher Payroll List')

Header row 1 shows the program reference 'SFC809' at column 3, a control line
at column 18, "Date.:" at column 63 and the current system date with century
at column 70 (dd/mm/yyyy display). Row 2 shows the reverse-video title at
column 18, "Time.:" at column 63 and a time area at column 70 (never filled,
see Known Gaps). The red error line is at row 20; a second control line sits
at row 21. Command labels: 'Cmd 01 = Return' at row 22 column 2 and 'Cmd 07 =
Accept Print' at row 22 column 59 (red).

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Authorized Licensee/Satellite Id Range

**As a** licensee/satellite administration user,
**I want to** specify a from/to range of licensee/satellite ids that the pay
list should cover,
**so that** the run includes exactly the outlets I am responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens for a user with authorized ids, then Id From holds
  the lowest authorized id, Id To the highest, and the two descriptions
  beside them come from the licensee/satellite master.
- Given I clear Id From (or leave it zero) and accept, then "Licensee/
  Satellite Id From must be entered." is shown and the field is locked; the
  same rule and message pattern apply to Id To ("Licensee/Satellite Id To
  must be entered.").
- Given I enter an id I am not authorized for, then "You are not authorised
  to access this Id.Pls check." is shown and the field is locked.
- Given I enter an id that does not exist in the licensee/satellite master,
  then "Licensee/Satellite Id not valid Id." is shown, the field is locked,
  and its description is cleared.
- Given I enter Id To lower than Id From, then both fields are locked and the
  range message is shown (source text "Licensee/Satellite Id To must >=
  Licensee/Satellite Id To." -- the intended rule is Id To must be greater
  than or equal to Id From; the wording is a source defect).
- Given both ids pass, then their descriptions on the screen are refreshed
  from the master before the screen continues.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). "Id
From.....:" at row 7 column 18 with the 3-digit id field at row 7 column 32
(zero-suppressed) and a 40-character description output at column 36; "Id
To.......:" at row 9 column 18 with the id field at row 9 column 32 and its
description at column 36. Locked fields display reverse video.

---

### US-003 | Choose the Teacher Payroll Year/Month

**As a** licensee/satellite administration user,
**I want to** choose the teacher payroll year and month the pay list covers,
**so that** the run reports exactly one payroll period that actually exists.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the year/month blank and accept, then "Printing Year / Month
  must not be blank !" is shown and the field is locked.
- Given I enter a value that cannot form a real calendar month (its month
  part is not a valid month for the first of that month), then "Year/Month
  must be in YYYYMM format." is shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range utility is shown and the field is locked.
- Given I enter a year/month later than the current one, then "Payroll YYYYMM
  not allow for future month !" is shown and the field is locked.
- Given no payroll/royalty records exist for that month for any licensee
  within my id range, then "Payroll/Royalty records not found, please check !"
  is shown and the year/month field is locked.
- Given the month passes all of the above, then it is accepted and, on
  Accept, passed to the batch job as the payroll period.

**Business Rules Covered:** BR-007, BR-008, BR-011 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). "Teacher
Payroll YYYYMM.:" label at row 11 column 18 with the 6-digit field at row 11
column 43 (zero-suppressed, blank-allowed). Note: the label says YYYYMM but
the field holds six digits (the program reads it as a year-with-century plus
two-digit month when building the first-of-month date).

---

## Epic 3: E-mail Delivery Option

---

### US-004 | Optionally Request PDF E-mail Delivery of the Pay List

**As a** licensee/satellite administration user with an e-mail address,
**I want to** mark the run so the pay list is delivered as a PDF e-mail
attachment,
**so that** I and the teachers receive the pay list electronically.

**Priority:** P1 -- Should Have | **Confidence:** Low (the actual PDF creation
and e-mail sending happen in the batch job SFC809JQ, which is not staged)

#### Acceptance Criteria

- Given I have an e-mail address registered in the employee master (checked
  through my user profile's staff number), then the screen offers the
  "Additional Feature:" block: a one-character flag field with the pink
  captions "To receive report in PDF format through E-mail attachment" and
  "To both sender and Teacher who has email address".
- Given I do not have a registered e-mail address, then the flag is
  protected (I cannot type in it) and the pink captions are hidden; I cannot
  request e-mail delivery.
- Given I mark the flag with anything other than X and accept, then "Please
  select by 'X' only." is shown and the flag field is locked.
- Given I mark the flag with X and accept, then the flag reaches the batch
  job as a parameter; what the batch job then does -- PDF conversion,
  sending, recipient resolution for the sender and the teachers -- is
  Unable to determine from source code (SFC809JQ not staged).

**Business Rules Covered:** BR-009, BR-010, BR-016 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). "Additional
Feature:" caption (underlined yellow) at row 13 column 18, shown only when
the e-mail gate is open; the flag field at row 14 column 18; the pink caption
lines at rows 14-15 columns 21-22.

---

## Epic 4: Accepting or Cancelling

---

### US-005 | Accept the Selection or Cancel the Run

**As a** licensee/satellite administration user,
**I want to** accept my selection to start the pay list run, or return to
discard it,
**so that** I control whether the job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print, F7),
  then the screen closes and the selections (Id From, Id To, year/month, PDF
  flag) are handed to the controller for job submission.
- Given I press Cmd 07 while any validation is failing, then the relevant
  error is shown with the affected field(s) locked; Accept takes effect only
  after a pass in which every check succeeds.
- Given I press Cmd 01 (Return, F1) at any time, then the module closes, no
  job is submitted, and no temporary data is left behind (this module uses
  no working files).
- Given I press Enter or any other key, then all validations still run first
  (errors may appear), and afterwards the screen simply re-displays; only
  Cmd 07 accepts. As-coded behaviour, reported as-is.

**Business Rules Covered:** BR-012, BR-015 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). Command
labels at row 22: 'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print' at
column 59 (red). The error line (red, high intensity) is at row 20; affected
fields show reverse video with a position cursor until the error is cleared.

---

## Epic 5: Job Submission

---

### US-006 | Have the Pay List Job Submitted and Announced Automatically

**As a** licensee/satellite administration user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the batch program
SFC809JQ is not staged; listing content, PDF creation and mail sending
cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch program SFC809JQ as batch job
  PAY_LIST on that queue, passing the id range, the year/month, and the PDF
  flag (all as character values).
- Given the job is submitted, then it always runs immediately -- this module
  offers no scheduling option -- and a confirmation message about the
  submitted job is displayed (shared job-queue message program, message
  source 'SFC809JQ').
- Given the job runs, then it produces the licensee/satellite teacher pay
  list for the requested ids and period and, when the PDF flag is set,
  delivers it as a PDF e-mail attachment to the sender and to teachers with
  e-mail addresses; every detail of production and sending is Unable to
  determine from source code (SFC809JQ not staged).
- Given the option lookup or the submission fails, then the controller has
  no error handling of its own; I only see what the job-queue message
  program subsequently reports (as-coded behaviour).

**Business Rules Covered:** BR-013, BR-014, BR-016 (Business Rules Wiki,
section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch job not staged | SFC809JQ (job PAY_LIST) is not in staging; listing layout, PDF creation, e-mail sending, teacher address lookup, and send-failure handling cannot be documented. | US-004, US-006 |
| Master file definitions not staged | SFCMST, SFRUAL and SFLPRD definitions are not in staging; their full layouts and data rules cannot be documented. | US-002, US-003 |
| Time field never filled | The "Time.:" value area on the screen is never written by the program (clock time goes into a different variable name) and always displays blank. | US-001 |
| Message 09 misworded | The id-order message says "Id To must >= Id To"; "From" is meant. | US-002 |
| Dead message 11 | "Teacher# is not valid." exists in the message table but this screen has no teacher-number field and the program never shows it. | US-002, US-003 |
| Enter runs validations | Plain Enter runs the full validation set (including the payroll-existence scan) before re-displaying; errors can appear without an accept attempt. | US-005 |
| No submission error handling | No check after the option-8228 lookup or the SBMJOB; a failed submission surfaces only through the job-queue message program. | US-006 |
| PDF gate checks the requester only | Only the requesting user's e-mail address gates the option; teacher-side address presence is (if at all) handled in the unstaged batch job. | US-004 |
| Option 8228 undocumented | The job queue name comes from system option 8228; its maintenance is outside this module's source. | US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SFC809JQ** so the pay list layout and the PDF e-mail
   pipeline (mail service, recipients, retries) are documented before
   replatforming.
2. **Fix the screen cosmetics**: fill or remove the Time area, correct
   message 09, delete dead message 11.
3. **Validate on accept only**, so a plain Enter never produces error
   messages.
4. **Unify identity resolution** between the controller check (SGM580) and
   the screen's menu-profile lookup (MENUPRF).
5. **Add error handling** around the job-queue lookup and the job submission,
   and align the job name with the program name for operations.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email\SFC809FM.DSPF*

---

## 9A. Embedded ERD (Business View)

# Licensee/Satellite PayLst - Email

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite PayLst - Email (SFC809CL / SFC809)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SFCMST, SFRUAL, SFLPRD, MENUPRF, MENUCTL, OPTIONS (read
> via MENU16), SYSEMP (read via SGM670); SFC809FM (display file, not an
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
| USER | MENUPRF | User profile (MENPRF) | Signed-in user resolved to an internal user number (MENUSR); drives id defaulting and per-id authorization |
| USER_ACCESS | SFRUAL | User number + licensee/satellite id (key list INUSR#, id) | Licensee user access list: which ids the user may act on; supplies the default id range |
| LICENSEE_SATELLITE | SFCMST | Licensee/satellite id (3-digit numeric, as chained) | Licensee/satellite master; existence check and 40-character description (SFFRDS) display |
| PAYROLL_PERIOD | SFLPRD | Year/month + licensee/satellite id (SFLLID) | Monthly payroll/royalty period rows; data-existence check before accept |
| EMPLOYEE | SYSEMP (read via SGM670) | Company number + staff number | Staff e-mail address (EMPMAL); gates the PDF e-mail option |
| MENU_CONTROL | MENUCTL | Unable to determine from source code (staged definition has no keyed field; chained with key 1) | Control record read once at start; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the target job queue for the pay list job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: id from, id to, year/month, PDF flag, job queue |

Note: this module writes no data file. The only "record" it creates is the
parameter set (REPORT_JOB_REQUEST) handed to the batch job. All reading of
payroll data for the actual list, and the e-mail sending, happen in the batch
job SFC809JQ, which is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_ACCESS : "one user number may hold many authorized ids"
    USER_ACCESS }o--|| LICENSEE_SATELLITE : "authorized id must exist in the master"
    LICENSEE_SATELLITE ||--o{ PAYROLL_PERIOD : "one licensee has monthly payroll rows"
    USER ||--o| EMPLOYEE : "staff record decides the email gate"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ PAYROLL_PERIOD : "month and id range scope the records the batch job reads"

    USER {
        string USER_PROFILE_PK "MENPRF, resolved by CHAIN on the job user"
        numeric INTERNAL_USER_NO "MENUSR 5 0"
    }

    USER_ACCESS {
        numeric USER_NO "INUSR number, first key field used"
        string LICENSEE_ID "SFULID, authorized licensee/satellite id"
    }

    LICENSEE_SATELLITE {
        numeric LICENSEE_ID_PK "chained by the 3-digit id"
        string DESCRIPTION "SFFRDS 40 char"
    }

    PAYROLL_PERIOD {
        numeric YEAR_MONTH "first key part, YYYYMM"
        numeric LICENSEE_ID "SFLLID, second key part"
    }

    EMPLOYEE {
        numeric COMPANY_NO
        numeric STAFF_NO
        string EMAIL_ADDRESS "EMPMAL, presence gates the PDF option"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "CTLCTR"
        string CONTROL_LINE_2 "CTLSCR"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK "8228 for this module"
        string OPTION_VALUE "alpha value used as job queue name"
    }

    REPORT_JOB_REQUEST {
        string ID_FROM "3 char"
        string ID_TO "3 char"
        string YEAR_MONTH "6 char"
        string PDF_FLAG "1 char, X or blank"
        string JOB_QUEUE "from option 8228"
    }
```

The PAYROLL_PERIOD entity's only confirmed attributes are the two key parts
used by this program's key list and scan; the full layouts of SFRUAL, SFCMST
and SFLPRD are Unable to determine from source code (definitions not staged).

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

Menu/user profile file. The screen program chains it with the signed-in job
user (system user id) to obtain the internal user number MENUSR (5,0); if
the profile is absent the number becomes 0. Available (CTLSRC); file
definition staged (MENUPRF.pf in _SUBPROGRAMS). The staged definition also
holds default menu, job description, override outq, override jobq and default
GL company fields, none of which this module touches.

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | User profile (key) |
| MENUSR | numeric 5 0 | Internal user number used against SFRUAL and SYSEMP |

### 3.2 USER_ACCESS (SFRUAL)

Licensee user access list. Chained and scanned with key lists whose key
fields are the internal user number (referenced as INUSR#) and a
licensee/satellite id (SFULID). Supplies the defaulted id range (first and
last authorized id) and the per-id authorization ("You are not authorised to
access this Id" otherwise). File definition not staged: Not found; only the
field names referenced by the program can be documented.

| Field | Type | Business meaning |
|---|---|---|
| INUSR# | numeric (per program use) | Internal user number, first key field |
| SFULID | numeric 3 (per program use) | Authorized licensee/satellite id |

### 3.3 LICENSEE_SATELLITE (SFCMST)

Licensee/satellite master. Chained by the 3-digit id; the 40-character
description field SFFRDS fills the description shown beside each id. File
definition not staged: Not found.

| Field | Type | Business meaning |
|---|---|---|
| (id, name unknown) | numeric 3 as chained | Licensee/satellite id |
| SFFRDS | char 40 | Licensee/satellite description |

### 3.4 PAYROLL_PERIOD (SFLPRD)

Licensee monthly payroll/royalty period file. The program positions with the
key list (year/month, id from) and reads on with the partial key year/month;
the scan stops at the first record whose id (SFLLID) exceeds id to. A month
with at least one record in the requested id range must exist before the
request is accepted. File definition not staged: Not found.

| Field | Type | Business meaning |
|---|---|---|
| (month, name unknown) | numeric 6 as chained | Payroll year/month |
| SFLLID | numeric 3 (per program use) | Licensee/satellite id of the period row |

### 3.5 EMPLOYEE (SYSEMP, via SGM670)

Employee master. The staged email-check utility SGM670 reads the company
number from the company control file (GLCNTL, definition staged in
_SUBPROGRAMS), resolves the signed-in profile to a staff number via MENUPRF,
chains SYSEMP by (company, staff) and returns 'Y' only when the employee's
e-mail address field (EMPMAL) is non-blank. SYSEMP itself: Not found (file
definition not staged).

| Field | Type | Business meaning |
|---|---|---|
| (company, staff) | numeric | Chain key (company 3, staff 5 per SGM670 use) |
| EMPMAL | char (unknown) | E-mail address; presence gates the PDF option |

### 3.6 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, chain with key 1,
close); no MENUCTL field is referenced by name anywhere in the staged
program, except that the file's two same-named control lines (CTLCTR, CTLSCR)
are merged with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 21) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.7 SYSTEM_OPTION (OPTIONS)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder). File definition staged (OPTIONS.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO (CTLQS#) | numeric 4 0 | Option number; 8228 = target job queue for the pay list job (per the controller comment "Get Option Value to determine the Name of the JOBQ") |
| OPTION_VALUE (CTLQAL) | char 10 | Alpha value stored into the job-queue variable |

### 3.8 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SFC809JQ.
No record is written to any file; the values travel as job parameters plus
the job attributes (name PAY_LIST, target queue).

| Field | Type | Business meaning |
|---|---|---|
| ID_FROM | char 3 | Licensee/satellite id from (numeric-to-character conversion in the controller) |
| ID_TO | char 3 | Licensee/satellite id to |
| YEAR_MONTH | char 6 | Teacher payroll year/month as accepted |
| PDF_FLAG | char 1 | PDF e-mail delivery requested (X or blank) |
| JOB_QUEUE | char 10 | Target job queue name (from option 8228) |

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- USER_ACCESS | One-to-many | The user's internal number keys the list of authorized licensee/satellite ids; its first and last entries default the screen range |
| USER_ACCESS -- LICENSEE_SATELLITE | Many-to-one (checked) | Every authorized/entered id must exist in the licensee/satellite master; the master supplies the description |
| LICENSEE_SATELLITE -- PAYROLL_PERIOD | One-to-many | Each licensee can have one payroll/royalty period row per processed month |
| USER -- EMPLOYEE | One-to-one (optional) | The signed-in profile maps to a staff record; a non-blank e-mail address opens the PDF option |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each accept creates one report job request |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- PAYROLL_PERIOD | One-to-many | The accepted month and id range scope the payroll rows the batch job reads and lists (the batch job itself is not staged) |

## 5. Key Design Notes

1. **Pure request-and-submit module.** This module writes no data file at
   all: no master update, no working file, no scratch member. The only
   "record" is the parameter set handed to the batch job.
2. **The batch job owns the payroll output and the e-mail sending.** All
   reading of payroll detail for the list, PDF creation, and mail delivery
   happen in SFC809JQ, which is not staged; the PAYROLL_PERIOD entity is
   shown as a logical consumer read by the interactive program only for the
   existence check.
3. **Application-level authorization only.** The id-range checks against
   SFRUAL and the master-existence checks against SFCMST are all unenforced
   lookups (no DBMS constraints); the pay-roll existence check is likewise a
   read. There is no unique or referential enforcement visible in the staged
   definitions.
4. **Two user-identity sources.** Entry authentication uses SGM580 (school
   user world) in the controller, while the screen program resolves the
   internal user number independently from MENUPRF; the controller does not
   pass its SGM580-returned user number into the screen program.
5. **The e-mail gate is a presence test, not a preference.** SGM670 answers
   only "does this user have any e-mail address"; the module stores nothing
   about the choice beyond the transient X flag.
6. **Job queue target is external configuration.** The value of system
   option 8228 (read via MENU16) determines the batch job queue; it is
   maintained outside this module's source.

## 6. Known Gaps and Migration Notes

- **SFC809JQ is not staged.** The batch job that lists the pay list and sends
  the e-mails is absent from staging; the e-mail half of this module
  (service, recipients, PDF generation, error handling) is Unable to
  determine from source code.
- **SFRUAL, SFCMST and SFLPRD definitions are not staged** (Not found). Only
  field names referenced by the program (INUSR#, SFULID, SFFRDS, SFLLID) and
  the key shapes implied by the program's key lists can be documented; full
  layouts are not claimed.
- **SYSEMP is not staged** (Not found); its use here is second-hand through
  the staged utility SGM670. GLCNTL's definition is staged in _SUBPROGRAMS.
- **Menu control key:** MENUCTL is chained with the literal key 1, but the
  staged MENUCTL definition shows no key field; the key used for the chain is
  Unable to determine from source code.
- **Staged file definitions:** MENUPRF.pf, MENUCTL.pf, OPTIONS.pf and
  GLCNTL.pf in _SUBPROGRAMS; SFC809FM.DSPF is staged with this module.
- **Migration notes:** on a modern platform this module becomes a thin
  request form plus an immediate batch submission; the shared date utilities
  (DAT508, DAT507, SGM525, DAT506) map to native date handling, the
  option-8228 job-queue lookup maps to a configuration setting, and the
  SGM670 e-mail presence test maps to a user-profile attribute check.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email); Business View v2 standard |

---

## 10. Validation Rules

All validations run in the interactive program after every screen display
pass (they are not gated on the accept key -- observation O5); a failure
loads the message into the error line (row 20), sets the affected field lock
indicator, and re-displays the screen. The field indicators (21 Year/Month,
22 PDF flag, 23 Id From, 24 Id To) are cleared before each display pass
(MOVEA '000000' *IN,21 after every EXFMT; the error line is blanked at the
same point).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Id From blank (zero) | Zero test | "Licensee/Satellite Id From must be entered." (ERR 05) | Id From (23) |
| V2 | Id From authorized | CHAIN SFRUAL key (user number, Id From) | "You are not authorised to access this Id.Pls check." (ERR 08) | Id From (23) |
| V3 | Id From exists | CHAIN SFCMST | "Licensee/Satellite Id not valid Id." (ERR 07) | Id From (23) |
| V4 | Id To blank (zero) | Zero test | "Licensee/Satellite Id To must be entered." (ERR 06) | Id To (24) |
| V5 | Id To authorized | CHAIN SFRUAL key (user number, Id To) | "You are not authorised to access this Id.Pls check." (ERR 08) | Id To (24) |
| V6 | Id To exists | CHAIN SFCMST | "Licensee/Satellite Id not valid Id." (ERR 07) | Id To (24) |
| V7 | Id To below Id From | Less-than compare | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." (ERR 09; misworded, see O3) | Id From and Id To (23, 24) |
| V8 | Year/Month blank (zero) | Zero test | "Printing Year / Month must not be blank !" (ERR 03) | Year/Month (21) |
| V9 | Year/month forms a real calendar month | First-of-month date (day 01) built and checked by SGM525 | "Year/Month must be in YYYYMM format." (ERR 02) | Year/Month (21) |
| V10 | Year within allowed range | DAT506 on the derived first-of-month date | message supplied by DAT506 ("Year MUST be within  and     ." with the configured years) | Year/Month (21) |
| V11 | Not a future month | WYYMM above current YYYYMM | "Payroll YYYYMM not allow for future month !" (ERR 01) | Year/Month (21) |
| V12 | PDF flag legal | not blank and not 'X' | "Please select by 'X' only." (ERR 04) | PDF flag (22) |
| V13 | Payroll/royalty rows exist | SFLPRD scan of the month, ids within range | "Payroll/Royalty records not found, please check !" (ERR 10) | Year/Month (21) |

After V13, the accept test runs: if Cmd 07 (KG) was not pressed, the screen
simply re-displays; if it was, the accept outcome KG is returned. Cancel
(Cmd 01 / KA) is handled before all of the above.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (SDS QUSER); internal user number INUSR# resolved from MENUPRF (5 0); SGM580 results stay inside the controller |
| Licensee/satellite | SFCMST row keyed by the 3-digit id; 40-char description SFFRDS shown on screen |
| Licensee authorization | SFRUAL row pairing user number and licensee id (fields INUSR#, SFULID as referenced) |
| Payroll period | Year/Month (numeric 6 0, YYYYMM as labelled) plus the SFLPRD month/id rows proving the period exists |
| E-mail eligibility | SGM670 answer 'Y' when the signed-in user's SYSEMP row carries a non-blank EMPMAL |
| PDF delivery request | WPDF flag (X or blank) shown only when indicator 18 is on |
| Run outcome | Command key KA = cancel, KG = accept |
| Pay list job | Job PAY_LIST running SFC809JQ on the option-8228 job queue, with id-from, id-to, year/month and PDF flag as character parameters |
| Menu control record | MENUCTL record read at start; same-named CTLCTR/CTLSCR fields fill the screen control lines (observation O1) |

## 12. Database Analysis

The staged source reads six files and writes none.

### 12.1 SFC809FM (display file)

Workstation display file (F-spec E WORKSTN, file reference SFC809FMCF), one
record format SCRN1. The file-level PRINT attribute is referenced by no
output specification in the staged program (observation O13).

### 12.2 SFCMST (licensee/satellite master)

Input, externally described, keyed. CHAINed with the single key WFIDFR or
WFIDTO; on hit SFFRDS (char 40) refreshes the description fields; on miss
the id is rejected (ERR 07). Definition Not found: beyond the referenced
fields the layout is Unable to determine from source code.

### 12.3 SFRUAL (licensee user access list)

Input, externally described, keyed. Used three ways: SETLL/READE by user
number for range defaulting; CHAIN by key list (user number, id) twice for
the authorization checks. Referenced fields: INUSR# (first key), SFULID
(the id). Definition Not found (same family-wide usage as the SFC modules
documented in modules 670-679).

### 12.4 SFLPRD (licensee monthly payroll/royalty period file)

Input, externally described, keyed. SETLL by key list (WYYMM, WFIDFR), then
partial-key READE on WYYMM; records with SFLLID above WFIDTO end the scan.
One row means "this month/this licensee has payroll-royalty data". Definition
Not found.

### 12.5 MENUPRF (menu/user profile file)

Input, externally described, keyed. CHAIN on the job user profile returns
MENUSR (5 0), the internal user number. Available (CTLSRC); definition staged
(MENUPRF.pf in _SUBPROGRAMS).

### 12.6 MENUCTL (menu control file)

Input, externally described (UC), opened/CHAINed (key 1)/CLOSEd at start;
failure indicator 99 not tested. Same-named CTLCTR (40A) / CTLSCR (78A)
fields fill the screen control lines (observation O1). Available (CTLSRC);
definition staged (MENUCTL.pf in _SUBPROGRAMS).

Second-level reads inside called utilities: OPTIONS (MENU16), GLCNTL +
MENUPRF + SYSEMP (SGM670), INVDAT (DAT508), OPTIONX (DAT506).

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SFC809CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SFC809', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no job)
  |
  |  CALL SFC809 (&FIDFR, &FIDTO, &PYYMM, &PDF, &KEY1)
  v
SFC809 (screen loop)
  |  reads:  SFC809FM (display), MENUPRF (user number), MENUCTL (control
  |          lines), SFRUAL (defaults + authorization), SFCMST (existence +
  |          descriptions), SFLPRD (existence scan)
  |  writes: (none)
  |  calls:  DAT508, DAT507 (dates), SGM670 (email gate), SGM525, DAT506,
  |          DAT507 (month checks)
  |  returns: &KEY1 = KA (cancel) / KG (accept), &FIDFR, &FIDTO, &PYYMM, &PDF
  |
  v
SFC809CL (continued)
  |  &KEY1 = 'KA' -> end (no job, no cleanup)
  |  MENU16 option 8228 -> job queue name (&JOBQ)
  |  character conversion: &FIDFRC, &FIDTOC (3 char), &PYYMMC (6 char)
  |  SBMJOB CMD(CALL PGM(SFC809JQ)
  |           PARM(&FIDFRC &FIDTOC &PYYMMC &PDF))
  |         JOB(PAY_LIST) JOBQ(&JOBQ)          [always immediate]
  |  MSGJOBQ ('SFC809JQ')
  |  end
  v
SFC809JQ (batch job PAY_LIST, not staged)
     -> pay list output and PDF e-mail delivery:
        Unable to determine from source code
```

## 14. User Interface Analysis

Screen SFC809FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT(CS), PRINT attribute
unused; control functions CF01 and CF07 only; no CF02/CF03/CF08 etc.). Key
mapping: *INKA = F1 = "Cmd 01 = Return", *INGK = F7 = "Cmd 07 = Accept
Print". Green-screen title: 'Licensee/Satellite Teacher Payroll List'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SFC809' (col 3, white); CTLCTR control line (40A reverse video, col 18); 'Date.:' (col 63); SCDATE 8Y0 with edit word '  /  /    ' (col 70, yellow underline) |
| 2 | title reverse video (col 18); 'Time.:' (col 63); TIME named space (col 70, yellow underline) -- never written by the program (O2) |
| 7 | 'Id From.....:' (col 18); WFIDFR 3Y0 (col 32, EDTCDE(Z), cyan; reverse video + position cursor under indicator 23); WFRDSC 40A (col 36) |
| 9 | 'Id To.......:' (col 18); WFIDTO 3Y0 (col 32, indicator 24); WTODSC 40A (col 36) |
| 11 | 'Teacher Payroll YYYYMM.:' (col 18); WYYMM 6Y0 (col 43, EDTCDE(Z), indicator 21) |
| 13 | 'Additional Feature:' (col 18, yellow underline, indicator 18 only) |
| 14 | WPDF 1A (col 18; indicator 18: underline/cyan, N18: protected/blue; error lock 22); pink caption 'To receive report in PDF format through E-mail attachment' (col 21, indicator 18 only) |
| 15 | pink caption 'To both sender and Teacher who has email address' (col 21, indicator 18 only) |
| 20 | ERROR 60A (col 11, red high intensity) |
| 21 | CTLSCR 78A control line (col 2) |
| 22 | 'Cmd 01 = Return' (col 2); 'Cmd 07 = Accept Print' (col 59, red) |

Behaviour notes: the WPDF field is B (both in and out) so its content is
echoed; under N18 it is protected and cannot be typed into, which is the
enforcement of the e-mail gate (client-side only). Error indicators are
cleared after every EXFMT, so a corrected re-accept shows no stale locks.

## 15. Reports

This module produces no report of its own: the display file's PRINT
attribute is unused, and the program contains no printer file and no output
specifications other than the message table block (section 17). The pay list
itself is produced by the batch program SFC809JQ inside job PAY_LIST. Its
layout, headings, totals, spool handling, PDF conversion, and e-mail
transmission are all Unable to determine from source code (SFC809JQ not
staged). The only report-related evidence in the staged source is the PDF
parameter passed to the job and the screen captions quoted in section 14.

## 16. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC809CL | Access check (user group 'SCH', minimum level 1, program 'SFC809') | Available (staged, _SUBPROGRAMS) |
| SFC809 | SFC809CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| DAT508 | SFC809 | Current date with century (day/month/year) for the screen header | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| DAT507 | SFC809 (twice) | Date format conversion (DMY to YMD at start; YMD to DMY for the month checks) | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| SGM670 | SFC809 | E-mail check: does the signed-in user have an e-mail address (gates the PDF option) | Available (staged, _SUBPROGRAMS) |
| SGM525 | SFC809 | Calendar date validity check (day/month/year) | Available (staged, _SUBPROGRAMS) |
| DAT506 | SFC809 | Date year-range validation (supplies its own message) | Available (staged, _SUBPROGRAMS) |
| MENU16 | SFC809CL | System option 8228 lookup (job queue name) | Available (staged, SST930 module folder) |
| SFC809JQ | SFC809CL (SBMJOB) | Batch pay list production and e-mail delivery job (job name PAY_LIST) | Not found |
| MSGJOBQ | SFC809CL | Job-queued confirmation message | Available (CTLSRC; staged, _SUBPROGRAMS) |

Second-level calls made by the staged utilities: DAT508 calls DATCHG and
reads INVDAT; DAT506 reads OPTIONX; SGM670 reads GLCNTL, MENUPRF and SYSEMP;
MENU16 reads OPTIONS.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC809FM | SFC809 | The selection screen | Available (SCSRC) -- staged with this module |
| SFCMST | SFC809 | Licensee/satellite master (existence, description) | Not found (definition not staged) |
| SFRUAL | SFC809 | Licensee user access list (defaults, authorization) | Not found (definition not staged) |
| SFLPRD | SFC809 | Monthly payroll/royalty period file (existence scan) | Not found (definition not staged) |
| MENUPRF | SFC809 (and SGM670) | User profile to internal user number | Available (CTLSRC); definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC809 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 | Option 8228 job queue value | Available; definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| SYSEMP | SGM670 | Employee e-mail address (EMPMAL) | Not found (definition not staged) |
| GLCNTL | SGM670 | Company number source | Available; definition staged (GLCNTL.pf in _SUBPROGRAMS) |

## 17. Error Handling

- Message presentation: all validation failures MOVEL the message from the
  ERR E-table (block at RPG lines 246-260; the 'O* T A B L E S' and '**'
  lines are the structural markers of the table section, not commented-out
  code) into the 60-char ERROR field shown red/high on row 20, then SETON the
  field lock indicator(s) and GOTO START. The message table holds 15 element
  slots but defines texts 01-11 only.
- Message inventory (verbatim): 01 "Payroll YYYYMM not allow for future
  month !"; 02 "Year/Month must be in YYYYMM format."; 03 "Printing Year /
  Month must not be blank !"; 04 "Please select by 'X' only."; 05
  "Licensee/Satellite Id From must be entered."; 06 "Licensee/Satellite Id
  To must be entered."; 07 "Licensee/Satellite Id not valid Id."; 08 "You
  are not authorised to access this Id.Pls check."; 09 "Licensee/Satellite
  Id To must >= Licensee/Satellite Id To." (misworded, see O3); 10 "Payroll/
  Royalty records not found, please check !"; 11 "Teacher# is not valid."
  (dead text, never referenced -- O4).
- Utility-supplied text: DAT506 places its own message ("Year MUST be
  within  and     ." with the configured years) directly into the ERROR
  field; SGM580's rejection presentation is its own (not staged here).
- Unchecked conditions: the MENUPRF and MENUCTL chains set indicator 99
  without testing it; the SFCMST chains at default time (lines 89-92) ignore
  misses (a defaulted id missing from the master simply shows no
  description); there is no file-status or program-status handling anywhere
  in the RPG.
- Controller: no monitoring around MENU16, SBMJOB or MSGJOBQ; a missing
  option 8228 row or an invalid queue surfaces as the system's own escape
  message or a silent default job queue, not as a designed message.
- Recovery: none needed and none present -- nothing is written by the module.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SFC809' (its own name -- no cross-naming quirk like the SPM865
pattern seen in some sibling modules). Failure = silent end.

Layer 2 (data scope): every entered id must have a matching SFRUAL row for
the user's internal number (resolved from MENUPRF, not from SGM580); both
range ends are checked on every accept. Because only the ends are checked
against SFRUAL, ids between the ends that the user is not authorized for are
not individually screened in the staged source -- whether the batch job
re-screens them is Unable to determine from source code.

Layer 3 (feature gate): the PDF e-mail option requires the requester to have
an e-mail address in SYSEMP (SGM670). The X flag itself is only syntax-checked
at accept; if indicator 18 is off the field is protected, so the gate is
enforced client-side only.

There is no encryption, ticket, or re-authorization for the submitted job;
job authority is plain IBM i object authority on SFC809JQ and the queue.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S680"] --> CLP["SFC809CL"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SFC809 interactive RPG"]
    RPG --> DAT508["DAT508 date with century"]
    RPG --> DAT507["DAT507 date conversion, twice"]
    RPG --> SGM670["SGM670 email presence check"]
    RPG --> SGM525["SGM525 date validity"]
    RPG --> DAT506["DAT506 year range"]
    CLP --> MENU16["MENU16 option 8228 lookup"]
    CLP -- "SBMJOB, asynchronous" --> JQ["SFC809JQ as job PAY_LIST, not staged"]
    CLP --> MSGJOBQ["MSGJOBQ queue announcement"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation"] --> CL["SFC809CL CL wrapper"]
    CL --> R["SFC809 interactive RPG"]
    CL --> U1["SGM580 access check"]
    CL --> U2["MENU16 option 8228"]
    CL --> U3["MSGJOBQ notification"]
    CL --> J["SBMJOB: SFC809JQ as job PAY_LIST, batch email, not staged"]
    R --> F1["SFC809FM display screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["MENUPRF user number"]
    R --> F4["SFRUAL licensee authorization"]
    R --> F5["SFCMST licensee master"]
    R --> F6["SFLPRD payroll period existence"]
    R --> U4["Date helpers: DAT508, DAT507, SGM525, DAT506"]
    R --> U5["SGM670 email presence via GLCNTL, MENUPRF, SYSEMP"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SFC809FM) with exactly two
  recognized commands (Cmd 01 Return, Cmd 07 Accept Print) and a
  conditional e-mail option block (indicator 18).
- Application logic: a single validated screen loop (SFC809) that turns user
  input into an accepted request (id range, month, PDF flag, outcome key);
  all data access is read-only existence/authorization checking.
- Orchestration: the CL wrapper owns the access gate (SGM580), the job queue
  resolution (option 8228 via MENU16), the immediate job submission
  (SBMJOB, job PAY_LIST), and the announcement (MSGJOBQ).
- Batch: the pay list production and the entire PDF e-mail delivery happen
  asynchronously in SFC809JQ (not staged): Unable to determine from source
  code.
- Lookup services: shared date utilities for header and validation; SGM670
  for e-mail presence; MENUCTL for the screen control lines.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.7 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single linear screen loop (260 staged lines,
  54 column-7 '*' comments, 0 column-7 '-' lines -- no commented-out code)
  with one screen, six file reads, five utility calls and thirteen checks.
  Complexity is low; the densest logic is the id-defaulting loop and the
  SFLPRD partial-key scan.
- The CL wrapper is the standard Yamaha listing-module pattern (SGM580 gate,
  MENU16 option 8228, SBMJOB, MSGJOBQ) with two local variations: the job
  name PAY_LIST and the purely immediate submission.

### 23.2 Notable Patterns and Defects

- O1 (MENUCTL chain populates the screen control lines): MENUCTL is OPENed,
  CHAINed under the literal key 1 with failure indicator 99 (not tested),
  and CLOSEd at start. The same-named CTLCTR (40A) and CTLSCR (78A) fields
  merge with the display fields and fill rows 1 and 21. The staged MENUCTL
  definition shows no key field; the chain key structure is Unable to
  determine from source code.
- O2 (Time area never filled): the program executes TIME TTIME (line 64)
  but the display file's row-2 time area is the named space TIME (line 23).
  No program field named TIME exists, so the value area never receives the
  clock time and displays blank on every pass. Cosmetic defect; as-coded.
- O3 (message 09 misworded): "Licensee/Satellite Id To must >= Licensee/
  Satellite Id To." -- the second "To" should read "From" (the test at line
  161 enforces Id To >= Id From). Verbatim in all listings.
- O4 (dead message 11): "Teacher# is not valid." is defined at table slot 11
  but never referenced by any calculation line; this screen has no teacher
  number field. Slots 12-15 of the 15-slot ERR table are likewise unused.
- O5 (validations run on every keypress): the accept-key test sits at line
  238, after all thirteen checks; only the KA (cancel) branch precedes them.
  A plain Enter on an invalid screen therefore raises errors even though the
  user did not request acceptance, and a plain Enter on a fully valid screen
  still re-displays.
- O6 (job name differs from program name): SBMJOB names the job PAY_LIST
  while MSGJOBQ announces 'SFC809JQ'; operational searches must know both
  names. Sibling modules in this batch typically name the job after the
  program.
- O7 (no submission error handling): no monmsg, no return-code checks for
  MENU16 or SBMJOB; the user learns of trouble only via system messages or
  the absence of output.
- O8 (identity resolved twice, differently): the controller authenticates
  via SGM580 but does not pass its internal user number (&INNBR) to the
  screen; SFC809 re-resolves INUSR# from MENUPRF by job user. A user present
  in the school user world but absent from MENUPRF gets user number 0 and
  then normally fails the SFRUAL checks with message 08 (whether SFRUAL
  might contain user-0 rows is Unable to determine from source code).
- O9 (uninitialized CLP parameters): &FIDFR, &FIDTO, &PYYMM and &PDF are
  passed to SFC809 without initialization; the RPG re-zeroes the ids and
  descriptions at start (lines 74-77), so the effective initial state is
  ids 0, month 0, flag blank (CLP char variables default to blanks).
- O10 (YYYYMM wording vs six-digit field): the screen label and messages
  speak of YYYYMM; the field is 6Y0 and the program treats it as
  year-with-century plus two-digit month (it builds TEMDAT = value * 100 +
  01 as an eight-digit YYYYMMDD-style date, converts, and validates). The
  behaviour is coherent for years 2000-2099; the wording is as-shipped.
- O11 (comment/wording slips): the comment at line 161 reads "Validate
  Licensee Id From >= Licensee To" although the code enforces To >= From;
  the ENDIF comment at line 206 says "WFRMTH<>0" although the matching IF
  tests WYYMM -- residual wording from a template program.
- O12 (unused SDS fields): QPROG, QPARMS and QJOBN are declared in the SDS
  but never referenced; only QUSER is used.
- O13 (unused PRINT attribute): SFC809FM declares PRINT at file level, but
  no output specification in the staged program uses it; the message-table
  block (lines 246-260) is an E-table section, not print output.
- O14 (client-side only gate): the WPDF protection under N18 is the only
  enforcement of the e-mail-option rule inside the staged code; the flag
  value travelling with the job is not re-validated against the user's
  e-mail status after the initial SETON 18.
- O15 (staged-file marker bytes): 26 non-ASCII bytes in SFC809.RPG (0x9A in
  column 5 on 24 lines; 0x98 in column 1 on lines 103 and 242) and one in
  SFC809FM.DSPF (line 6, column 5) are legacy SEU change marks in the
  sequence-number/comment-marker area (columns 1-6). Per the fixed-format
  rule they do not make any line a comment: all lines remain active code.
  Appendix B shows them as '~' to keep this document ASCII-only.
- O16 (indicator hygiene): MOVEA '000000' *IN,21 clears indicators 21-26
  after every EXFMT; 25-26 are never used. Indicator 18 (e-mail gate) is set
  once at program start and never re-checked during the session.
- O17 (existence-scan semantics): because the SFLPRD loop exits on the first
  SFLLID above Id To without setting indicator 11, a month that has payroll
  rows only outside the requested id range produces ERR,10 -- which is the
  intended "nothing to print in this range" meaning, worth stating because
  the message text says only "records not found".

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC809CL | Program access check ('SCH', minimum level 1, 'SFC809') | Available (staged, _SUBPROGRAMS -- real content) |
| SFC809CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SFC809 | SFC809CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| DAT508 | SFC809 | Screen date with century | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| DAT507 | SFC809 (x2) | Date format conversion | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| SGM670 | SFC809 | E-mail presence check for the signed-in user | Available (staged, _SUBPROGRAMS -- real content) |
| SGM525 | SFC809 | Calendar date validity (DDMMYYYY) | Available (staged, _SUBPROGRAMS) |
| DAT506 | SFC809 | Year-range validation with its own message | Available (staged, _SUBPROGRAMS) |
| MENU16 | SFC809CL | Option 8228 lookup (job queue alpha value) | Available (staged, SST930 module folder) |
| SFC809JQ | SFC809CL (SBMJOB) | Batch pay list + PDF e-mail delivery job (PAY_LIST) | Not found |
| MSGJOBQ | SFC809CL | Job-queued announcement | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DATCHG | DAT508 (second level) | Date format conversion | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC809FM | SFC809 | Selection screen (display file) | Available (SCSRC) -- staged with this module |
| SFCMST | SFC809 | Licensee/satellite master | Not found (definition not staged; family-wide usage in SFC modules) |
| SFRUAL | SFC809 | Licensee user access list | Not found (definition not staged; family-wide usage in SFC modules) |
| SFLPRD | SFC809 | Licensee monthly payroll/royalty period file | Not found (definition not staged) |
| MENUPRF | SFC809, SGM670 | User profile / user number | Available (CTLSRC); definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC809 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 | Option 8228 | Available; definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| SYSEMP | SGM670 | Employee master (EMPMAL) | Not found (definition not staged) |
| GLCNTL | SGM670 | Company control (company number) | Available; definition staged (GLCNTL.pf in _SUBPROGRAMS) |
| INVDAT | DAT508 | Internal date source of DAT508 | Not found (definition not staged) |
| OPTIONX | DAT506 | Year-range option rows (9911/9912) | Not found (definition not staged) |

### A.3 Not-found summary

SFC809JQ (the batch e-mail/list job -- the other half of this module),
DATCHG (placeholder only), and the file definitions SFCMST, SFRUAL, SFLPRD,
SYSEMP, INVDAT and OPTIONX. Everything else this module calls is staged with
real content.

## Appendix B: Source Code Listing

Staged folder: 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email.
Legacy SEU change-mark bytes (non-ASCII, columns 1-6) are displayed as '~'
so that this document stays ASCII-only; every other byte is reproduced as
staged, including its trailing blanks.

### B.1 SFC809CL.CLP (67 lines)

```
/*===================================================================*/
/* Date    Name    Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC809')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PYYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PYYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PDF) TYPE(*CHAR) LEN(1)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SFC809) PARM(&FIDFR &FIDTO &PYYMM +
                         &PDF &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&PYYMMC) VALUE(&PYYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)

             SBMJOB     CMD(CALL PGM(SFC809JQ) PARM(&FIDFRC &FIDTOC +
                          &PYYMMC &PDF)) JOB(PAY_LIST) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SFC809JQ')

 END:        ENDPGM
```

### B.2 SFC809.RPG (260 lines)

```
    ~H*****************************************************************
    ~H*  PROGRAM NAME  :  SFC809                                      *
    ~H*  DATE WRITTEN  :  15/04/2020                                  *
    ~H*  WRITTEN BY    :  TAYLH                                       *
    ~H*  DESCRIPTION   :  Licensee/Satellite Teacher Payroll Listing  *
    ~H*---------------------------------------------------------------*
    ~H* Date    Name   Description                                    *
    ~H*---------------------------------------------------------------*
     FSFC809FMCF  E                    WORKSTN
     FSFCMST  IF  E           K        DISK
     FSFRUAL  IF  E           K        DISK
     FMENUPRF IF  E           K        DISK
     FSFLPRD  IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
    ~F*****************************************************************
    ~F******Calculation Specifications*********************************
    ~F*****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    ~E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    ~I***** Input Specification ***************************************
    ~I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     C*
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           WFIDFR  30
     C                     PARM           WFIDTO  30
     C                     PARM           WYYMM   60
     C                     PARM           WPDF    1
     C                     PARM           XCMDKY  2
     C*
     C           KUAL1     KLIST
     C                     KFLD           INUSR#
     C                     KFLD           WFIDFR
     C*
     C           KUAL2     KLIST
     C                     KFLD           INUSR#
     C                     KFLD           WFIDTO
     C*
     C           KLPRD     KLIST
     C                     KFLD           WYYMM
     C                     KFLD           WFIDFR
     C*
     C           QUSER     CHAINMENUPRF              99
     C   99                Z-ADD0         INUSR#
     C  N99                Z-ADDMENUSR    INUSR#  50
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
    ~C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DAT508'
     C                     PARM           SCDATE  80       With Century
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     MOVELCURDTE    CURYM   60
     C                     Z-ADD0         WFIDFR
     C                     Z-ADD0         WFIDTO
     C                     MOVEL*BLANK    WFRDSC
     C                     MOVEL*BLANK    WTODSC
     C           INUSR#    IFNE 0
     C           INUSR#    SETLLSFRUAL
     C           INUSR#    READESFRUAL                   98
     C           *IN98     DOWEQ'0'
     C           WFIDFR    IFEQ 0
     C                     Z-ADDSFULID    WFIDFR
     C                     ENDIF
     C                     Z-ADDSFULID    WFIDTO
     C           INUSR#    READESFRUAL                   98
     C                     ENDDO
     C*
     C           WFIDFR    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WFRDSC
     C           WFIDTO    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WTODSC
     C                     ENDIF                           INUSR#<>0
      *
     C                     SETOF                     18
     C                     MOVE *BLANKS   QDWNYN  1
     C                     CALL 'SGM670'
     C                     PARM           QDWNYN
     C           QDWNYN    IFEQ 'Y'
     C                     SETON                     18
     C                     ENDIF
     C*
~    C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
    ~C* Cmd 01 = Return
     C   KA                DO
     C                     MOVE 'KA'      XCMDKY
     C                     GOTO END
     C                     ENDDO                           KA
     C*
    ~C* Validate Frachise/Licensee Id from
     C           WFIDFR    IFEQ 0
     C                     MOVELERR,05    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ELSE
     C           KUAL1     CHAINSFRUAL               98
     C   98                DO
     C                     MOVELERR,08    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C           WFIDFR    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WFRDSC
     C   98                DO
     C                     MOVEL*BLANK    WFRDSC
     C                     MOVELERR,07    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
    ~C* Validate Frachise/Licensee Id to
     C           WFIDTO    IFEQ 0
     C                     MOVELERR,06    ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ELSE
     C           KUAL2     CHAINSFRUAL               98
     C   98                DO
     C                     MOVELERR,08    ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDDO
     C*
     C           WFIDTO    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WTODSC
     C   98                DO
     C                     MOVEL*BLANK    WTODSC
     C                     MOVELERR,07    ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
    ~C* Validate Licensee Id From >= Licensee To
     C           WFIDTO    IFLT WFIDFR
     C                     MOVELERR,09    ERROR
     C                     SETON                     2324
     C                     GOTO START
     C                     ENDIF
    ~C*
    ~C* Validate Generate Yr/Mth
     C           WYYMM     IFEQ *ZERO
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDWYYMM     TEMMM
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
     C                     ENDIF                           WFRMTH<>0
     C*
     C           WYYMM     IFGT CURYM
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           WPDF      IFNE *BLANK
     C           WPDF      ANDNE'X'
     C                     MOVELERR,4     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C*
     C                     SETOF                     11
     C           KLPRD     SETLLSFLPRD
     C           WYYMM     READESFLPRD                   98
     C           *IN98     DOWEQ'0'
     C           SFLLID    IFGT WFIDTO
     C                     GOTO ENDPRD
     C                     ENDIF
     C                     SETON                     11
     C           WYYMM     READESFLPRD                   98
     C                     ENDDO
     C           ENDPRD    TAG
     C  N11                DO
     C                     MOVELERR,10    ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C  NKG                GOTO START
     C*                                                                -----
     C                     MOVE 'KG'      XCMDKY
     C*                                                                -----
~    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*
     O* T A B L E S
     O*=====================================================================
**
           Payroll YYYYMM not allow for future month !      01
            Year/Month must be in YYYYMM format.            02
          Printing Year / Month must not be blank !         03
               Please select by 'X' only.                   04
 Licensee/Satellite Id From must be entered.                05
 Licensee/Satellite Id To must be entered.                  06
 Licensee/Satellite Id not valid Id.                        07
 You are not authorised to access this Id.Pls check.        08
 Licensee/Satellite Id To must >= Licensee/Satellite Id To. 09
     Payroll/Royalty records not found, please check !      10
 Teacher# is not valid.                                     11
    ~ *****************************************************************
```

### B.3 SFC809FM.DSPF (72 lines)

```
     A*%%TS  SD  20200715  133423  TAYLH       REL-V7R3M0  5770-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    ~A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20200415  112341  TAYLH       REL-V7R3M0  5770-WDS
     A                                      CF01
     A                                      CF07
     A                                  1  3'SFC809'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18' Licensee/Satellite Teacher Payrol-
     A                                      l List'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 07 = Accept Print'
     A                                      COLOR(RED)
     A            SCDATE         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  7 18'Id From.....:'
     A                                      COLOR(WHT)
     A            WFIDFR         3Y 0B  7 32
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            WFRDSC        40A  O  7 36
     A            WFIDTO         3Y 0B  9 32
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            WTODSC        40A  O  9 36
     A                                 11 18'Teacher Payroll YYYYMM.:'
     A                                      COLOR(WHT)
     A            WYYMM          6Y 0B 11 43EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A  18                             13 18'Additional Feature:'
     A  18                                  DSPATR(UL)
     A                                      COLOR(YLW)
     A  18        WPDF           1A  B 14 18
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A  18                                  DSPATR(UL)
     A N18                                  DSPATR(PR)
     A N18                                  COLOR(BLU)
     A  18                                  COLOR(TRQ)
     A  18                             14 21'To receive report in PDF format th-
     A                                      rough E-mail attachment'
     A                                      COLOR(PNK)
     A                                  9 18'Id To.......:'
     A                                      COLOR(WHT)
     A  18                             15 21'To both sender and Teacher who has-
     A                                       email address'
     A                                      COLOR(PNK)
```

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 260 lines, 54 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SFC809CL | Outbound call | Program access check ('SCH', minimum level 1, 'SFC809') |
| SFC809 | SFC809CL | Outbound call | Interactive entry program (this module) |
| MENU16 | SFC809CL | Outbound call | Option 8228 job-queue lookup |
| MSGJOBQ | SFC809CL | Outbound call | Job-queued announcement ('SFC809JQ') |
| SFC809JQ | SFC809CL | SBMJOB (asynchronous) | Submitted as job PAY_LIST on the option-8228 queue; parameters: id-from, id-to, year/month, PDF flag (all character). Program Not found in staging |
| DAT508 | SFC809 | Outbound call | Screen date with century |
| DAT507 | SFC809 (x2) | Outbound call | Date format conversions |
| SGM670 | SFC809 | Outbound call | E-mail presence check (gates the PDF option) |
| SGM525 | SFC809 | Outbound call | Calendar validity of the derived first-of-month date |
| DAT506 | SFC809 | Outbound call | Year-range validation; supplies its own message text |

### D.2 File I/O

| File | Program(s) | Access |
|---|---|---|
| SFC809FM | SFC809 | EXFMT SCRN1 |
| MENUPRF | SFC809 | CHAIN (job user) |
| MENUCTL | SFC809 | OPEN / CHAIN (key 1) / CLOSE at start |
| SFRUAL | SFC809 | SETLL+READE (user number); CHAIN (user number, id) x2 |
| SFCMST | SFC809 | CHAIN (id) x2 at default time, x2 at validation time |
| SFLPRD | SFC809 | SETLL (month, id-from) + partial-key READE scan |

Total CALL statements traced: 5 in SFC809CL (SGM580, SFC809, MENU16,
MSGJOBQ, plus the SBMJOB-carried CALL of SFC809JQ), 5 in SFC809 (DAT508,
DAT507, SGM670, SGM525, DAT506), plus 1 further DAT507 call in SFC809
(DAT507 is called twice).

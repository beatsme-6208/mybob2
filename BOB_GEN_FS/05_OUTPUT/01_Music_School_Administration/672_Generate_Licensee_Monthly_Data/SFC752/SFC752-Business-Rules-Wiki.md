# Generate Licensee Monthly Data
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S672 | Primary Program: SFC752 | Controller: SFC752CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Generate
Licensee Monthly Data** module (menu S672). The module is a request panel: the
authorised user names a range of licensee/satellite identifiers and one
year/month, the system checks that the month has not already been produced for
any licensee in that range, and on acceptance (F7) the controller submits the
batch generation job **SFC751**.

The generation itself lives entirely in SFC751, whose source is **not staged**.
Every physical file this module touches is input-only, so what SFC752 governs is
the selection, the entitlement check, the duplicate ("already processed")
checks and the job-submission contract -- not the data.

Content is derived strictly from the staged source:

- `SFC752CL.CLP` (controller, 73 lines)
- `SFC752.RPG` (selection panel, 289 lines; 60 column-7 comment lines, 0
  column-7 change markers)
- `SFC752FM.DSPF` (display file, 69 lines, 1 record format: SCRN1)
- Staged shared members consulted for call contracts only: `SGM580.RPG`
  (authorisation), `DAT506.RPG`, `DAT507.RPG`, `DAT508.RPG`, `SGM525.RPG`
  (date services), `MENUCTL.PF`, `SGMTRD.PF` (file layouts)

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

Licensee and satellite (franchised) music schools have their monthly teacher
payroll and royalty figures derived centrally from Yamaha's own transaction
data. That derivation is a monthly batch process, and this module is the
operator's front door to it:

- **Who**: a head-office (franchisor) user with an entry in the licensee access
  list -- the same user later runs "Licensee Monthly Data Entry" (S673),
  "Process Licensee Monthly Data" (S674) and the licensee report family.
- **What is asked for**: a **Licensee/Satellite Id From** and **Id To** (1-999,
  zero-suppressed on screen) plus a **Generate Year/Month** (yyyymm).
- **What happens**: the request is validated, checked against the "already
  produced" registers, and then a batch job named **SFC751** is submitted with
  the range and the month. The panel itself writes nothing.
- **What the user sees back**: the standard "job submitted" confirmation
  message naming job SFC751. The produced figures appear later, through the
  entry/process/report modules of the same family.

The panel is a single 24x80 green screen (SCRN1). It shows the application date
and clock, the licensee/satellite descriptions next to the two id fields, and a
red error line. Only two keys exist: **F1 = Return** (cancel) and **F7 =
Accept**; the on-screen legend is the legacy "Cmd 01= Return" / "Cmd 07=
Accept".

The year/month shown when the panel first opens is **not** simply the current
month: it is driven by the **Teacher Payroll/Royalty Processing Day** of the
current month (file SGMTRD) -- before that day the current month is offered, on
or after it the **next** month is offered. That default then collides with the
panel's own "no future month" rule (V11), so from the processing day onwards
the value the system offers is a value the system refuses. See BR-10, BR-12 and
section 11.

## 2. How to Access This Module

The module is reached from the licensee/satellite (franchisor) menu as option
**S672** (exact menu number and menu file: Unable to determine from source
code.). The menu calls the controller `SFC752CL`.

**Authorization call: SGM580 (the family standard).** `SFC752CL` retrieves the
signed-on user profile (`RTVUSRPRF`) and calls

```
CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
```

with `&PRGNM = 'SFC752'` (SFC752CL.CLP line 13) -- the same program id as the
panel itself, so **no cross-naming quirk** exists here (compare SGM664CL, which
passes PRGNM='SWS556'). Other parameters: user group **'SCH'** (school/franchisor
user), minimum access level **1**, and the returned internal user number
`&INNBR`, which is the key the panel uses for the licensee access list. If the
returned cancel code is not 'OK' the controller ends immediately and nothing is
submitted (SFC752CL.CLP lines 38-41); the diagnostic the user sees comes from
SGM580's own screen, not from this module.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchisor operations user, I want to start the monthly data
  generation for a block of licensees/satellites for one year/month.
- **US-02** As a franchisor operations user, I want the id range to default to
  exactly the licensees I am responsible for, with their names shown.
- **US-03** As a franchisor operations user, I want the right month to be
  offered automatically based on where we are in the payroll/royalty cycle.
- **US-04** As a finance controller, I want the system to refuse a month that
  has already been generated, so figures are never double-produced.
- **US-05** As an internal auditor, I want the request limited to the licensee
  ids my user is entitled to.
- **US-06** As an operator, I want to leave the panel without starting anything
  if I got it wrong.

## 4. Business Rules

### BR-01 -- Entry is gated by the shared school-user authorisation program

`SFC752CL` calls `SGM580` with user group 'SCH', `MINLVL = 1` and
`PRGNM = 'SFC752'` (SFC752CL.CLP lines 7, 13, 38-40). Inside SGM580 the profile
must exist in the user master (MENUPRF), in the school-user file (SCHUSR), must
have a default access level (SCHUAL) and must meet either the program's access
level (SCHPAL record for 'SFC752') or the minimum level. Any failure returns a
cancel code other than 'OK' and the controller exits at once -- no panel, no
job (line 41).

### BR-02 -- The user number, not the profile, drives the licensee scope

SGM580 returns the internal 5-digit user number in `&INNBR`; that number is the
first parameter handed to the panel (`CALL PGM(SFC752) PARM(&INNBR &KEY1 &FIDFR
&FIDTO &YYMM)`, line 46-47) and becomes `INNUMB` in the RPG. `INNUMB` is the
key into the licensee access list SFRUAL -- it is what ties a screen range to a
person.

### BR-03 -- The panel returns one of exactly two command keys

The RPG returns `CMDKEY` = 'KA' when F1 is pressed (lines 125-128) or 'KG' after
a clean F7 (line 267). The controller only tests for 'KA' and exits on it
(line 49); every other return value (in practice only 'KG') falls through to
the submit block.

### BR-04 -- The real work is an out-of-job batch run

`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &ACTYMC &YYMMC)) JOB(SFC751)`
(SFC752CL.CLP lines 68-69), followed by `CALL PGM(MSGJOBQ) PARM('SFC751')`
(line 71) for the on-screen confirmation. Nothing is scheduled: there is no
SCDDATE/SCDTIME anywhere in this controller, so the job is released as soon as
F7 is accepted. Every file read by the panel is input-only (`IF` file specs,
SFC752.RPG lines 13-19) -- this module creates no data of its own.

### BR-05 -- The job-queue lookup is performed and then ignored

The controller reads control option **8228** through `MENU16` and stores the
returned value in `&JOBQ` (lines 53-58), but the `SBMJOB` command carries no
`JOBQ()` keyword (lines 68-69). The job therefore goes to the submitting job's
own job queue and the 8228 lookup is dead code (see section 11; compare the
report-controller family, e.g. SPM122CL, which does pass `JOBQ(&RUNQ)`).

### BR-06 -- The submitted job carries four character parameters

`&FIDFRC` (id from), `&FIDTOC` (id to), `&ACTYMC` ("actual" year/month) and
`&YYMMC` (generate year/month). `&ACTYMC` is loaded from `&YYMM`, the same value
as `&YYMMC` (lines 61-62): the licensee panel has no separate "actual month"
input, so the third parameter is always a duplicate of the fourth. What SFC751
does with the four parameters is "Unable to determine from source code."
(SFC751 is not staged.)

### BR-07 -- The id range defaults to the user's own access list

At panel start the range is zeroed, then -- if the user number is not 0 -- the
program reads every SFRUAL record for that user (`INNUMB SETLL SFRUAL` /
`READE SFRUAL`, lines 103-112). The **first** row read sets "From"; **every**
row overwrites "To", so after the loop From = the lowest id and To = the
highest id of the user's entitlement. Both descriptions are then fetched from
the licensee master SFCMST (lines 114-117). A user with no SFRUAL rows gets a
blank (zero) range and must type both ids -- which BR-09 will then reject.

### BR-08 -- An id that is unknown to the licensee master is rejected

For each endpoint the program chains SFCMST; a miss clears the description and
shows ERR,13 "Licensee/Satellite Id not valid Id." with the field rolled up
(lines 142-149 for From, 165-172 for To).

### BR-09 -- Each endpoint must be in the user's access list

The keyed list KUAL1 (user number + From) and KUAL2 (user number + To) are
chained against SFRUAL (lines 136, 158); a miss shows ERR,14 "You are not
authorised to access this Id.Pls check." Blank endpoints give ERR,11 / ERR,12
first (lines 131-134, 153-156). Only the two endpoints are checked -- the ids
lying between them are not (see BR-11 and section 11).

### BR-10 -- The month default follows the payroll/royalty processing day

The current date is fetched with century (DAT508 -> SCDATE) and split into the
current `YYYYMM` (`CURYM`) and day-of-month (`DAY`) (lines 67-79). The program
chains SGMTRD for the current `YYYYMM` and takes `SGMPRD`, the **payroll
processing day** (lines 81-82). The default month is then:

- `YYMM = CURYM` (line 89), and
- `YYMM = CURYM` (line 89), and
- if `DAY >= PDAY`: `YYMM = CURYM + 1` (line 92), after which the December case
  is repaired: `MOVE YYMM MTH 2 0` (line 93) keeps only the two low-order
  digits -- `MTH` is the month part -- and when that exceeds 12 (i.e. the
  addition rolled 202612 up to 202613) `+ 88` turns `202613` into `202701`,
  January of the next year (lines 94-96).

The royalty processing day (`SGMRYD`, which the same SGMTRD record holds) is
never read -- only the payroll day drives the default (see section 11).

### BR-11 -- A missing processing-day setup is a warning, not a block

If SGMTRD has no record for the current month, the operator is shown ERR,10
"TeacherPayroll/Royalty Processing Day not being set up !" and the month field
is highlighted with the cursor placed on it (indicator 21) on the next display
(lines 83-87). The run is not blocked: the test is done once, before the panel
loop, and the (still zero) processing day makes `DAY >= PDAY` permanently true,
so the default month always becomes next month -- which V11 then refuses (see
BR-10, BR-12 and section 11 item 2).

### BR-12 -- The year/month must be real and never in the future

The entered `YYMM` is required (ERR,1), is turned into the first day of that
month, converted with `DAT507` and calendar-checked with `SGM525` (else ERR,6
"Year/Month must be in YYYYMM format."), year-range-checked with `DAT506`
(whose own "Year MUST be within yyyy and yyyy." text is written straight into
the error line) and finally compared with the current month: `YYMM > CURYM`
gives ERR,7 "Year/Month must not be for FUTURE month !" (lines 182-226).

### BR-13 -- A month already generated for ANY licensee in the range is refused

Two read-back checks run after the field validations:

1. `SFLPRD` (the licensee year/month register) is scanned from `YYMM`
   (`SETLL`/`READE`); any row whose licensee id `SFLLID` falls inside
   [From, To] sets the "found" flag, and the panel shows ERR,8 "Licensee Yr/Mth
   data had already processed, please check !" (lines 230-247).
2. `SFRDTL` (the generated monthly detail file) is scanned the same way; a row
   with `SFRLID` inside the range (and `SFRAYM = YYMM`) gives ERR,9 "Records for
   the Year/Month had been created, pls check !" (lines 249-263).

Both are all-or-nothing: one hit anywhere in the range rejects the whole
request; there is no "skip the ones already done" option (see section 11).

### BR-14 -- Only F7 releases the job

After every check passes, `NKG GOTO START` (line 265) sends the user back to the
panel unless F7 (Cmd 07) was pressed. Pressing Enter on a fully valid panel
therefore re-displays the same screen and starts nothing; F7 sets the return
key 'KG' (line 267).

### BR-15 -- F1 cancels with nothing to undo

F1 (Cmd 01) sets the key 'KA' and returns (lines 125-128); the controller
exits at line 49 without submitting. Because the panel writes nothing, cancel
leaves no residue -- unlike the WRKDLC-based report controllers of the same
family, there is no work member to clean up here.

### BR-16 -- Screen identity and clock come from shared sources

The header/footer captions are `MENUCTL` record 1 (chained at line 55; CTLCTR
at row 1, CTLSCR at row 21 of SCRN1). The date shown is the application date
with century, returned by `DAT508` into SCDATE (line 67-68); the clock is
printed by the display file's own TIME keyword (SFC752FM.DSPF line 34). The
program's own copies of the system date/time (`QDATE` from DATGET, `XDATE`,
`XCENT`, `TTIME`) are computed and never used.

### BR-17 -- Errors are shown on one line and the cursor is placed on the field

A failing check moves one 60-character ERR E-list text into the red ERROR line
(row 20, col 11) and sets that field's error indicator -- 21 for Generate
Year/Month, 22 for Id From, 23 for Id To (both 22 and 23 for the range rule).
On the display file those indicators only turn on reverse image plus
cursor-position-cancel for the field (DSPATR(RI) + DSPATR(PC), SFC752FM.DSPF
lines 48-49, 52-53, 64-65) -- there is no Bypass/ERP keyword, so the field is
highlighted, not skipped -- then `GOTO START` re-displays (e.g. lines 132-134).
Indicators 21-27 are reset on every pass (`MOVEA '0000000' *IN,21`, line 122).

### BR-18 -- The user's only positive feedback is the job-submitted message

`CALL PGM(MSGJOBQ) PARM('SFC751')` (line 71) displays the standard confirmation
naming the submitted job. MSGJOBQ's source is not staged (it is a shared CTLSRC
utility), so the exact wording is "Unable to determine from source code."; the
panel shows nothing else after acceptance because it has already ended.

### BR-19 -- Only F1 and F7 exist as keys

The display file enables `CF07` and `CF01` only (SFC752FM.DSPF lines 15-16) and
the program tests only *INKA and *INGK. Any other function key is not captured.
The screen legend "Cmd 01= Return" and "Cmd 07= Accept" therefore means F1 and
F7.

## 5. Process Flow

1. Menu option S672 calls `SFC752CL`; `RTVUSRPRF` + `SGM580` (PRGNM 'SFC752',
   MINLVL 1) authorise the user and return the internal user number.
2. `SFC752` reads MENUCTL (captions), DAT508 (date with century), DAT507
   (current YYYYMM and day), SGMTRD (payroll processing day) and computes the
   default year/month.
3. The licensee access list SFRUAL seeds Id From / Id To; SFCMST fills both
   descriptions. Panel SCRN1 is displayed.
4. Each pass validates: Id From (required, entitled, valid), Id To (required,
   entitled, valid), To >= From, year/month (required, real, in range, not
   future), then the two "already produced" scans (SFLPRD, SFRDTL).
5. F1 returns 'KA' -> the controller ends, nothing submitted. Any key other
   than F7 returns to the panel.
6. F7 returns 'KG' -> the controller resolves option 8228 (unused), converts
   the values to character and submits `SFC751` (JOB SFC751), then confirms via
   `MSGJOBQ`.

```mermaid
flowchart TD
  A[Menu S672] --> B[Controller SFC752CL]
  B --> C[SGM580 authorise PRGNM SFC752 group SCH MINLVL 1]
  C --> D{Cancel code OK}
  D -->|no| E[End no panel no job]
  D -->|yes| F[Panel SFC752 MENUCTL date processing day month default]
  F --> G[SFRUAL seeds Id From and Id To SFCMST fills descriptions]
  G --> H[Display SCRN1]
  H --> I{Key}
  I -->|F1 return| J[Return key KA]
  J --> K[Controller ends nothing submitted]
  I -->|Enter| L{Ids range month and duplicate checks pass}
  L -->|no error line plus bypass| H
  L -->|yes| H
  I -->|F7 accept and all checks pass| M[Return key KG]
  M --> N[MENU16 option 8228 result not used]
  N --> O[SBMJOB SFC751 id from id to actym yymm]
  O --> P[MSGJOBQ confirm job SFC751]
```

## 6. Validation Rules

| # | Field / condition | Rule (source) | Message / indicator |
|---|---|---|---|
| V0 | start-up | SGMTRD record must exist for the current YYYYMM | ERR,10 / 21 (once, before the loop) |
| V1 | Id From | must not be 0 | ERR,11 / 22 |
| V2 | Id From | (user no + Id From) must exist in SFRUAL | ERR,14 / 22 |
| V3 | Id From | must exist in SFCMST (else description cleared) | ERR,13 / 22 |
| V4 | Id To | must not be 0 | ERR,12 / 23 |
| V5 | Id To | (user no + Id To) must exist in SFRUAL | ERR,14 / 23 |
| V6 | Id To | must exist in SFCMST | ERR,13 / 23 |
| V7 | range | Id To must be >= Id From | ERR,15 / 22 and 23 |
| V8 | Year/Month | must not be zero | ERR,1 / 21 |
| V9 | Year/Month | YYMM + day 01 must be a real date (DAT507 + SGM525) | ERR,6 / 21 |
| V10 | Year/Month | year inside the OPTIONS-defined range (DAT506) | DAT506 text in ERROR / 21 |
| V11 | Year/Month | must not be later than the current month | ERR,7 / 21 |
| V12 | duplicate | no SFLPRD row for YYMM with SFLLID inside the range | ERR,8 / 21 |
| V13 | duplicate | no SFRDTL row for YYMM with SFRLID inside the range | ERR,9 / 21 |
| V14 | release | only F7 (Cmd 07) leaves the panel on the accept path | n/a |

## 7. Data Entities

| Entity | File | Access here | Role |
|---|---|---|---|
| Licensee/satellite master | SFCMST | read, keyed CHAIN by id | proves the id exists; supplies the 40-char description (SFFRDS) |
| User licensee access list | SFRUAL | read, SETLL/READE and keyed CHAIN | which licensee ids this user number may use |
| Licensee year/month register | SFLPRD | read, SETLL/READE on the year/month | a row for an id + month means "already processed" |
| Generated monthly detail | SFRDTL | read, SETLL/READE on the year/month | generated detail rows for an id + month |
| Payroll/royalty processing dates | SGMTRD | read, CHAIN by YYYYMM | SGMPRD = payroll processing day of month |
| Menu control | MENUCTL | read, CHAIN record 1 | caption lines CTLCTR / CTLSCR |
| System option | OPTIONS (via MENU16) | read via MENU16, option 8228 | intended job queue -- value never applied |
| Screen file | SFC752FM | EXFMT | SCRN1 (display file, not a business entity) |

This module **writes nothing**. Who creates the SFLPRD / SFRDTL rows it checks:
"Unable to determine from source code." (SFC751 is not staged.)

## 8. External Interfaces

| Interface | Mechanism | Purpose |
|---|---|---|
| SFC751 (job SFC751) | SBMJOB from SFC752CL | the monthly-data generation job -- **not staged** |
| SGM580 | CALL (from CLP) | authorisation; returns user number, access level, cancel code |
| MENU16 | CALL (from CLP) | control option 8228 (job queue) -- result unused |
| MSGJOBQ | CALL (from CLP) | "job submitted" confirmation naming SFC751 |
| DAT508 | CALL (RPG) | application date with century (DDMMYYYY) into SCDATE |
| DAT507 | CALL (RPG) | date format conversion DMY <-> YMD |
| SGM525 | CALL (RPG) | day/month/year validity flag for the built date |
| DAT506 | CALL (RPG) | year-range check; supplies its own 34-char message |
| DATGET | CALL (RPG) | system date service -- result discarded (staged copy is a stub) |

## 9. Security and Authorization

- **Entry gate**: SGM580 (group 'SCH', MINLVL 1, PRGNM 'SFC752'). Access level
  is judged against the SCHPAL record for 'SFC752' if one exists, otherwise
  against MINLVL 1; the user must also exist in MENUPRF / SCHUSR and have a
  default access level in SCHUAL. Failing any of this, the run ends before the
  panel is shown.
- **Data gate**: SFRUAL maps the internal user number to licensee/satellite ids.
  It is used both to default the range (BR-07) and to authorise each endpoint
  (BR-09). The internal user number -- not the AS/400 profile -- is the
  join key.
- **Endpoint-only gap**: ids strictly between From and To are never
  authority-checked. A user entitled to ids 100 and 300 only can submit
  100-300, which covers every id in between. Whether SFC751 re-checks each id
  is "Unable to determine from source code." (see section 11).
- **Object authority**: as always, QSYS object authority on SFC752CL, SFC752,
  SFC752FM and the physical files is the underlying enforcement layer.
- **Direct CALL risk**: calling SFC752 without the controller leaves `INNUMB`
  zero, so the access-list defaults and every endpoint check fail with ERR,14
  -- the panel is only usable through SFC752CL.

## 10. Error Messages

E-list ERR: 20 fields x 60 characters; the source table (SFC752.RPG lines
274-289) supplies 15 entries; entries 16-20 are unused. Each entry is stored
left-padded in its 60-character field, which is what centres the text on the
error line; the two-digit numbers in the source margin are the entry labels.

| Ref | Text (trimmed from source) | Where used |
|---|---|---|
| ERR,1 | Licensee Data Yr/Mth cannot be blank ! | YYMM = 0 |
| ERR,2 | Invalid Run at Date entered. | **never referenced (dead)** |
| ERR,3 | Run at Date cannot be before Current Date. | **never referenced (dead)** |
| ERR,4 | Run at Time can only be 0 if the Run at Date is blank. | **never referenced (dead)** |
| ERR,5 | Invalid Run at Time entered. | **never referenced (dead)** |
| ERR,6 | Year/Month must be in YYYYMM format. | SGM525 rejects the built date |
| ERR,7 | Year/Month must not be for FUTURE month ! | YYMM > current month |
| ERR,8 | Licensee Yr/Mth data had already processed, please check ! | SFLPRD scan hit |
| ERR,9 | Records for the Year/Month had been created, pls check ! | SFRDTL scan hit |
| ERR,10 | TeacherPayroll/Royalty Processing Day not being set up ! | SGMTRD has no record for the current month |
| ERR,11 | Licensee/Satellite Id From must be entered. | From = 0 |
| ERR,12 | Licensee/Satellite Id To must be entered. | To = 0 |
| ERR,13 | Licensee/Satellite Id not valid Id. | SFCMST chain miss |
| ERR,14 | You are not authorised to access this Id.Pls check. | SFRUAL chain miss |
| ERR,15 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. | To < From (text typo: the second "To" should read "From") |

`DAT506` may additionally overwrite the error line with its own text ("Year
MUST be within yyyy and yyyy.").

## 11. Known Gaps and Business Risks

1. **SFC751 not staged** -- what the generation job actually builds (which
   files, which figures, whether it re-checks entitlement per id, whether it
   writes the SFLPRD/SFRDTL rows this panel tests) is entirely
   "Unable to determine from source code."
2. **The offered default month is refused by the module's own rule** (BR-10 vs
   BR-12): on or after the payroll processing day the panel fills the field with
   the next month, and V11 rejects any month later than the current one
   ("Year/Month must not be for FUTURE month !"). From the cut-off onwards the
   operator must therefore overtype the default on every run -- or the intent
   was to generate the *previous* month after the cut-off and the `+ 1` is
   mis-signed. Either way the defaulting and the validation contradict each
   other, and when the processing day is missing altogether (BR-11) this
   happens every day of the month.
3. **Job-queue option 8228 is resolved and discarded** (BR-05): licensee batch
   work lands on whatever queue the interactive job is on. A rebuild that
   honours 8228 changes where this workload runs.
4. **Entitlement is endpoint-only** (section 9): a wide range spanning ids the
   user is not entitled to is accepted, because only From and To are checked
   against SFRUAL.
5. **Dead schedule messages ERR,2-5**: this panel has no Run at Date / Run at
   Time fields and cannot schedule, yet the four scheduling texts are still in
   the message table -- copy residue from a scheduling panel (the satellite
   twin SFC781 carries the same four plus a 16th message).
6. **Message 15 text is wrong** ("... Id To must >= ... Id To"), so the
   operator is told to satisfy a tautology when they get the range backwards.
7. **No scheduling at all** -- if the business needs "generate after the
   processing day automatically", it must be done outside this module; the CLP
   has no SCDDATE/SCDTIME.
8. **All-or-nothing duplicate checks** (BR-13): a single already-generated
   licensee inside the range blocks the whole range, with no option to skip it
   or to retry only the missing ids -- operationally this forces the range to
   be split by hand.
9. **Silent start-up reads**: the MENUCTL chain's return indicator is never
   tested (line 55), and the SFCMST chains used for the default descriptions
   (lines 114-117) fail silently -- missing captions or blank descriptions are
   possible with no message.
10. **SGMTRD royalty day ignored**: only SGMPRD (payroll day) is read, although
    the file also carries SGMRYD (royalty day) and the process feeds royalty
    reporting. Whether that is intended is "Unable to determine from source
    code."

## 12. Considerations for Modernisation

- Replace the SGM580/SFRUAL pair with a single entitlement service that returns
  the caller's licensee id list; then derive the range from that list on every
  request and stop trusting typed endpoints (fixes gap 4 by construction).
- Make the default month a policy decision: either "previous month after the
  processing cut-off, current month before it" or a plain date picker with a
  maximum of the current month -- do not ship a default the validator rejects.
- Honour the OPTIONS 8228 job queue (or its modern equivalent: a named work
  queue / scheduler target) instead of dropping it.
- Replace the two SETLL/READE existence scans with one idempotency service that
  returns the already-processed ids inside the range, so the operator can
  "process only the rest" instead of being blocked.
- Fold the two duplicate checks and the year/month checks into one rule set --
  SFLPRD and SFRDTL are checked with near-identical code paths, one of which
  carries a redundant key test.
- Delete ERR,2-5 or add the scheduling feature they belong to; fix the ERR,15
  wording.
- The panel writes nothing, so it is a safe first candidate for a thin API
  (validate + submit) in front of the existing SFC751 batch program.

## 13. Modification History

| Date | Change |
|---|---|
| 17 Oct 2011 | Program written (TeeCH) -- header of SFC752.RPG: "Screen to call program for GENERATING licensee data." |
| 02 Mar 2015 (020315, TAYLH) | Franchise/licensee id From and To parameters and ActYM added; user access to licensee ids by user number introduced (SFCMST and SFRUAL file specs, KUAL1/KUAL2, range defaults and the endpoint checks -- change marks "02035" and the pipe marks in the sequence area). Same change recorded in SFC752CL.CLP lines 2-3. |
| 20 May 2016 (200516, TAYLH) | "Add fields in SFLPRD" recorded in the SFC752.RPG header; no additional SFLPRD field is referenced by the current code. |
| 15 Apr 2015 | Last SEU timestamp on SFC752FM (DSPSIZ/PRINT/ROLLUP era header). |
| 2026-12-20 | This Business View document generated from the staged sources (SFC752CL.CLP 73 lines, SFC752.RPG 289 lines, SFC752FM.DSPF 69 lines) plus staged shared utilities for call contracts. |

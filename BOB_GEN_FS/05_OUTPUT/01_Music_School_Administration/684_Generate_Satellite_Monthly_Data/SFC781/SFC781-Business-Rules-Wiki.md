# Generate Satellite Monthly Data
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S684 | Primary Program: SFC781 | Controller: SFC781CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Generate
Satellite Monthly Data** module (menu S684). The module is a selection screen
for the satellite franchise monthly-data pipeline: the user names a range of
Satellite outlet ids (From / To), a Generation Year/Month (YYYYMM) and an Item
Year/Month (YYYYMM), and presses F7 (screen legend "Cmd 07= Accept"). On accept
the controller submits a **batch job** that runs the shared monthly-data
generation engine **SFC751** with the four values; SFC751 is the same batch
program used by the licensee twin module S672 (SFC752CL). SFC751 is **not
staged**: what the batch job itself does to the data is "Unable to determine
from source code." What this module governs is the authorization gate, the
selection screen, the smart defaults, all validation, the two
already-generated/already-processed guards, and the batch dispatch.

The content is derived strictly from the staged source:

- `SFC781CL.CLP` (controller, 72 lines)
- `SFC781.RPG` (selection panel, 343 lines)
- `SFC781FM.DSPF` (display file, 80 lines, 1 record format: SCRN1)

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

Licensee and Satellite outlets are franchise music schools operated under
Yamaha. Each month the school's satellite class/royalty data must be generated
before it can be keyed in (S685 "Satellite Monthly Data Entry"), processed
(S686 "Process Satellite Monthly Data") and checked (S675 and siblings). This
module is the first step of that monthly cycle for the satellite franchise:
"Generate Monthly Data For Satellite".

The screen collects four values (SFC781FM.DSPF):

- **Satellite Id From** (3-digit, zoned display) with the outlet's name echoed
  beside it;
- **Satellite Id To** (3-digit, zoned) with its name echoed;
- **Generate Year/Month** (6-digit, legend "(yyyymm)");
- **For Item Year/Month** (6-digit, legend "(yyyymm)").

The panel pre-fills the screen before the first display:

- the Generate Year/Month defaults to the **current month**, or the **next
  month** when today's day-of-month is on/after the school's
  TeacherPayroll/Royalty Processing Day (SGMTRD field SGMPRD) -- so a run done
  after the processing day targets the month just completed;
- when the user has an internal user number (school context), the From/To
  ids default to the first and last satellite id of the user's authorized
  satellite list (SFRUAL), with the two outlet names filled in.

Before F7 is allowed to dispatch, every value is re-validated (id range
present and authorized, ids valid, To >= From, both months real calendar
months inside the configured year range, Item month not after Generation
month, and neither "already processed" (SFLPRD) nor "records already created"
(SFRDTL) for the chosen month and id range).

Because the check for a future generation month was switched off in June 2017
("Allow to generate future month", change mark 220617), a user may generate a
month later than the current one -- the year range check (DAT506) is the only
remaining ceiling.

On F7 the interactive job returns control to the controller, which submits the
batch job (SBMJOB, job name SFC751) calling SFC751 with the four values as
text, and then calls MSGJOBQ('SFC751') to announce the job. The user's
terminal is free while the batch runs; the generated data is produced inside
SFC751 -- "Unable to determine from source code." (program not staged).

Function keys: F1 exits without submitting anything ("Cmd 01= Return"); F7
accepts and submits ("Cmd 07= Accept", shown in red). Only CF01 and CF07 are
enabled on the format.

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S684**
(exact menu number and menu file: Unable to determine from source code.). The
menu calls the controller `SFC781CL`, which authorises the user and then runs
the panel `SFC781`.

**Authorization call.** `SFC781CL` retrieves the signed-on profile
(`RTVUSRPRF RTNUSRPRF(&ASUSR)`, line 37) and calls the family gate:
`CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
&STRNUM &SPELVL)` (lines 38-39) with user group `SCH`, minimum access level 1
(&MINLVL = 1, line 7) and `&PRGNM = 'SFC781'` (line 13) -- the program name
matches the called program exactly (no cross-naming quirk). If the returned
cancel code is not 'OK' the controller ends without showing anything (line 40;
END at line 72). This follows the standard SGM580 pattern of the family
(compare S678/SFC753); GETUSR is not used here.

**Batch dispatch.** After the panel returns a key other than 'KA' (F1 cancel),
the controller looks up option value 8228 through MENU16 into a job-queue
variable (lines 52-57 -- see BR-16), converts the four values to text, then
`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC))
JOB(SFC751)` (lines 67-68) and `CALL PGM(MSGJOBQ) PARM('SFC751')` (line 70).

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to generate the monthly
  data for a range of satellite outlets for one month.
- **US-02** As a user, I want to name an Item month that is not later than the
  Generation month.
- **US-03** As a user, I want precise, field-highlighting error messages.
- **US-04** As a user, I want the satellite names echoed beside the ids I type.
- **US-05** As a user, I want the system to stop me re-generating a month that
  is already processed or already has records.
- **US-06** As a user, I want sensible defaults: next month after the
  processing day, and my full authorized satellite range.
- **US-07** As a security administrator, only authorized users may reach this
  screen, and only ids the user may access may be generated.
- **US-08** As a user, I want the heavy work to run as a background batch job
  so my terminal is freed.
- **US-09** As a user, F1 must let me leave without submitting anything.

## 4. Business Rules

### BR-01 -- Entry is gated by the school-user authorization check
The controller calls `SGM580` (class 'SCH', minimum level 1, `PRGNM 'SFC781'`)
before anything else; any reply other than cancel code 'OK' ends the
controller immediately (SFC781CL.CLP lines 7, 13, 37-40, 72). SGM580 (staged)
validates the signed-on profile against MENUPRF, SCHUSR, SCHUAL and the
program access level of PRGNM in SCHPAL. &INNBR (5-digit, initial 0, line 8)
is the slot SGM580 returns the internal JDA user number in, and it is passed
on to the panel as INNUMB.

### BR-02 -- The generation month defaults to the current month, or next month on/after the processing day
At start-up the panel builds the system date with century (DATGET -> DAT508
-> DAT507 DMY-to-YMD), yielding CURDTE (YYYYMMDD); CURYM = first 6 digits
(YYMM), DAY = day-of-month (SFC781.RPG lines 62-79). It then chains the
school monthly master record `SGMTRD` on CURYM (line 81): on a hit, PDAY =
SGMPRD, the TeacherPayroll/Royalty Processing Day (line 82); on a miss the
panel shows ERR,10 "TeacherPayroll/Royalty Processing Day not being set up !"
with indicator 21 and jumps to the screen (lines 83-87) -- this probe happens
once, before the panel loop, so if the record is missing the user only has
F1 to leave. Finally the Generate Year/Month field is pre-filled:
`Z-ADD CURYM YYMM` (line 89); if DAY >= PDAY the value is rolled forward one
month (YYMM + 1; if the month part then exceeds 12, YYMM + 88 rolls the year,
lines 91-97). So a run on/after the processing day targets the month just
completed; a run before it targets the current month.

### BR-03 -- The satellite id range is pre-filled from the user's authorized list
When INNUMB (the internal user number from SGM580) is non-zero (line 103),
the panel SETLL/READs `SFRUAL` from the user's position and walks the file to
end-of-file (lines 104-112): the first satellite id seen (field SFULID)
becomes WFIDFR (From) and every following id overwrites WFIDTO (To), so the
range defaults to the first and last authorized satellite id in file order
from the SETLL point. The two names are then echoed: CHAIN `SFCMST` on
WFIDFR / WFIDTO loads SFFRDS into WFRDSC / WTODSC when found (lines
116-119). The SFRUAL key layout is not staged; the SETLL factor being the
5-digit user number indicates the key starts with it -- full key: Unable to
determine from source code.

### BR-04 -- The panel collects exactly four inputs
SCRN1 (SFC781FM.DSPF) prompts: Satellite Id From `WFIDFR` 3-digit zoned
EDTCDE(Z) (lines 45-51) with name field WFRDSC 40A output (line 63);
Satellite Id To `WFIDTO` 3-digit zoned (lines 64-68) with name WTODSC 40A
(line 69); Generate Year/Month `YYMM` 6-digit zoned (lines 52-56) with legend
"(yyyymm)" (line 59); For Item Year/Month `ITMYM` 6-digit zoned (lines 76-80)
with legend "(yyyymm)" (line 74). Legends: "Cmd 01= Return" (line 39) and
"Cmd 07= Accept" (line 57, red). The From/To fields start at 0 and the names
start blank (SFC781.RPG lines 99-102).

### BR-05 -- F1 (Cmd 01 = Return) cancels without submitting
After every screen read the first branch is the F1 indicator (*INKA, factor
KA): CMDKEY is set to 'KA' and the panel returns (SFC781.RPG lines 127-130).
The controller then ends the program without submitting any job
(SFC781CL.CLP line 48). F1 is not blocked by pending validation errors.

### BR-06 -- Satellite Id From is mandatory, authorized and valid
Blank WFRDSC is cleared, then: WFIDFR = 0 gives ERR,11 "Satellite Id From
must be entered." (indicator 22); otherwise the (user number, From id) pair
must CHAIN in `SFRUAL` -- a miss gives ERR,14 "You are not authorised to
access this Id.Pls check." (indicator 22); and the id must CHAIN in `SFCMST`
-- a miss blanks the name and gives ERR,13 "Satellite Id not valid Id."
(indicator 22). On a SFCMST hit the 40-character name SFFRDS is displayed
beside the field (SFC781.RPG lines 133-153).

### BR-07 -- Satellite Id To is mandatory, authorized and valid
Same triple of checks for To: WFIDTO = 0 gives ERR,12 "Satellite Id To must
be entered." (indicator 23); SFRUAL miss gives ERR,14 (indicator 23); SFCMST
miss blanks the name and gives ERR,13 (indicator 23); on a hit WTODSC shows
the name (lines 156-177).

### BR-08 -- To must be greater than or equal to From
If WFIDTO < WFIDFR the panel gives ERR,15 with both From and To highlighted
(indicators 21+23, SETON 2223, lines 180-184). The stored message text reads
"Satellite Id To must >= Satellite Id To." -- a typo in the message itself
(the check is To vs From); the text is preserved verbatim in section 10.

### BR-09 -- Generate Year/Month must be a real month inside the allowed year range
YYMM = 0 gives ERR,1 "Yr/Mth cannot be blank." (indicator 21, lines 186-189).
Otherwise the value is turned into a first-of-month DDMMYYYY date (month part
of YYMM, day forced to 01, YMD to DMY via DAT507, lines 191-202) and checked
twice: `SGM525` (staged: calendar validity check) returns 'Y' for an invalid
date -> ERR,6 "Year/Month must be in YYYYMM format." (indicator 21, lines
205-213); `DAT506` (staged: year-range check against the option table)
returns 'Y' -> the panel re-displays with the DAT506 message in the ERROR
line (indicator 21, lines 215-223). DAT506's message is "Year MUST be within
{from} and {to}." with the bounds read from option keys 9911/9912.

### BR-10 -- Future months are allowed (check switched off 22/06/2017)
The original guard "YYMM > CURYM -> ERR,7 'Year/Month must not be FUTURE
month !'" is present in the source but fully commented out with change marks
22067C*** and | markers (SFC781.RPG lines 226-230; column-7 '*' on every one
of these lines, so none is active). The RPG header change log carries
"220617 TAYLH Allow to generate future month" (line 10). ERR,7 therefore
remains a dead message.

### BR-11 -- Item Year/Month must be a real month inside the allowed year range
ITMYM = 0 gives ERR,1 (indicator 24, lines 233-236). Otherwise the identical
SGM525 check gives ERR,6 on failure (indicator 24, lines 252-260) and the
identical DAT506 year-range check re-displays with its message (indicator 24,
lines 262-270).

### BR-12 -- Item month may not be after the Generation month
If ITMYM > YYMM the panel gives ERR,16 "Item Yr/Mth cannot be > Generation
Yr/Mth." with both months highlighted (indicators 21+24, SETON 2124, lines
274-278).

### BR-13 -- A month already processed in the range is refused
The panel SETLLs `SFLPRD` at the Generation month and scans forward; if any
record's satellite id (SFLLID) falls inside the From..To range, indicator 11
is set and the scan stops (lines 284-293). Indicator 11 then gives ERR,8
"Satellite Yr/Mth data had already processed, please check !" (indicator 21,
lines 296-300). The earlier single-CHAIN variant (lines 281-282) is
commented out -- superseded by the range scan.

### BR-14 -- A month whose royalty detail records already exist is refused
The panel SETLLs `SFRDTL` at the Generation month and scans forward (tag
NXTDTL, lines 303-316); if any record's satellite id (SFRLID) is inside
From..To AND its item year/month (SFRAYM) equals ITMYM, the panel gives
ERR,9 "Records for the Year/Month had been created, pls check !" (indicator
21) and returns to the screen. The earlier CHAIN variant (line 302) is
commented out. Both guards (BR-13, BR-14) run on every key pass that reaches
them, not only on F7.

### BR-15 -- F7 (Cmd 07 = Accept) is the only key that dispatches
After all validations pass, `NKG GOTO START` (line 318) re-displays the panel
unless F7 (*INGK) is on. On F7 the panel sets CMDKEY = 'KG' (line 320) and
reaches the END tag (LR on, lines 322-323): one accepted run terminates the
panel -- there is no panel loop after accept. Only CF01/CF07 are enabled on
the format, so no other function key has a distinct path; plain Enter simply
re-validates and redraws.

### BR-16 -- Accept submits a batch job (SFC751) and announces it
When the panel returns CMDKEY other than 'KA', the controller: (a) sets
&CTLQS = 8228 and calls `MENU16` with the standard CTLQ parameter set,
receiving the configured value in &CTLQAL, which is copied to &JOBQ (lines
52-57); (b) converts the four values to text; (c) submits
`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC))
JOB(SFC751)` (lines 67-68); (d) calls `MSGJOBQ` with 'SFC751' (line 70).
Two notes: the SBMJOB carries **no JOBQ parameter**, so &JOBQ (the MENU16
result) is a dead variable and the job goes to the default batch queue
(QSYSNOMAX); and SFC751 is the **same batch engine reused from the licensee
twin S672** (SFC752CL) -- it is not staged, so the data the job creates and
its printed output are "Unable to determine from source code." There is no
OVRPRTF in this controller: any print attributes belong to SFC751.

### BR-17 -- Screen identity comes from MENUCTL plus fixed literals
Record 1 of `MENUCTL` is chained at start-up (SFC781.RPG line 55); its
CTLCTR caption prints top-of-screen (DSPF line 20, reverse image) and
CTLSCR prints the bottom control line (line 27, underline). The program id
literal 'SFC781' (line 18, at 2,2) and the fixed title "Generate Monthly
Data For Satellite" (at 2,18, DDS lines 23-24, reverse image) are
hard-coded; the
header also shows the system date with century SCDATE as DD/MM/YYYY (line 36,
yellow, highlighted) and a live clock TIME (line 34, yellow). The DSPF stamp
is 20150608 TAYLH (line 1).

### BR-18 -- Error line and error-field housekeeping
A 60-character red ERROR line at row 20 carries the message (DSPF line 41;
MSGLOC(24) at line 7). After each screen read the panel blanks ERROR and
resets indicators 21-27 with `MOVEA '0000000' *IN,21` (SFC781.RPG lines
124-125). Each validated field carries DSPATR(RI)+DSPATR(PC) under its own
error indicator: 21 = Generate Year/Month, 22 = Satellite Id From, 23 =
Satellite Id To, 24 = Item Year/Month.

### BR-19 -- All files used here are read-only
Every file in the F-spec is `IF` (input, externally described): SFC781FM (the
screen, WORKSTN), MENUCTL, SFLPRD, SGMTRD, SFRDTL, SFCMST, SFRUAL (SFC781.RPG
lines 12-18). The module writes no database records; the only durable effect
is the submitted batch job, whose writes happen inside the unstaged SFC751.

## 5. Process Flow

1. Menu option S684 calls `SFC781CL`: RTVUSRPRF -> SGM580 auth gate (SCH,
   level 1, PRGNM SFC781); not 'OK' -> exit.
2. `CALL SFC781` with (user number, key, from id 0, to id 0, month 0, item
   month 0).
3. `SFC781` start-up: CHAIN MENUCTL record 1; date block (DATGET/DAT508/
   DAT507) -> CURDTE/CURYM/DAY; CHAIN SGMTRD -> PDAY (or ERR,10); pre-fill
   Generate month (current, or next when DAY >= PDAY); if user number <> 0
   walk SFRUAL -> From/To defaults and SFCMST names.
4. Panel loop (SCRN1): F1 -> CMDKEY 'KA' -> return (controller ends, no
   job). Else validate in order: From present (ERR,11), From authorized
   (ERR,14), From valid (ERR,13, else name), To present (ERR,12), To
   authorized (ERR,14), To valid (ERR,13, else name), To >= From (ERR,15),
   Generation month present (ERR,1) / calendar (ERR,6) / year range
   (DAT506), Item month present (ERR,1) / calendar (ERR,6) / year range
   (DAT506), Item <= Generation (ERR,16), already processed in SFLPRD
   (ERR,8), records already created in SFRDTL (ERR,9); any failure -> ERROR
   line + indicator + re-display.
5. Valid screen + F7 -> CMDKEY 'KG' -> return. Controller: MENU16 option
   8228 (queue name, unused), SBMJOB CALL SFC751 (four text params, job
   name SFC751), MSGJOBQ('SFC751') -> ENDPGM.

```mermaid
flowchart TD
  A[Menu S684] --> B[SFC781CL RTVUSRPRF]
  B --> C{SGM580 auth OK}
  C -->|no| Z1[ENDPGM silent exit]
  C -->|yes| D[CALL SFC781 panel]
  D --> E[Startup: MENUCTL, date block, SGMTRD processing day]
  E -->|SGMTRD missing| M0[ERR,10 screen, only F1 exits]
  E --> F[Defaults: month roll, SFRUAL id range, SFCMST names]
  M0 --> G[EXFMT SCRN1]
  F --> G
  G -->|F1 Cmd 01| Z2[CMDKEY KA, return, no job]
  G --> H{Validation chain}
  H -->|any failure| M[ERROR line plus field highlight, redraw]
  M --> G
  H -->|all pass| I{F7 Cmd 07}
  I -->|other key| G
  I -->|F7| J[CMDKEY KG, return to controller]
  J --> K[MENU16 option 8228, result unused]
  K --> L[SBMJOB CALL SFC751 with 4 text params]
  L --> N[MSGJOBQ SFC751, ENDPGM]
  L --> P[Batch job SFC751 runs detached, content not staged]
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Satellite Id From | must not be zero | ERR,11 / 22 |
| V2 | Satellite Id From | must exist in SFRUAL for this user | ERR,14 / 22 |
| V3 | Satellite Id From | must exist in SFCMST | ERR,13 / 22 |
| V4 | Satellite Id To | must not be zero | ERR,12 / 23 |
| V5 | Satellite Id To | must exist in SFRUAL for this user | ERR,14 / 23 |
| V6 | Satellite Id To | must exist in SFCMST | ERR,13 / 23 |
| V7 | To vs From | To must be >= From | ERR,15 / 21+23 |
| V8 | Generate Yr/Mth | must not be zero | ERR,1 / 21 |
| V9 | Generate Yr/Mth | must be a real calendar month (SGM525) | ERR,6 / 21 |
| V10 | Generate Yr/Mth | year within option-table range (DAT506) | DAT506 text / 21 |
| V11 | Item Yr/Mth | must not be zero | ERR,1 / 24 |
| V12 | Item Yr/Mth | must be a real calendar month (SGM525) | ERR,6 / 24 |
| V13 | Item Yr/Mth | year within option-table range (DAT506) | DAT506 text / 24 |
| V14 | Item vs Generation | Item must not be after Generation | ERR,16 / 21+24 |
| V15 | Generate month | no processed rows in SFLPRD for any id in range | ERR,8 / 21 |
| V16 | Generate month | no SFRDTL rows for any id in range with item month = Item Yr/Mth | ERR,9 / 21 |

Order of execution is V1, V2, V3, V4, V5, V6, V7, V8, V9, V10, V11, V12,
V13, V14, V15, V16 (SFC781.RPG lines 133-316); the first failure
short-circuits via GOTO START. The former future-month check (V-old: YYMM >
CURYM, ERR,7) is commented out (BR-10). V15 and V16 run on every key pass
that reaches them, not only on F7.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Satellite outlet master | SFCMST (PF, keyed; DDS not staged) | Existence check of From/To ids; name SFFRDS shown on screen |
| Satellite id entitlement list | SFRUAL (PF, keyed; DDS not staged) | Per-user authorized satellite ids; From/To pre-fill and the "not authorised" check |
| School monthly master | SGMTRD (PF, keyed on current YYMM; DDS not staged) | SGMPRD processing day drives the month-roll default |
| Satellite monthly data (processed) | SFLPRD (PF, keyed with YYMM leading; DDS not staged) | "Already processed" guard (BR-13) |
| Satellite royalty detail | SFRDTL (PF, keyed with YYMM leading; DDS not staged) | "Records already created" guard (BR-14); fields SFRLID, SFRAYM |
| Menu control | MENUCTL (PF) | Record 1: CTLCTR/CTLSCR screen captions |
| User authorization | MENUPRF, SCHUSR, SCHUAL, SCHPAL (read inside SGM580) | Entry gate decision |
| Batch request | (no physical file -- 4 text parameters handed to SFC751 by SBMJOB) | The one accepted run |
| Screen file | SFC781FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | In-program CALL (from CLP) | School-user authorization gate (class SCH, min level 1, PRGNM SFC781) |
| DATGET | Out (CALL from RPG) | System date QDATE for the header date block |
| DAT508 | Out (CALL from RPG) | Century-inclusive system date (DDMMYYYY) for SCDATE |
| DAT507 | Out (CALL from RPG) | DMY/YMD date conversion (start-up and per-pass month checks) |
| SGM525 | Out (CALL from RPG) | Calendar validity of a DDMMYYYY date (returns 'Y' when invalid) |
| DAT506 | Out (CALL from RPG) | Year-range check against option keys 9911/9912; supplies its own message text |
| MENU16 | Out (CALL from CLP) | Option value 8228 -> &CTLQAL/&JOBQ (declared and set, but never used by the SBMJOB) |
| SFC751 | Out (SBMJOB from CLP, batch) | Shared monthly-data generation engine (licensee twin S672 reuses it); **source not staged** |
| MSGJOBQ | Out (CALL from CLP) | Announce/track the submitted job 'SFC751' |
| SGMTRD, SFRUAL, SFCMST, SFLPRD, SFRDTL, MENUCTL | File reads (RPG) | Defaults, validation guards, captions |

## 9. Security and Authorization

- **Controller-level gate**: SGM580 with user group 'SCH', minimum access
  level 1, program name 'SFC781' (exact match with the program actually
  called -- no PRGNM cross-naming quirk in this module). Cancel code not
  'OK' -> the controller exits with no screen and no batch job
  (SFC781CL.CLP lines 37-40).
- SGM580 (staged) resolves the signed-on profile in MENUPRF, checks
  SCHUSR/SCHUAL for the user's access level and SCHPAL for the program
  access level of 'SFC781'.
- **Per-id entitlement check in the panel**: unlike S678/SFC753, this panel
  additionally checks that BOTH the From and the To id exist in SFRUAL for
  the user's internal number (ERR,14 "You are not authorised to access this
  Id.Pls check."). Note this only proves each endpoint is entitled, not that
  every id between From and To is entitled -- the range itself is not
  re-checked per id (Known Gaps 5).
- The internal user number returned by SGM580 flows &INNBR -> INNUMB and is
  used (BR-03, V2/V5) -- unlike SFC753 where the hand-off was dead.

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) | Triggered |
|---|---|---|
| ERR,1 | Yr/Mth cannot be blank. | yes (V8, V11) |
| ERR,2 | Invalid Run at Date entered. | no -- dead (template leftover) |
| ERR,3 | Run at Date cannot be before Current Date. | no -- dead (template leftover) |
| ERR,4 | Run at Time can only be 0 if the Run at Date is blank. | no -- dead (template leftover) |
| ERR,5 | Invalid Run at Time entered. | no -- dead (template leftover) |
| ERR,6 | Year/Month must be in YYYYMM format. | yes (V9, V12) |
| ERR,7 | Year/Month must not be FUTURE month ! | no -- dead (check commented out, 220617) |
| ERR,8 | Satellite Yr/Mth data had already processed, please check ! | yes (V15) |
| ERR,9 | Records for the Year/Month had been created, pls check ! | yes (V16) |
| ERR,10 | TeacherPayroll/Royalty Processing Day not being set up ! | yes (start-up, SGMTRD miss) |
| ERR,11 | Satellite Id From must be entered. | yes (V1) |
| ERR,12 | Satellite Id To must be entered. | yes (V4) |
| ERR,13 | Satellite Id not valid Id. | yes (V3, V6) |
| ERR,14 | You are not authorised to access this Id.Pls check. | yes (V2, V5) |
| ERR,15 | Satellite Id To must >= Satellite Id To. | yes (V7) -- typo in the stored text (both words "To"); the check is To vs From |
| ERR,16 | Item Yr/Mth cannot be > Generation Yr/Mth. | yes (V14) |

The E-list is declared with 20 elements of 60 characters (SFC781.RPG line
20); only elements 01-16 are initialized (staged O-spec lines 328-343). In
the staged copy the two-digit message number sits at the end of each 62-
character line (columns 60-61) instead of columns 1-2 -- a staging layout
artifact; the messages above are the reconstructed standard O-spec texts.
The DAT506 failure adds no ERR,n number: it returns its own 34-character
message ("Year MUST be within {9911} and {9912}.") which the panel passes
through in the ERROR line.

## 11. Known Gaps and Business Risks

1. **SFC751 not staged -- the actual generation is invisible.** The batch
   engine that creates the monthly satellite data (and any prints) is not in
   the staged set; its logic, files and output are "Unable to determine from
   source code." The same program is shared with the licensee twin S672
   (SFC752CL), so any change to SFC751 affects both franchises -- coupling
   that is only visible by reading both CLPs.
2. **Job-queue lookup is dead weight.** MENU16 option 8228 returns a queue
   name into &JOBQ, but the SBMJOB has no JOBQ parameter; the job always
   runs on the default queue. The option value is maintained but has no
   effect in this module.
3. **Staged I-spec is incomplete.** The staged SFC781.RPG defines only the
   YYMM1/INYY1/INMM1 and TEMDAT/TEMMM/TEMDD sub-structures in its I-spec,
   while the C-spec additionally uses ERROR, CURDTE, CURYM, DAY, MTH, PDAY,
   XCENT, XDATE, SCDATE, TTIME, WFRDSC, WTODSC, ERRFDT, XYYMM, ZYYMM and
   XGFNAM. Their definitions are absent from the staged source -- "Unable to
   determine from source code"; behaviour above is inferred from usage.
4. **Five dead messages** (ERR,2-5: "Run at Date/Time" template leftovers
   from an earlier screen design; ERR,7: future month, check switched off in
   June 2017). A maintainer re-enabling ERR,7 would silently undo the
   documented "allow future month" decision.
5. **Range entitlement is only endpoint-checked.** ERR,14 proves the From
   and the To ids are in the user's SFRUAL list, but ids strictly between
   them are never checked; a user entitled to 101 and 199 can request range
   101-199 even if the middle ids belong to other users.
6. **ERR,10 is a dead-end screen.** The SGMTRD processing-day probe runs
   once before the panel loop; when the school record is missing the first
   screen shows ERR,10 and there is no user action that can fix it -- only
   F1 exits.
7. **Staging artifacts in the staged source.** Non-ASCII sequence-area marks
   (34 bytes, 0x9A x31 and 0x98 x3, all column 5), and O-spec lines whose
   message number moved to columns 60-61 (section 10); the listing in
   Appendix B of the functional specification normalizes them.
8. **Vestigial paging aids**: ROLLUP(88)/ROLLDOWN(89) (DSPF lines 9-10) on a
   single KEEP format with nothing to page through.
9. **Batch feedback is indirect.** The interactive session ends right after
   submission; success or failure of SFC751 reaches the user only through the
   MSGJOBQ mechanism and job spool. What MSGJOBQ displays: Unable to
   determine from source code (utility not fully staged).
10. **Five physical file DDS files not staged** (SFCMST, SFRUAL, SGMTRD,
    SFLPRD, SFRDTL): full key structures and record layouts cannot be
    documented; only the keys/factors provable from this program are
    stated.

## 12. Considerations for Modernisation

- Keep the four-value contract (id range, generation month, item month) -- it
  is the whole business interface, and the SFRUAL endpoint entitlement check
  is a good pattern to retain and extend to the whole range.
- Either wire the MENU16 option-8228 queue name into the SBMJOB (JOBQ
  parameter) or delete the lookup; today it is a maintenance trap.
- Record the future-month decision in configuration, not in commented-out
  code; re-adding ERR,7 from the E-list is one careless edit away.
- Recover the missing I-spec definitions and the SFC751/SFRDTL/SFLPRD
  sources before any rebuild: the entire data-creation step is currently
  outside the documented scope.
- Give the user a direct acknowledgement of batch outcome (message or status
  field) instead of relying on MSGJOBQ alone.
- Fix the ERR,15 text (From vs To) and the ERR,14 spacing when the message
  table is next touched.

## 13. Modification History

| Date | Change |
|---|---|
| 11/05/2015 | SFC781 written by TAYLH (program header, SFC781.RPG lines 2-6); CLP header notes 020315 TAYLH "Add parameters Franchise/Licensee id from & to & ITMYM". |
| 200516 (mark as staged) | TAYLH "Add fields in SFLPRD" (SFC781.RPG line 9; consistent with the SETLL/READ range-scan of SFLPRD replacing the commented single CHAIN at lines 281-282). The mark is reproduced exactly as staged. |
| 22/06/2017 | TAYLH "Allow to generate future month" (SFC781.RPG line 10; the YYMM > CURYM / ERR,7 check at lines 226-230 is commented out with marks 22067C*** and |). |
| 08/06/2015 | SFC781FM DSPF compiled stamp: SD 20150608 170619 TAYLH REL-V7R1M0 (SFC781FM.DSPF line 1). |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC781CL.CLP 72 lines, SFC781.RPG 343 lines, SFC781FM.DSPF 80 lines). |

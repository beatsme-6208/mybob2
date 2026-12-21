# Licensee/Satellite Mthly Chk List

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S675 | Primary Program: SFC712 | Controller: SFC712CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the
**Licensee/Satellite Mthly Chk List** module (menu S675). The module is the
request panel for a monthly control ("check") listing for the franchise
network: the user picks a range of Licensee/Satellite identities and one
reporting month, optionally asks for the result to come back as a PDF
e-mail attachment, and presses Cmd 07. The controller then submits the batch
listing job **SFC711JQ** to a system-configured job queue and confirms the
submission to the user. The listing content itself lives entirely in
SFC711JQ, whose source is not staged; what this module governs is the
authorisation gate, the identity-range selection, the month validation, the
e-mail-option rule and the job submission.

The content is derived strictly from the staged source:

- `SFC712CL.CLP` (controller, 71 lines)
- `SFC712.RPG` (selection panel, 243 lines)
- `SFC712FM.DSPF` (display file, 68 lines, 1 record format: SCRN1)

Programs called by this module were read far enough to describe their
interface correctly: `SGM580` (school user authority gate), `SGM670`
(user has an e-mail address?), `DAT508`, `DAT507`, `SGM525`, `DAT506`
(date services), `MENU16` (system-option lookup) and `MSGJOBQ` (job-submitted
confirmation).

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

Yamaha's Licensee and Satellite music schools are franchised operations that
report their monthly class and teaching data back to the franchisor. Before
the monthly cycle is closed, head office needs a control listing that shows,
per Licensee/Satellite identity and per month, whether the monthly detail is
there -- the program header names this output "Print Licensee/Satellite
Mthly Dtl Chk List" and the screen titles it "Licensee/Satellite Mthly
Detail Ch-k List". The precise columns and logic of that listing are
"Unable to determine from source code." because the batch job that produces
it (SFC711JQ) is not staged.

What this module does is get the request properly captured and safely
launched:

- The signed-on person is authenticated as a School user (group 'SCH') at a
  minimum access level of 1 for this program.
- The user's own **Licensee/Satellite identity range** (Id From / Id To) is
  pre-filled from the authority table, so a user can only ever see the
  franchise identities they are entitled to.
- The **Item Yr/Mth** (reporting month, YYYYMM) is required and must be a
  real month inside the system's configured year range.
- Users whose profile has an e-mail address see one extra option, "Receive
  Report In PDF Format Through E-mail Attachment"; users without an e-mail
  address do not see it at all.
- Cmd 07 submits the batch job; Cmd 01 leaves without submitting anything.

The interactive panel shows the program id, the system date and time, the
control-caption lines from the menu-control master, a red error line, and
the three input prompts (Id From, Id To, Item Yr/Mth) with the franchise
descriptions displayed next to the two identity numbers.

## 2. How to Access This Module

The module is reached from the Licensee/Satellite (franchise) section of the
menu as option **S675** (exact menu number and menu file: Unable to
determine from source code.). The menu calls the controller `SFC712CL`,
which runs the authorisation gate and then the panel `SFC712`.

**Authorization call: SGM580 with PRGNM = 'SFC712'.** `SFC712CL` retrieves
the signed-on profile and calls `SGM580` with user group 'SCH' and minimum
access level 1 (SFC712CL.CLP lines 37-39). The program name handed to the
authority check is the same as the controller's own base program, so there
is **no cross-naming quirk** in this module. If the authority check does not
return the cancel code 'OK', the controller ends immediately -- no panel, no
job (line 40). `SGM580` itself displays its own "School User Authorisation
Check" screen when it refuses access.

Unlike many sibling report controllers, this CLP creates **no** work-file
member (no MBRGET/ADDMBR/OVRDBF/ZAPMBR) -- the request travels purely as a
parameter set.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to request the
  monthly check list for a range of Licensee/Satellite identities and one
  month.
- **US-02** As a franchise administration user, I want my identity range
  pre-filled with exactly the identities I am entitled to.
- **US-03** As a franchise administration user, I want the report month
  checked before a job is created.
- **US-04** As a franchise administration user, I want the option to receive
  the report as a PDF e-mail attachment when I have an e-mail address.
- **US-05** As a franchise administration user, I want confirmation that my
  listing job has been queued.
- **US-06** As a franchise administration user, I want Cmd 01 to abandon the
  request without creating a job.
- **US-07** As an auditor, I want this screen to change no business data.

## 4. Business Rules

### BR-01 -- Access requires a School-user authority pass at level 1

The controller reads the signed-on user profile (`RTVUSRPRF`) and calls
`SGM580` with user group 'SCH', minimum access level 1, and the program name
'SFC712'. SGM580 answers with the internal school-user number, the user's
access level and the cancel code; anything other than 'OK' ends the
controller before the panel is ever shown (SFC712CL.CLP lines 7, 13, 37-40).
Internally SGM580 checks the user master (MENUPRF), the school-user record
(SCHUSR), the user access level (SCHUAL) and the program access level for
'SFC712' (SCHPAL).

Source: SFC712CL.CLP lines 37-40; SGM580.rpg lines 33-41, 62-130.

### BR-02 -- The internal user number is the anchor for the whole run

The internal user number returned by SGM580 is passed into the panel as its
first parameter and is used for every franchise-authority lookup. If SGM580
somehow returns zero, no identity can ever pass the authority checks, so the
user simply cannot launch the report (SFC712CL.CLP lines 8, 38-39, 46-47;
SFC712.RPG lines 43, 123, 145).

Source: SFC712.RPG lines 43, 50-56, 123, 145; SGM580.rpg line 36.

### BR-03 -- The panel returns one two-character key and nothing else

`SFC712` is called with six parameters: internal user number (numeric 5),
Id From (numeric 3), Id To (numeric 3), Item Yr/Mth (numeric 6), the
additional-feature flag (1 character) and a two-character return key
(SFC712.RPG lines 42-48). Cmd 01 returns 'KA'; Cmd 07 returns 'KG'; no
other value is produced by normal processing.

Source: SFC712CL.CLP lines 46-47; SFC712.RPG lines 42-48, 112-115, 223-225.

### BR-04 -- Id From / Id To are re-derived on every entry, never inherited

Whatever values arrive from the caller are wiped at panel start: Id From,
Id To and both description fields are reset to zero/blank before the panel
is first shown (SFC712.RPG lines 77-80). The panel is therefore always a
fresh request; there is no "repeat last run" behaviour.

Source: SFC712.RPG lines 77-80 (change marks 15045 and pipe in columns 1-5,
column 7 blank -- active code).

### BR-05 -- The identity range defaults to the user's own authority span

When the internal user number is not zero, the panel reads every row of the
franchise-authority table (SFRUAL) belonging to that user: the first
identity found becomes the default Id From (only if it is still zero) and
every subsequent identity overwrites the default Id To -- so after the read
Id From is the first and Id To the last identity the user is entitled to, in
authority-table order. The two franchise descriptions are then fetched from
the franchise master (SFCMST) for display; a missing master row leaves the
description blank without an error at this stage (SFC712.RPG lines 81-96).
A user with no authority rows gets a blank range and must type both ids.

Source: SFC712.RPG lines 81-96 (SETLL/READE SFRUAL, CHAIN SFCMST).

### BR-06 -- Id From is mandatory, authorised and must exist

At accept time Id From cannot be zero ("Licensee/Satellite Id From must be
entered.", error line plus reverse-image prompt on the Id From field); the
pair (internal user number, Id From) must exist in the franchise-authority
table -- otherwise "You are not authorised to access this Id.Pls check.";
and Id From must exist in the franchise master -- otherwise "Licensee/
Satellite Id not valid Id." and the description is cleared (SFC712.RPG
lines 118-137).

Source: SFC712.RPG lines 118-137; ERR E-list lines 238, 240-241.

### BR-07 -- Id To is mandatory, authorised and must exist

The identical three-step test is applied to Id To with its own message for
the blank case ("Licensee/Satellite Id To must be entered.") and the same
authority/validity messages, prompting the Id To field instead
(SFC712.RPG lines 140-160).

Source: SFC712.RPG lines 140-160; ERR E-list lines 239-241.

### BR-08 -- The range must be From .. To, never inverted

If Id To is less than Id From the request is rejected with "Licensee/
Satellite Id To must >= Licensee/Satellite Id To." and **both** identity
fields are prompted at once (SFC712.RPG lines 163-167). The comparison
itself is correct (it fires only when To < From); the message text is a
source defect -- it says "Id To must >= ... Id To" where the second term
should be Id From (see section 11).

Source: SFC712.RPG lines 163-167; ERR E-list line 242.

### BR-09 -- Item Yr/Mth is required, must be a real month, and inside the configured year range

A zero month gives "Printing Year / Month must be blank !". Otherwise the
month is turned into the first day of that month (YYYYMM01), converted to
DD/MM/YYYY by `DAT507` and format-checked by `SGM525`; failure gives
"Year/Month must be in YYYYMM format.". `DAT506` then checks the year
against the from-year and to-year held in the system options; on failure
DAT506 writes its own message ("Year MUST be within <from> and <to>.")
straight into the error line and the month field is prompted
(SFC712.RPG lines 170-208).

Source: SFC712.RPG lines 170-208; SGM525.rpg lines 21-48; DAT506.rpg
lines 20-64, 71.

### BR-10 -- A future month is NOT blocked (the guard is commented out)

The original "month must not be later than the system month" rule exists in
the source only as comments (column 7 '*'): it would have shown "Item
Yr/Mth not allow for future month !". Because it is inactive, the system
date and system month are computed (via DAT508 and DAT507) and then used by
nothing; any future month that passes the DAT506 year-range test is
accepted, and message ERR,01 is a dead message (SFC712.RPG lines 64-75,
210-214, 234).

Source: SFC712.RPG lines 64-75, 210-214 (commented-out block), 234.

### BR-11 -- The PDF-by-e-mail option appears only for users with an e-mail address

Before the panel is shown, the panel calls `SGM670`, which looks up the
signed-on profile in the user master to obtain the staff number and then
looks for a non-blank e-mail address for that employee; it answers 'Y' or
'N'. 'Y' switches on the display condition that reveals the "Additional
Feature" heading, the checkbox and the caption ".Receive Report In PDF
Format Through E-mail Attachment"; 'N' hides all three (the checkbox is
additionally protect-and-non-display). The check is made once per panel
invitation, not on every keystroke (SFC712.RPG lines 98-104; SFC712FM.DSPF
lines 54-66). This is the 29/01/2016 change "To check user has email
address, if no email address then not allow to download data".

Source: SFC712.RPG lines 98-104; SGM670.rpg lines 16-39; SFC712FM.DSPF
lines 54-66.

### BR-12 -- The additional-feature checkbox accepts only blank or 'X'

Any other character in the checkbox is rejected with "Please select by 'X'
only." and the field is prompted. The rule is live here (unlike some
sibling panels whose equivalent message is never wired up) and it is tested
with a two-part condition: not blank AND not 'X' (SFC712.RPG lines 216-221).

Source: SFC712.RPG lines 216-221; ERR E-list line 237.

### BR-13 -- Cmd 01 (F1) cancels without creating a job

Cmd 01 ("Cmd 01 = Return") sets the return key to 'KA' and returns; the
controller sees 'KA' and ends without looking up a job queue and without
submitting anything. Nothing is written anywhere on this path
(SFC712.RPG lines 112-115; SFC712CL.CLP line 49; SFC712FM.DSPF lines 9, 29).

Source: SFC712.RPG lines 112-115; SFC712CL.CLP line 49.

### BR-14 -- Cmd 07 (F7) is the only accept key; every other key just re-displays

After validation, a key that is not Cmd 07 sends the program straight back
to the panel, so pressing Enter alone never launches the report -- the
screen legend says "Cmd 07 = Accept Print" and only function keys 1 and 7
are enabled on the record format. Cmd 07 sets the return key to 'KG' and
ends the program (SFC712.RPG lines 223-225; SFC712FM.DSPF lines 9-10, 31).

Source: SFC712.RPG lines 223-225; SFC712FM.DSPF lines 9-10, 31.

### BR-15 -- Accept submits the batch listing job to a configured job queue

On return, unless the key was 'KA', the controller reads system option
**8228** through `MENU16` and uses its alphanumeric value as the target job
queue. It converts the numeric request values to character (user number to
6 characters, Id From and Id To to 3 characters each, month to 6
characters) and submits `CALL PGM(SFC711JQ) PARM(&INNBRC &FIDFRC &FIDTOC
&PYYMMC &ADDFLG)` with job name SFC711JQ. The submission is immediate --
this module has no scheduled-run (SCDDATE/SCDTIME) variant
(SFC712CL.CLP lines 53-67).

Source: SFC712CL.CLP lines 53-67; MENU16.rpg lines 1-10.

### BR-16 -- The user always gets a queued-job confirmation

Immediately after the submission the controller calls `MSGJOBQ` with
'SFC711JQ', which presents the standard "job submitted to job queue"
confirmation for that job name (SFC712CL.CLP line 69).

Source: SFC712CL.CLP line 69.

### BR-17 -- The batch job receives only the request, not the data

SFC711JQ receives user number, the two identity bounds, the month and the
PDF/e-mail flag. Which records it reads, how it decides whether a
Licensee/Satellite's monthly detail is present, how it formats the list and
what it does with the PDF/e-mail flag are all "Unable to determine from
source code." -- SFC711JQ is not among the staged sources
(SFC712CL.CLP lines 65-67).

Source: SFC712CL.CLP lines 65-67.

### BR-18 -- The panel is read-only

The panel reads the menu-control caption record, the franchise-authority
table and the franchise master, and calls date/e-mail services; it adds,
updates or deletes nothing. The menu-control file is even declared
update-capable but is only opened, chained and closed (SFC712.RPG lines
14-17, 58-60, 81-96). No printer file is used by this program: all printed
output belongs to the batch job.

Source: SFC712.RPG lines 14-17, 58-60, 81-96.

### BR-19 -- Screen captions come from the menu-control master

Row 1 (centred system caption) and row 21 (screen caption) are filled from
menu-control record 1 (fields CTLCTR and CTLSCR) which is chained once at
program start; the module's own title "Licensee/Satellite Mthly Detail
Ch-k List" is a constant built into the screen (SFC712.RPG lines 58-60;
SFC712FM.DSPF lines 13, 17-18, 28). Every earlier validation message is
cleared at the top of each panel pass, together with the four field-prompt
indicators, so a corrected entry never keeps the previous complaint
(SFC712.RPG lines 109-110).

Source: SFC712.RPG lines 58-60, 109-110; SFC712FM.DSPF lines 13, 17-18, 28.

## 5. Process Flow

1. Menu option S675 calls `SFC712CL`.
2. `RTVUSRPRF` + `SGM580('SCH', user, min level 1, PRGNM 'SFC712')`;
   cancel code not 'OK' -> end.
3. `SFC712`: chain menu-control record 1 for captions; `DAT508`/`DAT507`
   for the displayed date (and the unused system month); clear Id From/To;
   default the identity range from SFRUAL and fetch descriptions from
   SFCMST; `SGM670` -> show or hide the PDF/e-mail option.
4. Panel loop (SCRN1): Cmd 01 -> return 'KA' -> controller ends.
   Otherwise validate Id From (present / authorised / exists), Id To
   (present / authorised / exists), range (To >= From), month (present /
   real / in year range), checkbox (blank or 'X'). Failures redisplay with
   the message and a prompted field.
5. Cmd 07 -> return 'KG'.
6. Controller: `MENU16` option 8228 -> job queue; `SBMJOB` SFC711JQ with
   the request parameters; `MSGJOBQ` confirmation.

```mermaid
flowchart TD
  A[Menu S675] --> B[Controller SFC712CL]
  B --> C[SGM580 school user auth PRGNM SFC712 min level 1]
  C --> D{Cancel code OK}
  D -->|no| E[End nothing runs]
  D -->|yes| F[Panel SFC712 start up]
  F --> G[Menu control captions and date]
  G --> H[Default Id From and Id To from user authority rows]
  H --> I[SGM670 user has email show PDF email option]
  I --> J[Display panel SCRN1]
  J --> K{Key}
  K -->|Cmd 01| L[Return key KA]
  L --> M[Controller ends no job]
  K -->|Other key| N{All validations pass}
  N -->|no| O[Show message prompt the field]
  O --> J
  N -->|yes| J
  K -->|Cmd 07 and valid| P[Return key KG]
  P --> Q[MENU16 option 8228 resolves job queue]
  Q --> R[SBMJOB SFC711JQ with user ids month flag]
  R --> S[MSGJOBQ confirmation SFC711JQ]
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Id From | must not be zero | ERR,05 "Licensee/Satellite Id From must be entered." / prompt 22 |
| V2 | Id From | (user number, Id From) must exist in SFRUAL | ERR,08 "You are not authorised to access this Id.Pls check." / 22 |
| V3 | Id From | must exist in SFCMST (description blanked if not) | ERR,07 "Licensee/Satellite Id not valid Id." / 22 |
| V4 | Id To | must not be zero | ERR,06 "Licensee/Satellite Id To must be entered." / prompt 23 |
| V5 | Id To | (user number, Id To) must exist in SFRUAL | ERR,08 / 23 |
| V6 | Id To | must exist in SFCMST | ERR,07 / 23 |
| V7 | Id range | Id To must be >= Id From | ERR,09 (text typo) / 22 and 23 together |
| V8 | Item Yr/Mth | must not be zero | ERR,3 "Printing Year / Month must be blank !" / 21 |
| V9 | Item Yr/Mth | first day of month must be a real date (DAT507 + SGM525) | ERR,2 "Year/Month must be in YYYYMM format." / 21 |
| V10 | Item Yr/Mth | year inside the configured from-year .. to-year (DAT506) | DAT506 text written into the error line / 21 |
| V11 | Item Yr/Mth | not later than the system month | **not enforced** -- rule is commented out; ERR,1 dead |
| V12 | Additional feature | blank or 'X' only | ERR,4 "Please select by 'X' only." / 24 |
| V13 | Additional feature | only offered when the user has an e-mail address | field hidden and protected when SGM670 answers other than 'Y' |

Indicators 21-26 and the 60-character error line are cleared at the top of
every panel pass (SFC712.RPG line 109-110); indicator 18 (e-mail option
visible) is set once, before the panel is first shown.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| School user authority | MENUPRF, SCHUSR, SCHUAL, SCHPAL (all inside SGM580) | decides whether the person may run the module and supplies the internal user number |
| Franchise (Licensee/Satellite) master | SFCMST | proves an entered identity exists; supplies the 40-character description shown beside Id From / Id To (field SFFRDS) |
| User franchise authority list | SFRUAL | one row per (user number, identity); drives the default range and every authority test (identity field SFULID) |
| Menu control | MENUCTL (record 1) | row 1 and row 21 caption text |
| System date | INVDAT (read by DAT508) | the date shown on the panel and the basis of the (unused) system month |
| Employee contact | SYSEMP (read by SGM670, plus GLCNTL and MENUPRF) | presence of an e-mail address decides whether the PDF option is offered |
| System options | OPTIONS (option 8228, via MENU16) and OPTIONX (from-year/to-year, via DAT506) | target job queue for the submission; permitted year range |
| Report request | no physical file -- parameter set handed to SFC711JQ | user number, Id From, Id To, YYYYMM, PDF/e-mail flag |
| Screen file | SFC712FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | Out (CALL, via CLP) | School-user authority check, PRGNM 'SFC712', min level 1; returns internal user number and cancel code |
| SFC711JQ | Out (SBMJOB) | the batch listing job itself; **source not staged** |
| SGM670 | Out (CALL) | does the signed-on user have an e-mail address (Y/N) |
| DAT508 | Out (CALL) | system date with century, DD/MM/YYYY basis for the panel date |
| DAT507 | Out (CALL, twice) | date-format conversion (DDMMYYYY to YYYYMMDD; YYYYMMDD to DDMMYYYY) |
| SGM525 | Out (CALL) | DD/MM/YYYY calendar validity of the requested month |
| DAT506 | Out (CALL) | year-range validity plus its own 34-character message |
| MENU16 | Out (CALL, via CLP) | reads OPTIONS option 8228 to name the target job queue |
| MSGJOBQ | Out (CALL, via CLP) | "job submitted" confirmation for SFC711JQ |

## 9. Security and Authorization

- **Entry gate**: `SGM580` with user group 'SCH', minimum access level 1 and
  PRGNM 'SFC712'. The controller aborts on any cancel code other than 'OK'
  (SFC712CL.CLP lines 38-40). Inside SGM580 the user must exist in the user
  master, must have a school-user record, must have a user access level, and
  must meet the program access level recorded for 'SFC712'; otherwise
  SGM580 displays its own refusal screen and the module never appears.
- **Data gate**: every identity that reaches the batch job must have a
  (user number, identity) row in the franchise-authority table SFRUAL, for
  both ends of the range (BR-06, BR-07). The default range is likewise
  derived from that table (BR-05).
- **Residual risk**: authority is tested only on the two **endpoints** of
  the range. The panel does not verify that the user is entitled to every
  identity *between* Id From and Id To, and SFC711JQ (not staged) may or may
  not re-filter -- "Unable to determine from source code." A user entitled
  to identity 001 and 050 therefore requests the range 001-050 (see
  section 11).
- **E-mail option gate**: display-level only -- the checkbox is hidden and
  protected when SGM670 answers other than 'Y'; there is no separate program
  check of the flag at accept time (BR-11).
- **Identity source**: the controller uses `RTVUSRPRF` (the actual
  job's user profile), and SGM670 uses the job's user profile from the RPG
  program data structure; neither can be spoofed from the screen.

## 10. Error Messages

All texts are the in-program error list (E-list ERR, 15 lines x 60
characters defined, 9 populated -- SFC712.RPG lines 22, 231-242). There is
no message file.

| Ref | Text (verbatim from the ERR E-list) | When shown |
|---|---|---|
| ERR,01 | Item Yr/Mth  not allow for future month ! | never -- the rule is commented out (dead message) |
| ERR,02 | Year/Month must be in YYYYMM format. | V9 |
| ERR,03 | Printing Year / Month must not be blank ! | V8 |
| ERR,04 | Please select by 'X' only. | V12 |
| ERR,05 | Licensee/Satellite Id From must be entered. | V1 |
| ERR,06 | Licensee/Satellite Id To must be entered. | V4 |
| ERR,07 | Licensee/Satellite Id not valid Id. | V3, V6 |
| ERR,08 | You are not authorised to access this Id.Pls check. | V2, V5 |
| ERR,09 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. (text typo: the second term should be Id From) | V7 |

`DAT506` may additionally place its own 34-character text ("Year MUST be
within <from-year> and <to-year>.") directly into the error line for the
year-range failure; when the year is acceptable DAT506 blanks the first 34
characters of that line.

## 11. Known Gaps and Business Risks

1. **SFC711JQ not staged.** The listing's columns, selection logic, print
   file, distribution method and its handling of the PDF/e-mail flag are all
   "Unable to determine from source code." This module documents the request
   half only.
2. **No future-month protection.** The check that rejected a month later
   than the system month was commented out; the "system month" value is
   still computed and thrown away. Users can queue a check list for a month
   that has not happened yet, and message ERR,01 is dead
   (SFC712.RPG lines 64-75, 210-214, 234).
3. **Wrong message text for the range rule.** ERR,09 reads "Id To must >=
   Licensee/Satellite Id To", comparing the field with itself in words; the
   logic is right, the message is confusing (SFC712.RPG line 242).
4. **Authority is tested on the range endpoints only** (section 9). An
   inverted or overly wide range is caught only by the two-endpoint and
   To >= From tests.
5. **The e-mail rule is display-enforced only.** "If no email address then
   not allow to download data" is implemented as a screen condition; nothing
   at accept time re-checks the flag, so the guarantee depends entirely on
   field protection (BR-11).
6. **No fallback when option 8228 is missing.** MENU16 leaves its output
   fields untouched when OPTIONS has no 8228 row, so the controller would
   submit with a blank job queue and the CLP has no error handling; the
   result would be an escape message on the user's job.
7. **Unused declarations** (evidence of an earlier design): the program data
   structure fields for program name, parameter count, job name and user
   name, the year/month overlay fields, the clock value from the TIME
   operation, and the time area named on the screen are all defined but
   never used by the panel (SFC712.RPG lines 24-34, 66; SFC712FM.DSPF
   line 23).
8. **The controller does not verify the accept key.** It submits whenever
   the returned key is not 'KA'; the 'KG' value set by the panel is never
   compared (SFC712CL.CLP line 49).

## 12. Considerations for Modernisation

- Keep the three-part identity rule (mandatory, authorised, must exist) and
  the "derive my range from my own authority rows" default -- these are real
  business rules that a rebuild must preserve.
- Restore the future-month rule (or replace it with "not later than the
  current accounting month") and wire message ERR,01 or delete it.
- Fix the ERR,09 wording ("Id To must be greater than or equal to Id From").
- Replace endpoint-only authority with an explicit "every identity in the
  range must be mine" rule, or present the user with a pick-list of their
  own identities instead of a numeric range.
- Enforce the e-mail precondition as a server-side rule rather than a
  display condition, and re-check the flag when the job is created.
- OPTIONS option 8228 and the DAT506 year range are configuration, not code;
  carry them into a settings table with defaults and an error if missing.
- The panel is a pure form; a modern equivalent is a request form plus a job
  scheduler, with SFC711JQ replaced by a report service that also owns the
  PDF/e-mail delivery (currently undefined).

## 13. Modification History

Source-record history, transcribed from the program headers:

| Date | Author | Change (verbatim from source) |
|---|---|---|
| 25/01/2011 | TeeCH | Program written -- "Print Licensee/Satellite Mthly Dtl Chk List" |
| 150415 | TAYLH | RPG: "Add Franchise Id for Licensee & Satellite", "Lookup user access licensee id by user#"; CLP: "Add ID From and ID to" |
| 050615 | TAYLH | "Chg Screen/Rpt Header and id display" |
| 290116 | TAYLH | "To check user has email address, if no email address then not allow to download data" |

| Date | Change |
|---|---|
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC712CL.CLP 71 lines, SFC712.RPG 243 lines, SFC712FM.DSPF 68 lines). Column-7 audit: 63 comment lines marked '*', 0 change-marked '-' lines; all lines with column 7 blank (including the pipe and date marks in columns 1-6) treated as active code. |

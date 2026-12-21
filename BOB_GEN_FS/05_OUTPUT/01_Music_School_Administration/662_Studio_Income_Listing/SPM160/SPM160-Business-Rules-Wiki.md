# Studio Income Listing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S662 | Primary Program: SPM160 | Controller: SPM160CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio Income
Listing** module (menu S662). The module is the selection panel for a pair of
studio income reports: the user chooses the report month, which of the two
reports to produce, which schools the listing covers, and (optionally) a future
run date and time. On acceptance the controller submits the batch report job
**SPM161JQ** -- immediately, or scheduled to the chosen date and time. The
report generation itself lives entirely inside SPM161JQ, whose source is not
staged; what this module governs is the selection, validation, school
registration and job-submission behaviour.

The content is derived strictly from the staged source:

- `SPM160CL.CLP` (controller, 72 lines)
- `SPM160.RPG` (selection panel, 365 lines; 82 lines are full comments, no
  modification-history comment lines)
- `SPM160FM.DSPF` (display file, 103 lines, one record format: SCRN1)
- `SST632.RPG` (staged shared multi-school picker, 232 lines, used by the F2
  path)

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

Studio income (studio booking and lesson revenue) is reported monthly at two
levels of detail. This module is the request point for both:

- **Report 1 -- Details by School, Student/Payer#**: the individual income
  lines, broken down by school and by the student or payer reference.
- **Report 2 -- Summary By School**: the per-school summary.

Both reports are produced by one batch job, **SPM161JQ**, which receives the
report month, the two report flags, a school-scope flag and the name of a work
member that lists the selected schools. What the job actually prints is
"Unable to determine from source code." -- SPM161JQ is not among the staged
sources and no report writer member (PRTF) is staged for it either.

The interactive panel offers: a school field (blank = all schools, a 3-digit
school number, or a multi-selection opened with F2), the report month (YYYYMM,
never in the future), the two report check-boxes, and the schedule fields
(Run at Date DD/MM/YYYY, Run at Time HH:MM:SS). The command legend printed at
the bottom of the screen -- "Cmd 01 = Return", "Cmd 02 = Multi School",
"Cmd 07 = Accept Selections" -- means **F1, F2 and F7** (Cmd 01 = F1, Cmd 02 =
F2, Cmd 07 = F7); those are the only three command keys the screen accepts.

## 2. How to Access This Module

The module is reached from the finance/studio menu as option **S662** (the
exact menu number and menu file are: Unable to determine from source code.).
The menu calls the controller `SPM160CL`, which creates a fresh work member in
the pending-job file `WRKDLC` and then runs the panel `SPM160`.

**No authorization call.** `SPM160CL` contains no call to `SGM580`, `GETUSR` or
`DEV500` -- the whole controller (72 lines) goes straight from the work-member
setup to the panel call (SPM160CL.CLP lines 31-36). Entry is therefore guarded
only by the calling menu and by IBM i object authority; school-level checking
happens inside the panel (section 9). This matches the closest sibling modules
S661/SPM122 and differs from, for example, S651/SPM798, whose controller does
call SGM580.

## 3. User Stories

Summarised here; the full stories with acceptance criteria are in
`SPM160-User-Stories.md` (and embedded verbatim in the Complete Functional
Specification, section 9):

- **US-01** Request the monthly studio income listing (detail and/or summary).
- **US-02** Choose which of the two reports the run produces.
- **US-03** Decide the school scope: all schools, one school, or a picked set.
- **US-04** Run now, or book the job for a later date and time.
- **US-05** Stay inside my school authority when naming a school.
- **US-06** Cancel cleanly, leaving nothing behind.
- **US-07** Have the accepted request turned into a queued batch job and be
  told that it was queued.

## 4. Business Rules

### BR-01 -- Every invocation gets its own fresh work member

The controller calls `MBRGET` for a new member name, `ADDMBR` to create that
member in the pending-job file `WRKDLC`, and `OVRDBF FILE(WRKDLC) MBR(&MBR1)`
so the panel and the school picker read and write only that member
(SPM160CL.CLP lines 31-33). `MBRGET` builds the name as "M" plus a rolling
number kept in its own control file (MBRGET.RPG lines 5-11).

### BR-02 -- The panel parameters are the whole hand-off

`SPM160` is called with seven parameters: the report month (&REPYM, 6-digit
YYYYMM), the Report 1 and Report 2 check-box flags, the multi-school flag
(&MTRNUM), the run-at date, the run-at time, and the cancel/accept code
(&CANCOD), which comes back as 'KA' (cancelled), 'OK' (accepted) or blanks
(SPM160CL.CLP lines 10-16, 35-36; SPM160.RPG *ENTRY PLIST lines 26-33).

### BR-03 -- No authorization check at entry

Neither `SPM160CL` nor `SPM160` calls an authorization program (no `SGM580`, no
`GETUSR`, no `DEV500`). Access control is the menu itself plus IBM i object
authority, and the school-level checks of BR-09/BR-10 (SPM160CL.CLP whole
file; SPM160.RPG whole file).

### BR-04 -- Cancel deletes the work member; accept leaves it in place

If the panel returns 'KA' the controller jumps to END1 and calls `ZAPMBR` to
delete the work member; nothing is submitted. An accepted run leaves the member
so the batch job can read it; the module never deletes an accepted member
(SPM160CL.CLP lines 38-40, 56-58, 63-66, 70).

### BR-05 -- Accept submits SPM161JQ to the configured job queue

After an accept the controller reads system option **8228** through `MENU16`
and uses the returned alpha value as the target job queue; it then submits
`CALL PGM(SPM161JQ) PARM(&REPYMC &REP1 &REP2 &MTRNUM &MBR1)` under the job name
`SPM161JQ`. A scheduled run adds `SCDDATE`/`SCDTIME`; a run with no schedule
date is released to the queue immediately (SPM160CL.CLP lines 46-58, 63-66).
The report month is converted to character before submission, so the batch job
receives the month as text.

### BR-06 -- The submission is announced to the user

Both submission paths call `MSGJOBQ` with the job name 'SPM161JQ' to display
the "job submitted" confirmation screen before the controller ends
(SPM160CL.CLP lines 59, 67; MSGJOBQ.CLP displays the job name with menu
captions from `MENU13`).

### BR-07 -- The signed-on user must exist in the user master MENUPRF

The panel chains the user master `MENUPRF` by the signed-on user profile (read
from the job) and takes the internal user number `MENUSR`; when the profile is
not found the number silently becomes 0 (SPM160.RPG lines 19-20, 39-41). With
user number 0 the authority check of BR-10 can never succeed (SGM527 returns
nothing for user 0), so the failure message blames the school rather than the
missing user record -- see section 11.

### BR-08 -- School scope has exactly three modes

(a) **School left blank** -- the screen shows the caption "(Blank = all
authorised schools)" and an accepted run sets the multi-school flag to 'N', so
the batch job is not given a school list (SPM160.RPG INIT line 317, CHKSTR
lines 282-285, WRTDTA lines 268-270).
(b) **A 3-digit school number typed** -- validated by BR-09 and BR-10, and
registered in the work member on accept (BR-21).
(c) **F2 multi-selection** -- opens the shared picker `SST632`; if at least one
school was picked, the school number field is write-protected and replaced by
the caption "Multi-selected" (SPM160.RPG lines 58-72).

Note the two "(blank)" captions in the message lists: the list also holds an
unused entry "(Blank = all)" which the program never displays (SPM160.RPG line
351; the program uses only DSC,2 and DSC,3).

### BR-09 -- A typed school must exist in the school master

The school validation runs only when the panel is not in multi-school mode (the
routine is invoked with the multi-select write-protect indicator off, SPM160.RPG
line 75). The school number is looked up in the school master `TBLSTR`; a miss
gives "School selected does not exist." and locks the school field. A hit
displays the school's name next to the number (SPM160.RPG CHKSTR lines 286-293,
307; ERR list line 355; DSC/TTL lists lines 348-353). The lookup is by school
number alone -- the two-field key list the program also defines (user number +
school number) is not the operand of the chain and has no effect (SPM160.RPG
lines 278-280 vs 286; TBLSTR is keyed on STRNUM only, TBLSTR.pf line 99).

### BR-10 -- A typed school must also be authorised for this user

After the master lookup succeeds the panel calls `SGM527` with (internal user
number, school number). Any reply other than 'Y' gives "You are not authorised
to access this school." and locks the school field (SPM160.RPG lines 295-304).
`SGM527` answers 'Y' when the user has a direct school-authority row in
`SCHUAL` for that school, or a sales-team profile of type 'C' whose school
passes the `TBLSTX` status test (SGM527.RPG lines 44-82).

### BR-11 -- The multi-school picker replaces the member contents and answers yes or no

F2 calls `SST632` (SPM160.RPG lines 58-60). The picker lists the schools from
`TBLSTR`, keeps only those whose `TBLSTX` status indicator is 'Y', asks the
same `SGM527` authority question for each, and on accept writes one `WRKDLC`
record per ticked school -- deleting records that were unticked (SST632.RPG
GETDTA lines 109-144, WRTFLE lines 212-231). Returning out of the picker with
F1 **deletes every record** from the member and answers 'N' (SST632.RPG
CLRFLE lines 181-188, main line 59-63). The panel then re-displays either
"Multi-selected" (answer 'Y') or the blank-equals-all caption with the flag set
to 'N' (SPM160.RPG lines 62-70).

### BR-12 -- The report month is mandatory

A zero report month gives "Report month must not be blank !" and locks the
month field (SPM160.RPG lines 79-83; ERR list line 363).

### BR-13 -- The report month must be a real calendar month

The YYYYMM value is expanded to the first day of that month and converted by
`DAT507`; the converted date is format-checked by `SGM525`. A format failure
gives "Report month must be in YYYYMM format." and locks the field (SPM160.RPG
lines 84-106; DAT505-style conversion utilities DAT507.RPG, SGM525.RPG).

### BR-14 -- The report month year must lie inside the configured year range

`DAT506` checks the year against the from-year and to-year held in the system
option table (options 9911 and 9912); when it fails, the utility's own 34-
character message is shown on the error line and the month field is locked
(SPM160.RPG lines 108-116; DAT506.RPG lines 20-45).

### BR-15 -- The report month may never be in the future

The entered month is compared with the current system month (derived at panel
start from the system date, `DATE10` + `DAT507`, divided by 100 to YYYYMM); a
month greater than the current month gives "Report month must be <= system
month." (SPM160.RPG lines 117-122, 334-345; ERR list line 365). The current
month itself is allowed.

### BR-16 -- At least one report must be marked with X

If neither Report 1 nor Report 2 contains 'X', the panel shows "At least one
report must be selected." and flags the check-boxes (SPM160.RPG lines 124-129;
ERR list line 357). Note: any character that is not 'X' still satisfies "not
blank", so a stray character such as 'Y' or '1' in a check-box passes this
test and is passed on to the batch job; the message "Please use 'X' only"
exists in the message list but is never triggered (SPM160.RPG line 358 -- dead
message, section 11).

### BR-17 -- No schedule means run now

When both Run at Date and Run at Time are zero all schedule validation is
skipped; the panel accepts straight away and the controller submits the job to
the queue without `SCDDATE`/`SCDTIME`, i.e. as soon as the queue releases it
(SPM160.RPG lines 131-139; SPM160CL.CLP lines 53, 63-66). The screen starts
with both schedule fields empty -- there is no pre-filled date on this panel.

### BR-18 -- A scheduled date must be complete, real and inside the year range

Once a schedule value is present: a zero Run at Date with a time entered gives
"Invalid Run at Date entered."; the DD/MM/YYYY value is split into century and
short date by `DAT505` and calendar-checked by `IDATE` (failure gives the same
message); the year is then range-checked by `DAT506`, which supplies its own
message (SPM160.RPG lines 141-175).

### BR-19 -- A scheduled date cannot be in the past

The scheduled date is converted by `DATCHG` to the internal year-month-day
form and compared with the system date obtained the same way at panel start.
An earlier date -- century first, then date -- gives "Run at Date cannot be
before Current Date."; today is allowed (SPM160.RPG lines 177-199, 322-333).

### BR-20 -- A scheduled time is required with a date, must be a real clock time, and must still lie in the future today

Zero Run at Time with a date present gives "Run at Time can only be 0 if the
Run at Date is blank."; a time below 0 or above 235959, or with a minute or
second part above 59, gives "Invalid Run at Time entered."; and when the
scheduled day is today, a time earlier than the current system time is also
rejected with "Invalid Run at Time entered." (a time equal to "now" is
accepted) (SPM160.RPG lines 201-238).

### BR-21 -- Accepting registers the named school once and releases the job

On F7 (Cmd 07) the panel registers the typed school: the multi-school flag is
set to 'Y', the school is placed in the work-record store field, and a
`WRKDLC` record is written **only if that school is not already registered**
in the member -- so repeated accepts do not duplicate rows. A zero school
number sets the flag to 'N' instead. The school field is not touched in
multi-school mode, because `SST632` already wrote the member. The accept code
becomes 'OK' and the program returns to the controller (SPM160.RPG lines
240-247, 256-272). Only the school number is stored; the remaining fields of
the work record (department and charge amounts) are left at zero (WRKDLC.pf
lines 3-10; SST632.RPG lines 156-157).

### BR-22 -- Screen identity, captions and messages come from shared sources

The two control lines come from the menu control file `MENUCTL` (chained once
at start); the screen title is the message-list entry "Studio Income Listing";
the school captions are "(Blank = all authorised schools)" and
"Multi-selected"; the date and time are shown in the header (SPM160.RPG lines
35-37, 313-317, 348-353; SPM160FM.DSPF lines 20-44).

### BR-23 -- Exactly three command keys are recognised

The display file enables command function keys 01, 02 and 07 only, and the
program tests the matching indicators F1, F2 and F7. The screen legend
"Cmd 01 / Cmd 02 / Cmd 07" therefore means **F1 = Return, F2 = Multi School,
F7 = Accept Selections** (SPM160FM.DSPF lines 9-11, 35-38, 65; SPM160.RPG
lines 47-48, 50, 58, 242-247). No other command key is enabled on the screen,
so any other key simply redisplays the panel; the panel's own error and control
indicators (21, 23 and 25-32) are reset at the top of every pass (SPM160.RPG
lines 47-48).

## 5. Process Flow

1. Menu option S662 calls `SPM160CL`: new `WRKDLC` member via `MBRGET` +
   `ADDMBR`, `OVRDBF` to it (no authorization call).
2. `SPM160`: `MENUCTL` captions, `MENUPRF` user-number lookup, INIT (defaults,
   system date, current YYYYMM).
3. Panel loop on SCRN1: F1 cancels; F2 opens the `SST632` picker; Enter (or any
   other key) re-validates and re-displays; F7 accepts.
4. Validation order on every pass: school (school master + `SGM527`
   authority), report month (real month, year range, not in the future),
   report check-boxes, schedule date and time.
5. F7 accept: register the single school in the work member (single-school
   mode), accept code 'OK'.
6. Controller: cancel -> `ZAPMBR` and exit; accept -> resolve the job queue
   from option 8228 via `MENU16`, submit `SPM161JQ` immediately or scheduled,
   announce it with `MSGJOBQ`, then `DLTOVR FILE(*ALL)`.

```mermaid
flowchart TD
  A[Menu option S662] --> B[Controller SPM160CL]
  B --> C[MBRGET and ADDMBR create a fresh WRKDLC member]
  C --> D[Selection panel SPM160]
  D --> E{Command key}
  E -->|F1 return| F[Accept code KA]
  F --> G[ZAPMBR deletes the member and no job is submitted]
  E -->|F2 multi school| H[SST632 picker rewrites the member with the picked schools]
  H --> D
  E -->|Enter or other key| I{School month reports schedule all valid}
  I -->|no| D
  I -->|yes| D
  E -->|F7 accept| J[Register school in WRKDLC once and set accept code OK]
  J --> K[Option 8228 through MENU16 gives the job queue]
  K --> L{Run at date supplied}
  L -->|no| M[Submit SPM161JQ to run now]
  L -->|yes| N[Submit SPM161JQ scheduled with SCDDATE and SCDTIME]
  M --> O[MSGJOBQ confirms the queued job SPM161JQ]
  N --> O
```

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`
> Mermaid source: the flowchart TD block above (also section 5 of the Complete
> Functional Specification).

## 6. Validation Rules

| # | Field / condition | Rule | Message / screen effect | Source |
|---|---|---|---|---|
| V1 | School number | must exist in the school master TBLSTR | ERR,1 "School selected does not exist." | RPG 286-291 |
| V2 | School number | SGM527 must answer Y for this user | ERR,2 "You are not authorised to access this school." | RPG 295-304 |
| V3 | Report month | required (not zero) | ERR,9 "Report month must not be blank !" | RPG 79-83 |
| V4 | Report month | must be a real month (DAT507 + SGM525) | ERR,10 "Report month must be in YYYYMM format." | RPG 84-106 |
| V5 | Report month | year inside the configured range (DAT506) | utility's own message | RPG 108-116 |
| V6 | Report month | not later than the current month | ERR,11 "Report month must be <= system month." | RPG 117-122 |
| V7 | Reports | at least one marked with X | ERR,3 "At least one report must be selected." | RPG 124-129 |
| V8 | Run at date | required when a time was entered | ERR,5 "Invalid Run at Date entered." | RPG 143-146 |
| V9 | Run at date | must be a real calendar date (DAT505 + IDATE) | ERR,5 | RPG 149-163 |
| V10 | Run at date | year inside the configured range (DAT506) | utility's own message | RPG 167-175 |
| V11 | Run at date | not before today (today allowed) | ERR,6 "Run at Date cannot be before Current Date." | RPG 188-199 |
| V12 | Run at time | required when a date was entered | ERR,7 "Run at Time can only be 0 if the Run at Date is blank." | RPG 203-207 |
| V13 | Run at time | 0 to 235959 with minutes and seconds at most 59 | ERR,8 "Invalid Run at Time entered." | RPG 209-229 |
| V14 | Run at time today | must be later than the current system time | ERR,8 | RPG 231-238 |
| V15 | Schedule pair | both blank means no schedule at all and an immediate run | none | RPG 136-139; CLP 53 |

## 7. Data Entities

| Entity | Physical file | Role in this module |
|---|---|---|
| Pending-job work file | WRKDLC (multi-member) | One member per invocation; one record per selected school (school number only) |
| School master | TBLSTR | School existence check and school-name display |
| School authority | SCHUAL | Direct user-to-school authority rows, read inside SGM527 |
| School status | TBLSTX | Status filter applied inside SGM527 and the SST632 picker (not staged) |
| User master | MENUPRF | Internal user number for the signed-on profile |
| Menu control | MENUCTL | Screen header and footer caption lines |
| System options | OPTIONS | Option 8228 names the target job queue (read via MENU16) |
| Member-roll control | MBRROLL | Sequence source for the work member name (used inside MBRGET; not staged) |
| Screen file | SPM160FM | One record format SCRN1 (display file, not a data entity) |
| Studio income detail | Unable to determine from source code | The income records the batch job SPM161JQ lists (job not staged) |

Field-level detail is in the Complete Functional Specification, sections 12 and
9A, and in `SPM160-ERD.md`.

## 8. External Interfaces

### Programs Called by This Module

| Program | Direction | When | Purpose |
|---|---|---|---|
| SPM161JQ | Out (SBMJOB, job name SPM161JQ) | after accept | the batch report job; **source not staged** |
| SST632 | Out (CALL) | F2 | multi-school picker; rewrites the work member |
| SGM527 | Out (CALL) | school typed; also inside SST632 | school authority Y/N answer |
| SGM525 | Out (CALL) | report month check | date format validity |
| DAT507 | Out (CALL) | INIT and month check | date format conversion |
| DAT506 | Out (CALL) | month and schedule date | year-range validity plus message |
| DAT505 | Out (CALL) | schedule date | DDMMYYYY split into century and short date |
| IDATE | Out (CALL) | schedule date | calendar validity |
| DATCHG | Out (CALL) | INIT and schedule date | date format conversion (staged stub only) |
| DATGET | Out (CALL) | INIT | retrieve the system date (staged stub only) |
| DATE10 | Out (CALL) | INIT | current date with century for the header |
| MBRGET | Out (CALL, via CLP) | start | next work member name |
| ADDMBR | Out (CALL, via CLP) | start | create the work member |
| ZAPMBR | Out (CALL, via CLP) | cancel only | delete the work member |
| MENU16 | Out (CALL, via CLP) | after accept | OPTIONS option 8228 lookup (job queue name) |
| MSGJOBQ | Out (CALL, via CLP) | after submit | "job submitted" confirmation screen |

### Database Files Used

| File | Access | Notes |
|---|---|---|
| WRKDLC | overwrite to one member; add records | the school list handed to the batch job |
| TBLSTR | read (chain) | school master (name, existence) |
| MENUPRF | read (chain) | internal user number |
| MENUCTL | read (chain record 1, update-capable but never updated) | caption lines |
| OPTIONS | read via MENU16 | option 8228 |
| SCHUAL, TBLSTX, MBRROLL, OPTIONX | read indirectly, inside SGM527 / SST632 / MBRGET / DAT506 | not all staged |

## 9. Security and Authorization

- **No entry-level authorization call** at all (no SGM580, no GETUSR, no
  DEV500): a user who can call SPM160 directly bypasses any menu gate -- the
  only remaining control is IBM i object authority.
- **School-level control is inside the panel**: existence in the school master
  (BR-09) plus the SGM527 authority answer (BR-10). In multi-school mode the
  picker applies the same SGM527 check before a school can be ticked
  (SST632.RPG lines 118-141).
- **All-schools mode performs no per-school filtering in this module**: a blank
  school field sets the scope flag to 'N' and no school rows are written, so
  the meaning of "all" is decided by SPM161JQ -- "Unable to determine from
  source code."
- **The user's identity is not passed to the batch job.** The submitted command
  carries only the month, the two report flags, the scope flag and the member
  name (SPM160CL.CLP lines 56-58, 63-66); the internal user number never leaves
  the panel. Whether SPM161JQ applies any school restriction of its own is
  "Unable to determine from source code."
- An unregistered profile (not in MENUPRF) is not reported: user number 0 is
  used and every school entry then fails with the "does not exist" / "not
  authorised" messages (BR-07).

## 10. Error Messages

| Ref | Text (verbatim from the panel message list) |
|---|---|
| ERR,1 | School selected does not exist. |
| ERR,2 | You are not authorised to access this school. |
| ERR,3 | At least one report must be selected. |
| ERR,4 | Please use 'X' only (defined, never triggered) |
| ERR,5 | Invalid Run at Date entered. |
| ERR,6 | Run at Date cannot be before Current Date. |
| ERR,7 | Run at Time can only be 0 if the Run at Date is blank. |
| ERR,8 | Invalid Run at Time entered. |
| ERR,9 | Report month must not be blank ! |
| ERR,10 | Report month must be in YYYYMM format. |
| ERR,11 | Report month must be <= system month. |
| ERR,12 | (message list reserves 13 entries; entries 12 and 13 are blank) |
| ERR,13 | (blank) |

In addition, `DAT506` places its own 34-character year-range message on the
error line (report month and run-at date), and `SGM527` failures are reported
through ERR,2 rather than by the authority program itself.

## 11. Known Gaps and Business Risks

1. **SPM161JQ is not staged.** The report contents, layout, file selection and
   any school scoping inside the job cannot be documented -- "Unable to
   determine from source code." No PRTF for it is staged either.
2. **No entry authorization call** in the controller (section 9); this is a
   documented deviation from other listing modules such as S651/SPM798.
3. **The internal user number is never handed to the batch job**, so the
   listing scope cannot be tied to the requester from the submitted parameters
   alone (BR-05, section 9).
4. **MENUPRF misses are silent** (user number 0, BR-07): the message the user
   sees blames the school, not the missing user record.
5. **Check-box values other than 'X' pass validation** (BR-16). The ERR,4
   message "Please use 'X' only" is dead text; whatever character was typed is
   forwarded to SPM161JQ.
6. **A dead two-field key list** (user number + school number) sits in the
   school-validation routine (BR-09). Readers of the source may wrongly believe
   the school check is user-specific when it is a plain school-master lookup.
7. **Accepted work members are never cleaned up by this module** (BR-04). If
   SPM161JQ does not delete them, obsolete members accumulate in WRKDLC.
8. **The scheduled run passes a 6-digit DDMMYY date to SCDDATE**
   (SPM160CL.CLP lines 53-58) while the panel's internal date handling relies
   on the shared `DATCHG`/`DATGET` utilities, which are staged only as 3-line
   placeholders. Whether the scheduled date is interpreted with the same field
   order as the panel produced it: "Unable to determine from source code."
9. **The job-queue variable is 8 characters** while the option value read from
   OPTIONS is 10 (SPM160CL.CLP lines 23, 29, 50): a queue name longer than 8
   characters would be truncated at run time.
10. **Screen debris**: the panel carries a leftover record description
    "Event performance reporting selection screen", a declared but unused print
    portion, an unused caption "(Blank = all)", an unused screen indicator on
    the Report 2 check-box, and two blank message slots (SPM160FM.DSPF lines
    8, 16-17, 81-83; SPM160.RPG lines 16, 351, 355-365).

## 12. Considerations for Modernisation

1. Keep the three school-scope modes and the "member as hand-off" only until a
   parameter table or direct export replaces the work file; then retire
   WRKDLC together with MBRGET/ADDMBR/ZAPMBR and the MBRROLL counter.
2. Add a real entry authorization gate (the family-standard SGM580 call), and a
   distinct "user not registered" message instead of the silent user number 0.
3. Enforce the check-box domain ('X' or blank) and either wire ERR,4 or delete
   it; pass typed report selections as explicit booleans to the report service.
4. Pass the requester's identity to the report job so that a "all authorised
   schools" run can be scoped and audited.
5. Scheduling maps directly onto a modern job scheduler: the SCDDATE/SCDTIME
   pair plus the MSGJOBQ confirmation becomes a submit-and-confirm service with
   a typed date/time value instead of DDMMYY digits.
6. Replace the shared date utilities (DATGET, DATCHG, DATE10, DAT505, DAT506,
   DAT507, SGM525, IDATE) with native date/time handling, and replace the
   OPTIONS option-8228 job-queue lookup with configuration.
7. Recover or rebuild SPM161JQ first: the module cannot be re-platformed
   end-to-end while the report generator is unknown.

## 13. Modification History

| Date | Change |
|---|---|
| 1991-07-10 / 1994-era markers | The display file still carries pre-existing source markers (TRACY REL-R03M00, QPGMR REL-R08M00) inherited from a recycled screen source; the record description "Event performance reporting selection screen" is a leftover of that origin (SPM160FM.DSPF lines 2-3, 12-13, 16-17). |
| 2016-12-29 | SPM160 and SPM160CL written by Janice Tay (source headers; DSPF record timestamp 20161229). |
| 2017-01-05 | Last recorded save of SPM160FM.DSPF (%%TS header, TAYLH). |
| (none since) | The modification-history header block of both the RPG and the CLP is present but empty -- no changes are documented in the source. No column-7 modification-comment lines exist in the RPG (0 of 365 lines). |
| 2026-12-20 | This reverse-engineered document generated from the staged sources (SPM160CL.CLP 72 lines, SPM160.RPG 365 lines, SPM160FM.DSPF 103 lines, SST632.RPG 232 lines). |

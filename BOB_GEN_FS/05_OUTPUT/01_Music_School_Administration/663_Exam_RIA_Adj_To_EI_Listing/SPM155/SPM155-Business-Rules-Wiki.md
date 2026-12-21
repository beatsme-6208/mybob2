# Exam RIA Adj To EI Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S663 | Primary Program: SPM155 | Controller: SPM155CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Exam RIA Adj
To EI Listing** module (menu option S663). The module is the request panel for a
pair of examination receipting reports: the user chooses the report month, which
of the two reports to produce, which schools the run should cover, and
(optionally) a future run date and time. On acceptance the controller
`SPM155CL` submits the batch report job **SPM156JQ** (job name `RIAEI_EI`) --
immediately, or booked for the scheduled date and time.

The listing content itself is produced inside SPM156JQ, whose source is **not
staged**: for that half of the module this document states "Unable to determine
from source code." What this module does govern, and what is documented here in
full, is the selection behaviour, the validation rules, the school-scope
registration, and the job-submission contract.

Source abbreviations: the module name and the on-screen title use "RIA" and
"EI". The staged source never expands either abbreviation. Given that the
sibling module S652 is named "Exam Receipt In Advance Listing" and submits its
batch job under the job name EXM_RIA, "RIA" is read in this document as an
abbreviation for receipt in advance -- stated as an inference, not a source
fact. "EI" is not established anywhere in the staged source: Unable to
determine from source code.

Content is derived strictly from the staged source:

- `SPM155CL.CLP` (controller, 72 lines)
- `SPM155.RPG` (selection panel, 360 lines)
- `SPM155FM.DSPF` (display file, 105 lines, one record format: SCRN1)
- `SST632.RPG` (staged shared multi-school picker, used on the F2 path)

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

Examination fees are receipted in advance and later adjusted into the examin-
ation income line; this module is how a user asks the system to produce the
listings that support that adjustment for one month. Two report variants are
offered, both selectable on one screen (source: panel labels, DSPF lines 73-77):

- **Report 1 -- Details by School,Student Number**: the individual adjustment
  lines, one per school and student number.
- **Report 2 -- Summary By School**: the per-school summary.

Both variants are produced by a single batch job: `SPM156JQ`, submitted under
job name `RIAEI_EI`. That job receives the report month, the two report flags,
the school-scope mode flag and the name of a work member that lists the chosen
schools. The exact content, sort order, totals and print layout of either
report: Unable to determine from source code (SPM156JQ is not staged).

The interactive panel is a single green-screen form (title "RIA EI Adj To EI
Listing", DSPF line 102). It shows the signed-on user's school field (blank =
all authorised schools, a 3-digit school number, or a multi-selection opened
with F2), the report month in YYYYMM form (never in the future), the two report
checkboxes, and the schedule fields (Run at Date DD/MM/YYYY, Run at Time
HH:MM:SS). F1 returns without doing anything, F2 opens the shared multi-school
picker, F7 accepts the selection and releases the job.

## 2. How to Access This Module

The module is the menu entry "Exam RIA Adj To EI Listing" (S No 663 in the
module reference; the menu number and menu file are not carried in the program
source -- Unable to determine from source code.). The menu calls the controller
`SPM155CL`, which first prepares a fresh, private member of the pending-jobs
work file `WRKDLC` and then runs the selection panel `SPM155`.

**No authorization call at all.** `SPM155CL` contains no call to `SGM580`, no
call to `GETUSR`, and no program-name (PRGNM) / user-group (USRGRP) / minimum-
level (MINLVL) authorization parameters of any kind. This is a deviation from
the family standard (compare S651/SPM798, whose controller calls SGM580 with
user group SCH and minimum level 1). Entry is therefore guarded only by menu
presentation and IBM i object authority; school-level control happens inside
the panel (section 9).

## 3. User Stories

Summarised here; the full stories with acceptance criteria are in the User
Stories document and are embedded verbatim in the Complete Functional
Specification (section 9):

- **US-01** As a finance/exam administration user, I want to request the
  monthly exam receipt-in-advance adjustment listing for one month.
- **US-02** As a finance/exam administration user, I want to choose whether the
  job produces the detail listing, the by-school summary, or both.
- **US-03** As a finance/exam administration user, I want to choose which
  schools the listing covers: one school, a picked set, or all schools I am
  authorised for.
- **US-04** As a finance/exam administration user, I want to run the job now or
  book it for a specific future date and time.
- **US-05** As a school administrator, I must not be able to request listings
  for schools I am not authorised to see.
- **US-06** As any user, if I change my mind I want to cancel and leave nothing
  behind.
- **US-07** As a finance/exam administration user, I want confirmation that my
  job has actually been queued, and to know which job it is.

## 4. Business Rules

### BR-01 -- Every invocation gets its own private work member
Before the panel is even opened, the controller obtains a new member name
(`MBRGET`), creates that member in the pending-jobs file `WRKDLC` (`ADDMBR`)
and overrides `WRKDLC` to that member for the whole job step, so the panel and
the school picker read and write only that member
(SPM155CL.CLP lines 31-33).

### BR-02 -- The panel parameter set is the whole hand-off
`SPM155` is called with exactly seven parameters: report month (6-digit
numeric, YYYYMM), report-1 flag, report-2 flag, the multi-school flag, run-at
date (6-digit numeric), run-at time, and a cancel/accept code that comes back as
'KA' (cancelled), 'OK' (accepted) or blanks (SPM155CL.CLP lines 35-36; SPM155.RPG
*ENTRY PLIST lines 25-32).

### BR-03 -- The controller performs no authorization check
There is no `SGM580` call, no `GETUSR` call and no program-name/user-group/
minimum-level check anywhere in `SPM155CL` (whole file, lines 9-72). The
controller's only gatekeeping is that it must be the program that creates the
work member before the panel runs (SPM155CL.CLP lines 31-33).

### BR-04 -- The panel never writes anything unless it is accepted
Every validation failure returns to the screen without writing a school record
and without submitting a job; only the F7 accept path reaches the write
subroutine and the 'OK' return code (SPM155.RPG lines 78-237 for the failure
exits, 241-246 for the accept path).

### BR-05 -- F1 cancels; the controller then deletes the member
F1 (Cmd 01) sets the cancel code 'KA' and returns immediately; the controller
sees 'KA', jumps straight to its cleanup label and calls `ZAPMBR` to remove the
member, then releases the file override. No job is submitted (SPM155.RPG lines
49-52; SPM155CL.CLP lines 38-40, 70-72).

### BR-06 -- F7 accepts, registers the chosen school and releases the job
On F7 (Cmd 07) the panel runs its registration step: in single-school mode a
non-zero school number sets the multi-school flag to 'Y', copies the school into
the work-record store field and writes a `WRKDLC` record only when that school
is not already registered in the member; a zero (blank) school sets the flag to
'N'. The return code becomes 'OK' and the program ends. In multi-school mode the
records were already written by the picker, so the panel writes nothing
(SPM155.RPG lines 241-246, 255-271).

### BR-07 -- The signed-on user must exist in the user master, and a miss is silent
The panel looks the signed-on user profile (taken from the job) up in the user
master `MENUPRF` and keeps the internal user number; if the user is not
registered the number silently becomes 0 -- no message is issued. Because the
school-authority service is called with that number, an unregistered user can
never pass a school check and only ever sees the "does not exist" / "not
authorised" texts (SPM155.RPG lines 18-19, 38-40; see section 11).

### BR-08 -- School scope has exactly three modes
(a) **Blank school** -- all schools the user is authorised for; the screen shows
the caption "(Blank = all authorised schools)" and the accepted run carries mode
'N' (SPM155.RPG INIT lines 311-315, CHKSTR line 282-283, WRTDTA lines 267-269).
(b) **A 3-digit school number** -- validated by BR-09.
(c) **A multi-selection** -- F2 (Cmd 02) opens the shared picker `SST632`; when
at least one school was selected the school field is write-protected and shows
the caption "Multi-selected"; when nothing was selected the field is released
again and the mode is reset to 'N' (SPM155.RPG lines 57-71).

### BR-09 -- A typed school must exist in the school table and must be authorised
When a school number is typed (and the panel is not in multi-school mode), the
number is looked up in the school table `TBLSTR`; a miss gives the error
"School selected does not exist." A hit then calls the shared authority service
`SGM527` with (internal user number, school number), and any answer other than
'Y' gives "You are not authorised to access this school." In both cases the
school field is flagged and the panel re-displays. On success the school name is
shown next to the number (SPM155.RPG CHKSTR, lines 275-306).

### BR-10 -- The multi-school picker owns the member contents
`SST632` lists the schools the user may select, checks each candidate with the
same authority service, clears the work member when the picker is entered and
then writes one record per selected school. Re-entering the picker therefore
resets any earlier selection (SST632.RPG CLRFLE and WRTFLE sections; SPM155.RPG
lines 57-60).

### BR-11 -- School scope is not re-checked in multi-school mode
While the picker mode is active the panel skips its own school validation
entirely -- the validation step is conditional on the school field not being
write-protected. All school control in that mode comes from what the picker
wrote into the member (SPM155.RPG line 74).

### BR-12 -- Report month is mandatory
A zero (blank) report month is rejected with "Report month must not be blank !"
and the month field is flagged (SPM155.RPG lines 78-82).

### BR-13 -- Report month must describe a real month
The YYYYMM value is turned into the first day of that month (day 01 is
supplied), converted to day-month-year form and handed to the shared date
validity service; a bad month (for example month 13) is rejected with
"Report month must be in YYYYMM format." (SPM155.RPG lines 83-105).

### BR-14 -- Report month must be within the supported year range
The same date is then range-checked by the shared year-range service, which
supplies its own message text that is displayed verbatim in the error line
(SPM155.RPG lines 107-115).

### BR-15 -- Report month can never be in the future
The current system year/month is derived once at start-up; a report month
greater than it is rejected with "Report month must be <= system month." The
current month itself is allowed (the test is strictly greater than)
(SPM155.RPG lines 117-121; system month built in INIT, lines 335-342).

### BR-16 -- At least one of the two reports must be ticked
Neither Report 1 nor Report 2 ticked with 'X' is rejected with "At least one
report must be selected." Both may be ticked together; the source imposes no
restriction on the combination. Note: the test only requires that at least one
box contains 'X', so a stray letter in the other box is not challenged and is
forwarded to the batch job as a report flag -- the message "Please use 'X'
only" that exists in the message list can never appear (SPM155.RPG lines
123-128; message list lines 349-360).

### BR-17 -- Scheduling is optional and both fields blank means run now
When both Run at Date and Run at Time are zero, all schedule validation is
skipped and the controller submits the job immediately; anything else is
validated first (SPM155.RPG lines 130-138, 239; SPM155CL.CLP lines 53, 63-68).

### BR-18 -- Run at date must be a real, supported date
If a time was entered but the date is zero, the date is rejected as "Invalid
Run at Date entered." Otherwise the 8-digit screen date (DD/MM/YYYY) is split
into century and date by the shared service, calendar-checked (else the same
"Invalid Run at Date entered." message) and year-range-checked by the year-range
service, whose message text is displayed verbatim (SPM155.RPG lines 142-174).

### BR-19 -- Run at date cannot be in the past
The converted scheduled date is compared with today (derived once at start-up):
an earlier date -- including an earlier century -- is rejected with "Run at Date
cannot be before Current Date." Today itself is accepted (strict less-than)
(SPM155.RPG lines 176-199).

### BR-20 -- Run at time is required whenever a date was given
A zero time together with a date is rejected with "Run at Time can only be 0 if
the Run at Date is blank." (SPM155.RPG lines 202-206).

### BR-21 -- Run at time must be a real clock time, and not already past
A time below zero or above 235959, or with a minute or second component above
59, is rejected with "Invalid Run at Time entered." When the scheduled date is
today, a time earlier than the current system time is rejected with the same
message; a time equal to "now" is accepted (SPM155.RPG lines 208-237).

### BR-22 -- The accepted run becomes one batch job on the configured job queue
After a clean accept the controller reads system option 8228 through the shared
option-lookup service to obtain the target job queue name, converts the report
month to character, and submits `CALL PGM(SPM156JQ)` with (month as character,
report-1 flag, report-2 flag, mode flag, member name) under job name
`RIAEI_EI` on that queue (SPM155CL.CLP lines 44-58, 63-66). What the option-8228
value means beyond "the job queue used by this family of listing controllers"
is maintained outside this module's source (the same option number is used by
the great majority of the staged listing controllers).

### BR-23 -- Scheduled runs use the job scheduler; unscheduled runs start at once
If the panel returned a run-at date the controller submits the same job with
`SCDDATE`/`SCDTIME` set from that date and time; if the run-at date is zero it
submits without schedule attributes, so the job is released for immediate
processing. Both paths end with the shared job-queue confirmation panel
(SPM155CL.CLP lines 53-61 and 63-68).

### BR-24 -- The batch job receives the member name, not the school data
`SPM156JQ` is passed only the member name; it is expected to read the `WRKDLC`
member itself for the selected schools. Whether and how it filters by the
requesting user's authority: Unable to determine from source code
(SPM155CL.CLP lines 56-58, 63-66).

### BR-25 -- Only a cancelled run cleans the member up
The member is created before the panel runs and is deleted only on the cancel
('KA') return. An accepted run leaves the member in place for the batch job;
cleanup after the job runs is not performed by any staged source for this
module (SPM155CL.CLP lines 31-33, 70).

### BR-26 -- Screen identity comes from shared tables, the title is fixed text
The two control lines at the top and bottom of the panel are filled from the
single control record of `MENUCTL`; the school captions come from the panel's
own caption list (DSC,2 "(Blank = all authorised schools)" and DSC,3 "Multi-
selected"); the panel title "RIA EI Adj To EI Listing" and the program
reference "SPM155" are fixed text in the screen definition
(SPM155.RPG lines 34-36, 65, 68, 283, 313; SPM155FM.DSPF lines 16-20, 102-105).

### BR-27 -- Function keys are exactly F1, F2 and F7
The screen enables only CF01, CF02 and CF07 and the panel tests only those three
function-key indicators. The legacy "Cmd 01 / 02 / 07" legend printed at the
bottom of the screen maps to F1 = Return, F2 = Multi School, F7 = Accept
Selections (Cmd nn = Fn, no letter O) (SPM155FM.DSPF lines 9-11, 35-38, 63;
SPM155.RPG lines 48-52, 54-57, 241-246).

### BR-28 -- Errors are shown one at a time on a single error line
Each failed check writes one message into the 60-character error line at row 21
(blinking, high intensity), flags the offending field for prompting, and returns
to the screen; at the top of every pass the field-flagging for the school, the
month and indicators 25-32 is cleared, so only the current failure is shown.
The multi-school write-protect flag deliberately survives across passes
(SPM155.RPG lines 45-47; SPM155FM.DSPF lines 32-33, 46-99).

## 5. Process Flow

1. Menu option S663 calls `SPM155CL`: a new `WRKDLC` member is obtained from
   `MBRGET`, created by `ADDMBR`, and overridden for the job step.
2. `SPM155` starts: control lines read from `MENUCTL`, internal user number from
   `MENUPRF`, then INIT (defaults, system date, current system month).
3. Panel loop on SCRN1: F1 cancels; F2 opens the `SST632` picker; Enter
   validates the school (school table plus authority service), the report month
   (mandatory, real, in range, not future), the report checkboxes and the
   schedule fields; F7 accepts.
4. Accept: register the single school in the member (single-school mode only),
   return code 'OK'.
5. Controller: 'KA' -> delete member and exit; otherwise resolve the job queue
   from option 8228 and submit `SPM156JQ` as job `RIAEI_EI` -- immediately, or
   with the scheduled start date/time -- then show the job-queue confirmation.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S663 Exam RIA Adj To EI Listing] --> B[Controller SPM155CL]
  B --> C[MBRGET and ADDMBR create private WRKDLC member]
  C --> D[Selection panel SPM155]
  D --> E{Key pressed}
  E -->|F1 return| F[Return code KA]
  F --> G[ZAPMBR deletes member no job submitted]
  E -->|F2 multi school| H[SST632 picker clears then writes chosen schools to member]
  H --> D
  E -->|Enter| I{School month reports and schedule valid}
  I -->|no show one message| D
  I -->|yes re-display| D
  E -->|F7 accept| J[Register school in WRKDLC return code OK]
  J --> K[Read option 8228 to get target job queue]
  K --> L{Run at date entered}
  L -->|no| M[Submit SPM156JQ immediately]
  L -->|yes| N[Submit SPM156JQ scheduled with date and time]
  M --> O[Confirm job RIAEI_EI queued then release overrides]
  N --> O
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / field flagged |
|---|---|---|---|
| V1 | School number | must exist in the school table | ERR,1 / school field |
| V2 | School number | authority service must answer Y | ERR,2 / school field |
| V3 | Report month | required | ERR,9 / month field |
| V4 | Report month | must form a real month (day 01 assumed) | ERR,10 / month field |
| V5 | Report month | year must be within the supported range | utility message / month field |
| V6 | Report month | must not be later than the current month | ERR,11 / month field |
| V7 | Reports | at least one of the two ticked with X | ERR,3 / report field 1 only (see 11.4) |
| V8 | Run at date | required if a time was entered; must be a real, supported date | ERR,5 or utility message / date field |
| V9 | Run at date | must not be before today (today allowed) | ERR,6 / date field |
| V10 | Run at time | required when a date was entered | ERR,7 / time field |
| V11 | Run at time | between 000001 and 235959; minutes and seconds at most 59 | ERR,8 / time field |
| V12 | Run at time today | must not be earlier than the current system time | ERR,8 / time field |

All twelve rules are enforced before the accept path can be reached; none of
them is enforced again when the job actually runs.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Pending-job work file | WRKDLC (multi-member) | One private member per invocation; one record per selected school (only the store/school number is set) |
| School master / user-school list | TBLSTR | Existence check and school name display; the staged record format is keyed on school number alone |
| School access authority | SCHUAL (through the authority service SGM527) | Y/N answer for "may this user see this school" |
| User master | MENUPRF | Internal user number for the signed-on profile |
| Menu control | MENUCTL | Screen header and footer control lines (single record) |
| System options | OPTIONS (read through MENU16) | Option 8228 names the target job queue |
| Member-name sequence | MBRROLL (through MBRGET) | Hands out the next work-member name |
| Report job request | no physical file -- parameter set | Month, two report flags, mode flag, member name, schedule |
| Screen file | SPM155FM | SCRN1 |
| Exam receipt / exam income data | Unable to determine from source code | Read and listed by the batch job SPM156JQ (not staged) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SPM156JQ (job name RIAEI_EI) | Out (SBMJOB) | The batch report job; source not staged |
| SST632 | Out (CALL, F2) | Multi-school picker; clears and fills the work member |
| SGM527 | Out (CALL) | School-authority check, returns Y/N |
| SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE | Out (CALL) | Date format, calendar and year-range services |
| MBRGET, ADDMBR, ZAPMBR | Out (CALL, via controller) | Work-member allocate / create / delete |
| MENU16 (OPTIONS option 8228) | Out (CALL, via controller) | Resolve the target job queue |
| MSGJOBQ | Out (CALL, via controller) | Show the "job submitted" confirmation for RIAEI_EI |

## 9. Security and Authorization

- **No entry-level check.** The controller calls neither `SGM580` nor `GETUSR`,
  and passes no program name, user group or minimum access level anywhere
  (BR-03). The effective gate for opening the module is menu presentation plus
  IBM i object authority on the controller, the panel, the screen file and
  `WRKDLC`.
- **School-level control is inside the panel.** A typed school must exist in the
  school table and must be answered 'Y' by the shared authority service `SGM527`
  for the caller's internal user number (BR-09). In picker mode `SST632` applies
  the same authority service before any school can be selected.
- **All-schools mode is not filtered here.** A blank school (mode 'N') is passed
  straight to the batch job; no per-school filtering happens in this module.
  Whether `SPM156JQ` restricts the listing to the requester's authorised
  schools: Unable to determine from source code.
- **Identity depends on a user-master row.** An unregistered profile silently
  gets internal user number 0, which cannot pass any school check (BR-07).
- **Calling the panel directly is unsafe by design.** `SPM155` relies on the
  controller having created and overridden the `WRKDLC` member; calling it
  without `SPM155CL` leaves it writing into the default member of `WRKDLC`.

## 10. Error Messages

Eleven messages are defined in the panel's message list (source lines 349-360);
the list is declared for 13 entries, so positions 12 and 13 are blank.

| Ref | Text (verbatim) |
|---|---|
| ERR,1 | School selected does not exist. |
| ERR,2 | You are not authorised to access this school. |
| ERR,3 | At least one report must be selected. |
| ERR,4 | Please use 'X' only (defined, never triggered -- see 11.4) |
| ERR,5 | Invalid Run at Date entered. |
| ERR,6 | Run at Date cannot be before Current Date. |
| ERR,7 | Run at Time can only be 0 if the Run at Date is blank. |
| ERR,8 | Invalid Run at Time entered. |
| ERR,9 | Report month must not be blank ! |
| ERR,10 | Report month must be in YYYYMM format. |
| ERR,11 | Report month must be <= system month. |

Two shared services place their own text in the same error line: the year-range
service (`DAT506`, 34-character message) for both the report month and the run-
at date. Captions used next to the school field: "(Blank = all)" (defined but
never used) and "(Blank = all authorised schools)" / "Multi-selected".

## 11. Known Gaps and Business Risks

1. **SPM156JQ is not staged.** Report content, layout, totals, the underlying
   exam receipt/income files, and any school filtering inside the job cannot be
   documented: Unable to determine from source code. This is the single largest
   gap for this module.
2. **No entry authorization call** (BR-03): anyone who can reach the menu, or
   who can call `SPM155CL` directly, can queue the listing job.
3. **Unregistered user is misdiagnosed** (BR-07): a missing `MENUPRF` row
   produces "School selected does not exist." rather than a user-registration
   message.
4. **Checkbox domain is not enforced** (BR-16): the test only fails when
   neither box contains 'X', so a stray letter in one box is accepted as long as
   the other box holds 'X', and that letter is forwarded to the batch job as a
   report flag; the ERR,4 "use 'X' only" text is dead.
5. **The key list declared for the school check is not used.** The panel defines
   a two-field key list (internal user number + school number) but the actual
   look-up passes only the school number, and the staged `TBLSTR` record format
   is keyed on school number alone. "Does the school exist" and "may this user
   see it" are therefore two separate checks, the second one entirely dependent
   on `SGM527` (SPM155.RPG lines 277-279 vs line 285).
6. **Second report checkbox never highlights.** The screen prompts report 1 on
   one field flag and report 2 on a different flag, but the panel only ever sets
   the first one, so a missing report selection highlights only Report 1
   (SPM155.RPG line 125; SPM155FM.DSPF lines 65-68, 78-81).
7. **Accepted runs leave the member behind** (BR-25). Nothing in the staged
   source deletes an accepted run's member, so orphan members accumulate unless
   the (unstaged) batch job cleans them up.
8. **No monitor in the controller.** If `SBMJOB` or any step after member
   creation fails, the controller escapes without deleting the member.
9. **Job-queue name is truncated.** The option value is a 10-character field but
   the controller stores it in an 8-character variable before using it as the
   job queue name (SPM155CL.CLP lines 23, 50).
10. **Copy-paste residue on the screen**: the record text still says "Event
    performance reporting selection screen", which does not describe this
    module (SPM155FM.DSPF lines 16-17).
11. **The abbreviation "EI" is not defined in the source**; the business
    definition of what is being adjusted into "EI" must come from the business
    owners (see About This Document).

## 12. Considerations for Modernisation

- Replace the `WRKDLC` member-as-handoff (plus `MBRGET`/`ADDMBR`/`ZAPMBR` and
  the name-sequence file) with a parameter table or a direct request record
  keyed by request id; the school list is the only payload that needs
  persisting.
- Add a real entry authorization step (SGM580-equivalent) and a distinct
  "user not registered in the user master" message (BR-03, BR-07).
- Enforce the checkbox domain ('X' or blank) and wire ERR,4 or delete it; align
  the report-2 prompting flag so both checkboxes behave the same way (11.4,
  11.6).
- Move the twelve validation rules to a shared schedule/request validator: they
  are the same rule set used by the sibling listing controllers of this family
  (the corresponding block in SPM122 is identical line for line), which makes
  them a single reusable component rather than roughly a hundred copied lines
  in every controller.
- Map scheduling 1:1 onto a modern job scheduler (submit-now vs cron-style
  one-off), and replace the option-8228 job-queue lookup with configuration.
- Recover or rewrite `SPM156JQ` first: without it the module has no documented
  output, and the RIA-to-EI business rule set is unverifiable.

## 13. Modification History

| Date | Change |
|---|---|
| 2026-12-20 | Initial reverse-engineered document generated from staged sources: SPM155CL.CLP (72 lines), SPM155.RPG (360 lines: 82 column-7 full-comment lines, 0 column-7 modification-comment lines), SPM155FM.DSPF (105 lines), plus staged SST632.RPG / SGM527.rpg / TBLSTR.pf / WRKDLC.pf / MENUPRF.pf / MENUCTL.pf. Header comment lines 1-7 and 17 of SPM155.RPG carry non-printable bytes in the sequence area (column 5); those lines are column-7 '*' comments and every line with a blank column 7 was parsed as active code. |

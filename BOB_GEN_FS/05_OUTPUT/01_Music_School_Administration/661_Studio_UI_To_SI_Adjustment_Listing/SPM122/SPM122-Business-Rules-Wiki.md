# Studio UI To SI Adjustment Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S661 | Primary Program: SPM122 | Controller: SPM122CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio UI To SI
Adjustment Listing** module (menu S661). The module is the selection panel for a
pair of studio revenue-adjustment reports: the user picks the report month, which
of the two reports to produce, which schools to cover, and (optionally) a future
run date/time. On acceptance the controller submits the batch report job
**SPM123JQ** -- immediately or at the scheduled time. The actual report generation
lives entirely in SPM123JQ, whose source is not staged; what this module governs is
the selection, validation, school-registration and job-submission behaviour.

The content is derived strictly from the staged source:

- `SPM122CL.CLP` (controller, 75 lines)
- `SPM122.RPG` (selection panel, 366 lines)
- `SPM122FM.DSPF` (display file, 184 lines, 1 record format: SCRN1)
- `SST632.RPG` (staged shared "multi-school select" utility, 232 lines, for the
  multi-school path)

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

Studio income is posted under revenue categories; two of them are the source
("UI") and destination ("SI") of a periodic adjustment. This module lets a user
request the listings that support that adjustment:

- **Report 1 -- Details by School, Student/Payer#**: the individual adjustment
  lines.
- **Report 2 -- Summary By School**: the per-school summary.

Both reports are produced by one batch job (SPM123JQ, job name SDO_UICI) that
receives the month, the two report flags, the school-scope mode, and the name of
a work member listing the selected schools. The listing content itself is
"Unable to determine from source code." -- SPM123JQ is not among the staged
sources.

The interactive panel: shows the user's identity context (internal user number
from the user master), a school field (blank = all authorised schools, a
3-digit school number, or a multi-selection via F2), the report month
(YYYYMM, never in the future), the two report checkboxes, and the schedule
fields (Run at Date DD/MM/YYYY, Run at Time HH:MM:SS). F1 returns (cancel),
F7 accepts and submits.

## 2. How to Access This Module

The module is reached from the studio/finance menu as option **S661** (exact
menu number and menu file: Unable to determine from source code.). The menu
calls the controller `SPM122CL`, which prepares a fresh work member in the
pending-jobs file WRKDLC and runs the panel `SPM122`.

**No authorization call.** `SPM122CL` contains no call to `SGM580` or `GETUSR`
(deviation from the family standard -- compare S651/SPM798 whose controller
calls SGM580). Entry is therefore guarded only by the calling menu and IBM i
object authority; school-level checks happen inside the panel (section 9).

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a finance user, I want to request the studio UI-to-SI detail
  and/or summary listing for one month.
- **US-02** As a finance user, I want to choose which schools the listing
  covers -- one school, a chosen set of schools, or all schools I am
  authorised for.
- **US-03** As a finance user, I want to run the job immediately or book it
  for a future date and time.
- **US-04** As a school administrator, I must not be able to request listings
  for schools I am not authorised to see.
- **US-05** As a finance user, if I change my mind I want to cancel without
  leaving anything behind.

## 4. Business Rules

### BR-01 -- Every invocation gets its own fresh work member
The controller calls `MBRGET` to obtain a new member name, `ADDMBR` to create
it in the pending-jobs file `WRKDLC`, and `OVRDBF FILE(WRKDLC) MBR(&MBR1)` so
the panel and the school-picker write into that member only
(SPM122CL.CLP lines 31-33).

### BR-02 -- Panel parameters are the whole hand-off
`SPM122` is called with: report month (&REPYM, 6-digit YYYYMM), report-1 and
report-2 checkbox flags, the multi-school flag (&MTRNUM), run-at date and
time, and a cancel/accept code (&CANCOD) returned as 'KA' (cancel), 'OK'
(accepted) or blanks (SPM122CL.CLP lines 35-36; SPM122.RPG *ENTRY PLIST).

### BR-03 -- Accept submits SPM123JQ; cancel deletes the work member
If the panel returns 'KA' the controller calls `ZAPMBR` to delete the work
member and exits without submitting. Otherwise it submits
`CALL PGM(SPM123JQ) PARM(&REPYMC &REP1 &REP2 &MTRNUM &MBR1)` with job name
SDO_UICI to the job queue returned by `MENU16` for control option 8228
(OPTIONS-file driven); a scheduled run adds `SCDDATE`/`SCDTIME`, an
unscheduled run is submitted immediately. Either way `MSGJOBQ` displays the
"job submitted" confirmation for SDO_UICI (SPM122CL.CLP lines 38-68).

### BR-04 -- The user must exist in the user master MENUPRF
The panel chains `MENUPRF` by the signed-on user profile (from the job) and
takes the internal user number `MENUSR`; if the user is not found the number
silently becomes 0 (SPM122.RPG lines 39-41). With user number 0 no school can
ever pass the store-list check BR-06, so every school entry fails with
"School selected does not exist." -- an unhelpful message for a missing-user
problem (see section 11).

### BR-05 -- School scope has exactly three modes
(a) School number blank: all schools the user is authorised for; the screen
shows "(Blank = all authorised schools)" and the accepted run sets the
multi-school flag to 'N' (SPM122.RPG INIT, CHKSTR, WRTDTA).
(b) A 3-digit school number entered: validated by BR-06.
(c) F2 (Cmd 02) opens the shared multi-school picker `SST632`; if schools were
selected the school field is write-protected and shows "Multi-selected"
(SPM122.RPG lines 58-71). The picker itself clears the work member and writes
one WRKDLC record per selected school, checking every candidate school with
`SGM527` (SST632.RPG CLRFLE/WRTFLE sections).

### BR-06 -- An entered school must be in the user's school list and authorised
The school number is chained in `TBLSTR` keyed by (internal user number,
school number): a miss gives ERR,1 "School selected does not exist." (the
list of a school's entries is per user). A hit then calls `SGM527` with
(user number, school number); any reply other than 'Y' gives ERR,2 "You are
not authorised to access this school." (SPM122.RPG CHKSTR, lines 277-308).

### BR-07 -- Report month: required, real, and never in the future
Blank month gives ERR,9 "Report month must not be blank !". The YYYYMM value
is turned into the first day of that month, converted via `DAT507`, format-
checked via `SGM525` (else ERR,10 "Report month must be in YYYYMM format.")
and range-checked via `DAT506` (which supplies its own message text). Finally
a month greater than the system year/month gives ERR,11 "Report month must be
<= system month." (SPM122.RPG lines 79-122; WSYSYM is built in INIT from the
system date).

### BR-08 -- At least one report must be ticked
Neither Report 1 nor Report 2 ticked with 'X' gives ERR,3 "At least one
report must be selected." (SPM122.RPG lines 124-129). Note: any non-blank,
non-'X' character in a checkbox passes this test -- the ERR,4 text "Please
use 'X' only" exists in the message list but is never triggered (dead
message, see section 11).

### BR-09 -- Schedule validation (skipped entirely when both fields blank)
When both Run at Date and Run at Time are zero all schedule checks are
skipped and the run submits immediately. Otherwise: date zero with a time
given gives ERR,5 "Invalid Run at Date entered."; the date is split by
`DAT505` and calendar-checked by `IDATE` (else ERR,5); the year is range-
checked by `DAT506` (utility's own message); a scheduled date earlier than
today gives ERR,6 "Run at Date cannot be before Current Date." -- today is
allowed (strict less-than test). (SPM122.RPG lines 131-199.)

### BR-10 -- Schedule time: required when a date was given, and a real clock time
With a date present, zero time gives ERR,7 "Run at Time can only be 0 if the
Run at Date is blank." A time outside 000001-235959, or with minutes or
seconds above 59, gives ERR,8 "Invalid Run at Time entered." On the current
day a time earlier than the system time is rejected with ERR,8 (a time equal
to "now" is accepted). (SPM122.RPG lines 201-238; the minutes/seconds
extracts land in 2-digit fields, which yields the true minute/second parts.)

### BR-11 -- Accepting registers the chosen school and releases the job
F7 (Cmd 07) accepts: in single-school mode a non-zero school number sets the
multi-school flag to 'Y', copies the school into the work-record store field
and writes a `WRKDLC` record when that school is not already registered in
the member; a zero school (all authorised schools) sets the flag to 'N'. The
cancel code becomes 'OK' and the program returns
(SPM122.RPG SKIP/ENDPGM/WRTDTA, lines 240-273). In multi-school mode the
records were already written by SST632 (BR-05c).

### BR-12 -- Cancelling leaves nothing behind
F1 (Cmd 01) sets the cancel code 'KA' and returns; the controller deletes the
work member (BR-03). No job is submitted.

### BR-13 -- Screen identity and captions come from shared tables
The control/title lines come from `MENUCTL` record 1 (chained once at start
into CTLCTR/CTLSCR); the panel title is the E-list entry TTL,1 "Studio UI Adj
To SI Listings"; the school captions are DSC,2 "(Blank = all authorised
schools)" and DSC,3 "Multi-selected" (SPM122.RPG lines 35-37, 312-317, 349-
354).

### BR-14 -- The submitted job carries only the member name, not the data
SPM123JQ receives the report month (as character), the two checkbox flags,
the multi-school flag and the member name; it is expected to read WRKDLC
member &MBR1 for the selected schools. The exact use is "Unable to determine
from source code." (SPM122CL.CLP lines 56-58, 63-66.)

### BR-15 -- One member per invocation; the member survives an accepted run
The member is created before the panel runs and is deleted only on cancel. An
accepted run's member is left in place for the batch job to read; cleanup is
the batch job's responsibility (SPM122CL.CLP lines 31-33, 70-71).

### BR-16 -- Function keys are exactly F1 (return), F2 (multi school), F7 (accept)
The display file enables CF01, CF02 and CF07 only; the program tests the
function-key indicators *INKA (F1), *INKB (F2) and *INGK (F7). The legacy
"Cmd 01/02/07" legend is printed at the bottom of the screen; the program
resets indicators 21/23 and 25-32 on every pass
(SPM122.RPG lines 46-48, 50, 58, 242-247; SPM122FM.DSPF lines 9-11).

### BR-17 -- Field display rules
School number: display-only when write-protected (indicator 22), highlight/
position-cursor on error (21); report month: reverse-image prompt on error
(23), EDTCDE(4); checkboxes error prompt on 27; run-at date/time prompts on
31/32 with DD/MM/YYYY and HH:MM:SS edit words. The panel is KEEP+BLINK with
its own error line (ERROR, blinking, line 21) and a control line (CTLSCR,
line 22) (SPM122FM.DSPF).

## 5. Process Flow

1. Menu option S661 calls `SPM122CL`: fresh WRKDLC member via MBRGET/ADDMBR,
   OVRDBF to it.
2. `SPM122`: MENUCTL caption, MENUPRF user lookup, INIT (defaults, system
   date, WSYSYM).
3. Panel loop (SCRN1): F1 cancel; F2 multi-school picker (SST632); Enter
   validates school (TBLSTR + SGM527), report month (SGM525/DAT506/<=system
   month), report checkboxes, schedule (DAT505/IDATE/DAT506/date/time rules).
4. F7 accept: WRKDLC school registration (single-school mode), CANCOD='OK'.
5. Controller: cancel -> ZAPMBR and exit; accept -> read job queue via MENU16
   option 8228, submit SPM123JQ (immediately, or SCDDATE/SCDTIME scheduled),
   confirm via MSGJOBQ.

```mermaid
flowchart TD
  A[Menu S661] --> B[Controller SPM122CL]
  B --> C[MBRGET and ADDMBR new WRKDLC member]
  C --> D[Selection panel SPM122]
  D --> E{Key}
  E -->|F1 return| F[CANCOD KA]
  E -->|F2 multi school| G[SST632 picker writes schools to member]
  G --> D
  E -->|Enter| H{School month reports schedule valid}
  H -->|no| D
  H -->|yes| D
  E -->|F7 accept| I[Register school in WRKDLC CANCOD OK]
  F --> J[ZAPMBR delete member exit no job]
  I --> K[Submit SPM123JQ to job queue from option 8228]
  K --> L{Schedule entered}
  L -->|no| M[Run now]
  L -->|yes| N[Run at date and time]
  M --> O[MSGJOBQ confirm SDO_UICI]
  N --> O
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | School number | 3-digit; must exist in TBLSTR for this user | ERR,1 / 21 |
| V2 | School number | SGM527 must return Y | ERR,2 / 21 |
| V3 | Report month | required | ERR,9 / 23 |
| V4 | Report month | real YYYYMM date (SGM525/DAT507) | ERR,10 / 23 |
| V5 | Report month | valid year range (DAT506) | utility message / 23 |
| V6 | Report month | not later than system month | ERR,11 / 23 |
| V7 | Reports | at least one X | ERR,3 / 27 |
| V8 | Run at date | required if a time was entered; calendar-valid | ERR,5 / 31 |
| V9 | Run at date | not before today (today allowed) | ERR,6 / 31 |
| V10 | Run at time | required if a date was entered | ERR,7 / 32 |
| V11 | Run at time | 000001..235959, minutes/seconds <= 59 | ERR,8 / 32 |
| V12 | Run at time today | not earlier than system time | ERR,8 / 32 |

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Pending-job work file | WRKDLC (multi-member) | One member per invocation; one record per selected school |
| User-school list | TBLSTR | Schools belonging to / allowed for the user (per-user rows) |
| School authority | SCHUAL | Used inside SGM527 (and referenced by SST632's change history) |
| User master | MENUPRF | Internal user number for the current profile |
| Menu control | MENUCTL | Screen header/footer caption lines (record 1) |
| System options | OPTIONS | Option 8228: target job queue (read via MENU16) |
| Screen file | SPM122FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SPM123JQ (job SDO_UICI) | Out (SBMJOB) | The batch report job; source not staged |
| SST632 | Out (CALL) | Multi-school picker; writes WRKDLC member |
| SGM527 | Out (CALL) | School-authority check, returns Y/N |
| SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE | Out (CALL) | Date format/validity services |
| MBRGET, ADDMBR, ZAPMBR | Out (CALL, via CLP) | Work-member lifecycle |
| MENU16 (OPTIONS option 8228) | Out (CALL, via CLP) | Resolve the target job queue |
| MSGJOBQ | Out (CALL, via CLP) | Display "job submitted" confirmation |

## 9. Security and Authorization

- **No controller-level check** (no SGM580/GETUSR): entry is guarded by menu
  presentation and object authority only -- documented deviation from the
  family standard.
- **School-level control** is in the panel: TBLSTR membership (per-user school
  list) plus `SGM527` Y/N authority (BR-06). In multi-school mode SST632
  applies the same SGM527 check before a school can be selected.
- In all-schools mode (blank school) the panel itself performs **no**
  per-school check; the filtering responsibility moves into SPM123JQ, whose
  logic is not staged -- "Unable to determine from source code."
- The user must exist in MENUPRF; otherwise user number 0 makes every school
  fail as "does not exist" (BR-04).

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) |
|---|---|
| ERR,1 | School selected does not exist. |
| ERR,2 | You are not authorised to access this school. |
| ERR,3 | At least one report must be selected. |
| ERR,4 | Please use 'X' only (defined but never triggered) |
| ERR,5 | Invalid Run at Date entered. |
| ERR,6 | Run at Date cannot be before Current Date. |
| ERR,7 | Run at Time can only be 0 if the Run at Date is blank. |
| ERR,8 | Invalid Run at Time entered. |
| ERR,9 | Report month must not be blank ! |
| ERR,10 | Report month must be in YYYYMM format. |
| ERR,11 | Report month must be <= system month. |

`DAT506` may additionally place its own 34-character utility message in the
error line (run-at date year check).

## 11. Known Gaps and Business Risks

1. **SPM123JQ not staged**: the listing logic, the RA/UI/SI category semantics
   and the WRKDLC cleanup after a successful run cannot be documented from
   source.
2. **No entry-level authorization call** (section 9) -- a user calling SPM122
   directly bypasses any menu gate.
3. **MENUPRF miss is silent** (user number 0, BR-04): the resulting message
   blames the school, not the missing user record.
4. **Checkbox values other than X pass** (BR-08): the ERR,4 "use X only"
   message is dead code; odd characters are handed to the batch job.
5. The DSPF carries a leftover TEXT('Event performance reporting selection
   screen') that does not describe this module.
6. Accepted runs never delete their WRKDLC member from this module -- orphan
   members accumulate unless SPM123JQ (unstaged) cleans them.

## 12. Considerations for Modernisation

- Keep the three-mode school scope (blank/single/multi) and the
  member-as-handoff only until the work file is replaced by a parameter
  table or direct export; then retire WRKDLC/MBRGET/ZAPMBR entirely.
- Enforce the checkbox domain ('X' or blank) properly and wire ERR,4 or drop
  it.
- Add a real authorization gate at entry (SGM580-equivalent) and a distinct
  "user not registered" message (BR-04).
- Scheduling maps 1:1 onto a scheduler/job-scheduler today; SCDDATE/SCDTIME +
  MSGJOBQ can become a submit-and-confirm service.

## 13. Modification History

| Date | Change |
|---|---|
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SPM122CL.CLP 75 lines, SPM122.RPG 366 lines, SPM122FM.DSPF 184 lines, SST632.RPG 232 lines). First draft of this document misdescribed the module (register-scan semantics); it was rewritten in full the same day after complete re-read of the source. |

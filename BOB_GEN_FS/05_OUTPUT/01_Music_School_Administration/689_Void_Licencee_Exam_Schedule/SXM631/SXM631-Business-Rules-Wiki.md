# Void Licencee Exam Schedule

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S689 | Version 2.0 (Business View) | December 2026
Programs: SXM631CL (controller) / SXM631 (panel) / SXM631FM (display file)

---

## About This Document

This wiki describes, in business language, how the **Void Licencee Exam
Schedule** function works: what an operator can do with it, what the system
checks, what changes are made, and where the documented behaviour diverges
from what the source code actually does. It is one of four deliverables for
module S689; the companion documents are the User Stories wiki, the ERD and
the Complete Functional Specification (which embeds this document verbatim in
section 8).

Screen field names in this document are the on-screen labels, not the RPG
field names. Where a behaviour cannot be traced from the staged source, the
document states "Unable to determine from source code."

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

Void Licencee Exam Schedule is the screen through which an authorised school
user cancels (voids) an examination schedule batch that has been entered in
error, withdrawn, or superseded.

The screen is a **single-record enquiry-and-void panel**, not a list:

- One "Examination Batch#" box is on the screen at a time.
- Pressing **Enter** (or F3) displays the full detail of that batch: centre,
  date, exam code and description, start/end times, all four tea-break and
  lunch time pairs, schedule status with its description, up to three
  examiners (number, type, name), and the creation/update audit block.
- Pressing **F7 (Cmd 07 = Confirm Void)** after reviewing the detail performs
  the void immediately. There is no separate confirmation prompt: the key on
  which the operator confirms is the key on which the data is changed.

A "void" in this system is a **status change, not a deletion**. The batch
header is marked void, every exam detail line in the batch that is not already
void is marked void, the session records that reference the batch have their
session dates cleared (and, where the session pointed at this batch, the batch
references are removed), and the linked application is reset to "active"
status. No record is deleted anywhere in this module.

The panel also offers:

- **F2 (Cmd 02 = Srch Schedule Batch)**: an interactive batch-search screen
  (a separate program) from which the operator picks a batch by scrolling;
  the chosen batch is returned to this screen and its detail is displayed.
- **F3 (Cmd 03 = View Detail)**: a "display only" call into a separate
  schedule-detail presentation program.
- **F8 / the roll-down key**: move to the next / previous schedule batch in
  sequence without typing its number.

No printed or spooled output is produced by this module, and no batch job is
submitted; everything runs inside the interactive job.

## 2. How to Access This Module

- Menu option **S689** launches controller `SXM631CL`.
- The controller retrieves the signed-on user profile (`RTVUSRPRF`) and calls
  the shared school-user authorization program **SGM580** with user group
  **SCH**, minimum access level **1** and program name **'SXM631'**.
- If SGM580 does not return 'OK', the controller ends and the panel never
  runs. The operator sees SGM580's own error screen (one of: school user does
  not exist, access level below minimum, no access level set, program access
  level needed).
- On success the controller calls the panel program `SXM631` passing the
  internal user number only.
- There is **no batch job** (no SBMJOB, no job queue, no work member): the
  screen, the checks and the updates all happen in the caller's job.

## 3. User Stories

See the companion file `SXM631-User-Stories.md`. In one line each:

- US-01: As an admin I can void a batch by typing its number and confirming with F7.
- US-02: As an admin I can find a batch I do not know the number of, via F2 search.
- US-03: As an admin I can step through neighbouring batches with roll-up / roll-down.
- US-04: As an admin I can read the full schedule detail before I void.
- US-05: As an admin I can see a schedule's examiners, times and audit trail at a glance.
- US-06: As an admin I am blocked from voiding a schedule that has completed exam lines.
- US-07: As an admin I am blocked from voiding a schedule that is not in "scheduled" status.
- US-08: As an admin I am blocked from voiding a fundamental exam schedule.
- US-09: As an auditor I can see who voided each batch, when, from the audit fields.
- US-10: As an admin I never see a batch or perform an action outside my school authorization.

## 4. Business Rules

### BR-01 -- Only authorised school users reach the screen

Access is gated by SGM580 before the panel exists: user group 'SCH', minimum
level 1, program 'SXM631'. Anything SGM580 rejects stops at SGM580's own
screen; this module never sees the user.

### BR-02 -- The screen holds exactly one batch at a time

There is one "Examination Batch#" input box and no subfile. Every action
(search, roll, detail, void) operates on that single batch number.

### BR-03 -- The batch number may be typed or searched

The operator may type a number in the box, or press F2 to open the Exam
Schedule Batch Search screen (program SXM558, a separate module) and pick a
batch there. The search program returns the chosen batch number to this
screen, which then displays that batch's detail.

### BR-04 -- A batch that does not exist is refused

If the batch number is blank/zero when the operator presses Enter, the
message "Examination Schedule Batch# cannot be blank !" appears. If the number
is non-zero but no schedule header record exists for it, the message
"Examination Schedule Batch# not exist, please check!" appears and the box is
highlighted. In both cases nothing else happens; the operator re-enters.

### BR-05 -- F3 View Detail is display only

F3 requires a non-zero batch number (otherwise the blank message of BR-04).
When the batch exists, the panel calls the schedule-detail program SXM542
with the batch number and a set of presentation parameters; the source comment
marks this call "Display Only". SXM542's source is not staged, so the exact
content of the display it produces is "Unable to determine from source
code." When the batch does not exist, F3 behaves like BR-04 (not-exist
message).

### BR-06 -- Roll-up and roll-down walk the batch sequence

- Roll-up (F8): the system finds the first schedule batch at or after the
  current number; if the current number is already past the last batch, it
  wraps to the very first batch.
- Roll-down: the system moves to the previous batch in sequence; at the first
  batch it wraps to the last batch.
- In both cases the batch box is filled with the neighbouring batch's number
  and the screen redisplayed. The detail fields are not refreshed by the roll
  keys themselves; the operator then presses Enter (or F3) to load the detail.
- Note the shared family quirk: the roll-down wrap-to-last is done by seeking
  above *HIVAL, so the "previous of the first" becomes the highest batch.

### BR-07 -- Detail display is assembled from seven lookups, all silent

On Enter (or after an F2 search) the detail panel is built from:

| Panel area | Source |
|---|---|
| Centre number + name | centre master (SFCMST) by the batch's centre number |
| Exam code + description | exam master (SGMEXM) by the batch's exam number |
| Schedule date | batch header date, converted YMD to DMY for display |
| Schedule status + description | header status letter + code-description table (TBLFLD, type 'SXSSTS') |
| Start/end time, tea-break 1/2, lunch | header time fields |
| Examiner 1-3 number and type | examiner reference (SXMENR) |
| Examiner 1-3 name | trainer master (SXMTCH) when examiner type is '0', otherwise teacher master (STCMST); the full name is built by the shared name-concatenation program SST508 |
| Created by / date / time | header creation fields + user master (SCHUSR) for the name |
| Updated by / date / time | header update fields + user master (SCHUSR) for the name |

A failed lookup is never reported: the relevant panel area simply stays blank
or zero. The operator cannot distinguish "not set" from "lookup failed".

### BR-08 -- Fundamental exam schedules are refused when their exam is not in the fundamental list

Before any void can proceed, the batch's exam number is looked up in the
fundamental-exam master (SXMECA). When that lookup **fails** and the batch
header's flag field (SXEASF) equals 'N', the panel is refused with "Fundamental
Exam Schedule is not allowd to 'VOID' !" (sic).

Documented reading: a schedule whose exam is a fundamental exam is protected
from voiding. Traceable source reading: the refusal fires exactly when the
exam is **not** found in SXMECA **and** SXEASF = 'N' -- which, read literally,
refuses schedules whose exam is not in the fundamental list. The condition and
the message text are at odds; the business meaning of the SXEASF flag value 'N'
cannot be resolved from this source alone. See section 11.

### BR-09 -- A batch with any completed exam line cannot be voided

Every exam detail line in the batch is scanned. If **any** line carries status
'C' (completed), the panel shows "Schedule had been updated, Void is not
allowed !" and stops. The message text ("had been updated") does not describe
the actual test ("a completed line exists"); operators should understand the
real rule as "voiding is refused once any exam in the batch has been
completed".

### BR-10 -- Only a schedule in 'S' status can be voided

At the moment F7 is pressed, the batch header status must be 'S' (the
scheduled/valid state). Any other status -- including an already-voided
batch -- is refused with "Schedule had been Completed/Voided, Void not
allowed!". This is the rule that makes a second void a no-op refusal.

### BR-11 -- Voiding is a status change, never a deletion

On a successful F7 void:

1. Every exam detail line in the batch whose status is not already 'V' is set
   to 'V' (void) and updated.
2. The batch header status is set to 'V' and updated.

No record in any file is deleted.

### BR-12 -- The void has no confirmation prompt

After the operator has loaded the detail (Enter or F3), pressing F7 performs
the void immediately -- there is no "are you sure" prompt and no summary of
what will change. The screen legend "Cmd 07 = Confirm Void" is the only
warning the operator gets. (Pressing Enter **without** F7 only redisplay the
detail.)

### BR-13 -- Every record touched by a void is audited

Each detail line that is voided, the header that is voided, and the
application/session records that are reset all receive the voiding operator's
user number, the current date and the current time, written into that record's
"updated by/date/time" fields. The header's previous audit values become the
only memory of who changed it before the void.

### BR-14 -- Session records for the batch's application are cleaned up

For each voided detail line the system looks at the linked application:
it searches the session records (SXMESJ) for that application and, for each
session found, zeroes the session's three date fields (session start /
scheduled / end) and stamps the audit fields. When the session record's batch
reference equals the voided batch, the session's start-batch and batch
references are also cleared, releasing the batch from that session.

**Important source finding:** this cleanup block sits in the branch that runs
only when the application lookup **fails** (see BR-15), so the cleanup
practically runs against the wrong (or missing) application context. See
section 11 for the assessment.

### BR-15 -- The linked application is reset to 'A' -- but only when the lookup misses

When, for a voided detail line, the lookup of the linked application record
(SXMEAP) **fails**, the code:

- sets the application status to 'A' (active) with audit fields and issues an
  update of the application record, and
- runs the SXMESJ session cleanup of BR-14.

When the application lookup **succeeds** (the normal case: the application
exists), nothing is done to the application at all. Because an update issued
after a failed lookup acts on a buffer that was not populated from the
application file, the practical effect of this block is "Unable to determine
from source code"; it is assessed as a probable indicator-inversion defect
(see section 11). The business intent is clear from the layout: a voided
batch should release its application back to 'A'.

### BR-16 -- After a successful void the program ends

There is no redisplay after the void. Control falls to the program end and
the operator returns to the menu. There is no "voided successfully" message.

### BR-17 -- Examiner names depend on the examiner type

For each of the three examiner positions: the number and type come from the
examiner reference (SXMENR) by the stored examiner number; if that reference
is missing, the position shows zero and blank. The name is then built from:

- trainer master (SXMTCH) when the type is '0' (a trainee/trainer record), or
- teacher master (STCMST) for any other type,

with the first/middle/last-name parts concatenated by SST508 into a 40-char
name. A missing trainer/teacher record leaves the name blank.

**Source defect:** for examiner position 2 the name is written into the
examiner-1 name field in both branches (a copy-paste of the examiner-1 code),
so examiner 2's name overwrites examiner 1's and the examiner-2 name field is
always blank. Examiner 3 is coded correctly.

### BR-18 -- The status letter is translated by the code-description table

The schedule status letter shown in red on the panel is paired with a
description looked up in TBLFLD under type 'SXSSTS' and the status value. A
missing table row leaves the description blank. The set of possible status
letters is defined in that table, not in this program.

### BR-19 -- Creator and updater names come from the user master

The "Created By" and "Updated By" names are looked up in the school-user
master (SCHUSR) by the user numbers stored on the header. A missing user
record (e.g. a user since deleted) leaves the name blank; the number still
shows.

### BR-20 -- Errors redisplay, never abort

Every check failure writes its message to the red message line (row 20) and
highlights the batch number box (reverse image + pointer). The screen is then
redisplayed for correction. There is no message queue, no monitor and no
escape handling: the only messages an operator ever sees are these six.

### BR-21 -- The per-keystroke school-authority re-check is disabled in code

Both places where the code would re-check the operator's authority for this
specific school (chain SCHUAL by user number + centre number, message 05
"You are not authorised to access this school.") are **commented out**, and
the CHUAL authority file is commented out of the F-spec. The only effective
gate is the SGM580 entry check of BR-01. See section 11.

### BR-22 -- Everything is in-job; nothing is spooled or submitted

No SBMJOB, no MSGJOBQ, no print file use beyond the DDS PRINT attribute
(operator screen copies only), no data areas, no OVRDBF. A mid-void failure
(e.g. an escape from an UPDATE) therefore takes down the interactive job with
no recovery path.

### BR-23 -- Screen date and time are the system values

The panel header shows the current date with century (DATE10, displayed
DD/MM/YYYY) and the current time as captured at program start (the DDS TIME
attribute renders the actual terminal time). The audit dates written by the
void use the same day's date converted to YMD and the start-of-pass time.

### BR-24 -- F1 is the only exit key

F1 (Cmd 01 = Return) ends the program back to the menu. F7-void success also
ends the program (BR-16). There is no cancel key and no in-panel help.

## 5. Process Flow

```mermaid
flowchart TD
  A[Enter S689 menu option] --> B[SGM580 authorization SCH min 1 program SXM631]
  B -->|not OK| B1[SGM580 error screen, panel never runs]
  B -->|OK| C[Panel: batch# box, date/time header]
  C --> D{operator key}
  D -->|F1 Cmd 01| Z[Return to menu]
  D -->|F2 Cmd 02| E[SXM558 batch search, chosen batch returned]
  E --> G[Load detail: header + 7 lookups]
  D -->|F8 roll-up| F1[Next batch number, redisplay]
  D -->|roll-down key| F2[Previous batch number, redisplay]
  F1 --> C
  F2 --> C
  D -->|F3 Cmd 03| H[Batch zero check]
  H -->|exists| H2[CALL SXM542 display only]
  H -->|not found| H3[not exist message, redisplay]
  H2 --> C
  H3 --> C
  D -->|Enter| G
  G --> I[Exam in SXMECA check]
  I -->|no AND flag N| J[ERR 06 fundamental schedule, redisplay]
  I -->|yes OR flag not N| K[Detail status C scan]
  J --> C
  K -->|line C found| L[ERR 03 completed, redisplay]
  L --> C
  K -->|no C lines| M[F7 pressed check]
  M -->|no| C
  M -->|yes F7 Cmd 07| N[Header status S check]
  N -->|no| O[ERR 04 completed or voided, redisplay]
  O --> C
  N -->|yes| P[Void loop: each detail not V set to V + audit]
  P --> Q[Application lookup by detail app number]
  Q -->|lookup failed branch| R[App status set A + SXMESJ session dates zeroed, batch refs cleared]
  Q -->|lookup found| S[No application change on this path]
  R --> T[Header status V + audit, update]
  S --> T
  T --> Z2[Program ends, back to menu]
```

## 6. Validation Rules

| # | Test | Failure | On-screen effect |
|---|---|---|---|
| V0 | SGM580 ('SCH', min 1, 'SXM631') returns 'OK' | controller exits | SGM580's own screen |
| V1 | Batch# non-zero on Enter or F3 | ERR,1 "cannot be blank !" | red message row 20, batch box highlighted, redisplay |
| V2 | Batch# exists in SXMSDH (Enter path via GETREC) | ERR,2 "not exist, please check!" | same presentation |
| V3 | Batch# exists in SXMSDH (F3 path) | ERR,2 | same presentation |
| V4 | Exam number found in SXMECA **or** header flag SXEASF not 'N' | ERR,6 "Fundamental Exam Schedule is not allowd to 'VOID' !" | same presentation |
| V5 | No detail line with status 'C' | ERR,3 "Schedule had been updated, Void is not allowed !" | same presentation |
| V6 | (disabled) operator authorised for the centre -- commented out | ERR,5 never raised | none |
| V7 | Header status = 'S' at F7 | ERR,4 "Schedule had been Completed/Voided, Void not allowed!" | same presentation |

All failures redisplay the panel; none abort the job.

## 7. Data Entities

| Entity | File | Role in this module |
|---|---|---|
| Exam schedule batch header | SXMSDH | read on every action; **written on void** (status 'V' + audit). Key: batch number |
| Exam schedule detail | SXMSDD | scanned for 'C' lines; **written on void** (status 'V' + audit). Key: batch number |
| Exam application | SXMEAP | looked up by the detail's application number; **update issued in the lookup-failed branch only** (status 'A' + audit) |
| Exam session | SXMESJ | searched by the detail's application number in the lookup-failed branch; **written** (session dates zeroed, audit, batch refs cleared when matching) |
| Fundamental exam master | SXMECA | existence check by exam number (ERR,6 gate) |
| Exam master | SGMEXM | exam code + description for display |
| Centre/franchise master | SFCMST | centre name for display |
| Examiner reference | SXMENR | examiner number/type for display |
| Trainer master | SXMTCH | examiner name when type '0' |
| Teacher master | STCMST | examiner name for other types |
| Code-description table | TBLFLD | status letter -> description (type 'SXSSTS') |
| School user master | SCHUSR | creator/updater names; also examiner-name source for SST508 |
| Menu control | MENUCTL | panel captions (centre text, screen name) |
| School user authority | SCHUAL | **commented out** -- former per-keystroke authority check |
| CHUAL | -- | **commented out** of the F-spec (authority check disabled) |

## 8. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 (from CLP) | CALL | in: 'SCH', AS/400 user id, min level 1, program 'SXM631'; out: internal user number, user level, 'OK'/'NO', store number, special level |
| SXM558 | CALL | in: batch number (by reference, pre-zeroed). Interactive batch-search panel; returns the chosen batch number into the parameter |
| SXM542 | CALL | in: batch number, report time (20), from-date (80), to-date (80), base number (30), option (1), exam type (1). "Display Only" per source comment; **source not staged**, output unknown |
| DATE10 | CALL | out: system date with century (panel date), system time (audit time) |
| DAT507 | CALL | date format conversion: DMY to YMD once at start-up; YMD to DMY for the three displayed dates (schedule, created, updated) |
| SST508 | CALL | builds a 40-char full name from first/middle/last name parts (up to three calls per detail display) |
| SXMSDH / SXMSDD / SXMEAP / SXMESJ | file I/O | the four updatable files; void updates only |
| Everything else | file CHAIN | read-only lookups |

No job submission, no job queue, no message queue, no data area, no OVRDBF,
no member services, no FTP/OLE/mail.

## 9. Security and Authorization

- **Entry gate**: SGM580, user group 'SCH', minimum access level **1**,
  program name **'SXM631'** -- the program actually called, so there is no
  PRGNM cross-naming quirk in this controller (contrast the family exceptions
  SGM664CL->'SWS556' and the IU family's GETUSR/USRGRP=EDU pattern).
- **Effective scope**: a single user number. The batch number is **free
  entry** -- any user who passes SGM580 can type any batch number that exists
  in SXMSDH, in any school. The per-keystroke re-check that would restrict
  voiding to the user's own school (SCHUAL chain by user + centre, ERR,5) is
  **commented out**, as is the CHUAL file definition.
- **Object authority** on SXM631/SXM631CL/SXM631FM is the only remaining
  protection on the direct-call path.
- **Data protection**: status rules (BR-09, BR-10, BR-08) are the substantive
  guard; there is no "are you sure" prompt (BR-12) and no post-void
  confirmation (BR-16).
- Calling `SXM631` directly (bypassing the controller) would run with
  INNUMB = 0: every void audit would then record user 0, and the (disabled)
  authority check would be the only thing that could have stopped it.

## 10. Error Messages

| No | Text (as in source) | Raised when | Status |
|---|---|---|---|
| 01 | Examination Schedule Batch# cannot be blank ! | Enter or F3 with a zero/blank batch | active |
| 02 | Examination Schedule Batch# not exist, please check! | typed batch has no header record (Enter or F3) | active |
| 03 | Schedule had been updated, Void is not allowed ! | at least one detail line has status 'C' | active (text does not match the test, see BR-09) |
| 04 | Schedule had been Completed/Voided, Void not allowed! | header status not 'S' at F7 | active |
| 05 | You are not authorised to access this school. | SCHUAL authority failure | **dead** -- both reference points are commented out |
| 06 | Fundamental Exam Schedule is not allowd to 'VOID' ! | exam not in SXMECA and header flag 'N' | active (condition/message mismatch, see BR-08; "allowd" typo is in the source) |

All six are in-program E-list messages presented on the red row-20 line with
the batch box highlighted; none are queued or monitored.

## 11. Known Gaps and Business Risks

1. **Application/session cleanup runs in the wrong branch (probable defect).**
   The block that resets the linked application to 'A' and zeroes the
   SXMESJ session dates (BR-14/BR-15) is inside the `N86` DO group -- i.e. it
   executes only when the application chain **misses**. When the application
   exists (the normal case) nothing is done to it or to the sessions. Inside
   the miss branch the update is issued against a buffer that was not
   populated from SXMEAP, so the practical runtime effect (silent failure,
   error message, or update of stale contents) is "Unable to determine from
   source code". The business consequence: after a normal void the
   application and its sessions are **not** released/cleaned as the layout
   intends.
2. **Examiner-2 name overwrites examiner-1 (defect).** In the detail
   display, both the '0'-type and the non-'0'-type branches for examiner 2
   write the computed name into the examiner-1 name field. Examiner 1's name
   is replaced by examiner 2's; examiner 2's own field is never filled; if
   examiner 2's lookup misses, examiner 1's field is blanked. Examiner 3 is
   coded correctly.
3. **Fundamental-exam gate condition vs message.** ERR,6 ("Fundamental Exam
   Schedule is not allowd to 'VOID'") fires when the exam is **not** in
   SXMECA and the header flag is 'N'. Read literally this refuses
   non-fundamental schedules; the intent was presumably the opposite. The
   true meaning of SXEASF 'N' and of SXMECA's role is "Unable to determine
   from source code" from this module alone.
4. **No school scoping.** With the SCHUAL re-check commented out, any
   authorised user can void any school's batch by number (or via F2 search,
   which lists all batches).
5. **No confirmation step.** F7 both confirms and commits (BR-12). A single
   mis-key on a batch loaded with Enter voids the batch immediately, with no
   success message afterwards (BR-16).
6. **Message 03 misleads.** "Schedule had been updated" does not describe the
   real condition (a completed detail line), so operators cannot tell from
   the message which line blocks the void.
7. **No error containment.** No MONITOR in CLP or RPG; an escape during a
   void update (e.g. record lock, F5407 from the application update in the
   miss branch) ends the job mid-void: some details may already be 'V' while
   the header is not, leaving the batch in a half-voided state that is then
   refused by BR-10 (status not 'S') and cannot be re-voided from this
   screen.
8. **Dead code.** Message 05 and both SCHUAL blocks are dead; the CHUAL
   F-spec is commented out; several display fields in GETREC are computed
   but the examiner-2 name field is unreachable (see 2).

## 12. Considerations for Modernisation

- Re-enable (or replace) the school-authority check as a row-level gate, and
  make the batch number listable only within the user's scope.
- Fix the application/session cleanup to run on the chain-**found** path, and
  make the whole void (details + application + sessions + header) a single
  unit of work with commit control, so a failure cannot leave a half-voided
  batch.
- Add a confirmation prompt between "detail loaded" and "void executed", and
  a success message with the batch number after the void.
- Correct the examiner-2 name field writes and the ERR,03/ERR,06 text to
  match the actual tests.
- Replace free-entry batch numbers with an in-panel list restricted to
  status-'S' batches, and surface the blocking detail line when ERR,03 fires.
- Remove the dead message 05 / SCHUAL code or restore it, so the source tells
  the truth about the security model.

## 13. Modification History

| Date | Author | Note (from source) |
|---|---|---|
| 22/02/2011 | TeeCH | Program created: "Allow Voiding of Licencee examination schedule" (RPG header) |
| 22/02/2011 11:19 | TEECH | Display file last saved (WDS timestamp line 1) |
| 91/05/15 09:42 | VINCENT | Earlier DSPF save (timestamp line 2) |
| -- | QPGMR | Earlier DSPF save, REL-R08M00 (timestamp line 3) |
| n/a | n/a | SCHUAL authority blocks and CHUAL F-spec present but commented out; no dated change note explains when or why. |

No col-7 `-` comment lines exist in SXM631.RPG; all 137 comment lines use
col-7 `*`. The commented-out authority blocks (RPG lines 78-84 and 185-191)
are the only superseded logic visible in the source.

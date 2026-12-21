# Void Licencee Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S689 | Version 2.0 (Business View) | December 2026
Programs: SXM631CL (controller) / SXM631 (panel) / SXM631FM (display file)

---

## About This Document

This document expresses, in business language, what an operator can achieve
with the Void Licencee Exam Schedule screen (menu S689) and why. It is one of
four deliverables for module S689 and is embedded verbatim in section 9 of the
Complete Functional Specification. Each story is traceable to the staged
source of SXM631CL / SXM631 / SXM631FM; where behaviour depends on a program
that is not staged, the story says so instead of guessing.

## Metadata

| Item | Value |
|---|---|
| Module | S689 -- Void Licencee Exam Schedule |
| Menu option | S689 (controller SXM631CL) |
| Panel program | SXM631 (OPM RPG, 540 lines) |
| Display file | SXM631FM (single record SCRN1, 24x80) |
| Primary actor | Authorised school admin user (SGM580 'SCH', level 1+) |
| Secondary actors | Auditor (reads audit fields), Exam scheduling admin (creates/edits batches elsewhere) |
| Data changed | SXMSDH (header status), SXMSDD (detail statuses), SXMEAP / SXMESJ (intended release, currently restricted -- see US-07 notes) |
| Frequency | Occasional corrective action; low volume |
| Batch job | None -- all in-job |

## Story Map Overview

| Epic | Stories |
|---|---|
| E1 -- Getting to the right batch | US-01, US-02, US-03 |
| E2 -- Understanding the batch before acting | US-04, US-05 |
| E3 -- Voids that cannot happen (protective) | US-06, US-07, US-08 |
| E4 -- Voids that do happen (the action) | US-09, US-10 |
| E5 -- Trust and safety | US-11 |

## Epic E1 -- Getting to the right batch

### US-01 -- Find a batch I know the number of

As a school admin, I type the examination batch number into the batch box and
press Enter, so that I can see its full schedule detail and decide whether to
void it.

Acceptance criteria:

- Given a valid batch number, when I press Enter, then the detail panel is
  filled with the batch's centre, date, exam, times, status and audit block.
- Given a blank batch number, when I press Enter, then the message
  "Examination Schedule Batch# cannot be blank !" is shown and nothing is
  loaded.
- Given a number with no matching schedule, when I press Enter, then the
  message "Examination Schedule Batch# not exist, please check!" is shown and
  the batch box is highlighted.

Source basis: RPG lines 138-161 (blank check), GETREC subroutine lines 268-530
(chain + miss handling).

### US-02 -- Find a batch I do not know the number of

As a school admin, I press F2 (Cmd 02 = Srch Schedule Batch), so that I can
search the schedule batches in the interactive batch-search screen (SXM558),
pick the batch I want, and have its detail appear on this screen.

Acceptance criteria:

- When I press F2, the batch-search screen opens with my batch box cleared.
- When I select a batch there and return, its detail is loaded and displayed
  here as if I had typed its number.
- The search screen lists batches in scrollable sequence and accepts a date
  range, per its own module (SXM558, staged separately).

Source basis: RPG lines 66-71 (F2: clear ES#, CALL SXM558 with the batch
parameter by reference), then fall-through to the detail-load path; SXM558.RPG
staged (PLIST PARM ES#, subfile selection, returns chosen batch).

### US-03 -- Step through neighbouring batches

As a school admin, I use the roll-up and roll-down keys, so that I can walk
the schedule batches in sequence without typing each number.

Acceptance criteria:

- Roll-up loads the batch after the current one; past the last batch it wraps
  to the first.
- Roll-down loads the batch before the current one; at the first batch it
  wraps to the last.
- The batch box is updated to the neighbouring batch's number; I then press
  Enter to load its detail.

Source basis: RPG lines 116-136 (indicators 88/89; SETLL/SETGT on SXMSDH;
ES# = SXSBCH of the located record).

## Epic E2 -- Understanding the batch before acting

### US-04 -- See the whole schedule at a glance

As a school admin, I want the detail panel to show the centre and its name,
the schedule date, the exam code and description, the start/end time, both
tea-break and the lunch time pairs, and the schedule status with a readable
description, so that I can confirm this is the right batch before voiding.

Acceptance criteria:

- All of the above appear for a valid batch.
- If a lookup (centre name, exam description, status description, user name)
  cannot be resolved, the corresponding area is left blank rather than
  raising an error.
- Schedule and audit dates are shown as DD/MM/YYYY; times as H:MM.

Source basis: GETREC (RPG lines 268-476): CHAIN SXMSDH, SFCMST, SGMEXM,
TBLFLD, SCHUSR; DAT507 YMD-to-DMY conversions for the three displayed dates.

### US-05 -- See who was assigned to examine

As a school admin, I want the three examiner positions to show each examiner's
number, type and full name, so that I can tell whether the batch has been
staffed and by whom.

Acceptance criteria:

- Each examiner position shows number and type from the examiner reference; a
  missing reference shows zero/blank.
- The name is the trainer's name when the type is '0', otherwise the
  teacher's name, built from first/middle/last parts.
- A missing trainer or teacher record leaves the name blank.
- **Known defect:** the examiner-2 name is written into the examiner-1 name
  field, so examiner 1's name is overwritten and the examiner-2 name line is
  always blank (examiner 3 is correct).

Source basis: RPG lines 326-447 (per-examiner SXMENR chain, SXMTCH vs STCMST
branch, SST508 name build; EXNER1/EXNER2 mix-up at lines 389/392).

## Epic E3 -- Voids that cannot happen (protective)

### US-06 -- Have a completed schedule refused

As a school admin, when I try to void a batch in which any exam line is
already completed, I want to be stopped with a clear message, so that
completed examination results cannot be wiped by a void.

Acceptance criteria:

- If at least one detail line has status 'C', the message "Schedule had been
  updated, Void is not allowed !" appears and nothing is changed.
- If no line is completed, processing continues toward the void.
- **Gap:** the message text does not name the real condition and does not
  identify the blocking line; the operator must find it separately.

Source basis: RPG lines 161-179 (SETLL SXMSDD by batch, READE loop, SXDSTS
' C' test, ERR,3).

### US-07 -- Have an already-voided or non-scheduled batch refused

As a school admin, when I try to void a batch whose status is not 'S', I want
the system to refuse, so that a batch cannot be voided twice or voided from a
state that is not a valid starting point.

Acceptance criteria:

- Header status 'S': the void proceeds.
- Any other status (including 'V'): "Schedule had been Completed/Voided, Void
  not allowed!" appears and nothing is changed.

Source basis: RPG lines 199-203 (SXSSTS IFNE 'S' -> ERR,4).

### US-08 -- Have a fundamental exam schedule protected

As an exam administrator, I do not want fundamental exam schedules to be
voided from this screen, so that the fundamental exam programme stays intact.

Acceptance criteria (as coded):

- When the batch's exam is not found in the fundamental-exam master (SXMECA)
  **and** the batch header's flag is 'N', the message "Fundamental Exam
  Schedule is not allowd to 'VOID' !" appears and nothing is changed.
- **Gap:** the coded condition (exam NOT in the fundamental list) and the
  message (fundamental schedules are protected) describe opposite situations;
  the true business intent and the meaning of flag value 'N' are "Unable to
  determine from source code."

Source basis: RPG lines 148-157 (CHAIN SXMECA by exam number, N86 branch,
SXEASF IFEQ 'N' -> ERR,6); comment at line 148 references an additional
SXMEAP status condition that is no longer coded.

## Epic E4 -- Voids that do happen (the action)

### US-09 -- Void a batch in one confirmed action

As a school admin, after I have reviewed the batch detail I press F7
(Cmd 07 = Confirm Void), so that the batch and all its lines are marked void
in one action, each stamped with my user number, date and time.

Acceptance criteria:

- The batch header status becomes 'V'.
- Every detail line that was not already 'V' becomes 'V'.
- Each changed record's update user/date/time fields carry my number, the
  current date and the current time.
- Pressing Enter **without** F7 never changes anything -- it only redisplay
  the detail.

Source basis: RPG lines 193 (NKG redisplay) and 199-261 (void loop, detail
updates, header update).

### US-10 -- Have the batch's application and sessions released

As a school admin, when I void a batch I expect the linked application to be
reset to active ('A') and the session records for that application to have
their session dates cleared (and the batch references removed where the
session pointed at this batch), so that the capacity is freed for a re-entry.

Acceptance criteria (as intended by the layout):

- The linked application's status is set back to 'A' with an audit stamp.
- Each session record for the application has its three session date fields
  zeroed with an audit stamp.
- Where the session's batch reference equals the voided batch, the batch
  references are cleared.
- **Defect as coded:** this cleanup sits in the branch that runs only when the
  application lookup fails, so in the normal case (application exists) it
  does not run at all; inside the miss branch the update acts on a buffer not
  populated from the application file, whose practical effect is "Unable to
  determine from source code."

Source basis: RPG lines 217-250 (SXMEAP chain, N86 block: SXESTS 'A' update,
SXMESJ SETLL/READE zeroing of SXSSDT/SXSSSD/SXSSED, SXSTD#/SXSBT# clearing).

## Epic E5 -- Trust and safety

### US-11 -- Stay inside my authority and know what happened

As a school admin (and as an auditor), I am only able to reach this screen
within my school-user authorization, and every change I make is stamped with
my identity, so that voids are attributable.

Acceptance criteria:

- The entry check is SGM580 with user group 'SCH', minimum level 1, program
  'SXM631'; failure stops before the panel exists.
- Every record written by a void carries the acting user's number, date and
  time.
- **Gap:** the per-keystroke re-check of authority for the specific school
  (SCHUAL by user + centre, message 05 "You are not authorised to access
  this school.") is commented out in the source; as shipped, any authorised
  user may void any batch number of any school. There is also no confirmation
  prompt before the F7 void and no success message after it.

Source basis: CLP lines 20-23 (SGM580 call, CANCOD test); RPG lines 78-84 and
185-191 (commented-out SCHUAL blocks); F-spec line 21 (CHUAL commented out);
RPG lines 211-261 (audit stamps).

## Traceability

| Story | Screen / key | Source location (SXM631.RPG unless noted) |
|---|---|---|
| US-01 | batch box + Enter | 138-161, GETREC 268-530 |
| US-02 | F2 (Cmd 02) | 66-71; SXM558.RPG (staged) |
| US-03 | roll-up / roll-down | 116-136 (ind 88/89) |
| US-04 | Enter detail | GETREC 270-476 |
| US-05 | Enter detail (examiners) | 326-447 |
| US-06 | Enter/F7 (detail scan) | 161-179 |
| US-07 | F7 (Cmd 07) | 199-203 |
| US-08 | Enter (pre-void gate) | 148-157 |
| US-09 | F7 (Cmd 07) | 193, 199-261 |
| US-10 | F7 (Cmd 07) | 217-250 |
| US-11 | entry + all writes | CLP 20-29; RPG 78-84, 185-191, 211-261 |

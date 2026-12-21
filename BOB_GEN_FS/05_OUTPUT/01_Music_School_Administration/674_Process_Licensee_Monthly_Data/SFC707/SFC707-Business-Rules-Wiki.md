# Process Licensee Monthly Data - Business Rules Wiki

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** Business Rules Wiki (Business View)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

---

## Table of Contents

1. [Document Control](#1-document-control)
2. [Module Summary](#2-module-summary)
3. [Who Uses This Module](#3-who-uses-this-module)
4. [The Screen At A Glance](#4-the-screen-at-a-glance)
5. [Functional Flow](#5-functional-flow)
6. [Business Rules](#6-business-rules)
7. [Validation Rules](#7-validation-rules)
8. [Data Read And Data Written](#8-data-read-and-data-written)
9. [Batch Submission And Scheduling Rules](#9-batch-submission-and-scheduling-rules)
10. [Error Message Catalogue](#10-error-message-catalogue)
11. [Known Defects, Dead Logic And Quirks](#11-known-defects-dead-logic-and-quirks)
12. [Rule To Source Traceability](#12-rule-to-source-traceability)
13. [Open Items - Unable To Determine From Source](#13-open-items--unable-to-determine-from-source)

---

## 1. Document Control

| Item | Value |
|---|---|
| Menu function | 674 - Process Licensee Monthly Data |
| Menu prompt text | "Process Licensee Data" |
| Controller program | SFC707CL (control language controller) |
| Panel program | SFC707 (OPM RPG, 426 source records) |
| Screen | SFC707FM, format SCRN1 |
| Batch program submitted | SFC702JQ (source not available in the repository) |
| Written by | TeeCH, 17 Jan 2011 |
| Last header modification | TAYLH, 20/03/11 series of change markers, newest marker 11030 |
| Legacy system id used for security | SCH |
| Business view standard | BUSINESS_VIEW_PROMPT v2 |
| Analysis basis | Static source review; no live IBM i access performed |
| Source records analysed | SFC707CL.CLP 83 lines; SFC707.RPG 426 lines; SFC707FM.DSPF 102 lines |

Change markers carried in the source sequence-number area and the matching
entries in the program header history:

| Marker in source | Header history entry | What the change introduced |
|---|---|---|
| 24045 | 240415 TAYLH - Check rec processed or no rec exist | The "already processed" test and the "detail data must exist" test |
| 16067 | 160617 TAYLH - Chk teacher payroll proc date > run date | The payroll cut-off test and forcing of the processing month |
| 10101 / 10108 | 101018 TAYLH - Chg LID to <= 99 from 5 | Licensee number ceiling raised from 5 to 99 (see dead logic) |
| 11030 | 110320 TAYLH - Allow user to select ID to process | Licensee Id prompt, licensee master and user authorisation reads |

Note: the marker to history mapping is inferred. The markers carry the first
five digits of the change dates recorded in the program header, and the source
lines carrying each marker match the description of that change.

---

## 2. Module Summary

This function is the monthly trigger for the licensee royalty and payroll
cycle. The user names one licensee and confirms the month, chooses whether the
run is a trial or an actual run, and the system submits a batch job that
performs the real work.

The panel itself changes nothing in the database. It exists to make sure that
a licensee monthly run is only allowed when it is safe to run it, and then to
place the request on the correct batch queue.

What the function guarantees before it releases a job:

- the person is entitled to run that licensee;
- the licensee exists and the run is for the current month;
- the monthly licensee detail data has already been captured for that
  licensee and month;
- the licensee has not already been processed for that month;
- the teacher payroll cut-off day for the current month has not yet arrived;
- if the run is to be deferred, the requested run date and time are real and
  are in the future.

The warning block on the screen states plainly what the submitted job does:
"by Submitting this process, you are SUBMITTING Teacher Payroll, Royalty,
Teacher Teaching Hour and Enrolment count process. This program will produce
error listing if there is any and processing will be stopped."

---

## 3. Who Uses This Module

| Role | How they reach it | What they do |
|---|---|---|
| Music school administration officer | Menu option 674 | Starts the monthly licensee run for the licensees they are responsible for |
| Licensing or royalty supervisor | Menu option 674 | Runs the trial pass first, then the actual pass |
| Security administrator | Not used directly | Maintains the licensee authorisation list that decides which user may run which licensee |

Access rules enforced at entry:

- the user must hold the minimum security level required for program SFC707 in
  the SCH system;
- the user must be linked to the licensee they are trying to process.

The licence check is performed against the user's own licensee number, which
is supplied by the common security program when the function starts.

---

## 4. The Screen At A Glance

Screen SFC707FM, format SCRN1, 24 rows by 80 columns.

| Screen label | Field | Entry | Format | Notes |
|---|---|---|---|---|
| Licensee Id.........: | WFID | Required | numeric, up to 3 digits, zero suppressed | Row 4. The licensee description appears beside it once the licensee is recognised |
| Licensee Data Yr/Mth: | YYMM | Displayed, not honoured | numeric, 6 digits, yyyymm | Row 6. Always overwritten with the current month |
| Processing Option...: | OPT | Required | one character | Row 8. "1=Trial, 2=Actual Processing" |
| Run At Date.: | XXRUND | Optional | numeric 8, shown as dd/mm/yyyy | Row 11 |
| Run At Time.: | XRUNTM | Optional | numeric 6, shown as hh:mm:ss | Row 12 |
| (error line) | ERROR | Output only | 60 characters, red | Row 20 |
| (menu captions) | CTLCTR, CTLSCR | Output only | text | System banner and menu footer text |
| Date / Time | SCDATE, TIME | Output only | today, current clock | Rows 1 and 2 |

Function keys as the program actually behaves:

| Key | Program effect |
|---|---|
| F1 | Cancel. Returns to the controller, which stops and submits nothing |
| F7 | Accept. Returns control to the controller, which submits the batch job |
| F3, F12, Enter | No exit. The screen is revalidated and redisplayed |

Screen legends carried on the panel: "Cmd 01 = Return" at row 22 and
"Cmd 07 = Accept" at row 22 in red. Only the Accept key has the effect the
legend implies; see section 11.

---

## 5. Functional Flow

1. The user selects menu option 674.
2. The controller asks the system who the signed-on user is and calls the
   common security program for program SFC707 in system SCH with a minimum
   level of 1. If the security program does not return "OK", the function ends
   and nothing is submitted.
3. The panel program starts. It reads the menu control record to obtain the
   banner and footer captions, then establishes today's date and the current
   month.
4. The processing month is forced to the current month. Whatever the user
   types into "Licensee Data Yr/Mth" is replaced on every pass.
5. Before the first display the panel checks the teacher payroll cut-off for
   the current month. If no payroll calendar row exists for the month, or
   today's day of the month has already reached the payroll processing day,
   the panel is blocked with the matching message.
6. The licensee number handed over by the security program is looked up on the
   licensee master so the licensee description can be shown next to the prompt.
7. SCRN1 is displayed and the user fills in the licensee, the option, and
   optionally a run date and time, then presses F7.
8. Entry keys are reset and the response is validated in this order:
   cancel key, payroll cut-off latch, licensee identity and authorisation,
   month, processing option, schedule date and time, already-processed test,
   detail-data-exists test.
9. Any failed check writes one message to the red error line, highlights the
   responsible field and redisplays the panel. The user corrects and retries.
10. On F7 the panel program returns "accept" to the controller.
11. The controller resolves the batch queue name from the job queue options
    table using option 8228.
12. The controller submits job SFC702JQ to that queue. When a run date and a
    run time were both supplied the job is submitted as a scheduled job;
    otherwise it is submitted to run immediately.
13. The controller calls the standard "job submitted" message program naming
    job SFC702JQ, and the function ends.

---

## 6. Business Rules

Rules are stated in business language. The "Enforced by" column names the
component that enforces the rule; the exact source positions are in section 12.

### BR-001 Function level access control

A user may only open this function if the common security program returns "OK"
for program SFC707 under system id SCH at minimum level 1. When the check does
not return "OK" the function closes silently and no batch job is submitted.
Enforced by: controller.

### BR-002 A user may only run licensees they are linked to

The user is only permitted to process a licensee for which an authorisation
row exists for that user's licensee number and the licensee entered on the
screen. Otherwise the run is refused with "You are not authorised to access
this Id.Pls check." Enforced by: panel.

### BR-003 The licensee must be identified

A licensee number must be entered. A blank or zero licensee is refused with
"Licensee Id must be entered." Enforced by: panel.

### BR-004 Licensee numbers are limited to two significant digits

An entered licensee number of 100 or more is refused with "Licenseee Id must
be <=99." Enforced by: panel.

### BR-005 The licensee must exist on the licensee master

The entered licensee number must exist on the licensee master. If it does not,
the run is refused with "Licensee Id not valid Id." When it does exist, the
licensee description is fetched and shown on the panel so the user can see
whom they are about to run. Enforced by: panel.

### BR-006 The run month is the current month, always

The month the run applies to is taken from the system date. The "Licensee Data
Yr/Mth" value the user enters is overwritten with the current month before it
is used or validated. There is therefore no way to process a month other than
the current month from this screen. Enforced by: panel.

### BR-007 The month must not be a future month

A month later than the current month is refused with "Year/Month must not be
for FUTURE month !". Under BR-006 this can never trigger. Enforced by: panel.

### BR-008 The month must be a real year and month

The month value is turned into the first day of that month and tested as a
calendar date; an impossible value is refused with "Year/Month must be in
YYYYMM format." A year outside the supported century range is refused with the
standard date utility message. Under BR-006 these can never trigger.
Enforced by: panel, using the shared date utilities.

### BR-009 The licensee detail data must already exist

The run is only allowed when monthly licensee detail data already exists for
the licensee and month. The panel looks for a record carrying the "A" status
for that licensee and month in the licensee royalty detail ledger. If none is
found the run is refused with "Licensee Yr/Mth data does not exist.Not allow
to process." Enforced by: panel.

### BR-010 A licensee may be processed only once per month

If the licensee is already recorded as processed for that month, the run is
refused with "Licensee Yr/Mth data had already processed, please check !" This
is the re-run guard that protects a completed month from being run twice.
Enforced by: panel.

### BR-011 Processing must be declared as trial or actual

The processing option is mandatory and must be either 1 or 2. A blank is
refused with "Please specify processing option !"; any other value is refused
with "Please specify 1=Trial processing, 2=Actual Processing." The option value
is passed to the batch job, which is expected to run in trial mode (report
only) or actual mode. Enforced by: panel.

### BR-012 A run cannot be started after the payroll cut-off day

The current month must have a teacher payroll and royalty processing calendar
row. If it does not, the run is refused with "Teacher payroll process date rec
not found in table." If today's day of the month has reached or passed the
payroll processing day recorded for the current month, the run is refused with
"Not allow to process after teacher payroll procss date." Enforced by: panel.

### BR-013 Scheduling is all or nothing

A run date and run time may be supplied to defer the run. A run date with no
run time is refused with "Run at Time can only be 0 if the Run at Date is
blank." Leaving both blank means the job is submitted to run immediately.
Enforced by: panel and controller.

### BR-014 A scheduled run date must be a real, current or future date

The run date must be a valid calendar date in dd/mm/yyyy form and within the
supported year range, and it must not be earlier than today. Today is allowed.
Failures return "Invalid Run at Date entered.", the standard year range message,
or "Run at Date cannot be before Current Date." Enforced by: panel, using the
shared date utilities.

### BR-015 A scheduled run time must be a real clock time and in the future

The run time must be present, within 000000 to 235959, with minutes and
seconds of 59 or less. When the run date is today, the run time must not be
earlier than the current clock time. Failures return "Run at Time can only be
0 if the Run at Date is blank.", "Invalid Run at Time entered." Enforced by:
panel.

### BR-016 Accepting submits one batch job to the licensed batch queue

Pressing F7 submits a single job named SFC702JQ to the batch queue resolved
from the job queue options table for option 8228. The job is passed the user's
licensee number, the licensee number, the month and the processing option.
Enforced by: controller.

### BR-017 Scheduling is expressed to the queue, not to the job

When both a run date and a run time are supplied, they are applied as the
submitted job's scheduled date and time. They are not passed to the batch
program itself. Enforced by: controller.

### BR-018 Cancelling submits nothing

Pressing F1 returns a cancel key. The controller stops at that point and does
not resolve a queue or submit a job. Enforced by: panel and controller.

### BR-019 The user is told what was submitted

After the submit, the controller calls the standard job-queue message program
naming job SFC702JQ so the user sees that the request has been queued.
Enforced by: controller.

### BR-020 This function never updates data directly

The panel opens every database file for input only. It writes no records and
updates no records. All updates to payroll, royalty, teaching hour and
enrolment data are made by the submitted batch job. Enforced by: panel.

---

## 7. Validation Rules

Every rejection is shown as one message on the red error line at row 20, and
the field responsible is highlighted and reversed. The panel then waits for the
user again. Only the first failing check is reported.

| No | Check | Trigger | Message | Field marked |
|---|---|---|---|---|
| V01 | Month not zero | Month resolves to zero | 01 Licencee Data Yr/Mth cannot be blank ! | Month |
| V02 | Run date present when run time given | Run date zero and run time not zero | 02 Invalid Run at Date entered. | Run date |
| V03 | Run date is a valid calendar date | Shared date check rejects the date | 02 Invalid Run at Date entered. | Run date |
| V04 | Run date year within supported range | Shared year range check rejects the year | Utility supplied text | Run date |
| V05 | Run date not in the past | Run date earlier than today | 03 Run at Date cannot be before Current Date. | Run date |
| V06 | Run time present when run date given | Run time zero while run date is not zero | 04 Run at Time can only be 0 if the Run at Date is blank. | Run time |
| V07 | Run time within a day | Run time below 0 or above 235959 | 05 Invalid Run at Time entered. | Run time |
| V08 | Run time minutes valid | Minutes part greater than 59 | 05 Invalid Run at Time entered. | Run time |
| V09 | Run time seconds valid | Seconds part greater than 59 | 05 Invalid Run at Time entered. | Run time |
| V10 | Same-day run time in the future | Run date is today and run time is earlier than the clock | 05 Invalid Run at Time entered. | Run time |
| V11 | Month format valid | Shared date check rejects the first day of the month | 06 Year/Month must be in YYYYMM format. | Month |
| V12 | Month not in the future | Month later than the current month | 07 Year/Month must not be for FUTURE month ! | Month |
| V13 | Month not already processed | Processed record exists for that licensee and month | 08 Licensee Yr/Mth data had already processed, please check ! | Month |
| V14 | Option supplied | Option blank | 09 Please specify processing option ! | Option |
| V15 | Option valid | Option not 1 and not 2 | 10 Please specify 1=Trial processing, 2=Actual Processing. | Option |
| V16 | Detail data exists | No "A" status record for licensee and month | 11 Licensee Yr/Mth data does not exist.Not allow to process. | Month |
| V17 | Payroll calendar row exists | No calendar row for the current month | 12 Teacher payroll process date rec not found in table. | Month |
| V18 | Before payroll cut-off | Today's day of month reached the payroll day | 13 Not allow to process after teacher payroll procss date. | Month |
| V19 | Licensee entered | Licensee number zero | 14 Licensee Id must be entered. | Licensee |
| V20 | Licensee number in range | Licensee number 100 or more | 17 Licenseee Id must be <=99. | Licensee |
| V21 | Licensee authorised for this user | No authorisation row for user and licensee | 16 You are not authorised to access this Id.Pls check. | Licensee |
| V22 | Licensee exists | Licensee not on the licensee master | 15 Licensee Id not valid Id. | Licensee |

Rules V01, V11, V12 and V13 are reached only after the month has been forced
to the current month, so in practice V13 is the only one of them that can be
seen; see section 11.

---

## 8. Data Read And Data Written

### 8.1 Files opened

Every file is opened for input only. None is updated, added to, or deleted
from by this function.

| File | Role in this function | Access | Key used |
|---|---|---|---|
| SFC707FM | The panel itself | Display file | format SCRN1 |
| MENUCTL | System banner and menu footer captions | Read | record 1 |
| SGMTRD | Teacher payroll and royalty processing days per month | Read | processing yr/mth = current month |
| SFLPRD | Record of licensee months already processed | Read | month plus licensee |
| SFRDTLL2 | Licensee royalty detail ledger - proves monthly data exists | Read | status plus month plus licensee |
| SFCMST | Licensee master - supplies the licensee description | Read | licensee number |
| SFRUAL | Which user may run which licensee | Read | user licensee number plus licensee |

### 8.2 Files written

None. The panel writes nothing. The downstream job SFC702JQ performs the
updates to payroll, royalty, teaching hour and enrolment data; its behaviour
cannot be described from the material available in this repository.

### 8.3 Commitment control

No commitment control, commit or rollback statement is used anywhere in this
function. Because the panel writes nothing, there is nothing in this function
to roll back. Whether the submitted batch job runs under commitment control
cannot be determined from source code available here.

### 8.4 Re-run behaviour

The function is protected against a double actual run by the already-processed
test (BR-010): once the monthly run for a licensee has recorded its processed
flag, the panel refuses a second submission for that licensee and month.

---

## 9. Batch Submission And Scheduling Rules

| Aspect | Behaviour from source |
|---|---|
| Submitted job name | SFC702JQ |
| Program called by the job | SFC702JQ |
| Parameters passed | user licensee number, licensee number, month yyyymm, processing option |
| Job queue | resolved at run time by looking up option 8228 in the job queue options table |
| Immediate submission | used when run date and run time are both zero |
| Scheduled submission | used when both a run date and a run time are supplied |
| Scheduling mechanism | scheduled date and scheduled time attributes of the submitted job |
| Confirmation to the user | standard job-queue message program called with the job name SFC702JQ |
| Effect of a failing submit | Unable to determine from source code. The controller has no error handling statement after the submit command |
| What the batch job does | Not traceable here. The panel warning states it runs teacher payroll, royalty, teacher teaching hour and enrolment count processing and that an error listing stops processing |

---

## 10. Error Message Catalogue

The message text is reproduced exactly as it appears in the source, including
its original spelling.

| Id | Text as written in source | Raised when |
|---|---|---|
| 01 | Licencee Data Yr/Mth cannot be blank ! | Month resolves to zero |
| 02 | Invalid Run at Date entered. | Run time given with no run date, or the date is not a valid calendar date |
| 03 | Run at Date cannot be before Current Date. | Run date earlier than today |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run date supplied but run time is zero |
| 05 | Invalid Run at Time entered. | Run time out of range, bad minutes, bad seconds, or a same-day time already passed |
| 06 | Year/Month must be in YYYYMM format. | Month does not resolve to a real first day of a month |
| 07 | Year/Month must not be for FUTURE month ! | Month later than the current month |
| 08 | Licensee Yr/Mth data had already processed, please check ! | The licensee is already recorded as processed for that month |
| 09 | Please specify processing option ! | Processing option left blank |
| 10 | Please specify 1=Trial processing, 2=Actual Processing. | Processing option is neither 1 nor 2 |
| 11 | Licensee Yr/Mth data does not exist.Not allow to process. | No monthly licensee detail data for that licensee and month |
| 12 | Teacher payroll process date rec not found in table. | The current month has no payroll processing calendar row |
| 13 | Not allow to process after teacher payroll procss date. | Today has reached the payroll processing day for the current month |
| 14 | Licensee Id must be entered. | Licensee number is zero |
| 15 | Licensee Id not valid Id. | Licensee number is not on the licensee master |
| 16 | You are not authorised to access this Id.Pls check. | The user is not linked to that licensee |
| 17 | Licenseee Id must be <=99. | Licensee number is 100 or more |

---

## 11. Known Defects, Dead Logic And Quirks

These findings come from the source as written.

1. **The month prompt is decorative.** The value typed into "Licensee Data
   Yr/Mth" is overwritten with the current month before it is used. The field
   is still displayed as an updatable, highlighted field, so a user can enter a
   month and believe it was accepted.
2. **Three month validations cannot fire.** The blank-month, month-format and
   future-month tests all run after the month has been set to the current
   month, so messages 01, 06 and 07 are unreachable through normal use.
3. **The payroll cut-off latch cannot be cleared.** The cut-off test is
   performed once, before the panel is first displayed, and its result is held
   in indicators. Those indicators are never reset, and after every redisplay
   the same two messages are reissued. Once the cut-off has been reached, or
   the month has no calendar row, the user can never accept from that session,
   whatever they type.
4. **The cut-off check messages are reported against the month field.** Both
   cut-off messages highlight the month field rather than any field the user
   can act on.
5. **F3 does not return.** The screen legend says "Cmd 01 = Return" and the
   format does capture F3, but the program never tests the F3 indicator.
   Pressing F3 falls through the validation chain and the panel is simply
   redisplayed. Only F1 and F7 leave the panel.
6. **Return key asymmetry.** The panel returns "KG" on accept and "KA" on
   cancel; the controller only tests for "KA". Any return value other than
   "KA" causes a job to be submitted. With the source as written only "KG" and
   "KA" are returned, so the behaviour is correct, but the logic relies on that
   assumption rather than testing for the accept key.
7. **Dead code retained from earlier releases.** The old scan of the processed
   file and the old scan of the royalty detail ledger, which tested licensee
   ranges of 5 and 99, are commented out and have been replaced by direct keyed
   reads. The commented blocks remain in the program and are recorded here as
   required by the source analysis standard.
8. **Validation order is unusual.** The licensee checks run before the month
   and option checks, so a user who has not yet filled in the licensee sees a
   licensee error first even when other fields are also empty.
9. **Both licensee messages point at the same field.** An unknown licensee and
   an unauthorised licensee highlight the licensee field, which is correct, but
   the two conditions are reported by different messages with similar wording.
10. **The schedule year-range message is truncated.** The date utility returns a
    34 character explanation into a 60 character error line, so the utility's
    own wording is shown rather than one of this program's numbered messages.
11. **Typographical errors in messages.** Message 01 spells the word with an
    "i" and message 17 spells it with three "e" characters; message 13 shortens
    "process" to "procss". The texts are reproduced exactly as they appear in
    the source.
12. **The screen legend for the option is offset from the prompt.** The
    "Processing Option...:" legend sits at column 29 while the "(1=Trial,
    2=Actual Processing)" help text starts at column 36, leaving the input cell
    visually detached from its help text.

---

## 12. Rule To Source Traceability

| Rule | Source location |
|---|---|
| BR-001 | SFC707CL.CLP lines 30-37, 39 |
| BR-002 | SFC707.RPG lines 54-56, 149-154 |
| BR-003 | SFC707.RPG lines 139-142 |
| BR-004 | SFC707.RPG lines 144-147 |
| BR-005 | SFC707.RPG lines 109-112, 155-163 |
| BR-006 | SFC707.RPG line 83 |
| BR-007 | SFC707.RPG lines 208-212 |
| BR-008 | SFC707.RPG lines 173-205 |
| BR-009 | SFC707.RPG lines 365-369, 393-398 |
| BR-010 | SFC707.RPG lines 337, 352-363 |
| BR-011 | SFC707.RPG lines 214-225 |
| BR-012 | SFC707.RPG lines 89-103, 125-136 |
| BR-013 | SFC707.RPG lines 229-240; SFC707CL.CLP lines 76-82 |
| BR-014 | SFC707.RPG lines 242-294 |
| BR-015 | SFC707.RPG lines 298-333 |
| BR-016 | SFC707CL.CLP lines 56-61, 76-79 |
| BR-017 | SFC707CL.CLP lines 63-75 |
| BR-018 | SFC707.RPG lines 119-122; SFC707CL.CLP line 52 |
| BR-019 | SFC707CL.CLP line 82 |
| BR-020 | SFC707.RPG lines 18-24 |
| V01 | SFC707.RPG lines 168-171 |
| V02 | SFC707.RPG lines 236-239 |
| V03 | SFC707.RPG lines 244-257 |
| V04 | SFC707.RPG lines 262-270 |
| V05 | SFC707.RPG lines 272-294 |
| V06 | SFC707.RPG lines 298-302 |
| V07 | SFC707.RPG lines 304-309 |
| V08 | SFC707.RPG lines 311-318 |
| V09 | SFC707.RPG lines 320-324 |
| V10 | SFC707.RPG lines 326-333 |
| V11 | SFC707.RPG lines 187-195 |
| V12 | SFC707.RPG lines 208-212 |
| V13 | SFC707.RPG lines 352-363 |
| V14 | SFC707.RPG lines 214-218 |
| V15 | SFC707.RPG lines 220-225 |
| V16 | SFC707.RPG lines 365-398 |
| V17 | SFC707.RPG lines 90-96 |
| V18 | SFC707.RPG lines 98-103, 132-136 |
| V19 | SFC707.RPG lines 139-142 |
| V20 | SFC707.RPG lines 144-147 |
| V21 | SFC707.RPG lines 149-154 |
| V22 | SFC707.RPG lines 155-163 |

---

## 13. Open Items - Unable To Determine From Source

| Item | Why it cannot be answered |
|---|---|
| What the batch job actually processes | SFC702JQ source is not present in this repository. The screen note is the only description available |
| What trial mode does differently from actual mode | The option value is passed to SFC702JQ; the difference in behaviour is inside that program |
| Structure of SFLPRD, SFRDTLL2, SFCMST, SFRUAL | No DDS source for these files exists in this repository; field meanings are inferred from how this program uses them |
| Whether the batch job is commit-controlled | Determined inside SFC702JQ |
| Where the licensee error listing produced by the batch job is sent | Determined inside SFC702JQ |
| Whether option 8228 resolves to a queue dedicated to licensee processing | The job queue options table data is not available; only the lookup call is visible |
| Which menu the user is offered this function from | Menu data is not part of the source analysed |
| Whether a prior menu function generates the "A" status licensee detail data | The generating program is outside the scope of this module |

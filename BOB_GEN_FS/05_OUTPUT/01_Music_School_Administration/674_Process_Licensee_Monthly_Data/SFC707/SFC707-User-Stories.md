# Process Licensee Monthly Data - User Stories

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** User Stories With Acceptance Criteria
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

Every story below is derived from behaviour that is present in the source. No
story has been invented to fill a gap. Where the source leaves a question open,
it is listed in the final section rather than written as a story.

---

## Table of Contents

1. [How To Read These Stories](#1-how-to-read-these-stories)
2. [Epic Overview](#2-epic-overview)
3. [Epic 1 - Controlled Entry To The Function](#3-epic-1---controlled-entry-to-the-function)
4. [Epic 2 - Naming The Licensee To Run](#4-epic-2---naming-the-licensee-to-run)
5. [Epic 3 - Protecting The Monthly Cycle](#5-epic-3---protecting-the-monthly-cycle)
6. [Epic 4 - Choosing What Kind Of Run And When](#6-epic-4---choosing-what-kind-of-run-and-when)
7. [Epic 5 - Submitting The Job And Knowing It Was Accepted](#7-epic-5---submitting-the-job-and-knowing-it-was-accepted)
8. [Story To Rule Traceability](#8-story-to-rule-traceability)
9. [Stories This Module Does Not Satisfy](#9-stories-this-module-does-not-satisfy)

---

## 1. How To Read These Stories

| Field | Meaning |
|---|---|
| Story | The standard user story statement |
| Priority | Must, Should or Could, judged from how central the behaviour is to the function |
| Basis | The business rule identifier from the Business Rules Wiki for this module |
| Acceptance criteria | Given, When, Then statements that can be checked against the program as written |

Actors used in these stories:

| Actor | Meaning in the source |
|---|---|
| Administration officer | The signed-on user who opens menu option 674 |
| Security system | The common security program called by the controller at start up |
| Batch scheduler | The queue that holds the submitted job until its scheduled time |

---

## 2. Epic Overview

| Epic | Theme | Stories |
|---|---|---|
| 1 | Controlled entry to the function | US-001 to US-003 |
| 2 | Naming the licensee to run | US-004 to US-008 |
| 3 | Protecting the monthly cycle | US-009 to US-013 |
| 4 | Choosing what kind of run, and when | US-014 to US-018 |
| 5 | Submitting the job and knowing it was accepted | US-019 to US-022 |

---

## 3. Epic 1 - Controlled Entry To The Function

### US-001 Only permitted staff can open the function

**As an** administration officer, **I want** the menu option to refuse me unless
I hold the right for this program, **so that** licensee monthly runs cannot be
started by staff who are not authorised to start them.

- **Priority:** Must
- **Basis:** BR-001
- **Acceptance criteria**
  - Given I do not hold the minimum level required for program SFC707 in system
    SCH, When I select the menu option, Then the function ends and no screen and
    no batch job appears.
  - Given I hold the required level, When I select the menu option, Then the
    processing screen is displayed.
  - Given the security check does not return "OK", When the controller receives
    the result, Then it stops before any submission can happen.

### US-002 I can only run the licensees I am linked to

**As an** administration officer, **I want** the system to check that the
licensee I name is one of mine, **so that** I cannot run another licensee's
royalty cycle.

- **Priority:** Must
- **Basis:** BR-002
- **Acceptance criteria**
  - Given I am linked to licensee 12, When I enter licensee 12 and press F7,
    Then the authorisation check passes.
  - Given I am linked to licensee 12, When I enter licensee 30 and press F7,
    Then the panel shows "You are not authorised to access this Id.Pls check.",
    the licensee field is highlighted, and no job is submitted.

### US-003 I can see whose cycle I am about to run

**As an** administration officer, **I want** the licensee name to appear beside
the number I type, **so that** I can see I have picked the right licensee before
the run starts.

- **Priority:** Should
- **Basis:** BR-005
- **Acceptance criteria**
  - Given I enter a valid licensee number and press F7, When the panel is
    redisplayed or the run proceeds, Then the licensee description from the
    licensee master is shown on the same line as the licensee number.
  - Given the licensee number is not on the licensee master, When I press F7,
    Then the description line is cleared and the unknown licensee message is
    shown.

---

## 4. Epic 2 - Naming The Licensee To Run

### US-004 The licensee number is mandatory

**As an** administration officer, **I want** to be told when I have not named a
licensee, **so that** I never submit a run with no subject.

- **Priority:** Must
- **Basis:** BR-003
- **Acceptance criteria**
  - Given the licensee number is blank or zero, When I press F7, Then the panel
    shows "Licensee Id must be entered.", the licensee field is highlighted, and
    the panel waits for me again.

### US-005 Only real licensee numbers are accepted

**As an** administration officer, **I want** out-of-range licensee numbers
rejected, **so that** a typing mistake cannot start a meaningless run.

- **Priority:** Must
- **Basis:** BR-004
- **Acceptance criteria**
  - Given I enter 100 or more as the licensee number, When I press F7, Then the
    panel shows "Licenseee Id must be <=99." and no job is submitted.
  - Given I enter a number between 1 and 99, When I press F7, Then this check
    passes and the later licensee checks are applied.

### US-006 An unknown licensee is refused

**As an** administration officer, **I want** a licensee number that does not
exist refused, **so that** the batch job is never started for a licensee that
has no records.

- **Priority:** Must
- **Basis:** BR-005
- **Acceptance criteria**
  - Given the licensee number is not on the licensee master, When I press F7,
    Then the panel shows "Licensee Id not valid Id." and no job is submitted.

### US-007 The run month is the current month

**As an** administration officer, **I want** the run to be tied to the current
month, **so that** I cannot accidentally re-run a closed period.

- **Priority:** Must
- **Basis:** BR-006
- **Acceptance criteria**
  - Given today is in March 2020, When I press F7 with any value in the month
    field, Then the run that is submitted is for 202003 regardless of what I
    typed.
  - Given I type a month other than the current month, When I press F7, Then
    the submitted job still carries the current month.

### US-008 The month must not be a future month

**As an** administration officer, **I want** a future month rejected, **so that**
a run is never scheduled against data that does not exist yet.

- **Priority:** Could
- **Basis:** BR-007, BR-008
- **Acceptance criteria**
  - Given the month value resolves to a month later than the current month,
    When the panel validates it, Then "Year/Month must not be for FUTURE month
    !" is shown.
  - Given the month value does not resolve to a real first day of a month, When
    the panel validates it, Then "Year/Month must be in YYYYMM format." is
    shown.
  - Note: because of BR-006 the month is always the current month, so in the
    delivered program these two criteria cannot be reached from the keyboard.

---

## 5. Epic 3 - Protecting The Monthly Cycle

### US-009 A licensee can only be processed once per month

**As an** administration officer, **I want** a second attempt for a licensee and
month blocked, **so that** payroll and royalty figures are not produced twice.

- **Priority:** Must
- **Basis:** BR-010
- **Acceptance criteria**
  - Given the licensee is already recorded as processed for the month, When I
    press F7, Then the panel shows "Licensee Yr/Mth data had already processed,
    please check !" and no job is submitted.
  - Given the licensee is not recorded as processed, When I press F7, Then this
    check passes.

### US-010 The data must be there before the run

**As an** administration officer, **I want** the run blocked when the monthly
licensee detail data has not been captured, **so that** the batch job never runs
against an empty month.

- **Priority:** Must
- **Basis:** BR-009
- **Acceptance criteria**
  - Given no accepted licensee detail record exists for that licensee and month,
    When I press F7, Then the panel shows "Licensee Yr/Mth data does not
    exist.Not allow to process." and no job is submitted.
  - Given the detail data exists, When I press F7, Then this check passes.

### US-011 No run after the payroll cut-off day

**As a** royalty supervisor, **I want** licensee processing blocked once the
teacher payroll day for the month has arrived, **so that** payroll and royalty
numbers stay consistent.

- **Priority:** Must
- **Basis:** BR-012
- **Acceptance criteria**
  - Given the current month has no payroll processing calendar row, When the
    panel opens, Then "Teacher payroll process date rec not found in table." is
    shown and the panel can never be accepted.
  - Given the payroll processing day for the current month is the 20th and today
    is the 20th or later, When the panel opens, Then "Not allow to process after
    teacher payroll procss date." is shown and the panel can never be accepted.
  - Given the payroll processing day is the 20th and today is the 19th, When I
    complete the panel and press F7, Then this check does not stop the run.

### US-012 The cut-off block is stated to the user

**As an** administration officer, **I want** to be told why I cannot run, **so
that** I know whether to wait, to fix data, or to go to another function.

- **Priority:** Should
- **Basis:** BR-012, section 11 of the Business Rules Wiki
- **Acceptance criteria**
  - Given the cut-off test has failed once, When I press F7 again after any
    correction, Then the same cut-off message is shown again and the panel stays
    blocked for this session.
  - Note: the panel gives no way to continue past a failed cut-off check, and
    no message text explains what to do next.

### US-013 Nothing on this screen changes data

**As an** administration officer, **I want** the panel to only validate and
request, **so that** I can leave the screen midway without leaving partial
results behind.

- **Priority:** Must
- **Basis:** BR-020
- **Acceptance criteria**
  - Given I open the panel, complete it and press F1, When the function ends,
    Then no database record has been added, changed or removed by this function.
  - Given the panel reports a validation failure, When I leave with F1, Then no
    repair of any kind is needed, because nothing was written.

---

## 6. Epic 4 - Choosing What Kind Of Run And When

### US-014 I must say whether this is a trial or an actual run

**As an** administration officer, **I want** to choose trial or actual
processing explicitly, **so that** I can test a licensee month before committing
it.

- **Priority:** Must
- **Basis:** BR-011
- **Acceptance criteria**
  - Given the option is blank, When I press F7, Then the panel shows "Please
    specify processing option !" and no job is submitted.
  - Given the option is not 1 and not 2, When I press F7, Then the panel shows
    "Please specify 1=Trial processing, 2=Actual Processing." and no job is
    submitted.
  - Given the option is 1 or 2, When I press F7, Then the value is passed to the
    submitted job unchanged.

### US-015 I can defer the run to a later date and time

**As a** royalty supervisor, **I want** to schedule the run for a quiet time,
**so that** the month end work does not compete with daytime counter activity.

- **Priority:** Must
- **Basis:** BR-013, BR-016, BR-017
- **Acceptance criteria**
  - Given I supply both a run date and a run time and press F7, When the
    controller submits the job, Then the job is submitted with that scheduled
    date and scheduled time and does not start immediately.
  - Given I leave both blank and press F7, When the controller submits the job,
    Then the job is submitted to run immediately.

### US-016 A deferred run must name both a date and a time

**As a** royalty supervisor, **I want** half-specified schedules rejected, **so
that** I never think a run is deferred when it will in fact run at once.

- **Priority:** Must
- **Basis:** BR-013
- **Acceptance criteria**
  - Given I enter a run date and leave the run time zero, When I press F7, Then
    the panel shows "Run at Time can only be 0 if the Run at Date is blank.".
  - Given I enter a run time and leave the run date zero, When I press F7, Then
    the panel shows "Invalid Run at Date entered.".

### US-017 A deferred run cannot be in the past

**As a** royalty supervisor, **I want** past dates and past times rejected, **so
that** I am not left waiting for a job that will never be released.

- **Priority:** Must
- **Basis:** BR-014, BR-015
- **Acceptance criteria**
  - Given the run date is earlier than today, When I press F7, Then the panel
    shows "Run at Date cannot be before Current Date.".
  - Given the run date is today and the run time is earlier than the current
    clock time, When I press F7, Then the panel shows "Invalid Run at Time
    entered.".
  - Given the run date is today and the run time is later than the current clock
    time, When I press F7, Then the schedule is accepted.
  - Given the run time is greater than 235959, or has more than 59 minutes or 59
    seconds, When I press F7, Then the panel shows "Invalid Run at Time
    entered.".
  - Given the run date is not a real calendar date, When I press F7, Then the
    panel shows "Invalid Run at Date entered.".
  - Given the run date year is outside the supported range, When I press F7,
    Then the date utility's own message is shown on the error line.

### US-018 The screen tells me what I am committing to

**As an** administration officer, **I want** the panel to state plainly what the
submitted job will do, **so that** I do not press Accept without understanding
the consequences.

- **Priority:** Should
- **Basis:** Screen text of SFC707FM, format SCRN1
- **Acceptance criteria**
  - Given the panel is displayed, When I look at rows 10 to 19, Then the panel
    states that submitting the process submits teacher payroll, royalty, teacher
    teaching hour and enrolment count processing, and that an error listing
    stops processing.
  - Given the panel is displayed, When I look at row 8, Then the option help
    text reads "(1=Trial, 2=Actual Processing)".

---

## 7. Epic 5 - Submitting The Job And Knowing It Was Accepted

### US-019 Accepting submits exactly one job

**As an** administration officer, **I want** Accepting the panel to submit the
processing job, **so that** the licensee month is actually processed.

- **Priority:** Must
- **Basis:** BR-016
- **Acceptance criteria**
  - Given every validation has passed, When I press F7, Then exactly one job
    named SFC702JQ is submitted, carrying my licensee number, the licensee
    number, the month and the processing option.
  - Given every validation has passed, When the job is submitted, Then it is
    placed on the batch queue resolved from option 8228 of the job queue options
    table.

### US-020 Cancelling submits nothing

**As an** administration officer, **I want** a way to back out, **so that** I can
leave the panel when I have changed my mind.

- **Priority:** Must
- **Basis:** BR-018
- **Acceptance criteria**
  - Given the panel is displayed, When I press F1, Then the controller stops,
    no queue is resolved and no job is submitted.
  - Given the panel is displayed, When I press F3, Then the panel does not exit;
    the response is validated and the panel is redisplayed.

### US-021 I am told the job has been queued

**As an** administration officer, **I want** confirmation that my request was
accepted, **so that** I do not submit the run a second time.

- **Priority:** Should
- **Basis:** BR-019
- **Acceptance criteria**
  - Given the job has been submitted, When the function ends, Then the standard
    job-queue message is shown naming job SFC702JQ.

### US-022 Mistakes are explained one at a time, at the field

**As an** administration officer, **I want** each problem pointed at the field
that caused it, **so that** I can correct it without guessing.

- **Priority:** Should
- **Basis:** Section 7 validation rules V01 to V22
- **Acceptance criteria**
  - Given one or more fields are invalid, When I press F7, Then exactly one
    message is shown on the red error line and the responsible field is
    highlighted and reversed.
  - Given I correct the field and press F7 again, When another field fails,
    Then that field's message replaces the previous one and any earlier
    highlight is cleared.

---

## 8. Story To Rule Traceability

| Story | Title | Rule | Source location |
|---|---|---|---|
| US-001 | Only permitted staff can open the function | BR-001 | SFC707CL.CLP 30-39 |
| US-002 | I can only run the licensees I am linked to | BR-002 | SFC707.RPG 54-56, 149-154 |
| US-003 | I can see whose cycle I am about to run | BR-005 | SFC707.RPG 109-112, 155-163 |
| US-004 | The licensee number is mandatory | BR-003 | SFC707.RPG 139-142 |
| US-005 | Only real licensee numbers are accepted | BR-004 | SFC707.RPG 144-147 |
| US-006 | An unknown licensee is refused | BR-005 | SFC707.RPG 155-163 |
| US-007 | The run month is the current month | BR-006 | SFC707.RPG 83 |
| US-008 | The month must not be a future month | BR-007, BR-008 | SFC707.RPG 173-212 |
| US-009 | A licensee can only be processed once per month | BR-010 | SFC707.RPG 337, 352-363 |
| US-010 | The data must be there before the run | BR-009 | SFC707.RPG 365-369, 393-398 |
| US-011 | No run after the payroll cut-off day | BR-012 | SFC707.RPG 89-103, 125-136 |
| US-012 | The cut-off block is stated to the user | BR-012 | SFC707.RPG 89-103, 125-136 |
| US-013 | Nothing on this screen changes data | BR-020 | SFC707.RPG 18-24 |
| US-014 | Trial or actual must be chosen | BR-011 | SFC707.RPG 214-225 |
| US-015 | I can defer the run | BR-013, BR-016, BR-017 | SFC707.RPG 229-232; SFC707CL.CLP 63-79 |
| US-016 | A deferred run must name both date and time | BR-013 | SFC707.RPG 236-240, 298-302 |
| US-017 | A deferred run cannot be in the past | BR-014, BR-015 | SFC707.RPG 242-333 |
| US-018 | The screen tells me what I am committing to | Screen text | SFC707FM.DSPF 51-91 |
| US-019 | Accepting submits exactly one job | BR-016 | SFC707CL.CLP 56-79 |
| US-020 | Cancelling submits nothing | BR-018 | SFC707.RPG 119-122; SFC707CL.CLP 52 |
| US-021 | I am told the job has been queued | BR-019 | SFC707CL.CLP 82 |
| US-022 | Mistakes are explained one at a time | V01-V22 | SFC707.RPG 114-398 |

---

## 9. Stories This Module Does Not Satisfy

These are legitimate user needs that the delivered program does not meet. They
are recorded as gaps, not as implemented behaviour.

| Gap | Observed behaviour | Evidence |
|---|---|---|
| I want to process a month other than the current month | The month field is accepted visually but its value is always replaced by the current month | SFC707.RPG line 83 |
| I want F3 to take me back to the menu | F3 is captured but never acted on; the panel is simply redisplayed | SFC707FM.DSPF line 16; no F3 test in SFC707.RPG |
| I want to leave the panel once the cut-off has blocked me | Once the cut-off check has fired the panel stays blocked for the whole session; the only exit is F1 | SFC707.RPG 89-103, 116, 125-136 |
| I want the batch result on my screen | Only a "job submitted" message is shown; the outcome of the run is not reported back | SFC707CL.CLP 76-82 |
| I want to see or cancel a job I have already scheduled | This function offers no way to list or cancel a submitted job | No such code in SFC707CL.CLP |
| I want to run a whole group of licensees at once | Only one licensee per submission is accepted | SFC707FM.DSPF line 97; SFC707.RPG 139-163 |
| I want to know where the error listing produced by the run goes | Not shown by this function and not determinable from available source | SFC702JQ source unavailable |

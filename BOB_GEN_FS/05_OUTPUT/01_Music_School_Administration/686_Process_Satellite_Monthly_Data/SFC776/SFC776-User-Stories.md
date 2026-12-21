# Process Satellite Monthly Data

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Process Satellite Monthly Data module (SFC776CL/SFC776) from the perspective
of the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

The actual monthly processing (Teacher Payroll, Royalty, Teacher Teaching
Hour and Enrolment count) runs in a background batch job (SFC777JQ) whose
source is not in this repository; stories therefore describe what the user
can see and control at submission time, and note where the batch behaviour
cannot be determined from the available source.

---

## Metadata

| Field | Value |
|---|---|
| Module | Process Satellite Monthly Data (S686) |
| Primary Program | SFC776 |
| Controller | SFC776CL |
| Display File | SFC776FM |
| Batch job submitted | SFC777JQ |
| Document date | 2026-12-20 |
| Document standard | v2 Business View |
| Related module | 674 - Process Licensee Monthly Data (SFC707), same family |

---

## Theme 1: Getting In

### US-01 As an authorised administrator I want the system to let me start the satellite monthly process only if I am allowed

So that satellite monthly data is started only by people who have been given
this responsibility.

- AC-01-1: When I select menu function 686, the system checks my user id
  against the authorisation for program SFC776 (minimum level 1).
- AC-01-2: If I am not authorised, the program ends and no screen is shown.
- AC-01-3: If I am authorised, the selection screen is displayed.

### US-02 As an authorised administrator I want the system to stop me from processing a satellite I am not responsible for

So that each person only runs monthly processing for satellites they have
been assigned.

- AC-02-1: When I enter a satellite id and press Accept, the system checks
  whether my user id is authorised for that specific satellite.
- AC-02-2: If I am not authorised for the satellite, I see the message
  "You are not authorised to access this Id.Pls check." and the screen
  re-displays.
- AC-02-3: No batch job is submitted when the authorisation check fails.

---

## Theme 2: Selecting The Satellite And Month

### US-03 As an administrator I want to choose which satellite to process

So that I can run the monthly process for one satellite at a time.

- AC-03-1: The screen shows a Satellite Id input field. It is not pre-filled
  (it starts at 0), so I must type the satellite id.
- AC-03-2: If I leave it at 0, I see "Satellite Id must be entered."
- AC-03-3: If I type an id below 100, I see "Satellite Id must be =>100."
  because ids below 100 are not satellites.
- AC-03-4: If the id does not exist in the satellite master, I see
  "Satellite Id not valid Id."
- AC-03-5: When the id is valid, the satellite description is shown next to
  it so I can confirm I have the right satellite.

### US-04 As an administrator I want the processing month to default to the current month

So that the common case (processing the month just ended, or the current
month) needs no typing.

- AC-04-1: The Process Yr/Mth field is pre-filled with the current year and
  month in YYYYMM form.
- AC-04-2: I can overwrite it with another month.
- AC-04-3: If I clear it, I see "Year/Month cannot be blank !".
- AC-04-4: If I enter a value that is not a real year/month, I see
  "Year/Month must be in YYYYMM format."
- AC-04-5: If the year is outside the supported range, the year-range
  checker shows its own explanatory message.

### US-05 As an administrator I want to be prevented from processing a future month

So that data is only processed for months that have actually occurred.

- AC-05-1: If the Process Yr/Mth is later than the current year/month, I see
  "Item Year/Month must not be for FUTURE month !".
- AC-05-2: No batch job is submitted for a future month.

---

## Theme 3: Choosing How The Run Happens

### US-06 As an administrator I want to choose Trial or Actual processing

So that I can test a month before the real run, without affecting the
production outcome.

- AC-06-1: The Processing Option field accepts 1 (Trial) or 2 (Actual).
- AC-06-2: If I leave it blank, I see "Please specify processing option !".
- AC-06-3: If I enter anything other than 1 or 2, I see
  "Please specify 1=Trial processing, 2=Actual Processing."
- AC-06-4: The option I choose is passed to the background batch job, which
  performs the processing in the mode I selected.
- AC-06-5: Whether the Trial run prevents or allows the later Actual run for
  the same month is determined by the batch program, whose source is not in
  this repository: Unable to determine from source code.

### US-07 As an administrator I want to let the batch job run immediately

So that the processing starts straight away when I submit.

- AC-07-1: If both the Run At Date and the Run At Time are blank, the batch
  job is submitted with no schedule and runs as soon as its job queue runs
  it.
- AC-07-2: The screen defaults Run At Date to today and Run At Time to 0;
  that combination is not "immediate" and is rejected (see US-08). To get an
  immediate run I must clear the Run At Date.

### US-08 As an administrator I want to schedule the batch job for a later date and time

So that I can submit several satellites and have them processed overnight or
at a chosen moment.

- AC-08-1: I can enter a Run At Date (dd/mm/yyyy) and a Run At Time
  (hh:mm:ss).
- AC-08-2: If I enter a date but leave the time at 0, I see "Run at Time can
  only be 0 if the Run at Date is blank."
- AC-08-3: If I enter a time but leave the date blank, I see "Invalid Run at
  Date entered."
- AC-08-4: If the date is not a real calendar date, I see "Invalid Run at
  Date entered."
- AC-08-5: If the date is before today, I see "Run at Date cannot be before
  Current Date."
- AC-08-6: If the year of the date is outside the supported range, the
  year-range checker shows its own explanatory message.
- AC-08-7: If the time is not a valid time of day, I see "Invalid Run at
  Time entered."
- AC-08-8: If I schedule for today, the time must be later than the current
  time; otherwise I see "Invalid Run at Time entered."
- AC-08-9: When accepted, the job is submitted with that exact date and time
  as its scheduled start.

---

## Theme 4: Safety Gates

### US-09 As an administrator I want the system to block me after the teacher payroll process date has passed

So that the satellite monthly process always completes before the teacher
payroll run of the month, keeping the two processes in the correct order.

- AC-09-1: When the screen loads, the system looks up the teacher payroll
  process date for the current month.
- AC-09-2: If no payroll date record exists for the current month, I see
  "Teacher payroll process date rec not found in table." on the screen.
- AC-09-3: If today is on or after that date, I see "Not allow to process
  after teacher payroll procss date." on the screen.
- AC-09-4: The check is evaluated once when the screen loads. (Found
  defect: the re-check on Accept is unreachable in the staged display file,
  so a run can still be submitted after the date has passed once the screen
  is loaded; see the Business Rules Wiki, Quirk Q10.)

### US-10 As an administrator I want the system to stop me from processing the same satellite month twice

So that monthly figures are never calculated over themselves.

- AC-10-1: When I accept, the system checks whether a processing record
  already exists for this satellite and month.
- AC-10-2: If it does, I see "Satellite data had already processed, please
  check !" and no batch job is submitted.
- AC-10-3: If I did not intend to re-process, the message tells me to check
  (for example, the month may already be done, or my Trial/Actual choice may
  have already consumed the month -- batch-side behaviour is Unable to
  determine from source code).

### US-11 As an administrator I want the system to confirm that the month has data before starting

So that the batch job is not started for a satellite month with nothing to
process.

- AC-11-1: When I accept, the system checks for an active monthly detail
  record for this satellite and month.
- AC-11-2: If none exists, I see "Satellite Yr/Mth data does not exist.Not
  allow to process." and no batch job is submitted.

---

## Theme 5: Seeing What Will Happen

### US-12 As an administrator I want to see the royalty month that will be used

So that I know which royalty period the run will target before I submit.

- AC-12-1: The screen shows a read-only Royalty Yr/Mth field.
- AC-12-2: The value is derived from my Process Yr/Mth: months 01, 04, 07,
  10 map to the same month; months 02, 05, 08 map to plus two months; months
  03, 06, 09 map to plus one month; months 11 and 12 map to January of the
  following year (year taken from the system year, see the Business Rules
  Wiki quirk on Nov/Dec).
- AC-12-3: The derived royalty year/month is passed to the batch job.

### US-13 As an administrator I want to see the satellite description and the current date and time

So that I can confirm the selection and the moment of submission at a
glance.

- AC-13-1: When the satellite id validates, its description is displayed.
- AC-13-2: If the id does not validate, the description is cleared.
- AC-13-3: The system date and time are displayed on the screen.

### US-14 As an administrator I want a warning before I commit to the run

So that I understand what a submission starts.

- AC-14-1: The screen displays warning text stating that submitting starts
  the Teacher Payroll, Royalty, Teacher Teaching Hour and Enrolment count
  processes.
- AC-14-2: The warning also states that if any error occurs during the run,
  an error listing is produced and processing is stopped.

---

## Theme 6: Finishing And Getting Feedback

### US-15 As an administrator I want to leave without submitting

So that I can inspect or change my mind without side effects.

- AC-15-1: Pressing Return (F1) ends the program.
- AC-15-2: No batch job is submitted and no data is changed.
- AC-15-3: I am returned to the menu.

### US-16 As an administrator I want confirmation that the job was submitted

So that I know the run is queued, and where to look for its results.

- AC-16-1: After a successful Accept, the batch job (job name SFC777JQ) is
  submitted to the configured job queue.
- AC-16-2: A job-submission confirmation message is posted to me referencing
  the job name.
- AC-16-3: The job carries my user number, the satellite id, the process
  year/month, the derived royalty year/month, and my Trial/Actual option.
- AC-16-4: What the job does when it runs, and how I review its results and
  any error listing, is determined by the batch program, whose source is not
  in this repository: Unable to determine from source code.

---

## Roles Referenced

| Role | Appears in |
|---|---|
| Authorised administrator (monthly process coordinator) | all stories |
| System administrator (maintains satellites, authorisation, payroll dates) | context for US-01, US-02, US-09 |

## Known Limitations Of This Story Set

1. The batch program SFC777JQ is not in the repository; every story that
   depends on batch-side behaviour marks it "Unable to determine from source
   code" rather than guessing.
2. The Trial (1) versus Actual (2) interaction -- for example whether a Trial
   run blocks the later Actual run -- is a batch-side question and is left
   undetermined for the same reason.
3. The Royalty Yr/Mth derivation for November/December uses a work field
   whose definition is missing from the staged source; the story states the
   visible rule and defers the year-source question to the Business Rules
   Wiki (Quirk Q2).

---

*End of User Stories - SFC776 - Process Satellite Monthly Data*

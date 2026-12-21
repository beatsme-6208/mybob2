# Course Receipt In Advance Listing

## User Stories

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Batch report program | SPM788JQ (job RA_RPT) |
| Document date | 2026-12-20 |

### US-01: Request the receipt-in-advance report for the current date

As a music school administration user, I select the menu option
"Course Receipt In Advance Listing" so that a listing of receipts taken in
advance for courses can be produced.

Acceptance criteria:
- The selection screen displays with the title "Receipt-In-Advance Listing".
- The report date as at is pre-filled with today's date (DD/MM/YYYY).
- The current system date and time are displayed on the top line.
- The school field shows the label "(Blank = all authorised schools)".
- I can choose one or both report formats:
  1. Details by School, Base, Course - Unit
  2. Summary By School, Item Month

### US-02: Run the report for a specific single school

As a user, I enter a school number in the School field so that the report
covers that school.

Acceptance criteria:
- The school number is a 3-digit field.
- When I accept the selections, the entered school number is recorded in the
  per-run workfile (added only if that school is not already recorded for
  this run), and the run is flagged as a specific-school selection (Y).
- Note (as-patched source): with the current active code, an entered school
  number is not validated for existence or for user authorization (the
  validation chain only executes in the blank-school branch); see Business
  Rules wiki BR-07 and observation S1.

### US-03: Run the report for several schools at once (multi-select)

As a user, I press Cmd 02 (Multi School) so that I can pick several schools
in the multi-store selection screen.

Acceptance criteria:
- The multi-store selection program (SST632) opens.
- If I select one or more stores there, the School field is cleared, its
  label changes to "Multi-selected", and the single-school entry is
  write-protected for this run.
- If I close the multi-select screen without any selection, the label shows
  "(Blank = all authorised schools)" and the run is flagged as all-schools
  (N).

### US-04: Be told when my selections are invalid

As a user, when I accept with an incomplete or invalid selection, I want a
clear message on the screen instead of a silent failure.

Acceptance criteria (each failure re-displays the screen with the relevant
field highlighted):
- Report date as at blank: "Report date as at must not be blank !"
- Report date as at not a valid date: "Report date as at must be in YYYYMM
  format." (message verbatim from source; field is DD/MM/YYYY)
- Report date as at outside the acceptable year range: screen re-displayed
  (range error handled by the date-validation utility).
- Neither report format selected: "At least one report must be selected."
- School validation failure (as patched, when no school number is entered):
  "School selected does not exist."

### US-05: Schedule the report to run later

As a user, I enter a Run at Date and Run at Time so that the report job is
submitted for a later time instead of running now.

Acceptance criteria:
- Run at Date is entered as DD/MM/YYYY and must not be blank if a time is
  given ("Invalid Run at Date entered.").
- Run at Date must be a real calendar date and within the acceptable year
  range.
- Run at Date must not be before today ("Run at Date cannot be before
  Current Date.").
- Run at Time is entered as HH:MM:SS and must not be zero when a date is
  given ("Run at Time can only be 0 if the Run at Date is blank.").
- Run at Time must be within 00:00:00 to 23:59:59 and, if the date is
  today, must not be earlier than the current time
  ("Invalid Run at Time entered.").
- If both Run at Date and Run at Time are left blank, the report runs
  immediately (no scheduling).
- The report job (named RA_RPT, program SPM788JQ) is submitted to the job
  queue determined by system option 8228, either immediately or scheduled
  for the entered date and time.
- After submission the user receives a job-queue message for job RA_Rpt.

### US-06: Cancel the request

As a user, I press Cmd 01 (Return) to abandon the request without running
any report.

Acceptance criteria:
- No report job is submitted.
- The per-run workfile member created for the run is deleted.
- The screen ends and control returns to the menu.

### US-07: Receive the report

As a user, I want the report delivered to me as spooled output.

Acceptance criteria:
- The report is produced by the batch job RA_RPT (program SPM788JQ) using
  the selections exactly as accepted (school set, report formats 1 and/or 2,
  report date as at).
- The spooled output name and exact report layout are determined by
  SPM788JQ, whose source is not staged for this module: Unable to determine
  from source code.

### US-08: First-time use for my user id

As a user, on my first use of this function, the system must not fail because
no per-user preference record exists for me.

Acceptance criteria:
- The program looks up my user id in the menu preference file.
- If no record exists, a new record is created for me and the program
  continues.
- If the record already exists, it is used as-is.

### Traceability to business rules

| Story | Business rules |
|---|---|
| US-01 | BR-09, BR-10, BR-12, BR-16 |
| US-02 | BR-06, BR-07, BR-08 |
| US-03 | BR-04, BR-05, BR-06 |
| US-04 | BR-07, BR-10, BR-13, BR-14, BR-15 |
| US-05 | BR-17 to BR-25, BR-32, BR-33, BR-34 |
| US-06 | BR-26, BR-29, BR-31 |
| US-07 | BR-33, BR-34, BR-35 |
| US-08 | BR-02 |

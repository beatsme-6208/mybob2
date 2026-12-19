# Exam Payment By Sch/Period/Grade
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Exam Payment By Sch/Period/Grade** module (S515, panel
SXM683, CLP wrapper SXM683CL, batch report program SXM684, job-queue CLP
SXM684JQ). Roles are expressed in plain business terms. Each acceptance
criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S515 -- Exam Payment By Sch/Period/Grade |
| Primary Program | SXM683 (panel) |
| Controller | SXM683CL (no SGM580 check; work-file setup, CALL SXM683, then MENU16 option 8228 -> SBMJOB SXM684JQ immediate or scheduled, MSGJOBQ status) |
| Menu | Exam Payment By Sch/Period/Grade (screen title "Exam Fee Collection By Exam Code") |
| Access Level | No program-level check in the CLP; school scope limited by the user's authorised-school list (menu enforcement: Unable to determine from source code) |
| Source Files | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\ (SXM683.RPG, SXM683CL.CLP, SXM683FM.DSPF, SXM684.RPG, SXM684JQ.CLP, SXM684RP.PRTF, SXM684R2.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the reporting scope | US-001, US-002 |
| Epic 2: Produce the listings | US-003, US-004, US-005 |

## How to Access This Module

Menu: Exam Payment By Sch/Period/Grade. Screen SXM683 (SCRN1) shows the two
report checkboxes ("1. Details By Receipt Sch,Exam Grade,Candidate#" and
"2. Summary By Receipt Sch,Exam Grade"), the Receipt School field (with the
school name or the "(Blank = all authorised schools)" / "Multi-selected"
label), the Exam Code field (with the exam name or the "(Blank = all)" /
"Multi-selected" label), the Exam Period field "(YYYY/MM)", the Receipt Date
from/To fields with the "AND/OR" hint, the Schedule Run Date and Schedule Run
Time fields, and the command footer (Cmd01 Return, Cmd02 Multi School, Cmd03
Multi Exam, Cmd07 Accept Selections) with a red error line.

## Epic 1: Choose the reporting scope

### US-001 | Select reports, school, exam code, exam period and receipt dates

As a finance user,
I want to choose which listing(s) to produce, for which school(s), which exam
code(s), which exam period and which receipt date range,
So that I can examine exactly the examination payments I need.

Acceptance Criteria:
- Two report checkboxes are offered: Details By Receipt Sch, Exam Grade,
  Candidate# and Summary By Receipt Sch, Exam Grade (BR-003, BR-011).
- The receipt school is blankable; a blank school means all authorised schools
  (BR-004, BR-014, BR-016).
- Cmd02 opens the multi-school selection; when multiple schools are selected the
  field is write-protected and the label reads "Multi-selected" (BR-004).
- The exam code is blankable; a blank code means all exams (BR-005, BR-014,
  BR-016).
- Cmd03 opens the multi-exam-code selection; when multiple exams are selected
  the field is write-protected and the label reads "Multi-selected" (BR-005).
- The exam period is mandatory, in YYYY/MM format (BR-009).
- The receipt date range is optional and defaults to blank (BR-003, BR-010).
- A scheduled run date and time are optional (BR-003, BR-012, BR-013).

### US-002 | Have the selections validated

As a finance user,
I want invalid selections to be rejected with a clear message,
So that the listings I submit are meaningful and within my authority.

Acceptance Criteria:
- A keyed school that does not exist in the school table is rejected with
  "School selected does not exist." (BR-006).
- A keyed school I am not authorised for is rejected with "You are not
  authorised to access this school." (BR-007).
- A keyed exam code not in the exam master is rejected with "Examination code
  does not exist, please check." (BR-008).
- A blank exam period is rejected with "Please enter either exam period or exam
  date range."; a malformed period with "Exam period must be YYYYMM format."
  (BR-009).
- A receipt date that is not a valid DDMMYYYY date is rejected (errors 17/19);
  a date to later than today is rejected with "Date to must be <= system date.";
  a date to earlier than date from with either date given is rejected with
  "Date from must be <= date to." (BR-010).
- Selecting no report at all is rejected with "At least one report must be
  selected." (BR-011).
- A schedule without a date is rejected with "Invalid Run at Date entered."; a
  past run date with "Run at Date cannot be before Current Date."; a schedule
  date without a time with "Run at Time can only be 0 if the Run at Date is
  blank."; an invalid or (for today) past run time with "Invalid Run at Time
  entered." (BR-012, BR-013).

## Epic 2: Produce the listings

### US-003 | Submit the listings as an immediate or scheduled batch job

As a finance user,
I want Accept to stage my selection, submit the batch job on the configured job
queue -- now, or at my scheduled date and time -- and show me a status message,
So that the listings are produced without keeping me at the screen.

Acceptance Criteria:
- The selection is written to temporary work-file members (school and exam); on
  Cmd01 both are deleted and nothing is submitted (BR-002, BR-014).
- On Cmd07 the CLP obtains the job queue from option 8228 via MENU16, submits
  SXM684JQ with the report flags, dates, exam period and member name, schedules
  it when a run date/time was given, and displays the MSGJOBQ status message
  (BR-015).
- If "all authorised schools" was chosen, the batch job expands it to my
  authorised schools only (SGM527 per school); if "all exams" was chosen, it
  expands to every exam in the exam master (BR-016).
- The temporary members are deleted after the batch run and all overrides
  released (BR-025).

### US-004 | Receive the summary listing with per-school subtotals

As a finance user,
I want the summary listing to show, per school, each exam grade's collected item,
GST and total amounts with school sub-totals and a grand total,
So that I can review exam fee collection at a glance.

Acceptance Criteria:
- Only receipts of the selected schools appear; refund receipts are excluded
  (their amounts are deducted at line level) (BR-017, BR-018).
- Only exam-type detail lines whose grade exists in the grade master and whose
  exam is in the exam selection are aggregated (BR-019).
- Each aggregate line shows the exam grade code, exam-grade number, grade
  description, the account reference (zero when the exam is found in the exam
  master, blank otherwise), the item amount, GST amount and total amount
  (BR-021).
- A "School Sub-Total" line closes each school block and a "Grand Total" line
  closes the report (BR-021).
- The header shows the program, centre title, date, user, title "School
  Examination Receipt Summary-Listing", time, page and the current school; the
  header repeats at the start of each school block (BR-024).

### US-005 | Receive the detail listing with payer and receipt information

As a finance user,
I want the detail listing to show every qualifying receipt line with its payer,
receipt number and date, and its item, GST, total and refund amounts,
So that I can trace exam fee payments down to individual receipts.

Acceptance Criteria:
- Each line shows the sequence number, exam-grade number, exam grade code, grade
  description, payer number, payer type (student or account holder) and payer
  name, receipt number, receipt date, receipt year-month, and the extended item,
  GST, total and refund amounts (BR-022).
- The payer is the student (from the student master) when the receipt carries a
  student type, otherwise the account holder (from the payment master)
  (BR-022).
- The receipt date is the receipt-log header date when a log number exists,
  otherwise the first day of the receipt year-month (BR-023).
- A "School Sub-Total" line closes each school block and a "Grand Total" line
  closes the report (BR-022).
- The listing prints to the 180-column detail printer (BR-024).

## Known Gaps and Business Risks

- The CLP has no SGM580/GETUSR authority check; whether the menu enforces access
  is "Unable to determine from source code." School scope is still limited by the
  user's authorised-school list.
- SXM566 (multi-exam-code selection) and MENU16 are not staged; their behaviour
  is "Unable to determine from source code."
- The exam period, though mandatory on the screen, does not filter the detail
  lines since 24/06/2016 (the exam selection does); whether that is intended:
  "Unable to determine from source code."
- Lines from receipts that do not meet the status rule print a zero receipt
  year-month (receipt date 01/00/0000).
- The SBMJOB command does not name the job while MSGJOBQ references 'SXM684JQ';
  the runtime result: "Unable to determine from source code."
- File layouts for all database files are not staged; behaviour statements rest
  on RPG usage only.

## Considerations for Modernisation

- Add the standard authority check to the CLP and name the batch job explicitly.
- Reconcile the exam period rule with the actual line filtering.
- Repeat the page header on a line-count basis for long school blocks.
- Clean up the dead error table rows and the disabled header date lines.

---

*End of SXM683 User Stories -- Business View v2.0, module S515.*

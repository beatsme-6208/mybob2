# Examination Fee Table Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Examination Fee Table Listing** module (S514, panel SXM568,
CLP wrapper SXM568CL, batch report program SXM512, job-queue CLP SXM512JQ). Roles
are expressed in plain business terms. Each acceptance criterion is testable and
traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S514 -- Examination Fee Table Listing |
| Primary Program | SXM568 (panel) |
| Controller | SXM568CL (no SGM580 check; work-file setup, CALL SXM568, then SBMJOB SXM512JQ on the MENU16-selected job queue, MSGJOBQ status) |
| Menu | Examination Fee Table Listing (screen title "Print Examination Fee Listing") |
| Access Level | No program-level check in the CLP (menu-controlled only) |
| Source Files | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\ (SXM568.RPG, SXM568CL.CLP, SXM568FM.DSPF, SXM512.RPG, SXM512JQ.CLP, SXM512RP.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the listing scope | US-001, US-002 |
| Epic 2: Produce the listing | US-003, US-004, US-005 |

## How to Access This Module

Menu: Examination Fee Table Listing. Screen SXM568 (SCRN1) shows the exam code
field (with the resolved exam name or the "(Blank = all)" / "Multi-selected"
label), the status field with its description, the creation date field "( Blank
For All )", and the command footer (Cmd01 Return, Cmd02 Multi Exam Code, Cmd07
Accept Selections) with a red error line.

## Epic 1: Choose the listing scope

### US-001 | Select exam code (single or multi), fee status and creation date

As a fee-administration user,
I want to select one exam, multiple exams, or all exams, together with a fee status
and an exam fee creation date,
So that I can list exactly the fee records I need.

Acceptance Criteria:
- The exam code field is blankable; a blank code in single mode means all exams
  (BR-003, BR-008).
- Cmd02 opens the multi-exam selection; when multiple exams are selected the code
  field is write-protected and the label reads "Multi-selected" (BR-004).
- The status field accepts a single character; "?" resolves the system default
  from the fee status table (BR-006).
- The creation date defaults to today and may be blanked to mean "all" (BR-003,
  BR-007).

### US-002 | Have the selections validated

As a fee-administration user,
I want invalid selections to be rejected with a clear message,
So that the report I submit is meaningful.

Acceptance Criteria:
- A non-blank exam code not in the exam master is rejected with "Examination code
  does not exist, please check." (BR-005).
- A status not in the fee status table is rejected with "Record status is not
  valid." (BR-006).
- A creation date that is not a valid DDMMYYYY date is rejected with "Exam fee
  creation date must be in DDMMYYYY format."; one outside the accepted year range
  shows the validator's text; one later than today is rejected with "Exam fee
  creation date must be <= system date." (BR-007).

## Epic 2: Produce the listing

### US-003 | Submit the fee table listing as a batch print job

As a fee-administration user,
I want Accept to stage my selection, submit the report as a batch job on the
configured job queue, and show me a status message,
So that the listing is produced without keeping me at the screen.

Acceptance Criteria:
- The selection is written to a temporary work-file member; on Cmd01 the member is
  deleted and nothing is submitted (BR-002, BR-008).
- On Cmd07 the CLP obtains the job queue from option 8228 via MENU16, submits
  SXM512JQ with the status, creation date and member, and displays the MSGJOBQ
  status message (BR-009).
- The temporary member is deleted after the batch run and all overrides released
  (BR-002).

### US-004 | Receive the fee listing with amounts, GST and dates

As a fee-administration user,
I want the report to list, per exam and per grade, each fee record with its
amounts, GST treatment, period and dates,
So that I can verify the current fee table.

Acceptance Criteria:
- Only the selected exams appear, each introduced by an "Exam :" break line (BR-010,
  BR-016).
- A fee record appears only when its creation date matches the selected date (when
  one was given) and when the status filter is satisfied: 'A' keeps records not yet
  ended, 'I' keeps records already ended (BR-011, BR-012).
- Each line shows grade code, grade description, exam fee, facility fee, misc fee,
  GST flag, total amount, GST rate, exam period, start date, end date, updated
  date and record status (BR-013, BR-018).
- The total includes the (no longer displayed) examiner fee (BR-013).
- The header shows the program, centre title, date, user, title, time, fee status,
  page, and the creation date only when one was selected (BR-017); the report ends
  with "**** END OF REPORT ****" (BR-016).

### US-005 | Get GST applied correctly per fee record flag

As a fee-administration user,
I want the GST amount and rate on each line to follow the record's GST flag and the
effective GST rate,
So that the printed totals match the billing rules.

Acceptance Criteria:
- Flag 'N' or blank: the GST amount (total x rate / 100, rounded) is added to the
  total (BR-014).
- Flag 'Y': the total is printed as stored (GST inclusive) (BR-014).
- Flag 'A': the total is printed as stored and the rate shows zero (no GST, e.g.
  ABRSM collected for SSO) (BR-014).
- The rate is looked up by GETGST with the GST code (options 7503), using the
  system GST date for still-active records and the record's end date for ended
  records (BR-015).

## Known Gaps and Business Risks

- The CLP has no SGM580/GETUSR authority check; whether the menu enforces access
  is "Unable to determine from source code."
- SXM566 (multi-exam selection) and MENU16 are not staged; their behaviour is
  "Unable to determine from source code."
- The full list of valid fee status values (SZSTSF table) is not staged.
- File layouts for SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT are not
  staged; behaviour statements rest on RPG usage only.
- The examiner fee is added to the total but not shown on the report.

## Considerations for Modernisation

- Add the standard authority check to the CLP.
- Display the examiner fee separately or annotate the total.
- Repeat the report header on each page and clean up dead code (error 3, WRKDLB
  override).

---

*End of SXM568 User Stories -- Business View v2.0, module S514.*

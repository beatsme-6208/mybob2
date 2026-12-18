# Examiner Paymt Summary By Exm Ctr
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document contains the user stories for the Examiner Payment Summary By Exam Centre
module (S486, SXM690CL / SXM690). Roles are expressed in plain business terms. Each
acceptance criterion is traceable to the staged source code.

---

## Metadata

| Property | Value |
|---|---|
| Module | Examiner Paymt Summary By Exm Ctr (S486) |
| Primary Program | SXM690 |
| Controller | SXM690CL |
| Menu | Examination area, Music School Administration menu (option number not confirmed from source code) |
| Access Level | School User, minimum level 1 (SGM580, program name 'SXM690') |
| Source Files | SXM690.RPG, SXM690CL.CLP, SXM690FM.DSPF, SXM691.RPG, SXM691JQ.CLP, SXM691RP.PRTF (01_SOURCE_FILE\SXM690_Examiner_Payment_Summary_By_Exam_Ctr\) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Control | US-001 |
| Epic 2: Print Request | US-002, US-003 |
| Epic 3: Batch Execution and Confirmation | US-004 |

---

## How to Access This Module

Log in with a valid user profile, open the Examination area of the Music School
Administration menu, and select the Examiner Paymt Summary By Exm Ctr option. SXM690CL
checks School User authority (SGM580, minimum level 1) and then opens the print-request
screen SXM690FM SCRN1.

---

## Epic 1: Access and Control

### US-001 | Secure access to the Examiner Payment Summary print request

**As a** school administration user
**I want to** open the Examiner Payment Summary By Exm Ctr module only if I am a
registered School User with sufficient access level
**So that** examiner payment data can only be requested by authorised staff.

**Acceptance Criteria:**

- [ ] SXM690CL retrieves the signed-on user profile and calls SGM580 with type 'SCH',
      minimum level 1, and program name 'SXM690'.
- [ ] If SGM580 returns a cancel code other than 'OK', the module ends silently and no
      screen is shown.
- [ ] If authorised, SXM690 is called and screen SCRN1 opens with the title
      "Examiner Payment Summary By Exam Centre".

Source: SXM690CL.CLP lines 10, 34-37; SXM690FM.DSPF lines 12, 18-19.

---

## Epic 2: Print Request

### US-002 | Request an examiner payment summary for one exam period and school scope

**As a** school administration user
**I want to** request the examiner payment summary for a specific exam period, limited to
YMS schools, satellite schools, or both
**So that** I can obtain payment totals scoped to the schools I am responsible for.

**Acceptance Criteria:**

- [ ] The screen requires Exam Period in yyyymm format; a blank entry is rejected with
      "Exam Year/Month must not be blank."
- [ ] An invalid period is rejected with "Year/Month must be in YYYYMM format." or the
      year-range message from the date validation utility.
- [ ] 'Print For' must be 1 (Only YMS Schools), 2 (Only Satellite Schools), or 3 (Both);
      blank or other values are rejected with the corresponding message.
- [ ] On Cmd07 (Accept Print) the controller submits batch job SXM691JQ; the batch job
      selects exam payment records for the entered period only, with facility id = 000 for
      option 1, facility id >= 100 for option 2, no facility filter for option 3.
- [ ] Cmd01 (Return) exits without submitting any job.

Source: SXM690.RPG lines 82-156; SXM690CL.CLP lines 43-74; SXM691JQ.CLP lines 12-38.

### US-003 | Schedule the print run for a future date and time

**As a** school administration user
**I want to** optionally schedule the print run at a specific date and time
**So that** the report is produced at a convenient moment (for example overnight).

**Acceptance Criteria:**

- [ ] Leaving both Run at Date and Run at Time blank submits the job immediately.
- [ ] A Run at Time without a Run at Date is rejected ("Invalid Run at Date entered.").
- [ ] A Run at Date before the current date is rejected ("Run at Date cannot be before
      Current Date."); a non-existent date is rejected with the same invalid-date message.
- [ ] A Run at Time of 0 with a date given is rejected ("Run at Time can only be 0 if the
      Run at Date is blank."); a time outside 00:00:00-23:59:59 is rejected ("Invalid Run
      at Time entered."); if the date is today the time must be later than the current
      system time.
- [ ] When both are filled, the SBMJOB carries SCDDATE/SCDTIME so the job is scheduled.

Source: SXM690.RPG lines 158-264; SXM690CL.CLP lines 66-73.

---

## Epic 3: Batch Execution and Confirmation

### US-004 | Receive confirmation that the batch print job was submitted

**As a** school administration user
**I want to** be told that my print request was accepted into the job queue
**So that** I know the summary report will be produced.

**Acceptance Criteria:**

- [ ] After submission, the controller calls MSGJOBQ with 'SXM691JQ' to confirm the job.
- [ ] The batch job reads the filtered exam payment records and prints the summary:
      detail lines per (exam centre, exam) with candidate count and paid amount, a
      sub-total per centre, and a grand total, on the 132-column SXM691RP printer file.
- [ ] Amounts are added to the paid total only for records whose payment-added flag is
      'Y'; candidate counts are always added.

Source: SXM690CL.CLP line 74; SXM691.RPG lines 47-103; SXM691RP.PRTF records HDR10,
HDR12, DET11, SUB10, SUM10.

---

## Known Gaps and Business Risks

- SXMEPR, SGMEXML1, TBLSTR, SFCSTR file definitions are not staged; full layouts and the
  exact meaning of the payment flag/amount fields cannot be confirmed.
- SGM525 (date format validator) is not staged; its acceptance rules are not provable.
- The menu option number is not confirmed from source code.

## Considerations for Modernisation

- Provide an on-screen preview so users do not depend on the print queue.
- Add batch-failure notification back to the requester.
- Replace OPNQRYF filtering and shared date utilities with platform-native equivalents.

---

*End of SXM690 User Stories (Business View v2.0)*
*Traced to local staged source: SXM690.RPG, SXM690CL.CLP, SXM690FM.DSPF, SXM691.RPG, SXM691JQ.CLP, SXM691RP.PRTF*
*Document standard: Business View v2 | December 2026*
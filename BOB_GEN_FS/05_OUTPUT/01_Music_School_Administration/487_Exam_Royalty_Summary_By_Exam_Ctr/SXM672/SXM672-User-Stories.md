# Exam Royalty Summary By Exam Ctr
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document contains the user stories for the Exam Royalty Summary By Exam Centre module
(S487, SXM672CL / SXM672). Roles are expressed in plain business terms. Each acceptance
criterion is traceable to the staged source code.

---

## Metadata

| Property | Value |
|---|---|
| Module | Exam Royalty Summary By Exam Ctr (S487) |
| Primary Program | SXM672 |
| Controller | SXM672CL |
| Menu | Examination area, Music School Administration menu (option number not confirmed from source code) |
| Access Level | School User, minimum level 1 (SGM580, program name 'SXM672') |
| Source Files | SXM672.RPG, SXM672CL.CLP, SXM672FM.DSPF, SXM673.RPG, SXM673JQ.CLP, SXM673RP.PRTF (01_SOURCE_FILE\SXM672_Exam_Royalty_Summary_By_Exam_Ctr\) |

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
Administration menu, and select the Exam Royalty Summary By Exam Ctr option. SXM672CL
checks School User authority (SGM580, minimum level 1) and then opens the print-request
screen SXM672FM SCRN1 (title "Exam Royalty Payable Summary By Exam Ctr").

---

## Epic 1: Access and Control

### US-001 | Secure access to the Exam Royalty Summary print request

**As a** school administration user
**I want to** open the Exam Royalty Summary By Exam Ctr module only if I am a registered
School User with sufficient access level
**So that** royalty data can only be requested by authorised staff.

**Acceptance Criteria:**

- [ ] SXM672CL retrieves the signed-on user profile and calls SGM580 with type 'SCH',
      minimum level 1, and program name 'SXM672'.
- [ ] If SGM580 returns a cancel code other than 'OK', the module ends silently and no
      screen is shown.
- [ ] If authorised, SXM672 is called and screen SCRN1 opens.

Source: SXM672CL.CLP (SGM580 gate pattern, &PRGNM VALUE('SXM672'), &MINLVL VALUE(1)).

---

## Epic 2: Print Request

### US-002 | Request a royalty summary for one exam period and school scope

**As a** school administration user
**I want to** request the royalty payable summary for a specific exam period, limited to
YMS schools, satellite schools, or both
**So that** I can obtain royalty totals scoped to the schools I am responsible for.

**Acceptance Criteria:**

- [ ] The screen requires Exam Period in yyyymm format; a blank entry is rejected with
      "Exam Year/Month must not be blank."
- [ ] An invalid period is rejected with "Year/Month must be in YYYYMM format." or the
      year-range message from the date validation utility.
- [ ] 'Print For' must be 1 (Only YMS Schools), 2 (Only Satellite Schools), or 3 (Both);
      blank or other values are rejected with the corresponding message.
- [ ] On Cmd07 (Accept Print) the controller submits batch job SXM673JQ; the batch job
      selects exam payment records for the entered period with facility id = 000 for
      option 1, facility id >= 100 for option 2, no facility filter for option 3 -- and in
      every case only records with a non-zero royalty candidate count.
- [ ] Cmd01 (Return) exits without submitting any job.

Source: SXM672.RPG lines 84-157; SXM672CL.CLP (submission block); SXM673JQ.CLP lines
12-38 (selection strings include "(SXPYSC *NE 0)").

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

Source: SXM672.RPG lines 158-265; SXM672CL.CLP (SBMJOB with SCDDATE/SCDTIME branch).

---

## Epic 3: Batch Execution and Confirmation

### US-004 | Receive a royalty summary report with level-band totals

**As a** finance/royalty user
**I want to** receive a printed royalty summary showing counts and amounts per exam level
band, per exam centre and exam, with sub-totals and a grand total
**So that** I can process royalties payable to examiners.

**Acceptance Criteria:**

- [ ] After submission, the controller calls MSGJOBQ with 'SXM673JQ' to confirm the job.
- [ ] The batch program reads the filtered records and prints one detail line per
      (exam centre, exam): centre short name and description, exam code, then three
      Count/Royalty/currency groups -- band A (exam level 11-13), band B (exam level
      6-10), and the total band (all records with a non-zero royalty amount, highlighted).
- [ ] A 'Sub-Total' line prints per exam centre and a 'Grand Total' line at the end.
- [ ] Centre names resolve from the YMS School Master (facility 0) or the Satellite School
      Master (facility >= 100); a chain miss leaves the names blank without aborting.
- [ ] The business meaning of the two level bands is Unable to determine from source code.

Source: SXM673.RPG lines 50-111, 179-253; SXM673RP.PRTF records HDR10, HDR12, DET11,
SUB10, SUM10.

---

## Known Gaps and Business Risks

- SXMEPR, TBLSTR, SFCSTR file definitions are not staged; full layouts and the currency
  code domain cannot be confirmed.
- The exam level band meanings (11-13, 6-10) are not documented in the staged source.
- SGM525 (date format validator) is not staged.
- The menu option number is not confirmed from source code.
- SXM673.RPG carries a stale header ("Program Name : SXM656") -- a copy/paste remnant.

## Considerations for Modernisation

- Provide an on-screen preview so users do not depend on the print queue.
- Add batch-failure notification back to the requester.
- Document the level bands and currency domain before migration.

---

*End of SXM672 User Stories (Business View v2.0)*
*Traced to local staged source: SXM672.RPG, SXM672CL.CLP, SXM672FM.DSPF, SXM673.RPG, SXM673JQ.CLP, SXM673RP.PRTF*
*Document standard: Business View v2 | December 2026*
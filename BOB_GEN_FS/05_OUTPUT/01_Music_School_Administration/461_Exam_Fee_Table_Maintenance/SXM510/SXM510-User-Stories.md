# Exam Fee Table Maintenance -- User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S461 -- Exam Fee Table Maintenance
> **Program:** SXM510 (main), SXM510CL (controller), SXM510FM (display file)
> **Document Standard:** Business View v2

---

## Epic

As a **school examination administrator**, I want to maintain the examination fee table --
one fee record per exam grade per fee start date, with GST treatment and an optional exam
period -- so that exam fee collection, GST reporting, and fee listing printouts always work
from current, clash-free fee data.

---

## US-001 | Reach the Exam Fee Table Through the Menu

**As a** School administration user,
**I want to** open the Exam Fee Table Maintenance from the menu,
**so that** I can search and maintain examination fee records.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM510CL checks my authority via SGM580
  (group 'SCH', PRGNM 'SXM510', MINLVL 1) and aborts unless the cancel code is 'OK'
  (BR-001).
- Given the module opens, then the search screen shows a blank exam grade code, blank
  grade description, zero fee start date, and the current system date/time (BR-002).
- Given startup, then the current GST rate has been retrieved (OPTIONS + INVDAT + GETGST)
  and the system date/month are available for validation (BR-002).

**Business Rules Covered:** BR-001, BR-002

---

## US-002 | Search for a Fee Record by Exam Grade

**As a** Exam administration user,
**I want to** search for a fee record by exam grade code,
**so that** I can view or change the fee for that grade.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I key an exam grade code and press Cmd04, then the grade description and grade
  number are resolved from the Exam Grade Master and shown; the search screen stays open
  (BR-004).
- Given I press Cmd03, then the fee search popup (SXM516) lets me pick a grade and fee
  start date; when a record is chosen, the maintenance screen opens with that record loaded
  in view mode (BR-003).
- Given the fee search returns nothing (grade number 0), then the search screen is cleared
  and redisplays (BR-003).
- Given I press Cmd07 on the search screen, then the grade code is validated (non-blank,
  must exist), the exam's period-required flag drives the mandatory exam period, a
  GST-exempt exam forces GST treatment 'A' with rate 0, the start date is validated, and
  the record is loaded onto the maintenance screen (BR-007).

**Business Rules Covered:** BR-003, BR-004, BR-007

---

## US-003 | Add a New Fee Record for an Exam Grade

**As a** Exam administration user,
**I want to** add a fee record (exam fee, facility fee, miscellaneous fee, GST treatment,
optional exam period) for an exam grade,
**so that** the new fee becomes effective from its start date.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd09 on the search screen, then the maintenance screen opens blank in add
  mode with the GST rate defaulted from the current rate (BR-006).
- Given I press Cmd07, then: the grade is re-validated; the fee start date must be entered
  and a valid date (messages 02/04); the exam period is mandatory when the exam requires a
  period (message 18), must be YYYYMM (message 19), within the valid year range (DAT506),
  >= the system month (message 20), and >= the fee start month (message 23); the GST flag
  must be Y/N/A (message 14); the exam fee amount must not be zero (message 08); facility
  and miscellaneous amounts must not exceed the exam fee (messages 09/10) (BR-011 to
  BR-015).
- Given the amounts, then Fee Excl. GST, GST Amount, and Total Exam Amount are computed and
  displayed per the GST treatment: 'N' adds GST on top, 'Y' extracts the base from a
  GST-inclusive total, 'A' applies no GST (BR-016).
- Given an existing record with the same grade + start date, then the add is rejected
  (message 07); given any period overlap with another record of the same grade, then the
  add is rejected (message 21) (BR-018, BR-019).
- Given all checks pass, then a new record is written with status 'A', the exam period only
  when the exam requires it, created audit = screen date / system time / my user number,
  and the screen clears back to the search screen (BR-021).

**Business Rules Covered:** BR-006, BR-011, BR-012, BR-013, BR-014, BR-015, BR-016,
BR-018, BR-019, BR-021

---

## US-004 | Update or Copy a Fee Record

**As a** Exam administration user,
**I want to** change an existing fee record or copy it into a new one,
**so that** fee changes and new effective periods can be set up without re-keying the whole
record.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a loaded record, then the fee start/end dates, amounts, GST flag, and (when the
  exam requires a period) the exam period can be edited; Cmd02 re-searches the grade; Cmd01
  returns to the search screen (BR-008).
- Given I press Cmd05 (Copy), then the record buffer is cleared into add mode: dates,
  period, and audit trail are zeroed while the grade identity remains; the GST rate
  defaults from the current rate (BR-009).
- Given I press Cmd07 on an existing record, then the same validations as add apply, plus
  the end-date rules (valid date, current-or-future, not before the start date) and the
  clash check that skips the record itself (BR-017, BR-019).
- Given the checks pass on an existing record, then the record is updated in place:
  examiner amount is forced to 0, updated audit = screen date / system time / my user
  number (BR-020).

**Business Rules Covered:** BR-008, BR-009, BR-011 to BR-020

---

## US-005 | Delete a Future-Effective Fee Record

**As a** Exam administration user,
**I want to** delete a fee record that has not taken effect yet,
**so that** mistakes made during setup can be removed.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given a loaded record whose fee start date is after the system date, then the delete
  command (Cmd24) is offered and, on use, the record is deleted by grade + start date and
  the program returns to the search screen (BR-010).
- Given a record already effective (start date <= system date), then the delete command is
  not offered (indicator gate off) -- past or current fees cannot be deleted here.

**Business Rules Covered:** BR-010

---

## US-006 | Print the Fee Table Listing

**As a** Exam administration user,
**I want to** print the examination fee table listing from this module,
**so that** I have a paper record of current fee data.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd05 on the search screen, then SXM568CL is called to produce the
  Examination Fee Table Listing and control returns to the search screen (BR-005).

**Business Rules Covered:** BR-005

---

## US-007 | Review the Audit Trail and Page Records

**As a** Exam administration user,
**I want to** see who created/updated a fee record and when, and page through the grade's
records,
**so that** I can verify the record's history and find neighbouring fee periods.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given a loaded record, then the created and updated by/date/time are displayed; user
  numbers are resolved to names via the School User Master (blank when the user is
  missing) (BR-023).
- Given the Roll Up / Roll Down keys, then the program repositions on the fee file
  (first record at/after, or previous record) and loads it onto the screen (BR-025).
- Given the header/footer, then the system name and footer come from System Control (MENUCTL)
  and the screen date from DATE10 (BR-024).

**Business Rules Covered:** BR-023, BR-024, BR-025

---

## Traceability Summary

| Story | Rules |
|---|---|
| US-001 | BR-001, BR-002 |
| US-002 | BR-003, BR-004, BR-007 |
| US-003 | BR-006, BR-011 to BR-016, BR-018, BR-019, BR-021 |
| US-004 | BR-008, BR-009, BR-011 to BR-020 |
| US-005 | BR-010 |
| US-006 | BR-005 |
| US-007 | BR-023, BR-024, BR-025 |

---

*End of SXM510 User Stories -- Business View v2.0*
*All acceptance criteria traced to staged source: SXM510CL.CLP, SXM510.RPG, SXM510FM.DSPF*
*Document standard: Business View v2 | December 2026*
# Exam Payment Set Maintenance -- User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S462 -- Exam Payment Set Maintenance
> **Program:** SXM687 (main), SXM687CL (controller), SXM687FM (display file)
> **Document Standard:** Business View v2

---

## Epic

As a **school examination administrator**, I want to maintain the exam payment sets --
the payment terms (applicant type, payment option, status) attached to each exam grade
within a bundle of grades -- so that candidate payment processing always works from current,
audited payment-set data.

---

## US-001 | Reach the Exam Payment Set Through the Menu

**As a** School administration user,
**I want to** open the Exam Payment Set Maintenance from the menu,
**so that** I can search and maintain payment sets.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM687CL checks my authority via SGM580
  (group 'SCH', PRGNM 'SXM687', MINLVL 1) and aborts unless the cancel code is 'OK'
  (BR-001).
- Given the module opens, then both grade code fields are blank and the screen shows the
  current system date/time (BR-002).
- Given the audit identity, then the user number is taken from the Menu User Profile Master
  (MENUPRF) by job user ID and stamped on every written record (BR-002).

**Business Rules Covered:** BR-001, BR-002

---

## US-002 | Search for a Payment Set by Grade Pair

**As a** Exam administration user,
**I want to** search for a payment set by exam grade code and bundle exam grade code,
**so that** I can view or change its payment terms.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd02, then the exam grade search (SXM508) fills the grade code; the
  description and grade number resolve from the grade master (BR-003).
- Given I press Cmd03, then the same search fills the bundle grade code and its
  description/number (BR-003).
- Given I press Cmd04, then the payment set search (SXM686, flag 'M') lets me pick an
  existing set; when found, the maintenance screen opens in view mode with translated
  descriptions and the audit trail (BR-004, BR-009).
- Given I press Cmd07 with valid grades, then both grades are validated (messages 01-04);
  an existing set at the key raises message 13 (wording transposed -- flagged); no existing
  set falls to the warning popup path (BR-005).
- Given the Roll Up / Roll Down keys, then the program pages through payment set records,
  resolving both grade names for the record landed on (BR-008).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-008, BR-009

---

## US-003 | Add a New Payment Set

**As a** Exam administration user,
**I want to** create a payment set for an exam grade + bundle grade pair,
**so that** the pair has defined payment terms.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd09, then the screen clears into add mode (indicator 51) (BR-007).
- Given I enter both grades and press Cmd07, then each grade must be non-blank and valid
  (messages 01-04); a duplicate set raises message 12 (BR-011, BR-012).
- Given the value fields, then applicant type, payment option, and status must each be
  entered and must translate through their tables (messages 05-10); the '?' key beside each
  field offers the table's first value as a suggestion (BR-013).
- Given all checks pass, then the record is written with fixed transaction code 32, full
  created/updated audit (system date, time, my user number), and a '*ADD' change-log entry;
  the screen stays open for the next add (BR-014, BR-016).

**Business Rules Covered:** BR-007, BR-011, BR-012, BR-013, BR-014, BR-016, BR-017

---

## US-004 | Change the Payment Terms of an Existing Set

**As a** Exam administration user,
**I want to** change the applicant type, payment option, or status of an existing payment
set,
**so that** payment terms can be corrected or updated.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a record opened in view mode, then the grade/bundle fields are protected and only
  the three value fields can be edited (BR-010).
- Given I press Cmd07, then the three fields are re-validated (messages 05-10); the record
  is re-chained and updated with only the three value fields plus the updated audit stamp;
  a '*CHG' change-log entry records the before and after images (BR-013, BR-015, BR-016).
- Given Cmd01, then the file is unlocked and the search screen redisplays without changes
  (BR-010).

**Business Rules Covered:** BR-010, BR-013, BR-015, BR-016

---

## US-005 | Print the Payment Set Listing

**As a** Exam administration user,
**I want to** print the exam payment set from this module,
**so that** I have a paper record of current payment terms.

**Priority:** P1 -- Should Have | **Confidence:** Medium (print program not staged)

**Acceptance Criteria**

- Given I press Cmd05, then SXM688CL is called and control returns to the search screen
  (BR-006).
- Given the print program is not staged, then the report layout: Unable to determine from
  source code.

**Business Rules Covered:** BR-006

---

## US-006 | Exit the Module

**As a** Exam administration user,
**I want to** close the module at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 on the search screen, then the program ends (BR-005 context).
- Given I press Cmd01 on the maintenance screen, then the record file is unlocked and the
  search screen redisplays (BR-010).

**Business Rules Covered:** BR-010

---

## Traceability Summary

| Story | Rules |
|---|---|
| US-001 | BR-001, BR-002 |
| US-002 | BR-003, BR-004, BR-005, BR-008, BR-009 |
| US-003 | BR-007, BR-011, BR-012, BR-013, BR-014, BR-016, BR-017 |
| US-004 | BR-010, BR-013, BR-015, BR-016 |
| US-005 | BR-006 |
| US-006 | BR-005, BR-010 |

---

*End of SXM687 User Stories -- Business View v2.0*
*All acceptance criteria traced to staged source: SXM687CL.CLP, SXM687.RPG, SXM687FM.DSPF*
*Document standard: Business View v2 | December 2026*
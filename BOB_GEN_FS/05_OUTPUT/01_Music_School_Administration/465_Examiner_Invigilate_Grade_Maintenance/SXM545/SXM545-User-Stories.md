# Examiner Invigilate Grade Maintenance -- User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S465 -- Examiner Invigilate Grade Maintenance
> **Program:** SXM545 (main), SXM545CL / SXM545C2 (controllers), SXM545FM (display file)
> **Document Standard:** Business View v2

---

## Epic

As a **school examination administrator**, I want to maintain the invigilate grades each
examiner is allowed to invigilate -- one record per examiner id + grade code + effective
date, with an optional end date -- so that exam scheduling can only assign examiners to
grades they hold, for the periods they hold them.

---

## US-001 | Reach the Module From the Menu or From Examiner Maintenance

**As a** School administration user,
**I want to** open the module from the menu (blank start), from Examiner Master
Maintenance Cmd04 (for a chosen examiner), or land here automatically after adding an
examiner,
**so that** I can maintain grades in whichever context I am working.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I launch from the menu, then SXM545CL creates a per-user work member on WRKDPT
  (MBRGET/ADDMBR/OVRDBF), calls SXM545 with examiner 0 / grade 0 (blank start), and wipes
  the member on exit; no SGM580 check exists in the CLP (BR-001).
- Given I arrive from Examiner Master Cmd04, then SXM545C2 passes the examiner id and
  grade number 999999, the examiner is loaded and the search screen opens with that id
  (BR-002).
- Given I arrive right after an examiner add, then SXM540 calls SXM545 directly with the
  new id and grade 0; add mode is set and the module opens ready to add grades (BR-002).
- Given the module opens, then the audit user number is resolved from MENUPRF and the
  screen date from DAT508 (BR-003).

**Business Rules Covered:** BR-001, BR-002, BR-003

---

## US-002 | Search and Page Through Invigilate Grade Records

**As a** Exam administration user,
**I want to** search for a record by examiner / grade / effective date, via the invigilate
rec search or the exam grade search, or page through the file with the roll keys,
**so that** I can find any examiner-grade-period record.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd02, then SXM546 returns examiner id / grade number / start date; the
  grade master supplies the description, and a missing SXMIVG record routes to the DEV500
  warning (message 05 artifact) (BR-005, BR-012).
- Given I press Cmd04, then SXM508 returns a grade code; chaining the grade-master logical
  loads description, grade number, and master number (BR-007, BR-022).
- Given I press Cmd03, then the examiner search (SXM543CL / SXM543 -- not staged) returns
  an id and the teacher name resolves (BR-006, BR-021).
- Given I use Roll Up / Roll Down, then the program pages through SXMIVG (wrapping at the
  ends), resolving examiner name, grade description, and effective date for the landed
  record (BR-010).
- Given I press Enter, then the id (01/02), grade (03/04), and effective date (06/07) are
  validated and the exact record must exist (message 09) before Cmd07 proceeds (BR-011).

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-010, BR-011, BR-021, BR-022

---

## US-003 | Add a Single Invigilate Grade Record

**As a** Exam administration user,
**I want to** add one grade record for an examiner with an effective date and optional end
date,
**so that** the examiner becomes eligible to invigilate that grade from that date.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd09, then add mode is set and the detail fields cleared (BR-009).
- Given my entry, then the examiner id must exist (01/02), the grade code must exist in
  the grade master (03/04), the effective date must be non-zero, valid DDMMYYYY (07), and
  in range (06/DAT506); a non-zero end date must be valid (08) and not earlier than the
  effective date (10) (BR-017).
- Given a matching record already exists, then message 11 blocks the add; given any
  existing record for the same examiner+grade overlaps my date window (an open end date
  counting as 99999999), then message 12 blocks the add (BR-017).
- Given all checks pass, then the record is written with full created/updated audit, the
  screen and work member are cleared, and the program STAYS on the cleared add screen for
  the next entry (BR-019). No change log is written (BR-020).

**Business Rules Covered:** BR-009, BR-017, BR-019, BR-020

---

## US-004 | Add Multiple Grade Records at Once (Multi-Invigilate Grade)

**As a** Exam administration user,
**I want to** select several grade codes at once (Cmd06) and write one record per selected
grade in a single Accept,
**so that** I can qualify an examiner for a whole grade band efficiently.

**Priority:** P1 -- Should Have | **Confidence:** Medium (SXM548 not staged)

**Acceptance Criteria**

- Given I press Cmd06 in add mode, then SXM548 stages the selected grade codes in my
  per-user WRKDPT member; on 'Y' return the grade-code field is write-protected (indicator
  28) and shows the multi-mode header text (BR-015, BR-023).
- Given multi mode, then the duplicate (11) and overlap (12) guards run per work row
  before anything is written (BR-017).
- Given the guards pass, then one SXMIVG record is written per WRKDPT row (grade number =
  the row's ASNUM), the work member is cleared, and the add screen resets (BR-019).
- How SXM548 populates the work member: Unable to determine from source code (program not
  staged; only the ASNUM field is read).

**Business Rules Covered:** BR-015, BR-017, BR-019, BR-023

---

## US-005 | Change an Existing Record's End Date

**As a** Exam administration user,
**I want to** extend or close an examiner's grade eligibility by changing the end date,
**so that** eligibility periods stay accurate.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a record opened in change mode, then the key fields are protected; the end date is
  editable only when indicator 52 is on (record end date 0 or >= system date) (BR-013,
  BR-014).
- Given I press Cmd07, then the end date is validated (08, 10) and the record is updated
  with the updated audit stamp only; the key (examiner id, grade number, effective date)
  is immutable; the search screen redisplays (BR-018).

**Business Rules Covered:** BR-013, BR-014, BR-017, BR-018, BR-020

---

## US-006 | Delete a Record Only When No Schedule Uses It

**As a** Exam administration user,
**I want to** delete a grade record (Cmd24),
**so that** obsolete eligibility is removed -- but never while an invigilate schedule still
references it.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd24 (change mode), then the program scans the schedule header logical
  (SXMSDHL1) and detail file (SXMSDD) for schedule rows whose end date falls in the
  record's window and whose examiner fields 1/2/3 include the examiner; a detail grade
  matching the record's grade blocks the delete (message 13) (BR-016).
- Given no schedule match, then the record is deleted and the search screen redisplays; no
  delete audit is written (BR-016, BR-020).
- The 09 Nov 2015 change replaced the original end-date comparison with the QXIEDT
  (open-ended = 99999999) bound -- the old condition remains commented out in source.

**Business Rules Covered:** BR-013, BR-016, BR-020

---

## US-007 | Print and Exit

**As a** Exam administration user,
**I want to** print the listing (Cmd05) and exit at any time (Cmd01),
**so that** I can keep paper records and leave cleanly.

**Priority:** P1 -- Should Have | **Confidence:** Medium (print program not staged)

**Acceptance Criteria**

- Given I press Cmd05, then SXM551CL is called; layout: Unable to determine from source
  code (BR-008).
- Given I press Cmd01 on SCRN2, then the screen is cleared, the work member wiped (CLRFLE),
  and the search screen redisplays; on SCRN1 the program ends (BR-014).
- Given I exit via the menu-launched controller, then the CLP deletes the overlay and
  zeroes the work member (ZAPMBR) (BR-001).

**Business Rules Covered:** BR-008, BR-014, BR-001

---

## Traceability Summary

| Story | Rules |
|---|---|
| US-001 | BR-001, BR-002, BR-003 |
| US-002 | BR-004, BR-005, BR-006, BR-007, BR-010, BR-011, BR-021, BR-022 |
| US-003 | BR-009, BR-017, BR-019, BR-020 |
| US-004 | BR-015, BR-017, BR-019, BR-023 |
| US-005 | BR-013, BR-014, BR-017, BR-018, BR-020 |
| US-006 | BR-013, BR-016, BR-020 |
| US-007 | BR-001, BR-008, BR-014 |

---

*End of SXM545 User Stories -- Business View v2.0*
*All acceptance criteria traced to staged source: SXM545CL.CLP, SXM545C2.CLP, SXM545.RPG, SXM545FM.DSPF*
*Document standard: Business View v2 | December 2026*
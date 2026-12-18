# Examiner Master Maintenance -- User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S464 -- Examiner Master Maintenance
> **Program:** SXM540 (main), SXM540CL (controller), SXM540FM (display file)
> **Document Standard:** Business View v2

---

## Epic

As a **school examination administrator**, I want to maintain the examiner master -- the
link between an examiner id and a teacher (YMS or non-YMS) with the teacher type, last
seminar attended date, and remark -- so that examiner invigilation always works from
current, verified examiner data.

---

## US-001 | Reach the Examiner Master Through the Menu

**As a** School administration user,
**I want to** open the Examiner Master Maintenance from the menu,
**so that** I can search and maintain examiners.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM540CL checks my authority via SGM580
  (group 'SCH', PRGNM 'SXM540', MINLVL 1) and aborts unless the cancel code is 'OK'
  (BR-001).
- Given the module opens, then the examiner id field is blank and the screen shows the
  current system date/time (BR-001, BR-002).
- Given the audit identity, then the user number is taken from the Menu User Profile Master
  (MENUPRF) by job user ID and stamped on every written record (BR-001).

**Business Rules Covered:** BR-001, BR-002

---

## US-002 | Search for an Examiner

**As a** Exam administration user,
**I want to** search for an examiner by examiner id,
**so that** I can view, change, or delete the record.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd02, then the examiner search (SXM543CL) returns an id; when the record
  exists, the maintenance screen opens in view/change mode (BR-004).
- Given I press Enter with a typed id, then the id must be non-zero (message 01) and must
  exist (message 02); the teacher name resolves from STCMST (type '1') or SXMTCH, with
  only the last 4 NRIC characters kept (BR-005).
- Given the Roll Up / Roll Down keys, then the program pages through examiner records,
  resolving the teacher name for the record landed on (BR-009).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-009, BR-010

---

## US-003 | Add a New Examiner

**As a** Exam administration user,
**I want to** create an examiner record linked to a teacher,
**so that** the teacher can invigilate exams.

**Priority:** P0 -- Must Have | **Confidence:** Medium (Cmd09 coded path flagged -- BR-008)

**Acceptance Criteria**

- Given I press Cmd09, then add mode is set (indicator 51); as coded the program jumps to
  GETREC with a zeroed id and takes the DEV500 warning branch -- intended add entry:
  Unable to determine from source code; flagged latent defect (BR-008).
- Given the maintenance screen in add mode, then the teacher number must be entered
  (message 05) and the type entered (message 03) and translate via table SXETTY (message
  04); Cmd02/Cmd03 teacher searches (STC501 / STC621) force type '1' / '0' (BR-012,
  BR-015).
- Given the teacher, then it must exist in STCMST or SXMTCH per type (message 06); a
  terminated YMS teacher (STQDAT set and past) is rejected (message 14) (BR-015).
- Given the last seminar attended date, then it must be non-zero (message 07), valid
  DDMMYYYY (message 08), in range per DAT506, and not later than the system date (message
  12) (BR-018).
- Given the examiner id, then it must be non-zero (message 01) and not already exist
  (message 11) (BR-014).
- Given all checks pass, then the record is written with full created/updated audit, SXM545
  is called with the new id and grade code 0 to initialise grade records, and the record
  is redisplayed (BR-020). New records take the default teacher type from TBLFLD (BR-011).
  No change-log entry is written (BR-021).

**Business Rules Covered:** BR-008, BR-011, BR-012, BR-014, BR-015, BR-018, BR-020, BR-021

---

## US-004 | Change an Examiner's Teacher Link

**As a** Exam administration user,
**I want to** change the teacher, teacher type, seminar date, or remark of an existing
examiner,
**so that** examiner records stay accurate.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a record opened in view/change mode, then the examiner id is protected; teacher
  number, type, seminar date, and remark are editable (BR-012).
- Given I change the teacher number or type, then the NRIC last 4 must match the loaded
  person's, else message 15 blocks the change (BR-016).
- Given I press Cmd07, then validations re-run (messages 03-08, 12, 14); the record is
  updated with the updated audit stamp only; key and created audit are immutable; the
  search screen redisplays (BR-019).
- Given two examiner records for the same teacher+type, then they are allowed -- the
  duplicate check was removed 23 Sep 2016 (message 13 unreachable) (BR-017).

**Business Rules Covered:** BR-012, BR-015, BR-016, BR-017, BR-018, BR-019, BR-021

---

## US-005 | Delete an Examiner

**As a** Exam administration user,
**I want to** delete an examiner record,
**so that** examiners who no longer invigilate are removed.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd24 (change mode only), then the program checks the Examiner Invigilate
  Grade file: if a grade record exists, deletion is blocked (message 09) (BR-013).
- Given no grade record exists, then the examiner record is deleted and the search screen
  redisplays; no delete audit is written (BR-013, BR-021).

**Business Rules Covered:** BR-012, BR-013, BR-021

---

## US-006 | Maintain the Examiner's Invigilate Grades and Print

**As a** Exam administration user,
**I want to** open the invigilate grade maintenance for an examiner and print the listing,
**so that** I can manage grades and keep paper records.

**Priority:** P1 -- Should Have | **Confidence:** Medium (print program not staged)

**Acceptance Criteria**

- Given I press Cmd04 with a valid examiner id, then SXM545C2 is called with the examiner
  id and the constant grade number 999999 (meaning: Unable to determine from source code)
  (BR-006).
- Given I press Cmd05, then SXM549CL is called and control returns to the search screen;
  the report layout: Unable to determine from source code (BR-007).

**Business Rules Covered:** BR-006, BR-007

---

## US-007 | Exit the Module

**As a** Exam administration user,
**I want to** close the module at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 on the search screen, then the program ends (BR-005 context).
- Given I press Cmd01 on the maintenance screen, then the search screen redisplays without
  changes (BR-012).

**Business Rules Covered:** BR-005, BR-012

---

## Traceability Summary

| Story | Rules |
|---|---|
| US-001 | BR-001, BR-002 |
| US-002 | BR-003, BR-004, BR-005, BR-009, BR-010 |
| US-003 | BR-008, BR-011, BR-012, BR-014, BR-015, BR-018, BR-020, BR-021 |
| US-004 | BR-012, BR-015, BR-016, BR-017, BR-018, BR-019, BR-021 |
| US-005 | BR-012, BR-013, BR-021 |
| US-006 | BR-006, BR-007 |
| US-007 | BR-005, BR-012 |

---

*End of SXM540 User Stories -- Business View v2.0*
*All acceptance criteria traced to staged source: SXM540CL.CLP, SXM540.RPG, SXM540FM.DSPF*
*Document standard: Business View v2 | December 2026*
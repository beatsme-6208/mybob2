# Exam Advice Comments Maintenance -- User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S463 -- Exam Advice Comments Maintenance
> **Program:** SXM693 (main), SXM693FM (display file) -- no CLP wrapper
> **Document Standard:** Business View v2

---

## Epic

As a **school examination administrator**, I want to maintain the exam advice comments --
the comment text and its grouping codes attached to each exam -- so that candidate exam
advice always carries current, correctly classified comment content.

---

## US-001 | Reach the Exam Comments Through the Menu

**As a** School administration user,
**I want to** open the Exam Advice Comments Maintenance from the menu,
**so that** I can search and maintain exam comments.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then the program is called directly (no CLP
  wrapper); authorisation is enforced by the calling menu and IBM i object authority
  (BR-001).
- Given the module opens, then the exam code, comment number, and group fields are blank
  and the screen shows the current system date/time (BR-001, BR-002).
- Given the audit identity, then the user number is taken from the Menu User Profile Master
  (MENUPRF) by job user ID and stamped on every written record (BR-001).

**Business Rules Covered:** BR-001, BR-002

---

## US-002 | Search for an Existing Exam Comment

**As a** Exam administration user,
**I want to** search for an exam comment by exam code and comment number,
**so that** I can view or change its description and status.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd02, then the exam code search (SXM505) fills the exam code; the exam
  name and number resolve from the exam master logical; a blank result clears silently
  (BR-002).
- Given I press Cmd03, then the exam comments search (SXM694) fills the key parts
  (exam number, comment number, both groups); a zero return cancels the search
  (BR-002).
- Given I press Cmd07 with valid keys, then the exam code is validated (messages 01/02),
  the comment number must be non-zero (message 03), and the four-part key must find an
  existing record (message 04 otherwise); the record opens in view/change mode with
  translated descriptions and the audit trail (BR-004, BR-009).
- Given the Roll Up / Roll Down keys, then the program pages through comment records,
  resolving the exam name for the record landed on (BR-007).
- Given I press Cmd04, then nothing happens -- the key is advertised in the footer but not
  programmed (BR-008, flagged defect).

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-007, BR-008, BR-009

---

## US-003 | Add a New Exam Comment

**As a** Exam administration user,
**I want to** create an exam comment for an exam code with its group codes, description,
and status,
**so that** the exam has advice content.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd09, then the screen clears into add mode (indicator 51) (BR-006).
- Given I enter the exam code and comment number and press Cmd07, then the exam code must
  be non-blank and resolve (messages 01/02), the comment number non-zero (message 03)
  (BR-011).
- Given the group fields, then group 1 and group 2 must each be entered and must translate
  through tables SXCGP1 / SXCGP2 (messages 05-08); the '?' key beside each field offers the
  table's first value as a suggestion (BR-012).
- Given a comment already exists at the four-part key, then message 12 is raised
  (BR-013).
- Given the description and status, then the description must be entered (message 13,
  upper-case enforced) and the status must be entered and translate through SZSTSF
  (messages 09/10) (BR-014).
- Given all checks pass, then the record is written with full created/updated audit
  (system date, time, my user number) and the program returns to the search screen
  (BR-015). No change-log entry is written (BR-017).

**Business Rules Covered:** BR-006, BR-011, BR-012, BR-013, BR-014, BR-015, BR-017

---

## US-004 | Change the Description or Status of an Existing Comment

**As a** Exam administration user,
**I want to** change the comment description or status of an existing comment,
**so that** advice content can be corrected or a comment deactivated/reactivated.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a record opened in view mode, then the exam code, comment number, and both group
  fields are protected and only the description and status can be edited (BR-010).
- Given I press Cmd07, then the description and status are re-validated (messages 09/10/13);
  the record is re-chained and updated with the description, status, and the updated audit
  stamp; when the status equals 'I', the validation date/time/user fields are also stamped
  (BR-014, BR-016).
- Given Cmd01, then the file is unlocked and the search screen redisplays without changes
  (BR-010).

**Business Rules Covered:** BR-010, BR-014, BR-016, BR-017

---

## US-005 | Print the Exam Comments Listing

**As a** Exam administration user,
**I want to** print the exam comments from this module,
**so that** I have a paper record of current comment content.

**Priority:** P1 -- Should Have | **Confidence:** Medium (print program not staged)

**Acceptance Criteria**

- Given I press Cmd05, then SXM688CL is called and control returns to the search screen
  (BR-005).
- Given the print program is not staged (and its banner names the payment set print),
  then the report layout: Unable to determine from source code.

**Business Rules Covered:** BR-005

---

## US-006 | Exit the Module

**As a** Exam administration user,
**I want to** close the module at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 on the search screen, then the program ends (BR-004 context).
- Given I press Cmd01 on the maintenance screen, then the record file is unlocked and the
  search screen redisplays (BR-010).

**Business Rules Covered:** BR-004, BR-010

---

## Traceability Summary

| Story | Rules |
|---|---|
| US-001 | BR-001, BR-002 |
| US-002 | BR-002, BR-003, BR-004, BR-007, BR-008, BR-009 |
| US-003 | BR-006, BR-011, BR-012, BR-013, BR-014, BR-015, BR-017 |
| US-004 | BR-010, BR-014, BR-016, BR-017 |
| US-005 | BR-005 |
| US-006 | BR-004, BR-010 |

---

*End of SXM693 User Stories -- Business View v2.0*
*All acceptance criteria traced to staged source: SXM693.RPG, SXM693FM.DSPF*
*Document standard: Business View v2 | December 2026*
# Exam Advice Comments Enquiry -- User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S445 -- Exam Advice Comments Enquiry
> **Program:** SXM694 (main), SXM694CL (controller), SXM694FM (display file)
> **Document Standard:** Business View v2

---

## Epic

As a **school examination administrator**, I want an enquiry screen for the exam advice
comments attached to an exam, so that I can review, inspect, and hand a chosen comment
(record) to the calling exam program.

---

## US-001 | Reach the Exam Advice Comments Enquiry From the Menu

**As a** School administration user,
**I want to** open the Exam Advice Comments Enquiry from the menu,
**so that** I can look up the advice comments recorded against exams.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM694CL calls SXM694 with exam number 0
  and comment number 0 -- no user check runs inside this module.
- Given the module opens, then the exam code field is blank, the exam name is blank, the
  start comment number is blank, and the status filter defaults to 'A' (Active records).
- Given business owners assess protection: access depends on the calling menu and IBM i
  object authority only (BR-001).
- Given the controller, then it passes only two of the four parameters SXM694 declares
  (group 1 / group 2 were added later and are output-only) -- flagged, menu path
  unaffected (BR-004).

**Business Rules Covered:** BR-001, BR-002, BR-004

---

## US-002 | List the Advice Comments of an Exam

**As a** Exam administration user,
**I want to** enter an exam code and a starting comment number and see that exam's
advice comments,
**so that** I can review what advice comments exist and their status.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I type an exam code and press Enter, then the exam name is displayed beside the
  field when the code exists (chained on the exam master logical), and the listing is
  loaded.
- Given the exam code is blank, then message "Exam code must be entered." is shown and
  the screen redisplays (indicator 21).
- Given the exam code does not exist, then the name stays blank and message "Exam code
  is not valid." is shown (indicator 21).
- Given the status filter, then only 'A', 'I', or blank are accepted; anything else
  raises "Status must be A, I or Blank." (indicator 22). Blank lists all records.
- Given a valid search, then each row shows the comment number, group 1, group 2, the
  description, and the status; the exam number is carried hidden on the row.
- Given the load, then the comment master is positioned at (exam number, start comment
  number) and read forward with the status filter applied; the load runs to end of file
  in one pass (no page-cap code). The subfile displays 12 of 13 rows.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010

---

## US-003 | Inspect a Comment's Full Detail

**As a** Exam administration user,
**I want to** open a full detail view of a listed comment,
**so that** I can read the complete comment text with resolved group and status
descriptions and its audit trail.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I key 'I' on a row and press Enter, then the mark is cleared and the detail
  popup (SCRN4, "SXM694-2") opens for that comment.
- Given the popup, then it shows: exam code/name, comment number, group 1 + description,
  group 2 + description, the full comment description (180 chars), status + description,
  and created and updated date/time/by.
- Given group descriptions and the status description, then they come from the
  translation program TBLF04 (tables SXCGP1, SXCGP2, SZSTSF); a missing translation
  leaves the text blank.
- Given the audit trail, then created/updated dates are converted YMD -> DMY (DAT507)
  and the user names are resolved from the School User Master (SCHUSR) by user number;
  a missing user leaves the name blank.
- Given Cmd01 in the popup, then the popup closes and the listing continues (scan moves
  to the next row; after the scan the listing redisplays).

**Business Rules Covered:** BR-012, BR-013, BR-014

---

## US-004 | Select a Comment for a Calling Program

**As a** Exam administration user working inside another exam program,
**I want to** pick a comment row from this search screen,
**so that** the calling program receives the comment's identity -- exam number, comment
number, group 1, and group 2.

**Priority:** P1 -- Should Have | **Confidence:** High (calling programs out of scope)

**Acceptance Criteria**

- Given I key 'X' on a row and press Enter (with no field changes), then the first
  marked row's exam number, comment number, group 1, and group 2 are returned through
  the four parameters and the module ends.
- Given I mark more than one row, then only the top-most 'X' row is returned (the scan
  stops at the first).
- Given no row is marked 'X', then the listing redisplays.
- Given the module was opened from the menu, then the return values are simply unused by
  the menu controller.

**Business Rules Covered:** BR-011

---

## US-005 | Re-Search and Page the Listing

**As a** Exam administration user,
**I want to** change my search fields and reload,
**so that** I can move to a different exam or a different starting comment number.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I change any field and press Enter, then the program re-resolves the exam code
  to the exam number, repositions the comment master at the new (exam number, start
  comment number), and reloads the listing.
- Given the help text "Roll Keys to Page", then note the program contains no roll-up
  handler -- paging beyond the loaded window is not implemented in code (BR-010).

**Business Rules Covered:** BR-007, BR-010

---

## US-006 | Enter Pre-Filled From a Calling Exam Program

**As a** Calling exam program developer's user,
**I want** the enquiry to open pre-filled when my program passes an exam number,
**so that** I land directly on that exam's comments.

**Priority:** P2 -- Could Have | **Confidence:** High (callers out of scope)

**Acceptance Criteria**

- Given the program is called with a non-zero exam number, then the exam master is
  chained by that number; when found, the name and code are resolved, indicator 23 is
  set (cursor aid at the comment number, added 2022-03-21), and the listing loads
  immediately.
- Given the number does not resolve, then the screen opens without pre-fill (no error).

**Business Rules Covered:** BR-003

---

## US-007 | Exit the Enquiry

**As a** Exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 (End) on the listing, then the module ends; the four parameters
  carry no selection value.
- Given Cmd01 inside the detail popup, then only the popup closes (Cmd01 = Return).

**Business Rules Covered:** BR-011 (end path), BR-012

---

## Traceability Summary

| Story | Rules |
|---|---|
| US-001 | BR-001, BR-002, BR-004 |
| US-002 | BR-005, BR-006, BR-007, BR-008, BR-009, BR-010 |
| US-003 | BR-012, BR-013, BR-014 |
| US-004 | BR-011 |
| US-005 | BR-007, BR-010 |
| US-006 | BR-003 |
| US-007 | BR-011, BR-012 |

---

*End of SXM694 User Stories -- Business View v2.0*
*All acceptance criteria traced to staged source: SXM694CL.CLP, SXM694.RPG, SXM694FM.DSPF*
*Document standard: Business View v2 | December 2026*
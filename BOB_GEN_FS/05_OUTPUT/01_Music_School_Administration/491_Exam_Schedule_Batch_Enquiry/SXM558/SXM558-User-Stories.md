# Exam Schedule Batch Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Schedule Batch
Enquiry module (SXM558CL/SXM558, S No S491) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Schedule Batch Enquiry |
| S No | S491 |
| Primary Program | SXM558 |
| Controller | SXM558CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM558CL.CLP, SXM558.RPG, SXM558FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | How the module is reached and what protection exists |
| Epic 2: Finding Batches | US-002, US-003, US-007 | Status filter, starting point, paging |
| Epic 3: Acting on a Batch | US-004, US-005, US-006 | Selection, result view, schedule view |
| Epic 4: Exit | (folded into US-007) | Closing the module |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu, and
also directly by calling programs (notably SXM541 Cmd02). The module's own controller
performs no authentication check; access relies on the calling menu and IBM i object
authority (see US-001).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM558CL |

---

## Epic 1: Access

---

### US-001 | Reach the Batch Search Through the Menu or a Calling Program

**As a** School administration user,
**I want to** open the Exam Schedule Batch search from the menu (or from a calling exam
program),
**so that** I can find schedule batches.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM558CL) calls SXM558
  directly with the sentinel value '99999999' -- no user check, access level check, or
  menu-authority check runs inside this module.
- Given a calling program (e.g. SXM541 Cmd02) invokes SXM558 directly with a batch
  field, then the listing positions per that value.
- Given the listing opens, then it shows the batch list with the status filter
  defaulting to 'S' (Schedule).
- Given business owners assess protection: the per-school authorisation check inside the
  listing loader was removed on 24/6/16; access depends on the calling menu and IBM i
  object authority only. This is a documented risk (BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-010

#### User Interface

Green-screen title: 'Search Examination Schedule Batch'. DDS record formats SCRN1
(control), SCRN2 (subfile), SCRN3 (overlay).

---

## Epic 2: Finding Batches

---

### US-002 | Browse Schedule Batches with a Status Filter

**As a** Exam administration user,
**I want to** list schedule batches filtered by status,
**so that** I see only the batches I care about (scheduled, completed, or void).

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the "Schedule Status" field is blank, then every batch record is a candidate row
  (the on-screen hint reads "Blank - to view all" for the batch number and "(
  S=Schedule,C=Completed,V=Void,Blank=ALL )" for the status).
- Given the status is 'S', 'C', or 'V', then only batches whose status character equals
  the filter are listed.
- Given the status holds any other character, then the error line shows "Status not
  valid, use only 'S','C','V' or blank !" and the screen redisplays without reloading.
- Given each row, then it shows: batch number, exam code, centre number and name,
  studio, schedule date (day/month/year), schedule start and end times, the candidate
  record count, and the status character.
- Given a batch references an exam missing from the exam master, then the exam code is
  left blank and no error is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005

#### User Interface

**Screen:** Search Examination Schedule Batch (SCRN1/SCRN2). Subfile columns per the
row 6-7 headers: Sel, Batch#, Exam Code, Centre #, Name, Studio, Exam, Date, Start
Time, End Time, Recs, Sts.

---

### US-003 | Start the Listing From a Specific Batch Number

**As a** Exam administration user,
**I want to** start the listing at a known batch number,
**so that** I reach the batches around it quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a batch number into the "Schedule Batch#." field and press Enter, then
  the listing re-positions at that number and reloads (change detection).
- Given the batch number is blank, then the listing positions at the end of the batch
  file and the first page shows the highest batch numbers.
- Given the listing loads, then it runs BACKWARD (toward lower batch numbers): 14 rows
  per page, stopping at the beginning of the file with no wrap-around.
- Given the starting number does not exist, then the positioning simply starts from the
  next record below it; no error message is raised (the module validates only the status
  field).

**Business Rules Covered:** BR-002, BR-006, BR-007

#### User Interface

The "Schedule Batch#.:" prompt is at row 3, column 2 with the hint "(Blank - to view
all)"; the input field holds the 8-digit batch number.

---

### US-007 | Page Through the Listing and Exit

**As a** Exam administration user,
**I want to** page forward through the list with Roll-Up and close it with Cmd01,
**so that** I can review batches and return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up, then the next page of rows loads (further backward through the
  batch file).
- Given the beginning of the file is reached, then loading stops; there is no
  roll-down (backward-page) handler -- only ROLLUP(03) is declared.
- Given I press Cmd01 (Return) at any time, then the module closes; if no 'X' selection
  was made, nothing is returned to any caller.

**Business Rules Covered:** BR-006, BR-008

#### User Interface

'Cmd 01 = Return' is shown at row 24, column 2; ROLLUP(03) is gated on the subfile not
being at end.

---

## Epic 3: Acting on a Batch

---

### US-004 | Select a Batch Number for the Calling Program

**As a** Exam administration user working inside another exam program,
**I want to** pick a batch from this search screen,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High (for this module); the calling
programs are out of scope

#### Acceptance Criteria

- Given I key 'X' in the Sel column of a row and press Enter, then the FIRST marked
  row's batch number is returned to the caller through the parameter and the module ends.
- Given I mark more than one row, then only the first (top-most) marked row is returned.
- Given I press Enter with no 'X' marks, then the module simply redisplays the list.
- Given the menu path (sentinel), selection still works -- the Sel column is active in
  both modes.

**Business Rules Covered:** BR-002, BR-008

#### User Interface

**Screen:** Search Examination Schedule Batch. The Sel column header 'X' appears in the
row 7 column header block; the field is check-validated (valid entries raise the system
error indicator).

---

### US-005 | View the Result of a Batch

**As a** Exam administration user,
**I want to** open the result viewer for a batch straight from the list,
**so that** I can inspect results without navigating away.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the viewer program SXM671 is
not staged)

#### Acceptance Criteria

- Given I key 'R' in the Sel column of a row and press Enter, then SXM671 is called with
  that row's batch number.
- Given SXM671 returns, then the 'R' mark is cleared, the row is rewritten, and the list
  redisplays -- the module does not end.
- Given I assess what SXM671 shows: Unable to determine from source code (program not
  staged); the on-screen help reads "Sel: R - View Result".

**Business Rules Covered:** BR-009

#### User Interface

Selection help at row 24, column 22: "Sel: R - View Result   S - Schedule Details".

---

### US-006 | View the Schedule Details of a Batch

**As a** Exam administration user,
**I want to** open the schedule detail view for a batch straight from the list,
**so that** I can inspect the schedule without navigating away.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the view program SXM542 is not
staged)

#### Acceptance Criteria

- Given I key 'S' in the Sel column of a row and press Enter, then the schedule view
  program SXM542 is called in display-only mode (option '2') with the row's batch number
  and the runtime, from/to date, base number, and exam-type parameters.
- Given SXM542 returns, then the 'S' mark is cleared, the row is rewritten, and the list
  redisplays -- the module does not end.
- Given I assess what SXM542 shows: Unable to determine from source code (program not
  staged).

**Business Rules Covered:** BR-009

#### User Interface

Selection help at row 24, column 22: "Sel: R - View Result   S - Schedule Details".

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication anywhere | Neither controller nor program checks authority; the per-school check was removed in 2016. | US-001 |
| Launched programs not staged | SXM671 (result view) and SXM542 (schedule view) behaviour cannot be documented. | US-005, US-006 |
| Primary file definitions missing | SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR are not staged; layouts and keys cannot be confirmed. | US-002 |
| Backward-only listing | The list runs toward LOWER batch numbers from the start point; no forward paging. | US-003, US-007 |
| Centre-name blank path | When the centre exists in both TBLSTX (STBSCI not 'N') and TBLSTR, the staged source leaves the name blank -- verify against production. | US-002 |
| Sentinel coupling | The start-from-beginning behaviour relies on the magic value '99999999'. | US-001, US-003 |

---

## Considerations for Modernisation

1. **Add an explicit mode parameter** instead of the '99999999' sentinel.
2. **Clarify listing direction** (backward-read, SETGT positioning) or add forward
   paging.
3. **Reinstate or replace the school-authorisation check** if per-school visibility is
   required.
4. **Recover the SXM671/SXM542 programs and the file definitions** from the live system
   before migration.
5. **Verify the TBLSTR-found branch** (no name moved in the staged source).
6. **Replace shared date utilities** (DATE10, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558FM.DSPF*
*Provenance: copy+adapt of the S452 document set (S-No 452 -> 491) per rule 10.1, December 2026*

# Exam Board Code Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Board Code
Maintenance module (SXM500CL/SXM500, S No S454) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Board Code Maintenance |
| S No | S454 |
| Primary Program | SXM500 |
| Controller | SXM500CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users (code maintenance) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM500CL.CLP, SXM500.RPG, SXM500FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Security check and launch |
| Epic 2: Finding Codes | US-002, US-003, US-007 | Browse, search, print |
| Epic 3: Maintaining Codes | US-004, US-005, US-006 | Add, update, delete |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller runs the shared SGM580 security check before launch (see US-001).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM500CL |

---

## Epic 1: Access

---

### US-001 | Reach Board-Code Maintenance Under Security Control

**As a** School administration user,
**I want to** open the Examination Board Code maintenance only if I am authorised,
**so that** code maintenance stays protected.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM500CL) retrieves my
  user profile and calls the shared security program SGM580 with group 'SCH', my user
  id, minimum level 1, and program name 'SXM500'.
- Given the security check fails (cancel code is not 'OK'), then the controller ends
  and the maintenance program is never called.
- Given the security check passes, then the controller calls SXM500 with the
  user-number parameter (always 0 from this controller -- audit gap, documented risk).
- Given the browse screen opens, then it shows the board code and description with the
  command hints (Cmd 01 Return, Cmd 03 Srch Exam Brd Code, Cmd 05 Print, Cmd 07 Accept,
  Cmd 09 Add).

**Business Rules Covered:** BR-001, BR-010

#### User Interface

Green-screen title: "Maintain Examination Board Table" (row 2 of both screens; header
screen labelled 'SXM500-1', detail screen 'SXM500-2').

---

## Epic 2: Finding Codes

---

### US-002 | Browse Board Codes One at a Time

**As a** Exam administration user,
**I want to** step through the board codes with the roll keys,
**so that** I can review the whole table without typing codes.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up, then the NEXT board code is read from the file and shown with
  its description; at end of file the listing wraps to the FIRST code.
- Given I press Roll-Down, then the PREVIOUS board code is shown; before start of file
  it wraps to the LAST code.
- Given I type a code and press Enter, then the code is validated: blank raises
  "Examination Board Code must not be blank !"; a code with no record raises
  "Examination Board Code is not exist, please check !"; a valid code shows its
  description.
- Given Cmd01, then the module ends.

**Business Rules Covered:** BR-002

#### User Interface

Header screen SCRN1: "Exam Board Code..:" input (row 9, col 31) with description
display (row 9, col 40); error line row 19; "Roll keys To Page" hint row 23.

---

### US-003 | Search for a Board Code

**As a** Exam administration user,
**I want to** search for a board code by number or description,
**so that** I reach a specific record quickly.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search popup SXM501 is not
staged)

#### Acceptance Criteria

- Given I press Cmd03 on the header screen, then the board-code search popup SXM501
  opens with the current code as the starting point.
- Given the popup returns a code, then the header screen adopts it, the full record is
  loaded, and the DETAIL screen opens directly.
- Given the popup returns blank, then the screen redisplays unchanged.
- Given I assess what the popup offers internally: Unable to determine from source code
  (program not staged).

**Business Rules Covered:** BR-003, BR-009

#### User Interface

Hint "Cmd 03 = Srch Exam Brd Code" at row 22, column 29 of the header screen.

---

### US-007 | Print the Board-Code Listing

**As a** Exam administration user,
**I want to** print the board-code listing from the module,
**so that** I have a paper/electronic copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium (the print program SXM503 is
not staged)

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the shared batch-print submitter
  SBMPGM submits the print program 'SXM503' and the screen redisplays.
- Given I assess what SXM503 prints or where it spools: Unable to determine from source
  code (program not staged).

**Business Rules Covered:** BR-004

#### User Interface

Hint "Cmd 05 = Print" at row 23, column 2 of the header screen.

---

## Epic 3: Maintaining Codes

---

### US-004 | Add a New Board Code

**As a** Exam administration user,
**I want to** add a new examination board code,
**so that** the new board can be used by exam processing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the header screen, then the module enters ADD mode: the
  detail screen opens with the board-code field editable and every field cleared.
- Given I fill the description, organizer code, GST registration number, and
  commission vendor (optionally via the vendor searches -- US-005) and press Cmd07,
  then: the organizer code (when non-zero) must exist in the supplier master; the vendor
  code (when non-zero) likewise; a code that already exists raises "Exam Board Code is
  already exist, <ADD> is not allowed !".
- Given all checks pass and the code is new, then the record is WRITTEN with the create
  stamp (user id from the incoming parameter -- 0 from the menu; today's date; current
  time) and the update stamp; add mode ends and the header screen returns.
- Given the description blank-check: it was REMOVED (commented out in the staged
  source) -- a blank description saves without error (documented risk).

**Business Rules Covered:** BR-005, BR-006

#### User Interface

Detail screen SCRN2 ('SXM500-2'): "Exam Board Code....:" (row 4), "Description Text...:"
(row 6), "Exam Organizer Code:" (row 8), "GST Registration #.:" (row 10),
"Commission Vendor..:" (row 12), audit block rows 14-18; error line row 20.

---

### US-005 | Maintain an Existing Board Code

**As a** Exam administration user,
**I want to** view and change an existing board code's details,
**so that** corrections and vendor changes are kept current.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a code is loaded (search, roll, or Enter), then the detail screen shows: code,
  description, organizer code + supplier name (APSUPP; blank when the supplier record is
  missing), GST registration number, vendor + supplier name, and the audit trail
  (creator id + name from SCHUSR, creation date/time; updater id + name, update
  date/time -- dates converted day/month/year).
- Given I press Cmd02 on the detail screen, then the AP vendor search (AP0002, vendor
  type '2' = expense vendor) opens for the organizer code; a returned code resolves its
  name (zero clears the name).
- Given I press Cmd03 on the detail screen, then the same search runs for the
  commission vendor.
- Given I change fields and press Cmd07, then the organizer/vendor validity checks run
  ("Organiser code is not exist, please check !" / "Commission Vendor is not exist,
  please check !") and, if valid, the record is UPDATED with the update stamp (user id
  from the parameter -- 0 from the menu; today; current time).
- Given Cmd01, then the screen returns to the header without saving.
- Given the board-code field: it is protected (not editable) except in ADD mode.

**Business Rules Covered:** BR-006, BR-007, BR-009

#### User Interface

Field-highlight indicators: 22 (description), 23 (organizer), 24 (vendor) mark the
offending field on error.

---

### US-006 | Delete a Board Code

**As a** Exam administration user,
**I want to** delete a board code that should no longer exist,
**so that** the table stays accurate.

**Priority:** P1 -- Should Have | **Confidence:** High (behaviour), risk-flagged

#### Acceptance Criteria

- Given I press Cmd24 on the detail screen, then the current board code is deleted from
  the table IMMEDIATELY -- there is NO confirmation prompt (documented risk).
- Given the code has no record, then nothing happens.
- Given a successful delete, then the screen returns to the header.

**Business Rules Covered:** BR-008

#### User Interface

Hint "Cmd 24 = Delete" at row 23, column 59 of the detail screen (red).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Delete has no confirmation | Cmd24 deletes immediately; no undo. | US-006 |
| Audit user id always 0 from the menu | Create/update stamps cannot identify the real user via the menu path. | US-004, US-005 |
| Blank-field checks removed | Blank description and zero organizer save without error. | US-004 |
| Search/print programs not staged | SXM501 and SXM503 behaviour cannot be documented. | US-003, US-007 |
| Vendor search not staged | AP0002 popup behaviour cannot be documented. | US-005 |
| Primary file definition missing | SGMEXB layout/keys cannot be confirmed. | All |
| Wrap-around browsing | Roll keys wrap at both file ends. | US-002 |

---

## Considerations for Modernisation

1. **Add a delete confirmation** and audit-logged deletes.
2. **Capture the real user id** for audit stamps.
3. **Reinstate the blank-field checks** or retire the dead error texts.
4. **Recover SXM501, SXM503, AP0002, and the SGMEXB definition** from the live system.
5. **Clarify the MISNUM field** (displayed, never populated).
6. **Replace shared date utilities** (DATE10, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500FM.DSPF*
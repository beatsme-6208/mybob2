# Exam Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Master
Maintenance module (SXM504CL/SXM504, S No S455) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Master Maintenance |
| S No | S455 |
| Primary Program | SXM504 |
| Controller | SXM504CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users (exam master maintenance) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM504CL.CLP, SXM504.RPG, SXM504FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Security check and launch |
| Epic 2: Finding Exams | US-002, US-005 | Browse, search, print |
| Epic 3: Maintaining Exams | US-003, US-004, US-006 | Add, update, exit |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller runs the shared SGM580 security check before launch (see US-001).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM504CL |

---

## Epic 1: Access

---

### US-001 | Reach Exam Master Maintenance Under Security Control

**As a** School administration user,
**I want to** open the Examination Master maintenance only if I am authorised,
**so that** exam master data stays protected.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM504CL) retrieves my
  user profile and calls the shared security program SGM580 with group 'SCH', my user
  id, minimum level 1, and program name 'SXM504'.
- Given the security check fails (cancel code is not 'OK'), then the controller ends
  and the maintenance program is never called.
- Given the security check passes, then the controller calls SXM504 with the
  user-number parameter (always 0 from this controller -- audit gap, documented risk).
- Given the browse screen opens, then it shows the examination code (short name) input
  with the exam name and resolved exam number, plus the command hints (Cmd 01 Return,
  Cmd 03 Search, Cmd 05 Print, Cmd 07 Accept, Cmd 09 Add).

**Business Rules Covered:** BR-001, BR-010

#### User Interface

Green-screen title: "Maintain Examination Master" (header screen labelled 'SXM504-1',
detail screen 'SXM504-2').

---

## Epic 2: Finding Exams

---

### US-002 | Browse and Search Exam Codes

**As a** Exam administration user,
**I want to** step through exam codes with the roll keys and search for a specific
code,
**so that** I can reach any exam record quickly.

**Priority:** P0 -- Must Have | **Confidence:** High (browse), Medium (search popup
SXM505 not staged)

#### Acceptance Criteria

- Given I press Roll-Up, then the NEXT exam record is read and shown (name + resolved
  number); at end of file the listing wraps to the FIRST record.
- Given I press Roll-Down, then the PREVIOUS record is shown; before start of file it
  wraps to the LAST record.
- Given I type an examination code and press Enter, then it is validated: blank raises
  "Examination Code must not be blank !"; a code with no record raises "Examination
  Code is not exist, please check !" and zeroes the displayed number; a valid code
  shows the exam name and numeric exam number.
- Given I press Cmd03, then the exam search popup SXM505 opens with the current code.
  A blank return clears the name and number and redisplays.
- Given the popup returns a code that exists in the exam master, then the record loads
  and the detail screen opens.
- Given the popup returns a code that does NOT exist in the exam master, then the
  shared prompt dialog DEV500 shows "Determine who is using Exam Code before pressing
  Cmd 05": the cancel/exit key returns to the header screen, any other key retries the
  lookup.

**Business Rules Covered:** BR-002, BR-003

#### User Interface

Header screen SCRN1: examination code input, exam name output, exam number output;
error line row 19; "Roll keys To Page" hint.

---

### US-005 | Print the Exam Listing

**As a** Exam administration user,
**I want to** print the exam listing from the module,
**so that** I have a paper/electronic copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium (the print program SXM506 is
not staged)

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the shared batch-print submitter
  SBMPGM submits the print program 'SXM506' and the screen redisplays.
- Given I assess what SXM506 prints or where it spools: Unable to determine from source
  code (program not staged).

**Business Rules Covered:** BR-004

#### User Interface

"Cmd 05 = Print" hint on the header screen.

---

## Epic 3: Maintaining Exams

---

### US-003 | Add a New Exam Code

**As a** Exam administration user,
**I want to** add a new exam with its base, board, GL interface number, and GST status,
**so that** exam processing can use the new exam.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the header screen, then the module enters ADD mode: the
  detail screen opens with the examination code field editable and every field cleared.
- Given I fill the name, code, base (Cmd02 search or typed), board (Cmd03 search or
  typed), GL interface number (Cmd04 search or typed), and GST flag, then on Cmd07:
  - the base number (when non-zero) must exist in the base master on its four-part key
    -- else "Base Number is not exist, please check !";
  - the board code (when non-blank) must exist in the exam board table -- else
    "Exam Board Code is not exist, please check !";
  - the GL interface number must not be zero -- else "GL Interface Number must not be
    blank !"; when non-zero it must exist in the GL interface register -- else "GL
    Interface Number is not exist, please check !" -- and its Wave/batch number must
    equal 2 -- else "Interface# is not valid.Pls select interface# with Wave# 2.";
  - the GST flag must be 'Y' or 'N' -- else "GST flag must be 'Y=withGST or
    N=withNoGST' !";
  - a code that already exists raises "Exam Code is already exist, <ADD> is not
    allowed !".
- Given all checks pass and the code is new, then the exam NUMBER is assigned as the
  highest existing number + 1 (or 1 when the file is empty); the master record is
  WRITTEN with the create stamp (user id from the incoming parameter -- 0 from the
  menu; today's date; current time) and the update stamp; a new EXTENSION record is
  WRITTEN with status 'A', the GST flag, and the exam-period reference flag 'Y' (the
  16-Mar-2016 modification enforcing user input of the exam period when the exam fee
  default is 'Y'); add mode ends and the header screen returns.
- Given the name blank-check, base-zero check, and board-blank check: all were REMOVED
  (commented out in the staged source) -- they save without error (documented risk).

**Business Rules Covered:** BR-005, BR-006, BR-008

#### User Interface

Detail screen SCRN2 ('SXM504-2'): "Examination Code..." input (row 4, editable in add
mode), exam name, base number + name, exam board code + description, GL interface
number + description, GST flag; audit block; error line row 20.

---

### US-004 | Maintain an Existing Exam Code

**As a** Exam administration user,
**I want to** view and change an existing exam's base, board, GL number, and GST
status,
**so that** corrections are kept current.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded (search hit, roll, or Enter), then the detail screen shows:
  code, name, base number + base name (SGMBSE), board code + description (SGMEXB), GL
  number + description (SCHGLR), the GST flag (from the extension record SGMEXE; blank
  when no extension exists), and the audit trail (creator id + name from SCHUSR,
  creation date/time; updater id + name, update date/time -- dates converted
  day/month/year via DAT507).
- Given I press Cmd02, then the base search SGM510 opens: it returns the base number
  plus sub-base, category, and sub-category, which fill the four-part base key; the
  base name resolves from SGMBSE.
- Given I press Cmd03 on the detail screen, then the exam board search SXM501 opens;
  the returned code fills the board field and the description resolves from SGMEXB (a
  blank return leaves the field unchanged -- the clear is commented out).
- Given I press Cmd04, then the GL interface search SCH503 opens; it returns the GL
  number and its Wave number; the description resolves from SCHGLR.
- Given I change fields and press Cmd07, then the full validity checks run (base,
  board, GL number existence + Wave 2, GST flag format) and, if valid, the master
  record is UPDATED with the update stamp and the extension record's GST flag is
  UPDATED when the extension exists.
- Given Cmd01, then the screen returns to the header without saving.
- Given the examination code field: it is protected (not editable) except in ADD mode.
- Given I look for a delete function: there is NONE -- the delete was removed
  30/07/2012 (source header note; the key block is commented out; the detail screen
  declares no delete key).

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009

#### User Interface

Field-highlight indicators mark the offending field on error (24 base, 25 board, 26
GL, 27 GST flag, 22/23 code/name area).

---

### US-006 | Exit the Module

**As a** Exam administration user,
**I want to** return to the menu when I am done,
**so that** I can continue with other work.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 on the header screen, then the program ends (return to the calling menu).
- Given Cmd01 on the detail screen, then the screen returns to the header without
  saving.

**Business Rules Covered:** BR-001

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Creator ID display bug | The detail screen's "Creation By" ID is loaded from the creation-TIME field instead of the creation-ID field -- the displayed creator number is wrong (the name is correct). | US-004 |
| Audit user id always 0 from the menu | Create/update stamps cannot identify the real user via the menu path. | US-003, US-004 |
| Blank-field checks removed | Name-blank, base-zero, and board-blank checks are commented out; only GL number and GST flag have live checks. | US-003 |
| Not-found save outside add mode | The write branch can run even when add mode is not set (number assignment only happens in add mode). | US-003 |
| Search/print programs not staged | SXM505, SXM506, SGM510, SXM501, SCH503 behaviour cannot be documented. | US-002, US-004, US-005 |
| Primary file definitions missing | SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR cannot be confirmed. | All |
| Wrap-around browsing | Roll keys wrap at both file ends. | US-002 |
| Unused BLFLD file opened | Opened but never referenced -- residue. | Technical |

---

## Considerations for Modernisation

1. **Fix the creator-ID display** (creation-TIME field -> creation-ID field) and
   **capture the real user id** for audit stamps.
2. **Guard the not-found save branch** outside add mode (remove or gate it).
3. **Reinstate or retire the dead validations** (commented-out ERR 02/04/05; never
   referenced ERR 03/06).
4. **Recover the file definitions and popup programs** (SXM505, SXM506, SGM510, SCH503,
   SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR) from the live system.
5. **Remove the unused BLFLD file reference** or document its purpose.
6. **Replace shared utilities** (DATE10, DAT507, DEV500, SBMPGM) with native IBM i
   services.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504FM.DSPF*
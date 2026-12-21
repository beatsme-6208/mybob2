# KIOSK Course Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S643 "KIOSK Course Enquiry" (program KSC520, no CLP
wrapper). Every story and acceptance criterion is traceable to the staged source
(KSC520.RPG, 144 lines; KSC520FM.DSPF, 85 lines). Where behaviour is not
provable from the staged source, the text says "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S643 -- KIOSK Course Enquiry |
| Primary Program | KSC520 (RPG OPM) |
| Controller | None (no CLP; menu calls KSC520 directly) |
| Menu | S643 "KIOSK Course Enquiry" |
| Access Level | Menu and IBM i object authority only; no program-level authentication in staged source |
| Source Files | KSC520.RPG (144 lines), KSC520FM.DSPF (85 lines) |
| Source Folder | 01_SOURCE_FILE\KSC520_KIOSK_Course_Enquiry\ |
| Written (source) | 15/04/2024, Janice Tay |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: Initial KIOSK Course List | US-002 |
| Epic 3: Search Criteria | US-003 |
| Epic 4: Rerun The Search | US-004 |
| Epic 5: Leave The Module | US-005 |

## How to Access This Module

The school administration user opens menu S643 "KIOSK Course Enquiry". The
program runs directly (no CLP, no program-level authority gate); access is
controlled by the menu and by IBM i object authority. The first screen shows the
system date and time, a status field, a "Start From Course Code" field, and a
list of KIOSK courses.

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "KIOSK Course Enquiry" from the
menu, so that I can check which courses are on the KIOSK course schedule.

Acceptance criteria:
- The menu option S643 starts program KSC520 directly; there is no CLP wrapper
  and no program-level authentication step in the staged source.
- The screen header is loaded from the screen control file; if that lookup
  fails the screen still opens (header blank) and the module remains usable.
- The screen shows the system date (with century, from the DAT508 utility) and
  the time at the top, the "KIOSK Course Enquiry" title, the status field, the
  start course code field, and the subfile of KIOSK courses.

Related rules: BR-001, BR-002, BR-003

## Epic 2: Initial KIOSK Course List

### US-002 | See the active KIOSK courses on start-up
As a school administration user, I want the screen to show the active KIOSK
courses immediately, so that I can check the KIOSK course list without entering
anything.

Acceptance criteria:
- The status field defaults to "A" (Active) and the first search runs
  automatically before the first display.
- The list shows the KIOSK course header records whose status is "A", starting
  from the first record in the file (no start code entered), each row showing
  the selection indicator, the KIOSK course code, the course description
  (looked up in the course master; blank if not found), and the record status.
- The subfile holds up to 13 rows and displays 12; rows beyond that are not
  retained, and no page-down command is provided (to see later courses the user
  must re-search from a later course code).
- If there are no matching rows, the screen displays an empty subfile area.

Related rules: BR-004, BR-005, BR-006, BR-011, BR-014, BR-016

## Epic 3: Search Criteria

### US-003 | Search from a start course code
As a school administration user, I want to type a course code and see its
description, so that I know I am starting the list at the right course.

Acceptance criteria:
- The start course code may be left blank; a blank code searches from the first
  KIOSK course header record.
- If a code is entered, it is checked against the course master (by course
  short name). If it exists, its 40-character course description is shown next
  to the code.
- If the entered code does not exist in the course master, the error "Course
  Code is not exists." is shown in the red error line, the description is
  cleared, and the screen is redisplayed without a new search.
- The status field accepts only a blank value on user response: if it is not
  blank (including "A" or "I", despite the prompt text "A-Active, I-Inactive,
  Blank for all"), the error "Status must be A, I or Blank." is shown and the
  screen is redisplayed without a new search. The status filter therefore only
  takes effect for the automatic initial load (Active only).

Related rules: BR-005, BR-006, BR-007, BR-008, BR-009, BR-015

## Epic 4: Rerun The Search

### US-004 | Rerun the search when I change a search field
As a school administration user, I want to change the start course code (and/or
clear the status field) and get a new list, so that I can browse the KIOSK
course file from different starting points.

Acceptance criteria:
- When the user changes a field on the screen and presses Enter (after both
  validations pass), the file is repositioned at the new start course code and
  the list is rebuilt by reading forward to the end of the file.
- With the status field blank, the rebuilt list includes KIOSK course header
  records of every status, each row showing its status in red.
- When no field has been changed, pressing Enter simply redisplay the existing
  list (no new file access beyond the validations).
- If the entered start course code is invalid, no search runs; the error is
  shown and the previous list remains on screen.

Related rules: BR-005, BR-006, BR-007, BR-010

## Epic 5: Leave The Module

### US-005 | Leave the module with Cmd 01
As a school administration user, I want to press Cmd 01 (Return) to leave, so
that I can get back to the menu quickly.

Acceptance criteria:
- Cmd 01 on any screen response ends the program and returns to the calling
  menu.
- No data is created, updated, or deleted by this module in any scenario (the
  module is enquiry-only).
- No confirmation is required to leave.

Related rules: BR-012, BR-013

## Known Gaps and Business Risks (from the User Stories)

1. The status prompt ("A-Active, I-Inactive, Blank for all") does not match the
   code: only blank is accepted after start-up (US-003).
2. Results are capped at one 12-row page with no paging (US-002).
3. The search always runs to the end of the file; there is no end code
   (US-004).
4. No program-level authority check: an authorised-by-menu user sees all KIOSK
   course header records regardless of school (US-001).

# Teacher Fee Code Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the user stories for the Teacher Fee Code Enquiry module.
Acceptance criteria are testable and traceable to the staged source (STC566.RPG,
STC566CL.CLP, STC566FM.DSPF). Business rule cross-references (BR-xxx) point to
`STC566-Business-Rules-Wiki.md`.

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Fee Code Enquiry |
| Primary Program | STC566 |
| Controller | STC566CL |
| Menu | Music School Administration -- Teacher enquiry area |
| Access Level | School user, minimum level 1 (program STC566) |
| Source Files | STC566.RPG (374 lines), STC566CL.CLP, STC566FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Listing Fee Codes | US-002, US-003, US-004, US-005 |
| Epic 3: Fee Code Detail | US-006, US-007 |

## How to Access This Module

Select the Teacher Fee Code Enquiry option from the Music School Administration menu.
The user must be an authorised school user (level 1 or higher for this program). The
module is also reachable internally from the teacher detail program, where the teacher
number is locked.

## Epic 1: Access and Security

### US-001 | Access the enquiry as an authorised school user
**As a** school administration user
**I want to** open the Teacher Fee Code Enquiry only after my user authority is checked
**So that** only authorised users can see teacher commission data.

Acceptance criteria:

- Given a signed-in user with a school user record at level 1 or above for program
  STC566, when I select the menu option, then the search screen titled "Teacher Fee Code
  Enquiry" is displayed.
- Given a signed-in user without that authority, when I select the menu option, then the
  job ends and no enquiry screen is displayed.
- The status field defaults to the value configured in the system business table.

## Epic 2: Listing Fee Codes

### US-002 | List the fee codes for a teacher
**As a** school administration user
**I want to** enter a valid teacher number and list the teacher's fee codes
**So that** I can see the commission arrangements that apply to that teacher.

Acceptance criteria:

- Given a valid teacher number, when I press Enter, then the list shows every fee code
  record of that teacher in key order, with the teacher name displayed.
- Given a teacher number that does not exist, when I press Enter, then error message 2
  ("Please enter valid teacher number.") is shown.
- The list shows, per row: the select position, course name, fee type, commission code,
  commission rate, special allowance, surcharge, effective date (DD/MM/YYYY) and end
  date (DD/MM/YYYY).
- Where the commission code cannot be resolved in the commission table, the rate,
  special allowance and surcharge are shown as zero.

Business rules covered: BR-002, BR-006.

### US-003 | Choose the teacher via the search aid or by typing
**As a** school administration user
**I want to** open the teacher number search aid (or type the number directly)
**So that** I can pick a valid teacher number without typing it from memory.

Acceptance criteria:

- Given command key 02, when I press it and the teacher search returns a teacher, then
  the teacher number is filled into the field and the list is re-loaded automatically.
- Given a teacher search that returns nothing, when the aid closes, then the teacher
  field is unchanged and no re-search is triggered.
- In caller mode (from the teacher detail program), when I press command key 02, then
  the teacher number is not changed.

Business rules covered: BR-002, BR-003.

### US-004 | Filter the list to Active or Inactive fee codes
**As a** school administration user
**I want to** choose Active, Inactive or All in the record status field
**So that** I can see currently effective fee codes or ended ones, without accidentally
applying a future fee code.

Acceptance criteria:

- Given a blank or default status, when I press Enter, then the status set in the system
  business table (SZSTSF) is used.
- Given status Active, when I run the search, then fee codes with an end date on or
  before today are excluded, and fee codes whose effective date is after today are
  excluded (future fee codes hidden).
- Given status Inactive, when I run the search, then only fee codes with an end date on
  or before today are listed; fee codes with no end date are excluded.
- Given a status value that is not a valid value in the business table, when I press
  Enter, then error message 1 ("Please enter valid status code.") is shown.

Business rules covered: BR-004, BR-005, BR-010.

### US-005 | Page through the fee code list
**As a** school administration user
**I want to** review the full list of a teacher's fee codes
**So that** I can find the specific course/fee type arrangement I need.

Acceptance criteria:

- The list displays 12 rows per page (13-row buffer); the roll key re-invokes the list
  loader.
- All matching fee codes of the teacher are loaded for the current search.

Business rules covered: BR-011.

## Epic 3: Fee Code Detail

### US-006 | Review a fee code in detail
**As a** school administration user
**I want to** mark a fee code row with X and view its detail panel
**So that** I can see the course description, the fee type description, who created and
updated the fee code, and when.

Acceptance criteria:

- Given a row marked with X, when I press Enter, then the detail panel ("Teacher Fee
  Code Details Enquiry") shows: the course description, the fee type description, the
  commission code, the created date and created-by user name, and the updated date and
  updated-by user name.
- Given a created/updated user number that does not resolve in the school user file,
  when the detail panel opens, then the corresponding name is left blank.
- Given command key 01 on the detail panel, when I press it, then I return to the fee
  code list.
- Given a select mark other than X on a row, when I press Enter, then the mark is
  cleared and the module returns to the list without opening the detail.

Business rules covered: BR-007, BR-009.

### US-007 | Search the commission from the detail panel
**As a** school administration user
**I want to** open the commission search from the detail panel using command key 02
**So that** I can look up the commission arrangement referenced by the fee code.

Acceptance criteria:

- Given the detail panel is open, when I press command key 02, then the commission
  search opens pre-filled with the fee code's commission code.
- When the commission search completes, when control returns, then the detail panel is
  redisplayed.
- Note: the commission search program (STC506) is not found in staging; its behaviour is
  documented from the call interface only.

Business rules covered: BR-008.

## Known Gaps and Business Risks

1. The commission search program STC506 and the commission table file (STCCOM) are not
   found in staging; the commission figures and the detail-panel commission search are
   documented from the call interface only.
2. The teacher detail program STC565 (the caller-mode launcher) is not found in
   staging; the caller-mode contract is documented from this module's source.
3. The exit sequence when called from STC565 (2017 change "Exit by enter") depends on a
   commented-out trailing statement; the exact sequence is Unable to determine from
   source code beyond the source evidence.
4. The current-date utility was changed from DATE10 to DAT508 in 2005 (the DATE10 call
   is commented out); both utilities are available in staging.

## Considerations for Modernisation

- Drill-down design (teacher detail -> fee codes -> commission) would remove the mode
  flag and the locked-teacher pattern.
- Show an explicit "commission not found" state instead of zero figures when the
  commission code does not resolve.
- A paged/virtualised grid replaces the fixed 12-row subfile.
- Consolidate the DATE10/DAT508/DAT507 date handling into platform date facilities.
- Move the status default into an explicit dropdown (All / Active / Inactive).

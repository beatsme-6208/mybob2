# Teacher Search Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the user stories for the Teacher Search Enquiry module.
Acceptance criteria are testable and traceable to the staged source (STC564.RPG,
STC564CL.CLP, STC564FM.DSPF). Business rule cross-references (BR-xxx) point to
`STC564-Business-Rules-Wiki.md`.

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Search Enquiry |
| Primary Program | STC564 |
| Controller | STC564CL |
| Menu | Music School Administration -- Teacher enquiry area |
| Access Level | School user, minimum level 1 (program STC564) |
| Source Files | STC564.RPG (552 lines), STC564CL.CLP, STC564FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Searching Teachers | US-002, US-003, US-004, US-005, US-006, US-007 |
| Epic 3: Search Aids | US-008 |

## How to Access This Module

Select the Teacher Search Enquiry option from the Music School Administration menu. The
user must be an authorised school user (level 1 or higher for this program). An
unauthorised user's job ends before any screen appears.

## Epic 1: Access and Security

### US-001 | Access the enquiry as an authorised school user
**As a** school administration user
**I want to** open the Teacher Search Enquiry only after my user authority is checked
**So that** only authorised users can see teacher master data.

Acceptance criteria:

- Given a signed-in user with a school user record at level 1 or above for program
  STC564, when I select the menu option, then the search screen titled "Search For
  Teacher Number" is displayed.
- Given a signed-in user without that authority, when I select the menu option, then the
  job ends and no enquiry screen is displayed.
- The status field defaults to the value configured in the system business table.

## Epic 2: Searching Teachers

### US-002 | Search teachers by name
**As a** school administration user
**I want to** enter a teacher's surname, middle name and/or other name and search
**So that** I can find a teacher when I only remember the name.

Acceptance criteria:

- Given the default search layout (Teacher Name), when I enter one or more name parts
  and press Enter, then the list shows the teachers whose name parts match.
- Blank name parts do not restrict the search.
- The list shows teacher number, full name, school short name, course base short name,
  company base, and the total count of matches.

Business rules covered: BR-002, BR-007.

### US-003 | Search teachers by company, school and course base
**As a** school administration user
**I want to** search by company base, school base and course base
**So that** I can list the teachers based at a particular school or course base.

Acceptance criteria:

- Given the Company/School/Course Base layout, when I enter the bases and press Enter,
  then only teachers whose company, school and course base all match are listed.
- Given a school base or course base entered without a company base, when I press
  Enter, then error 6 ("Pls enter valid co base if sch/crse base is entered.") is shown.
- Given a course base entered without a school base, when I press Enter, then error 4
  ("Please enter school if course base is entered.") is shown.
- The company base field is pre-filled with the company from the global control when
  this layout is active.

Business rules covered: BR-002, BR-003, BR-004, BR-005.

### US-004 | Search teachers by course base
**As a** school administration user
**I want to** search by course base alone
**So that** I can list all teachers assigned to a course base.

Acceptance criteria:

- Given the Course Base layout, when I enter a valid course base and press Enter, then
  the list shows the teachers with that course base.
- Given an invalid course base, when I press Enter, then error 3 ("Please enter valid
  course base.") is shown.

Business rules covered: BR-002, BR-005.

### US-005 | Search teachers by teacher number
**As a** school administration user
**I want to** search by teacher number
**So that** I can go directly to a specific teacher's record.

Acceptance criteria:

- Given the Teacher Number layout, when I enter a teacher number and press Enter, then
  the list shows that teacher.
- Teacher numbers that do not exist simply produce an empty list (the number is a
  search criterion, not a validated entry in this layout).

Business rules covered: BR-002.

### US-006 | Filter the list to Active or Inactive teachers
**As a** school administration user
**I want to** choose Active or Inactive in the status field (prompted "Sel Rec base on
Teacher Quit Date:")
**So that** I can see serving teachers or teachers who have quit.

Acceptance criteria:

- Given status Active, when I run the search, then teachers with a quit date on or
  before today are excluded; teachers with no quit date or a future quit date are
  included.
- Given status Inactive, when I run the search, then only teachers with a quit date on
  or before today are listed.
- Given a status value that is not a valid value in the business table, when I press
  Enter, then error 1 ("Please enter valid status code.") is shown.

Business rules covered: BR-006.

### US-007 | Review list rows and the match count
**As a** school administration user
**I want to** see the key identity and base details of each matching teacher, plus how
many teachers matched
**So that** I can identify the right teacher without opening records one by one.

Acceptance criteria:

- Each list row shows the select position, teacher number, the teacher's full name, the
  school short name, the course base short name, and the company base.
- A counter displays the total number of matching teachers (not just the rows on the
  current page).
- Gender, race, marital status and occupancy are not displayed anywhere on the screen.

Business rules covered: BR-007, BR-008.

## Epic 3: Search Aids

### US-008 | Use the school and course base search aids
**As a** school administration user
**I want to** open the school and course base search aids from the command keys
**So that** I can pick valid base values without typing them from memory.

Acceptance criteria:

- Given command key 02, when I press it and the school search returns a school, then the
  school number is filled into the school base field and the screen redisplayed.
- Given command key 03, when I press it and the course base search returns a course
  base, then the course base is filled into the course base field of the active layout
  and a new search starts.
- If a search aid returns nothing, the corresponding field is unchanged.

Business rules covered: BR-011.

## Known Gaps and Business Risks

1. (Corrected) The X-selection that opens the teacher detail program (STC565) is
   executable code (the 2008 change removed only the auto-advance), but the X-select
   field is defined Bypass (not enterable) in the current screen definition, so the
   mark cannot be keyed and the module behaves as browse-only through the screen
   attribute. STC565 is not found in staging.
2. (Corrected) The school-base authority restriction (BR-010) is active: the SCHUALL1
   default-school lookup and the SGM527 per-teacher check are executable; teachers with
   no active deployment or any unauthorised school are skipped for users whose default
   school is not 150.
3. (Corrected) Key switching (Cmd 04/05) and the change-on-screen re-search are
   executable; all four layouts are reachable. The page-load routine has no page limit
   (all matches wrap the 11-row buffer; the counter shows the total).
4. The logical file definitions for the teacher master key views were not staged; key
   compositions are inferred from the RPG.

## Considerations for Modernisation

- A single search form with optional name / school / course base / teacher number fields
  and a status dropdown would replace the four layouts and the toggle machinery.
- Re-implement (or formally retire) the school-base authorisation restriction as working
  data-driven logic.
- A paged results grid with a row count, and drill-down to the teacher detail screen,
  would replace the current browse-only subfile.
- Consolidate DATE10/DAT507 date handling into platform date facilities.

# Teacher Teaching School/Course Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the user stories for the Teacher Teaching School/Course Enquiry
module. Acceptance criteria are testable and traceable to the staged source (STC556.RPG,
STC556CL.CLP, STC556FM.DSPF). Business rule cross-references (BR-xxx) point to
`STC556-Business-Rules-Wiki.md`.

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Teaching School/Course Enquiry |
| Primary Program | STC556 |
| Controller | STC556CL |
| Menu | Music School Administration -- Teacher enquiry area |
| Access Level | School user, minimum level 1 (program STC556) |
| Source Files | STC556.RPG (550 lines), STC556CL.CLP, STC556FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Searching Deployment Records | US-002, US-003, US-004, US-005, US-006 |
| Epic 3: Selection for Calling Programs | US-007, US-008 |

## How to Access This Module

Select the Teacher Teaching School/Course Enquiry option from the Music School
Administration menu. The user must be an authorised school user (level 1 or higher for
this program). An unauthorised user's job ends before any screen appears.

## Epic 1: Access and Security

### US-001 | Access the enquiry as an authorised school user
**As a** school administration user
**I want to** open the Teacher Teaching School/Course Enquiry only after my user authority
is checked
**So that** only authorised users can see teacher deployment data.

Acceptance criteria:

- Given a signed-in user with a school user record at level 1 or above for program STC556,
  when I select the menu option, then the search screen is displayed.
- Given a signed-in user without that authority, when I select the menu option, then the
  job ends and no enquiry screen is displayed.
- The enquiry screen initially shows the search key description for the default layout
  (School/Course/Teacher#) and an empty list.

## Epic 2: Searching Deployment Records

### US-002 | Search deployments by school, course and teacher
**As a** school administration user
**I want to** enter a school, a course short name and/or a teacher number and search
**So that** I can list the deployments that match.

Acceptance criteria:

- Given the default search layout (School/Course/Teacher#), when I enter one or more of
  the three fields and press Enter, then the list shows the deployment records matching
  every field that was entered.
- Given a school number that does not exist, when I press Enter, then error message 1
  ("Please eneter a valid school number.") is shown and no list is loaded.
- Given a course short name that does not exist, when I press Enter, then error message 2
  ("Please enter valid course short name.") is shown and no list is loaded.
- Blank or zero fields act as wildcards (they do not restrict the search).

Business rules covered: BR-004, BR-005, BR-014, V-01, V-02.

### US-003 | Search deployments by teacher and course
**As a** school administration user
**I want to** search using the Teacher#/Course layout
**So that** I can find all schools a teacher teaches a given course at.

Acceptance criteria:

- Given the Teacher#/Course search layout, when I enter a teacher number and/or course
  short name and press Enter, then the list shows matching deployment records.
- Given a teacher number that does not exist in the teacher master, when I press Enter,
  then error message 3 ("Please enter valid teacher number.") is shown.
- Note: the key-toggling command keys (Cmd 04/Cmd 05) are executable in the staged
  source; the layout change path is available (see Known Gaps, corrected).

Business rules covered: BR-004, V-03.

### US-004 | Filter the list to Active, Inactive or All records
**As a** school administration user
**I want to** choose Active, Inactive or All in the record status field
**So that** I can see current deployments, ended deployments, or both.

Acceptance criteria:

- Given a blank or default status, when I press Enter, then the status set in the system
  business table (SZSTSF) is used.
- Given status Active, when I run the search, then records with a past or current-day end
  date are excluded, and records with no end date are included.
- Given status Inactive, when I run the search, then only records with an end date on or
  before the current day are included; records with no end date are excluded.
- Given a status value that is not a valid value in the business table, when I press
  Enter, then error message 4 ("Please eneter a valid record status or blank.") is shown.

Business rules covered: BR-006, BR-007, BR-008, V-04.

### US-005 | Use the search aids for school, course and teacher number
**As a** school administration user
**I want to** open the school, course and teacher search aids from the command keys
**So that** I can pick valid values without typing them from memory.

Acceptance criteria:

- Given command key 02 (school layout), when I press it and the school search returns a
  school, then the school number is filled into the school field and a new search starts
  automatically.
- Given command key 03, when I press it and the course search returns a course, then the
  course short name is filled into the course field of the active layout and a new search
  starts automatically.
- Given command key 06, when I press it and the teacher search returns a teacher, then the
  teacher number is filled into the teacher field of the active layout and a new search
  starts automatically.
- If a search aid returns nothing, the corresponding field is unchanged and no re-search
  is triggered.

Business rules covered: BR-011, BR-012, BR-013, BR-015.

### US-006 | Page through the list of deployment records
**As a** school administration user
**I want to** page forward through a long result list
**So that** I can review all matching deployments.

Acceptance criteria:

- Given a result set longer than one page, when I press the roll key, then the next page
  of results is displayed without re-prompting for search criteria.
- Each page displays at most 8 rows of deployment records.
- Each list row shows the select position, teacher name, school short name, course name,
  effective date (DD/MM/YYYY) and end date (DD/MM/YYYY).

Business rules covered: BR-009, BR-010.

## Epic 3: Selection for Calling Programs

### US-007 | Select a record so the calling maintenance program receives the details
**As a** operator working inside a maintenance program that launches this enquiry
**I want to** mark one deployment record with X and confirm
**So that** my maintenance program receives the teacher number, course number, school
number and effective date of the chosen record.

Acceptance criteria:

- Given the module was launched by a maintenance program (caller mode), when I mark a
  record with X and press Enter, then the module returns the four values of that record
  to the caller and ends.
- Given the module was launched from the menu (enquiry mode), when I attempt to use the
  select column, then the column is not enterable and the "X - Select rec" prompt is
  hidden.
- Only one record can be selected per session; the module ends as soon as the selection
  is confirmed.

Business rules covered: BR-002, BR-003.

### US-008 | Receive caller-supplied school, teacher and course pre-filled
**As a** operator working inside a maintenance program
**I want the enquiry to start with my program's school, teacher and course already in the
search fields
**So that** the list is relevant to my current work without re-typing values.

Acceptance criteria:

- Given the caller passed a school number, teacher number or course number, when the
  screen first appears, then the corresponding search field is pre-filled (a course number
  is translated to its course short name).
- Given the caller passed a course number that does not exist, when the screen first
  appears, then the course field is left blank and the search proceeds without a course
  filter.

Business rules covered: BR-014.

## Known Gaps and Business Risks

1. (Corrected) The search-key toggle (Cmd 04/Cmd 05) is executable in the staged source;
   both layouts are reachable. An earlier revision described these blocks as commented
   out -- that misread the sequence-area markers in the staged file.
2. The exact keying behaviour of the X select field in caller mode is constrained by a
   DDS edit check; it could not be fully determined from source code.
3. SST508 (teacher name formatting) and TBL009 (school search) are staged as placeholders
   only; their behaviour is documented from the call interface.
4. The menu node that launches the module is not in the staged source.

## Considerations for Modernisation

- A single search form with optional school/course/teacher fields would replace both key
  layouts and remove the need for the toggle machinery entirely.
- The Active/Inactive/All filter should be a dropdown populated from the business table.
- Caller mode should return a structured record (or a record ID) instead of four
  positional parameters.
- The result grid should support paging and, ideally, direct drill-down to the teacher
  master and class enquiry screens, replacing the X-select return pattern.

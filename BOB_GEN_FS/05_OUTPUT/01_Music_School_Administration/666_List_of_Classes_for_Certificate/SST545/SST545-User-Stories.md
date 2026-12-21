# List of Classes for Certificate

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the List of
Classes for Certificate module (SST545CL/SST545) from the perspective of the
people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | List of Classes for Certificate (S666) |
| Primary Program | SST545 |
| Controller | SST545CL |
| Batch report generator | SST546 (submitted as job name SST536; source not staged) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Certificates |
| Primary Users | School administration users (no in-program access check in the staged controller) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST545CL.CLP, SST545.RPG, SST545FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (no entry access-check program in this module) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Certificate type, printing year/month |
| Epic 3: Narrowing the Scope | US-004, US-005 | Optional school/store and course unit filters, with search help |
| Epic 4: Accepting or Cancelling | US-006 | Accept after full validation, or cancel |
| Epic 5: Job Submission | US-007 | Controller submission of the batch class-list job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"List of Classes for Certificate" (S No 666; option number not confirmed
from source). Unlike most sibling modules, the staged controller calls no
access-check program: entry is governed by the calling menu and by IBM i
object authority only.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST545CL |

---

## Epic 1: Access

---

### US-001 | Open the Class Listing for Certificate Selection Screen

**As a** school administration user,
**I want to** open the "Printing List Of Classes For Certificate" screen,
**so that** I can arrange the class listing that certificate production
needs.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then the screen opens directly:
  the staged controller performs no user-group/level access check (no
  SGM580, no GETUSR call exists in it); access rests on the menu and object
  authority.
- Given the screen opens, then it shows the program reference 'SST545', the
  title "Printing List Of Classes For Certificate", the current system date,
  the four entry fields (Certificate Type with a red '?' prompt, Printing
  YYYYMM, School/Store, Course Unit Code), the error line, the two control
  lines and the command help lines.
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Accept Print) with a fully valid selection; the menu control record read
  at start fills the two control lines, and the "Time.:" position is not fed
  by any staged statement (its displayed value is Unable to determine from
  source code).

**Business Rules Covered:** BR-001 (no entry access check), BR-018 (nothing
is printed or written by this module) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** List of Classes for Certificate -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Printing List Of
Classes For Certificate')

Header row 1 shows the program reference 'SST545' at column 2, a control
line at column 18, "Date.:" at column 63 and the current system date at
column 70 (dd/mm/yyyy display). Row 2 shows the title at column 18,
"Time.:" at column 63 and a time position at column 70. Command labels:
'Cmd 01 = Return' (row 22 col 2), 'Cmd 03 = Srch School' (row 22 col 26),
'Cmd 04 = Srch Course Unit' (row 22 col 55), 'Cmd 07 = Accept Print'
(row 23 col 2, red). The error line is at row 20.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Certificate Type

**As a** school administration user,
**I want to** choose the certificate type whose classes are to be listed,
with help finding a valid value,
**so that** the listing is produced for the right kind of certificate.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Certificate Type blank and press Enter or Cmd 07, then
  "Certificate Type must not be blank !" is shown and the field is locked
  until I enter a value.
- Given I type '?' in the Certificate Type field, then the field is replaced
  with the next value from the certificate type table, so I can step through
  the valid types.
- Given the type I enter is not in the certificate type table, then
  "Certificate Type not valid !" is shown and the field is locked.
- Given the type is valid, then its description is displayed beside the
  field, and the type is carried into the accepted selection.

**Business Rules Covered:** BR-002, BR-003 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** selection screen (green-screen title: 'Printing List Of Classes
For Certificate'). "Certificate Type.:" label at row 5, column 16; the
one-character type field at row 5, column 35; the red '?' prompt character at
row 5, column 37; the certificate type description (35 characters, pink) at
row 5, column 39.

---

### US-003 | Choose the Printing Year and Month

**As a** school administration user,
**I want to** enter the year and month whose classes are to be listed,
**so that** the listing covers exactly the certificate period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Printing YYYYMM field zero and press Enter or Cmd 07,
  then "Student YYYYMM From must not be blank !" is shown (the message
  table's legacy wording) and the field is locked.
- Given I enter a value that cannot form a real calendar month (for example
  a month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is locked.
- Given I enter a valid year/month, then it is accepted and, on Accept, is
  passed to the class-list job as the printing period.

**Business Rules Covered:** BR-004, BR-005, BR-006 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** selection screen. "Printing YYYYMM..:" label at row 7, column 16
with the six-digit year/month field at row 7, column 35 (zero-suppressed
numeric).

---

## Epic 3: Narrowing the Scope

---

### US-004 | Narrow the Listing to One School or Store

**As a** school administration user,
**I want to** restrict the listing to one school/store -- or leave it at all
schools -- with search help,
**so that** the class list covers exactly the outlets I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the School/Store number at 0, then the listing covers all
  schools: the name position shows "ALL SCH " and the run is not restricted
  by school.
- Given I enter a school number that is not in the store master, then
  "School Selected does not exist !" is shown and the number field is
  locked.
- Given I enter a valid school number, then the store's name is displayed
  beside it and the number is carried into the accepted selection.
- Given I press Cmd 03, then the store search screen opens; a store I pick
  there is copied into the School/Store field and its name fetched;
  cancelling leaves my entry unchanged. Note: the school search continues
  through the full validation chain, so an otherwise-incomplete screen will
  first raise its validation messages.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-014 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** selection screen. "School/Store.....:" label at row 9, column
16; the school number field at row 9, column 35 (three-digit numeric,
zero-suppressed); the store name (40 characters) at row 9, column 39.

---

### US-005 | Narrow the Listing to One Course Unit

**As a** school administration user,
**I want to** optionally restrict the listing to one course unit of the
chosen certificate type -- with search help,
**so that** certificates can be produced for a single course unit when
needed.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Course Unit Code blank, then the listing covers every
  course unit of the chosen certificate type: the description position shows
  "ALL CRSE ". (The former rule requiring a course unit is commented out in
  the source.)
- Given I enter a course unit code that is not in the course unit master,
  then "Course Unit selected does not exist !" is shown and the field is
  locked.
- Given the course unit exists but belongs to a different certificate type,
  then "Course Unit Code not exist for Certificate Type !" is shown and the
  field is locked.
- Given the course unit matches the chosen certificate type, then its
  description is displayed beside the field and the code is carried into the
  accepted selection.
- Given I press Cmd 04, then the course unit search opens; a unit I pick is
  copied into the field and checked against the certificate type
  immediately; cancelling the search brings me back to the screen unchanged.

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** selection screen. "Course Unit Code.:" label at row 11, column
16; the eight-character course unit field at row 11, column 35; the course
unit description (40 characters, blue) at row 11, column 44.

---

## Epic 4: Accepting or Cancelling

---

### US-006 | Accept the Selection or Return Without Printing

**As a** school administration user,
**I want to** accept my selection to queue the class-list job, or return to
discard it,
**so that** I control whether the certificate class listing is produced.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the validation chain (certificate type, year/month, school, course
  unit, in that order) runs after every screen pass and any check fails,
  then the screen re-displays the relevant error with the affected field
  locked; Accept is processed only after a pass in which every check
  succeeds.
- Given every validation has passed and I press Cmd 07 (Accept Print), then
  the screen closes and the four selections (certificate type, printing
  year/month, school number, course unit code) are handed to the controller
  for job submission.
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and no temporary data is left behind (this module uses no
  working files).

**Business Rules Covered:** BR-014, BR-015 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** selection screen. Command labels: 'Cmd 01 = Return' (row 22 col
2), 'Cmd 07 = Accept Print' (row 23 col 2, red). The error line (row 20) is
highlighted and blinking; affected fields are shown reverse video and locked
until the error is cleared.

---

## Epic 5: Job Submission

---

### US-007 | Have the Class List Job Submitted and Announced Automatically

**As a** school administration user,
**I want to** have the accepted selection turned into a batch class-list
job automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SST546 is not staged; listing contents, layout and destination cannot be
documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program MENU16) and submits the batch class-list program
  SST546 on that queue, passing exactly four values: the certificate type,
  the printing year/month, the school number as text (0 = all) and the
  course unit code (blank = all).
- Given the job is submitted, then it runs immediately (no scheduling
  attributes are offered or used by this module).
- Given the job is submitted, then the submitted job appears under the name
  "SST536" although the program it runs is SST546 -- an as-coded naming
  mismatch flagged in Known Gaps.
- Given the job is submitted, then a confirmation message about the job is
  displayed (shared job-queue message program, reference 'SST546').
- Given the job runs, then it produces the class listing for the accepted
  criteria; the listing's content, layout, destination (spool or work file
  for the certificate-printing chain) and school scoping are Unable to
  determine from source code (SST546 not staged). Nothing in this module
  itself writes any data file.

**Business Rules Covered:** BR-016, BR-017, BR-018 (Business Rules Wiki,
section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SST546 is not in staging; listing content, layout, destination, and whether a work file is written for the certificate-printing jobs cannot be documented. | US-007 |
| No entry authorization | The controller calls no access-check program and the requester is not identified to the batch job (the internal-user-number slot is a constant zero, unused). | US-001, US-007 |
| Job name mismatch | The submitted job is named "SST536" while the program is SST546; job follow-up by name will mislead operators. As-coded. | US-007 |
| Store search is a placeholder | TBL009 is staged only as a 3-line placeholder; its search-screen behaviour is inferred from the call site. | US-004 |
| Legacy error wording | Message 01 says "Student YYYYMM From"; unused legacy messages 02/03 speak of "Student YYYYMM To" and "Payroll YYYYMM To"; message 09's check is commented out. | US-003, US-005 |
| Cmd 03 runs the full validation chain | A school search on an incomplete screen first raises validation messages (Cmd 04 does not behave this way). As-coded. | US-004 |
| Menu control record read at start | The menu control record is read once at start (its two same-named control lines fill the screen control lines); any other contribution is Unknown. | US-001 |
| Screen time field not fed | The program keeps its clock value in an internal field whose name does not match the screen's time position; no staged statement fills the displayed time. | US-001 |
| Display file declares a print portion | The display file includes a print portion that no output specification in the staged selection program references; the listing is produced by the batch program. | US-001 |
| Certificate chain siblings not referenced | The only program this module's source names for the actual listing is SST546; the sibling certificate-chain programs (S667/S668/S669) are not named in the staged source. | US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SST546** (the batch class-list program) so the
   end-to-end listing behaviour, destination and school scoping are known.
2. **Add an explicit access check** at entry (or an equivalent modern
   authorisation) and carry the requester's identity into the job.
3. **Align the job name with the program** (submit as SST546) so operators
   can find the job.
4. **Replace the shared utilities** (DATE10, DAT506, DAT507, SGM525, TBLF03,
   TBLF04, TBL009, SGM551, MENU16, MSGJOBQ) with native platform features.
5. **Clean the message table** (retire legacy messages 02/03, restate the
   "Student YYYYMM From" wording, resolve the commented-out course-unit
   mandatory rule).
6. **Wire up or remove the dead screen pieces** (unused print portion,
   never-fed time position, never-set field attributes, unused menu-control
   chain result).

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST545CL_List_of_Classes_for_Certificate\SST545FM.DSPF*

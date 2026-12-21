# School Web Courses Entry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the School Web Courses Entry module (S705, SWS556), written in plain
business language. Acceptance criteria are traceable to the staged source
(SWS556.RPG, SWS556CL.CLP, SWS556FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S705 -- School Web Courses Entry |
| Primary Program | SWS556 |
| Controller | SWS556CL (SGM580 gate: function 'SCH', minimum level 1, program 'SWS556') |
| Menu | Music School Administration -- menu option "School Web Courses Entry" |
| Access Level | SGM580-gated entry (no further in-program authority check in SWS556) |
| Source Files | 01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\ (SWS556.RPG, SWS556CL.CLP, SWS556FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and validation | US-001, US-005 |
| Epic 2: Finding and browsing courses | US-002, US-003, US-004 |
| Epic 3: Access control and exit | US-006, US-007 |

## How to Access This Module

From the Music School Administration menu, select the option "School Web Courses Entry".
The controller SWS556CL authorises the user through SGM580 (function 'SCH', minimum level
1); an unauthorised user sees no screen. The screen title reads "SWS556" with the subtitle
"School Web Courses Entry".

---

## Epic 1: Entry and validation

### US-001 | Choose the course code that will be published to the web for a new class opening

**As a** school administration user,
**I want** to enter a Course Code For Web and have the course number and description shown
back,
**so that** I can confirm I have picked the right course before accepting.

#### Acceptance Criteria

- The course code field accepts my entry; the course number and course description are
  output-only and filled by the program.
- On a valid code the course control file supplies the course number and description,
  which appear on the screen.
- On Accept (Cmd07) the flow calls the hand-off program SWS557 with my user number and the
  course code (its internals: Unable to determine from source code -- not staged).
- Source: SWS556.RPG lines 112-130 (validation), lines 132-139 (hand-off); SWS556FM.DSPF
  lines 48-58 (field layout).

### US-005 | Be blocked with clear reasons when the course code is blank or unknown

**As a** school administration user,
**I want** a specific message for each rejection reason,
**so that** I know what to fix.

#### Acceptance Criteria

- A blank course code shows "Course Code must not be blank !" in the red error line and
  highlights the course-code field for re-entry.
- A code that does not exist in the course control file shows "Course Code not exist !",
  clears the number/description, and highlights the course-code field.
- In both cases the screen re-displays; nothing is passed to the hand-off program.
- Source: SWS556.RPG lines 112-130; message table lines 148-149; SWS556FM.DSPF lines 45,
  52-55.

---

## Epic 2: Finding and browsing courses

### US-002 | Find a course code through the shared course search

**As a** school administration user,
**I want** Cmd02 to open the shared course search,
**so that** I can pick a course I cannot remember the code of.

#### Acceptance Criteria

- Cmd02 calls the shared course search SGM507 with the course-code and course-number fields
  by reference.
- When a course is selected there, the search returns the code and number, and the flow
  calls SWS557 with my user number and the selected code.
- When the search is abandoned without a pick (blank code), the screen simply re-displays.
- Source: SWS556.RPG lines 64-73.

### US-003 | View and pick from the published web courses enquiry

**As a** school administration user,
**I want** Cmd03 to open the web course enquiry,
**so that** I can see what is already published and pick from it.

#### Acceptance Criteria

- Cmd03 calls the web course enquiry SWS561 with my user number and the course-code field.
- When the enquiry returns a non-blank course code, the flow calls SWS557 with my user
  number and that code.
- When the code comes back blank, the screen re-displays with the current field values.
- Source: SWS556.RPG lines 79-86.

### US-004 | Browse the web course table one record at a time

**As a** school administration user,
**I want** the roll-up and roll-down keys to step through the web course table,
**so that** I can inspect each published course without typing codes.

#### Acceptance Criteria

- Each roll key reaches one record of the web course table (SGMWCH) and fills the course
  code, course number, and course description from it.
- The roll-up path wraps from the end of the file to the first record; the roll-down path
  wraps from the start to the last record.
- After each step the screen re-displays with the new record's values; no data is written.
- Source: SWS556.RPG lines 88-98 (roll-up with wrap), lines 100-110 (roll-down with wrap);
  SWS556FM.DSPF lines 9-10 (roll key indicators).

---

## Epic 3: Access control and exit

### US-006 | Be admitted only when authorised for the function

**As a** system owner,
**I want** entry gated by authorisation,
**so that** only users entitled to the function can choose web courses.

#### Acceptance Criteria

- The controller calls SGM580 with function 'SCH', minimum level 1, and program name
  'SWS556'; a non-'OK' cancel code ends the program before any screen.
- The program name passed matches the module's own name (no mismatch quirk).
- The hand-off program SWS557's own checks: Unable to determine from source code.
- Source: SWS556CL.CLP lines 20-29.

### US-007 | Return to the menu without choosing a course

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out before accepting.

#### Acceptance Criteria

- Cmd01 exits the program; no hand-off call is made and no data is written.
- Source: SWS556.RPG line 59 (Cmd01 to END), END tag lines 141-142.

---

## Known Gaps and Business Risks

- SWS557 (the hand-off target that performs the actual web-course maintenance) is NOT
  staged: its behaviour is "Unable to determine from source code."
- The web course table's physical file definition (SGMWCH) is not staged; only the three
  fields this program reads are known.
- The screen-text chain's fail indicator is set but never tested.
- The same fail indicator (99) serves both the screen-text chain and the course-code
  validation chain; the startup result is overwritten before it could be tested.
- Two work areas commented "Class End Date - YYYYMM" are declared but never used (template
  residue).

## Considerations for Modernisation

- Source SWS557 and the SGMWCH definition before migration; fix the untested screen-text
  chain and the reused validation indicator; remove the unused date work areas.

---

*End of SWS556 User Stories (Business View v2.0)*
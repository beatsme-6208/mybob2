# SGM669 -- School Operation Hours Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Module: S556 | Menu Name: School Operation Hours Enquiry | Program: SGM669
Built: December 2026 | Standard: Business View v2

**Note:** This module has no controller CLP; the menu calls SGM669 directly. All
stories are derived from the staged sources SGM669.RPG and SGM669FM.DSPF.

---

### US-001 | List Operation Hours Schedules by School

**As a** school administration user,
**I want to** list the operation hours schedules, optionally starting at a given
school,
**so that** I can see which opening and closing hour codes each school is running on
and from when.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("School Operation Hours Enquiry"): the "Start at School:" number
  field (default zero), the company-name line, and the schedule list are visible,
  with the date and time in the header.
- Given I enter a school number and press Enter (or the change key): the list is
  repositioned at that school and shows that school's company name above the list.
- Given no school number: the list starts at the first school in the file.
- Given a school number with no schedule: the list is empty (no detail records).
- Given each row: the school number, school name, opening code (yellow), closing
  code (blue), effective date, and end date (day-month-year) are shown.

### US-002 | Ignore Schedules That Have Already Ended

**As a** school administration user,
**I want** ended schedules to be hidden automatically,
**so that** the list reflects the schedules that are still in force.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a schedule with an end date that is set and earlier than the system date: it
  is not listed.
- Given a schedule with a blank (zero) end date, or an end date on/after the system
  date: it is listed.
- Given a listed schedule with a blank end date: the end-date column is empty.

### US-003 | Drill Down to Opening Hours Details

**As a** school administration user,
**I want** to open the opening hours details for a schedule,
**so that** I can see the actual opening times behind the opening code.

**Priority:** P0 -- Must Have | **Confidence:** High for the handoff; the popup
screens are documented under the Opening Hours Administration module (SGM548)

#### Acceptance Criteria

- Given a row with 'O' in the selection column and Enter pressed: the opening hours
  details program (SGM548) opens with that row's opening code.
- Given SGM548 returns: the selection mark is cleared and the list is redisplayed.

### US-004 | Drill Down to Closing Hours Details

**As a** school administration user,
**I want** to open the closing hours details for a schedule,
**so that** I can see the actual closing times behind the closing code.

**Priority:** P0 -- Must Have | **Confidence:** Low (SGM550 RPG not staged; popup
behaviour Unable to determine from source code)

#### Acceptance Criteria

- Given a row with 'C' in the selection column and Enter pressed: the closing hours
  details program (SGM550) is called with that row's closing code.
- Given SGM550 returns: the selection mark is cleared and the list is redisplayed.
- Given SGM550's screens and behaviour: Unable to determine from source code (RPG not
  staged; display file only).

### US-005 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (End): the module exits.
- Given the whole module: no database writes occur; it is read-only (the only update
  is clearing the on-screen selection mark).

---

*End of SGM669 User Stories.*

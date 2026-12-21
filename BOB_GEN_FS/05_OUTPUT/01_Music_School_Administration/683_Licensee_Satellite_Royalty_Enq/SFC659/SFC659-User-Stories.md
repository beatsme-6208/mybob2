# Licensee/Satellite Royalty % Enq

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee/
Satellite Royalty % Enq module (SFC659CL/SFC659) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Royalty % Enq (S683) |
| Primary Program | SFC659 (subfile enquiry) |
| Controller | SFC659CL |
| Course unit search | SGM551 (called on F3; source not staged) |
| Menu | Licensee/Satellite menu option S683 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- franchise (Licensee/Satellite) royalty receive percentages |
| Primary Users | Franchise administration / licensee liaison users (family siblings gate on the SCH user group; this module carries no in-program gate) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC659CL.CLP, SFC659.RPG, SFC659FM.DSPF (all staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Browsing royalty percentages | US-01, US-02 | Franchise input and the 13-row listing |
| E2 -- Trustworthy input | US-03, US-04 | Validation and course unit search |
| E3 -- Trust and safety | US-06 | Access-control note |
| E4 -- Way out and navigation | US-05 | Re-search, paging, clean exit |

---

## Epic E1 -- Browsing royalty percentages

### US-01 -- See the royalty receive percentage of a licensee/satellite outlet's course units

**As a** franchise administration user,
**I want to** enter the 3-digit Franchise ID (and optionally a Start-at-
Course-Unit) and press F2,
**so that** I can see the royalty receive percentage of the outlet's course
units, with the royalty period and audit fields on every row.

**Acceptance criteria**

1. With a valid franchise ID, F2 positions the data file at the
   (franchise, unit) point and loads up to 13 rows into the subfile; each
   row shows the course unit code, the royalty receive percentage (2
   decimal places), the royalty period start and end dates, and the
   creating and updating user and date.
2. A blank Start-at-Course-Unit starts the window at the franchise's first
   row; an entered unit starts it at that row (the field is a start
   position, not a filter).
3. (Known gap, acknowledged) The 13-row window is not franchise-bounded in
   the code: where fewer than 13 rows remain from the start point, it can
   carry into the next franchise's rows; the file key structure is not
   staged, so the extent is "Unable to determine from source code."
4. (Known gap, acknowledged) The first screen is pre-loaded from the top of
   the data file (searched with a zero franchise and a blank unit); a plain
   Enter does not re-run the search, so the pre-loaded rows stay until
   F2/F5/F3-found.

### US-02 -- See the royalty period and audit trail on each row

**As a** user,
**I want** each row to show the royalty period start and end dates and the
creating and updating user and date,
**so that** I can check when a percentage applies and who set or changed it.

**Acceptance criteria**

1. All four dates display as day/month/year (the file stores them as 8-digit
   year-month-day values; the program converts each to a display date before
   writing the row).
2. The percentage displays with 2 decimal places; the creating and updating
   columns show the 5-digit user number that created / last updated the row.
3. The row's course unit code shows in red at the left of the row; the
   selection column (X) precedes it.

---

## Epic E2 -- Trustworthy input

### US-03 -- Get precise, field-pointing error messages

**As a** user of the screen,
**I want** each input mistake to produce its own red message on line 21 and
highlight the offending field,
**so that** I can fix the exact problem instead of guessing.

**Acceptance criteria**

1. Blank (zero) Franchise ID: "Franchise/Licensee cannot be blank." (ID field
   highlighted).
2. Franchise ID not in the franchise master: "Franchise/Licensee does not
   exist,pls check." (spacing exactly as in the program; ID field
   highlighted, name field blanked).
3. Start-at-Course-Unit not blank and not in the course unit master: "Course
   Unit Code not found." (unit field highlighted).
4. After any error the screen redraws keeping everything I typed; messages
   and highlights clear on the next pass.
5. Validation runs on every key pass that reaches it, not only on F2.

### US-04 -- Locate a course unit with the search instead of typing it

**As a** user,
**I want** F3 (screen legend "Cmd 03 = Search Course Unit") to locate a
course unit for me,
**so that** I do not have to know the exact 8-character unit code.

**Acceptance criteria**

1. F3 opens the course unit search (SGM551) preloaded with the current
   Start-at-Course-Unit value as the search key.
2. Cancelling the search returns to the panel with nothing changed.
3. A found unit replaces the unit field, its number is echoed under the
   subfile header, and the subfile search re-runs from the new
   (franchise, unit) position.
4. (Known gap, acknowledged) The SGM551 source is not staged: the search
   popup's layout and selection rules are "Unable to determine from source
   code."; the call convention is documented from 20+ sibling programs that
   share the identical idiom.

---

## Epic E3 -- Trust and safety

### US-06 -- Access to this screen is controlled

**As a** security administrator,
**I want** access to the royalty percentage enquiry to be controlled,
**so that** franchise royalty data is visible only to staff who should see
it.

**Acceptance criteria**

1. (Known gap, acknowledged) The staged controller SFC659CL contains no
   authorization call of any kind (no SGM580, no GETUSR, no RTVUSRPRF):
   access is enforced by the calling menu and by IBM i object authority
   only.
2. (Known gap, acknowledged) This deviates from the family pattern: sibling
   controllers SFC753CL (S678), SFC746CL (S681) and SFC773CL (S682) all gate
   entry through SGM580 (user group 'SCH').
3. Beyond access there is no per-outlet entitlement: any franchise ID that
   exists in the master can be browsed once the screen is reached.

---

## Epic E4 -- Way out and navigation

### US-05 -- Re-run, page, and leave without side effects

**As a** user,
**I want** to re-run the search (F2), page the results (F5, legend "Roll
Keys to Page") and leave the screen (F1, legend "Cmd 01 = Return"),
**so that** I can browse the listing at my own pace and abandon it cleanly.

**Acceptance criteria**

1. F1 exits the screen at once -- even with invalid screen contents; nothing
   is written and no job is submitted anywhere (the module is read-only and
   never submits batch work).
2. F2 re-runs the search from the current (franchise, unit) position and
   displays the first page.
3. F5 is intended to page the results; (Known gap, acknowledged) the code
   runs the full re-search and then a second load batch, which can request
   more row slots than the subfile is sized for -- the exact screen outcome
   is "Unable to determine from source code."
4. F9 is enabled on the screen but unprogrammed: it re-displays the panel
   after validation, like a plain Enter.
5. F7 is not a function key on this screen (not declared on the control
   format).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-02, BR-03, BR-07, BR-16 | SFC659.RPG lines 38, 50-52, 63, 132-135, 183-256; SFC659FM.DSPF lines 37-38 |
| US-02 | BR-03 | SFC659.RPG lines 213-240; SFC659FM.DSPF lines 14-32 |
| US-03 | BR-04, BR-05, BR-13 | SFC659.RPG lines 79-107, 261-264; SFC659FM.DSPF lines 82-83, 91-92 |
| US-04 | BR-06 | SFC659.RPG lines 114-125; SFC659FM.DSPF line 108 |
| US-05 | BR-08, BR-09, BR-10, BR-11 | SFC659.RPG lines 65-75, 127-174; SFC659FM.DSPF lines 39-43, 102-107 |
| US-06 | BR-01, BR-09 | SFC659CL.CLP lines 1-16 (entire file) |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC659CL_LicenseeSatellite_Royalty_Enq*

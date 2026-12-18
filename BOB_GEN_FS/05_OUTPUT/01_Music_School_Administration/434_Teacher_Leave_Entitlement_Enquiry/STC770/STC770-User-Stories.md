# Teacher Leave Entitlement Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Leave
Entitlement Enquiry module (STC770CL/STC770) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | S434 -- Teacher Leave Entitlement Enquiry |
| Primary Program | STC770 |
| Controller | STC770CL |
| Menu | Music School Administration -- Teacher Leave area (exact menu option Unable to determine from source code) |
| Access Level | No in-program authorisation check (deviation from the family pattern); entry governed by the menu option and IBM i object authority |
| Source Files | STC770CL.CLP, STC770.RPG, STC770FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Teacher Leave Entitlement Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Browsing the Entitlement List | US-001, US-002, US-003, US-006 | Seeing and narrowing the list of entitlements |
| Epic 2: Inspecting One Entitlement | US-004 | The detail screen for a single record |
| Epic 3: Supporting Other Programs | US-005 | Returning a selected entitlement to a calling program |

---

## How to Access This Module

This module is accessed from the teacher leave area of the Music School Administration
menu. There is no in-program access check; the screen opens directly.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave area | (exact option Unable to determine from source code) | STC770CL |

---

## Epic 1: Browsing the Entitlement List

This epic covers how the user sees the entitlement list and narrows it down.

---

### US-001 | See the Entitlement List for a Leave Type Across All Teachers

**As a** school administration user,
**I want to** open the entitlement enquiry and immediately see the entitlement records
for the default leave type (MC) for every teacher,
**so that** I can check entitlement positions without knowing any teacher number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module from the menu: the list screen opens with no authorisation
  prompt, the leave type preset to "MC", no teacher and no year/month, and the list
  showing the first page of MC entitlement records.
- Each row shows: the teacher number (yellow) and name, the leave type (pink) and unit
  of measure (day/hour, yellow), the "Adjust" figure (green -- carried forward +
  adjustment + pre-allocated), the entitlement (pink), the utilised (blue), the pending
  (yellow), and the "Bal" figure (red -- currently the negative of the pending amount).
- The list shows 14 rows per page.

**Business Rules Covered:** BR-001 (menu mode defaults), BR-005 (paging), BR-007
(Adjust sum), BR-008 (Bal figure)

**Key Dependency:** Requires the teacher leave entitlement records to exist; teacher
names require the teacher master.

#### User Interface

**Screen:** Teacher Leave Entitlement Enquiry (green-screen title: '    Teacher Leave
Entitlement Enquiry   ', DDS record formats: SCRN1 control + SCRN2 subfile + SCRN3
footer). Entry line at rows 4-5: 'Start at Teacher Number:' (4,3) with the field at
(4,34), 'From Entitlement Start Yr/Mth:' (5,3) with the field at (5,34), 'and/or'
(5,43 green), 'Leave Type:' (5,51) with the field at (5,63).

---

### US-002 | Narrow the List by Entitlement Start Year/Month and/or Leave Type

**As a** school administration user,
**I want to** enter a "From Entitlement Start Yr/Mth" and/or a leave type,
**so that** I can focus on entitlements from a particular period or of a particular
leave type.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a start year/month and press Enter: the list shows entitlements whose
  start year/month is on or after the value I entered, for all teachers (the list
  continues into later year/months, it is not limited to the entered month), starting
  from the teacher number I gave (if any).
- Given I enter a leave type and press Enter: the list shows only entitlements of that
  leave type.
- Given I enter both: both filters apply ("and/or" as labelled on screen).
- Given I leave a filter blank: that filter is not applied.
- The year/month value is not validated: a wrong value simply produces an empty or
  partial list with no error message.
- Caveat (based on code analysis): with a year/month entered, if the list encounters
  an entitlement of a different leave type, the list load does not advance past that
  record and the session may appear frozen; the default menu listing (no year/month)
  is unaffected -- see Known Gaps.

**Business Rules Covered:** BR-003 (filters), BR-012 (no runtime validation), BR-015
(year/month-mode skip path)

**Key Dependency:** Depends on the entitlement records' start year/month and leave
type values.

#### User Interface

**Screen:** Main screen (DDS record formats: SCRN1/SCRN2). 'From Entitlement Start
Yr/Mth:' label at row 5 column 3, field at row 5 column 34 (YYYYMM edit, turquoise,
underlined; error-state highlight defined but unused). 'Leave Type:' label at row 5
column 51, field at row 5 column 63 (2 characters, white, underlined).

---

### US-003 | Find a Teacher's Entitlements by Search

**As a** school administration user,
**I want to** search for a teacher by name using the shared teacher search,
**so that** I can position the list at that teacher without memorising the number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02 (Search Teacher, pink at row 24 column 2): the common teacher
  search opens.
- Given I select a teacher: the list reloads positioned at that teacher (the
  year/month and leave type filters still apply).
- Given I cancel the search: the list is unchanged.

**Business Rules Covered:** BR-004 (Cmd02 search)

**Key Dependency:** Depends on the shared teacher search program (STC501) and the
teacher master.

#### User Interface

**Screen:** Main screen (DDS record format: SCRN1) with the footer prompt 'Cmd 02 =
Search Teacher' (pink, row 24 column 2). The search runs in a separate popup program.

---

### US-006 | Page Through a Long Entitlement List

**As a** school administration user,
**I want to** page through the list with the roll keys,
**so that** I can reach entitlement records beyond the first 14 rows.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the list has more than 14 rows: the roll-up key (Cmd03) loads the next page.
- The roll-up key is only enabled while more rows remain to be loaded.
- 'Roll Keys to Page' is shown in the footer (row 23 column 63).

**Business Rules Covered:** BR-005 (paging)

**Key Dependency:** None.

#### User Interface

**Screen:** Main screen (DDS record formats: SCRN1/SCRN2) with standard roll keys; the
subfile (15 rows including the control row) pages 14 records at a time.

---

## Epic 2: Inspecting One Entitlement

This epic covers the detail view of a single entitlement record.

---

### US-004 | View the Full Detail of One Entitlement Record

**As a** school administration user,
**I want to** mark a row with "I" and see the complete entitlement record,
**so that** I can verify the balance, the entitlement period, and who created/updated
it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type "I" in a row's selection column and press Enter: the detail screen
  opens for that record, showing: teacher number (pink) and name (yellow); teacher
  joined date (green) and quit date (red); leave type with unit-of-measure description
  (yellow, reverse image, labelled 'Day/Hour -'); entitlement from year/month "To"
  entitlement end year/month; carried forward (pink); pre-allocated (green);
  entitlement (blue); balance (pink); utilised (turquoise, underlined); "Bal Allow to
  Apply" (red -- balance + pre-allocated -- pending); pending (yellow, underlined);
  created date/time/by with the user's name (blue); updated date/time/by with the
  user's name (blue).
- The leave type description field is blank (the lookup is disabled in the current
  source).
- The two entitlement-period dates (row 9, "To" between them) are shown only when the
  entitlement history holds a record for the same teacher and leave type whose start
  and end year/months match the entitlement's start and end year/months (the match
  runs for all leave types; the "ML"-only restriction was removed in the 31088
  change).
- Cmd01 on the detail screen returns to the list (the program does not exit); the row
  keeps its detail selection cleared.
- If the row's record can no longer be found in the entitlement file: only the
  teacher number, start year/month and leave type are refreshed on the detail screen;
  the name, dates and amount fields are not re-populated.

**Business Rules Covered:** BR-006 (name resolution), BR-008 (balance figures),
BR-009 (detail screen), BR-010 (blank leave type description), BR-011 (period window
match)

**Key Dependency:** Depends on the teacher master (name, joined/quit dates) and the
school user master (audit user names).

#### User Interface

**Screen:** Detail screen (DDS record format: SCRN4, screen id 'STC770-2' at row 1
column 4, title '   Teacher Leave Entitlement Enquiry    ' reverse image). The audit
lines are at rows 18-19; the entitlement period dates (indicator 62) would appear at
row 9 columns 48-70.

---

## Epic 3: Supporting Other Programs

This epic covers the module's role as a selection screen for other programs.

---

### US-005 | Select an Entitlement Record for the Calling Program

**As a** user of another program that calls the entitlement enquiry with a specific
teacher,
**I want to** see that teacher's entitlement records and mark one with "X",
**so that** the calling program receives the teacher number, entitlement start
year/month, and leave type of my choice.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module was called with a teacher number other than 99999: the footer shows
  'X - Select Rec' (blue, row 24 column 32) in addition to 'Sel: I - View Details'.
- Given I mark a row "X" and press Enter: the program ends and returns the row's
  teacher number, entitlement start year/month, and leave type to the calling program.
- Given I press Cmd01 without selecting: the program ends and the calling program
  receives the parameters it passed in.
- Given the module is open in menu mode: the "X" prompt is not shown and an "X" mark
  is cleared on the next refresh (selection is not available).

**Business Rules Covered:** BR-002 (selection mode), BR-013 (X only in selection mode)

**Key Dependency:** The calling program must pass the teacher number and read back the
entry parameters.

#### User Interface

**Screen:** Main screen (DDS record formats: SCRN1/SCRN2/SCRN3) -- the selection column
at row 8 column 2 of each subfile row; the 'X - Select Rec' prompt appears in the
footer only in selection mode.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authorisation gate | The module has no in-program access check and no school scoping; every user who can reach the menu option can see all teachers' entitlement data. Whether this is intentional is unknown from the source. | US-001 |
| No filter validation | The "From Entitlement Start Yr/Mth" field is not validated (checks commented out); wrong values give an empty list, not an error. | US-002 |
| Misleading "Bal" column | The list "Bal" column shows the negative of the pending amount (since the 31088 change); the real balance is only on the detail screen. | US-001, US-004 |
| Leave type description missing | The detail screen's leave type description is always blank (lookup disabled 31088); users see the code only. | US-004 |
| Entitlement period dates are conditional | The two period dates on the detail screen appear only when a matching entitlement-history record exists; the match now runs for all leave types (31088 removed the ML restriction). | US-004 |
| Freeze risk in year/month mode | Based on code analysis: with a year/month entered, a different leave type encountered in the list stalls the list load (the skip path does not re-read); the session may appear frozen. Default menu listing unaffected. | US-002 |
| Staged source does not compile as staged | The 13055 commenting-out of the year/month validation left an active IF without its ENDIF; the last-compiled program's exact behaviour is undocumented for the period after that change. | All |
| Physical file sources missing | STCETL/STCETLL1/STCETLL3/STCMLH definitions are not staged; key structures are documented from usage only. | US-001, US-002, US-004 |

---

## Considerations for Modernisation

1. **Add (or justify) an authorisation gate.** Align with the family pattern or
   document the business reason for open access.

2. **Validate the year/month filter.** A format check at minimum would replace the
   silent empty-list behaviour; otherwise remove the three dead error messages.

3. **Relabel or recompute the list "Bal" column** so it cannot be misread as a
   balance.

4. **Restore the leave type description** on the detail screen (the table is already
   open).

5. **Verify the entitlement period display** (the history match now runs for all
   leave types; confirm the display is intended and the history data is maintained).

6. **Fix the year/month-mode skip path** so a non-matching leave type advances the
   list instead of stalling it.

7. **Repair the unbalanced IF** left by the 13055 validation change so the member
   compiles as staged.

8. **Clean up the commented-out code** (13055/13005 validation and list reads, 14096
   default YM, 20098 balance variant, 31088 STCLVT lookup and ML test).

---

*Document standard: Business View v2 | Source session: December 2026*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\*

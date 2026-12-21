# Add Web Schedule From Class List

## User Stories (Business View)

> Module S707 - Program SWS564 - Batch 11 (S601-S765)
> Reverse-engineered from staged source only. No AS/400 access was used.

---

## About This Document

These user stories describe the module in Business View terms. Every story and
acceptance criterion is traceable to the staged source (SWS564.RPG, SWS564FM.DSPF).
Where behaviour is not provable from the staged source, the text says
"Unable to determine from source code."

---

## Metadata

| Item | Value |
|---|---|
| Module | S707 - Add Web Schedule From Class List |
| Program | SWS564 (OPM RPG, interactive) |
| Display file | SWS564FM (screens SCRN0 date entry, SCRN1/SCRN2 candidate subfile, SCRN3 legend, SCRN4 key picker) |
| Source Files | SWS564.RPG (1,113 lines), SWS564FM.DSPF (276 lines) |
| Source Folder | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\ |
| Output file | WMT Class Schedule (SGMWSD) - the only file written |
| Batch jobs | None - no job submission anywhere in the program |
| CLP wrapper | None staged (rule 10.4) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: Date Window Entry | US-002 |
| Epic 3: Candidate Class Search | US-003, US-004 |
| Epic 4: Selection and Review | US-005 |
| Epic 5: Accept and Load | US-006, US-007 |

---

## How to Access This Module

Menu function S707 calls the program directly. There is no CLP wrapper and no
program-level authentication step in the staged source. Access in practice is
enforced by the calling menu and by IBM i object authority. The first screen is the
date entry screen.

---

## Epic 1: Module Access

### US-001 | Open the module from the menu

As a school administration user, I want to open "Add Web Schedule From Class List"
from the menu, so that I can publish existing classes onto the web schedule in one
batch.

Acceptance criteria:

- The menu option S707 starts the program directly; there is no CLP wrapper and no
  program-level authentication step in the staged source.
- The first screen shows the two date fields (Date Publish To Web, Date Remove From
  Web) with the command-key bar; Cmd01 (Return) exits the module.
- The user's internal user number is resolved from the signed-on profile through the
  menu preference file; it is used for the audit trail of every written record.
- At start-up the mode-1 school search field is pre-filled from the user's school
  access record (the school access logical is chained by the user's key; a miss
  leaves the field empty).
- The screen header control record is loaded at start-up. (The program does not test
  whether that record was found; the effect of a missing control record is
  "Unable to determine from source code.")

## Epic 2: Date Window Entry

### US-002 | Enter the publish window dates

As a school administration user, I want to specify the period during which classes
will appear on the web, so that the schedule records carry correct publish and
remove dates.

Acceptance criteria:

- Date Publish To Web: required ("Date Publish To Web must not be blank !" if
  blank); must be a valid calendar date ("Invalid Date keyed in !" otherwise); must
  pass the year-range check (the helper supplies its own message text); must not be
  earlier than the system date ("Date Publish To Web cannot be EARLIER than system
  date." otherwise).
- Date Remove From Web: required ("Date Remove From Web must not be blank !" if
  blank); must be a valid calendar date ("Invalid Date keyed in !" otherwise); must
  pass the year-range check (the helper supplies its own message text); must not be
  earlier than the publish date ("Date Remove From Web cannot be EARLIER than Date
  Publish !" otherwise).
- If any check fails, the screen is redisplayed with the error and nothing further
  is processed.
- Cmd01 on this screen ends the program without publishing anything.
- On acceptance (Cmd07) with valid dates, the candidate list is built and shown.

## Epic 3: Candidate Class Search

### US-003 | Search candidate classes by school, course, unit, month and day

As a school administration user, I want to find classes using school number,
course, course unit, year/month and day of week, so that I can build a targeted
candidate list.

Acceptance criteria:

- Search mode 1 (default) offers: school number, course, course unit, year/month,
  and day of week.
- School number: must exist in the school master ("Please enter valid school
  number." otherwise); during the candidate scan, schools the user is not authorised
  for are skipped silently (no message).
- Course: chosen through the course selector popup (Cmd06, the existing web-course
  enquiry program); must resolve to a course ("Please enter valid course."
  otherwise).
- Course unit: chosen through the unit selector popup (Cmd03); must resolve to a
  course unit ("Please enter valid course unit." otherwise). The unit selector
  program itself was not found in the staged sources; its popup behaviour is
  "Unable to determine from source code."
- School selector popup: Cmd02 opens the school selector (the selector program is a
  staged placeholder; its behaviour is "Unable to determine from source code.").
- Year/month: if entered it must be a valid month ("Please enter valid month."
  otherwise) and must not be earlier than the current system month ("Yr/Month must
  be greater than system month." otherwise). The candidate window starts at the
  entered month and extends 30 days forward.
- Day of week: optional; entering the question-mark key opens the day-code popup;
  the chosen code is validated ("Please enter valid day code." if invalid).
- Cmd04 opens the key-picker screen. The school search field is pre-filled at
  start-up from the user's school access record; the picker screen itself shows
  two key rows that the program never populates, and its selection column accepts
  only E/R per the display file while the program tests for X - as written the
  picker cannot set a selection (see Known Gaps).
- Cmd05 switches to search mode 2 (School / Class Number) and back; the screen
  legend labels the two modes as search options 01 and 02.
- In mode 2 the user keys school number and class number directly. Known defect: a
  failed school check in mode 2 shows the course-unit message ("Please enter valid
  course unit.") instead of the school message.
- The candidate list is displayed as a paged subfile (9 lines per page) showing:
  selection mark, school number, class number, course unit short name, class actual
  start date, day, start time, studio figures, teacher name, and class size /
  current / reserved counts.

### US-004 | Have unsuitable classes filtered out automatically

As a school administration user, I want classes that cannot go on the web to be
excluded from the candidate list, so that I only see viable options.

Acceptance criteria:

- Excluded: classes whose status is deleted, or whose class type is not normal.
- Excluded: classes whose actual start date is not after the publish date, or is
  before the remove date (the lower bound against the remove date was added by the
  240524 change).
- Excluded: classes that cannot be matched to a class master record, a course unit
  master record, or a school master record.
- Excluded: course units that are not valid web units - the unit must have web
  course detail spanning the system date (the web course files were not staged; the
  internal structure is "Unable to determine from source code.").
- Excluded: classes already on the web - a matching existing web schedule row with a
  date on or after the system date removes the class from the candidate list.
- Excluded: classes in a school the user is not authorised for (authority check,
  silent exclusion).
- Schedule-row selection: the class subject schedule row shown for the class is the
  one spanning the class actual start date; rows ending before the start are
  skipped unless open-ended; rows with equal start and end dates are skipped; if no
  forward match is found the search walks backward; when a day of week is specified
  the row must also carry that day code.

## Epic 4: Selection and Review

### US-005 | Select classes and review class information

As a school administration user, I want to mark classes for publishing and to look
at class details before committing, so that I publish only what I intend.

Acceptance criteria:

- Each subfile row carries a selection mark field where the user can type an action
  code.
- Marking a row with the info code and moving on opens the class-info popup for
  that row's class on the next screen pass (the class-info program is staged and
  available).
- Marking a row with the cross code queues it for loading; queued rows are
  collected while the user keeps browsing.
- Cmd01 (Return) exits the module without writing anything.

## Epic 5: Accept and Load

### US-006 | Accept and write the web schedule records

As a school administration user, I want to press the proceed key so that every
queued class is published with the correct fee and GST rate.

Acceptance criteria:

- Cmd07 processes all queued rows one by one.
- The load path performs no further authority check: authority is enforced at
  search time (visible error) and during the candidate scan (silent skip), so
  queued rows have already passed it.
- Fee resolution: a store-specific fee for the unit is sought first, where the class
  actual start date falls inside the fee's validity window and the peak-season flag
  matches; failing that, the all-store fee (quarter zero) is used. The course fee is
  the sum of tuition, facility, miscellaneous, and assessment amounts.
- A computed fee of zero means the row is silently skipped - no record is written
  and no message is shown.
- GST resolution: the current date is read from the current-date file, the tax
  option entry 7503 supplies the GST version code, and the GST service returns the
  rate that applies on the schedule date.
- Each accepted row writes one WMT Class Schedule record carrying: schedule month
  (current year), fixed school ID value 1, school number and name, course unit,
  schedule date = class actual start date, day, start and end times, computed fee,
  GST rate, school type value 1, record status "active", the publish and remove
  dates as keyed, the class number (added by the 051223 change), the unit code, and
  the audit trail (user number, date, time).
- Rows that fail silently (zero fee) do not stop the batch; processing continues
  with the next queued row.

### US-007 | Load a second batch with a new date window

As a school administration user, I want to return to the date screen after a load,
so that I can publish another batch without leaving the module.

Acceptance criteria:

- After the queued rows are processed the list is cleared and the date entry screen
  is shown again.
- The user can key a new publish window and repeat the search and load cycle as
  often as needed.
- Cmd01 (Return) exits the module from any screen.

---

## Known Gaps and Business Risks

1. **No CLP staged.** Any menu-level or controller behaviour around S707 is
   "Unable to determine from source code."
2. **Unit selector not found.** The Cmd03 popup program (SWS562) is absent from the
   staged sources; its behaviour is "Unable to determine from source code."
3. **Web course files not staged.** The web course validity check and the
   duplicate-web-schedule check rely on file definitions that were not staged; their
   internal structure is "Unable to determine from source code." Only the business
   effect is documented.
4. **Placeholder helpers.** The school selector and the year-range check are staged
   as placeholders (marked SAVED on the source system); their internals are not
   documented here.
5. **Mode-2 message defect.** A failed school check in the School/Class Number
   search mode shows the course-unit message text (copy-paste defect in source).
6. **Silent skips.** Unauthorised schools and zero-fee rows disappear from the
   batch without user feedback.
7. **Key picker anomaly.** The Cmd04 picker never shows populated key rows, and its
   selection column (E/R per the display file) conflicts with the program's X test;
   as written it cannot set a selection (see US-003).

---

## Considerations for Modernisation

1. Surface skipped rows with a reason summary after each accept (authority, fee).
2. Unify the silent scan-time authority check with the visible load-time check.
3. Replace the two-mode search and the key-picker screen with a single filterable
   grid.
4. Move the fixed message table to a message file and remove the unused messages.
5. Consolidate the date validation helpers into one service.

---

## Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | 2026-12-21 | Business View v2; generated from staged source SWS564.RPG (1,113 lines) and SWS564FM.DSPF (276 lines), S707 batch. |

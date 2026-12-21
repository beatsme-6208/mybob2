# School Web Course Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki records the business rules enforced by the School Web Course Enquiry module
(S No 709, called program SWS561CL). The module lets an authorised school user list the
school web course schedules, filter them by a starting course code and by an
Active / Inactive / All status choice, and either pick a course (X) or open the course
details enquiry (I) for a listed row.

Every rule below is traceable to the staged source files listed in the metadata table.
Where the staged source cannot prove a behaviour, the rule says exactly:
"Unable to determine from source code."

| Item | Value |
|---|---|
| Module | School Web Course Enquiry (S No 709) |
| Primary program | SWS561 (RPG OPM) |
| Controller | SWS561CL (CL) |
| Display file | SWS561FM (SCRN1 control / SCRN2 subfile / SCRN3 key legend) |
| Source folder | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |
| Source line counts | SWS561.RPG 247 lines (95 commented), SWS561CL.CLP 26 lines, SWS561FM.DSPF 104 lines |

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

The School Web Course Enquiry module is the enquiry side of the school web schedule
family. A school web course record holds a course code, a description, and an opening
date / closing date pair that defines the window during which the course is offered on
the web. The module lists those records in course-code order, starting from a user
chosen course code, and lets the user narrow the list by "status" -- where the status
choice is interpreted through the schedule window against today's date (see BR-007,
BR-008, BR-009) rather than through a stored per-record flag.

| Program | Type | Purpose |
|---|---|---|
| SWS561CL | CL controller | Runs the school user authority check, then calls the enquiry program with the user number and an initial course code variable |
| SWS561 | RPG OPM | Interactive subfile enquiry: selection screen, course-code and status validation, web course list, X / I row actions |
| SWS561FM | DDS display file | SCRN1 (selection screen + subfile control), SCRN2 (subfile row), SCRN3 (command key legend and error line) |

The module is read-only: it updates no master file. The only write-back is the selected
course code returned to the controller's working variable (BR-014).

## 2. How to Access This Module

This module is offered as menu option "School Web Course Enquiry" (S No 709) in the
Music School Administration menu. Entry is protected by the standard school-user access
check (user group 'SCH', minimum access level 1, program name 'SWS561'); a user who
fails the check never sees the screen. All work runs in the same interactive job: no
batch job is submitted and no job-queue announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 709) | (option number not confirmed from source) | SWS561CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SWS561-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Enquiry After the Access Check Passes | P0 | BR-001, BR-002, BR-003 |
| US-002 | List Web Courses From a Start Course Code | P0 | BR-004, BR-012 |
| US-003 | Filter the List by Active, Inactive or All | P0 | BR-006, BR-007, BR-008, BR-009 |
| US-004 | Confirm the Start Course Code Against the Course Master | P1 | BR-005 |
| US-005 | Select a Listed Course With X | P0 | BR-013, BR-014 |
| US-006 | Open the Details Enquiry With I | P0 | BR-013, BR-015 |
| US-007 | See a Clear Error Message and Correct the Locked Field | P1 | BR-005, BR-006, BR-013, BR-017 |
| US-008 | Leave the Module With Cmd 01 (Return) | P1 | BR-016 |

## 4. Business Rules

### BR-001: Access is gated by the school user authority check

The controller obtains the signed-on user ID, calls the school user authority program
(SGM580) with access type 'SCH', minimum level 1 and program name 'SWS561', and ends
the program silently (return to menu) unless the check returns 'OK'. The enquiry
program is only ever reached by an authorised user.

Source: SWS561CL.CLP lines 17-20 (RTVUSRPRF; CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL VALUE(1) ... 'SWS561' ...); IF &CANCOD *NE 'OK' THEN(GOTO CMDLBL(END))).

### BR-002: The controller hands over the user number and a blank initial course code

After the authority check passes, the controller calls the enquiry program with the
user number and an 8-character course code variable. That variable is declared without
an initial value; per CL language rules a character variable declared without a value
is blank, so the enquiry starts from the first course. After the program returns, the
controller ends the program without acting on the returned values.

Source: SWS561CL.CLP lines 4 (DCL &CRSEC LEN(8), no VALUE), 24 (CALL PGM(SWS561) PARM(&INNBR &CRSEC)), 26 (END: ENDPGM with no further use of the variables).

### BR-003: The enquiry starts with today's date and the Active status filter

On start, the module obtains the current system date with century (DAT508) and converts
it to the internal year-month-day numeric form used by all date comparisons (DAT507).
The course status filter is preset to 'A' (Active), so the first listing shows only web
courses whose schedule window covers today. The first listing page is loaded before the
screen is shown.

Source: SWS561.RPG lines 35-36 (CALL DAT508), 38-43 (working date initialised to zero then filled by DAT507 DMY to YMD), 49 (MOVEL 'A' STS), 50 (EXSR NEWOPT before first display).

### BR-004: The list loads from the start course code; blank starts at the first course

The web course records are read in course-code order from the position of the entered
"Start From Course Code.". If the field is blank, the read starts at the lowest course
code in the web course file (effectively the first course). The list therefore behaves
as a "from here" listing, not a free-text search.

Source: SWS561.RPG lines 157-161 (SETLL on SGMWCH by course code, or at low values when blank).

### BR-005: A non-blank start course code must exist in the course code master

When a start course code is entered, the module checks it against the course code
master and, on success, shows the course description beside the field as confirmation.
If the course code does not exist, the description is cleared, the error "Course Code
is not exists !" is shown, and the course code field is locked until corrected. (A
blank start course code is allowed; the former "must not be blank" check is commented
out -- see Known Gaps.)

Source: SWS561.RPG lines 70-81 (CHAIN SGMCCTL1; not found: clear description, error 3, lock field); commented-out lines 64-68 (former blank check).

### BR-006: The status choice is limited to Active, Inactive or blank

The course status selection must be 'A' (Active), 'I' (Inactive) or blank (all
records). Any other value shows the error "Status must be 'A'-Active, 'I'-Inactive or
Blank for all." and locks the status field until corrected.

Source: SWS561.RPG lines 83-89 (status not 'A' and not 'I' and not blank: error 4, lock field).

### BR-007: The Active filter shows web courses whose schedule window covers today

When the status filter is 'A', a web course row is included only when its opening date
is on or before today AND its closing date is on or after today, or the record carries
no closing date (zero). Records whose window has already closed, and records that have
not started yet, are excluded from the Active listing.

Source: SWS561.RPG lines 190-196 (skip record when closing date is earlier than today and not zero, or opening date is later than today).

### BR-008: The Inactive filter shows web courses whose window does NOT cover today

When the status filter is 'I', a web course row is included only when its schedule
window does not cover today: the course has ended (closing date before today), or it
has not started yet (opening date after today), including future courses with no
closing date. Records whose window currently covers today are excluded from the
Inactive listing.

Source: SWS561.RPG lines 198-205 (skip record when opening date is on or before today and closing date is on or after today, or opening date is on or before today and closing date is zero).

### BR-009: A blank status choice lists every record without window filtering

When the status field is blank, neither date-window test is applied and all web course
records from the start course code to the end of the file are listed, including expired
and not-yet-started courses.

Source: SWS561.RPG lines 190-205 (both window tests are entered only when the status is 'A' or 'I').

### BR-010: Each row shows the course code, description and formatted dates

Each subfile row shows the selection marker, the web course code, the 40-character
course description, the opening date and the closing date. The stored dates are
8-digit year-month-day numbers; the module converts both to day/month/year display
form before the row is shown.

Source: SWS561.RPG lines 207-223 (DAT507 YMD to DMY for opening and closing display dates; course code and description copied to the row); SWS561FM.DSPF lines 14-23 (row fields: selection, course code, opening date, closing date, description).

### BR-011: The loader has no active page-size limit; it reads to the end of the file

The list loader reads web course records sequentially from the start position and
writes every accepted record to the subfile until the end of the file. The original
bounded read loop (up to 99 records per load) and its loop terminator are commented
out, and no other page-size guard is active. The subfile holds 14 rows. What happens
to rows beyond the subfile capacity in this configuration is Unable to determine from
source code.

Source: SWS561.RPG lines 173 and 232 (bounded loop and its terminator commented out), 177-233 (unbounded read-to-end loop); SWS561FM.DSPF line 33 (SFLSIZ 14).

### BR-012: Changing the search criteria reloads the list

Pressing Enter after changing the start course code and/or the status choice re-runs
the validation chain and, if it passes, reloads the web course list from the new start
position. The status choice also changes which records pass the date-window test
(BR-007 to BR-009).

Source: SWS561FM.DSPF line 37 (CHANGE(02)); SWS561.RPG lines 96-99 (change detected: re-run loader, redisplay).

### BR-013: A row selection is valid only as X or I

The selection marker on a listed row must be blank, X (select record) or I (details
enquiry). Any other character is rejected: the error "Please select by 'X' only !" is
shown and the offending row is highlighted so it can be corrected. The command legend
on screen reads "X = Select Record" and "I = Details Enquiry".

Source: SWS561.RPG lines 108-116 (marker not blank, not X, not I: error 1, highlight row, redisplay); SWS561FM.DSPF lines 100 and 103 (legend text).

### BR-014: X selection ends the module with the selected course code

When a row is marked X, the selected web course code is written back into the
controller's course code variable and the program ends, returning to the menu. The
controller does nothing further with the returned value (it simply ends), so the
visible effect is that the enquiry finishes with that course held in the controller's
working variable.

Source: SWS561.RPG lines 118-122 (marker X: copy row course code into the parameter variable, go to exit); SWS561CL.CLP lines 24-26 (no further use of the returned value, ENDPGM).

### BR-015: I selection opens the course details enquiry

When a row is marked I, the module calls the details enquiry program (SWS584), passing
the user number, the selected web course code and the current status choice. After the
call returns, the selection marker on that row is cleared and the listing is
redisplayed from the top. The behaviour of the details enquiry itself is Unable to
determine from source code (SWS584 is not staged).

Source: SWS561.RPG lines 124-132 (marker I: CALL SWS584 with user number, row course code and status; clear marker; update row; redisplay).

### BR-016: Cmd 01 (Return) ends the module at any time

Pressing Cmd 01 (F1, Return) at any point ends the module and returns to the menu. The
screen legend explicitly advertises "Cmd 01 = Return".

Source: SWS561.RPG lines 59-62 (house idiom: KA DO -> clear start course code -> go to exit; same Cmd 01 handler pattern as SST957.RPG lines 82-86, commented there as "Cmd 01 = Return"); SWS561FM.DSPF line 98 (legend "Cmd 01 = Return").

### BR-017: Errors are shown on a red message line with the offending field locked

Errors are displayed on a red message line on the selection screen. Each redisplay
clears the previous error text and re-validates; the field that failed (course code or
status) is highlighted and locked until its value is corrected, and the row that
carried an invalid selection marker is highlighted.

Source: SWS561.RPG lines 56-57 (error indicators and message text cleared on each redisplay); SWS561.RPG E-spec line 20 with messages at lines 244-247 (ERR 1 20 70); SWS561FM.DSPF lines 19-20, 77-78, 85-87 (field highlight and lock attributes), 102 (red error line).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School Web Course Enquiry] --> B{School user check: group SCH, level 1, program SWS561}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Call enquiry with user number and blank course code]
    D --> E[Load screen header, get today's date, preset status to Active]
    E --> F[Load web course rows from start course code, apply status window test]
    F --> G[Show selection screen: start course code, status, course list]
    G --> H{User action}
    H -- Cmd 01 Return --> I[End module, return to menu]
    H -- Change course code or status, Enter --> J{Validate: code exists, status A or I or blank}
    J -- invalid --> G
    J -- valid --> F
    H -- Row marked X --> K[Write selected course code back to controller, end module]
    H -- Row marked I --> L[Call details enquiry SWS584, clear marker, redisplay list]
    L --> G
    K --> M[Done]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Start course code must exist in the course code master (when not blank) | Start From Course Code | "Course Code is not exists !" shown; description cleared; field locked; list not reloaded |
| Course status must be A, I or blank | Course Status | "Status must be 'A'-Active, 'I'-Inactive or Blank for all." shown; field locked; list not reloaded |
| Row selection marker must be blank, X or I | Sel marker on a listed row | "Please select by 'X' only !" shown; offending row highlighted |
| Blank start course code is allowed (legacy "must not be blank" check commented out) | Start From Course Code | No error; list starts at the first course. The legacy message "Course Code must not be blank !" is defined but never shown |

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| School Web Course | SGMWCH | Read sequentially from the start course code; supplies course code, description, opening date, closing date, status, sequence number for each listed row |
| Course Code Master | SGMCCTL1 | Chained (read) to verify the entered start course code and to display its description |
| Screen Header Control | MENUCTL | Chained once at start to fill the standard screen header; not found case is not tested (see Known Gaps) |

No entity is updated by this module.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority level check (called by the controller with 'SCH', level 1, 'SWS561') | Available (CTLSRC, staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT508 | Current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD for the working date; YMD to DMY for row display) | Available (CTLSRC) |
| SWS584 | Course details enquiry (called on I selection with user number, course code, status) | Not found |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SGMWCH | School web course schedule records (read-only, keyed sequential access) | Not found (file definition not staged; fields inferred from usage) |
| SGMCCTL1 | Course code master (read-only, keyed) | Not found (file definition not staged; fields inferred from usage) |
| MENUCTL | Screen header control record | Available (CTLSRC) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user authority check: group 'SCH', minimum level 1, program 'SWS561' | Performed in the controller (SGM580); failure ends the run silently with no message |
| List web courses | Same as above | No per-record or per-school restriction visible in the staged source |
| Select a course (X) or open details (I) | Same as above | No additional check in the staged source |

Risk note: the authority check is performed once in the controller before the enquiry
program starts; the enquiry program itself performs no further security check. The
program name passed to the authority check is the module's own name ('SWS561'), with
no cross-name quirk.

## 10. Error Messages

All messages are displayed on the red message line (screen position line 21, column 8).

| Message (verbatim from source) | When Shown |
|---|---|
| Please select by 'X' only ! | A listed row carries a selection marker that is not blank, X or I |
| Course Code must not be blank ! | Defined in the source but never displayed -- the validation that would show it is commented out (see Known Gaps) |
| Course Code is not exists ! | The entered start course code is not found in the course code master |
| Status must be 'A'-Active, 'I'-Inactive or Blank for all. | The course status selection is something other than A, I or blank |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Details enquiry not staged | The program opened by the I selection (SWS584) is not in the staged source; its screen and rules are Unable to determine from source code | US-006 |
| No active page-size limit | The loader reads web course records to the end of the file; the 99-row bounded loop is commented out. With a broad filter (blank status) the 14-row subfile may receive far more rows than it holds; behaviour on overflow is Unable to determine from source code | US-002, US-003 |
| Screen header chain failure unhandled | If the screen header control record cannot be chained at start, the program continues without reporting the failure (house pattern shared with sibling modules) | US-001 |
| Dead error message | "Course Code must not be blank !" is defined but unused after its validation was commented out; a blank start course code is now valid | US-002, US-004 |
| Unhandled Cmd 09 | The display file enables Cmd 09 (F9) on the selection screen, but the program contains no handler for it; its effect is Unable to determine from source code | US-007 |
| File definitions not staged | SGMWCH and SGMCCTL1 physical file definitions are not staged; key layout and complete field lists are inferred from program usage only | US-002 |
| Controller discards the X selection | The controller receives the selected course code back but ends the program without using it; any downstream use of that value is Unable to determine from source code | US-005 |
| Status semantics are window-based | "Active" and "Inactive" are computed from the schedule window versus today, not from a stored flag; a stored status field on the web course record exists in the source but is only referenced in commented-out code | US-003 |
| Staging artifact | 14 high bytes (change-mark bytes) occur in the sequence-number area of the staged RPG file; they carry no business meaning | All |

## 12. Considerations for Modernisation

1. Replace the indicator-driven main loop and GOTO-based flow with structured
   navigation (per-action handlers) so that dead or commented-out branches cannot be
   mistaken for live logic.
2. Adopt native date data types and eliminate the 8-digit numeric dates and the
   DAT507 / DAT508 conversion calls.
3. Restore an explicit page-size guard (or standard subfile paging) in the loader; the
   commented-out 99-row loop shows the original design intent.
4. Remove dead code: the commented-out blank-course-code check, the unused error
   message 2, the unhandled Cmd 09 command, and the unused course-number working
   fields.
5. Handle the screen header chain failure explicitly (the not-found case is currently
   ignored).
6. Either give the controller a purpose for the X-selection return value or drop the
   parameter hand-back.
7. Clarify the Active / Inactive semantics: if a stored status flag on the web course
   record is meant to drive the filter, re-enable and document it; otherwise document
   the window-based definition as the business rule.
8. Re-stage or obtain the SWS584 details-enquiry source and the SGMWCH / SGMCCTL1 file
   definitions before refactoring the hand-off or the list loading.

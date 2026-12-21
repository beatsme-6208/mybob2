# Class Web Schedule TO UPLOAD Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the "Class Web Schedule TO UPLOAD Enq" module (S No 710, primary program SWS580) of the Yamaha Music (Asia) Music School Administration System. It is written in Business View v2 style: the menu name is used as the title, and the text stays in plain business language -- no RPG field names, indicator numbers or opcode names appear in the prose. Source evidence lines may cite file and line references.

Source basis (all staged locally, no AS/400 connection used):

- `01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580.RPG` -- 461 lines; column-7 audit ground truth: 118 comment lines, 0 commented-out code lines. A change marker in the sequence-number area with a blank column 7 marks ACTIVE code.
- `01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580FM.DSPF` -- display file (search/control screen, result subfile, command/error overlay).
- No CLP controller is staged for this module. The menu calls the RPG program directly; per the batch rule for no-CLP-wrapper modules, the CLP/controller behaviour is "Unable to determine from source code" and access is enforced by the calling menu and IBM i object authority.

Every statement below is traceable to staged source. Where the source cannot prove something, the document says exactly: "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Security and Authorization
8. Data Entities
9. Error Messages
10. External Interfaces
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

This module is an online, read-only enquiry over school class web schedules that are still waiting to be uploaded to the web schedule system ("TO UPLOAD"). The user searches by school or by franchise, together with a "Remove Date >=" lower bound (prefilled with today's date), and may narrow the search further by course, class type and day of week. Matching schedules are listed in a scrollable subfile (12 rows per page) showing school name, course unit, class number, start date, day code, start time, total course fee including GST, number of months the fee covers, publish date and remove date. A listed row can be marked with 'I' to open the schedule detail through a detail program, and Cmd05 hands the enquiry to the web-new-schedule print program.

The "TO UPLOAD" scope itself is decided inside the schedule file (SGMWSDL5) and its access path, which are not staged: Unable to determine from source code which records the schedule file classifies as "to upload". The program simply lists what the file returns for the search criteria. (The paired menu option "UPLOADED Web Class Schedule Enq", S No 711 / SWS581, covers the complementary population; it is documented separately.)

| Program | Type | Purpose |
|---|---|---|
| SWS580 | RPG (OPM, fixed format) | Interactive enquiry: start-up defaults, search validation, schedule list building, fee and day enrichment, row-selection handling, print hand-off |
| SWS580FM | Display file (DDS) | Search/control screen (SCRN1), result subfile (SCRN2), command-hint/error overlay (SCRN3) |
| (none) | CLP controller | No CLP staged -- the menu calls SWS580 directly (rule 10.4) |

Program header facts: created 04/12/2023 by Janice Tay, noted "School Class Web Schedule To Upload Enq (NEW)". The display file carries a maintenance stamp of 30 May 2024; the change markers in the RPG sequence area (30054) correspond to that 30 May 2024 change, which blanked/removed the end-time handling and re-sourced the course unit, class number and class type columns from the schedule record.

## 2. How to Access This Module

The module is offered as menu option "Class Web Schedule TO UPLOAD Enq" (S No 710) in the Music School Administration menu (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710). The staged source contains NO CLP wrapper: the menu calls SWS580 directly. No SGM580/GETUSR authorisation call exists in the staged entry point, and there is no in-RPG sign-on check; access is enforced by the calling menu and IBM i object authority. Any controller behaviour (pre-authorisation, job setup, date overrides) cannot be determined from source code because no CLP is staged.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710) | (option number not confirmed from source) | SWS580 (direct RPG call; no CLP staged) |

Green-screen title: the screen shows the constant title "School Class Web Schedule" with the yellow blinking indicator "TO UPLOAD" and "Enq", plus the system date and time in the header, and the constant program name "SWS580" in the corner.

## 3. User Stories

Short list (titles only) -- full stories with acceptance criteria are in `SWS580-User-Stories.md`:

1. US-001 | Open the Enquiry with Today's Defaults
2. US-002 | Search Schedules by School or Franchise and Remove Date
3. US-003 | Narrow the List with Course, Class Type and Day Filters
4. US-004 | Review Fee, Day and Date Details for Each Listed Schedule
5. US-005 | View the Detail of One Listed Schedule
6. US-006 | Print the Web New Schedule Listing from the Enquiry
7. US-007 | Get Clear Feedback When a Search Is Rejected

## 4. Business Rules

### BR-001: The module is read-only
The enquiry never writes to any business file. It reads the schedule file and the master files, and updates only the display subfile and screen fields.
Source: SWS580.RPG -- the program contains no write/update/delete operation against any file; all file access is read or chain, and all other writes are display writes.

### BR-002: Start-up defaults
At start-up the program: (i) reads the standard screen header control record (a chain failure is not tested -- the program continues regardless); (ii) resolves the signed-on user profile to a user number via the user profile file (user number 0 when the profile has no entry); (iii) looks up the user's school authority record (user number combined with authority flag 'Y') and, when found, prefills the school filter with the school number held in that record; (iv) resolves the GST code from system options question 7503 (blank when the option is absent); (v) fetches the system date and prefills "Remove Date >=" with today; (vi) converts the prefilled date to internal form and loads the first page of the list. The business meaning of the authority record beyond the prefill cannot be fully determined from source code (the underlying physical file definition is not staged).
Source: SWS580.RPG lines 71-116 (MENUCTL, MENUPRF, SCHUALL1 and OPTIONS chains; DATGET, DATCHG, DATE10 and DAT507 calls; remove-date prefill from the system date).

### BR-003: School and franchise filters are mutually exclusive
- Both empty: the search covers all schedules (subject to BR-005). The resolved-name field is cleared.
- School number only: the school number is resolved against the school master and the resolved school name is displayed beside the filters. An unknown school number raises message 02.
- Franchise id only: the franchise id is resolved against the franchise/school master (addressed together with a fixed secondary key value of 100) and the resolved location code is displayed. An unknown franchise raises message 02.
- Both entered: the search is not run and message 03 is shown ("Please enter Franise ID or school#.").
Source: SWS580.RPG lines 130-166 (validation blocks); SWS580FM.DSPF row 4 labels "YMS Sch/Franchise:" with school field, separator and franchise field.

### BR-004: Remove date is mandatory and must be valid
The remove date must be entered (it is prefilled with today at start-up). A blank remove date raises message 03 on screen -- note that message 04 ("Please enter valid remove date.") exists in the program's message list but is never displayed for this or any other case (source defect, see Known Gaps). The date format is checked by the shared date-format validator (a real DDMMYYYY date is required; an invalid date raises message 03 on screen, again instead of message 04). The year must fall inside the range allowed by system options; the shared year-range validator returns its own error text, which is shown on the error line.
Source: SWS580.RPG lines 168-199 (blank check, SGM525 format check, DAT506 year-range check); message list at lines 458-461.

### BR-005: Only schedules with remove date on or after the search date are listed
The schedule file is read in remove-date order from the top. Reading stops at the first schedule whose remove date is earlier than the searched remove date. Because the remove date is prefilled with today, the default view shows the schedules that have not yet been removed -- the "to upload" population.
Source: SWS580.RPG lines 288-294 (scan stops when the schedule remove date is less than the searched date).

### BR-006: Franchise filter restricts to the franchise
When a franchise id is entered, only schedules carrying that franchise id are listed; all others are skipped.
Source: SWS580.RPG lines 296-300.

### BR-007: School filter restricts to the school
When a school number is entered, only schedules at that school are listed; all others are skipped.
Source: SWS580.RPG lines 302-306.

### BR-008: School-authority check applies only when a school filter is used
When a school filter is entered, every candidate schedule is checked with the shared school-access authority utility (SGM527) for the signed-on user against the schedule's school; schedules at schools the user is not authorised for are skipped (hidden). When only a franchise filter -- or no filter at all -- is used, this per-school check is NOT applied, so rows for schools outside the user's authority can be listed (see Security and Known Gaps).
Source: SWS580.RPG lines 346-356 (authority utility call gated on the school filter being non-zero).

### BR-009: Optional course, class type and day filters
- Course (up to 8 characters): matched against the course short name resolved for the schedule (from the course master when the master lookups succeed).
- Class type (single character): matched against the class type resolved from the course-unit master.
- Day (single character): matched against the calendar day-of-week code computed from the schedule's start date via the inventory calendar file.
A non-blank filter excludes non-matching schedules; a blank filter is ignored.
Source: SWS580.RPG lines 326-342 (filter comparisons) and lines 438-453 (day-code subroutine using the century and year-month-day key).

### BR-010: Row enrichment from masters
For each listed schedule: the class type is taken from the course-unit master when that master record exists; the course short name is taken from the course master when the nested lookup reaches it; the months figure is taken from the fee-term master when the nested lookup reaches it. The school name column shows the school short name for school-type entries (from the school master, when the schedule's school id is 1) or the location name for franchise entries (from the franchise/school master). When a master lookup fails, the corresponding display field stays blank.
Source: SWS580.RPG lines 308-324 (nested master lookups), lines 358-364 (school name resolution by schedule type).

### BR-011: Total fee = course fee plus GST, times months covered
The displayed total fee is the schedule's course fee increased by GST and multiplied by the number of months the fee covers. The GST rate is looked up (shared GST utility) for the configured GST code at the system date; when no valid rate exists, no GST is added. The GST rate is expressed as a percentage, divided by 100, applied to the course fee, and the result is multiplied by the months figure from the fee-term master ("No. Of Month Charge"). The months figure is also shown in its own column.
Source: SWS580.RPG lines 399-419 (GETGST call, rate divided by 100, fee times rate, fee plus increment, times months); SGMFTM.pf field description "No. Of Month Charge".

### BR-012: Row selection -- 'I' opens the detail
A listed row may be marked with 'I' to view the schedule detail. On Enter, the program scans the loaded rows; the first row marked 'I' is handed to the detail program (SWS552) with the row's month, school id, school number, course unit, start date and start time; the mark is then cleared and the screen redisplays. Any other character in the selection column raises message 01 ("Please select by 'I' only !"), highlights the selection column and redisplays. What the detail screen shows cannot be determined from source code (SWS552 is not staged).
Source: SWS580.RPG lines 222-259 (selection scan, detail call, invalid-mark error); SWS580FM.DSPF SCRN2 selection field with check validation.

### BR-013: Command keys
Cmd01 = Return: the program ends and returns to the menu. Cmd05 = Print Schedule: the web-new-schedule print program (SWS549, documented under S712) is called with the current user number only; after it finishes, the enquiry redisplays. Cmd05 is only processed when the search inputs are valid, because validation runs first and an invalid search redisplays with the error instead. Function keys F1 and F5 are defined on the control record and map to the same command indicators.
Source: SWS580.RPG lines 127-128 (Cmd01), lines 203-209 (Cmd05 calls SWS549 with the user number); SWS580FM.DSPF SCRN3 hint lines and SCRN1 function-key definitions.

### BR-014: Changing a search field reloads the list
When any search field has been changed since the last display (the control record carries a change indicator) and the search inputs validate, the subfile is cleared and the list is reloaded under the new criteria before the screen redisplays.
Source: SWS580.RPG lines 211-217 (changed-criteria branch) and lines 265-279 (reload subroutine: clear subfile, reposition at top of schedule file, load one page); SWS580FM.DSPF change indicator on the control record.

### BR-015: Error presentation and reset
Validation failures place a message on the red error line of the overlay screen and highlight the offending field (the school/franchise row, the remove-date field, the course/class-type/day row, or the selection column). On every redisplay the previous message and all error highlights are cleared before processing.
Source: SWS580.RPG lines 123-124 (message and highlight indicators cleared at each display); SWS580FM.DSPF highlight indicators tied to the error conditions on SCRN1, SCRN2 and SCRN3.

### BR-016: One page of 12 rows, no page handling
The subfile is defined for 12 display rows (subfile capacity 13 records, page size 12). The program loads schedule rows until the file is exhausted or the remove-date window ends, but it has no page-down or overflow logic: only the first 12 matches are visible, and further matches are silently not shown.
Source: SWS580FM.DSPF subfile size/page keywords on the control record; SWS580.RPG load subroutine has no paging branch.

## 5. Process Flow

Numbered walkthrough:

1. Open the module. Read the screen header control record (failure not tested). Resolve the signed-on user profile to a user number (0 when unknown). Look up the user's school authority record; when found, prefill the school filter. Resolve the GST code from system options question 7503. Fetch the system date and prefill "Remove Date >=" with today.
2. Load the first page of the schedule list (step 5 below) and display the search screen with the list.
3. After every Enter: clear the previous error message and highlights. Cmd01 ends the module and returns to the menu.
4. Validate the search: school and franchise must not both be entered; the school number or franchise id must exist in its master; the remove date must be present, a valid DDMMYYYY date, and within the allowed year range. Any failure shows the message, highlights the field and redisplays without running the search.
5. List load (reload subroutine): clear the subfile, position at the top of the schedule file, and read schedules in remove-date order. Stop before the first schedule with remove date earlier than the searched date. Apply the franchise/school filter, then the course/class-type/day filters, then the per-school authority check (only when a school filter is used). Enrich each surviving row: class type and course short name from the masters, calendar day code from the start date, school name from the school or franchise master, start/publish/remove dates converted to display form, and the total fee (course fee plus GST, times months covered). Write each row to the subfile; the first row also marks the list as non-empty.
6. Cmd05: call the print program SWS549 with the user number; continue.
7. Search criteria changed: clear the subfile and go back to step 5.
8. Selection handling: scan the loaded rows. An invalid mark shows message 01 and redisplays. The first row marked 'I' is handed to the detail program SWS552, the mark is cleared, and the screen redisplays. With no marks, the screen redisplays.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module] --> B[Read screen header control and user profile]
    B --> C[Prefill school filter from user authority record when found]
    C --> D[Resolve GST code from options and fetch system date]
    D --> E[Prefill remove date with today]
    E --> F[Load first page of schedule list]
    F --> G[Display search screen with list]
    G --> H{User action after Enter}
    H -->|Cmd 01| X[End and return to menu]
    H -->|Enter| V{Search inputs valid}
    V -->|No| I[Show message and highlight field]
    I --> G
    V -->|Yes| J{Cmd 05 pressed}
    J -->|Yes| K[Call print program SWS549 with user number]
    K --> L{Search fields changed}
    J -->|No| L
    L -->|Yes| N[Clear subfile and reload list with new criteria]
    N --> F
    L -->|No| O{List empty}
    O -->|Yes| G
    O -->|No| P{Scan selection marks}
    P -->|Mark other than I| Q[Message select by I only and redisplay]
    Q --> G
    P -->|First row marked I| R[Call detail program SWS552 with row data]
    R --> S[Clear mark and redisplay]
    S --> G
    P -->|No marks| G
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School and franchise are mutually exclusive | Both school number and franchise id entered | Message 03 shown; search not run |
| School number exists | School number entered but not found in school master | Message 02 shown; search not run |
| Franchise id exists | Franchise id entered but not found in franchise/school master | Message 02 shown; search not run |
| Remove date entered | Remove date blank | Message 03 shown (message 04 is defined but never displayed -- source defect) |
| Remove date format | Remove date not a valid DDMMYYYY date | Message 03 shown (same defect) |
| Remove date year range | Year outside the range allowed by system options | Error text returned by the shared year-range utility is shown |
| Selection mark | Selection column contains a character other than blank or 'I' | Message 01 shown; selection column highlighted; screen redisplays |
| School authority per row | School filter used and user not authorised for a row's school | Row silently skipped (hidden) |

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | Calling menu authority + IBM i object authority for SWS580 | No CLP staged; no SGM580/GETUSR call in the staged entry point (rule 10.4). Controller behaviour: Unable to determine from source code. |
| Run an unfiltered or franchise-filtered search | Same as above | The per-school authority check (SGM527) is NOT applied on this path |
| Run a school-filtered search | Same + per-school authority | Each candidate row is checked with SGM527 for the signed-on user; rows for unauthorised schools are hidden |
| View row detail ('I') | Menu + object authority for SWS552 (when called) | SWS552 not staged; its own access checks unknown |
| Print schedule (Cmd05) | Menu + object authority for SWS549 (when called) | SWS549 called directly with the user number; SWS549's CLP is not on this path |

Risk note: because the school-authority check is gated on the school filter, a user who searches by franchise -- or by nothing -- can see rows (school name, course, fee) for schools outside their authority list. Whether the calling menu blocks this cannot be determined from source code. The start-up prefill of the school filter from the user's authority record (BR-002) narrows the default view but does not prevent clearing it.

## 8. Data Entities

| Business Entity | Physical File | Key / Role |
|---|---|---|
| Web Schedule (list source) | SGMWSDL5 | Not staged. Schedule rows read in remove-date order; carries school id, school number, course, course unit, class number, start date/time, month, type, fee, publish date, remove date, unit type, fee term references |
| Course Unit Master | SGMCCU | Keyed by course unit; supplies class type and course number |
| Course Master | SGMCCT | Keyed by course number; supplies course short name and fee term code |
| Fee Term Master | SGMFTM | Keyed by fee term code; supplies number of months the fee covers |
| School Master | TBLSTR | Keyed by school number; supplies school short name and school name |
| Franchise/School Master | SFCSTR | Not staged. Keyed by franchise id plus fixed secondary value; supplies location code and location name |
| Inventory Calendar | INVCAL | Keyed by century + date; supplies day-of-week code |
| System Options | OPTIONS | Question 7503 holds the GST code |
| User Profile | MENUPRF | Keyed by user profile; supplies the user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | SCHUAL physical file not staged; used only for the start-up school-filter prefill |
| Screen Header Control | MENUCTL | Fixed control record for the standard screen header |
| GST Rate Table | TBLVAT | Not staged; read by the shared GST utility (GETGST) by code, century and date |

## 9. Error Messages

| Message (verbatim from source) | When Shown |
|---|---|
| Please select by 'I' only ! | The selection column of a listed row contains a character other than blank or 'I' |
| School/Franchise ID does not exist, please check. | The entered school number is not found in the school master, or the entered franchise id is not found in the franchise/school master |
| Please enter Franise ID or school#. | Both school number and franchise id were entered; ALSO shown (incorrectly) when the remove date is blank or has an invalid format -- the dedicated remove-date message below is defined but never displayed (source defect) |
| Please enter valid remove date. | Defined in the program's message list but never displayed anywhere in the staged source |

Additionally, a year-range failure shows the error text produced by the shared year-range utility (DAT506), which writes its own message into the error line.

## 10. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SWS549 | Web new schedule print listing (Cmd05); called with the user number | Available (staged in its own module folder under S712) |
| SWS552 | Schedule detail viewer for the 'I' selection | Not found |
| SGM527 | School access authority check per listed row (user + school code, returns Y/N) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date format validation (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation; returns error flag and message | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (staged in _SUBPROGRAMS) |
| DATGET | System date retrieval | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DATE10 | Screen system date with century | Available (staged in _SUBPROGRAMS) |
| GETGST | GST rate lookup for a code at a date (reads TBLVAT) | Available (staged in _SUBPROGRAMS); TBLVAT file not staged |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SGMWSDL5 | Web schedule detail file (list source) | Not found |
| SGMCCU | Course unit master | Available (staged in _SUBPROGRAMS) |
| SGMCCT | Course master file | Available (staged in _SUBPROGRAMS) |
| SGMFTM | School fee term table | Available (staged in _SUBPROGRAMS) |
| TBLSTR | School master (strings) | Available (staged in _SUBPROGRAMS) |
| SFCSTR | Franchise/school string master | Not found |
| INVCAL | Inventory calendar (day-of-week by date) | Available (staged in _SUBPROGRAMS) |
| OPTIONS | System options (question 7503 = GST code) | Available (staged in _SUBPROGRAMS) |
| MENUPRF | User profile to user number | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 | School user authority list (logical over SCHUAL) | Logical staged in _SUBPROGRAMS; SCHUAL physical file Not found |
| MENUCTL | Screen header control | Available (staged in _SUBPROGRAMS) |
| TBLVAT | VAT/GST rates (via GETGST) | Not found |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | The menu calls SWS580 directly. Any controller behaviour (pre-authorisation, job setup, date overrides) cannot be determined from source code. Access is enforced by the calling menu and IBM i object authority. | All |
| Schedule file not staged | SGMWSDL5 (the list source) and its "to upload" classification, key order and field contents cannot be verified from source code. The remove-date ordering assumed by the scan-stop rule is inferred from the file's use. | US-002, US-004 |
| Detail program not staged | SWS552 (the 'I' detail viewer) is not staged; what the detail shows and whether it changes anything cannot be determined from source code. | US-005 |
| Franchise master not staged | SFCSTR resolution details (fields, key meaning of the fixed secondary value 100) cannot be verified from source code. | US-002 |
| Wrong error message for remove date | Blank/invalid remove date shows "Please enter Franise ID or school#." instead of "Please enter valid remove date."; message 04 is never displayed. Users may be misled when their remove date is rejected. | US-007 |
| Authority gap on non-school searches | The per-school authority check (SGM527) runs only when a school filter is used; franchise-only or unfiltered searches can list rows for schools outside the user's authority. | US-002, US-004 |
| 12-row page cap | The subfile shows 12 rows and has no page handling; matches beyond the first 12 are silently not shown. Users may believe the list is complete. | US-002, US-004 |
| Authority prefill partially indeterminate | The start-up prefill of the school filter from SCHUALL1 is traceable in the RPG, but the underlying SCHUAL physical file is not staged; the full meaning of the authority record cannot be determined from source code. | US-001 |
| Commented-out end-time code | The 30 May 2024 change commented out the schedule end-time handling; the end-time column is not on the screen. Noted in FS Technical Observations. | US-004 |
| Staging artefacts | The staged RPG contains corrupted bytes in the sequence-number area (change markers) and one line with a vertical-bar marker; column-7 ground truth verified as 461 lines / 118 comments / 0 commented-out code lines. All statements above treat only column-7 star lines as comments. | All |

## 12. Considerations for Modernisation

1. Replace the indicator-driven main loop and GOTO-based flow with structured, maintainable code (the current flow relies on indicator conventions and fall-through ordering).
2. Add page-down/overflow handling (or a full-file report) so that matches beyond the first 12 rows are visible.
3. Fix the remove-date error mapping so the dedicated message is shown for blank/invalid remove dates.
4. Extend the school-authority check (SGM527) to franchise-filtered and unfiltered searches, or document why the current gap is acceptable.
5. Document or replace the fixed secondary franchise key value (100) used for franchise resolution.
6. Externalise the four embedded error messages into a message file so they can be maintained and translated.
7. Re-express the fee arithmetic (GST percentage division, months multiplier) with explicit rounding and currency handling; the current 2-decimal intermediate arithmetic can lose cents.
8. Investigate the stale-fee-multiplier risk when the fee-term master lookup fails (the multiplier used in the fee total is taken from the raw field rather than the per-row display value).

---
*End of Business Rules Wiki -- Class Web Schedule TO UPLOAD Enq (SWS580, S No 710)*

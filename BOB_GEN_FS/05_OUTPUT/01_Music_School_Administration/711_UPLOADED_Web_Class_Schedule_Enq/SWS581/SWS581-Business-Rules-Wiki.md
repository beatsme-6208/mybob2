# UPLOADED Web Class Schedule Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the "UPLOADED Web Class Schedule Enq" module (S No 711, primary program SWS581) of the Yamaha Music (Asia) Music School Administration System. It is written in Business View v2 style: the menu name is used as the title, and the text stays in plain business language -- no RPG field names, indicator numbers or opcode names appear in the prose. Source evidence lines may cite file and line references.

Source basis (all staged locally, no AS/400 connection used):

- `01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq\SWS581.RPG` -- 297 lines; column-7 audit ground truth: 82 comment lines, 0 commented-out code lines. Change markers in the sequence-number area with a blank column 7 mark ACTIVE code; several sequence-area cells contain staging replacement-character bytes (artefacts only, outside column 7).
- `01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq\SWS581FM.DSPF` -- display file (search/control screen, result subfile, command/error overlay), 122 lines.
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

This module is an online, read-only enquiry over school class web schedules that have already been uploaded to the web schedule system ("UPLOADED"). The user searches by school or by franchise (franchise id 100, which stands for the Yamaha License Centre), and may narrow the search further by course, class type and day of week. Matching schedules are listed in a scrollable subfile (12 rows per page) showing school name, course code, class type, comm. date, day code, start time, end time and fee. A listed row can be marked with 'I' to open the schedule detail through a detail program.

Unlike the sibling module "Class Web Schedule TO UPLOAD Enq" (SWS580), this module has no date-range filter and no print function; the system date is only displayed in the screen header. The "uploaded" scope itself is decided inside the schedule file (SWSNSD), which is not staged: Unable to determine from source code which records the schedule file classifies as "uploaded". The program simply lists what the file returns for the search criteria.

| Program | Type | Purpose |
|---|---|---|
| SWS581 | RPG (OPM, fixed format) | Interactive enquiry: start-up defaults, search validation, schedule list building, row-selection handling |
| SWS581FM | Display file (DDS) | Search/control screen (SCRN1), result subfile (SCRN2), command-hint/error overlay (SCRN3) |
| (none) | CLP controller | No CLP staged -- the menu calls SWS581 directly (rule 10.4) |

Program header facts: created 06/12/2023 by Janice Tay, noted "School Uploaded Web Class Schedule Enquiry". The display file carries maintenance stamps dated 20231206/07 with author initials TAYLH.

## 2. How to Access This Module

The module is offered as menu option "UPLOADED Web Class Schedule Enq" (S No 711) in the Music School Administration menu (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 711). The staged source contains NO CLP wrapper: the menu calls SWS581 directly. No SGM580/GETUSR authorisation call exists in the staged entry point, and there is no in-RPG sign-on check; access is enforced by the calling menu and IBM i object authority. Any controller behaviour (pre-authorisation, job setup, date overrides) cannot be determined from source code because no CLP is staged.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 711) | (option number not confirmed from source) | SWS581 (direct RPG call; no CLP staged) |

Green-screen title: the screen shows the constant title "Sch UPLOADED Web Class Schedule Enquiry", the system date and time in the header, and the constant program name "SWS581" in the corner.

## 3. User Stories

Short list (titles only) -- full stories with acceptance criteria are in `SWS581-User-Stories.md`:

1. US-001 | Open the Enquiry with the Default View
2. US-002 | Search Uploaded Schedules by School or Franchise
3. US-003 | Narrow the List with Course, Class Type and Day Filters
4. US-004 | Review the Uploaded Schedule Details for Each Listed Row
5. US-005 | View the Detail of One Listed Schedule
6. US-006 | Get Clear Feedback When a Search Is Rejected

## 4. Business Rules

### BR-001: The module is read-only
The enquiry never writes to any business file. It reads the schedule file and the master/control files, and updates only the display subfile and screen fields.
Source: SWS581.RPG -- the program contains no write/update/delete operation against any file; all file access is read or chain, and all other writes are display writes.

### BR-002: Start-up defaults
At start-up the program: (i) reads the standard screen header control record (the chain result is not tested -- the program continues regardless); (ii) resolves the signed-on user profile to a user number via the user profile file (user number 0 when the profile has no entry); (iii) looks up the user's school authority record (user number combined with authority flag 'Y') and, when found, prefills the school filter with the school number held in that record; (iv) fetches the system date and displays it in the screen header; (v) loads the first page of the list.
Source: SWS581.RPG lines 57-84 (MENUCTL, MENUPRF and SCHUALL1 chains; DATE10 call; list-load subroutine call).

Note: all three lookups use the standard house polarity -- record found, resolved value used; record not found, default applied -- identical to the sibling module SWS580; no branch-polarity anomaly exists in this program. Two minor house observations are noted in the Functional Specification Technical Observations: the screen-header chain's not-found indicator (99) is never tested, and indicator 89 is reset (line 114) but is not referenced by the display file.

### BR-003: School and franchise filters -- validation matrix
- Both empty: the list covers all uploaded schedules (subject to BR-004 to BR-006). The name field shows the hint "Blank for all /For Franchise =100".
- School number only: the school number is resolved against the school master and the resolved school name is displayed beside the filters. An unknown school number raises message 05 ("Please enter school#.").
- Franchise id only: the franchise id must be 100, which stands for the Yamaha License Centre; the name field then shows "Yamaha License Centre". Any other franchise id raises message 06 ("Enter Franchise =100 for Yamaha License Centre").
- Both entered: the search is not run and message 04 is shown ("Please enter School# or 100 for Franchise."), with both filter fields highlighted.
Source: SWS581.RPG lines 97-137 (validation blocks); SWS581FM.DSPF row 4 with school field, franchise field and resolved-name field.

### BR-004: Franchise mode lists only class type 2 schedules
When the franchise filter (100) is used without a school number, only uploaded schedules whose class type is '2' are listed; all other type values are skipped. The business meaning of type '2' cannot be determined from source code (the schedule file SWSNSD is not staged).
Source: SWS581.RPG lines 211-224 (first skip test in the list-load subroutine).

### BR-005: School filter restricts to the school
When a school number is entered, only schedules at that school are listed; all others are skipped.
Source: SWS581.RPG lines 226-230 (school filter test in the list-load subroutine).

### BR-006: School-authority check applies only when a school filter is used
When a school filter is entered, every candidate schedule is checked with the shared school-access authority utility (SGM527) for the signed-on user against the schedule's school; schedules at schools the user is not authorised for are skipped (hidden). When only a franchise filter -- or no filter at all -- is used, this per-school check is NOT applied, so rows for schools outside the user's authority can be listed (see Security and Known Gaps).
Source: SWS581.RPG lines 232-242 (authority utility call gated on the school filter being non-zero); SGM527 staged source.

### BR-007: Optional course, class type and day filters
- Course (up to 8 characters): matched against the schedule's course code.
- Class type (single character): matched against the schedule's class type.
- Day (single character): matched against the schedule's day code.
A non-blank filter excludes non-matching schedules; a blank filter is ignored. All three values are taken directly from the schedule record -- no master lookups are performed for these columns (unlike the sibling module SWS580).
Source: SWS581.RPG lines 244-252 (course and day tests) and lines 274-280 (class type test applied to the copied row).

### BR-008: Row content comes directly from the schedule record
For each listed schedule, every displayed value -- school name, course code, class type, comm. date, day code, start time, end time and fee -- is copied straight from the schedule record. There is no fee arithmetic, no GST calculation and no master enrichment in this module.
Source: SWS581.RPG lines 254-272 (row field copies); SWS581FM.DSPF SCRN2 column definitions.

### BR-009: Row selection -- 'I' opens the detail
A listed row may be marked with 'I' to view the schedule detail. On Enter, the program scans the loaded rows; the first row marked 'I' is handed to the detail program (SWS582) with the row's course code, class type, school name, day code, start time and start date; the mark is then cleared and the screen redisplays. Any other character in the selection column raises message 03 ("Please select by 'I' only !"), highlights the selection column, repositions the subfile to the selected row and redisplays. What the detail screen shows cannot be determined from source code (SWS582 is not staged).
Source: SWS581.RPG lines 151-187 (selection scan, detail call, invalid-mark error); SWS581FM.DSPF SCRN2 selection field with check validation.

### BR-010: Command keys
Cmd01 = Return: the program ends and returns to the menu. F1 maps to the same command. There is no print function in this module (unlike the sibling module SWS580, which has a print command key).
Source: SWS581.RPG lines 93-95 (command-key exit); SWS581FM.DSPF SCRN3 hint line "Cmd 01 = Return" and the F1 key definition on the control record.

### BR-011: Changing a search field reloads the list
When any search field has been changed since the last display (the control record carries a change indicator) and the search inputs validate, the subfile is cleared and the list is reloaded under the new criteria before the screen redisplays.
Source: SWS581.RPG lines 143-146 (changed-criteria branch) and lines 196-207 (reload subroutine: clear subfile, reposition at top of schedule file, load one page); SWS581FM.DSPF change indicator on the control record.

### BR-012: Error presentation and reset
Validation failures place a message on the red error line of the overlay screen and highlight the offending field (the school/franchise row, the course/class-type/day row, or the selection column). On every redisplay the previous message and all error highlights are cleared before processing.
Source: SWS581.RPG lines 87-95 (message and highlight indicators cleared at each display); SWS581FM.DSPF highlight indicators tied to the error conditions on SCRN1, SCRN2 and SCRN3.

### BR-013: One page of 12 rows, no page handling
The subfile is defined for 12 display rows (subfile capacity 13 records, page size 12). The program loads schedule rows until the file is exhausted, but it has no page-down or overflow logic: only the first 12 matches are visible, and further matches are silently not shown.
Source: SWS581FM.DSPF subfile size/page keywords on the control record; SWS581.RPG load subroutine has no paging branch.

## 5. Process Flow

Numbered walkthrough:

1. Open the module. Read the screen header control record (failure not tested). Resolve the signed-on user profile to a user number (0 when unknown). Look up the user's school authority record; when found, prefill the school filter. Fetch the system date for the screen header.
2. Load the first page of the schedule list (step 5 below) and display the search screen with the list.
3. After every Enter: clear the previous error message and highlights. Cmd01 ends the module and returns to the menu.
4. Validate the search: school and franchise must not both be entered; the school number (when entered) must exist in the school master; the franchise id (when entered) must be 100. Any failure shows the message, highlights the field and redisplays without running the search.
5. List load (reload subroutine): clear the subfile, position at the top of the schedule file, and read schedules in file order. Apply, in order: the franchise/school filter, then the per-school authority check (only when a school filter is used), then the course and day filters, and finally the class type filter on the copied row. Copy each surviving row's display fields straight from the schedule record and write it to the subfile. Stop when the file is exhausted.
6. Search criteria changed: clear the subfile and go back to step 5.
7. Selection handling: scan the loaded rows. An invalid mark shows message 03 and redisplays. The first row marked 'I' is handed to the detail program SWS582, the mark is cleared, and the screen redisplays. With no marks, the screen redisplays.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module] --> B[Read screen header control and resolve user number]
    B --> C[Prefill school filter from user authority record when found]
    C --> D[Fetch system date for screen header]
    D --> E[Load first page of schedule list]
    E --> F[Display search screen with list]
    F --> G{User action after Enter}
    G -->|Cmd 01| X[End and return to menu]
    G -->|Enter| V{Search inputs valid}
    V -->|No| I[Show message and highlight field]
    I --> F
    V -->|Yes| J{Search fields changed}
    J -->|Yes| N[Clear subfile and reload list with new criteria]
    N --> F
    J -->|No| O{List empty}
    O -->|Yes| F
    O -->|No| P{Scan selection marks}
    P -->|Mark other than I| Q[Message select by I only and redisplay]
    Q --> F
    P -->|First row marked I| R[Call detail program SWS582 with row data]
    R --> S[Clear mark and redisplay]
    S --> F
    P -->|No marks| F
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School and franchise are mutually exclusive | Both school number and franchise id entered | Message 04 shown; school and franchise fields highlighted; search not run |
| School number exists | School number entered but not found in school master | Message 05 shown; search not run |
| Franchise id is 100 | Franchise id entered but is not 100 | Message 06 shown; search not run |
| Selection mark | Selection column contains a character other than blank or 'I' | Message 03 shown; selection column highlighted; subfile repositioned to the row; screen redisplays |
| School authority per row | School filter used and user not authorised for a row's school | Row silently skipped (hidden) |
| Franchise mode class type | Franchise filter used and schedule class type is not 2 | Row silently skipped (hidden) |

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | Calling menu authority + IBM i object authority for SWS581 | No CLP staged; no SGM580/GETUSR call in the staged entry point (rule 10.4). Controller behaviour: Unable to determine from source code. |
| Run an unfiltered or franchise-filtered search | Same as above | The per-school authority check (SGM527) is NOT applied on this path |
| Run a school-filtered search | Same + per-school authority | Each candidate row is checked with SGM527 for the signed-on user; rows for unauthorised schools are hidden |
| View row detail ('I') | Menu + object authority for SWS582 (when called) | SWS582 not staged; its own access checks unknown |

Risk note: because the school-authority check is gated on the school filter, a user who searches by franchise (100) -- or by nothing -- can see rows (school name, course, fee) for schools outside their authority list. Whether the calling menu blocks this cannot be determined from source code. The start-up prefill of the school filter from the user's authority record (BR-002) narrows the default view but does not prevent clearing it.

## 8. Data Entities

| Business Entity | Physical File | Key / Role |
|---|---|---|
| Uploaded Web Schedule (list source) | SWSNSD | Not staged. Schedule rows read in file order; carries school number, school name, course code, class type, type, day code, comm. date, start time, end time, fee |
| School Master | TBLSTR | Keyed by school number; supplies the school name shown beside the filters and validates the entered school number |
| User Profile | MENUPRF | Keyed by user profile; supplies the user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | SCHUAL physical file not staged; used for the start-up school-filter prefill and inside the SGM527 authority utility |
| Screen Header Control | MENUCTL | Fixed control record for the standard screen header |

## 9. Error Messages

The six messages are embedded as data lines at the end of the program source (active content per the column-7 rule) and are selected by number into the message/name fields; the definition mechanism is noted as a technical observation in the Functional Specification.

| Message (verbatim from source) | When Shown |
|---|---|
| Blank for all /For Franchise =100 | Shown in the name field as a hint when both the school and franchise filters are left blank |
| Yamaha License Centre | Shown in the name field when the franchise filter 100 is accepted |
| Please select by 'I' only ! | The selection column of a listed row contains a character other than blank or 'I' |
| Please enter School# or 100 for Franchise. | Both the school number and the franchise id were entered |
| Please enter school#. | The entered school number is not found in the school master |
| Enter Franchise =100 for Yamaha License Centre | The entered franchise id is not 100 |

## 10. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Fetch the system date for the screen header | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD); the converted date is computed at start-up but never used afterwards (see Known Gaps) | Available (CTLSRC) |
| SGM527 | School access authority check per listed row (user number + school code, returns Y/N) | Available (staged in _SUBPROGRAMS) |
| SWS582 | Schedule detail viewer for the 'I' selection | Not found |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SWSNSD | Uploaded web schedule file (list source) | Not found |
| TBLSTR | School master (strings) | Available (MMSRC) |
| MENUPRF | User profile to user number | Available (CTLSRC) |
| SCHUALL1 | School user authority list (logical over SCHUAL) | Logical staged in _SUBPROGRAMS; SCHUAL physical file Not found |
| MENUCTL | Screen header control | Available (CTLSRC) |

SGM527 internals (documented exactly as staged): the utility receives the user number and the school code; it chains the school user authority file (SCHUAL) on user number + school number and returns 'Y' when no such authority row exists; when a row does exist, it loops the user's school-loop records and, for centre-type records, chains the school extra master (TBLSTX) on the school number, returning 'Y' only when that record exists and its branch flag is set; otherwise it returns not-'Y' and the row is skipped.

## 10A. Batch and Job Summary

This module has no batch component: no CLP, no SBMJOB, no spooled output. All processing is synchronous inside the interactive job: start-up lookups, the per-row authority check (SGM527) during list building, and the detail program call (SWS582) when a row is marked 'I'.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | The menu calls SWS581 directly. Any controller behaviour (pre-authorisation, job setup, date overrides) cannot be determined from source code. Access is enforced by the calling menu and IBM i object authority. | All |
| Schedule file not staged | SWSNSD (the list source) is not staged: its "uploaded" classification, key order and field contents cannot be verified from source code. The meaning of class type '2' in franchise mode cannot be determined from source code. | US-002, US-004 |
| Detail program not staged | SWS582 (the 'I' detail viewer) is not staged; what the detail shows and whether it changes anything cannot be determined from source code. | US-005 |
| Dead definitions and untested indicators | The key list KEYS1 (lines 52-55) is defined but never used; the start-up date conversion result (WSYSD) is computed but never used; indicator 89 is reset but unreferenced by the display file; the screen-header chain not-found indicator (99) is never tested. None affects the listed behaviour; all noted for completeness. | US-001 |
| Authority gap on non-school searches | The per-school authority check (SGM527) runs only when a school filter is used; franchise-only or unfiltered searches can list rows for schools outside the user's authority. | US-002, US-004 |
| 12-row page cap | The subfile shows 12 rows and has no page handling; matches beyond the first 12 are silently not shown. Users may believe the list is complete. | US-002, US-004 |
| Unused date conversion | The start-up date conversion (DAT507) computes an internal date that is never used afterwards; harmless dead code, noted for completeness. | US-001 |
| Staging artefacts | The staged RPG contains replacement-character bytes in the sequence-number area of several lines (staging artefacts only, outside column 7); column-7 ground truth verified as 297 lines / 82 comments / 0 commented-out code lines. All statements above treat only column-7 star lines as comments. | All |

## 12. Considerations for Modernisation

1. Replace the indicator-driven main loop and GOTO-based flow with structured, maintainable code (the current flow relies on indicator conventions and fall-through ordering).
2. Add page-down/overflow handling (or a full-file report) so that matches beyond the first 12 rows are visible.
3. Remove the dead definitions (unused key list KEYS1, unused start-up date conversion, unused work areas) and test or consciously drop the untested screen-header not-found indicator.
4. Extend the school-authority check (SGM527) to franchise-filtered and unfiltered searches, or document why the current gap is acceptable.
5. Document or replace the fixed franchise id 100 convention (Yamaha License Centre) and the class-type '2' restriction in franchise mode.
6. Externalise the six embedded error messages into a message file so they can be maintained and translated.
7. Remove the unused date conversion and the unused work areas / key list to reduce maintenance noise.
8. Document the "uploaded" population rule inside SWSNSD (or its access path), which is not visible from this program.

---
*End of Business Rules Wiki -- UPLOADED Web Class Schedule Enq (SWS581, S No 711)*
# SWS581 -- UPLOADED Web Class Schedule Enq
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A (Embedded ERD) and Section 12.4 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded full Business Rules Wiki)
9. User Stories (embedded full User Stories)
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

The UPLOADED Web Class Schedule Enquiry module (S No 711) is a read-only
interactive subfile enquiry over school class web schedules that have already been
uploaded to the web schedule system ("UPLOADED"). The Music School
Administration menu offers the option "UPLOADED Web Class Schedule Enq" and calls
the RPG program SWS581 directly -- no CLP controller is staged for this module
(batch rule 10.4); access is enforced by the calling menu and IBM i object
authority, and controller behaviour cannot be determined from source code.

The user searches by one school number or by the franchise id 100 (which stands
for the Yamaha License Centre), and may narrow the search with optional course,
class type and day-of-week filters. Matching schedules are listed in a 12-row
subfile showing school name, course code, class type, comm. date, day code, start
time, end time and fee. A listed row can be marked 'I' to open the schedule detail
through the detail program SWS582. Unlike its sibling module, this module has no
date-range filter and no print command key.

The module is the "uploaded" counterpart in the SWS5xx web-schedule family
(sibling S710 Class Web Schedule TO UPLOAD Enq, SWS580; sibling S709 School Web
Course Enquiry). This module updates no file and submits no batch job.

The "uploaded" population itself is decided inside the schedule file, which is not
staged: which records the schedule file classifies as "uploaded" cannot be
determined from source code; the program lists what the file returns for the
search criteria.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SWS581.RPG | RPG OPM | 297 (82 lines commented, column 7 '*'; 0 lines column 7 '-'; remaining lines treated as ACTIVE) | 01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq |
| SWS581FM.DSPF | DDS display file | 122 | 01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq |
| (no CLP) | CLP controller | -- | Not staged -- the menu calls SWS581 directly (rule 10.4) |

No companion JQ, PRTF or LF members are staged for this module. No batch job is
submitted anywhere in the staged source (no SBMJOB, no SBMPGM).

### 1.2 Scope

In scope: everything the two staged files do, end to end. Out of scope / not
provable: controller behaviour (no CLP staged); the behaviour of SWS582 (detail
viewer, not staged); the complete key layout, field list and "uploaded"
classification of the schedule file (definition not staged); the school authority
physical file (only its logical is staged); the business meaning of class type '2'
in franchise mode; the exact menu option number (not present in the staged
source). Where a behaviour cannot be proven from the staged source, this document
states exactly: "Unable to determine from source code."

## 2. Program Overview

### 2.1 Controller: none staged (rule 10.4)

No CLP controller is staged for this module. The Music School Administration menu
calls SWS581 directly, with no parameter list (the program declares no *ENTRY
parameter list). There is no SGM580 or GETUSR authorisation call anywhere in the
staged entry point, and no in-RPG sign-on check. Access is enforced by the calling
menu and IBM i object authority. Any controller behaviour (pre-authorisation, job
setup, date overrides) cannot be determined from source code.

### 2.2 SWS581 (RPG OPM, 297 lines)

The interactive enquiry program. At start-up it chains the screen header control
record by a constant (failure not tested), resolves the signed-on user profile to
a user number via the user profile file (0 when the profile has no entry), looks
up the user's school authority record (user number + authority flag 'Y') and
prefills the school filter when found, fetches the screen system date (DATE10)
for the header, computes -- but never uses -- an internal date via DAT507, sets
the hint message in the name field, loads the first page of the schedule list
(subroutine NEWOPT) and runs a main input loop: write the legend, display the
search screen, clear the error message and highlight indicators 21-26, handle
Cmd 01 (Return exit), validate the search (school and franchise mutually
exclusive; school number must exist in the school master; franchise id must be
100), reload the list when search fields changed, then scan the loaded subfile
rows for selections ('I' calls detail program SWS582 with six row parameters; any
other mark raises an error). Two subroutines (NEWOPT = reload; LDSFLE = load rows
with filters and authority check, copying row values straight from the schedule
record) hold the loading logic. A six-entry message table (ERR) is declared at
line 18 with its data lines at the end of the source (292-297); entries are
selected by number.

### 2.3 SWS581FM (DDS display file, 122 lines)

Three record formats. SCRN1 is the subfile control (search screen): constant
program name SWS581, constant title "Sch UPLOADED Web Class Schedule Enquiry",
screen-header control field referred from MENUCTL, Date/Time header (SCDATE output
with a date edit word; TIME output), the "YMS Sch/Franchise:" school and franchise
inputs (edit code Z) with the resolved-name output field (50 chars), the Course /
Class Type / Day filter inputs, and the subfile control section (SFLSIZ 13,
SFLPAG 12, KEEP, BLINK, OVERLAY, CHANGE(02), CF01, SFLRCDNBR on SFSTRT). SCRN2 is
the subfile row: selection marker (check-validated, highlighted on indicator 25),
school name (blue), course code (white), class type (pink), comm. date, day code
(white), start time (yellow, colon edit word), end time (pink, colon edit word),
fee (green, edit code 3), plus hidden working fields (school number, day code,
type, long school name, long date form). SCRN3 is the command-key legend
("Cmd 01 = Return", "I = View Detail") and the red error line (60 chars, screen
line 21). The file carries the file-level PRINT attribute (a family convention);
the program contains no print processing. CHGINPDFT(CS) and MSGLOC(24) are set at
file level.

## 3. Functional Specification

### 3.1 Start-up and screen presentation

1. Read the screen header control record (chain by constant 1; failure not tested;
   the program continues).
2. Resolve the signed-on user profile to a user number; when the profile has no
   entry, the user number is set to 0.
3. Look up the user's school authority record (user number + authority flag 'Y');
   when found, prefill the school filter with the school reference from that
   record.
4. Fetch the screen system date with century (DATE10) into the header date field;
   convert it to internal form (DAT507) -- the converted value is never used
   afterwards (dead code, section 23.3).
5. Set the name field to the hint message ("Blank for all /For Franchise =100").
6. Load the first page of the list and display the search screen.

### 3.2 Search validation

- Both school number and franchise id entered: error message 04, both fields
  highlighted (indicators 22 and 24), redisplay (search not run).
- School number only: chained against the school master; found shows the school
  name beside the filters; not found shows message 05 and highlights the school
  field (indicator 22). (Indicator 89 is reset just before the chain but is not
  referenced by the display file.)
- Franchise id only: the value is compared with the constant 100; equal to 100
  shows "Yamaha License Centre" in the name field; any other value shows message
  06 and highlights the franchise field (indicator 24). No master lookup is
  performed for the franchise id.
- Both ID fields blank: the name field shows the hint message and the search
  covers all uploaded schedules.
- There is no date validation: this module has no date input.

### 3.3 List loading (NEWOPT / LDSFLE)

When the list (re)loads: the subfile is cleared (subfile-clear indicator on,
control write), the schedule file is positioned at low values and read forward
sequentially. Per record, in order:

- franchise mode filter: when no school filter is entered but a franchise filter
  is, skip schedules whose type differs from '2' (franchise mode lists type '2'
  only; the meaning of '2' cannot be determined from source code);
- school filter: when a school filter is entered and no franchise filter, skip
  schedules whose school number differs from the filter;
- authority: only when a school filter is entered (school number non-zero), the
  shared school-access utility SGM527 is called for the signed-on user and the
  schedule's school number; schedules at schools the user is not authorised for
  are skipped (hidden);
- course filter: skip schedules whose course code differs from the entered course;
- day filter: skip schedules whose day code differs from the entered day;
- row copy: every display field is copied straight from the schedule record --
  course code, type, school number, school name (short and long forms), day code,
  day display, comm. date (display and hidden forms), start time, end time, fee,
  class type;
- class type filter: skip when the entered class type differs from the copied
  class type;

the row is written to the subfile and the loop reads the next record. The first
row written also marks the list as non-empty. On completion the subfile start
position is set to record 1 and the loaded count is saved for the selection scan.
There is no page-down or overflow logic: at most one page (12 rows) is loaded and
displayed.

### 3.4 Row actions and command keys

- Blank marker: the row is ignored.
- 'I': the detail program SWS582 is called with the row's course code, type, long
  school name, day code, start time and long date form; the marker is cleared and
  the screen redisplays. What SWS582 shows cannot be determined from source code.
- Any other character: message 03 ("Please select by 'I' only !"), the selection
  column is highlighted, the subfile record-number field is repositioned to the
  offending row and the screen redisplays.
- Cmd 01 (F1, Return): ends the module and returns to the menu. There is no print
  command key (SCRN1 defines only CF01).
- Search fields changed (CHANGE(02)): the list is cleared and reloaded under the
  new criteria before the screen redisplays.

### 3.5 Exit paths

- Cmd 01 (F1, Return): ends the module at any time (house idiom; section 23.2).
- After the detail enquiry (I): the module does not end; it redisplays the search
  screen.

## 4. Logical Application Structure

The program is one interactive RPG with a GOTO-driven main loop and two
subroutines:

- Entry (no parameter list -- the menu calls the program directly): screen header
  chain, user resolution, authority prefill, screen date, hint message, first list
  load, then the main loop.
- Main loop (START tag): write the legend, display the search screen, reset the
  message and highlight indicators, handle Cmd 01, validate the search inputs,
  reload when criteria changed, then scan the subfile rows for selections; repeat.
- NEWOPT (reload): clear the subfile, reposition at the schedule file (low
  values), invoke LDSFLE.
- LDSFLE (load rows): read loop with the franchise/school filter, authority
  check, course/day/class-type filters, straight row copy and row write.

Control passes upward only to the detail enquiry (I) and back.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The Music School Administration menu option "UPLOADED Web Class Schedule Enq"
   calls SWS581 directly (no CLP staged).
2. SWS581 chains the screen header control record, resolves the signed-on profile
   to a user number, prefills the school filter from the user's authority record
   when found, fetches the screen date for the header and sets the hint message.
3. The first page of the schedule list is loaded and the search screen is
   displayed.
4. On every user input the error indicators and message are reset, then:
   - Cmd 01 ends the module;
   - the search inputs are validated (mutual exclusion; school existence;
     franchise id = 100); failures show the message, highlight the fields and
     redisplay;
   - changed search fields reload the list (step 3 loops back);
   - otherwise the loaded rows are scanned: an invalid marker errors; the first
     row marked 'I' is handed to the detail program SWS582, the marker is cleared
     and the screen redisplays; blank rows are skipped.
5. After the detail enquiry or the row scan, the loop repeats at step 4.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: UPLOADED Web Class Schedule Enq] --> B[Call SWS581 directly - no CLP staged]
    B --> C[Load header control and resolve user number, prefill school filter when authority record found]
    C --> D[Fetch screen date for header and set hint message]
    D --> E[Load first page of schedule list]
    E --> F[Show search screen with list]
    F --> G{User action}
    G -- Cmd 01 Return --> H[End module, return to menu]
    G -- Enter --> V{Validate: one ID only, school exists, franchise is 100}
    V -- invalid --> F
    V -- valid --> L{Search fields changed}
    L -- yes --> N[Clear subfile and reload list with new criteria]
    N --> E
    L -- no --> O{List empty}
    O -- yes --> F
    O -- no --> P{Scan selection marks}
    P -- mark other than I --> Q[Message select by I only and redisplay]
    Q --> F
    P -- first row marked I --> R[Call detail program SWS582 with row data]
    R --> S[Clear mark and redisplay]
    S --> F
    P -- no marks --> F
```

## 6. Decision Logic

| # | Decision | Condition | True Path | False Path |
|---|---|---|---|---|
| D1 | Both IDs entered? | School number and franchise id both non-zero | Error message 04; highlight both ID fields; redisplay | Continue |
| D2 | School-only search | School number entered, franchise blank | Chain the school master: found shows the school name; not found shows message 05 | Continue to the franchise branch |
| D3 | Franchise-only search | Franchise id entered, school blank | Franchise id = 100: shows "Yamaha License Centre"; other value shows message 06 | Continue |
| D4 | Both IDs blank | School and franchise both zero | Name field shows the hint; search covers all | Continue |
| D5 | Cmd 01 pressed | Cmd 01 indicator on | End the module, return to menu | Continue |
| D6 | Search criteria changed? | Change indicator on (Enter after edit) | Reload the list, redisplay | Continue to row selection |
| D7 | List empty? | No-row-written flag off | Skip selection processing, redisplay | Scan the rows |
| D8 | Row marker value | blank / I / other | skip / call SWS582, clear mark, redisplay / error message 03, highlight, reposition, redisplay | -- |
| D9 | Franchise mode filter (per record) | No school filter, franchise filter set, schedule type not '2' | Skip the record | Apply the further filters |
| D10 | School filter (per record) | School filter set and record school differs | Skip the record | Apply the further filters |
| D11 | Authority (per record) | School filter entered and the authority utility returns not-OK | Skip the record (hidden) | Continue |
| D12 | Course / day filter (per record) | Filter set and record differs | Skip the record | Continue |
| D13 | Class type filter (per record) | Filter set and copied class type differs | Skip the record | Write the row |
| D14 | End of file reached? | Read reached end of the schedule file | Finish the loader | Read next record |

## 7. State Transitions

| State | Meaning | Entering Event |
|---|---|---|
| S0 Menu | Module not running | -- (menu shows the option) |
| S1 Initial display | List loaded for the default criteria; school filter prefilled when the authority record is found | Menu call (no CLP; access via menu + object authority) |
| S2 Error display | Red message line shown, offending field(s) highlighted | Validation failure (D1, D2-not-found, D3-not-100) or bad marker (D8-other) |
| S3 Reloaded list | List reloaded with new criteria | Criteria change accepted (D6) |
| S4 Detail enquiry | SWS582 running (behaviour not staged) | Row marked I (D8) |
| S5 Exit | Module ended, back to menu | Cmd 01 |

Transitions: S0 -> S1 (menu call); S1 -> S2 (invalid input); S2 -> S3 (correction,
valid); S1/S3 -> S4 (I selection); S4 -> S3 (detail enquiry returns, marker
cleared); S1/S2/S3/S4 -> S5 (Cmd 01). No data is written in any state.

## 8. Business Rules (embedded full Business Rules Wiki)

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
## 9. User Stories (embedded full User Stories)

# UPLOADED Web Class Schedule Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "UPLOADED Web Class Schedule Enq" module (S No 711, primary program SWS581). Business View v2 style: plain business language, no RPG field names or indicator numbers in the prose; screen references carry the green-screen title remark. Every acceptance criterion is traceable to the staged source; where the source cannot prove behaviour, the story says "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | UPLOADED Web Class Schedule Enq (S No 711) |
| Primary Program | SWS581 (RPG, OPM fixed format) |
| Controller | None staged -- the menu calls SWS581 directly (rule 10.4); controller behaviour: Unable to determine from source code |
| Menu | Music School Administration menu, option "UPLOADED Web Class Schedule Enq" (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 711) |
| Access Level | Calling menu authority + IBM i object authority; no SGM580/GETUSR check in the staged entry point; per-school authority check (SGM527) only on school-filtered searches |
| Source Files | 01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq\SWS581.RPG (297 lines), SWS581FM.DSPF; no CLP staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the enquiry with sensible defaults |
| Epic 2: Finding and Browsing Schedules | US-002, US-003, US-004 | Search, filters and list review |
| Epic 3: Detail | US-005 | Row detail view |
| Epic 4: Error Feedback | US-006 | Validation messages and highlights |

## How to Access This Module

The module is offered as menu option "UPLOADED Web Class Schedule Enq" (S No 711) in the Music School Administration menu. The staged source contains no CLP wrapper: the menu calls the RPG program SWS581 directly. Access is enforced by the calling menu and IBM i object authority; no program-level authorisation call exists in the staged entry point.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 711) | (option number not confirmed from source) | SWS581 (direct; no CLP staged) |

## Epic 1: Access and Security

### US-001 | Open the Enquiry with the Default View

**As a** school administration user
**I want to** open the UPLOADED Web Class Schedule enquiry and immediately see the schedules that have already been uploaded
**So that** I can start from a useful default view instead of typing a search every time

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I open the module, when the screen appears, then the list is already loaded for the default search criteria and the system date is displayed in the screen header.
- Given my user profile has a school authority record, when the screen appears, then the school filter is prefilled with the school number held in that record.
- Given my user profile has no school authority record, when the screen appears, then the school filter is left blank and the user number used for authority checks is 0.
- Given the signed-on profile has no entry in the user profile file, when the screen appears, then the module still opens (the chain failure is not tested) and no error is shown.
- Given the standard screen header control record cannot be read, when the screen appears, then the module continues without reporting the failure.

Business Rules Covered: BR-002, BR-012

Notes for Business Owners: the start-up lookups use the standard house polarity (resolved values when the record is found, defaults when not) and match the sibling module SWS580; no branch-polarity anomaly exists. The business meaning of the authority record beyond the prefill cannot be fully determined from source code (the underlying physical file definition is not staged).

User Interface: UPLOADED Web Class Schedule Enq main screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: Key Entry / list display. Fields visible: school number, franchise id, resolved name, course, class type, day. Action keys: Cmd01 (Return), I (row selection).

## Epic 2: Finding and Browsing Schedules

### US-002 | Search Uploaded Schedules by School or Franchise

**As a** school administration user
**I want to** list the uploaded schedules of one school or of the Yamaha License Centre franchise
**So that** I can see exactly which classes have already been uploaded for web display

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I enter a school number only, when I press Enter, then the list shows schedules at that school, and the resolved school name appears beside the filters.
- Given the school number I enter does not exist in the school master, when I press Enter, then message "Please enter school#." is shown and the search is not run.
- Given I enter the franchise id 100 only, when I press Enter, then the list shows the schedules of the Yamaha License Centre (class type 2 only), and the name field shows "Yamaha License Centre".
- Given I enter a franchise id other than 100, when I press Enter, then message "Enter Franchise =100 for Yamaha License Centre" is shown and the search is not run.
- Given I enter both a school number and a franchise id, when I press Enter, then the search is not run and message "Please enter School# or 100 for Franchise." is shown, with both fields highlighted.
- Given I leave both the school and the franchise blank, when I press Enter, then the list covers all uploaded schedules and the name field shows the hint "Blank for all /For Franchise =100".
- Given I use a school filter, when the list is built, then rows for schools I am not authorised for (per the shared school-access authority check) are hidden.
- Given I use a franchise-only or unfiltered search, when the list is built, then no per-school authority check is applied (known gap).
- Given more than 12 schedules match, when the list is displayed, then only the first 12 rows are shown; there is no page handling (known gap).

Business Rules Covered: BR-003, BR-004, BR-005, BR-006, BR-013

Notes for Business Owners: the business meaning of class type '2' in franchise mode cannot be determined from source code (the schedule file SWSNSD is not staged). There is no date filter in this module: the "uploaded" scope is decided inside the schedule file and cannot be verified from the staged source.

User Interface: UPLOADED Web Class Schedule Enq main screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: Key Entry / list display. Action keys: Cmd01, Enter.

### US-003 | Narrow the List with Course, Class Type and Day Filters

**As a** school administration user
**I want to** add optional filters for course, class type and day of week
**So that** I can focus on the specific kind of class I am checking

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given I enter a course code of up to 8 characters, when the list is rebuilt, then only rows whose course code matches are listed.
- Given I enter a class type character, when the list is rebuilt, then only rows whose class type matches are listed.
- Given I enter a day character, when the list is rebuilt, then only rows whose day code matches are listed.
- Given I leave a filter blank, when the list is rebuilt, then that filter is ignored.
- Given I changed any search field, when I press Enter and validation passes, then the list is cleared and reloaded under the new criteria before the screen redisplays.

Business Rules Covered: BR-007, BR-011

Notes for Business Owners: unlike the sibling module SWS580, all three filter values are matched against the schedule record itself -- no master lookups are involved, so a filter can only exclude rows whose stored value differs.

User Interface: UPLOADED Web Class Schedule Enq main screen. Mode: Key Entry. Fields visible: Course, Class Type, Day (row 5 of the screen).

### US-004 | Review the Uploaded Schedule Details for Each Listed Row

**As a** school administration user
**I want to** read the key business details of each listed uploaded schedule in one row
**So that** I can verify the schedule data without opening the detail

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is listed, then the row shows school name, course code, class type, comm. date, day code, start time, end time and fee.
- Given a schedule is listed, when the row is built, then every displayed value is copied straight from the schedule record -- there is no fee arithmetic, no GST calculation and no master enrichment in this module.
- Given the end time of a schedule, when the row is built, then the end time column shows it with a colon edit pattern (unlike sibling module SWS580, which dropped its end-time column).
- Given the fee of a schedule, when the row is built, then the fee column shows the stored fee with an edit pattern; no GST or months multiplier is applied.

Business Rules Covered: BR-008, BR-012

Notes for Business Owners: because the values come straight from the schedule file (SWSNSD, not staged), their formatting and meaning can only be fully confirmed against the live file definition.

User Interface: UPLOADED Web Class Schedule Enq result subfile (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: list display (12 rows). Columns: I, School/Franchise, Course, Type, Comm. Date, Day, Start, End, Fee.

## Epic 3: Detail

### US-005 | View the Detail of One Listed Schedule

**As a** school administration user
**I want to** mark a listed row with 'I' and open its detail
**So that** I can inspect the full schedule record behind a listed row

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is marked with 'I', when I press Enter, then the detail program (SWS582) is called with the row's course code, class type, school name, day code, start time and start date.
- Given the detail program returns, when the enquiry redisplays, then the 'I' mark on that row has been cleared.
- Given a row is marked with a character other than blank or 'I', when I press Enter, then message "Please select by 'I' only !" is shown, the selection column is highlighted, the subfile is repositioned to that row and the screen redisplays.
- Given several rows are marked, when I press Enter, then only the first marked row is processed.
- Given the detail program, when I ask what it displays or whether it changes data, then the answer is: Unable to determine from source code (SWS582 is not staged).

Business Rules Covered: BR-009, BR-012

Notes for Business Owners: the selection field accepts the check-validated character 'I'; the detail view itself is out of scope of the staged source.

User Interface: UPLOADED Web Class Schedule Enq main screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: list display + selection. Action keys: Enter (process selection), Cmd01.

## Epic 4: Error Feedback

### US-006 | Get Clear Feedback When a Search Is Rejected

**As a** school administration user
**I want to** see a clear message and highlighted field when my search is rejected
**So that** I know exactly what to correct

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given the previous display produced an error, when the screen redisplays, then the old message and all error highlights are cleared before processing.
- Given both school and franchise are entered, when I press Enter, then message "Please enter School# or 100 for Franchise." is shown and the school and franchise fields are highlighted.
- Given an unknown school number, when I press Enter, then message "Please enter school#." is shown.
- Given a franchise id other than 100, when I press Enter, then message "Enter Franchise =100 for Yamaha License Centre" is shown.
- Given a selection mark other than 'I', when I press Enter, then message "Please select by 'I' only !" is shown and the selection column is highlighted.

Business Rules Covered: BR-003, BR-009, BR-012

Notes for Business Owners: all six messages are embedded as data lines in the program source and selected by number; they are not held in a message file (modernisation consideration).

User Interface: UPLOADED Web Class Schedule Enq overlay screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: error line (row 21, red) plus field highlights; hint line shows "Cmd 01 = Return" and "I = View Detail".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | Controller behaviour (pre-auth, job setup) cannot be determined from source code; access relies on the calling menu and IBM i object authority. | All |
| Schedule file (SWSNSD) not staged | The "uploaded" classification, key order and field contents cannot be verified from source code; the meaning of class type '2' in franchise mode is unknown. | US-002, US-004 |
| SWS582 not staged | Detail view behaviour cannot be determined from source code. | US-005 |
| Dead definitions and untested indicators | Unused key list KEYS1 and unused start-up date conversion; screen-header chain not-found indicator never tested; indicator 89 reset but unreferenced. No effect on the listed behaviour. | US-001 |
| Authority gap | Per-school authority check only on school-filtered searches; franchise-only/unfiltered searches are not authority-filtered. | US-002, US-004 |
| 12-row page cap | No page handling; matches beyond 12 rows are silently not shown. | US-002, US-004 |
| No date filter, no print | Unlike sibling module SWS580, this module offers no date-range filter and no print function. | US-002 |
| Unused date conversion | The start-up date conversion computes a value that is never used; dead code only. | US-001 |
| Staging artefacts | Replacement-character bytes in the sequence-number area of several staged RPG lines; column-7 ground truth verified 297/82/0. | All |

## Considerations for Modernisation

1. Remove the dead definitions (unused key list KEYS1, unused start-up date conversion, unused work areas) and test or consciously drop the untested screen-header not-found indicator.
2. Add subfile paging (or a full-list report) so matches beyond 12 rows are visible.
3. Extend the school-authority check to franchise-filtered and unfiltered searches.
4. Externalise the six embedded messages into a message file.
5. Replace the indicator-driven flow with structured code; remove the unused date conversion and unused work areas / key list.
6. Document the "uploaded" population rule inside SWSNSD (or its access path).

---
*End of User Stories -- UPLOADED Web Class Schedule Enq (SWS581, S No 711)*
## 9A. Embedded ERD (Business View)

# UPLOADED Web Class Schedule Enq
## Entity Relationship Diagram (Business View)

> **Module:** UPLOADED Web Class Schedule Enq (SWS581 -- no CLP staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SWSNSD, TBLSTR, MENUPRF, SCHUALL1 (over SCHUAL), MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Uploaded Web Schedule | SWSNSD | Not staged; read sequentially in file order from the top | Read-only source of every listed row: school number, school name, course code, type, class type, day code, day display, comm. date, start time, end time, fee |
| School Master | TBLSTR | School number | Read-only: school name resolution beside the filters and existence check of the entered school number |
| User Profile | MENUPRF | User profile (signed-on name) | Read-only: resolves the signed-on user to a user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | School number + authority flag ('Y') + school reference | SCHUAL physical file not staged. Read-only: start-up prefill of the school filter; also consulted inside the SGM527 authority utility |
| Screen Header Control | MENUCTL | Fixed control record | Fills the standard screen header area once at start; not a business master |

This module updates no entity. All files are opened read-only; the only writes are to the display subfile.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    UPLOADED_WEB_SCHEDULE {
        numeric school_number
        string school_name
        string course_code
        string schedule_type
        string class_type
        string day_code
        string day_display
        date comm_date
        numeric start_time
        numeric end_time
        numeric fee
    }
    SCHOOL_MASTER {
        numeric school_number
        string school_name
        string school_short_name
    }
    USER_PROFILE {
        string user_profile
        numeric user_number
    }
    SCHOOL_USER_AUTHORITY {
        numeric school_number
        string authority_flag
        numeric school_reference
    }
    SCREEN_HEADER_CONTROL {
        string screen_header_fields
    }
    UPLOADED_WEB_SCHEDULE }o--|| SCHOOL_MASTER : "school filter validated against school master"
    USER_PROFILE ||--o| SCHOOL_USER_AUTHORITY : "profile has authority record"
    SCREEN_HEADER_CONTROL ..> UPLOADED_WEB_SCHEDULE : "screen header control chained at start"
```

## 3. Entity Definitions

### 3.1 Uploaded Web Schedule (SWSNSD)

Read-only. Accessed by positioned read: positioned at the top of the file (set-low on low-values), then read sequentially. The file definition is NOT staged; the fields below are inferred from their use in the staged program and from the display-file record layout. The "uploaded" classification of the records cannot be determined from source code.

| Field | Type | Business meaning |
|---|---|---|
| school number | numeric (3,0 per hidden display copy) | Store/school the schedule belongs to; matched against the school filter and passed to the school-authority utility |
| school name | character (28 to 40 per display copies) | Shown in the School/Franchise column; the longer form is passed to the detail program |
| course code | character (8) | Matched by the course filter; shown in the Course column |
| schedule type | character (1) | In franchise mode (filter 100) only type '2' rows are listed; business meaning of '2' cannot be determined from source code |
| class type | character (1) | Matched by the class-type filter; shown in the Type column |
| day code | character (1) | Matched by the day filter; held hidden on the row and passed to the detail program |
| day display | character (3 per display copy) | Shown in the Day column |
| comm. date | date (display width 14; hidden 20-char form) | Shown in the Comm. Date column; the hidden form is passed to the detail program |
| start time | numeric (4,0) | Shown in the Start column with a colon edit pattern; passed to the detail program |
| end time | numeric (4,0) | Shown in the End column with a colon edit pattern |
| fee | numeric (5,2) | Shown in the Fee column with a three-decimal edit pattern; no GST or multiplier is applied |

### 3.2 School Master (TBLSTR)

Read-only. Chained by school number (staged definition, "MMS Store Table").

| Field | Type | Business meaning |
|---|---|---|
| school number | numeric (3,0) | Key; the entered school filter is matched against it |
| school name | character (30) | Shown beside the filters when the school filter resolves |

### 3.3 User Profile (MENUPRF)

Read-only. Chained by user profile (staged definition, unique key).

| Field | Type | Business meaning |
|---|---|---|
| user profile | character (10) | Key; the signed-on user name |
| user number | packed (5,0) | Resolved user number used by the school-authority utility; 0 when the profile has no entry |

### 3.4 School User Authority (SCHUALL1 over SCHUAL)

Logical file staged; physical file SCHUAL NOT STAGED. Chained by (user number, authority flag 'Y') at start-up only; also consulted inside the SGM527 authority utility.

| Field | Type | Business meaning |
|---|---|---|
| school number | per logical key | First key part; matched against the user number |
| authority flag | per logical key (descending) | Second key part; 'Y' selects the authority record |
| school reference | per logical key | Third key part; its value prefills the school filter |

### 3.5 Screen Header Control (MENUCTL)

Read-only. Chained once at start by a constant; failure is not tested. Supplies the standard screen header fields referenced by the display file. Not a business master.

## 4. Relationship Descriptions

1. UPLOADED_WEB_SCHEDULE to SCHOOL_MASTER: the entered school filter is validated against the school master at search time (existence check); the resolved school name is shown beside the filters. Listed rows are NOT enriched from the master -- the row's school name comes straight from the schedule record.
2. UPLOADED_WEB_SCHEDULE to SCHOOL_USER_AUTHORITY (indirect, via SGM527): when a school filter is used, every candidate row's school number is checked with the shared authority utility for the signed-on user; rows for unauthorised schools are hidden. The utility's own file accesses (SCHUAL, plus the school-loop and school-extra masters it consults) are documented with that program.
3. USER_PROFILE to SCHOOL_USER_AUTHORITY: the signed-on user's profile is resolved to a user number and chained (with flag 'Y') to the authority list; the found record prefills the school filter at start-up.
4. SCREEN_HEADER_CONTROL to UPLOADED_WEB_SCHEDULE: non-identifying dashed relationship -- the control record only supplies the screen header at start-up.

## 5. Key Design Notes

1. The schedule file (SWSNSD) is not staged; its key order is irrelevant to the program (the list is read sequentially in file order), but its "uploaded" classification and its field definitions cannot be determined from source code. Migrations must re-derive both from the live system.
2. This module performs no master enrichment and no fee arithmetic: unlike the sibling module SWS580, every displayed value is copied straight from the schedule record, so the entity model has no course, course-unit, fee-term, calendar or GST relationships.
3. The per-row authority check is a property of the search path only (school-filtered searches); it is not a persisted relationship.
4. The franchise convention is a fixed literal: franchise id 100 stands for the Yamaha License Centre, and in that mode only schedule type '2' rows are listed. Neither the franchise master nor the meaning of type '2' is visible from the staged source.
5. All date handling is minimal: the system date is fetched for the screen header only; the start-up conversion of that date is computed but never used (dead code).
6. The detail program (SWS582) is external to this entity model; the relationship between the uploaded schedule record and whatever record SWS582 displays cannot be determined from source code.

## 6. Known Gaps and Migration Notes

1. SWSNSD, SCHUAL are not staged: their full definitions cannot be verified. Migrations must re-derive the schedule file field list (inferred above from usage) and the authority file contents from the live system.
2. SWS582 (detail program) is not staged; its inputs are the row's course code, class type, school name, day code, start time and start date, but its entity usage cannot be determined from source code.
3. The school-authority entity (SCHUAL) is consulted for the start-up prefill and inside SGM527; the utility's additional file accesses (school-loop records, school-extra master) are documented with SGM527.
4. The start-up and validation chains use the standard house polarity (resolved values when the record is found, defaults when not found), identical to the sibling module SWS580; no entity-level anomaly exists. The key list KEYS1 and the start-up date conversion are dead definitions (catalogued in the BR wiki Known Gaps).
5. No referential integrity is enforced by this module; the schedule file may hold school numbers with no school-master record, and the program does not reconcile them.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS581 (S No 711), built from staged SWS581.RPG + SWS581FM.DSPF; no CLP staged |

---
*End of ERD -- UPLOADED Web Class Schedule Enq (SWS581, S No 711)*
## 10. Validation Rules

| # | Validation point | Condition checked | On failure (message / screen effect) | Recovery |
|---|---|---|---|---|
| V1 | School and franchise mutual exclusion | Both school number and franchise id entered | Message 04 "Please enter School# or 100 for Franchise." on the red line; both ID fields highlighted; list not reloaded | User clears one of the two; the check re-runs on the next Enter |
| V2 | School number existence (school-only search) | School number must exist in the school master | Message 05 "Please enter school#."; school field highlighted; redisplay | User corrects the number |
| V3 | Franchise id value (franchise-only search) | Franchise id must equal 100 | Message 06 "Enter Franchise =100 for Yamaha License Centre"; franchise field highlighted; redisplay | User enters 100 |
| V4 | Row selection marker | Must be blank or 'I' | Message 03 "Please select by 'I' only !"; the selection column is highlighted; the subfile is repositioned to the offending row; redisplay | User corrects or clears the marker |

Notes:

- The red message line and all error highlights (indicators 21-26) are cleared at
  the start of every display round, so only the latest error is ever visible.
- V2/V3 are skipped when both ID fields are blank (blank = search all; the hint
  message is shown instead).
- The course, class type and day filters carry no validation: a non-matching
  filter silently skips rows (and their highlight indicators -- indicator 26 --
  are defined but never set by the program).
- No validation exists on the SWS582 return path; whatever that program does is
  its own business (Unable to determine from source code).

## 11. Business Objects

| Object | Kind | Source / origin | Purpose in this module |
|---|---|---|---|
| Uploaded schedule record | Business master data (read-only) | Schedule file (not staged) | Every listed row: school, course, type, dates, times, fee |
| School master | Business master data (read-only) | Staged (MMSRC) | School-filter validation and school-name resolution |
| User profile / school user authority | Control data (read-only) | Staged | User number resolution and start-up school-filter prefill |
| Screen header record | Control data | Staged | Standard screen header area, read once at start |
| Search criteria | Session input | Search screen | School / franchise / course / class type / day |
| Listed rows (subfile) | Session working data | Loaded from the schedule file | Browsable result list; carries hidden working copies of the row values |
| Session user number | Session input | Resolved at start-up from the signed-on profile | Authority checks and hand-off to SWS582 |

## 12. Database Analysis

### 12.1 Files and access

| File | Declared capability | Access operations in source | Written? |
|---|---|---|---|
| SWSNSD (schedule file, list source) | Keyed, input | SETLL at low values once per load, then sequential READ to end of file | No |
| TBLSTR (school master) | Keyed, input | CHAIN once per school-only search | No |
| MENUPRF (user profile) | Keyed, input | CHAIN once at start | No |
| SCHUALL1 (school user authority) | Keyed, input | CHAIN once at start (user number + flag 'Y') | No |
| MENUCTL (screen header control) | Update-capable declaration, but only CHAIN is ever coded | OPEN / CHAIN / CLOSE at start (failure not tested) | No |
| SWS581FM (display file) | Work station | EXFMT of the search screen each round; subfile row write (load), chain/read (selection scan), update (marker clear / error reposition) | n/a (display) |

No file is opened for update in practice; the module is strictly read-only.

### 12.2 Keys and ordering (inferred -- file definitions not staged)

- The schedule file is positioned at low values and read forward; no key ordering
  is assumed beyond "top of file to end". The file's own ordering (and its
  "uploaded" classification) cannot be determined from source code.
- School master: chained by school number (staged definition).
- User profile: chained by user profile (staged definition).
- School user authority: chained by user number + authority flag 'Y' + school
  reference (staged logical).
- Screen header control: chained by a fixed control-record key (constant 1).

### 12.3 Field usage (inferred from program usage only)

See the embedded ERD (section 9A) for the field-level business definitions. Two
points deserve emphasis:

- Row values are copied straight from the schedule record with no master lookups
  and no enrichment: the listed data is exactly what the schedule file holds.
- The comm. date is moved as-is (character move) into both the 14-position
  display form and the 20-position hidden form passed to the detail program; no
  date conversion is applied to row dates. Times and the fee are moved as numeric
  (zoned) values.

### 12.4 ERD (Business View)

Full entity definitions, relationship descriptions and design notes: section 9A
(embedded ERD, verbatim from SWS581-ERD.md). Mermaid source (same as section 9A):

```mermaid
erDiagram
    UPLOADED_WEB_SCHEDULE {
        numeric school_number
        string school_name
        string course_code
        string schedule_type
        string class_type
        string day_code
        string day_display
        date comm_date
        numeric start_time
        numeric end_time
        numeric fee
    }
    SCHOOL_MASTER {
        numeric school_number
        string school_name
    }
    USER_PROFILE {
        string user_profile
        numeric user_number
    }
    SCHOOL_USER_AUTHORITY {
        numeric school_number
        string authority_flag
        numeric school_reference
    }
    UPLOADED_WEB_SCHEDULE }o--|| SCHOOL_MASTER : "school filter validated against school master"
    USER_PROFILE ||--o| SCHOOL_USER_AUTHORITY : "profile has authority record"
```

## 13. Data Flow

| Step | Input | Processing | Output |
|---|---|---|---|
| 1 | Menu selection | Menu calls SWS581 directly (no CLP staged) | Enquiry starts |
| 2 | Signed-on profile | User profile chain; authority-record chain; date utility | User number, prefilled school filter, header date |
| 3 | Search criteria | Position schedule file, apply franchise/school/authority/course/day/class-type tests per record, copy row values straight from the record | Subfile rows on screen |
| 4 | Enter with edited criteria | Re-validate and reload | New row set, or error line + highlighted fields |
| 5 | Row marker 'I' | CALL SWS582 (course code, type, long school name, day code, start time, long date form) | Detail enquiry runs (not staged); on return the marker is cleared and the screen redisplays |
| 6 | Cmd 01 at any point | Exit idiom: end the program | Return to menu, no data changed |

No output flows to any file, spool file, job queue or message queue anywhere in
the module.

## 14. User Interface Analysis

### 14.1 Search screen (SCRN1 with SCRN2 subfile rows, SCRN3 legend)

Green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'; program name
'SWS581' in the corner.

| Screen area | Content | Type | Behaviour |
|---|---|---|---|
| Top row | Program name; screen header (referred from the control record); Date (SCDATE output, highlighted yellow, date edit word) and Time | Output | Header refreshed each display round |
| Row 2 | Constant title: Sch UPLOADED Web Class Schedule Enquiry | Output | Constant |
| Row 4 | "YMS Sch/Franchise:" school number input, separator, franchise id input (edit code Z), resolved name output (50 chars) | Input / Output | School and franchise are mutually exclusive (V1); school existence check V2; franchise value check V3; highlight indicators 22/24 on failure |
| Row 5 | Course (8), Class Type (1), Day (1) filter inputs | Input | Optional filters; highlight indicator 26 defined but never set by the program |
| Rows 7-8 | Column headers: School / Class / Total band, then I / School-Franchise / Course / Type / Comm. Date / Day / Start / End / Fee | Output | Constant |
| List | Subfile, 12 rows per page: selection marker, school name (blue), course code (white), class type (pink), comm. date, day (white), start time (yellow), end time (pink), fee (green) | Output / Input | Loaded from the schedule file (section 3.3); hidden fields carry the row's working values (school number, day code, type, long name, long date) |
| Sel column | 1-character check field per row | Input | Validated (V4): 'I' opens the detail, any other mark errors |
| Legend (SCRN3) | "Cmd 01 = Return", "I = View Detail" | Output | Written before every screen display |
| Error line | 60-character red message line (screen line 21) | Output | Cleared each round; shows the latest error |

### 14.2 Command keys

| Key | Handling | Notes |
|---|---|---|
| Cmd 01 (F1, Return) | Enabled (CF01); the exit idiom near the top of each round ends the program | Advertised in the legend; CF01 is the only command key on SCRN1 |
| Enter | CHANGE(02): a change to the search criteria reloads the list; unchanged criteria fall through to the row-selection scan | |

### 14.3 Input readiness and locking

Failed fields are highlighted (reverse image / color) until the next validation
round; on a bad selection marker the subfile is repositioned to the offending row.
The screen uses KEEP and the display file sets CHGINPDFT(CS), the family convention
that maps the function-key indicators to the command-key indicators used by the
program (section 23.2). System messages are directed to screen line 24
(MSGLOC(24)).

## 15. Reports

None produced by this program. The display file carries the file-level PRINT
attribute (a family convention), but the program contains no print operation and
no printer file is staged; unlike sibling SWS580 there is no print command key.
This module is a pure screen enquiry.

## 16. External Interfaces

| Interface | Direction | Purpose | Availability |
|---|---|---|---|
| SWS582 | Outbound call (on 'I' selection) | Schedule detail viewer; receives course code, type, long school name, day code, start time, long date form | Not found |
| SGM527 | Outbound call (per row, school-filtered searches only) | School access authority check (user number, school code; returns Y/N) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Outbound call (start-up) | Screen system date with century | Available (CTLSRC) |
| DAT507 | Outbound call (start-up) | Date format conversion (result unused -- dead code) | Available (CTLSRC) |

No batch job submission (no SBMJOB, no SBMPGM), no job-queue message (no MSGJOBQ),
no data-queue or API interface anywhere in the staged source.

## 17. Error Handling

| Situation | Detection | Response |
|---|---|---|
| Both school and franchise entered | Value comparison | Message 04 on the red line; both ID fields highlighted; redisplay |
| School number not in the school master | Chain not-found indicator | Message 05; school field highlighted; redisplay |
| Franchise id not equal to 100 | Value comparison | Message 06; franchise field highlighted; redisplay |
| Row marker not blank / 'I' | Value comparison | Message 03; selection column highlighted; subfile repositioned to the row; redisplay |
| Screen header record not found | Chain not-found indicator | NOT HANDLED: the program proceeds without any message (house pattern; section 23.4) |
| User profile not found | Chain not-found indicator | Handled -- user number set to 0 |
| Authority record not found | Chain not-found indicator | Handled -- school filter stays 0 (blank); the search covers all schools |
| SWS582 called program | Call only | Whatever it reports is its own business; on return this program redisplays (Unable to determine from source code for its internals) |

Error texts (verbatim, message table declared at line 18, data lines 292-297 at
the end of the source):
"Blank for all /For Franchise =100" (hint, name field), "Yamaha License Centre"
(franchise name, name field), "Please select by 'I' only !", "Please enter
School# or 100 for Franchise.", " Please enter school#." (leading space as
staged), "Enter Franchise =100 for Yamaha License Centre".

## 18. Security

| Layer | Control | Detail |
|---|---|---|
| Entry gate | Calling menu + IBM i object authority | No CLP staged; no SGM580/GETUSR call in the staged entry point (rule 10.4). Controller behaviour: Unable to determine from source code |
| Session | User number resolution | The signed-on profile is resolved to a user number at start-up (0 when unknown); used for authority checks and the call hand-off |
| Start-up prefill | School authority record | The user's authority record (user number + flag 'Y') prefills the school filter when found; clearing the field allows an unfiltered search |
| Per-record | School-access authority utility | Only when a school filter is entered: SGM527 checks the signed-on user against each row's school; unauthorised rows are hidden |
| Data protection | Read-only | No file is written anywhere in the module |

Risk: the per-record authority check is gated on the school filter. A user who
searches by franchise (100) -- or by nothing -- can see rows (school name, course,
fee) for schools outside the user's authority list. Whether the calling menu blocks
this cannot be determined from source code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> RPG[SWS581 enquiry programme - called directly, no CLP staged]
    RPG --> D10[DATE10 screen date with century]
    RPG --> D507[DAT507 date conversion - result unused]
    RPG --> D527[SGM527 school authority check - school-filtered searches]
    RPG --> P582[SWS582 detail viewer - Not found]
```

All calls are synchronous. There is no batch layer: the module never submits a job.

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> RPG[SWS581 RPG programme]
    RPG --> DSPF[SWS581FM display file]
    RPG --> HDR[MENUCTL screen header file]
    RPG --> PROF[MENUPRF user profile file]
    RPG --> AUTH[SCHUALL1 school user authority logical]
    RPG --> SCH[Schedule file SWSNSD - Not found]
    RPG --> STR[TBLSTR school master]
    RPG --> DATEU[DATE10 and DAT507 date utilities]
    RPG --> AUTH2[SGM527 school authority utility]
    RPG --> P582[SWS582 detail viewer - Not found]
```

## 21. Logical Architecture

The module follows the family's standard two-part pattern (no controller in this
case):

1. **Presentation + logic (SWS581):** one RPG programme with a GOTO-driven main
   loop (START tag) and two subroutines -- NEWOPT (clear, position, invoke the
   loader) and LDSFLE (read loop, filters, authority check, straight row copy, row
   write). Error handling is inline at each validation point; the exit path
   converges on the END tag (set last record, return).
2. **Data (read-only):** the schedule list source, the school master for
   validation/name resolution, the user / authority control files, and the shared
   screen header control record.

Cross-cutting concerns: date handling is delegated to the shared date utilities
(only the header date is actually used); screen layout entirely to SWS581FM; the
subfile pattern (control record, row format, legend record) is the house standard
for list enquiries; the CHGINPDFT(CS) command-key mapping is the family convention
(section 23.2).

## 22. Diagram Index

| Figure | File | Mermaid source | Status |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Section 5.2 | to be rendered separately |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | Section 20 | to be rendered separately |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | Section 19 | to be rendered separately |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 9A (Embedded ERD) and Section 12.4 | to be rendered separately |

## 23. Technical Observations

These observations are recorded exactly as found in the staged source; they are
anomalies and house idioms, not prescriptions.

### 23.1 Staging layout and comment classification

The staged RPG uses the family's shifted column layout: spec letters sit at column
7, several change identifiers occupy the sequence-number area (columns 1-6
region), and the message table at the end of the source is left-aligned.
Classification follows the column-7 rule exclusively: a line is commented only when
column 7 is '*' or '-'. For SWS581.RPG: 297 lines, 82 commented (column 7 '*'), 0
with column 7 '-', the remaining 215 lines treated as ACTIVE. Replacement-character
bytes occur in the sequence-number area of several lines (5-8, 17, 19, 22, 29, 69,
87, 93-94, 139, 189, 216, 283, 290-291); they are staging artefacts outside column
7 and carry no business meaning. The trailing message data lines (292-297) are
ACTIVE content per the column-7 rule.

### 23.2 The command-key idiom (KA / 02)

The display file sets CHGINPDFT(CS) (family convention). Under that convention the
function-key indicators map to the command-key indicators the program tests:

- Line 95 'KA GOTO END' -- Cmd 01 (F1, Return): ends the module at the top of each
  display round. Corroborated by the legend "Cmd 01 = Return" and CF01 on the
  screen. SCRN1 defines no other command key (no CF05: this module has no print
  function).
- Line 143 '02 DO' block -- CHANGE(02): the control-record change indicator; when a
  search field was edited, the list is reloaded.
- Line 90 'MOVEA 000000 *IN,21' -- clears highlight indicators 21-26 at the start
  of every display round. Indicators 22, 24, 25 and 26 are used by the display
  file; 21 (and 23) are not referenced by it.

### 23.3 Dead logic (all verified against column 7)

| Item | Lines | Status |
|---|---|---|
| Key list KEYS1 (franchise id + constant 100) | 52-55 | DEAD: defined but referenced by no chain or setll (the franchise check is a plain value comparison, line 132) |
| Start-up date conversion (SCDATE DMY to internal YMD into WSYSD) | 74-79 | DEAD: WSYSD is computed but never read by any other active line |
| Work areas SDATE / TEMYY / TEMMM / TEMDD / XXYY / XXYMD | 30-36 | DEAD: never referenced by any active line |
| Work areas STIME family and ETIME family | 37-44 | DEAD: never referenced by any active line |
| ENDWSD tag | 283 | DEAD: tag defined but no branch targets it; the read loop exits via ENDDO |
| Indicator 89 reset | 114 | Effectively dead: SETOF 89 is coded just before the school-master chain, but indicator 89 is not referenced by the display file |
| Highlight indicators for Course / Class Type / Day | DSPF row 5 | Defined (indicator 26) but never set by the program: the three filters can only silently skip rows, never fail validation |

### 23.4 Tested and untested not-found indicators

- MENUCTL chain (line 58): the not-found indicator (99) is never tested after the
  chain; if the screen header record is missing, the program continues silently.
  House pattern shared with sibling modules, but still a gap.
- MENUPRF chain (line 61): handled -- resolved from the profile when found (line
  62); user number set to 0 when not found (line 63).
- SCHUALL1 chain (line 65): handled -- school filter prefilled from the authority
  record's school reference when found (line 67); set to 0 when not found (line
  66), so the search simply covers all schools.
- TBLSTR chain (line 115): handled -- school name resolved when found (line 117);
  message 05 path when not found (lines 118-121).
- SCRN2 chain in the selection scan (line 155): handled -- rows are processed only
  when the chain finds them (line 156).
- SCRN2 chained read (line 181): the not-found indicator (99) is coded but not
  tested; the loop is bounded by the saved row count, so this is harmless.

### 23.5 Branch polarity verified standard

The three start-up/validation chains use the standard OPM polarity: the CHAIN
indicator is set when the record is NOT found, so the "found" branches move
resolved values (user number line 62, school prefill line 67, school name line
117) and the "not found" branches apply defaults or errors (lines 63, 66,
119-120). This wiring is identical to the sibling module SWS580 (whose own
documentation treats it as handled). No branch-polarity anomaly exists in this
program.

### 23.6 Authority gap on non-school searches

The per-row authority utility call (lines 232-241) is gated on the school filter
being entered (school number non-zero). Franchise-only and unfiltered searches skip
the check entirely, so rows for schools outside the user's authority can be
listed. Whether the calling menu blocks this cannot be determined from source code.

### 23.7 Subfile capacity and page handling

The subfile holds 13 records with a page size of 12 (display-file keywords SFLSIZ
0013 / SFLPAG 0012). The loader has no page-down or overflow branch: only the
first 12 matching rows are visible; further matches are silently not shown. The
saved row count (line 286) bounds the selection scan to the rows actually loaded;
the subfile record-number field is set to 1 after a load (line 285) and moved to
the offending row on a bad marker (line 161).

### 23.8 Message table mechanism

The six error/hint messages are not held in a message file: a table named ERR is
declared at line 18 (E-spec, "error messages"), and the six message texts sit in
the trailing data lines 292-297, each carrying a right-aligned two-digit entry
number (01-06) in the sequence-number area. Program code selects an entry with
MOVEL ERR,n into the error line or the name field. The mechanism is documented
exactly as staged.

### 23.9 File capability declarations

MENUCTL is declared update-capable but is only ever chained (read). All other
files are declared keyed-input and only chain / read / setll operations are coded;
there are no write, update or delete operations against any file anywhere in the
program.

### 23.10 Date handling

Only the screen header date is date-related: DATE10 fills the header date field
once per session (with century inclusive, displayed through the edit word '  /  /
    '). The single DAT507 conversion at start-up (lines 74-79) computes an internal
date that is never used. Row dates are NOT converted: the comm. date is moved
as-is (character move) into the display and hidden forms (lines 263-266), so the
schedule file stores the date in a form that displays directly. Times and the fee
are moved as numeric values.

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SWS581 | Menu | Interactive enquiry programme (this module; no CLP staged) | Available -- staged with this module |
| SWS582 | SWS581 (on 'I' selection) | Schedule detail viewer | Not found |
| SGM527 | SWS581 (per row, school-filtered searches) | School access authority check (user number + school code; Y/N) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SWS581 | Screen system date with century | Available (CTLSRC) |
| DAT507 | SWS581 | Date format conversion (result unused) | Available (CTLSRC) |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SWS581FM | SWS581 | Enquiry screen (display file: SCRN1 / SCRN2 / SCRN3) | Available -- staged with this module |
| SWSNSD (schedule file) | SWS581 | Uploaded web schedule rows to list (read-only, sequential) | Not found (definition not staged; fields inferred from usage) |
| TBLSTR (school master) | SWS581 | School name resolution and school-filter validation | Available (MMSRC) |
| MENUPRF (user profile) | SWS581 | User number resolution | Available (CTLSRC) |
| SCHUALL1 (school user authority) | SWS581 | Start-up school-filter prefill | Logical staged; the physical file behind it (SCHUAL) Not found |
| MENUCTL (screen header control) | SWS581 | Screen header record | Available (CTLSRC) |

### A.3 Not-found summary

SWS582 (the detail viewer opened by the 'I' selection), the schedule file SWSNSD
(list source) and the school authority physical file SCHUAL are not staged.
Everything else this module calls or reads is staged in the shared sub-program
staging area, the CTLSRC/MMSRC-confirmed control and master files, or with this
module.

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced in the
staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SWS581.RPG | RPG | 01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq\SWS581.RPG |
| SWS581FM.DSPF | DSPF | 01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq\SWS581FM.DSPF |

Full text is in the staged source folder. Modification history as staged: created
by Janice Tay 06/12/2023 ("School Uploaded Web Class Schedule Enquiry"); the
display file carries maintenance stamps of 06-07 December 2023 (TAYLH) and older
family stamps (1991 VINCENT, 2011 QPGMR). Dead logic is catalogued in section
23.3.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 297 lines, 82 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| DATE10 | SWS581 | Outbound call (start-up) | Screen system date with century (once per session; fills the header date field) |
| DAT507 | SWS581 | Outbound call (start-up) | Date format conversion (SCDATE DMY to internal YMD); the result is never used (dead code, section 23.3) |
| SWS582 | SWS581 | Outbound call (on 'I' selection) | Schedule detail viewer; receives course code, type, long school name, day code, start time, long date form. Program Not found in staging |
| SGM527 | SWS581 | Outbound call | School access authority check per candidate row, only when a school filter is entered |

Total CALL statements traced: 4 in SWS581 (DATE10 x1, DAT507 x1, SWS582 x1, SGM527
x1), all synchronous; no SBMJOB, no SBMPGM, no MSGJOBQ -- no asynchronous job
submission anywhere.

### D.2 File I/O

| File | Program | Access |
|---|---|---|
| SWS581FM | SWS581 | EXFMT search screen (SCRN1) each round; legend (SCRN3) written before display; subfile rows (SCRN2) written on load, chained/read during the selection scan, updated to clear a marker or reposition on a bad mark |
| MENUCTL | SWS581 | OPEN / CHAIN (single control record, not-found indicator untested) / CLOSE at start |
| MENUPRF | SWS581 | CHAIN by the signed-on profile once at start |
| SCHUALL1 | SWS581 | CHAIN by user number + 'Y' once at start |
| SWSNSD | SWS581 | SETLL at low values then READ loop to end of file, on every load; no update operation exists in the source |
| TBLSTR | SWS581 | CHAIN once per school-only search (validation / name resolution) |

---
*End of Functional Specification -- UPLOADED Web Class Schedule Enq (SWS581, S No 711)*
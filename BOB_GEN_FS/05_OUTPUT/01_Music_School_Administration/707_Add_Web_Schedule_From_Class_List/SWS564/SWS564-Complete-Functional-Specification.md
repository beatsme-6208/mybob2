# Add Web Schedule From Class List

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026 | Module S707 | Program SWS564

---

## Document Control

| Item | Value |
|---|---|
| Module | S707 - Add Web Schedule From Class List |
| Program | SWS564 (OPM RPG, fixed-format, interactive) |
| Batch | Batch 11 (S601-S765) |
| Build standard | Business View v2 (BUSINESS_VIEW_PROMPT.md) + S601_S765_DOC_BUILD_INSTRUCTIONS.md |
| Source of truth | Staged local source only; no AS/400 access |
| SWS564.RPG | 1,113 lines; 263 column-7 '*' comments; 0 column-7 '-' lines |
| SWS564FM.DSPF | 276 lines; records SCRN0, SCRN1, SCRN2, SCRN3, SCRN4 |
| Rule 10.4 (no CLP) | No CLP staged for this module; CLP/controller behaviour is "Unable to determine from source code." |
| Untraceable logic rule | "Unable to determine from source code." |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded verbatim)
9. User Stories (embedded verbatim)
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

---

## 1. Executive Summary

SWS564 ("Add Web Class Schedule from Class List", menu name "Add Web Schedule From
Class List") is an interactive OPM RPG program that publishes existing classes
onto the school's web schedule. The user keys a publish window (Date Publish To Web
/ Date Remove From Web); the program scans the school class files for classes that
qualify, shows them in a searchable, paged list, and on the user's accept command
writes one WMT Class Schedule (SGMWSD) record per selected class, with a computed
course fee, a GST rate, the publish window, and a full audit trail.

Key facts established from the staged source:

- **No CLP is staged** for this module. The menu calls the program directly; any
  controller behaviour is "Unable to determine from source code."
- **No program-level authentication** exists inside the RPG (no sign-on, no
  SGM580/GETUSR-style check); the only authorisation logic is the per-school
  authority check (SGM527), applied at search validation (visible) and during the
  candidate scan (silent).
- **No batch job**: no job submission of any kind; everything runs in the user's
  interactive session.
- **One output**: SGMWSD records. No printer file, no report, no other file is
  written.
- **History**: written 15/10/2012 (Janice Tay); amended by TAYLH on 051223 (add
  Class# to SGMWSD) and 240524 (skip class when actual start date is before the
  remove date); an undocumented change marker "27054" wraps the web-unit validity
  scan (see 23.2/O4).

## 2. Program Overview

| Attribute | Value |
|---|---|
| Program name / description | SWS564 - "Add Web Class Schedule from Class List" (header) |
| Type | OPM RPG, fixed-format C-spec logic, interactive workstation program |
| Entry parameters | None (all PARM operations are CALL parameters; the H-spec line "PARM TOG" is a comment) |
| Display file | SWS564FM (WORKSTN, externally described): SCRN0 date entry, SCRN1 browse/search panel (subfile control, OVERLAY on SCRN3), SCRN2 subfile rows (9 per page), SCRN3 legend panel, SCRN4 key picker (OVERLAY) |
| Files read | MENUCTL, MENUPRF, SCHUALL1, INVDAT, OPTIONS, TBLSTR, SGMCLS, SGMCLM, SGMCLML1, SGMCLJ, SGMCLJL1, SGMCCT, SGMCCTL1, SGMCCU, SGMCCUL1, SGMCUF, STCMST, SGMWCD, SGMWCDL1, SGMWSDL3 |
| Files written | SGMWSD (WMT Class Schedule) only |
| Program calls | 19 CALL statements to 13 distinct programs: DAT508, DAT507 (x4), SGM525 (x2), SST510 (x2), SGM526, SWS562, SWS561, TBLF03, TBLF04, SGM527 (x2), SGM601, ARR004, GETGST |
| Subroutines | 9: NEWOPT, LDSFLE, WRTDTL, CRTWSD, GETFEE, RTRGST, TOGGLE, SETSRC, KEYS |
| Arrays | KEY (2 x 30, search-key descriptions), SL (2 x 1, picker selection flags), ERR (20 x 60, message table) |
| Batch / job control | None (no SBMJOB, SBMPGM, MSGJOBQ) |
| Modification history (header) | 051223 TAYLH "Add Class# in SGMWSD"; 240524 TAYLH "Skip class actual start date < Remove date" |

## 3. Functional Specification

### 3.1 Purpose

To let a school administrator publish existing classes to the web schedule in
batches, defined by a publish window, with automatic eligibility filtering, fee
and GST computation, and audit stamping.

### 3.2 Screen inventory

| Screen | Record | Role |
|---|---|---|
| Date entry ('SWS564-1') | SCRN0 | Key Date Publish To Web and Date Remove From Web; Cmd01 Return, Cmd07 Accept |
| Browse / search ('SWS564-2') | SCRN1 (+ SCRN2 rows) | Search panel (two modes), publish/remove date display, "Now Searching on.." description, paged candidate subfile |
| Legend panel | SCRN3 | Written first, overlaid by SCRN1; carries the command legend (rows 22-24) and the error line |
| Key picker ('SWS564-3') | SCRN4 | "Display Available Searches"; two key rows with selection column; Cmd01 Return, 'X' to Select (anomaly - see 23.2/O6) |

### 3.3 Command keys

| Key | Name | Scope | Action |
|---|---|---|---|
| Cmd01 | Return | all screens | End the program |
| Cmd02 | School | browse | School selector popup (SGM526); the selected school fills the active mode's school field |
| Cmd03 | Course Unit | browse, mode 1 | Unit short-name popup (SWS562); on a hit the unit, its course and the course short name fill the search fields |
| Cmd04 | Search Key Fields | browse | Key picker screen (SCRN4) |
| Cmd05 | Toggle Search | browse | Switch between mode 1 (School/Course/Course Unit/Mth/Day) and mode 2 (School/Class Number), carrying the school number across |
| Cmd06 | Course | browse, mode 1 | Course short-name popup (SWS561, the web-course enquiry program); on a hit the course number and short name fill the search fields |
| Cmd07 | Accept | date screen; browse | Date screen: validate and build the candidate list. Browse: process all rows marked 'X' |

### 3.4 Row action codes (subfile selection column)

| Code | Meaning |
|---|---|
| 'I' | Class details: opens the class-info popup (SGM601) for that row's class on the next pass; the mark is cleared |
| 'X' | Select: queues the row for loading on Cmd07 |

### 3.5 Business processing

1. **Initialisation.** Chain the menu control file for the screen control lines
   (result untested); resolve the internal user number from the menu preference
   file by the signed-on user id (miss: user number 0); pre-fill the mode-1 school
   search field from the user's school access record (chain by user number plus a
   fixed access flag); obtain the screen date (DAT508) and the system date
   YYYYMMDD (DAT507); derive the system year-month; resolve the GST rate once
   (RTRGST: current date from INVDAT, GST version code from OPTIONS entry 7503,
   rate from GETGST).
2. **Date screen.** Validate both dates (order in 6.1); on success default the
   month window from the publish date (first day of its month through +30 days),
   reset the search fields, initialise the search mode (Cmd05 toggle), and build
   the first candidate page.
3. **Candidate build (NEWOPT + LDSFLE).** Choose the most specific school class
   master access path available for the keyed criteria (type+school+course+unit,
   then type+school+course, then type+school, then type, then lowest-value
   restart), read rows through it, apply the filter chain (6.4), resolve the class
   subject schedule row, teacher name (STCMST + ARR004), and write subfile rows
   nine per page.
4. **Browse and search.** On every pass: clear the error line and field locks;
   process the recognised command; when search criteria changed (indicator 02)
   rebuild the list; on page roll (indicator 03) load the next page. Validation
   of search fields runs per mode (6.2/6.3).
5. **Detail processing.** 'I' marks open the class-info popup (mark cleared,
   subfile updated). Cmd07 with a non-empty subfile walks the rows; each 'X' row
   runs CRTWSD: fee lookup (6.5); zero fee means silent skip; otherwise the
   SGMWSD record is built (6.6 payload) and written. After the walk the program
   returns to the date screen for the next batch.
6. **Exit.** Cmd01 ends the program from any screen.

### 3.6 Outputs

- SGMWSD (WMT Class Schedule) records - the module's only persistent output.
- No spooled output: no printer file is declared or referenced.
- No batch job, no work files, no message queue usage.

## 4. Logical Application Structure

### 4.1 Main loop map

| Tag | Line | Role |
|---|---|---|
| START | L162 | EXFMT SCRN0 (date screen); validation chain follows |
| RELOAD | L276 | EXSR NEWOPT (rebuild list with new criteria) |
| SCR01 | L279 | WRITESCRN3 + EXFMT SCRN1 (browse screen); command processing |
| END | L595 | Set last-record, return (program end) |

### 4.2 Subroutines

| Subroutine | Lines | Role |
|---|---|---|
| NEWOPT | L603-L647 | Clear the subfile; choose the SGMCLML1 access path (KCLS1/KCLS2/KCLS3/type/lowest) for the keyed criteria; call LDSFLE |
| LDSFLE | L652-L857 | Load one page: read class rows, apply the full filter chain, resolve the schedule row and teacher name, write SCRN2 rows |
| WRTDTL | L863-L882 | Resolve the teacher display name (STCMST chain + ARR004), mark the subfile non-empty, write the SCRN2 row |
| CRTWSD | L887-L926 | Build and write the SGMWSD record for one marked class (fee first; zero fee = silent skip) |
| GETFEE | L930-L983 | Fee lookup: unit + school + peak flag with the class start inside the fee window; fallback all-store (quarter 0); fee = tuition + facility + misc + assessment |
| RTRGST | L987-L1012 | GST rate once at init: INVDAT (DATCUR/DATCEN) + OPTIONS 7503 (CTLQAL version code) -> GETGST |
| TOGGLE | L1018-L1040 | Advance the mode counter (1/2), set indicators 41/42, call SETSRC |
| SETSRC | L1046-L1065 | Copy the mode's search-key description into the "Now Searching on.." field; zero/blank the other mode's fields |
| KEYS | L1071-L1092 | Key picker loop: EXFMT SCRN4; on an 'X' mark set the mode from the row, rebuild, redisplay; Cmd01 exits the picker |

### 4.3 Key lists

| KLIST | Members | Use |
|---|---|---|
| KEYS1 | INUSR# + WCHDFS ('Y') | Chain SCHUALL1 at init to pre-fill the school search field |
| KWSDL3 | WFID (1) + school + unit + day + start time + class actual start | Duplicate web-slot check against SGMWSDL3 |
| KCLS1 | class type + school + course + unit | SGMCLML1 access path, most specific |
| KCLS2 | class type + school + course | SGMCLML1 access path |
| KCLS3 | class type + school | SGMCLML1 access path |
| SUBKY2 | class number + day code | SGMCLJ access when a day is specified |
| KEYFEE | unit + QTRNUM (school, then 0) + peak flag | SGMCUF fee lookup |

### 4.4 Constants and conventions

- WFID = 1 (fixed school ID on every written record and in the duplicate-check key).
- WCMTYP = 'N ' (normal class type) in every access path.
- Written record: school type '1', record status 'A'.
- Day codes '1'..'7' map to schedule-day numbers 1..7.
- Class type filter in LDSFLE: skip rows whose type is not 'N'.
- Chain result indicators follow the program convention: indicator ON = record NOT
  found (confirmed at roughly a dozen sites).
- Change-marker lines (columns 1-5 markers such as "-C", "| C", "27054C",
  "05123C", "24054C" with a blank column 7) are ACTIVE code per the fixed-format
  rule; only column-7 '*' (or '-') marks a line as comment.

## 5. Process Flow

```mermaid
flowchart TD
    A[Start SWS564] --> B[Init: screen control lines from MENUCTL]
    B --> C[Init: user number from MENUPRF, miss means zero]
    C --> D[Init: school pre-fill from SCHUALL1]
    D --> E[Init: screen date and system date via DAT508 and DAT507]
    E --> F[Init: GST rate once via INVDAT, OPTIONS 7503, GETGST]
    F --> G[SCRN0 Date Entry Screen]
    G -->|Cmd01| Z[End Program]
    G -->|Cmd07| H{Validate Publish Date: blank, calendar, year range, not past}
    H -->|Fail| I[Error on screen, lock field, stay]
    I --> G
    H -->|Pass| J{Validate Remove Date: blank, calendar, year range, not before publish}
    J -->|Fail| I
    J -->|Pass| K[Default month window from publish date, reset search, init mode]
    K --> L[Build candidate list, nine rows per page]
    L --> M[SCRN1 Browse Screen over SCRN3 legend]
    M -->|Cmd02 or Cmd03 or Cmd06| N[Lookup popups: school, unit, course]
    N --> M
    M -->|Cmd05| O[Toggle search mode, carry school number]
    O --> M
    M -->|Cmd04| P[Key picker screen, then back to browse]
    P --> M
    M -->|Page roll| Q[Load next page of candidates]
    Q --> M
    M -->|Row I mark| R[Class info popup, clear mark]
    R --> M
    M -->|Cmd07 with X marks| S[For each marked row: fee lookup then write SGMWSD]
    S -->|Fee zero| T[Silent skip]
    S -->|Fee found| U[Write record: window, fee, GST, class number, audit trail]
    T --> V[Clear list, return to date screen]
    U --> V
    V --> G
    M -->|Cmd01| Z
```

## 6. Decision Logic

### 6.1 Date validation order (SCRN0, Cmd07)

| Order | Check | Failure message | Lock |
|---|---|---|---|
| 1 | Publish date not blank/zero | "Date Publish To Web must not be blank !" | 27 |
| 2 | Publish date valid calendar (SGM525, flag 'Y' = reject) | "Invalid Date keyed in !" | 27 |
| 3 | Publish date within year range (SST510) | SST510's own text (40-char field) | 27 |
| 4 | Publish date >= system date (both YMD) | "Date Publish To Web cannot be EARLIER than system date." | 27 |
| 5 | Remove date not blank/zero | "Date Remove From Web must not be blank !" | 28 |
| 6 | Remove date valid calendar (SGM525) | "Invalid Date keyed in !" | 28 |
| 7 | Remove date within year range (SST510) | SST510's own text | 28 |
| 8 | Remove date >= publish date (both YMD) | "Date Remove From Web cannot be EARLIER than Date Publish !" | 27 + 28 |

Any failure re-displays the date screen. A plain Enter (no Cmd07) also re-displays
without processing. On success: month window = publish-date month (first day)
through +30 days; search fields reset; mode initialised (indicator 41 on = mode 1).

### 6.2 Mode-1 search validation order (SCRN1)

| Order | Check | Failure message | Lock |
|---|---|---|---|
| 1 | School not zero and exists in TBLSTR | "Please enter valid school number." | 21 |
| 2 | School authority (SGM527, 'Y' = OK) | "You are not authorised to access this school." | 21 |
| 3 | Course short name, if keyed: exists in SGMCCTL1 | "Please enter valid course." | 20 |
| 4 | Course short name, if keyed: exists in SGMWCD (web course) | "Course code is not valid web course code." | 20 |
| 5 | Unit short name, if keyed: exists in SGMCCUL1 | "Please enter valid course unit." | 22 |
| 6 | Unit exists in SGMWCDL1 (web course unit header) | "Course unit is not valid web course unit." | 22 |
| 7 | Web-unit validity scan: some SGMWCDL1 detail for the unit spans the system date (open end date treated as 99999999) | "Course unit is not valid web course unit." | 22 |
| 8 | Year/month, if keyed: month part 01-12 | "Please enter valid month." | 23 |
| 9 | Year/month, if keyed: >= system year-month | "Yr/Month must be greater than system month." | 23 |
| 10 | Day, if keyed: valid via TBLF04 (table SZDAYC) | "Please enter valid day code." | 24 |

Day handling: a day value of '?' opens the TBLF03 day-code list popup; cancelling
restores the previously accepted day. On success the day is remembered, and the
candidate window becomes the keyed year/month (first day) through +30 days.

### 6.3 Mode-2 search validation (SCRN1)

| Order | Check | Failure message | Lock |
|---|---|---|---|
| 1 | School, if not zero: exists in TBLSTR | Shows message 02 "Please enter valid course unit." - copy-paste defect, should be message 01 (school) | 25 |

### 6.4 Candidate filter chain (LDSFLE, in order)

1. Skip rows with class status 'D' (deleted).
2. Skip rows whose class type is not 'N' (normal).
3. Skip rows whose actual start date is on or before the publish date.
4. Skip rows whose actual start date is before the remove date (240524 change).
5. Skip rows with no class master (SGMCLS) record; on a hit copy class number,
   school, sizes and peak flag.
6. Skip rows with no course unit master (SGMCCU) record; copy unit number and
   short name.
7. Skip rows with no web course unit header (SGMWCDL1 by unit short name).
8. Skip rows whose web-unit window does not cover the class actual start date
   (open end date allowed).
9. Mode 1 only: skip on school mismatch, course mismatch, unit mismatch against
   the keyed criteria; skip outside the month window (class start before the
   window start or after window start + 30 days) when a month was keyed.
10. Mode 2 only: skip on school mismatch against the keyed school.
11. Skip rows whose school fails the authority check (SGM527) - silent.
12. Resolve the class subject schedule row: with a day keyed, read SGMCLJ by
    class+day; otherwise read forward via SGMCLJL1. Skip rows that end before the
    window start or have equal start/end dates. If no forward row matches, walk
    backward via SGMCLJL1; with a day keyed, a backward row that does not match
    the day skips the whole class.
13. Duplicate web-slot check: SETLL/READE over SGMWSDL3 by the KWSDL3 key
    (school ID 1 + school + unit + day + start time + class actual start); any
    existing row whose web remove date is on or after the system date skips the
    class (already published for a future slot).
14. Pass: resolve the teacher display name (STCMST chain + ARR004), write the
    SCRN2 row, nine rows per page.

### 6.5 Fee decision (GETFEE, per marked row)

1. Key: unit + class school + class peak flag; scan SGMCUF; a fee window with a
   zero end date is treated as 99999999.
2. First window containing the class actual start date wins; fee = tuition +
   facility + misc + assessment.
3. If the fee is still zero, repeat with store 0 (all stores), same peak flag.
4. Zero fee after both attempts: silent skip (no record, no message).

### 6.6 Written record payload (CRTWSD)

Schedule YYYYMM = system year-month; school ID = 1 (fixed); school number and
name (name from TBLSTR, miss leaves it blank); course unit number; schedule date =
class actual start date; schedule day = day number; start/end time; course fee;
GST rate (resolved once at init); school type '1'; record status 'A'; created and
updated date/time/user (internal user number); web publish date and web remove
date as keyed; course unit code = unit short name; class number (051223 change).

### 6.7 Key picker decision (KEYS)

A row marked 'X' sets the search mode from the row position (row 1 -> mode 1,
row 2 -> mode 2), toggles the indicators, rebuilds the list, and clears the marks.
As written the picker cannot receive an 'X' (the display file restricts the column
to E/R) and the key rows are never populated - see 23.2/O6.

## 7. State Transitions

### 7.1 Screen states

| From | Event | To |
|---|---|---|
| SCRN0 (date) | Cmd07 with valid dates | SCR01 loop (list built) |
| SCRN0 | Cmd07 with invalid dates | SCRN0 (error + locks) |
| SCRN0 | Cmd01 | END (program ends) |
| SCR01 (browse) | Cmd02 / Cmd03 / Cmd06 | popup program, then SCR01 |
| SCR01 | day '?' | TBLF03 popup, then SCR01 |
| SCR01 | Cmd04 | SCRN4 picker, then SCR01 |
| SCR01 | Cmd05 | SCR01 (mode switched, school carried) |
| SCR01 | page roll | SCR01 (next page) |
| SCR01 | row 'I' | SGM601 popup on next pass, mark cleared |
| SCR01 | Cmd07 with 'X' rows | records written, list cleared, back to SCRN0 |
| SCR01 | Cmd01 | END (program ends) |

### 7.2 Row lifecycle

Candidate (passes filter chain) -> listed (selection blank) -> 'I' marked (info
popup, mark cleared) -> 'X' marked (queued) -> written (SGMWSD record) or silently
skipped (zero fee). Rows never reach the list if any filter fails, including the
silent authority skip.

### 7.3 Search mode state

Mode counter TOG cycles 1/2. Mode 1 = indicator 41 on (school/course/unit/month/
day fields active); mode 2 = indicator 42 on (school/class number fields active).
The other mode's fields are zeroed/blanked on every switch (SETSRC). The school
number carries across the toggle (Cmd05 copies it in the active direction).

### 7.4 Session state

No state persists beyond the interactive session. Each session writes SGMWSD
records directly as classes are accepted; there is no commit-control or checkpoint
logic in the source (writes are exposed to normal job-end processing - see
23.2/O14).

---

## 8. Business Rules

# Add Web Schedule From Class List

## Business Rules Wiki (Business View)

> Module S707 - Program SWS564 - Batch 11 (S601-S765)
> Reverse-engineered from staged source only. No AS/400 access was used.

---

## About This Document

This wiki describes the business behaviour of the "Add Web Schedule From Class List"
module in Business View terms: what the user sees, what the system decides, and why.
It contains no RPG field names, indicator numbers, or opcode references in its prose;
technical evidence lines cite source locations for traceability only.

**Sources used (all staged locally):**

| Source | Location | Extent |
|---|---|---|
| SWS564.RPG | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\SWS564.RPG | 1113 lines (full) |
| SWS564FM.DSPF | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\SWS564FM.DSPF | 276 lines (full) |
| Dependency sources and file definitions | 01_SOURCE_FILE\_SUBPROGRAMS and module folders | as listed in section 8 |

**Document standard:** Business View v2. ASCII only. No images.

---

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
Version History

---

## 1. System Overview

"Add Web Schedule From Class List" lets a school administrator publish existing
classes onto the school's web schedule in one interactive session.

The user opens the module with two dates:

- **Date Publish To Web** - the first day the class may appear on the web.
- **Date Remove From Web** - the last day the class may appear on the web.

The system then scans the class list for classes that qualify, shows them in a
browsable list (with search modes), and on the user's command writes one web
schedule record per selected class into the WMT Class Schedule file. Each written
record carries the class, school, course unit, schedule day and time, computed
course fee, GST rate, the publish/remove window, and a full audit trail
(user, date, time).

The module is read-mostly: it only ever *writes* to the WMT Class Schedule file.
It never changes the class master, never deletes anything, and never submits batch
jobs - everything happens inside the user's interactive session.

---

## 2. How to Access This Module

- Menu function **S707 - Add Web Schedule From Class List** calls the program
  directly. No controlling CL program was staged, so no pre-menu checks can be
  described from source. Access in practice is enforced by the calling menu and by
  IBM i object authority to the program and its display file.
- The first screen presented is the **date entry screen** (two dates plus the
  command-key bar). Cmd01 (Return) exits the module from any screen.

---

## 3. User Stories

The full user-story set lives in `SWS564-User-Stories.md`. In summary:

- As a school administrator I enter a publish window and get a filtered list of
  classes that can go on the web, so that I only see classes that genuinely qualify.
- As a school administrator I can search the candidate list by school, course,
  unit, month and day, or directly by class number, so that I can find any class
  quickly.
- As a school administrator I mark classes and press the proceed key to publish
  them with the correct fee and GST rate, so that the web schedule is accurate
  without manual price lookups.

---

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only

The program contains no sign-on, password, or user-authority check of its own, and
no controlling CL program was staged for this module. Anyone who can reach menu
function S707 and holds IBM i object authority to the program reaches the module
directly.

**Source:** SWS564.RPG - absence of any authentication call in all 1113 lines; no
CLP staged in the module folder.

### BR-002: All Work Runs in the User's Interactive Job (No Batch Job)

The program never submits a batch job. Candidate scanning, fee calculation, and
record writing all happen inside the interactive session while the user watches.

**Source:** SWS564.RPG - absence of any job-submission operation in all 1113 lines.

### BR-003: The Internal User Number Comes From the Menu Preference File

On start-up the program looks up the signed-on user's profile in the menu
preference file to resolve the internal user number. This number is stamped into
the audit fields (created by / updated by) of every web schedule record written.

**Source:** SWS564.RPG L109 (menu preference lookup by user profile); audit fields
written in the record-write routine L887-L926.

### BR-004: Both Web Window Dates Are Mandatory

The user must key both Date Publish To Web and Date Remove From Web. Pressing the
proceed key (Cmd07) with the publish date blank raises "Date Publish To Web must
not be blank !"; with the remove date blank it raises "Date Remove From Web must
not be blank !". The user stays on the date screen in both cases.

**Source:** SWS564.RPG L173 (publish blank check), L215 (remove blank check).

### BR-005: Both Dates Must Be Valid Calendar Dates

Each date is passed to the date-validation service. A date that is not a valid
calendar date raises "Invalid Date keyed in !" and the user stays on the date
screen.

**Source:** SWS564.RPG L178 and L220 (date-validation calls), L182 and L224 (error
raise).

### BR-006: Both Dates Must Be Within the Allowed Year Range

Each date is also passed to the year-range service, which rejects dates outside
the permitted year window with its own message text (up to 40 characters). The
year-range service source is a placeholder, so its exact rule cannot be quoted.

**Source:** SWS564.RPG L187 and L229 (year-range calls).

### BR-007: The Remove Date Cannot Be Earlier Than the Publish Date

After both dates pass validity checks, the program compares them. If the remove
date falls before the publish date it raises "Date Remove From Web cannot be
EARLIER than Date Publish !" and the user stays on the date screen.

**Source:** SWS564.RPG L241 (date conversion), L249 (error raise).

### BR-008: The Publish Date Cannot Be Earlier Than Today

The program compares the publish date against the system date (obtained from the
date service). If the publish date is in the past it raises "Date Publish To Web
cannot be EARLIER than system date." and the user stays on the date screen.

**Source:** SWS564.RPG L199 (system date fetch), L207 (error raise).

### BR-009: Two Search Modes Are Available, Toggled by a Command Key

The candidate list can be searched in two modes, switched with the toggle command
key (Cmd05):

1. **School / Course / Unit / Month / Day** - the default mode, with pop-up lookups
   for school (Cmd02), unit (Cmd03), course (Cmd06), and a key picker (Cmd04).
2. **School / Class Number** - a narrower search by school and class number.

The screen legend labels the two modes as search options 01 and 02.

**Source:** SWS564.RPG L274 and L371 (mode toggle), L1018-L1040 (toggle routine),
SWS564FM.DSPF legend lines and the mode-specific field sets.

### BR-010: The Month Search Defaults to a Window of the Entered Month Plus 30 Days

In month/day search mode the program builds its candidate window from the entered
year and month, extending the scan 30 days forward from the start of that month.

**Source:** SWS564.RPG L603-L647 (search-option setup routine).

### BR-011: The Day Code Can Be Chosen From a Popup and Is Validated

Typing the question-mark key in the day field opens the day-code list popup; the
chosen code is validated by the day-validation service before the search runs. An
invalid day raises "Please enter valid day code."

**Source:** SWS564.RPG L495 (day-code list call), L508 (day validation call), L514
(error raise); SWS564FM.DSPF day field prompt.

### BR-012: Lookup Popups Provide School, Unit, and Course Selection

- Cmd02 opens the school selector (the selector program source is a staged
  placeholder, so its internals are not documented here).
- Cmd03 opens the unit selector (the selector program was not found in the staged
  sources).
- Cmd06 opens the course selector, which is the existing course web-course enquiry
  program; the staged copy matches the two-parameter interface used here.
- Cmd04 opens the key picker screen. Separately, at start-up the user's school
  access record pre-fills the mode-1 school search field. The picker screen itself
  shows two key rows that the program never populates (see Known Gaps).

**Source:** SWS564.RPG L298 (school selector call), L312 (unit selector call), L346
(course selector call), L1071-L1092 and L113 (key picker).

### BR-013: Only Active, Normal-Typed Classes Are Candidates

A class qualifies as a candidate only if it is not in deleted status and its type
is the normal (non-special) type.

**Source:** SWS564.RPG L652-L857 (candidate load routine - class status and class
type filters).

### BR-014: The Class Must Start Inside the Publish Window

A candidate class must have an actual start date that is after the Date Publish To
Web and not before the Date Remove From Web. The lower bound against the remove
date was added by the 240524 change; before that change only the publish-date
bound applied.

**Source:** SWS564.RPG L652-L857 (candidate load routine); header change note
"240524" for the remove-date bound.

### BR-015: Master-File Existence Is Required for Class, Course Unit, and School

Each candidate row is skipped unless: the class exists in the class master, the
course unit exists in the course unit master, and the school exists in the school
master. A failed school check raises the school error message in the search screens
and skips the row during the load scan.

**Source:** SWS564.RPG L386 and L392 (school existence), L687 (class master
check), L698 (course unit check).

### BR-016: The Course Unit Must Be a Valid Web Unit

The unit is checked against the web course unit file: some web course detail record
for the unit must span the system date for the unit to be considered web-publishable.
The web course files were not staged, so the exact field layout behind this check
cannot be described; the business effect is that only units currently live on the
web can be published.

**Source:** SWS564.RPG L443, L450-L461 (web unit validity scan), L702 (validity
check in load).

### BR-017: A Class Subject Schedule Row Must Span the Class Actual Start Date

For each candidate class the program finds the class subject schedule row that
covers the class's actual start date:

- Rows that end before the class starts are skipped, unless the row is open-ended.
- Rows whose start and end dates are identical are skipped.
- If no forward match is found, the search walks backward through the schedule.
- The row's day code must match the day being searched (in day-search mode).

**Source:** SWS564.RPG L767-L793 (forward and backward schedule search).

### BR-018: Classes Already on the Web Are Excluded

Before a class is offered as a candidate it is checked against the existing web
schedule records: if a matching web schedule row exists with a date on or after the
system date, the class is skipped (it is already published for a future date).

**Source:** SWS564.RPG L840-L846 (duplicate web-schedule check).

### BR-019: School Authority Is Checked at Search Time and Silently During the Scan

The authority service is called in exactly two places:

1. During mode-1 search validation, the keyed school is checked and a failure
   raises "You are not authorised to access this school." and locks the school
   field.
2. During the candidate load scan, each candidate row's school is checked and a
   row in an unauthorised school is skipped silently - no message is shown.

The load path (Cmd07) performs no further authority check: a queued row has
already passed the scan-time check by the time it is written.

**Source:** SWS564.RPG L398 (search-time check, visible error), L748 (scan-time
check, silent skip); the record-write routine L887-L926 contains no authority call.

### BR-020: Monthly Fee Is Store-Specific First, All-Store Second; No Fee Means No Load

For each marked class the program computes the course fee:

- It first looks for a fee for the unit at the class's school with the peak-season
  flag, where the class actual start date falls inside the fee's validity window.
- Failing that, it retries with the all-store key (quarter zero).
- The fee is the sum of tuition, facility, miscellaneous, and assessment amounts.
- If the resulting fee is zero, the row is silently skipped - no web schedule
  record is written and no message is shown.

**Source:** SWS564.RPG L930-L983 (fee routine), L586-L589 (zero-fee skip at load).

### BR-021: Row Actions - Info Popup and Mark-for-Load

Each list row can be marked by the user:

- Marking a row with the info code and moving to the next screen pass opens the
  class-info popup for that row's class (the class-info program is staged and
  available).
- Marking a row with the delete/cross code queues it; pressing Cmd07 then processes
  all queued rows.

**Source:** SWS564.RPG L566-L576 (info popup), L586-L589 (queued-row processing).

### BR-022: A Written Web Schedule Record Carries the Full Business Payload

Each accepted class produces one WMT Class Schedule record containing:

- Schedule month = current year with the schedule's month position, school fixed ID
  value 1, school number and name.
- Course unit, schedule date = the class actual start date, schedule day, start and
  end times.
- Computed course fee and the GST rate resolved at write time (see BR-023).
- School type value 1 and record status "active".
- Date Publish To Web and Date Remove From Web as keyed by the user.
- The class number (added by the 051223 change) and the unit code.
- Audit trail: created/updated user number, date, and time.

**Source:** SWS564.RPG L887-L926 (record-write routine); header change note
"051223" for the class number.

### BR-023: The GST Rate Is Resolved at Write Time

Before writing each record the program resolves the GST rate: it reads the current
date from the current-date file, reads the tax-option entry numbered 7503 from the
options file to obtain the GST version code, and calls the GST service with those
inputs to obtain the rate that applies on the schedule date.

**Source:** SWS564.RPG L987-L1012 (GST routine), L992 (current date), L998
(option 7503), L1004 (GST service call).

### BR-024: After a Load, the User Returns to the Date Screen for the Next Batch

Once the queued rows are processed the program clears the list and returns to the
date entry screen, so the user can key a new publish window and publish another
batch without leaving the module. Cmd01 (Return) exits the module from any screen.

**Source:** SWS564.RPG L608 (list refresh), L1071-L1092 (key handling / exit).

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Open Add Web Schedule From Class List] --> B[Date Entry Screen]
    B --> C[Key Date Publish To Web and Date Remove From Web]
    C --> D{Cmd07 Proceed}
    D --> E{Validate Both Dates}
    E -->|Blank, Invalid, Wrong Year Range, Remove Before Publish, or Publish in Past| F[Show Error Message and Stay on Date Screen]
    F --> B
    E -->|Valid| G[Build Candidate List from Class Files]
    G --> H[Candidate List Screen with Search Modes]
    H --> I{Search Mode}
    I -->|Mode 1: School Course Unit Month Day| J[Popups for School, Unit, Course and Key Picker]
    I -->|Mode 2: School and Class Number| K[Narrow Search by Class Number]
    J --> L[Apply Filters: Active Normal Classes Starting in Publish Window, Web Unit Valid, Schedule Row Spans Start, Not Already on Web, School Authority]
    K --> L
    L --> M{User Marks Rows}
    M -->|Info Mark| N[Open Class Info Popup on Next Screen Pass]
    M -->|Cross Mark then Cmd07| O[Get Fee per Row: Store Fee First, All-Store Second]
    O -->|Fee Zero| P[Silently Skip Row]
    O -->|Fee Found| Q[Resolve GST Rate and Write WMT Class Schedule Record with Audit Trail]
    N --> R[Refresh List and Return to Date Screen]
    P --> R
    Q --> R
    R --> B
    H -->|Cmd01 Return| S[Exit Module]
```

---

## 6. Validation Rules

| Screen / Field | Rule | On Failure |
|---|---|---|
| Date Publish To Web | Must not be blank | "Date Publish To Web must not be blank !" - stay on date screen |
| Date Remove From Web | Must not be blank | "Date Remove From Web must not be blank !" - stay on date screen |
| Both dates | Must be valid calendar dates | "Invalid Date keyed in !" - stay on date screen |
| Both dates | Must be within allowed year range | Year-range service's own message - stay on date screen |
| Date Remove From Web | Must not be earlier than Date Publish To Web | "Date Remove From Web cannot be EARLIER than Date Publish !" - stay |
| Date Publish To Web | Must not be earlier than system date | "Date Publish To Web cannot be EARLIER than system date." - stay |
| School (search) | School number must exist in school master | "Please enter valid school number." - row or search rejected |
| Course (search) | Course must exist | "Please enter valid course." - search rejected |
| Unit (search) | Course unit must exist | "Please enter valid course unit." - search rejected |
| Month (search) | Month must be valid | "Please enter valid month." - search rejected |
| Month (search) | Yr/Month must be greater than system month | "Yr/Month must be greater than system month." - search rejected |
| Day (search) | Day code must validate | "Please enter valid day code." - search rejected |
| School authority (search, mode 1) | User must be authorised for the keyed school | "You are not authorised to access this school." - search rejected, field locked |
| School authority (candidate scan) | Each candidate row's school is checked | Unauthorised rows are skipped silently - no message |
| Unit web validity | Unit must be a valid web course unit | "Course unit is not valid web course unit." - row rejected |
| Course web validity | Course code must be a valid web course code | "Course code is not valid web course code." - row rejected |
| Fee | Computed fee must not be zero | Row silently skipped - no record written, no message |

---

## 7. Data Entities

| Entity (file) | Role in this module |
|---|---|
| WMT Class Schedule (SGMWSD) | **Output** - one record written per published class |
| Class Master (SGMCLS) | Candidate existence and status/type check |
| School Class Master (SGMCLM + L1) | Candidate scan driver and class attributes |
| Class Subject Schedule (SGMCLJ + L1) | Day/time/studio rows; must span class actual start |
| Course Master (SGMCCT + L1) | Course name lookup and validity |
| Course Unit Master (SGMCCU + L1) | Unit name lookup and existence |
| Course Unit Fee (SGMCUF) | Fee source: tuition + facility + misc + assessment |
| Web Course Unit file (SGMWCDL1) | Web-unit validity scan - **file definition not staged** |
| Web Course file (SGMWCD) | Web-course code validity - **file definition not staged** |
| Existing web schedule (SGMWSDL3) | Duplicate check: class already published for a future date |
| School Master (TBLSTR) | School existence and name |
| Teacher Master (STCMST) + name service (ARR004) | Teacher display name on list rows |
| Menu Preference (MENUPRF) | Profile to internal user number (audit trail) |
| Menu Control (MENUCTL) | Screen header control |
| School Access (SCHUALL1) | Start-up pre-fill of the mode-1 school search field from the user's access record |
| Current Date (INVDAT) | Current date for GST resolution |
| Options (OPTIONS) | Entry 7503 gives the GST version code |
| Student/Class transaction master (STCMST) | See Teacher Master row above |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Staged status |
|---|---|---|
| DAT507 | Date service (conversion / system date) | Available |
| DAT508 | Date service (start-up date preload) | Available |
| SGM525 | Calendar-date validation | Available |
| SST510 | Year-range validation | Placeholder (3-line stub; marked SAVED) |
| SGM526 | School selector popup | Placeholder (3-line stub; marked SAVED) |
| SWS562 | Unit selector popup | **Not found** in staged sources |
| SWS561 | Course selector popup (web course enquiry) | Available (matching two-parameter interface) |
| SGM527 | Per-school authority check | Available |
| SGM601 | Class-info popup | Available (program and screen both staged) |
| TBLF03 | Day-code list popup | Available |
| TBLF04 | Day-code validation | Available |
| ARR004 | Teacher display-name service for list rows | Available |
| GETGST | GST rate resolution | Available |

### Database Files Used

Read: MENUCTL, MENUPRF, SCHUALL1, SGMCLS, SGMCLM (+LF), SGMCLJ (+LF), SGMCCT (+LF),
SGMCCU (+LF), SGMCUF, SGMWCD, SGMWCDL1, SGMWSDL3, TBLSTR, STCMST, INVDAT, OPTIONS.
Written: SGMWSD (WMT Class Schedule) only.

---

## 9. Security and Authorization

- **No program-level authentication.** No sign-on, password, or user check exists
  in the program, and no controlling CLP was staged for this module (rule 10.4:
  CLP/controller behaviour is "Unable to determine from source code").
- **Access path:** menu function S707 calls the program directly; in practice access
  is enforced by the calling menu and by IBM i object authority to the program, its
  display file, and the files it reads and writes.
- **In-RPG school authority:** the only authorisation logic inside the program is
  the per-school authority check (SGM527). It runs visibly during mode-1 search
  validation (a failure raises the authorisation error and locks the school field)
  and silently during the candidate scan (unauthorised rows are skipped without
  message). The load path performs no further authority check.
- **Audit trail:** every written record records the internal user number resolved
  from the signed-on profile via the menu preference file, plus date and time.

---

## 10. Error Messages

The program's fixed message table is defined in a trailing legend block of the
source. The texts below are reproduced verbatim. **How the messages are loaded at
run time is "Unable to determine from source code."** - no initialisation code for
the message array was found in the active source.

| # | Message text |
|---|---|
| 01 | Please enter valid school number. |
| 02 | Please enter valid course unit. |
| 03 | Please enter valid month. |
| 04 | Please enter valid day code. |
| 05 | Please enter valid course. |
| 06 | Yr/Month must be greater than system month. |
| 07 | You are not authorised to access this school. |
| 08 | Date Publish To Web must not be blank ! |
| 09 | Date Remove From Web must not be blank ! |
| 10 | Date Remove From Web cannot be EARLIER than Date Publish ! |
| 11 | Invalid Date keyed in ! |
| 12 | Date Publish To Web cannot be EARLIER than system date. |
| 13 | DatePublishToWeb cannot be SAME/LATER than CommencementDate! |
| 14 | DateRemoveFromWeb cannot be SAME/LATER than CommencementDate! |
| 15 | Course code is not valid web course code. |
| 16 | Course unit is not valid web course unit. |

Notes:

- Messages 13 and 14 are defined in the legend but are never referenced by active
  code.
- The year-range service raises its own message (up to 40 characters) that is not
  part of this table.
- In the School/Class Number search mode, a failed school check shows message 02
  (course unit) instead of message 01 (school) - a copy-paste defect in the source;
  the user-visible effect is a misleading message text.

---

## 11. Known Gaps and Business Risks

1. **No CLP staged.** Any menu-level or controller behaviour around S707 is
   "Unable to determine from source code."
2. **Web course files not staged.** SGMWCD, SGMWCDL1, and the existing-web-schedule
   logical (SGMWSDL3) have no staged definitions, so their internal structure is
   "Unable to determine from source code." Only the business effect of each check
   is documented.
3. **Unit selector not found.** SWS562 was not found anywhere in the staged
   sources; its popup behaviour is "Unable to determine from source code."
4. **Placeholder dependencies.** SGM526 (school selector) and SST510 (year-range
   check) are staged as 3-line placeholders and are marked SAVED (available on the
   source system); their internal behaviour is not documented here.
5. **Message load mechanism unknown.** The 16-message table exists only in a
   trailing non-compiled legend block; how the messages reach the screen is
   "Unable to determine from source code."
6. **Unused messages 13/14.** Defined but never raised; possibly vestigial from an
   earlier design that compared the window against a commencement date.
7. **Misleading message in mode 2.** The school check in the School/Class Number
   mode shows the course-unit message (see section 10).
8. **Silent skips.** Candidate rows in unauthorised schools and zero-fee rows at
   load are skipped without any user feedback; a user may not realise some classes
   were not published.
9. **Unexplained change marker.** A "27054" change marker appears at two places in
   the source but is not described in the program header (which lists only 051223
   and 240524); the change intent is "Unable to determine from source code."
10. **Menu control indicator never tested.** The screen-control record is chained at
    start-up but its result indicator is never tested, so a missing control record
    has no defined effect.
11. **Fixed school ID value.** Written records always carry fixed school ID value 1
    (see BR-022); if the business ever needs multiple school IDs this is hard-coded.
12. **Key picker screen anomaly.** The Cmd04 picker shows two key rows that the
    program never populates, and its selection column accepts only the characters
    E and R per the display file while the program tests for 'X'; as written the
    picker cannot set a selection. Whether the screen was ever usable in production
    is Unable to determine from source code.

---

## 12. Considerations for Modernisation

- The dual silent/visible authority behaviour (BR-019) should be unified so users
  see why rows disappear.
- Fee resolution (BR-020) and GST resolution (BR-023) are good candidates for a
  shared pricing service; both are inline here.
- The candidate filter chain (BR-013 through BR-018) is a single long scan; a
  materialised "publishable class" view would simplify it and speed the list.
- The message table should move to a message file so messages 13/14 can be removed
  cleanly and the mode-2 message defect fixed.
- Business View replacement should expose the publish window as first-class
  scheduling metadata rather than as keyed dates re-entered per batch.

---

## Version History

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0 | 2026-12-21 | RE team (bob) | Initial Business View wiki from staged SWS564.RPG (1113 lines) and SWS564FM.DSPF (276 lines); no AS/400 access. |

## 9. User Stories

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

## 9A. Embedded ERD (Business View)

# Add Web Schedule From Class List

## Entity Relationship Diagram (Business View)

> Module S707 - Program SWS564 - Batch 11 (S601-S765)
> Reverse-engineered from staged source and staged file definitions only.
> No AS/400 access was used.

---

## About This Document

This ERD describes the data landscape of "Add Web Schedule From Class List":
the files the program reads, the single file it writes, and the business
entities they represent. Entity names use UPPER_SNAKE business terms; physical
file names are given alongside for traceability.

**Sources used (all staged locally):**

| Item | Source |
|---|---|
| Program behaviour | SWS564.RPG (1,113 lines), SWS564FM.DSPF (276 lines) |
| File definitions | Staged .pf/.lf definitions under 01_SOURCE_FILE\_SUBPROGRAMS and module folders |
| Not staged | SGMWCD, SGMWCDL1, SGMWSDL3 (web course files) - see section 6 |

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
Version History

---

## 1. Entity Overview

| Business entity | Physical file(s) | Role in this module | Staged? |
|---|---|---|---|
| WEB_CLASS_SCHEDULE | SGMWSD | **Output** - one record written per published class | Yes (.pf) |
| CLASS_MASTER | SGMCLS | Candidate existence, status, sizes, actual start date | Yes (.pf) |
| SCHOOL_CLASS_MASTER | SGMCLM (+ SGMCLML1) | Candidate scan driver: class, type, school, unit, dates | Yes (.pf, .lf) |
| CLASS_SUBJECT_SCHEDULE | SGMCLJ (+ SGMCLJL1) | Day/time/studio/teacher rows; must span class actual start | Yes (.pf, .lf) |
| COURSE_MASTER | SGMCCT (+ SGMCCTL1) | Course description and short name; web-course-code validity | Yes (.pf, .lf) |
| COURSE_UNIT | SGMCCU (+ SGMCCUL1) | Course unit description and short name; existence check | Yes (.pf, .lf) |
| COURSE_UNIT_FEE | SGMCUF | Fee source: tuition + facility + misc + assessment | Yes (.pf) |
| WEB_COURSE | SGMWCD | Web-course code validity check input | **Not found** |
| WEB_COURSE_UNIT | SGMWCDL1 | Web-unit validity scan (detail spans system date) | **Not found** |
| EXISTING_WEB_SCHEDULE | SGMWSDL3 (logical on SGMWSD) | Duplicate check: class already published for a future date | **Not found** |
| SCHOOL | TBLSTR | School existence and name | Yes (.pf) |
| TEACHER | STCMST | Teacher display name on list rows (via name service) | Yes (.pf) |
| SCHOOL_USER_ACCESS | SCHUAL (via SCHUALL1) | Start-up pre-fill of the mode-1 school search field | Yes (.lf) |
| MENU_USER_PREFERENCE | MENUPRF | Profile to internal user number (audit trail) | Yes (.pf) |
| SCREEN_CONTROL | MENUCTL | Screen header control record | Yes (.pf) |
| CURRENT_DATE | INVDAT | Current date for GST resolution | Yes (.pf) |
| GST_OPTION | OPTIONS (entry 7503) | GST version code for the GST service | Yes (.pf) |

---

## 2. ERD Diagram

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_CLASS_MASTER : "runs"
    SCHOOL_CLASS_MASTER ||--o{ CLASS_SUBJECT_SCHEDULE : "has rows"
    CLASS_SUBJECT_SCHEDULE }o--|| TEACHER : "taught by"
    SCHOOL_CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    COURSE_UNIT }o--|| COURSE_MASTER : "belongs to"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "prices"
    COURSE_UNIT_FEE }o--o| SCHOOL : "for store or all"
    CLASS_MASTER ||--|| SCHOOL_CLASS_MASTER : "mirrors"
    CLASS_MASTER ||--o{ WEB_CLASS_SCHEDULE : "published as"
    WEB_CLASS_SCHEDULE }o--|| SCHOOL : "appears at"
    WEB_CLASS_SCHEDULE }o--|| COURSE_UNIT : "carries unit"
    COURSE_UNIT ||--o{ WEB_COURSE_UNIT : "web validity"
    WEB_COURSE ||--o{ WEB_COURSE_UNIT : "contains detail"
    WEB_CLASS_SCHEDULE }o..o{ EXISTING_WEB_SCHEDULE : "duplicate check"
    SCHOOL_USER_ACCESS }o--|| SCHOOL : "school access"
    MENU_USER_PREFERENCE ||..o{ WEB_CLASS_SCHEDULE : "audit user"
    GST_OPTION ||..o{ WEB_CLASS_SCHEDULE : "gst version"
    CURRENT_DATE ||..o{ WEB_CLASS_SCHEDULE : "gst date"

    SCHOOL {
        int StoreNumber PK
        string StoreName
    }
    SCHOOL_CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber FK
        int CourseNumber FK
        int CourseUnitNumber FK
        string ClassType
        date ActualStartDate
        date ActualEndDate
        string Status
    }
    CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber FK
        int CourseUnitNumber FK
        date ActualStartDate
        date ActualEndDate
        int MaximumSize
        int CurrentSize
        int ReservedSize
        string PeakFlag
        string Status
    }
    CLASS_SUBJECT_SCHEDULE {
        int ClassNumber FK
        string DayCode
        date SubjectStartDate
        time SubjectStartTime
        int StudioStore
        int StudioNumber
        int TeacherNumber FK
        date SubjectEndDate
        time SubjectEndTime
    }
    TEACHER {
        int TeacherNumber PK
    }
    COURSE_MASTER {
        int CourseNumber PK
        string CourseShortName UK
        string CourseDescription
        string Status
    }
    COURSE_UNIT {
        int UnitNumber PK
        string UnitShortName
        int CourseNumber FK
        string UnitType
    }
    COURSE_UNIT_FEE {
        int UnitNumber FK
        int StoreNumber
        string PeakFlag
        date FeeStartDate
        date FeeEndDate
        decimal TuitionFee
        decimal FacilityFee
        decimal MiscFee
        decimal AssessmentFee
    }
    WEB_CLASS_SCHEDULE {
        int ScheduleYYYYMM PK
        int SchoolId PK
        int SchoolNumber PK
        string UnitCode PK
        date ScheduleDate PK
        time ScheduleStartTime PK
        string SchoolName
        int CourseUnitNumber
        string ScheduleDay
        time ScheduleEndTime
        decimal CourseFee
        decimal GstRate
        string SchoolType
        string RecordStatus
        date WebPublishDate
        date WebRemoveDate
        int ClassNumber
        int CreatedBy
        date CreatedDate
        time CreatedTime
        int UpdatedBy
        date UpdatedDate
        time UpdatedTime
    }
    WEB_COURSE {
        string note "Not found in staged sources"
    }
    WEB_COURSE_UNIT {
        string note "Not found in staged sources"
    }
    EXISTING_WEB_SCHEDULE {
        string note "Logical on SGMWSD, not staged"
    }
    SCHOOL_USER_ACCESS {
        string note "Pre-fills the school search field"
    }
    MENU_USER_PREFERENCE {
        string UserProfile PK
        int UserNumber
    }
    GST_OPTION {
        int OptionNumber PK
        string VersionCode
    }
    CURRENT_DATE {
        int CurrentDate
    }
```

---

## 3. Entity Definitions

### 3.1 WEB_CLASS_SCHEDULE (SGMWSD) - output file

Record RSGMWSD, TEXT 'WMT Class Schedule'. The only file this module writes.
Key (all six segments, in order): Schedule YYYYMM, School ID, School Number,
Course Unit Code, Schedule Date, Schedule Start Time.

| Field | Type | Column heading | Written value in this module |
|---|---|---|---|
| SGWMTH | 6 0 | Schedule YYYYMM | Current year + schedule month position |
| SGWSID | 3 0 | School ID | Fixed value 1 |
| SGWSTR | 3 0 | School Number | Class school number |
| SGWSNM | 40 | School Name | School name from school master |
| SGWCRS | 6 0 | Course Unit | Course unit number |
| SGWDTE | 8 0 | Schedule Date | Class actual start date |
| SGWDAY | 1 0 | Schedule Day | Day code of the matched schedule row |
| SGWSTM | 4 0 | Schedule Start Time | Schedule row start time |
| SGWETM | 4 0 | Schedule End Time | Schedule row end time |
| SGWFEE | 7 2 | Course Fee | Computed fee (tuition + facility + misc + assessment) |
| SGWGST | 5 2 | GST Rate | GST service result for the schedule date |
| SGWTYP | 1 | School Type | Value 1 |
| SGWSTS | 1 | Record Status | Active ("A") |
| SGWCDT | 8 0 | Created Date | System date |
| SGWCTI | 6 0 | Created Time | System time |
| SGWCID | 5 0 | Created By | Internal user number (menu preference) |
| SGWUDT | 8 0 | Updated Date | System date |
| SGWUTI | 6 0 | Updated Time | System time |
| SGWUID | 5 0 | Updated By | Internal user number |
| SGWPDT | 8 0 | Web Publish Date | Date Publish To Web as keyed |
| SGWRDT | 8 0 | Web Remove Date | Date Remove From Web as keyed |
| SGWCUN | 8 | Course Unit Code | Unit code |
| SGWCLS | 8 0 | Class# | Class number (added by the 051223 change) |

### 3.2 CLASS_MASTER (SGMCLS)

Record RSGMCLS, TEXT 'Class Master', unique, key: Class Number.
Used for: existence check, actual start date (shown on the list and used as the
schedule date), status and type filters, size figures for the list, and the
peak-season flag used in fee lookup.

| Field | Type | Column heading |
|---|---|---|
| SCLNUM | 8 0 | Class Number (key) |
| STRNUM | 3 0 | Store Number |
| SGUNUM | 6 0 | Course Unit Number |
| SCLSSD / SCLSED | 8 0 | Schedule Start / End Date |
| SCLASD / SCLAED | 8 0 | Actual Start / End Date |
| SCLLST | 6 0 | Last Bill Month |
| SCTCHC | 2 0 | Fee Term Code |
| SCLMAX / SCLMIN / SCLCUR / SCLRES / SCLACC | 3 0 | Maximum / Minimum / Current / Reserved / Accumulated Size |
| SCLREL | 1 | Release For Booking |
| SCLPEK | 1 | Hour Status Flag (peak flag) |
| SGAGCD | 3 0 | Age Group |
| SCLSTS | 1 | Class Status |
| SCLCDT/CTI/CID, SCLUDT/UTI/UID | - | Audit fields |

### 3.3 SCHOOL_CLASS_MASTER (SGMCLM, with SGMCLML1)

Record RSGMCLM, TEXT 'School Class Master', unique, key: Class Number.
The candidate scan reads this file (and its L1 logical by type/store/course/unit
and by class+dates) to find classes for the school being searched.

| Field | Type | Column heading |
|---|---|---|
| SCMCLN | 8 0 | Class Number (key) |
| SCMSTR | 3 0 | Store Number |
| SCMCNM | 6 0 | Course Number |
| SCMUNM | 6 0 | Course Unit Number |
| SCMTYP | 2 | Class Type (must be normal type) |
| SCMSSD / SCMSED | 8 0 | Schedule Start / End Date |
| SCMASD / SCMAED | 8 0 | Actual Start / End Date |
| SCMLSN | 3 0 | No. Of Lesson |
| SCMSTS | 1 | Class Status (must not be deleted) |
| SCMCDT/CTI/CID, SCMUDT/UTI/UID | - | Audit fields |

SGMCLML1 is a logical on SGMCLM providing alternate access paths (type/store/
course/unit, class number with end/start date ranges). Definition staged.

### 3.4 CLASS_SUBJECT_SCHEDULE (SGMCLJ, with SGMCLJL1)

Record RSGMCLJ, TEXT 'Class Subject', unique, key: Class Number + Day Code +
Subject Start Date + Subject Start Time.
Supplies the day code, start/end time, studio, and teacher for each candidate.
The program searches forward from the class actual start date, then backward,
and skips rows that end before the start unless open-ended or equal start/end.

| Field | Type | Column heading |
|---|---|---|
| SCLNUM | 8 0 | Class Number (key) |
| SCJDAY | 1 | Day Code (key) |
| SCJSDT | 8 0 | Subject Start Date (key) |
| SCJSTI | 4 0 | Subject Start Time (key) |
| SGSNUM | 6 0 | Subject Number |
| STDSTR / STDNUM | 3 0 | Studio Store No. / Studio No. |
| SCJETI | 4 0 | Subject End Time |
| SCJEDT | 8 0 | Subject End Date |
| SCJTCH | 5 0 | Teacher Number |

SGMCLJL1 is a logical on SGMCLJ providing the class+date-range access path used
for the forward/backward schedule search. Definition staged.

### 3.5 COURSE_MASTER (SGMCCT, with SGMCCTL1)

Record RSGMCCT, TEXT 'Course Master File', unique, key: Course Number.
Used for course existence and short-name display; the web-course-code validity
check (message 15) is performed against the web course file, which is not staged.

| Field | Type | Column heading |
|---|---|---|
| SGCNUM | 6 0 | Course Number (key) |
| SGBNUM / SGBSBS / SGBCAT / SGBSCT | 3 0 | Base / Sub-Base / Category / Sub-Category Number |
| SGCDSC | 40 | Course Description |
| SGCSNM | 8 | Course Short Name |
| SGCPTY / SGCFTM / SGCMLV / SGCTYP | - | Payment type / Fee term / Max level / Course type |
| SGCREG / SGCROY / SGCSTS | - | MOE registered flag / Royalty vendor / Record status |
| Audit fields | - | Created / Updated date, time, by |

SGMCCTL1 is a logical on SGMCCT providing short-name access. Definition staged.

### 3.6 COURSE_UNIT (SGMCCU, with SGMCCUL1)

Record RSGMCCU, TEXT 'Course Unit Master', unique, key: Course Unit Number.
Used for unit existence and short-name display on the candidate list.

| Field | Type | Column heading |
|---|---|---|
| SGUNUM | 6 0 | Course Unit (key) |
| SGCNUM | 6 0 | Course Number |
| SGULVL | 2 0 | Level Number |
| SGUTYP | 1 | Class Type |
| SGUDSC | 40 | Description |
| SGUSNM | 8 | Short Name |
| SGUNCU / SGUCTY | - | Next course unit / Certificate type |
| SGUMAX / SGUMIN | 3 0 | Maximum / Minimum Size |
| Audit fields | - | Created / Updated date, time, by |

SGMCCUL1 is a logical on SGMCCU providing short-name access (used by the
Cmd03 unit popup flow). Definition staged.

### 3.7 COURSE_UNIT_FEE (SGMCUF)

Record RSGMCUF, TEXT 'Course Unit Fee', unique, key: Course Unit No. + Store
Number + Peak Status + Fee Start Date.
Fee lookup order in this module: unit + class school + peak flag with the class
actual start inside the fee window; fallback unit + store 0 (all stores).

| Field | Type | Column heading |
|---|---|---|
| SGUNUM | 6 0 | Course Unit No. (key) |
| STRNUM | 3 0 | Store Number, 0 - all (key) |
| SCFPEK | 1 | Crs Fee Peak Status (key) |
| SCFSDT | 8 0 | Crs Fee Start Date (key) |
| SCFTUT | 7 2 | Crs Tution Fee |
| SCFFAC | 7 2 | Crs Facility Fee Amt |
| SCFMSC | 7 2 | Crs Misc Fee Amt |
| SCFASF | 7 2 | Crs Assessment Amt |
| SCRYPP | 5 2 | Crs Royalty Payble % |
| SCFEDT | 8 0 | Crs Fee End Date |
| Audit fields | - | Creation / Update date, time, by |

### 3.8 WEB_COURSE (SGMWCD) - NOT FOUND

Used by the web-course-code validity check (message 15: "Course code is not valid
web course code."). The file definition was not found in the staged sources.
Internal structure: Unable to determine from source code.

### 3.9 WEB_COURSE_UNIT (SGMWCDL1) - NOT FOUND

Used by the web-unit validity scan: a set-position/read sequence over this
logical requires that some web course detail record for the unit spans the system
date (message 16: "Course unit is not valid web course unit."). The file
definition was not found in the staged sources. Internal structure: Unable to
determine from source code.

### 3.10 EXISTING_WEB_SCHEDULE (SGMWSDL3) - NOT FOUND

A logical on SGMWSD (renamed in the program to the duplicate-check view) used to
exclude classes that already have a web schedule row with a date on or after the
system date. The logical definition was not found in the staged sources; the
underlying record layout is known from SGMWSD (section 3.1).

### 3.11 SCHOOL (TBLSTR)

School master. Used for school existence ("Please enter valid school number.")
and to carry the school name onto written records. Definition staged (full .pf).

### 3.12 TEACHER (STCMST)

Teacher master, chained by teacher number from the matched schedule row; the
display name is resolved through the name service (ARR004) for the list row.
Definition staged (full .pf).

### 3.13 SCHOOL_USER_ACCESS (SCHUAL via SCHUALL1)

At start-up the program chains the school access logical by the signed-on user's
key (user number plus a fixed access flag) and, on a hit, pre-fills the mode-1
school search field with the access record's school number. The Cmd04 key-picker
screen (SCRN4) is not populated from this file (its key rows are never filled by
the program - see Known Gaps). Definition staged (.lf).

### 3.14 MENU_USER_PREFERENCE (MENUPRF)

Record RMENUPRF, unique, key: User Profile. The program chains by the signed-on
profile to resolve the internal user number stamped into the audit fields of
every written record.

| Field | Type | Column heading |
|---|---|---|
| MENPRF | 10 | USER PROFILE (key) |
| MENDEF | 6 | DEFAULT MENU |
| MENJBD | 10 | DEFAULT JOB DESC |
| MENPRQ | 10 | OVERRIDE OUTQ |
| MENUJQ | 10 | USERS OVERRIDE JOBQ |
| MENCMP | 3S 0 | DEFAULT G/L COMPANY |
| MENUSR | 5 0 | USER NUMBER |

### 3.15 SCREEN_CONTROL (MENUCTL), CURRENT_DATE (INVDAT), GST_OPTION (OPTIONS)

- MENUCTL: chained at start-up to load the screen header control record. The
  program does not test the chain result (see Known Gaps). Definition staged.
- INVDAT: Current Date File; chained by key 1 to read the current date used in
  GST resolution. Definition staged (in the SST930 module folder).
- OPTIONS: chained by key 7503 to read the GST version code passed to the GST
  service. Definition staged.

---

## 4. Relationship Descriptions

1. **SCHOOL runs SCHOOL_CLASS_MASTER** - each class belongs to one school/store;
   the search always starts from a school number.
2. **SCHOOL_CLASS_MASTER has rows in CLASS_SUBJECT_SCHEDULE** - one class has one
   or more day/time/studio rows; the row spanning the class actual start date is
   the one published.
3. **CLASS_SUBJECT_SCHEDULE is taught by TEACHER** - teacher number on the row;
   the display name is resolved by the name service.
4. **SCHOOL_CLASS_MASTER offers COURSE_UNIT**, which **belongs to COURSE_MASTER** -
   course/unit short names appear on the candidate list.
5. **COURSE_UNIT_FEE prices COURSE_UNIT** per store (or all stores, store 0) and
   peak flag, with a validity window that must contain the class actual start date.
6. **CLASS_MASTER mirrors SCHOOL_CLASS_MASTER** - the class master carries the
   actual start date, sizes, and peak flag used by the filters and the fee lookup.
7. **CLASS_MASTER is published as WEB_CLASS_SCHEDULE** - on accept, one record per
   class is written, keyed by schedule month, school, unit code, schedule date,
   and start time.
8. **WEB_CLASS_SCHEDULE is duplicate-checked against EXISTING_WEB_SCHEDULE** - a
   matching row with a date on or after the system date removes the class from
   the candidate list.
9. **COURSE_UNIT has web validity via WEB_COURSE_UNIT / WEB_COURSE** - the unit
   must have web course detail spanning the system date (files not staged).
10. **SCHOOL_USER_ACCESS belongs to SCHOOL** - the start-up chain pre-fills the
    mode-1 school search field from the user's school access record; the key-picker
    screen is not populated from it.
11. **MENU_USER_PREFERENCE supplies the audit user** - profile to internal user
    number on every written record.
12. **GST_OPTION and CURRENT_DATE feed the GST rate** - option 7503 gives the
    version code; the current date and the GST service give the rate written to
    each record.

---

## 5. Key Design Notes

- The output file key (Schedule YYYYMM + School ID + School Number + Course Unit
  Code + Schedule Date + Schedule Start Time) means one class's slot is unique
  per publish window; the duplicate check in 3.10 enforces this at scan time
  rather than at write time.
- Fixed School ID value 1 on every written record (hard-coded in the program).
- The class number was added to the output record by the 051223 change; before
  that, records could not be traced back to the source class from this file alone.
- The fee and GST are computed at write time, not stored anywhere else; the
  written record is self-contained.

---

## 6. Known Gaps and Migration Notes

1. **SGMWCD, SGMWCDL1, SGMWSDL3 not staged.** Their internal structures are
   "Unable to determine from source code." Migration must recreate equivalent
   web-course validity and duplicate-check data.
2. **SGMWSDL6.lf** is staged in the subprogram folder but is not used by this
   program; noted to avoid confusion.
3. **STCMST and INVDAT definitions** come from other module folders (SST930)
   where they were staged as part of that module's sweep; they are complete
   definitions and are usable here.
4. **MENUCTL chain result untested** - a missing screen control record has no
   defined effect ("Unable to determine from source code.").

---

## Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | 2026-12-21 | Business View ERD generated from staged SWS564.RPG, SWS564FM.DSPF, and staged file definitions; S707 batch. |

## 10. Validation Rules

| Order | Rule | Message (verbatim) | Locked field | Triggered by |
|---|---|---|---|---|
| 1 | Publish date not blank | Date Publish To Web must not be blank ! | publish date (ind. 27) | SCRN0 Cmd07 |
| 2 | Publish date valid calendar (SGM525) | Invalid Date keyed in ! | publish date (27) | SCRN0 Cmd07 |
| 3 | Publish date within year range (SST510) | (written by SST510, 40-char field) | publish date (27) | SCRN0 Cmd07 |
| 4 | Publish date >= system date | Date Publish To Web cannot be EARLIER than system date. | publish date (27) | SCRN0 Cmd07 |
| 5 | Remove date not blank | Date Remove From Web must not be blank ! | remove date (28) | SCRN0 Cmd07 |
| 6 | Remove date valid calendar (SGM525) | Invalid Date keyed in ! | remove date (28) | SCRN0 Cmd07 |
| 7 | Remove date within year range (SST510) | (written by SST510) | remove date (28) | SCRN0 Cmd07 |
| 8 | Remove date >= publish date | Date Remove From Web cannot be EARLIER than Date Publish ! | both dates (27+28) | SCRN0 Cmd07 |
| 9 | Mode-1 school not zero and in school master | Please enter valid school number. | school (21) | every SCRN1 validation pass |
| 10 | Mode-1 school authority (SGM527) | You are not authorised to access this school. | school (21) | every SCRN1 validation pass |
| 11 | Course short name, if keyed, in course master | Please enter valid course. | course (20) | every SCRN1 validation pass |
| 12 | Course short name, if keyed, in web course file | Course code is not valid web course code. | course (20) | every SCRN1 validation pass |
| 13 | Unit short name, if keyed, in unit master | Please enter valid course unit. | unit (22) | every SCRN1 validation pass |
| 14 | Unit in web course unit file | Course unit is not valid web course unit. | unit (22) | every SCRN1 validation pass |
| 15 | Web-unit validity scan spans system date | Course unit is not valid web course unit. | unit (22) | every SCRN1 validation pass |
| 16 | Year/month, if keyed, month 01-12 | Please enter valid month. | month (23) | every SCRN1 validation pass |
| 17 | Year/month >= system year-month | Yr/Month must be greater than system month. | month (23) | every SCRN1 validation pass |
| 18 | Day code, if keyed, valid (TBLF04, table SZDAYC) | Please enter valid day code. | day (24) | every SCRN1 validation pass |
| 19 | Mode-2 school, if keyed, in school master | (shows message 02 "Please enter valid course unit." - defect, see 23.2/O1) | mode-2 school (25) | every SCRN1 validation pass |

Mechanics: the first failing rule wins; the message moves from the ERR message
array into the 60-character error field shown red at row 20 (SCRN0) or row 20/9
(SCRN1/SCRN3); the field-lock indicator is set (reverse image + protected); on the
next screen pass the locks are cleared (indicators 20-23 and 24-28 moved off) and
the error line is blanked. Validation runs on every pass of the browse screen, not
only on Cmd07. The day field accepts a literal '?' which opens the TBLF03 day-code
list popup; cancelling restores the previously accepted day.

## 11. Business Objects

| Business object | Carried as | Members | Lifecycle in this module |
|---|---|---|---|
| Publish window request | screen fields VFRDT / VTODT | date publish to web, date remove from web (DDMMYYYY keyed) | keyed on SCRN0, validated, used as candidate bounds and copied onto every written record |
| Search criteria | mode-1 fields (school, course short name, unit short name, year/month, day) / mode-2 fields (school, class number) | see SCRN1 | keyed or filled by popups, validated every pass, drive the access path and the filter chain |
| Candidate row | SCRN2 subfile row | selection mark, school, class number, unit short name, actual start date, day, start time, studio figures, teacher name, sizes (max/act/res), hidden peak flag | built by LDSFLE, browsed, marked 'I' or 'X' |
| Fee amount | FEEAMT | computed sum tuition + facility + misc + assessment | computed per marked row at load; zero = silent skip |
| GST rate | GSTRAT | 5.2 rate | resolved once at init (INVDAT + OPTIONS 7503 + GETGST); written to every record |
| Web schedule record | SGMWSD record | 24 fields incl. window, fee, GST, class number, audit | written per accepted class |
| Audit identity | INUSR# | internal user number | resolved from MENUPRF at init (miss = 0); stamped on every record |
| Screen control record | MENUCTL row | control lines | read once at init; result untested |

## 12. Database Analysis

### 12.1 SWS564FM (display file)

Externally described workstation file, five record formats:

- **SCRN0** (date entry): SCDATE (output, screen date), VFRDT (input, publish
  date, DDMMYYYY edit), VTODT (input, remove date), ERROR (output 60A red row 20),
  CTLCTR / CTLSCR (output, reverse-image fields merged from the MENUCTL control
  record), TIME (output). Locks: ind. 27 protects VFRDT, ind. 28 protects VTODT.
  Cmd01 and Cmd07 recognized.
- **SCRN1** (browse, subfile control, OVERLAY on SCRN3): SFLSIZ 10 / SFLPAG 9;
  SEARCH (output 30A, "Now Searching on.." - filled from the KEY description
  array, which the program never populates); mode-1 fields WTRNUM (school),
  WGCSNM (course short name), WGUSNM (unit short name), WIYYMM (year/month),
  WCJDAY (day, with a '?' prompt marker) active on ind. 41 and locked by 21/20/22/
  23/24; mode-2 fields XTRNUM (school), XCLNUM (class number) active on ind. 42,
  locked by 25/26; VFRDT / VTODT displayed read-only (publish window echo);
  SCDATE / TIME output. Commands: F1, F3 (page roll), F2, F4, F5 always; F6 and
  F3-lookup only on ind. 41; F7 on ind. 51 (subfile non-empty).
- **SCRN2** (subfile row): SEL (input, 1 char, underlined) + output columns
  YTRNUM, YCLNUM, YGUSNM, YCLASD (merged from the class master field), YCJDAY,
  YCJSTI, YTDSTR, YTDNUM, TCHNAM, YCLMAX, YCLCUR, YCLRES; hidden carry fields
  YCJETI, YYLASD, YGUNUM, YDAYN, YCLPEK.
- **SCRN3** (legend panel): ERROR (row 20 col 9), CTLSCR, legend rows 22-24
  (Cmd 01-07, 'I' = Class Details, 'X' = Select), written before SCRN1 so the
  browse screen inherits the legend.
- **SCRN4** (key picker, OVERLAY): SL01 / SL02 (input check columns, restricted to
  E/R by the display file), KEY01 / KEY02 (output 30A key descriptions - never
  populated by the program), SCDATE / TIME, CTLCTR / CTLSCR; Cmd01 and 'X' to
  Select per the legend (the 'X' can never be keyed - see 23.2/O6).

### 12.2 File access summary

| File | Access | Purpose |
|---|---|---|
| SGMWSD | WRITE (only write in the program) | one record per accepted class |
| MENUCTL | CHAIN (key 1), open/close around it | screen control lines; result indicator untested |
| MENUPRF | CHAIN (user profile) | internal user number for audit |
| SCHUALL1 | CHAIN (user number + 'Y') | pre-fill mode-1 school field |
| INVDAT | CHAIN (key 1) | current date + century for GST |
| OPTIONS | CHAIN (key 7503) | GST version code |
| TBLSTR | CHAIN (school) | existence x3 (modes 1/2 + name fill at write) |
| SGMCLS | CHAIN (class number) | sizes, peak flag, class data |
| SGMCLM / SGMCLML1 | SETLL + READ (mode-specific) | candidate scan driver |
| SGMCLJ / SGMCLJL1 | SETLL + READE | schedule-row resolution |
| SGMCCT / SGMCCTL1 | CHAIN (course number / short name) | course existence + short name |
| SGMCCU / SGMCCUL1 | CHAIN (unit number / short name) | unit existence + short name |
| SGMCUF | SETLL + READE (KEYFEE) | fee lookup, two attempts |
| STCMST | CHAIN (teacher number) | teacher name source for ARR004 |
| SGMWCD | CHAIN (course) | web-course-code validity |
| SGMWCDL1 | CHAIN + SETLL/READE | web-unit validity (header + detail scan) |
| SGMWSDL3 | SETLL + READE (KWSDL3) | duplicate web-slot check |

### 12.3 SGMWSD record layout

See embedded ERD (section 9A), entity WEB_CLASS_SCHEDULE (SGMWSD), 24 fields,
six-segment key (schedule YYYYMM, school ID, school number, course unit code,
schedule date, schedule start time).

## 13. Data Flow

```
 Menu (S707)
   |  (no CLP staged - controller behaviour Unable to determine from source code)
   v
 SWS564 (interactive, no parameters)
   |  CHAIN MENUCTL (key 1) ----------> control lines (result untested)
   |  CHAIN MENUPRF (user id) --------> INUSR# internal user number (miss: 0)
   |  CHAIN SCHUALL1 (user + 'Y') ----> mode-1 school pre-fill
   |  CALL DAT508 --------------------> screen date (DDMMYYYY with century)
   |  CALL DAT507 --------------------> system date (YYYYMMDD) + system Yr/Mth
   |  EXSR RTRGST --------------------> GST rate once
   |       CHAIN INVDAT (1) ----------> DATCUR + DATCEN
   |       CHAIN OPTIONS (7503) ------> CTLQAL version code
   |       CALL GETGST ----------------> rate
   v
 SCRN0 date loop (VFRDT, VTODT)
   |
   |-- validation: SGM525 (x2), SST510 (x2), DAT507 (system-date compare),
   |               remove >= publish  --> ERROR + locks, stay
   |
   |-- Cmd07 valid --> NEWOPT (access-path choice) --> LDSFLE (filter chain)
   |                     reads SGMCLM/SGMCLML1, SGMCLS, SGMCCU, SGMWCDL1,
   |                     SGMCLJ/SGMCLJL1, SGMWSDL3; CALL SGM527 per row (silent);
   |                     STCMST + CALL ARR004 for teacher name
   v
 SCRN1 browse loop (over SCRN3 legend)
   |
   |-- Cmd02 --> CALL SGM526 (school popup)
   |-- Cmd03 --> CALL SWS562 (unit popup, NOT FOUND program)
   |-- Cmd06 --> CALL SWS561 (course popup)
   |-- day '?' --> CALL TBLF03 (list) + CALL TBLF04 (validate)
   |-- Cmd04 --> SCRN4 picker (KEYS subroutine)
   |-- Cmd05 --> TOGGLE + SETSRC (mode switch, school carried)
   |-- roll ----> LDSFLE (next page)
   |-- 'I' row --> CALL SGM601 (class info popup), mark cleared
   |
   '-- Cmd07 with 'X' rows -->
         for each row: EXSR CRTWSD
           EXSR GETFEE (SGMCUF scan, school fee then all-store)
           fee = 0 --> silent skip
           fee > 0 --> build SGMWSD record --> WRITER SGMWSD
         then clear list, GOTO START (date screen, next batch)
   |
   '-- Cmd01 --> END (program ends)
```

Writes leaving the program: SGMWSD only. All other file access is read.

## 14. User Interface Analysis

### 14.1 SCRN0 - date entry ('SWS564-1')

| Row | Element | Type | Notes |
|---|---|---|---|
| 1 | 'SWS564-1' + control line | display | col 3 / col 18 reverse image, from MENUCTL |
| 1-2 | 'Date:' / 'Time:' + screen date | display | cols 65/71, dd/mm/yyyy, yellow |
| 7 | 'Date Publish To Web :' + VFRDT | input | col 17/40, dd/mm/yyyy, teal; locked (reverse + protected) on ind. 27 |
| 10 | 'Date Remove From Web:' + VTODT | input | col 17/40; locked on ind. 28 |
| 20 | Error line | display | col 12, 60 chars, red |
| 21 | Control line | display | col 2, underlined |
| 22 | 'Cmd 01 = Return' / 'Cmd 07 = Accept' | legend | col 2 / col 65 (red) |

### 14.2 SCRN1 + SCRN3 - browse ('SWS564-2' over legend panel)

| Row | Element | Type | Notes |
|---|---|---|---|
| 1-2 | 'SWS564-2', title, control line, date/time | display | title "Add Web Class Schedule From Class-List" |
| 3 | 'Now Searching on..' + SEARCH | display | col 14/33; filled from the KEY description array (never populated - O6) |
| 5 | mode-1 panel: school / course / unit / Yr-Mth / day | input | col 35-74, teal when active (ind. 41), pink + locked when not; day '?' marker col 74 |
| 6 | mode-2 panel: school / class number | input | col 35-49, active on ind. 42 |
| 7 | publish / remove date echo | display | cols 25 / 63 |
| 9-10 | subfile column heads | display | 'I Class Course Actual - Start Studio Teacher <-- - Size -->' / 'X Sch Number Unit Start Date- Day Time Sch No. Name Max Act Res' |
| 20 | Error line | display | SCRN3, col 9, 60 chars, red |
| 21 | Control line | display | SCRN3, col 2 |
| 22-24 | Legend: Cmd 01 Return, Cmd 02 School, Cmd 03 Course Unit, Cmd 04 Search Key Fields, Cmd 05 Toggle Search, Cmd 06 Course, Cmd 07 Accept, 'I' = Class Details, 'X' = Select | legend | SCRN3; Cmd 03/06/07 legend items shown on ind. 41 only |

### 14.3 SCRN2 - subfile rows

Nine rows per page: selection mark (input), school number, class number, unit
short name, actual start date, day, start time, studio store/no., teacher name,
max/act/res sizes. Hidden carry: end time, actual end date, unit number, day
number, peak flag.

### 14.4 SCRN4 - key picker ('SWS564-3')

"Display Available Searches": two rows, each a selection column (E/R check) plus a
30-char key description (never populated); 'Cmd 01 = Return', ''X' to Select'.
See 23.2/O6 for the anomaly.

## 15. Reports

None. No printer file is declared in the F-specs (all file references are
WORKSTN or DISK) and no output specification writes to any spooled device. The
module's only output is the SGMWSD database records.

## 16. External Interfaces

### 16.1 Program calls

| Program | Called at | Purpose | Availability |
|---|---|---|---|
| DAT508 | L138 | screen date with century | Available (CTLSRC); staged in _SUBPROGRAMS |
| DAT507 | L142, L199, L241, L757 | date conversion (DMY<->YMD): system date, publish, remove, class-start display | Available (CTLSRC); staged in _SUBPROGRAMS |
| SGM525 | L178, L220 | calendar-date validation; flag 'Y' = reject | Available (SCSRC); staged in _SUBPROGRAMS (2,690 B) |
| SST510 | L187, L229 | year-range validation; writes its own 40-char message | Available per subprogram README (SAVED); staged as 3-line placeholder |
| SGM526 | L298 | school selector popup (Cmd02) | Available per subprogram README (SAVED); staged as 3-line placeholder |
| SWS562 | L312 | unit short-name popup (Cmd03) | **Not found** in staged sources |
| SWS561 | L346 | course short-name popup (Cmd06), web-course enquiry | Available (SCSRC); staged in its own folder; two-parameter interface matches |
| SGM527 | L398, L748 | per-school authority check ('Y' = OK) | Available (SCSRC); staged in _SUBPROGRAMS (7,363 B) |
| TBLF03 | L495 | day-code list popup (table SZDAYC) | Available (MMSRC); staged in _SUBPROGRAMS |
| TBLF04 | L508 | day-code validation | Available (MMSRC); staged in _SUBPROGRAMS |
| SGM601 | L576 | class-info popup ('I' mark) | Available (SCSRC); staged in _SUBPROGRAMS (program + CLP + FM) |
| ARR004 | L869 | teacher display-name assembly (first/last/other -> name) | Available; staged in _SUBPROGRAMS (5,709 B) |
| GETGST | L1004 | GST rate resolution | Available (MMSRC); staged in _SUBPROGRAMS |

### 16.2 Display files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SWS564FM | SWS564 | this module's screens | Staged with this module |
| SGM526FM | SGM526 (Cmd02 popup) | school selector screen | Staged in _SUBPROGRAMS (158 B - placeholder-sized) |
| SGM601FM | SGM601 ('I' popup) | class-info screen | Staged in _SUBPROGRAMS (8,625 B) |
| SWS561FM | SWS561 (Cmd06 popup) | course enquiry screen | Staged in the SWS561 folder |
| (SWS562FM) | SWS562 (Cmd03 popup) | unit selector screen | Not found |
| (TBLF03FM) | TBLF03 (day popup) | day-code list screen | Not staged with this module |

## 17. Error Handling

- **Message presentation:** every validation failure moves a text from the ERR
  array (20 elements x 60 chars) into the 60-character ERROR field, shows it red
  at row 20, sets the field-lock indicator, and re-displays the screen. Locks are
  cleared and the error blanked after each EXFMT (indicators 20-23 and 24-28
  moved off; ERROR blanked).
- **Message table provenance:** the 16 message texts exist only in the trailing
  legend block (RPG lines 1097-1113), which is reference text, not compiled
  source. No initialisation code for the ERR array was found in the active
  source; how the texts are loaded at run time is "Unable to determine from
  source code." (Same idiom as sibling modules SWS541/S640.)
- **Utility-supplied text:** SST510 receives a 40-char message field and fills it
  on rejection; its exact range and text are "Unable to determine from source
  code." (placeholder). SGM525 returns a 'Y'/'N' flag; 'Y' is treated as reject
  (meaning inferred from usage).
- **Unchecked conditions:** the MENUCTL chain indicator (99) is never tested; the
  SGMWSD WRITE carries no result indicator or error branch; no file-status or
  program-status handling exists anywhere in the program; the SGM601 popup
  return is not examined.
- **Recovery:** none beyond screen re-display; no data is written until a class
  is accepted, and accepted writes are not rolled back on later failures (there
  are no later failure branches).

## 18. Security

- **Layer 1 (entry):** no CLP is staged for this module (rule 10.4), so no
  controller-level access check can be described. The RPG itself contains no
  authentication call (zero occurrences of any sign-on, SGM580-style or
  GETUSR-style check). Access is enforced by the calling menu and by IBM i object
  authority to the program, its display file, and the files it touches.
- **Layer 2 (data scope):** the in-RPG authority logic is the per-school check
  (SGM527): visible at mode-1 search validation ("You are not authorised to
  access this school." + school field lock) and silent per row during the
  candidate scan. The load path performs no further authority check.
- **Identity:** the signed-on user id (from the program data structure) resolves
  the internal user number via MENUPRF; a miss yields 0, which is then stamped
  into the audit fields of every written record (see 23.2/O13).
- **Batch:** none. No SBMJOB, SBMPGM or MSGJOBQ anywhere; everything runs in the
  user's interactive job.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    MENU["Music School Administration menu S707"] --> RPG["SWS564 interactive RPG"]
    RPG --> D1["DAT508 screen date"]
    RPG --> D2["DAT507 date conversion"]
    RPG --> V1["SGM525 calendar-date check"]
    RPG --> V2["SST510 year-range check, placeholder"]
    RPG --> P1["SGM526 school popup, placeholder"]
    RPG --> P2["SWS562 unit popup, not found"]
    RPG --> P3["SWS561 course popup"]
    RPG --> P4["TBLF03 day-code list"]
    RPG --> P5["TBLF04 day-code validation"]
    RPG --> P6["SGM601 class-info popup"]
    RPG --> A1["SGM527 school authority check"]
    RPG --> A2["ARR004 teacher name assembly"]
    RPG --> A3["GETGST GST rate"]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (S707) | Invokes the program directly (no CLP staged) |
| 1 | SWS564 | Interactive program: screens, filtering, fee/GST, writes |
| 2 | DAT508, DAT507, SGM525, SST510 | Date and validity utilities |
| 2 | SGM526, SWS562, SWS561, TBLF03, TBLF04, SGM601 | Pop-up selection and validation programs |
| 2 | SGM527, ARR004, GETGST | Authority, teacher-name, GST services |

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    M["Menu invocation S707"] --> R["SWS564 interactive RPG"]
    R --> F0["SWS564FM display screens"]
    R --> F1["MENUCTL control record"]
    R --> F2["MENUPRF user preference"]
    R --> F3["SCHUALL1 school access"]
    R --> F4["Class files: SGMCLM, SGMCLML1, SGMCLS, SGMCLJ, SGMCLJL1"]
    R --> F5["Course files: SGMCCT, SGMCCTL1, SGMCCU, SGMCCUL1, SGMCUF"]
    R --> F6["Web files: SGMWCD, SGMWCDL1, SGMWSDL3 (definitions not staged)"]
    R --> F7["Support files: TBLSTR, STCMST, INVDAT, OPTIONS"]
    R --> F8["SGMWSD WMT class schedule (write only)"]
    R --> U1["Date helpers: DAT508, DAT507, SGM525, SST510"]
    R --> U2["Popups: SGM526, SWS562, SWS561, TBLF03, TBLF04, SGM601"]
    R --> U3["Services: SGM527, ARR004, GETGST"]
```

## 21. Logical Architecture

- **Presentation:** one OPM display file (SWS564FM) with a date-entry screen, a
  subfile browse screen over a legend panel, and an (anomaly-laden) key-picker
  screen; seven command keys and two row action codes.
- **Application logic:** a single interactive program implementing the whole
  business process: eligibility filtering (a 14-step chain), fee and GST
  computation, and record writing. No middleware, no work files.
- **Orchestration:** none beyond the program itself - no CLP, no batch job, no
  downstream dispatch. The module is a leaf: it ends its own writes.
- **Lookup services:** date utilities, popup selection programs, authority and
  name services, and the GST service, all synchronous calls in the user's job.
- **Data:** reads span 20 files; writes touch exactly one (SGMWSD).

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5 (Business Rules wiki section 5 carries the business-level variant) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and 12.3 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does not
explain is marked accordingly.

### 23.1 Code Complexity

- SWS564.RPG: 1,113 lines, 263 column-7 '*' comment lines, 0 column-7 '-' lines.
  21 file references (1 workstation + 20 disk), 9 subroutines, 19 CALL statements.
  The densest logic is LDSFLE (L652-L857, the 14-step filter chain) and the
  SCRN1 command/validation block (L281-L592).
- 121 lines carry corrupted non-ASCII bytes in columns 1-5 (legacy SEU change
  marks). Per the fixed-format rule these are sequence-area noise, not comment
  markers; column 7 governs. This document does not reproduce them.
- SWS564FM.DSPF: 276 lines, five record formats, subfile 9 per page.

### 23.2 Notable Patterns and Defects

- **O1 (mode-2 message defect):** the mode-2 school existence check (L536-L541)
  moves ERR,2 ("Please enter valid course unit.") instead of ERR,1 ("Please enter
  valid school number.") - copy/paste residue from the mode-1 block. User-visible
  effect: a misleading message on a school error in mode 2.
- **O2 (unused messages):** ERR,13 and ERR,14 (the CommencementDate texts) are
  defined in the legend block but never referenced by active code; likely
  vestigial from an earlier design that compared the window against a
  commencement date.
- **O3 (message load mechanism unknown):** the ERR array (20 x 60) has no
  initialisation code in the active source; the 16 texts exist only in the
  trailing legend block (L1097-L1113). How the texts reach the array is
  "Unable to determine from source code."
- **O4 (unexplained change marker):** the marker "27054" appears at L449 and
  L468, wrapping the web-unit validity scan block; the program header lists only
  051223 and 240524. The change intent is "Unable to determine from source
  code."
- **O5 (MENUCTL not a gate):** the start-up chain sets indicator 99 without
  testing it; a missing control record has no defined effect.
- **O6 (key-picker anomaly):** SCRN4's key description fields (KEY01/KEY02) and
  the KEY description array (KEY,1/KEY,2, feeding the "Now Searching on.." field)
  are never populated by the program; the picker's selection columns carry
  CHECK(ER) (E/R only) while the program tests for 'X'. As written the picker
  cannot set a selection. Whether the screen was ever usable in production is
  "Unable to determine from source code."
- **O7 (comment-area residue):** the EXFMT lines L163 and L281 carry a trailing
  "SCRN1" token in columns 60-64 - the comment area of the C-spec. Annotation
  residue; no operational effect (the formatted records are SCRN0 and SCRN1
  respectively).
- **O8 (GST resolved once):** RTRGST runs at init only (L161); the same rate is
  written to every record in the session, even across a rate change. As coded.
- **O9 (SGM525 flag semantics):** 'Y' is treated as reject; the program is not
  documented here and the meaning is inferred from usage. SGM525 internals:
  "Unable to determine from source code."
- **O10 (SST510 own message):** the year-range rejection text is written by
  SST510 into a 40-char field; the placeholder source does not reveal the range
  or the text ("Unable to determine from source code.").
- **O11 (staged-file marker bytes):** 121 lines carry invalid high bytes in the
  sequence-number area; per the fixed-format rule they do not make any line a
  comment. Ground truth for this module: 1,113 lines, 263 col-7 '*' comments,
  0 col-7 '-' lines.
- **O12 (two-digit chain indicators):** chain result indicators appear as two
  digits (99, 97, 96, 95, 94, 93, 92, 91, 57, 55); indicator ON = record NOT
  found, confirmed by the immediately following conditionals at roughly a dozen
  sites. House staging style; no behavioural ambiguity in the traced branches.
- **O13 (zero user number fallback):** a MENUPRF miss sets the internal user
  number to 0, which is then written into the created-by/updated-by fields of
  every record. Business risk: audit trails can carry user 0.
- **O14 (no write error handling; no commit control):** the SGMWSD WRITE has no
  result indicator; no file-status, program-status, commit or rollback logic
  exists. A write failure would surface as an RPG message at the system level.
- **O15 (toggle convention comment):** the H-spec comment block (L14-L18)
  documents a "PARM TOG" convention (0 = School/CourseUnit/Month/Day key,
  1 = School/ClassNumber key) although no entry parameter is active; the runtime
  equivalent is the TOG counter and indicators 41/42.

### 23.3 Missing Documentation

- **SWS562** (Cmd03 unit popup): not found anywhere in the staged sources; its
  screen, parameters and filtering are "Unable to determine from source code."
- **SGMWCD, SGMWCDL1, SGMWSDL3**: no staged file definitions; internal structure
  is "Unable to determine from source code." (business effects documented from
  usage).
- **SGM526, SST510**: staged as 3-line placeholders (marked SAVED in the
  subprogram README); internals not documented.
- **Menu definition**: the S707 menu panel is not staged; the menu row comes from
  the batch reference list.
- **CLP/controller**: none staged; any pre-menu behaviour is "Unable to
  determine from source code."

### 23.4 Commented-out / removed code

All 263 column-7 '*' comment lines in the staged SWS564.RPG, grouped:

- Header and modification history (lines 1-19): program name, author, the 051223
  and 240524 changes, the inactive "PARM TOG" note (O15).
- File-declaration notes and section banners (throughout): descriptive only.
- Inline logic notes at the decision points (e.g. L151 "Default day is blank",
  L663-L668 status/type comments, L726-L727 month-window comments, L775-L776,
  L790, L839, L889, L931, L958, L985, L996, L1048, L1052, L1068-L1069).
- The trailing legend block (L1094-L1113): the search-key legend (options 01/02)
  and the 16-message ERR table - reference text, not compiled (O3).
- No column-7 '-' lines exist in this member; change markers in columns 1-5
  ("-C", "| C", "27054C", "05123C", "24054C") with a blank column 7 are active
  code per the fixed-format rule.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SGMWSD | SWS564 | WMT Class Schedule - the only file written | Available; definition staged (SGMWSD.pf in _SUBPROGRAMS) |
| SGMCLS | SWS564 | Class master: sizes, peak flag, class data | Available; definition staged (_SUBPROGRAMS) |
| SGMCLM | SWS564 | School class master: candidate scan (mode 2) | Available; definition staged (_SUBPROGRAMS) |
| SGMCLML1 | SWS564 | School class master logical: candidate scan (mode 1) + access paths | Available; definition staged (_SUBPROGRAMS) |
| SGMCLJ | SWS564 | Class subject schedule (day-keyed access) | Available; definition staged (_SUBPROGRAMS) |
| SGMCLJL1 | SWS564 | Class subject schedule logical (forward/backward search) | Available; definition staged (_SUBPROGRAMS) |
| SGMCCT | SWS564 | Course master: existence, short name | Available; definition staged (_SUBPROGRAMS) |
| SGMCCTL1 | SWS564 | Course master logical (short-name access) | Available; definition staged (_SUBPROGRAMS) |
| SGMCCU | SWS564 | Course unit master: existence, short name | Available; definition staged (_SUBPROGRAMS) |
| SGMCCUL1 | SWS564 | Course unit master logical (short-name access) | Available; definition staged (_SUBPROGRAMS) |
| SGMCUF | SWS564 | Course unit fee: fee lookup | Available; definition staged (_SUBPROGRAMS) |
| TBLSTR | SWS564 | School master: existence x3, name fill | Available; definition staged (_SUBPROGRAMS) |
| STCMST | SWS564 | Teacher master: name source for ARR004 | Available; definition staged (SST930 folder) |
| MENUPRF | SWS564 | Menu preference: internal user number | Available (CTLSRC); definition staged (_SUBPROGRAMS) |
| MENUCTL | SWS564 | Screen control lines | Available (CTLSRC); definition staged (_SUBPROGRAMS) |
| INVDAT | SWS564 | Current date file: GST resolution | Available; definition staged (SST930 folder) |
| OPTIONS | SWS564 | Options file entry 7503: GST version code | Available; definition staged (_SUBPROGRAMS) |
| SCHUALL1 | SWS564 | School access logical: start-up school pre-fill | Available; definition staged (_SUBPROGRAMS) |
| SGMWCD | SWS564 | Web course file: web-course-code validity | **Not found** (definition not staged) |
| SGMWCDL1 | SWS564 | Web course unit file: web-unit validity scan | **Not found** (definition not staged) |
| SGMWSDL3 | SWS564 | Logical on SGMWSD: duplicate web-slot check | **Not found** (definition not staged) |
| SGMWSDL6 | (none in this module) | Logical on SGMWSD keyed by class# - staged for sibling modules | Available; staged but unused by SWS564 |

### A.2 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| DAT508 | SWS564 | Screen date with century | Available (CTLSRC); staged in _SUBPROGRAMS |
| DAT507 | SWS564 | Date conversion (4 call sites) | Available (CTLSRC); staged in _SUBPROGRAMS |
| SGM525 | SWS564 | Calendar-date validation (2 call sites) | Available (SCSRC); staged in _SUBPROGRAMS (2,690 B) |
| SST510 | SWS564 | Year-range validation (2 call sites) | Available per README (SAVED); staged as 3-line placeholder |
| SGM526 | SWS564 | School selector popup (Cmd02) | Available per README (SAVED); staged as 3-line placeholder |
| SWS562 | SWS564 | Unit selector popup (Cmd03) | **Not found** |
| SWS561 | SWS564 | Course selector popup (Cmd06) | Available (SCSRC); staged in its own folder; interface matches |
| SGM527 | SWS564 | School authority check (2 call sites) | Available (SCSRC); staged in _SUBPROGRAMS (7,363 B) |
| TBLF03 | SWS564 | Day-code list popup | Available (MMSRC); staged in _SUBPROGRAMS |
| TBLF04 | SWS564 | Day-code validation | Available (MMSRC); staged in _SUBPROGRAMS |
| SGM601 | SWS564 | Class-info popup | Available (SCSRC); staged in _SUBPROGRAMS (RPG + CLP + FM) |
| ARR004 | SWS564 | Teacher name assembly | Available; staged in _SUBPROGRAMS (5,709 B) |
| GETGST | SWS564 | GST rate resolution | Available (MMSRC); staged in _SUBPROGRAMS |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SWS564FM | SWS564 | The module's screens (5 record formats) | Staged with this module |
| SGM526FM | SGM526 | School selector screen | Staged in _SUBPROGRAMS (158 B - placeholder-sized) |
| SGM601FM | SGM601 | Class-info screen | Staged in _SUBPROGRAMS (8,625 B) |
| SWS561FM | SWS561 | Course enquiry screen | Staged in the SWS561 folder |
| (SWS562FM) | SWS562 | Unit selector screen | **Not found** |

### A.4 Printer Files

None. No printer file is declared or referenced by any staged member of this
module.

### A.5 Summary

- Staged with this module: SWS564.RPG (1,113 lines), SWS564FM.DSPF (276 lines).
  No CLP staged (rule 10.4).
- Staged definitions consulted: 17 .pf/.lf files (see A.1).
- Staged called-program sources consulted: SGM525, SGM527, SGM601, ARR004,
  DAT507, DAT508, GETGST, TBLF03, TBLF04, SWS561 (own folder).
- Available per the batch dependency rule: DAT507/DAT508/MENUCTL (CTLSRC),
  TBLF03/TBLF04/GETGST (MMSRC), SGM525/SGM527/SGM601 (SCSRC).
- Placeholders (SAVED per README): SGM526, SST510.
- **Not found:** SWS562 (program); SGMWCD, SGMWCDL1, SGMWSDL3 (file
  definitions).

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced in the
staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SWS564.RPG | RPG | 1,113 | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\SWS564.RPG |
| SWS564FM.DSPF | DSPF | 276 | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\SWS564FM.DSPF |
| SGMWSD.pf | PF DDS | 44 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf |
| SGMCLS.pf | PF DDS | 40 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf |
| SGMCLM.pf | PF DDS | 34 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLM.pf |
| SGMCLML1.lf | LF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLML1.lf |
| SGMCLJ.pf | PF DDS | 20 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJ.pf |
| SGMCLJL1.lf | LF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJL1.lf |
| SGMCCT.pf | PF DDS | 40 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf |
| SGMCCTL1.lf | LF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf |
| SGMCCU.pf | PF DDS | 34 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf |
| SGMCCUL1.lf | LF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCUL1.lf |
| SGMCUF.pf | PF DDS | 32 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCUF.pf |
| TBLSTR.pf | PF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| MENUPRF.pf | PF DDS | 10 | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| MENUCTL.pf | PF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| OPTIONS.pf | PF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf |
| SCHUALL1.lf | LF DDS | - | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf |
| STCMST.pf | PF DDS | - | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| INVDAT.pf | PF DDS | - | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose (evidence lines may cite source), markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 1,113 lines, 263 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Menu invocation (no CLP)

| Target | Kind | Purpose | Where staged |
|---|---|---|---|
| SWS564 | Menu call | Menu S707 invokes the program directly | Staged with this module |

No CLP is staged for this module; any controller behaviour (authority, routing,
cleanup) is "Unable to determine from source code." (rule 10.4).

### D.2 SWS564 (main program)

| Target | Kind | Purpose | Where staged |
|---|---|---|---|
| DAT508 | Outbound call | Screen date with century (init) | Available (CTLSRC) |
| DAT507 | Outbound call | Date conversion: system date (init), publish date, remove date, class-start display | Available (CTLSRC) |
| SGM525 | Outbound call | Calendar-date validation of both window dates | Available (SCSRC), staged |
| SST510 | Outbound call | Year-range validation of both window dates; writes its own message | Placeholder (SAVED) |
| SGM526 | Outbound call | School selector popup (Cmd02); receives user number + active school, returns the selection | Placeholder (SAVED) |
| SWS562 | Outbound call | Unit short-name popup (Cmd03); receives user number + unit short name, returns the selection | **Not found** |
| SWS561 | Outbound call | Course short-name popup (Cmd06); receives user number + course short name, returns the selection | Available, staged (own folder) |
| SGM527 | Outbound call | School authority check: search validation (visible) + candidate scan (silent) | Available (SCSRC), staged |
| TBLF03 | Outbound call | Day-code list popup (table SZDAYC) | Available (MMSRC), staged |
| TBLF04 | Outbound call | Day-code validation | Available (MMSRC), staged |
| SGM601 | Outbound call | Class-info popup for 'I'-marked rows; receives the class number | Available (SCSRC), staged |
| ARR004 | Outbound call | Teacher name assembly from first/last/other name | Available, staged |
| GETGST | Outbound call | GST rate from version code, century, date | Available (MMSRC), staged |

No SBMJOB, no SBMPGM, no MSGJOBQ: everything runs synchronously in the user's
interactive job.

### D.3 File I/O

| File | Program | Access |
|---|---|---|
| SWS564FM | SWS564 | EXFMT/WRITE/UPDAT: SCRN0, SCRN1 (+SCRN3 overlay), SCRN2 subfile, SCRN4 |
| MENUCTL | SWS564 | OPEN + CHAIN (key 1) + CLOSE at init (indicator untested) |
| MENUPRF | SWS564 | CHAIN (user profile) at init |
| SCHUALL1 | SWS564 | CHAIN (user number + 'Y') at init |
| INVDAT / OPTIONS | SWS564 | CHAIN (1 / 7503) at init (GST) |
| SGMCLM / SGMCLML1 | SWS564 | SETLL + READ per page (mode-specific access paths) |
| SGMCLS / SGMCCU / SGMWCDL1 | SWS564 | CHAIN per candidate row (skip on miss) |
| SGMCLJ / SGMCLJL1 | SWS564 | SETLL + READE per candidate (schedule-row resolution) |
| SGMWSDL3 | SWS564 | SETLL + READE (KWSDL3 key) duplicate check |
| SGMWCD / SGMCCT / SGMCCTL1 / SGMCCUL1 | SWS564 | CHAIN in search validation |
| TBLSTR | SWS564 | CHAIN (search validation x2 modes, name fill at write) |
| STCMST | SWS564 | CHAIN per listed row (teacher name) |
| SGMCUF | SWS564 | SETLL + READE per marked row (KEYFEE, two attempts) |
| SGMWSD | SWS564 | WRITE only (one record per accepted class) |

Total CALL statements traced: 19 in SWS564 to 13 distinct programs, all
synchronous; no asynchronous job submission anywhere in the module.

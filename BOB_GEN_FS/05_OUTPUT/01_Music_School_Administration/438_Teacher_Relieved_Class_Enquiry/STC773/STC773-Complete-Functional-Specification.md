# STC773 -- Teacher Relieved Class Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File Name | Status | Mermaid Source |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.7 |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC773CL.CLP | CL controller (CLP) | 28 | 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773CL.CLP |
| STC773.RPG | OPM RPG main program | 457 | 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773.RPG |
| STC773FM.DSPF | Display file (SCRN1 / SCRN2 subfile / SCRN3) | 146 | 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773FM.DSPF |

Supporting staged sources consulted for interfaces and data definitions: STC501, SGM525,
SGM527, SST508 (placeholders), DATE06, DAT506, DAT508 (sub-program inventory),
STCMST.pf, SGMCCUL1.lf, MENUPRF.pf (physical/logical file definitions).

### 1.2 Scope

This document is the functional specification and logical design for the Teacher Relieved
Class Enquiry module (STC773), a read-only green-screen enquiry in the Music School
Administration system. It lets an authorised user list the classes from which a specific
teacher has been relieved (relief records), within a relieved date range, optionally
filtered by course unit and teaching day, and open the leave application detail behind any
listed row.

The module never writes to any database file. It consists of a 28-line CL controller
(STC773CL) that performs the School User access check, and a 457-line OPM RPG program
(STC773) that drives one display file with three record formats.

Out of scope: the detail program STC732 (not present in staged source -- its behaviour is
documented only as far as the call parameters allow), the menu program that launches this
module, and any data-load or maintenance program for the relieved class file.

---

## 2. Program Overview

### 2.1 STC773CL.CLP (CL Controller, 28 lines)

The controller does four things:

1. Declares fixed variables: &MINLVL = 1 (minimum access level), &PRGNM = 'STC773',
   &TCHR# = 0, &FLAG = ' ' (blank = called from menu).
2. Retrieves the IBM i user profile name into &ASUSR (RTVUSRPRF RTNUSRPRF).
3. Calls SGM580 with parameters ('SCH', user profile, min level, inner number, user level,
   program name 'STC773', cancel code, start number, special level). If the returned
   cancel code is not 'OK', the program ends (GOTO END) without any message.
4. On success, calls STC773 with two parameters: teacher number (0) and flag (blank).

### 2.2 STC773.RPG (OPM RPG Main Program, 457 lines)

Entry parameters:

| Parameter | Size | Meaning |
|---|---|---|
| XTCNUM | Numeric 5,0 | Teacher number pre-loaded by a calling program (0 when called from the menu) |
| XFLG | Character 1 | 'I' = called by another program (locks teacher number, hides Cmd02); blank = called by the CL controller |

File open (F-specs):

| File | Access | Key | Purpose |
|---|---|---|---|
| STC773FM | Workstation, keyed subfile (KSFILE SCRN2), with INFDS | -- | Display file (SCRN1/SCRN2/SCRN3) |
| MENUCTL | Disk, uncommitted (UC) | key 1 | Screen header/footer text |
| MENUPRF | Disk, keyed (K) | user profile | School user number resolution |
| SGMCCUL1 | Disk, keyed (K) | short name | Course unit lookup/validation |
| STCMST | Disk, keyed (K) | teacher number | Teacher validation and name |
| STCRELL9 | Disk, keyed (K) | teacher + date | Relieved class file (primary) |
| STCAPL | Disk, keyed (K) | appointment number | Leave type resolution |

Program structure:

- *ENTRY PLIST -- parameter handling, header load, user number resolution, default date
  computation, first list load (EXSR NEWOPT), then the main input/output loop.
- Main loop (tag START) -- EXFMT SCRN1, key dispatch (Cmd01, Cmd02, Cmd03), field
  validation, and selection (I) processing.
- NEWOPT (subroutine) -- repositions the list on teacher number + Date From and loads the
  first page via LDSFLE.
- LDSFLE (subroutine) -- reads forward through STCRELL9, applies filters, runs the per-row
  access check, resolves the leave type, and fills up to 10 subfile rows.

Error messages: compile-time ERR array, 10 x 60 characters (9 defined, 8 used; ERR,4 is
defined but never raised).

### 2.3 STC773FM.DSPF (Display File, 146 lines)

| Record Format | Type | Purpose |
|---|---|---|
| SCRN1 | SFLCTL(SCRN2), SFLSIZ 11, SFLPAG 10, OVERLAY, KEEP, BLINK, PRINT-capable subfile | Search fields, list column headers, command keys |
| SCRN2 | SFL (subfile) | 10 list rows per page; PRINT keyword present |
| SCRN3 | Overlay | Footer: screen title line, command key legend, error message line |

Key definitions on SCRN1: CF01 (Return), CHANGE(02) (any change sets indicator 02), CF02
(only when indicator 60 is OFF, i.e. menu mode), CF03, ROLLUP(03) (only when indicator
55 is ON, i.e. more records remain). Subfile display controlled by indicator 50
(SFLDSP/SFLDSPCTL), subfile clear by 50, record counter field SFSTRT (SFLRCDNBR).

---

## 3. Functional Specification

### 3.1 Entry and Initialisation

1. The CL controller verifies the School User account and access level (minimum 1). On
   failure it exits silently; on success it calls STC773 with teacher number 0 and a blank
   flag.
2. If the flag is 'I' (called by another program), indicator 60 is SET: the teacher number
   field becomes protected (not editable), its colour turns green, and the Cmd02 key is
   hidden. The caller's teacher number is loaded into the field.
3. The screen header is read from MENUCTL (key 1) and the file is closed.
4. The school user number is resolved: the current IBM i user profile is chained to
   MENUPRF. If found, the school user number is stored (used later for per-row access
   checks); if not found, the number is set to 0.
5. Default search dates are computed from the system date (see 3.2 and Section 23.4 for
   the full derivation, including a defect in the Date To default).
6. The first list load runs (subroutine NEWOPT) with the initial teacher number: when
   called from the menu this is 0, so no records are listed until a teacher is entered.
7. The screen (SCRN1 with SCRN3 footer) is displayed.

### 3.2 Search Screen (SCRN1)

The search screen collects, in business terms:

- **Relief Teacher** (mandatory): the teacher whose relieved classes are to be listed.
  Editable in menu mode; the Cmd02 key opens the common teacher search popup (STC501).
  The resolved teacher name is displayed beside the number.
- **Course Unit** (optional filter): a course unit short name. The Cmd03 key opens the
  course unit search popup (SGM551); the resolved unit description is displayed beside
  the short name.
- **Relieved Day** (optional filter): a one-character day code. A question mark typed in
  the field loads the last day code value from the shared day reference table; the
  resolved day description is displayed beside the field.
- **Relieved Date From / Date To** (mandatory): DDMMYYYY display dates delimiting the
  list. Defaults are system-date-derived (From = tomorrow; To = derived value -- see
  Known Finding in Section 23.4).
- **System date** (display only) in the top-right corner with the 'Date:' label, and the
  time of day next to the screen title.

Keys: Cmd01 = Return (exit); Cmd02 = Search Teacher# (menu mode only); Cmd03 = Course
Unit; Roll-Up = next page of the list (enabled only while more records remain); Enter =
validate and (re)generate the list.

### 3.3 List Generation (NEWOPT + LDSFLE)

On a valid Enter, or after a search field change (indicator 02):

1. The list is positioned on (teacher number, Date From) in the relieved class file
   (SETLL with key list ZTCNUM + WFRDTE). Records before that point are not reachable
   (forward-only positioning).
2. Records are read forward (READE) until the end of the file or until a record's
   relieved date is later than Date To.
3. Each record is filtered out (skipped) when:
   - its class status is 'V' (meaning of the status: Unable to determine from source
     code), or
   - a course unit filter is entered and the record's course unit short name differs
     from the filter, or
   - a day filter is entered and the record's teaching day differs from the filter.
4. For each surviving record:
   - the per-row school access check runs (SGM527 with the user's school user number and
     the record's school number). If the result is not 'Y', the row's selection column
     carries the flag '1' and the row displays in protected blue; otherwise the
     selection column is an editable field;
   - the leave type is resolved: the record's appointment number is chained to the leave
     application file; on a match the leave type and the appointment number are stored on
     the row, otherwise the leave type is blank;
   - the last appointment date and the relieved date are converted from YYYYMMDD to
     DDMMYYYY for display;
   - the row is written to the subfile (up to 10 rows per page).
5. A subfile record counter (SFLRCDNBR) tracks how many rows are loaded; the Roll-Up key
   (indicator 55 = more records remain) loads the next page.

### 3.4 Selection and Detail

- When the subfile is empty, Enter simply re-displays the search screen.
- Otherwise each selected row is processed in order:
  - **I in the selection column**: the mark is cleared, the row is updated, and the
    leave application detail program (STC732) is called with three parameters: the user's
    school user number, the row's appointment number, and the row's application sequence
    number. After STC732 returns, the list is redisplayed.
  - **Any other non-blank entry** in the selection column: it is silently cleared and the
    row is updated; no detail opens.
- Note: the module does not suppress the I selection on rows flagged as unauthorised
  (selection column '1'); whether STC732 enforces its own access check is Unable to
  determine from source code (STC732 is not staged).

### 3.5 Exit

Cmd01 (or an equivalent return key) sets the end-of-program indicator and the program
returns to the caller (menu or calling program).

---

## 4. Logical Application Structure

```
Menu / calling program
  |
  v
STC773CL (CL) ..................................... School User auth gate (SGM580)
  |  PARM(teacher# = 0, flag = ' ')
  v
STC773 (OPM RPG)
  |-- Entry/initialisation block
  |     header load (MENUCTL), user number (MENUPRF),
  |     default dates (DATE10, DAT507, DAT512, DATE06),
  |     first list load
  |-- Main loop (SCRN1/SCRN3)
  |     key dispatch: Cmd01 exit / Cmd02 STC501 / Cmd03 SGM551
  |     validation: STCMST, SGMCCUL1, TBLF03/TBLF04, SGM525
  |     selection: I -> STC732
  |-- NEWOPT (subroutine): position + first page
  |-- LDSFLE (subroutine): page reader
        filters, SGM527 per-row access, STCAPL chain,
        DAT507 date display conversion
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu (or a calling program) launches STC773CL. The controller obtains the user
profile and calls SGM580 ('SCH', minimum level 1, program 'STC773'). A non-'OK' cancel
code ends the program silently. On success, STC773 starts with the passed teacher number
and flag. It loads the screen header, resolves its school user number from the User
Preference register, computes the default relieved date range, performs the initial list
positioning (which lists nothing for a blank/zero teacher), and displays SCRN1.

In the main loop the user can exit (Cmd01), search for a teacher (Cmd02, menu mode),
search for a course unit (Cmd03), page forward (Roll-Up), or press Enter. On Enter the
program validates the search fields in sequence: teacher number must exist in Teacher
Master; an entered course unit short name must exist in the Course Unit file; an entered
day code must be valid in the day reference table ('?' loads the last day code first);
Date From must be present and a valid DDMMYYYY calendar date; Date To must be present,
a valid DDMMYYYY calendar date, and not earlier than Date From. Any failure displays the
matching error message on SCRN3 row 21 and returns to the search screen without listing.

On success (or after any search-field change), the list is re-positioned on teacher
number plus Date From and read forward to Date To. Rows are filtered (class status 'V'
skipped; course unit and day filters applied). For each kept row the school access check
(SGM527) is applied -- unauthorised rows are flagged in the selection column and shown in
protected blue -- and the leave type is resolved from the leave application file. Up to
10 rows are displayed per page; Roll-Up loads further pages. Marking a row with I and
pressing Enter opens the leave application detail (STC732) for that row.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Teacher Relieved Class Enquiry] --> B[STC773CL: SGM580 auth check, level 1]
    B --> C{Authorised}
    C -- no --> D[Exit silently to menu]
    C -- yes --> E[STC773 init: header, school user number, default dates]
    E --> F[SCRN1: search screen]
    F --> G{Key}
    G -- Cmd01 --> H[Exit]
    G -- Cmd02 menu mode --> I[Teacher search popup STC501]
    I --> F
    G -- Cmd03 --> J[Course unit search popup SGM551]
    J --> F
    G -- Roll-Up --> K[Load next page of list]
    K --> F
    G -- Enter --> L{Teacher number valid}
    L -- no --> M[ERR 1 on row 21]
    M --> F
    L -- yes --> N{Course unit valid if entered}
    N -- no --> O[ERR 2]
    O --> F
    N -- yes --> P{Day valid if entered}
    P -- no --> Q[ERR 3]
    Q --> F
    P -- yes --> R{Date From present and valid}
    R -- no --> S[ERR 5 or 6]
    S --> F
    R -- yes --> T{Date To present and valid and not before From}
    T -- no --> U[ERR 7 or 8 or 9]
    U --> F
    T -- yes --> V[Position relief file on teacher + From; read forward to To]
    V --> W[Filter rows: status V, course unit, day]
    W --> X[Per row: school access check SGM527; leave type from STCAPL]
    X --> Y[Display up to 10 rows]
    Y --> Z{Row marked I}
    Z -- yes --> AA[Open leave application detail STC732]
    AA --> Y
    Z -- no --> F
```

---

## 6. Decision Logic

| ID | Decision | Where | True Branch | False Branch |
|---|---|---|---|---|
| D-001 | Cancel code from SGM580 equals 'OK' | STC773CL | Call STC773 | End program silently |
| D-002 | Entry flag equals 'I' | STC773 *ENTRY | Indicator 60 ON (teacher field locked, Cmd02 hidden) | Indicator 60 OFF (menu mode) |
| D-003 | Cmd01 pressed | Main loop | End program (SETON LR, RETRN) | Continue dispatch |
| D-004 | Cmd02 pressed (and indicator 60 OFF) | Main loop | Call STC501, load returned teacher number | Continue |
| D-005 | Cmd03 pressed | Main loop | Call SGM551; if returned short name non-blank, load and chain SGMCCUL1 for description | Continue |
| D-006 | Teacher number chains to Teacher Master | Main loop | Build display name via SST508 | ERR,1, return to search screen |
| D-007 | Course unit short name entered | Main loop | Chain SGMCCUL1: match -> resolve number and description; no match -> ERR,2 | Skip course unit validation |
| D-008 | Day field equals '?' | Main loop | Call TBLF03 (partition SZDAYC) to load last day code; if blank result, keep prior value | Continue |
| D-009 | Day field non-blank (after ? handling) | Main loop | Call TBLF04: valid flag 'Y' -> load description; otherwise ERR,3 | Skip day validation |
| D-010 | Date From is zero (blank) | Main loop | ERR,5 | Convert to YYYYMMDD; SGM525 check: invalid -> ERR,6 |
| D-011 | Date To is zero (blank) | Main loop | ERR,7 | Convert to YYYYMMDD; SGM525 check: invalid -> ERR,8 |
| D-012 | Date To earlier than Date From | Main loop | ERR,9 | Continue to list generation |
| D-013 | Indicator 02 ON (any search field changed) | Main loop, after validation | Re-run NEWOPT (list regeneration) | Proceed to selection processing |
| D-014 | Subfile empty (indicator 51 OFF) | Main loop | Return to search screen | Process selected rows |
| D-015 | Row selection equals 'I' | Selection loop | Clear mark, update row, call STC732 | -- |
| D-016 | Row selection non-blank (not 'I') | Selection loop | Clear mark, update row | -- |
| D-017 | Record relieved date greater than Date To | LDSFLE | Stop reading (LEAVE) | Continue |
| D-018 | Record class status equals 'V' | LDSFLE | Skip record | Continue |
| D-019 | Course unit filter entered and differs from record | LDSFLE | Skip record | Continue |
| D-020 | Day filter entered and differs from record | LDSFLE | Skip record | Continue |
| D-021 | SGM527 access result not 'Y' | LDSFLE | Row flagged (selection '1', protected blue) | Selection column editable |
| D-022 | Appointment number chains to Leave Application | LDSFLE | Store leave type and appointment number on row | Leave type stays blank |
| D-023 | Roll-Up pressed (and indicator 55 ON) | SCRN1 key handling | Load next page via LDSFLE | -- |

---

## 7. State Transitions

The module has no persisted state; its state is the screen/subfile state:

| State | Entered When | Left When |
|---|---|---|
| Initialisation | Program start | SCRN1 first display |
| Search idle | After initialisation or after any validation failure or list regeneration | A key or Enter is pressed |
| Listing | Valid search accepted (NEWOPT + LDSFLE ran) | Enter (selection), Roll-Up (next page), or field change (regenerate) |
| Detail | Row marked I and Enter pressed | STC732 returns |
| Terminated | Cmd01 pressed | -- |

Mode variants that co-exist with the above states:

- **Menu mode** (flag blank): teacher number editable, Cmd02 visible.
- **Called-by-program mode** (flag 'I', indicator 60 ON): teacher number protected and
  pre-loaded, Cmd02 hidden.
- **Unauthorised-row flag** (indicator 62 per row): row shown in protected blue with
  selection column value '1'; co-exists with Listing.

There are no record state transitions (no write, update, or delete operations).

---

## 8. Business Rules

The complete business rule set, as documented in `STC773-Business-Rules-Wiki.md`
(Business View v2):

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC773CL) retrieves the IBM i user profile and calls SGM580
before calling STC773. SGM580 checks whether the user matches a registered School User
record. If the check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the enquiry screen (SCRN1) opens.
- Fail: the program exits silently and the user returns to the calling menu.

Source: STC773CL lines 21-27 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1.

**Detail:** &MINLVL is declared as 1 in STC773CL and passed to SGM580. The value is fixed
in the controller; changing it requires a source code change.

Source: STC773CL line 5 (DCL &MINLVL VALUE(1)), line 22 (PARM list).

### BR-003: Teacher Number Must Be Valid

**Rule:** The relief teacher number entered on SCRN1 must exist in the Teacher Master
before the list can be produced.

**Business Impact:**
- Fail: "Please enter valid teacher number." is shown on SCRN1 (row 21) and the list is not (re)generated.
- Pass: the teacher name is looked up and displayed above the search fields.

Source: STC773 CHAIN STCMST by ZTCNUM, indicator 99 -> ERR,1; N99 branch calls SST508 to build the display name.

### BR-004: Course Unit Filter Must Be a Valid Course Unit

**Rule:** When a course unit short name is supplied, it must match a course unit record;
otherwise the search is rejected.

**Business Impact:**
- Fail: "Please eneter a valid course unit" (verbatim, typo in source) is shown on SCRN1.
- Pass: the course unit number and description are resolved and the list is restricted to rows for that course unit.

Source: STC773 KC branch (CALL SGM551, CHAIN SGMCCUL1); validation CHAIN SGMCCUL1 indicator 98 -> ERR,2; LDSFLE filter `ZGUSNM IFNE SCCRSC`.

### BR-005: Day Filter Must Be a Valid Day Code

**Rule:** When a relieved day is supplied, it must be a valid day code from the shared day
reference table. Typing the question mark sign loads the last day code value.

**Business Impact:**
- Fail: "Please eneter a valid day code" (verbatim, typo in source) is shown on SCRN1 and the day field display is cleared.
- Pass: the day description is shown and the list is restricted to rows for that day.

Source: STC773 ZDAY='?' branch (CALL TBLF03 partition SZDAYC); validation CALL TBLF04, TBLYN<>'Y' -> ERR,3; LDSFLE filter `ZDAY IFNE SCRDAY`.

### BR-006: Relieved Date From Is Mandatory

**Rule:** The relieved Date From field cannot be blank. It defaults to the day after the
system date.

**Business Impact:**
- Fail: "Date From must be entered." is shown on SCRN1.

Source: STC773 mainline (WFRDTE = system date + 1 day via QYMD8/QDD); validation ZFRDTE=0 -> ERR,5.

### BR-007: Relieved Date To Is Mandatory and Must Not Precede Date From

**Rule:** The relieved Date To field cannot be blank, must be a valid date, and must be
greater than or equal to Date From.

**Business Impact:**
- Fail (blank): "Date To must be entered."
- Fail (format): "Date To must be in DDMMYYYY format."
- Fail (range): "Date To must be >= Date From."

Source: STC773 validation block: ZTODTE=0 -> ERR,7; CALL SGM525 -> ERR,8; WTODTE < WFRDTE -> ERR,9 (indicators 25 and 26 both set).

### BR-008: Dates Must Be Well-Formed DDMMYYYY

**Rule:** Both relieved dates are validated by the shared date-check utility for valid
DDMMYYYY calendar dates (including leap-year handling).

**Business Impact:**
- Fail: "Date From must be in DDMMYYYY format." / "Date To must be in DDMMYYYY format."

Source: STC773 CALL SGM525 for ZFRDTE and ZTODTE; SGM525 returns 'Y' when the date is invalid (SGM525.rpg: month 1-12, day 1-days-in-month, leap year on Feb 29).

### BR-009: The List Is Positioned on Teacher Number + Date From and Reads Forward Only

**Rule:** The relieved class list is produced by positioning the relief file on the
teacher number and the Date From value, then reading forward until a record's relieved
date is later than Date To. Records for that teacher relieved before Date From are not
shown.

**Business Impact:**
- The result set is exactly: teacher = entered number, relieved date within [From, To].
- Changing the teacher number or Date From re-positions the list (the list is regenerated whenever any search field changes).

Source: STC773 NEWOPT (KLIST KREL1 = ZTCNUM + WFRDTE; SETLL STCRELL9); LDSFLE (READE STCRELL9; `SCRDTE IFGT WTODTE LEAVE`).

### BR-010: Records with Class Status 'V' Are Excluded From the List

**Rule:** Relief records whose class status is 'V' are skipped while loading the list.

**Detail:** The business meaning of status 'V' is Unable to determine from source code
(the status description table is not referenced by this program).

Source: STC773 LDSFLE: `SCRSTS IFEQ 'V' GOTO NXTREC`.

### BR-011: Rows for Schools Without User Access Are Flagged, Not Hidden

**Rule:** For every relief record, the system checks whether the current user is
authorised to access the school of that class. Rows for schools the user is not
authorised for are still listed, but are visually flagged: the row is shown in
protected blue and the selection column is marked with the value 1.

**Business Impact:**
- Users can see that a relief happened at a school they cannot access, but the row is shown in protected display and the selection column carries the flag 1.
- The module does not block the user from marking such a row for detail; whether the detail program itself enforces authorisation is Unable to determine from source code (STC732 is not staged).

Source: STC773 LDSFLE: CALL SGM527 (user number, school number) -> OUTCD1; if not 'Y': IN62='1', SETON 62; DSPF SCRN2 SEL field attributes N62/62.

### BR-012: Marking a Row With I Opens the Leave Application Detail

**Rule:** Entering the letter I in the selection column of a listed row opens the
relief/leave application detail screen for that row (program STC732), passed the user
number, the appointment number, and the sequence number of the row.

**Business Impact:**
- The selection letter is cleared and the row updated when the detail returns.
- Any other letter typed in the selection column is silently cleared on the row.

Source: STC773 selection loop: SEL='I' -> CALL STC732 PARM INUSR#, MAPP#, APPSQ#; SEL not blank and not 'I' -> SEL cleared, UPDAT SCRN2.

### BR-013: The Leave Type Shown per Row Is Resolved From the Leave Application

**Rule:** Each list row shows the leave type that caused the relief. The leave type is
looked up from the leave application file using the appointment number stored on the
relief record. If no matching leave application exists, the leave type is shown blank.

Source: STC773 LDSFLE: CHAIN STCAPL by SCAPP#; N91 -> MOVEL SAPLVT WAPLVT; MAPP# = SCAPP#.

### BR-014: This Module Is Read-Only

**Rule:** The module never creates, updates, or deletes any database record. All file
access except the display file is read/lookup only.

Source: STC773 F-specs -- STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF all opened IF (read) with K (keyed); no WRITE/UPDAT/DELET against any disk file.

### BR-015: Only Forward Paging (Roll-Up) Is Available

**Rule:** The list displays 10 rows at a time (subfile size 11, page 10). The Roll-Up key
loads the next page of records. No Roll-Down key is defined on the screen, so the user
cannot page backward through the list.

**Business Impact:**
- To re-view earlier rows the user must re-enter the search (or narrow the date range).

Source: STC773FM SCRN1 (SFLSIZ(0011), SFLPAG(0010), ROLLUP(03); no ROLLDOWN); STC773 indicator 03 -> EXSR LDSFLE.

### BR-016: Called-By-Program Mode Locks the Teacher Number

**Rule:** The program accepts an entry flag. When called by another program with flag I,
the caller's teacher number is pre-loaded, the teacher number field is displayed as
protected (not editable), and the Cmd02 teacher search key is hidden. When called from
the menu controller (flag blank), the teacher number field is editable and Cmd02 is
available.

**Business Impact:**
- In menu use the user searches or types the teacher number freely.
- When embedded in another program's flow the teacher is fixed by the caller.

Source: STC773 *ENTRY PLIST (XTCNUM, XFLG); XFLG='I' -> SETON 60; DSPF SCRN1 ZTCNUM attributes (60 PR; N60 UL) and N60 CF02 / N60 'Cmd 02 = Search Teacher#'; KB+N60 DO branch calls STC501.

### BR-017: The School User Number Is Resolved From the User Preference Register

**Rule:** The controller does not pass a user number to the program; the program itself
looks up the current IBM i user profile in the User Preference register to obtain the
school user number used for the per-row access check. If the profile is not found, the
school user number is set to 0.

Source: STC773CL (CALL STC773 PARM(&TCHR# &FLAG) -- &INNBR not passed); STC773 CHAIN MENUPRF by USERID; N97 -> INUSR# = MENUSR, 97 -> INUSR# = 0.

### BR-018: Dates Are Stored as Plain Numeric YYYYMMDD and Displayed as DDMMYYYY

**Rule:** All relief dates are stored as 8-digit numeric values in year-month-day order
and converted to day-month-year display by the shared date conversion utility.

Source: STC773 CALL DAT507 (YMD -> DMY) for the relieved date (SCRDTE) and last appointment date (SCLADT) before writing each subfile row.

---

## 9. User Stories

The complete user story set, as documented in `STC773-User-Stories.md`:

### US-001: Secure Access to Teacher Relieved Class Enquiry

**As a** school administration user,
**I want to** be sure that only authorised school staff can open this module,
**so that** teacher relief data is protected from unauthorised viewing.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given a staff member opens the Teacher Relieved Class Enquiry module, when the system checks the user against the registered School Users, then only users with a School User account and access level 1 or higher are allowed in. Everyone else is turned away before any screen is shown.
- Given an authorised user passes the access check, then the search screen (SCRN1) opens with the default relieved date range pre-filled.
- Given an unauthorised user attempts to open the module, then the screen never appears and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001, BR-002

---

### US-002: Look Up a Teacher's Relieved Classes by Date Range

**As a** school administration user,
**I want to** enter a teacher number and a relieved date range and see every class that teacher was relieved from within that range,
**so that** I can review the teacher's relief history for the period I am interested in.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I open the module: the Relieved Date From is pre-filled with the day after today, and Relieved Date To is pre-filled with a date derived by the system (see Known Gaps); both dates can be edited.
- Given I type a teacher number that does not exist and press Enter: the message "Please enter valid teacher number." is shown and no list is produced.
- Given I leave Date From or Date To blank and press Enter: the corresponding "Date From/To must be entered." message is shown.
- Given I enter an invalid date (for example 31/02/2026): "Date From/To must be in DDMMYYYY format." is shown.
- Given I enter a Date To earlier than Date From: "Date To must be >= Date From." is shown.
- Given all search fields are valid: the list shows one row per class relief for that teacher with a relieved date from Date From through Date To, in file order.

**Business Rules Covered:** BR-003, BR-006, BR-007, BR-008, BR-009

---

### US-003: Refine the Search by Course Unit and Teaching Day

**As a** school administration user,
**I want to** restrict the list to a specific course unit (which I can look up by short name) and/or a specific teaching day,
**so that** I only see the relief records relevant to the course or day I am working on.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd03: a course unit search popup opens; when I select a unit, its short name, number and description are filled in and the list regenerates.
- Given I type a course unit short name that does not exist and press Enter: the message "Please eneter a valid course unit" (verbatim) is shown.
- Given I enter a valid course unit: only rows for that course unit are listed.
- Given I leave the course unit blank: all course units are listed.
- Given I enter a day code that is not in the day reference table and press Enter: the message "Please eneter a valid day code" (verbatim) is shown.
- Given I type a question mark in the day field: the system loads the last day code value into the field.
- Given I enter a valid day: only rows for that teaching day are listed.
- Given I leave the day blank: all days are listed.

**Business Rules Covered:** BR-004, BR-005

---

### US-004: Browse the List and Open the Leave Application Detail

**As a** school administration user,
**I want to** page through the list of relieved classes and open the leave application behind any listed row,
**so that** I can understand why a relief happened and how it was approved.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given the list is displayed: each row shows the school, class number, course unit, the leave type that caused the relief (blank when no matching leave application exists), the reliever (substitute) teacher number, the last appointment date, the relieved date and day, the class start and end times, and the number of students.
- Given I type the letter I in the selection column of a row and press Enter: the leave application detail screen for that row opens (program STC732).
- Given I return from the detail screen: my I mark is cleared and the list is redisplayed.
- Given I type any other letter in the selection column and press Enter: the letter is silently cleared and the list is redisplayed; no detail opens.
- Given I press Roll-Up: the next page of records (10 rows per page) is loaded.
- Given I want earlier rows: there is no Roll-Down key; I must re-enter the search or narrow the date range.
- Relief records whose class status is 'V' never appear in the list (the meaning of status 'V' is Unable to determine from source code).

**Business Rules Covered:** BR-009, BR-010, BR-012, BR-013, BR-014, BR-015

---

### US-005: Recognise Which Listed Schools I Am Not Authorised for

**As a** school administration user,
**I want to** see at a glance which listed classes belong to schools I do not have access to,
**so that** I am aware of the access boundary even though the rows are still listed.

**Priority:** P1 -- Should Have | **Confidence:** Medium

**Acceptance Criteria:**
- Given the list is displayed: for each row, the system checks my access to the school of that class using my school user number.
- Given a row's school is not accessible to me: the row's selection column is marked with the value 1 and the row is displayed in protected blue; the row remains visible in the list.
- Given a row's school is accessible to me: the selection column is an empty, underlined input field where I can type I.
- Note for business owners: the module does not physically block marking an unauthorised row with I; whether the detail program then allows the view is Unable to determine from source code (STC732 is not staged).

**Business Rules Covered:** BR-011, BR-017

---

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Relieved Class Enquiry (STC773CL / STC773)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Six database files are accessed by the STC773 module. The central entity is the
**Teacher Relieved Class** record (STCRELL9); all other files play lookup, filter, or
display roles. The module is read-only: no file is written.

| Business Entity | Physical File | Library | Role in this module |
|---|---|---|---|
| Teacher Relieved Class (STCRELL9) | STCRELL9 | SCSRC | Central -- keyed read (SETLL/READ/READE) by teacher number + relieved date; source of every list row |
| Teacher Master (STCMST) | STCMST | SCSRC | Validation of the entered teacher number; name parts for the display name |
| Course Unit (SGMCCUL1) | SGMCCUL1 | SCSRC | Lookup/validate of the course unit short name filter; unit number and description display |
| Leave Application (STCAPL) | STCAPL | SCSRC | Lookup of the leave type per relief row (chain by appointment number) |
| User Preference (MENUPRF) | MENUPRF | SCSRC | Maps IBM i user profile to school user number used in the per-row access check |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header and footer text |

The day-code filter is validated against the shared Reference Table (TBLFLD, partition
SZDAYC) through the shared table utilities TBLF03/TBLF04 (BIBASSRC/MMSRC); TBLFLD is not
opened directly by STC773.

### 9A.2 ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Physical file names appear only in the metadata block, the Entity Overview table, and
> the Entity Definitions headings.

#### Figure 4 -- Core Relationships: Relieved Class, Teacher, Course Unit, Leave Application

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_RELIEVED_CLASS {
        num ReliefTeacherNumber PK
        num RelievedDate PK
        num SchoolNumber
        num ClassNumber
        string CourseUnitShortName FK
        string TeachingDay
        string ClassStatus
        num AppointmentNumber FK
        num ApplicationSequence
        num RelieverTeacherNumber
        string ReliefClassDay
        num ClassStartTime
        num ClassEndTime
        num NumberOfStudents
        num LastAppointmentDate
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        string NameParts
    }
    COURSE_UNIT {
        string CourseUnitShortName PK
        num CourseUnitNumber
        string CourseUnitDescription
    }
    LEAVE_APPLICATION {
        num AppointmentNumber PK
        string LeaveType
    }
    TEACHER_RELIEVED_CLASS }o--|| TEACHER_MASTER : "relieved from classes of teacher"
    TEACHER_RELIEVED_CLASS }o--o| COURSE_UNIT : "class course unit"
    TEACHER_RELIEVED_CLASS }o--o| LEAVE_APPLICATION : "relief caused by leave application"
```

#### Figure 4b -- Reference Relationships: User Preference and Screen Header

> **Figure 4b -- ERD (reference relationships)**
> Rendered image (to be created separately): `diagrams/fig4b_erd.jpg`

```mermaid
erDiagram
    USER_PREFERENCE {
        string UserProfile PK
        num SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    USER_PREFERENCE }o--o| TEACHER_RELIEVED_CLASS : "access check per row via school number"
    SYSTEM_CONTROL ||--|| SCREEN_HEADER : "header and footer text"
```

> **Rendering note:** the second diagram references the logical SCREEN_HEADER element
> (the screen display itself, not a table) to keep the relationship description
> meaningful; no physical file is involved.

### 9A.3 Entity Definitions

> **Caveat:** STCRELL9 and STCAPL physical file definitions were not staged. Field
> names, types, and keys below are inferred from STC773 RPG usage and the STC773FM
> subfile field definitions (subfile output fields share names with the file fields).

#### 9A.3.1 Teacher Relieved Class (STCRELL9)

**Purpose:** One record per class relief event: a teacher was relieved from a specific
class on a specific date. Read in this module with SETLL/READ/READE keyed on teacher
number and relieved date.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Relief Teacher Number | (inferred) | Numeric 5,0 | PK1 | Search anchor; SETLL/READ/READE key part 1 |
| Relieved Date | SCRDTE | Numeric 8,0 | PK2 (inferred) | YYYYMMDD; SETLL key part 2; range filter and LEAVE condition |
| School Number | SCCSTR | Numeric 3,0 | -- | Passed to SGM527 for the per-row access check |
| Class Number | SCCLS# | Numeric 8,0 | -- | Shown on the row |
| Course Unit Short Name | SCCRSC | Character 8 | -- | Compared with the course unit filter |
| Teaching Day | SCRDAY | Character 1 | -- | Compared with the day filter |
| Class Status | SCRSTS | Character 1 | -- | Rows with 'V' are skipped (meaning Unknown) |
| Appointment Number | SCAPP# | Numeric 8,0 | -- | Chain key into Leave Application; stored on the row as MAPP# |
| Application Sequence | SCASEQ | Numeric 3,0 | -- | Passed to STC732 with the appointment number |
| Reliever Teacher Number | SCMTC# | Numeric 5,0 | -- | Substitute teacher; shown on the row |
| Relief Class Day | SCCDAY | Character 1 | -- | Shown on the row |
| Class Start Time | SCRSTI | Numeric 4,0 | -- | HHMM; shown on the row |
| Class End Time | SCRETI | Numeric 4,0 | -- | HHMM; shown on the row |
| Number of Students | SCRST# | Numeric 3,0 | -- | Shown on the row |
| Last Appointment Date | SCLADT | Numeric 8,0 | -- | YYYYMMDD; converted to DDMMYYYY for display (VCLADT) |

**Key design facts:**
- The key is inferred as (relief teacher number + relieved date) from the SETLL key list
  (ZTCNUM + WFRDTE) and the READE behaviour; the DDS was not staged.
- No writes: the file is opened read-only with a keyed access.

#### 9A.3.2 Teacher Master (STCMST)

**Purpose:** Register of teachers. Chained to validate the entered teacher number and to
read the name parts that the SST508 utility joins into the 40-character display name.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (5,0 field) | Numeric 5,0 | PK | Chained with ZTCNUM |
| First Name | STFNAM | Character 12 | -- | Consumed by SST508 |
| Last Name | STLNAM | Character 16 | -- | Consumed by SST508 |
| Other Name | STONAM | Character 16 | -- | Consumed by SST508 |

**Key design facts:**
- Only the key and the three name fields are relevant to this module.

#### 9A.3.3 Course Unit (SGMCCUL1)

**Purpose:** Course unit lookup view. Chained on the course unit short name (returned by
the SGM551 search popup or typed by the user) to resolve the unit number and description
and to validate the filter.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Short Name | (8A field) | Character 8 | PK | Chain key (ZGUSNM) |
| Course Unit Number | SGUNUM | Numeric 6,0 | -- | Resolved and stored in ZGUNUM |
| Course Unit Description | SGUDSC | Character 40 | -- | Displayed beside the short name |

#### 9A.3.4 Leave Application (STCAPL)

**Purpose:** Teacher leave applications. Chained on the appointment number carried by the
relief record to resolve the leave type shown on each list row. The DDS was not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Appointment Number | SCAPP# (file-side) | Numeric 8,0 | PK (inferred) | Chain key from the relief record |
| Leave Type | SAPLVT | Character 1 (inferred) | -- | Moved into the row's 2-character leave type field |

#### 9A.3.5 User Preference (MENUPRF)

**Purpose:** Maps the IBM i user profile to the school user number. Chained on the
current user profile at program start; the resolved number drives the per-row school
access check (SGM527).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | IBM i user profile (SDS USERID) |
| School User Number | MENUSR | Numeric 5,0 | -- | Used as INUSR# in SGM527; 0 when the profile is not found |

#### 9A.3.6 System Control (MENUCTL)

**Purpose:** Screen header/footer text (centred system name, screen title line).
Chained on key 1 at program start. Source library: BIBASSRC/CTLSRC. No writes.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1 header row 1 |
| Screen Title | CTLSCR | Character 78 | SCRN3 footer row 22 |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints visible in the staged sources, and this module
performs no writes at all.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Relieved Class | Teacher Master | STCRELL9 -> STCMST | Many-to-one, read-only | Confirmed | Each relief record belongs to one teacher (relief teacher number). STC773 chains Teacher Master on every search to validate the number and to read the name parts. |
| R-002 | Teacher Relieved Class | Course Unit | STCRELL9 -> SGMCCUL1 | Many-to-one, optional, read-only | Confirmed | Each relief record carries a course unit short name. STC773 chains the course unit view to validate the optional filter and to show the description. |
| R-003 | Teacher Relieved Class | Leave Application | STCRELL9 -> STCAPL | Many-to-one, optional, read-only | Confirmed | Each relief record carries an appointment number. STC773 chains Leave Application per row to resolve the leave type; when no application matches, the leave type is blank. |
| R-004 | User Preference | (per-row access check) | MENUPRF -> SGM527 (program) | One-to-one lookup | Confirmed | The school user number from User Preference is passed with each row's school number to the SGM527 access check. This is a program interface, not a table link. |
| R-005 | System Control | Screen Header | MENUCTL -> STC773FM | Many-to-one, read-only | Confirmed | Header/footer text for SCRN1 and SCRN3. No writes. |
| R-006 | Day Reference Table | Teaching Day filter | TBLFLD (partition SZDAYC) -> STCRELL9.SCRDAY | Validation via TBLF03/TBLF04 | Inferred | The day filter value is validated against the shared reference table partition SZDAYC; the table is accessed through TBLF03 (first value) and TBLF04 (value + description + valid flag), not opened by STC773. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC773 opens STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF, MENUCTL all read-only. The display file is the only write target. |
| Inferred key on STCRELL9 | The key (teacher number + relieved date) is inferred from the SETLL key list and READE usage; the physical file DDS was not staged. |
| Subfile fields share names with file fields | The SCRN2 subfile output fields (SCCSTR, SCCLS#, SCCRSC, SCRDAY, SCRST#, SCRSTI, SCRETI, SCMTC#, SCCDAY) carry the same names as STCRELL9 fields, so values read from the file appear on the row without explicit copying. This OPM field-sharing is the only way the un-copied fields can display; it cannot be fully verified because STCRELL9's DDS is not staged. |
| Forward-only positioning | The list is positioned on (teacher + Date From) and reads forward to Date To. There is no Roll-Down key, so backward paging is impossible. |
| Per-row access check | SGM527 (user number + school number -> flag) runs once per row during list load; unauthorised rows are flagged (IN62='1', indicator 62) but not removed. |
| Day code validation via shared table utilities | TBLF03 returns the first value of partition SZDAYC (used for the '?' entry); TBLF04 returns the description and a Y/N valid flag for an entered code. |
| User number resolved in RPG, not CLP | The controller computes &INNBR but passes 0; the RPG chains MENUPRF on the IBM i user profile to obtain the school user number. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Relief Teacher (Enter) | Must exist in Teacher Master | "Please enter valid teacher number." |
| V-002 | SCRN1 | Course Unit (Enter) | If entered, must be a valid course unit | "Please eneter a valid course unit" |
| V-003 | SCRN1 | Relieved Day (Enter) | If entered, must be a valid day code in the day reference table | "Please eneter a valid day code" |
| V-004 | SCRN1 | Relieved Date From (Enter) | Must not be blank | "Date From must be entered." |
| V-005 | SCRN1 | Relieved Date From (Enter) | Must be a valid DDMMYYYY calendar date | "Date From must be in DDMMYYYY format." |
| V-006 | SCRN1 | Relieved Date To (Enter) | Must not be blank | "Date To must be entered." |
| V-007 | SCRN1 | Relieved Date To (Enter) | Must be a valid DDMMYYYY calendar date | "Date To must be in DDMMYYYY format." |
| V-008 | SCRN1 | Relieved Date To (Enter) | Must be greater than or equal to Date From | "Date To must be >= Date From." |

All failures display the message in the ERROR field (SCRN3 row 21) and return the user to
the search screen without generating a list.

---

## 11. Business Objects

| Business Object | Description | Source of Truth in This Module |
|---|---|---|
| Class Relief Record | One event in which a teacher was relieved from a specific class on a specific date; carries the school, class, course unit, day, times, student count, reliever, and the link (appointment number) to the cause | STCRELL9 |
| Teacher | A registered music school teacher identified by a 5-digit number with a name | STCMST |
| Course Unit | A teachable course/unit of study identified by a short name, a 6-digit number, and a description | SGMCCUL1 (via SGM551) |
| Leave Application | A teacher leave application with a leave type; the cause recorded behind a class relief | STCAPL |
| School User | The authenticated user's school identity: a school user number mapped to the IBM i profile, used for school-level access checks | MENUPRF + SGM527 |
| Day Reference | Valid one-character day codes with descriptions, held in a shared reference table partition | TBLFLD partition SZDAYC (via TBLF03/TBLF04) |
| Relieved Class List Row | The business view presented to the user: a filtered Class Relief Record with display-converted dates, resolved leave type, and access flag | SCRN2 subfile |

---

## 12. Database Analysis

### 12.1 STCRELL9 (Teacher Relieved Class) -- primary file

- Access: keyed (K), read-only (SETLL/READE).
- Inferred key: relief teacher number (5,0) + relieved date (8,0) -- from the SETLL key
  list (ZTCNUM + WFRDTE). The physical file DDS was not staged.
- Fields used (names/types inferred from RPG and the SCRN2 subfile, which shares field
  names with the file): SCCLS# (8,0), SCRDTE (8,0), SCRSTI (4,0), SCCRSC (8A), SCRDAY
  (1A), SCCSTR (3,0), SCRST# (3,0), SCRETI (4,0), SCLADT (8,0), SCMTC# (5,0), SCCDAY
  (1A), SCAPP# (8,0), SCASEQ (3,0), SCRSTS (1A).
- Business role: source of every list row; range filter on SCRDTE; filter on SCCRSC and
  SCRDAY; exclusion on SCRSTS = 'V'; link to STCAPL via SCAPP#.

### 12.2 STCMST (Teacher Master)

- Access: keyed chain, read-only. Staged DDS: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.
- Fields used: teacher number (5,0, key), STFNAM (12A), STLNAM (16A), STONAM (16A) -- the
  three name fields are passed to SST508 to build the 40-character display name.

### 12.3 SGMCCUL1 (Course Unit)

- Access: keyed chain, read-only. Staged definition: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCUL1.lf`.
- Fields used: course unit short name (8A, key), SGUNUM (6,0), SGUDSC (40A).

### 12.4 STCAPL (Leave Application)

- Access: keyed chain, read-only. DDS not staged.
- Fields used: appointment number (8,0, inferred key from SCAPP# chain), SAPLVT (leave
  type, moved into the 2-character row field WAPLVT).

### 12.5 MENUPRF (User Preference)

- Access: keyed chain, read-only. Staged DDS: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUPRF.pf`.
- Fields used: user profile (10A, key), MENUSR (school user number 5,0).

### 12.6 MENUCTL (System Control)

- Access: keyed read (key 1), file closed after the header is read. Library:
  BIBASSRC/CTLSRC.
- Fields used: CTLCTR (40A, centred system name, row 1), CTLSCR (78A, screen title,
  SCRN3 row 22).

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_RELIEVED_CLASS {
        num ReliefTeacherNumber PK
        num RelievedDate PK
        num SchoolNumber
        num ClassNumber
        string CourseUnitShortName FK
        string TeachingDay
        string ClassStatus
        num AppointmentNumber FK
        num ApplicationSequence
        num RelieverTeacherNumber
        string ReliefClassDay
        num ClassStartTime
        num ClassEndTime
        num NumberOfStudents
        num LastAppointmentDate
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        string NameParts
    }
    COURSE_UNIT {
        string CourseUnitShortName PK
        num CourseUnitNumber
        string CourseUnitDescription
    }
    LEAVE_APPLICATION {
        num AppointmentNumber PK
        string LeaveType
    }
    USER_PREFERENCE {
        string UserProfile PK
        num SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_RELIEVED_CLASS }o--|| TEACHER_MASTER : "relieved from classes of teacher"
    TEACHER_RELIEVED_CLASS }o--o| COURSE_UNIT : "class course unit"
    TEACHER_RELIEVED_CLASS }o--o| LEAVE_APPLICATION : "relief caused by leave application"
    USER_PREFERENCE }o--o| TEACHER_RELIEVED_CLASS : "access check per row via school number"
    SYSTEM_CONTROL ||--|| SCREEN_HEADER : "header and footer text"
```

> **Rendering note:** SCREEN_HEADER is the screen display itself (a logical element, not
> a physical file). Entity names are UPPER_SNAKE business terms per the Business View v2
> mandate; physical file names appear in the tables above.

---

## 13. Data Flow

```
User (green screen)
  |  teacher#, course unit short name, day, date From/To, keys, row selection
  v
SCRN1 / SCRN3 (STC773FM)
  |
  v
STC773 main loop
  |-- reads: MENUCTL (header), MENUPRF (school user number)
  |-- validates: STCMST (teacher), SGMCCUL1 (course unit),
  |              TBLF03/TBLF04 (day), SGM525 (dates)
  |-- positions + reads: STCRELL9 (relief records, teacher + From..To)
  |      |-- per row: SGM527 (access flag), STCAPL (leave type),
  |      |            DAT507 (date display conversion)
  |      v
  |   SCRN2 subfile rows (10 per page) --> display
  |-- on I selection: passes (school user number, appointment number,
  |                   application sequence) to STC732
  v
display only -- no database write anywhere in the module
```

Data lifetimes: search field values persist for the session (KEEP on the subfile); the
subfile is cleared and reloaded on every new search (SFLCLR via indicator 50); row-level
appointment number and sequence are held in hidden subfile fields (MAPP#, APPSQ#) solely
so the detail call has its parameters.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (Search + List Control, SFLCTL, overlay of SCRN2)

| Row/Col | Item | Type | Business Meaning |
|---|---|---|---|
| 1,3 | 'STC773' | Display | Module identifier shown in white |
| 1,20 | CTLCTR (MENUCTL) | Display RI | Centred system name |
| 1,65 / 1,71 | 'Date:' + SCDATE | Display HI yellow, DDMMYYYY | System date (with century, via DATE10) |
| 2,20 | 'Teacher Relieved Class Enquiry' | Display RI | Screen title |
| 2,65 / 2,71 | 'Time:' + TIME | Display HI yellow | Current time |
| 4,3 | 'Relief Teacher....:' | Prompt | Label |
| 4,23 | ZTCNUM (5,0) | Input (protected in called-by-program mode) | Teacher number; underlined/teal in menu mode, protected green in called-by-program mode; red protected when indicators 21 |
| 4,32 | ZTCNAM (40A) | Display pink | Resolved teacher name |
| 5,3 | 'Course Unit.......:' | Prompt | Label |
| 5,23 | ZGUSNM (8A) | Input | Course unit short name filter; red protected when indicator 22 |
| 5,32 | ZGUDSC (40A) | Display blue | Resolved course unit description |
| 6,3 | 'Relieved Day......:' | Prompt | Label |
| 6,23 | ZDAY (1A) | Input | Day code filter; red protected when indicator 23; '?' loads last value |
| 6,25 | '?' | Display blue | Hint that '?' loads the last day code |
| 6,32 | ZDAYD (30A) | Display white | Resolved day description |
| 7,3 | 'Relieved Date From:' | Prompt | Label |
| 7,23 | ZFRDTE (8,0) | Input, DDMMYYYY edit words | Relieved date From; red protected when indicator 25 |
| 7,34 | 'To' | Prompt | Label |
| 7,38 | ZTODTE (8,0) | Input, DDMMYYYY edit words | Relieved date To; red protected when indicator 26 |
| 9,2 / 10,2 | Column headers | Display underlined | Two header lines describing: Sel, School #, Class #, Course Unit, Leave Type, Teacher# (reliever), Applied Date, Relief Day, Relieved Date, Day, Str/End Time, #OfStd |
| 11-20 | Subfile (SCRN2) | 10 rows | List rows (see 14.2) |

Key definitions: CF01 (Return); CHANGE(02); CF02 (hidden when indicator 60 ON); CF03;
ROLLUP(03) enabled while indicator 55 ON; SFLRCDNBR = SFSTRT.

### 14.2 SCRN2 (Subfile Row)

| Col | Field | Type | Business Meaning | Display Colour |
|---|---|---|---|---|
| 2 | SEL (1A) | Input, with check | Selection: 'I' opens detail | Underlined teal when authorised (N62); shows '1' protected blue when unauthorised (62) |
| 4 | SCCSTR (3,0) | Output, zero-decimal | School number | Red |
| 8 | SCCLS# (8,0) | Output, zero-decimal | Class number | Default |
| 17 | SCCRSC (8A) | Output | Course unit short name | Pink |
| 27 | WAPLVT (2A) | Output | Leave type (blank when no matching application) | Blue |
| 30 | SCMTC# (5,0) | Output, zero-decimal | Reliever (substitute) teacher number | Yellow |
| 36 | VCLADT (8,0) | Output, DDMMYYYY edit words | Last appointment date | Green |
| 47 | SCCDAY (1A) | Output | Relief class day | Blue |
| 49 | VCRDTE (8,0) | Output, DDMMYYYY edit words | Relieved date | Red |
| 60 | SCRDAY (1A) | Output | Teaching day | Pink |
| 63 | SCRSTI (4,0) | Output, HH:MM edit words | Class start time | Blue |
| 69 | SCRETI (4,0) | Output, HH:MM edit words | Class end time | Green |
| 77 | SCRST# (3,0) | Output, zero-decimal | Number of students | White |
| -- | SCCCS# (6,0), SCLSDT (8,0), MAPP# (8,0), APPSQ# (3,0), IN62 (1A) | Hidden | Hidden carry fields: class code, list date, appointment number, application sequence, access flag (drives the SEL display attributes) | -- |

Subfile: SFLSIZ 11 (10 visible rows), KEEP, BLINK, PRINT keyword present (the subfile
can be printed through the display file's print facility).

### 14.3 SCRN3 (Footer Overlay)

| Row/Col | Item | Type | Business Meaning |
|---|---|---|---|
| 21,12 | ERROR (60A) | Display red | Error message line |
| 22,2 | CTLSCR (MENUCTL) | Display white | Screen title line from System Control |
| 23,2 | 'Cmd 01 = Return' | Display white | Key legend |
| 23,28 | 'Cmd 03 = Course Unit' | Display white | Key legend |
| 23,51 | '''I'' - Views Detail' | Display blue | Selection hint |
| 24,2 | 'Cmd 02 = Search Teacher#' | Display white, shown only when indicator 60 is OFF | Key legend (menu mode only) |

---

## 15. Reports

There is no dedicated printer file or report program in this module. The SCRN2 subfile
carries the PRINT keyword in the display file, so the current subfile page can be sent to
the display file's print facility; no formatted business report is produced by this
module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC773CL | School User authentication gate (PARM 'SCH', user, MINLVL=1, program name 'STC773') | Available (BIBASSRC/SCSRC) |
| STC773 | STC773CL | Main program (PARM teacher number, flag) | Available (this module) |
| STC501 | STC773 (Cmd02, menu mode) | Common teacher search popup; returns teacher number | Available (BIBASSRC/SCSRC) |
| SGM551 | STC773 (Cmd03) | Course unit search popup; returns unit number and short name | Available (BIBASSRC/SCSRC) |
| SST508 | STC773 | Teacher name join: first/last/other name to 40-character display name | Available (BIBASSRC/SCSRC) |
| SGM527 | STC773 (per list row) | School access authority check (user number + school number -> status flag) | Available (BIBASSRC/SCSRC) |
| SGM525 | STC773 (date validation) | Calendar date validation, DDMMYYYY; returns 'Y' when invalid | Available (BIBASSRC/SCSRC) |
| STC732 | STC773 (row marked I) | Leave application / relief detail view; PARM (user number, appointment number, application sequence) | Not found (not in staged source) |
| DATE10 | STC773 | Retrieve current system date with century | Available (BIBASSRC/CTLSRC) |
| DAT507 | STC773 | Date format conversion (YMD <-> DMY) | Available (BIBASSRC/CTLSRC) |
| DAT512 | STC773 | 8-digit date to 6-digit (YYMMDD) with century handling, and back | Available (BIBASSRC/CTLSRC) |
| DATE06 | STC773 | Date difference calculator (end date + month/day difference -> beginning date) | Available (BIBASSRC/CTLSRC) |
| TBLF03 | STC773 | Reference table first-value lookup (partition SZDAYC; day '?' handling) | Available (BIBASSRC/MMSRC) |
| TBLF04 | STC773 | Reference table value lookup with description and Y/N validity flag | Available (BIBASSRC/MMSRC) |
| DATCHG | DATE06 (internal to the CTLSRC utility) | Date format change inside DATE06 | Not found (not in staged source; internal dependency of DATE06) |

### 16.2 Display Files

| Display File | Record Formats | Role |
|---|---|---|
| STC773FM | SCRN1 (SFLCTL), SCRN2 (SFL, PRINT), SCRN3 (overlay) | The only workstation file; keyed subfile (KSFILE SCRN2), subfile size 11, page 10 |

---

## 17. Error Handling

- **Message storage:** compile-time ERR array (10 x 60 characters). Nine messages are
  defined (ERR,1..ERR,9); ERR,4 is defined but never raised.
- **Display:** a failed validation copies the applicable message into the ERROR field
  (SCRN3 row 21, red) and GOTOs back to the search screen (tag START). The failing field
  is additionally highlighted red/protected by the matching display indicator (21 =
  teacher, 22 = course unit, 23 = day, 25 = date From, 26 = date To; ERR,9 sets both 25
  and 26).
- **Program error handling:** no error file, no message file, no DCLPRC; the ERR,1..ERR,9
  mechanism described above is the only error handling. The F-spec ERR keyword (ERR 1 30
  60) on the display file is present in the source; runtime file-error routing is
  Unable to determine from source code (no corresponding I-spec error handling is coded).
- **Silent failure modes:** unauthorised access ends silently (CLP); an invalid
  selection letter is cleared silently; an unauthorised school row is flagged but still
  listed and still selectable.
- **Data integrity:** read-only module -- no recovery, commit, or rollback concerns.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 from STC773CL with MINLVL=1 and PRGNM='STC773'; silent exit on a non-'OK' cancel code |
| Access level | Hardcoded as 1 in STC773CL (&MINLVL); requires a source change to modify |
| User identity | IBM i profile (RTVUSRPRF RTNUSRPRF); school user number resolved by chaining MENUPRF on the profile inside STC773 (0 when not found) |
| Row-level access | Per-row SGM527 check (school user number + school number) during list load; unauthorised rows are flagged (selection column '1', protected blue) but still listed and still selectable |
| Detail-level access | STC732 is not staged; whether it re-checks access is Unable to determine from source code |
| Data written | None -- read-only module |
| Auditing | None in this module |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC773CL - CL controller]
    CALLER[Calling program, flag I] --> PGM[STC773 - RPG main]
    CLP --> AUTH[SGM580 - School User auth]
    CLP --> PGM
    PGM --> T501[STC501 - teacher search]
    PGM --> S551[SGM551 - course unit search]
    PGM --> S508[SST508 - teacher name join]
    PGM --> S525[SGM525 - date validation]
    PGM --> S527[SGM527 - school access check]
    PGM --> S732[STC732 - leave application detail, Not found]
    PGM --> D10[DATE10 - current date]
    PGM --> D507[DAT507 - date conversion]
    PGM --> D512[DAT512 - century handling]
    PGM --> D06[DATE06 - date difference]
    PGM --> T03[TBLF03 - table first value]
    PGM --> T04[TBLF04 - table lookup]
    D06 --> DC[DATCHG - format change, Not found]
```

| Level | Program | Called By | Called Into |
|---|---|---|---|
| 0 | Menu / calling program | -- | STC773CL (menu) or STC773 directly (flag 'I') |
| 1 | STC773CL | Menu | SGM580, STC773 |
| 2 | STC773 | STC773CL (or calling program) | STC501, SGM551, SST508, SGM525, SGM527, STC732, DATE10, DAT507, DAT512, DATE06, TBLF03, TBLF04 |
| 3 | STC732, SGM580, STC501, SGM551, SST508, SGM525, SGM527, DATE10, DAT507, DAT512, DATE06, TBLF03, TBLF04 | STC773 / STC773CL | STC732: Not found; DATE06: DATCHG (Not found); others: not traced in this batch |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC773CL - CL controller] --> PGM[STC773 - RPG main program]
    CLP --> AUTH[SGM580 - School User auth]
    PGM --> DSPF[STC773FM - display file SCRN1/SCRN2/SCRN3]
    PGM --> F1[STCRELL9 - relieved class file]
    PGM --> F2[STCMST - teacher master]
    PGM --> F3[SGMCCUL1 - course unit]
    PGM --> F4[STCAPL - leave application]
    PGM --> F5[MENUPRF - user preference]
    PGM --> F6[MENUCTL - system control]
    PGM --> P1[STC501 - teacher search]
    PGM --> P2[SGM551 - course unit search]
    PGM --> P3[SST508 - name join]
    PGM --> P4[SGM525 - date check]
    PGM --> P5[SGM527 - access check]
    PGM --> P6[STC732 - detail, Not found]
    PGM --> U1[DATE10 / DAT507 / DAT512 / DATE06 - CTLSRC date utilities]
    PGM --> U2[TBLF03 / TBLF04 - MMSRC reference table utilities]
```

---

## 21. Logical Architecture

| Layer | Components | Responsibility |
|---|---|---|
| Presentation | STC773FM (SCRN1/SCRN2/SCRN3) | Green-screen enquiry: search fields, 10-row subfile, footer/legend |
| Control | STC773CL | Authentication gate (SGM580, level 1) and program launch |
| Application | STC773 (main loop, NEWOPT, LDSFLE) | Validation, list positioning/paging, filtering, per-row access check, detail dispatch |
| Shared services | SGM525, SGM527, SST508, STC501, SGM551 (SCSRC); DATE10, DAT507, DAT512, DATE06 (CTLSRC); TBLF03, TBLF04 (MMSRC) | Date handling, access checks, name joining, search popups, reference data |
| Data | STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF (SCSRC); MENUCTL (CTLSRC) | Read-only business data |
| Detail extension | STC732 (Not found) | Leave application detail; behaviour undocumented |

---

## 22. Diagram Index

| Figure | Name | Section in This Document | Also Referenced In |
|---|---|---|---|
| Figure 1 | Process Flow | Section 5.2 | STC773-Business-Rules-Wiki.md section 5 |
| Figure 2 | Component Dependency | Section 20 | -- |
| Figure 3 | Call Hierarchy | Section 19 | -- |
| Figure 4 | ERD | Section 12.7 | STC773-ERD.md section 2 |

All figures are provided as mermaid source in this document; rendered images will be
created separately in `diagrams\` and are not part of this md-only batch.

---

## 23. Technical Observations

### 23.1 Code Complexity

- The program is a conventional OPM subfile enquiry: one entry block, one main loop, two
  subroutines (NEWOPT, LDSFLE). Cyclomatic complexity is moderate and driven by the
  sequential validation chain (D-006..D-012) and the per-row filter/access logic in
  LDSFLE.
- The initialisation block is the least readable part: the default Date To derivation
  spans roughly 50 lines of interleaved overlay-structure date arithmetic and four
  utility calls (see 23.4).

### 23.2 Notable Patterns

- **Dead computation in initialisation:** the next-month YYMM value (WYM6, computed with
  month-rollover handling) and the YYMM split (WSYSM = SYSDAT DIV 100) are computed but
  never used by any later instruction.
- **Subfile field sharing:** SCRN2 output fields share names with STCRELL9 fields
  (SCCLS#, SCCSTR, SCCRSC, ...), so file-read values appear on the row without explicit
  moves -- standard OPM display-file field sharing.
- **Flag-via-hidden-field pattern:** the per-row access result is stored in hidden field
  IN62 ('1' when unauthorised) which both drives the SEL display attributes (indicator
  62) and is re-read during selection processing.
- **Silent security exit:** the CLP ends without a message when SGM580 fails, matching
  the family pattern for school enquiry modules.
- **Unused message:** ERR,4 (class status) is defined but never raised -- the screen has
  no class status filter, suggesting a removed or never-implemented feature.

### 23.3 Missing Documentation

- STC773 (Not found in staged source): the detail program behind the I selection; its
  screens, rules, and any internal access check are unknown.
- STCRELL9 and STCAPL DDS: not staged; keys, field list, and the meaning of class status
  'V' are inferred from usage.
- Menu option number that launches STC773CL: Unable to determine from source code.
- SGM527 internal logic (how school access is decided): program staged but its table
  dependencies were not part of this module's scope.

### 23.4 Commented-out / Removed Code

- **DATE06 (CTLSRC) month-difference loop is commented out.** In DATE06.rpg the block
  that subtracts the month difference (the `11 13 DO DIFMON` loop with month/year
  carry-over) is entirely commented out. The active code for the month branch only
  performs a February leap-year day adjustment, and its `DO` has no terminating LEAVE.
  The day-difference branch (`11 14 DO DIFDAY`) is fully active.
  **Consequence for STC773:** the default Date To is built from "tomorrow" passed to
  DATE06 with a 3-month and 6-day difference; since only the 6-day difference is
  effective, the default Date To resolves to about 5 days BEFORE the system date. The
  default From (tomorrow) is therefore later than the default To, and the first Enter
  attempt always fails with "Date To must be >= Date From." until the user corrects the
  dates. The originally intended default rule (apparently a forward-looking range) is
  Unable to determine from source code.
- **STC773 initialisation dead code:** the next-month computation (WYM6/QYM6, lines 88-96)
  and the WSYSM split (line 75) are never consumed; they appear to be remnants of the
  intended Date To derivation.
- **STC773FM history lines:** the DDS header carries change-stamp comments
  (2014/10/15 TAYLH; 91/05/17 VINCENT; QPGMR) but no in-screen commented-out fields in
  SCRN1/SCRN2/SCRN3 were observed (unlike some sibling modules).
- **STC773 header:** change log notes "141014 TAYLH Chg login in load list" (the MENUPRF
  login resolution change) -- consistent with BR-017.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Access | Availability |
|---|---|---|---|
| STC773FM | SCSRC | Workstation (read/write display) | Available (staged with this module) |
| STCRELL9 | SCSRC | Read (keyed SETLL/READE) | Not found (DDS not staged; used via staged RPG) |
| STCMST | SCSRC | Read (keyed chain) | Available (staged DDS: SST930 folder) |
| SGMCCUL1 | SCSRC | Read (keyed chain) | Available (staged definition: _SUBPROGRAMS) |
| STCAPL | SCSRC | Read (keyed chain) | Not found (DDS not staged; used via staged RPG) |
| MENUPRF | SCSRC | Read (keyed chain) | Available (staged DDS: SGM534 folder) |
| MENUCTL | CTLSRC | Read (key 1, close) | Available (CTLSRC per dependency rule) |
| TBLFLD (partition SZDAYC) | MMSRC | Accessed via TBLF03/TBLF04 only | Available (MMSRC per dependency rule) |

### A.2 Programs

| Program | Library / Mark | Role |
|---|---|---|
| SGM580 | Available (BIBASSRC/SCSRC) | Auth gate |
| STC773 | Available (this module) | Main program |
| STC501 | Available (BIBASSRC/SCSRC) | Teacher search popup |
| SGM551 | Available (BIBASSRC/SCSRC) | Course unit search popup |
| SST508 | Available (BIBASSRC/SCSRC) | Name join |
| SGM527 | Available (BIBASSRC/SCSRC) | School access check |
| SGM525 | Available (BIBASSRC/SCSRC) | Date validation |
| DATE10 | Available (BIBASSRC/CTLSRC) | Current date |
| DAT507 | Available (BIBASSRC/CTLSRC) | Date conversion |
| DAT512 | Available (BIBASSRC/CTLSRC) | Century handling |
| DATE06 | Available (BIBASSRC/CTLSRC) | Date difference |
| TBLF03 | Available (BIBASSRC/MMSRC) | Table first value |
| TBLF04 | Available (BIBASSRC/MMSRC) | Table lookup |
| STC732 | Not found | Detail view |
| DATCHG | Not found (internal to DATE06) | Date format change |

### A.3 Display Files

| File | Availability |
|---|---|
| STC773FM | Available (staged with this module) |

### A.4 Printer Files

None. (The SCRN2 subfile carries the PRINT keyword for ad-hoc printing only.)

### A.5 Summary

- 7 database/logical files referenced (1 available DDS-staged: STC773FM; 4 files with
  staged supporting definitions; 2 files -- STCRELL9, STCAPL -- not staged).
- 13 programs called or wrapped (11 available; 2 Not found: STC732, DATCHG).
- 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC773CL.CLP | 28 | 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773CL.CLP |
| STC773.RPG | 457 | 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773.RPG |
| STC773FM.DSPF | 146 | 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773FM.DSPF |

Full text of all three files is in the staged source folder listed above. Per the md-only
batch instructions, no source reprints are embedded in this document.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View prompt (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) as applied by S301_S350_DOC_BUILD_INSTRUCTIONS.md section 3.4 (22-section backbone + section 9 User Stories; mermaid-only diagrams; md-only output) |

---

## Appendix D: Program Call Matrix

### D.1 STC773CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School User auth ('SCH', min level 1, PRGNM='STC773') | Available (BIBASSRC/SCSRC) |
| STC773 | Launch main program (teacher number 0, flag blank) | This module |

### D.2 STC773.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | System date with century (initialisation) | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion (multiple points) | Available (BIBASSRC/CTLSRC) |
| DAT512 | 8-digit/6-digit date conversion with century | Available (BIBASSRC/CTLSRC) |
| DATE06 | Date difference for default Date To (DIFMM=3, DIFDD=6) | Available (BIBASSRC/CTLSRC) |
| STC501 | Teacher search (Cmd02, menu mode) | Available (BIBASSRC/SCSRC) |
| SGM551 | Course unit search (Cmd03) | Available (BIBASSRC/SCSRC) |
| SST508 | Teacher display name build | Available (BIBASSRC/SCSRC) |
| TBLF03 | Day reference first value ('?' entry) | Available (BIBASSRC/MMSRC) |
| TBLF04 | Day reference validation + description | Available (BIBASSRC/MMSRC) |
| SGM525 | Calendar date validation (From, To) | Available (BIBASSRC/SCSRC) |
| SGM527 | Per-row school access check | Available (BIBASSRC/SCSRC) |
| STC732 | Leave application detail (row marked I) | Not found |

---

*End of STC773 Complete Functional Specification -- Business View v2.0*
*Source basis: local staged source in 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\ (STC773CL.CLP, STC773.RPG, STC773FM.DSPF) plus staged supporting sources (DATE06, SGM525, STC501, SST508 placeholder, STCMST.pf, SGMCCUL1.lf, MENUPRF.pf)*
*STC732 and DATCHG are Not found in staged source; STCRELL9 and STCAPL DDS not staged -- inferred structures flagged where used*
*Document standard: Business View v2 | December 2026*

# STC653 -- Teacher Letter Of Appointment Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| File | Figure | Content |
|---|---|---|
| diagrams/fig1_process_flow.jpg | Figure 1 | Main process flow including validation chain |
| diagrams/fig2_component_graph.jpg | Figure 2 | Component dependencies (programs, files, utilities) |
| diagrams/fig3_call_hierarchy.jpg | Figure 3 | Call hierarchy from menu to leaf programs |
| diagrams/fig4_erd.jpg | Figure 4 | Entity relationship diagram (business terms) |

All figures are provided as Mermaid source in this document; the rendered images are to
be created separately.

---

## Table of Contents

1. Executive Summary (1.1 Source Files, 1.2 Scope)
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow (5.1 Narrative, 5.2 Diagram)
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis (12.6 ERD)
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
23. Technical Observations (23.1 Complexity, 23.2 Patterns, 23.3 Missing Docs, 23.4 Commented-out/Removed Code)
Appendix A: Dependency Inventory (A.1-A.5)
Appendix B: Source Code Listing (B.1 index table)
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Teacher Letter Of Appointment Maintenance module (STC653) maintains the
letter-of-appointment records of teachers. Each record registers a teacher's
appointment: from an effective date (teacher number + effective date form the 2-part
record key), optionally to an end date, with an optional signed date and the weekly
teaching hours split into peak and non-peak hours. Records carry full creation and
update audit details.

The module is a two green-screen module: a quick-entry/browse screen (SCRN1) and a
full maintenance screen (SCRN2). STC653 performs its own writes: it inserts and
updates the Letter Of Appointment file (STCLAP) directly, and it is the only module
in this batch that also deletes records (Cmd24 on the maintenance screen).

Key business controls enforced by this module:

- one active (open-ended) LA record per teacher;
- LA periods of one teacher may not overlap;
- the teacher and the effective date of an existing record cannot be changed;
- the end date must be on or after the effective date; the signed date must be
  strictly before the end date;
- peak hours, non-peak hours, and their total are each capped at 60, and at least
  one of the two hours fields must be entered;
- a record-in-use check (DEV500) protects the Accept path against concurrent edits.

**Security note:** unlike every other module in this batch, this module has NO School
User authentication gate. The controller calls the main program directly with a zero
teacher number and zero effective date. The audit user number comes from the Menu
User Preference record for the current OS user ID; if that record is missing, writes
are stamped with user number 0.

The module targets the OPM (Open Production Library) compilation environment on IBM i
(AS/400) and uses classic fixed-format RPG III with command-key driven processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC653CL.CLP | CL controller (launch only, no auth) | 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653CL.CLP |
| STC653.RPG | Main RPG program (635 lines) | 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653.RPG |
| STC653FM.DSPF | Display file (SCRN1, SCRN2) | 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653FM.DSPF |
| STC654.RPG / STC654FM.DSPF / STC654CL.CLP | LA search program (Cmd03 target, reference) | 01_SOURCE_FILE\STC654_Teacher_Letter_Of_Appointment_Enquiry\ |
| STCMST.pf | Teacher Master layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| SCHUSR.pf | School User layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUPRF.pf | Menu User Preference layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT508.rpg | Current-date-with-century utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT506.rpg | Year-range date check (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| SGM525.rpg | Calendar date validation program (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |

### 1.2 Scope

**In scope:** everything done by STC653CL and STC653 with the staged sources,
including both screen loops, the validation chains, the record-in-use retry loop, the
direct writes and deletes to STCLAP, the foreground print call, and the browse
behaviour.

**Out of scope (source not staged, marked Not found in Appendix A):** the listing
controller STC655CL (Cmd05 print target), and the physical file definition of STCLAP
itself.

---

## 2. Program Overview

### 2.1 STC653CL -- CL Controller

The controller performs no security check. It:

1. Declares two variables: a teacher number (&TCHR#, 5,0) and an effective date
   (&EFFDT, 8,0). Both take their default values, which are zero.
2. Calls the main program STC653 passing those two values.
3. Ends.

There is no RTVUSRPRF, no SGM580 call, no minimum access level, and no conditional
path: the main program always runs. Called programs: STC653 only.

### 2.2 STC653 -- Teacher Letter Of Appointment Maintenance RPG

A fixed-format OPM RPG program (635 lines staged). Main characteristics:

- Opens the work-station display file STC653FM and the database files MENUCTL
  (system header), STCLAP (teacher letter of appointment, UPDATE allowed, the A
  option -- the only writable file), STCMST (teacher master), SCHUSR (school user),
  and MENUPRF (menu user preference). The four IF files are opened for input only.
- Accepts two parameters: the teacher number (WTCNUM, 5,0) and the LA effective date
  (ZLTAED, 8,0, year-month-day; note the parameter name differs by one letter from
  the storage field ZTLAED). The controller always passes zero for both, so the
  screen always starts blank when launched from the menu.
- Initialises the audit user number (MENUPRF chain by the OS user ID; zero when not
  found), the screen header (MENUCTL), and the system date (DAT508 + DAT507 into
  WSYSD, year-month-day).
- Runs two EXFMT loops: SCRN1 (entry/browse) under tag SCR01, and SCRN2
  (maintenance) under tag SCR02, plus the RETRY lock-check tag.
- Contains 3 subroutines: LDHDR (load a record into the maintenance screen), INTDTL
  (clear the maintenance screen), RTRTCH (teacher name and joined/quit dates).
- Contains a compile-time error message table with 17 elements; all 17 messages are
  assigned (see Section 17).
- Writes STCLAP directly: UPDATR (update), WRITER (new record), DELET (Cmd24). No
  COMMIT statements appear in the staged source.

### 2.3 STC653FM -- Display File

Two record formats on a 24 x 80 form. The specification carries CHGINPDFT (which
maps command function CFnn to the K indicator at letter position nn, e.g. CF01=KA,
CF03=KC, CF07=KG, CF09=KI, CF24=KY), MSGLOC(24), PRINT, ROLLUP(88), ROLLDOWN(89).
Every command-key handler in the program matches a declared CF function under this
mapping (Section 23.2).

**SCRN1 (entry and browse):**

- Command keys declared: CF03, CF04, CF07, CF01, CF05, CF09; KEEP.
- Header: 'STC653-1' (1,3), centred system name from System Control (1,18), title
  " Maintain Teacher Letter Of Appointment " (2,18), screen name (21,2), current
  date SCDATE (1,71, DD/MM/YYYY display) and time (2,71).
- Input fields: Teacher Number WTCNUM (6,30, 5-digit zero-edited numeric), Effective
  Date WTLAED (8,30, 8-digit numeric displayed day/month/year).
- Output fields: Teacher Name WTCNAM (6,36, 40 chars, blue), error message ERROR
  (19,11, 60 chars, red).
- On-screen labels: 'Cmd 01 = Return' (22,2), 'Cmd 03 = Srch Letter Appointment'
  (23,2), 'Cmd 04 = Srch Tchr' (22,39), 'Cmd 05 = Print' (23,39), 'Cmd 07 = Accept'
  (22,65, pink), 'Cmd 09 = Add' (23,65), 'Roll keys To Page' (24,62, green).
- Field-highlight indicators: 21 on Teacher Number, 22 on Effective Date (both
  reverse-video plus protection).

**SCRN2 (maintenance):**

- Command keys declared: CF04 under indicator 51 (Add mode only); CF07; CF01; CF24
  under N51 (update mode only); KEEP.
- Header: 'STC653-2' (1,4), same system name and title as SCRN1, screen name (21,2),
  date (1,71) and time (2,71).
- Input fields: Teacher Number WTCNUM (4,27), LA Signed Date WTLAPD (8,27), Effective
  Date WTLAED (9,27), End Date WTLAND (10,27), Peak Hours WTLPKH (12,27, 2-decimal),
  Non-Peak Hours WTLNPH (13,27, 2-decimal).
- Output fields: Teacher Name WTCNAM (4,33, yellow), Teacher Joined Date WTJDAT
  (5,27, green), Teacher Quit Date WTQDAT (6,27, green), audit lines (all under N51,
  i.e. hidden in Add mode): Created By WTLCID (15,27, green) / Created Name WTLCIT
  (15,39, green) / Created Date WTLCDT (16,27) / Created Time WTLCTI (16,39),
  Updated By WTLUID (17,27) / Updated Name WTLUIT (17,39, green) / Updated Date
  WTLUDT (18,27) / Updated Time WTLUTI (18,39), error message ERROR (20,11, red).
- On-screen labels: 'Cmd 01 = Return' (22,2), 'Cmd 04 = Srch Tchr' (22,39, Add mode
  only), 'Cmd 07 = Accept' (23,39, pink), 'Cmd 24 = Delete' (22,65, red, update mode
  only).
- Field-highlight indicators: 21 Teacher Number, 22 Effective Date, 23 End Date, 24
  LA Signed Date, 25 Peak Hours, 26 Non-Peak Hours (reverse-video plus protection).
- Mode indicators: 51 = Add mode (teacher and effective date editable, audit block
  hidden, search key shown, delete key hidden); N51 = update mode (teacher and
  effective date protected, audit block shown, delete key shown, search key hidden).

---

## 3. Functional Specification

### 3.1 STC653CL -- Program Launch (No Authentication)

The controller declares a zero teacher number and a zero effective date and calls
STC653 with them. There is no access check of any kind (see Section 18).

### 3.2 STC653 -- Mainline Initialisation (before the loops)

Before the first screen appears, the program:

1. Accepts the two parameters (teacher number WTCNUM, effective date ZLTAED) and
   builds the key list KEYS1 (Teacher Number + LA Effective Date, year-month-day).
2. Chains the Menu User Preference record for the current OS user ID (QUSER). If
   found, the internal user number (MENUSR) is loaded into INUSR#; if not found,
   INUSR# is zeroed. This is the value stamped on every write.
3. Chains the system control record for the screen header text.
4. Calls DAT508 to obtain the current date with century (DDMMYYYY in SCDATE) and
   reads the current time (TTIME).
5. Calls DAT507 to convert SCDATE from day-month-year to year-month-day into WSYSD
   (today, used for the audit date stamps).
6. If the effective date parameter is not zero, it is converted to day/month/year
   into WTLAED (so a record could be pre-loaded by a caller); the controller always
   passes zero, so the screen starts blank.
7. Tag START clears the Add-mode indicator (51) and runs INTDTL (all maintenance
   fields cleared).

### 3.3 STC653 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Exit | Ends the program normally. |
| Cmd03 (Srch Letter Appointment, CF03) | LA search | Opens STC654 passing the current teacher, effective date, and the flag 'M' (maintenance mode). On cancel (no teacher returned): the search re-opens. On pick: the picked teacher and effective date are converted and processing goes to the RETRY lock check, then to the maintenance screen in update mode. |
| Cmd04 (Srch Tchr, CF04) | Teacher search | Opens STC501. On cancel: the search re-opens. On pick: the Teacher Number (with name, joined date, quit date) is filled and the entry screen re-displays. |
| Cmd09 (Add, CF09) | New record | Sets the Add-mode indicator (51), clears the fields (INTDTL), and opens the maintenance screen in Add mode (blank). |
| Cmd05 (Print, CF05) | Listing | Calls the listing controller STC655CL in the foreground (the user waits), then returns to the entry screen. |
| Cmd07 (Accept, CF07) | Validate and continue | Runs the entry validation chain (Section 3.4); on success moves to the RETRY lock check and then to the maintenance screen (SCRN2) in update mode. |
| Roll-Up / Roll-Down | Browse | Pages through LA records with wrap-around (Section 3.9). |
| Enter (no key) | Validate only | Runs the same validation chain as Cmd07 but returns to the entry screen without moving to maintenance. |

Before every screen pass, the program blanks indicators 21-28 and clears the error
message line.

### 3.4 STC653 -- SCRN1 Entry Validation Chain (Enter / Cmd07)

The following checks run in strict order. Any failure shows the corresponding message
on row 19, highlights the field at fault, and returns to SCRN1.

1. **Teacher Number not zero** -- else "Teacher Number cannot be zero." (the teacher
   name is blanked).
2. **Teacher exists** -- the Teacher Number is looked up in the Teacher Master; if
   not found: "Teacher Number not exist, please check !". If found, the name and the
   joined/quit dates are resolved.
3. **Effective Date not zero** -- else "Effective date cannot be zeros."
4. **Effective Date conversion** -- the screen date is converted from day/month/year
   to year-month-day for the record lookup (no calendar check at this stage).
5. **LA record exists for the key** -- the record is looked up by the 2-part key
   (teacher + effective date). If not found: "Teacher's letter of appointment record
   does not exist." (both the teacher and date fields are highlighted).

After all checks pass: if plain Enter was pressed, the program returns to SCRN1
(nothing is saved). If Cmd07 was pressed, processing moves to the RETRY lock check
(Section 3.5).

### 3.5 STC653 -- Record-in-Use Check (RETRY)

Reached from SCRN1 Cmd07 and from a Cmd03 search pick:

1. The record is re-chained by the 2-part key.
2. **Locked (another user has it open):** the shared lock-identification program
   DEV500 is called (program 'STC653', file 'STCLAP', with the warning message
   "Determine who is using LA record before pressing Cmd 05." and a response field).
   If the user answers "end" (CMDKEY '1'), the program exits. Otherwise the check is
   repeated in a loop until the record is free or the user quits.
3. **Not found:** "Teacher's letter of appointment record does not exist." and
   return to SCRN1.
4. **Found:** the record is loaded into the maintenance screen (subroutine LDHDR)
   and SCRN2 opens in update mode.

### 3.6 STC653 -- SCRN2 Maintenance Screen

**Entry.** SCRN2 is reached two ways:

- **Update mode:** from SCRN1 Cmd07 (via RETRY) or from a Cmd03 search pick (via
  RETRY). The Add-mode indicator is off; the teacher and effective date fields are
  protected; the audit block is shown; the delete key (Cmd24) is available; the
  teacher search key (Cmd04) is hidden.
- **Add mode:** from SCRN1 Cmd09. The Add-mode indicator is on; all fields are
  cleared; the teacher and effective date fields are editable; the audit block is
  hidden; the teacher search key (Cmd04) is available; the delete key is hidden.

**SCRN2 command keys:**

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Back | Returns to SCRN1. |
| Cmd04 (Srch Tchr, CF04, Add mode only) | Teacher search | Opens STC501; on pick the Teacher Number is filled, on cancel the search re-opens. |
| Cmd07 (Accept, CF07) | Validate and save | Runs the maintenance validation chain (Section 3.7) and the final save (Section 3.8). |
| Cmd24 (Delete, CF24, update mode only) | Delete | If the record still exists for the key, it is deleted (no confirmation prompt) and the program returns to SCRN1. |
| Enter (no key) | Validate only | Runs the maintenance validation chain; nothing is saved. |

### 3.7 STC653 -- SCRN2 Validation Chain (Enter / Cmd07)

Any failure shows the message on row 20, highlights the field(s) at fault, and
returns to SCRN2.

**Add-mode-only checks** (run when the Add-mode indicator is on):

1. **Teacher Number not zero** -- else "Teacher Number cannot be zero."
2. **Teacher exists** -- else "Teacher Number not exist, please check !".
3. **Effective Date not zero** -- else "Effective date cannot be zeros."
4. **Effective Date valid** -- calendar check (SGM525): "Effective date must be in
   DDMMYYYY format."; then year-range check (DAT506, whose message text goes
   directly to the error line).
5. **Record does not already exist** -- looked up by the 2-part key; if it exists:
   "Teacher's letter of appointment record already exist."
6. **No active LA of the teacher** -- the file is positioned by the teacher number
   and scanned; if any record of the teacher has no end date: "Teacher has active LA
   record. Not allow to add new rec."

**Checks run in both Add and update modes:**

7. **End date** -- if blank, the record is treated as open-ended (99999999). If
   entered: calendar check (SGM525) "End date must be in DDMMYYYY format.";
   year-range check (DAT506); and the order check -- end date earlier than the
   effective date: "End date must be >= effective date."
8. **LA signed date** (only when entered) -- calendar check (SGM525) "LA signed
   date must be in DDMMYYYY format."; year-range check (DAT506); and the order check
   -- signed date on or after the end date: "LA signed date must not >= LA end
   date." (a blank end date is treated as 99999999, so any valid signed date
   passes).
9. **Peak hours** -- greater than 60: "Peak hours must not greater than 60 hours per
   week."
10. **Non-peak hours** -- greater than 60: "Non-peak hours must not greater than 60
    hours per week."
11. **At least one hours field** -- both peak and non-peak zero: "Either Peak hours
    or Non-peak hours must be enter."
12. **Total hours** -- peak + non-peak greater than 60: "Total of peak & non-peak
    hours must not > 60 hours."
13. **No period clash** -- the file is positioned by the teacher number and every
    other record of the teacher is compared: if the screen period (effective date to
    end date, blank end = 99999999) overlaps the stored period (screen effective on
    or before stored end, and screen end on or after stored effective): "Teacher's
    LA active period clashes with other rec." The record being edited is
    recognised by its key and skipped.

After all checks pass: if plain Enter was pressed, the screen re-displays (nothing
saved). If Cmd07 was pressed, processing continues to the save (Section 3.8).

### 3.8 STC653 -- Final Save (Cmd07 on SCRN2)

The save re-looks-up the record by the 2-part key (teacher + effective date):

- **Found, and not Add mode (update):** the end date and signed date (converted to
  year-month-day), the peak and non-peak hours, the update time, the update date
  (system date), and the updating user number (from INUSR#) are written with UPDATR.
  The teacher number and the effective date are never written on this path (they are
  the key and are protected on screen).
- **Not found, and Add mode (new record):** the record is written with WRITER:
  teacher number, effective date, end date, signed date (year-month-day), the hours,
  and both the creation and update audit fields stamped with INUSR#, the system
  date, and the current time. A redundant clear of the Add-mode indicator follows
  (it is cleared again at the next screen start anyway).

After the save the maintenance screen is cleared (INTDTL) and the program returns to
SCRN1.

Edge case: because the found/not-found decision drives the path, a Cmd07 in update
mode in which the record is deleted between the entry validation and the final save
would take the not-found branch; since the Add-mode indicator is off, neither the
update nor the new-record branch executes and nothing is written (the screen clears
and the program returns to SCRN1). The reverse race (an Add path where the record is
created elsewhere in the meantime) is rejected by the earlier existence check (item
5 in Section 3.7) and by the found + Add-mode combination at the save.

### 3.9 STC653 -- Roll-Key Browse (SCRN1)

- **Roll-Up (forward):** positions at the first record and reads forward.
- **Roll-Down (backward):** positions at the last record and reads backward.
- If the sequence runs past the end (forward) or the beginning (backward), the list
  wraps: the program repositions to the start (SETLL at the lowest key) or the end
  (SETGT at the highest values) and reads again.
- For each record found, the screen shows: Teacher Number, the teacher name with the
  joined and quit dates (RTRTCH), and the effective date converted from
  year-month-day to day/month/year (DAT507).
- Missing teacher references during browse are tolerated: the name and dates are
  left blank and no error is shown.

### 3.10 STC653 -- Subroutines

| Subroutine | Purpose |
|---|---|
| LDHDR | Loads a found record into SCRN2: resolves the teacher name and joined/quit dates, converts the end date and signed date to day/month/year, loads the hours, loads the creation and update audit fields and resolves the creating/updating user names via the School User file (blank if the user no longer exists). |
| INTDTL | Clears all SCRN2 fields (teacher, dates, hours, audit lines, indicators 21-28, error). |
| RTRTCH | Looks up the teacher by Teacher Number; if found, assembles the 40-character display name from the three name parts via SST508 and converts the joined date (STJDAT) and quit date (STQDAT) for display; if not found, blanks the name and dates. |

---

## 4. Logical Application Structure

```
STC653CL (CL controller -- launch only, no access check)
 |-- STC653            Main program (parms: teacher# = 0, effective date = 0)
      |-- init         MENUPRF chain (audit user#), MENUCTL, DAT508 + DAT507
      |-- SCRN1        Entry/browse screen (STC653FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd03   LA search (STC654 'M' flag) -> RETRY -> SCRN2 update mode
      |    |-- Cmd04   Teacher search (STC501) -> fill Teacher Number
      |    |-- Cmd05   Foreground listing (STC655CL)
      |    |-- Cmd09   Add mode -> SCRN2 blank
      |    |-- Cmd07   Entry validation -> RETRY -> SCRN2 update mode
      |    |-- Enter   Entry validation only
      |    |-- Roll    Browse STCLAP with wrap-around
      |-- RETRY        Record-in-use check (DEV500 quit/retry loop)
      |-- SCRN2        Maintenance screen (STC653FM)
      |    |-- Cmd01   Back to SCRN1
      |    |-- Cmd04   Teacher search (Add mode only, STC501)
      |    |-- Cmd07   Maintenance validation -> final save
      |    |-- Cmd24   Delete (update mode only, no confirmation)
      |    |-- Enter   Maintenance validation only
      |-- Save         UPDATR / WRITER STCLAP (+ DELET on Cmd24)
      |-- Validation references
      |    |-- STCMST  Teacher Master (existence, name via SST508, join/quit dates)
      |    |-- SGM525  Calendar date check
      |    |-- DAT506  Year-range date check
      |-- Utilities
      |    |-- DAT508  Current date with century
      |    |-- DAT507  Date format conversion
      |    |-- DEV500  Lock identification
      |-- Subroutines
           |-- LDHDR, INTDTL, RTRTCH
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Teacher Letter Of Appointment Maintenance" from the menu.
   STC653CL calls STC653 directly with a zero teacher number and zero effective date
   (no access check).
2. SCRN1 opens blank. The user may: exit (Cmd01); print (Cmd05, foreground listing);
   start a new record (Cmd09); search an LA (Cmd03, STC654) or a teacher (Cmd04,
   STC501); browse (roll keys); or key in teacher + effective date and press Enter
   (validate only) or Cmd07 (validate and continue).
3. On Cmd07 at SCRN1 the entry validation chain runs and the record must exist for
   teacher + effective date. The record is then re-chained: if locked, the DEV500
   prompt offers quit or retry. On success SCRN2 opens in update mode with the full
   record and audit lines. A Cmd03 pick goes through the same RETRY lock check.
4. On SCRN2, in Add mode the user completes the record (teacher, effective date, end
   date, signed date, hours; Cmd04 teacher search available). In update mode the
   user may change the end date, signed date, and hours, or delete the record
   (Cmd24). Cmd07 runs the maintenance validation chain (add-mode checks in Add
   mode; the date, hours, and clash checks in both modes), then the final save
   writes the record (update or new).
5. After the save or delete the maintenance screen is cleared and SCRN1 is
   re-displayed. Browsing loads records sequentially with wrap at both ends and
   best-effort name resolution.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Letter Of Appointment Maintenance] --> B[STC653CL calls STC653 with zero teacher and zero effective date, no access check]
    B --> D[SCRN1: entry screen opens blank]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Run STC655CL listing in the foreground, wait for it to finish] --> D
    E -- Cmd09 Add --> H[Add mode: clear fields, open SCRN2 in Add mode]
    E -- Cmd03 Srch Letter Appointment --> I[Open LA search STC654 in maintenance mode] --> I2{Record picked?}
    I2 -- no, search re-opens --> I
    I2 -- yes --> L
    E -- Cmd04 Srch Tchr --> I3[Open teacher search STC501] --> I4{Teacher picked?}
    I4 -- no, search re-opens --> I3
    I4 -- yes --> J
    E -- Roll keys --> K[Page through LA records with wrap, refresh name and dates] --> D
    E -- Enter or Cmd07 --> J{Teacher and effective date valid?}
    J -- no --> M[Error message, stay on SCRN1] --> D
    J -- yes --> N{LA record exists for teacher + effective date?}
    N -- no --> O[Error: record does not exist, stay on SCRN1] --> D
    N -- yes --> L{Record locked by another user?}
    L -- yes --> L2[DEV500: who is using it; quit or retry] --> L2q{User choice}
    L2q -- quit --> F
    L2q -- retry --> L
    L -- no --> P[SCRN2: maintenance screen with audit lines; update mode]
    P --> Q{User action on SCRN2}
    Q -- Cmd01 Return --> D
    Q -- Cmd04 Srch Tchr (Add mode only) --> R[Teacher search STC501, fill Teacher Number] --> Q
    Q -- Cmd24 Delete (update mode) --> R2{Record still exists?}
    R2 -- yes --> R3[Delete record, return to SCRN1] --> D
    R2 -- no --> Q
    Q -- Enter --> S[Validate; stay on SCRN2] --> Q
    Q -- Cmd07 Accept --> T{Teacher exists? Effective date valid?}
    T -- no --> U[Error, stay on SCRN2] --> Q
    T -- yes --> X0{Add mode only: record already exists?}
    X0 -- yes --> U4[Error: record already exist] --> Q
    X0 -- no --> X2{Add mode only: teacher has an active open-ended LA?}
    X2 -- yes --> U2[Error: active LA record exists, add not allowed] --> Q
    X2 -- no --> V{End date, signed date, and hours all valid?}
    V -- no --> U
    V -- yes --> Y{Periods overlap another LA of this teacher?}
    Y -- yes --> U3[Error: LA period clashes with other record] --> Q
    Y -- no --> Z{Final save: record exists?}
    Z -- yes, and it is an Add --> U4
    Z -- yes, update --> AA[Update end date, signed date, hours, and audit] --> AB[Clear screen, return to SCRN1]
    Z -- no, and it is an Add --> AC[Write new LA record with audit fields] --> AB
```

---

## 6. Decision Logic

### 6.1 Enter vs Cmd07 (both screens)

Both keys run the identical validation chain for their screen. Plain Enter
re-displays the same screen after validation (nothing saved); Cmd07 falls through to
the next step -- the RETRY lock check and SCRN2 on SCRN1, or the final save on
SCRN2.

### 6.2 Add mode vs Update mode

- Cmd09 at SCRN1 sets the Add-mode indicator (51), clears the fields (INTDTL), and
  opens SCRN2: teacher and effective date are editable, the audit block is hidden,
  the teacher search key is shown, and the delete key is hidden.
- SCRN1 Cmd07 and a Cmd03 pick open SCRN2 with the Add-mode indicator off: teacher
  and effective date are protected, the audit block is shown, the delete key is
  shown, and the teacher search key is hidden.
- The Add-mode indicator also gates the Add-mode-only validations (teacher,
  effective date, existence, active-LA checks) and selects the save branch
  (new-record WRITER vs update UPDATR).

### 6.3 Record In Use (DEV500 loop)

On the Accept path (SCRN1 Cmd07) and on a Cmd03 pick, the re-chain at RETRY can find
the record locked by another user. DEV500 is called and returns a choice: '1' ends
the program; anything else repeats the chain (loop). A not-found result at this
point raises the "record does not exist" error.

### 6.4 Active-LA and Clash Checks

Both checks position the file by the teacher number only and read all matching
records:

- A scanned record with a zero end date while adding a new record rejects the add
  (one ongoing LA per teacher).
- A scanned record with a different effective date is compared with the screen
  period; if the screen effective date is on or before the stored end date and the
  screen end date is on or after the stored effective date, the save is rejected.
  A scanned record with the same effective date is the record itself (update case)
  and is skipped. A zero stored end date is treated as 99999999 in the comparison.

### 6.5 Save Branch Selection

The final CHAIN decides: found + not Add mode = update (UPDATR); not found + Add
mode = new record (WRITER). The remaining combinations (found + Add mode is rejected
earlier by the existence check; not found + update mode writes nothing) do not
result in a write.

### 6.6 Delete Branch

Cmd24 re-chains the record and deletes only if the chain succeeds; otherwise the
screen stays displayed. There is no confirmation step.

---

## 7. State Transitions

The module has one mode indicator (51, Add mode), two screens, and six
field-highlight indicators (21-26).

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | SCRN1; no record loaded; entry fields empty | Program start; after every save or delete; after every validation failure; Cmd04 cancel (search re-opens instead) | Any user action |
| Browsed record (SCRN1) | A record is loaded on the entry screen | Roll key | Any user action |
| Add mode (SCRN2) | SCRN2; indicator 51 on; teacher/effective date editable; audit hidden | Cmd09 at SCRN1 | Cmd01 back; save completes, fields cleared |
| Update mode (SCRN2) | SCRN2; indicator 51 off; teacher/effective date protected; audit shown; delete available | SCRN1 Cmd07 via RETRY; Cmd03 pick via RETRY | Cmd01 back; save completes; delete completes |
| Lock prompt | DEV500 asking who is using the record and whether to quit or retry | RETRY chain finds the record locked | User quits (program ends) or retries (record free -> update mode) |
| Program ended | Return to menu | Cmd01; DEV500 quit choice | -- |

Screen state note: after any failed validation the fields remain as entered so the
user can correct and retry; after a successful save or delete all maintenance fields
are cleared and SCRN1 is re-displayed.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: No School User Authentication Gate

This module performs no School User access check. The controller (STC653CL) calls
STC653 immediately with a zero teacher number and zero effective date; there is no
RTVUSRPRF-based SGM580 call and no minimum access level.

Source: STC653CL.CLP lines 4-8.

### BR-002: The Audit User Number Comes From The Menu User Preference Record

The internal user number stamped on writes is read from the MENUPRF chain by the
current OS user ID at start-up; if the record is not found, zero is used.

Source: STC653.RPG lines 34-36.

### BR-003: Two-Screen Workflow -- Quick Entry First, Maintenance Second

LA maintenance is a two-step process: SCRN1 captures teacher and effective date (and
browses existing records); SCRN2 shows the full record with audit lines and performs
the final save or delete. Plain Enter on either screen only validates.

Source: STC653.RPG lines 150-190 (SCRN1) and 225-454 (SCRN2).

### BR-004: Teacher Number And Effective Date Are Locked Once A Record Exists

The record is keyed by Teacher Number + Effective Date. In update mode both are
protected (indicator N51); only the end date, signed date, and hours can be changed.
In Add mode both are editable.

Source: STC653FM.DSPF lines 105-111, 119-124; STC653.RPG lines 458-478 (update path
never writes STCNUM/STLAED).

### BR-005: Teacher Number Is Mandatory and Must Exist

On both screens the Teacher Number must be non-zero and must exist in the Teacher
Master; the display name is resolved from the three name parts and the joined/quit
dates are shown on SCRN2.

Source: STC653.RPG lines 150-164, 257-271; subroutine RTRTCH lines 591-616.

### BR-006: LA Effective Date Is Mandatory and Must Be a Valid Calendar Date in the Allowed Year Range

The effective date must be non-zero on both screens; on the maintenance screen (Add
mode) it must additionally pass the calendar check (SGM525) and the year-range check
(DAT506).

Source: STC653.RPG lines 166-179 (SCRN1), 273-307 (SCRN2).

### BR-007: Accepting on the Entry Screen Requires the LA Record to Already Exist

On SCRN1 the record must exist for teacher + effective date; new records are created
only through Add (Cmd09).

Source: STC653.RPG lines 181-190.

### BR-008: An LA Record In Use by Another User Triggers a Lock-Prompt Retry Loop

A Cmd07 or a Cmd03 pick re-chains the record (RETRY); if locked, DEV500 shows who is
using it ("Determine who is using LA record before pressing Cmd 05.") and offers
quit or retry in a loop.

Source: STC653.RPG tag RETRY lines 194-221.

### BR-009: A Teacher Can Have Only One Active (Open-Ended) LA Record

When adding, all existing records of the teacher are scanned; if any has no end
date, the add is rejected.

Source: STC653.RPG lines 318-330.

### BR-010: Overlapping LA Periods Are Rejected

For each other record of the same teacher, the screen period (effective to end,
blank end = 99999999) is compared with the stored period; overlap (screen effective
on or before stored end AND screen end on or after stored effective) rejects the
save.

Source: STC653.RPG lines 435-452.

### BR-011: Add Is Rejected If The LA Record Already Exists

In Add mode the record is looked up by the 2-part key; if it exists, the add is
rejected ("Teacher's letter of appointment record already exist.").

Source: STC653.RPG lines 309-316.

### BR-012: LA End Date Is Optional; If Entered It Must Be Valid and On or After the Effective Date

Blank end date = open-ended (99999999 in period tests). If entered: calendar check,
year-range check, and end date on or after the effective date.

Source: STC653.RPG lines 332-368.

### BR-013: LA Signed Date Is Optional; If Entered It Must Be Valid and Before the End Date

If entered: calendar check, year-range check, and signed date strictly before the
end date (blank end date = 99999999).

Source: STC653.RPG lines 370-405.

### BR-014: Peak Hours Are Limited To 60 Per Week

Peak hours greater than 60 are rejected.

Source: STC653.RPG lines 406-411.

### BR-015: Non-Peak Hours Are Limited To 60 Per Week

Non-peak hours greater than 60 are rejected.

Source: STC653.RPG lines 412-417.

### BR-016: At Least One Of Peak Or Non-Peak Hours Must Be Entered

Both hours fields zero is rejected.

Source: STC653.RPG lines 419-425.

### BR-017: The Total Of Peak And Non-Peak Hours Is Limited To 60

Peak + non-peak greater than 60 is rejected.

Source: STC653.RPG lines 427-433.

### BR-018: Deletion Of LA Records Is Allowed (No Confirmation)

Cmd24 on the maintenance screen (update mode only) deletes the record if it still
exists for the key; there is no confirmation prompt.

Source: STC653.RPG lines 246-252; STC653FM.DSPF lines 79, 177.

### BR-019: Roll-Up / Roll-Down Browse Wraps at Both Ends

The roll keys page through all records sequentially, wrapping at both ends; each
record shows the teacher number, name, joined/quit dates, and the effective date in
day/month/year.

Source: STC653.RPG lines 116-148.

### BR-020: Print (Cmd05) Runs The Listing Program In The Foreground

Cmd05 calls STC655CL directly (foreground); the user waits for it to finish. The
listing contents: Unable to determine from source code (STC655CL not staged).

Source: STC653.RPG lines 110-114.

### BR-021: Search Functions -- Cancel Re-Prompts The Search

Cmd03 (SCRN1) opens STC654 with the teacher, effective date, and the 'M' flag
(maintenance mode); cancel re-opens the search, a pick goes through RETRY to SCRN2
in update mode. Cmd04 (SCRN1 and SCRN2 Add mode) opens STC501; cancel re-opens the
search, a pick fills the Teacher Number.

Source: STC653.RPG lines 72-89 (Cmd03, line 79 PARM 'M'), 91-100 (Cmd04 SCRN1),
235-244 (Cmd04 SCRN2).

### BR-022: Dates Are Stored As Year-Month-Day Numerics and Displayed As Day/Month/Year

All stored dates are 8-digit year-month-day numerics; the screens show day/month/year
(DAT507 at every boundary). The current date comes from DAT508, converted once at
start-up into WSYSD, and is used for the audit date stamps.

Source: STC653.RPG lines 40-59 and all DAT507 call sites (Appendix D.2).

### BR-023: Full Audit Trail On Every Record And On Every Write

Each record stores creating/updating user number, date, and time; SCRN2 displays the
user names resolved from the School User file (blank if the user no longer exists).
Every write stamps INUSR#, the system date, and the current time into the update
audit fields (new records also get creation fields).

Source: STC653.RPG lines 473-477, 499-505; subroutine LDHDR lines 518-560.

### BR-024: Reference Names Are Best-Effort During Browse

On the browse path, a missing teacher record leaves the name and dates blank without
an error.

Source: STC653.RPG subroutine RTRTCH lines 591-616.

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are testable
and traceable to the staged source.

### US-001 | Open The Module

**As a** user with access to the Teacher menu,
**I want to** open Teacher Letter Of Appointment Maintenance directly from the menu,
**so that** I can work with LA records without an extra access step.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then the entry screen (SCRN1) opens
  immediately with blank fields -- the controller calls the main program directly
  with a zero teacher number and zero effective date.
- Given I open the module, when the system determines the user number that will be
  stamped on writes, then it uses the internal user number of my Menu User
  Preference record; if no such record exists, the number used is zero.
- Current-state note: there is no School User access check for this module.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Browse LA Records

**As a** Teacher Administration user,
**I want to** page through all letter-of-appointment records using the roll keys,
**so that** I can review appointments and note down the details.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press the Roll-Up key: the next record is loaded showing teacher number
  and name and the effective date in DD/MM/YYYY.
- Given I press the Roll-Down key: the previous record is loaded the same way.
- Given I roll past the last record forward: the list wraps to the first record.
- Given I roll past the first record backward: the list wraps to the last record.
- Given the teacher record cannot be found while browsing: the name fields are left
  blank and no error is shown.
- Given I press the Return key at any time: the module closes and I return to the
  menu.

**Business Rules Covered:** BR-019, BR-024

### US-006 | Search An LA Record Or A Teacher

**As a** Teacher Administration user,
**I want to** look up an LA record or a teacher from a search screen,
**so that** I can quickly load a record and continue working on it.

**Priority:** P1 -- Should Have | **Confidence:** High (both search programs staged)

**Acceptance Criteria**

- Given I press Cmd03 (Srch Letter Appointment): the LA search program (STC654)
  opens in maintenance mode, pre-filled with the teacher and effective date on
  screen.
- Given I pick a record: the record goes straight to the maintenance screen (SCRN2)
  in update mode after the lock check; nothing is saved until I press Cmd07.
- Given I cancel the search: the search screen re-opens (I am not returned to the
  entry screen).
- Given I press Cmd04 (Srch Tchr) on SCRN1, or Cmd04 on SCRN2 in Add mode: the
  teacher search (STC501) opens; a pick fills the Teacher Number.
- Given I cancel the teacher search: the search screen re-opens.

**Business Rules Covered:** BR-021, BR-008

### US-003 | Add A New Letter Of Appointment

**As a** Teacher Administration user,
**I want to** record a new letter of appointment for a teacher,
**so that** the teacher's appointment history and teaching hours are on record.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd09 (Add): the maintenance screen opens in Add mode with empty
  fields; the teacher and effective date are editable, Cmd04 is available, and the
  audit lines are hidden.
- Given I enter a teacher, a valid effective date, and press Cmd07: the system
  checks that the teacher exists, the effective date is valid (calendar and year
  range), the record does not already exist, and the teacher has no active
  (open-ended) LA record.
- Given I leave the End Date blank: the record is stored as open-ended.
- Given I enter an End Date: it must be valid and on or after the effective date.
- Given I enter an LA Signed Date: it must be valid and strictly before the End
  Date (a blank End Date is treated as the far future).
- Given I enter hours: peak and non-peak each at most 60, at least one non-zero,
  total at most 60.
- Given all checks pass and the period does not overlap another LA period of the
  same teacher: a new record is written with creation and update audit stamped, the
  screen clears, and I return to the entry screen.
- Given the record already exists: "Teacher's letter of appointment record already
  exist." is shown.
- Given the teacher has an active (open-ended) LA: "Teacher has active LA record.
  Not allow to add new rec." is shown.
- Given the period overlaps another LA period: "Teacher's LA active period clashes
  with other rec." is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-009, BR-010, BR-011,
BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-022, BR-023

### US-004 | Update A Letter Of Appointment

**As a** Teacher Administration user,
**I want to** change the end date, the signed date, or the teaching hours of an
existing LA record,
**so that** the appointment record stays accurate.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I load an existing record: the maintenance screen shows the full record with
  the teacher's joined and quit dates and the creation and update audit lines; the
  teacher and effective date are displayed but protected.
- Given I change the end date, signed date, or hours and press Cmd07: the changed
  values and the updating user, date, and time are saved, and I return to the entry
  screen.
- Given the changed values would make the period overlap another LA period of the
  same teacher: "Teacher's LA active period clashes with other rec." is shown and
  nothing is saved.
- Given I enter an invalid end date, an end date before the effective date, a signed
  date on or after the end date, or hours that break the 60-hour rules: the
  corresponding error message is shown and nothing is saved.
- Given I press plain Enter instead of Cmd07: the validations run but nothing is
  saved.

**Business Rules Covered:** BR-004, BR-008, BR-010, BR-012, BR-013, BR-014, BR-015,
BR-016, BR-017, BR-023

### US-005 | Delete A Letter Of Appointment

**As a** Teacher Administration user,
**I want to** remove an LA record that was entered in error,
**so that** the appointment history does not carry incorrect records.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I am on the maintenance screen for an existing record and press Cmd24
  (Delete): if the record still exists for the key, it is deleted immediately and I
  return to the entry screen.
- Given the record no longer exists when I press Cmd24: nothing is deleted and the
  screen stays displayed.
- Current-state note: there is no confirmation prompt before deletion.

**Business Rules Covered:** BR-018

### US-007 | Print The LA Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the LA records,
**so that** management can review the appointments on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (STC655CL not staged)

**Acceptance Criteria**

- Given I press Cmd05 (Print): the listing program (STC655CL) is started in the
  foreground; I must wait for it to finish before the entry screen re-displays.
- Given the listing runs: its contents and layout are defined in STC655CL: Unable to
  determine from source code (STC655CL not staged).

**Business Rules Covered:** BR-020

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter or Cmd07) | Must not be zero | "Teacher Number cannot be zero." |
| V-002 | SCRN1 | Teacher Number (Enter or Cmd07) | Must exist in Teacher Master (STCMST) | "Teacher Number not exist, please check !" |
| V-003 | SCRN1 | Effective Date (Enter or Cmd07) | Must not be zero | "Effective date cannot be zeros." |
| V-004 | SCRN1 | LA record (Enter or Cmd07) | Must exist for teacher + effective date | "Teacher's letter of appointment record does not exist." |
| V-005 | SCRN2 (Add) | Teacher Number | Must not be zero | "Teacher Number cannot be zero." |
| V-006 | SCRN2 (Add) | Teacher Number | Must exist in Teacher Master | "Teacher Number not exist, please check !" |
| V-007 | SCRN2 (Add) | Effective Date | Must not be zero | "Effective date cannot be zeros." |
| V-008 | SCRN2 (Add) | Effective Date | Must be a valid calendar date (SGM525) | "Effective date must be in DDMMYYYY format." |
| V-009 | SCRN2 (Add) | Effective Date | Must be within the allowed year range (DAT506) | Year-range message supplied by DAT506 |
| V-010 | SCRN2 (Add) | LA record | Must not already exist for the key | "Teacher's letter of appointment record already exist." |
| V-011 | SCRN2 (Add) | LA records of the teacher | No active (open-ended) LA record may exist | "Teacher has active LA record. Not allow to add new rec." |
| V-012 | SCRN2 | End Date (if entered) | Must be a valid calendar date (SGM525) | "End date must be in DDMMYYYY format." |
| V-013 | SCRN2 | End Date (if entered) | Must be within the allowed year range (DAT506) | Year-range message supplied by DAT506 |
| V-014 | SCRN2 | End Date (if entered) | Must be on or after the effective date | "End date must be >= effective date." |
| V-015 | SCRN2 | LA Signed Date (if entered) | Must be a valid calendar date (SGM525) | "LA signed date must be in DDMMYYYY format." |
| V-016 | SCRN2 | LA Signed Date (if entered) | Must be within the allowed year range (DAT506) | Year-range message supplied by DAT506 |
| V-017 | SCRN2 | LA Signed Date (if entered) | Must be strictly before the end date (blank end = 99999999) | "LA signed date must not >= LA end date." |
| V-018 | SCRN2 | Peak Hours | Must not exceed 60 | "Peak hours must not greater than 60 hours per week." |
| V-019 | SCRN2 | Non-Peak Hours | Must not exceed 60 | "Non-peak hours must not greater than 60 hours per week." |
| V-020 | SCRN2 | Peak + Non-Peak Hours | At least one must be non-zero | "Either Peak hours or Non-peak hours must be enter." |
| V-021 | SCRN2 | Peak + Non-Peak Hours | Total must not exceed 60 | "Total of peak & non-peak hours must not > 60 hours." |
| V-022 | SCRN2 | LA period | Must not overlap another LA record of the same teacher | "Teacher's LA active period clashes with other rec." |

Note: V-005 to V-011 are Add-mode-only (the teacher and effective date fields are
protected in update mode); V-012 to V-022 run in both modes.

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| LA Entry | The screen data: teacher, effective date, optional end date, optional signed date, peak/non-peak hours, plus the Add-mode indicator. | Created on the screens; written to STCLAP on save; cleared afterwards. |
| LA Record | A stored record in STCLAP, addressed by teacher + effective date. | Browsed with the roll keys; existence-checked; written (add/update) or deleted. |
| Teacher Reference | Teacher number + resolved display name, joined date, and quit date from the Teacher Master. | Resolved on validation, browse, and display. |
| Audit Line | Creating/updating user number, name, date, time shown on SCRN2. | Loaded by LDHDR; names resolved from the School User file. |
| Audit User | The internal user number (from MENUPRF, or 0) stamped on every write. | Resolved once at start-up; used by the save path. |
| Lock Prompt | The DEV500 who-is-using display and quit/retry choice. | Created at RETRY when the record is locked; ends in quit or retry. |
| Foreground Listing | A direct call of the listing controller STC655CL. | Started on Cmd05; the module waits for it to finish. |

---

## 12. Database Analysis

### 12.1 STCLAP -- Teacher Letter Of Appointment

Opened for update (UF, keyed, A option). No physical file definition is staged: the
full layout is Unable to determine from source code. Fields provable from program
usage: Teacher Number (STCNUM), Effective Date (STLAED, YYYYMMDD), End Date (STLAND,
YYYYMMDD, zero = open-ended), Signed Date (STLAPD, YYYYMMDD), Peak Hours (STLPKH
7,2), Non-Peak Hours (STLNPH 7,2), creation audit (STLCID, STLCDT, STLCTI), update
audit (STLUID, STLUDT, STLUTI). Keys used by this program: the 2-part key (STCNUM,
STLAED) for CHAIN, and positioning by STCNUM alone for the SETLL scans.

### 12.2 STCMST -- Teacher Master

Opened read-only, keyed by Teacher Number (STCNUM). Fields used: the three name
parts (STFNAM 12, STLNAM 16, STONAM 16) passed to SST508, plus the joined date
(STJDAT) and quit date (STQDAT) displayed on SCRN2. Full layout staged at
01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

### 12.3 SCHUSR -- School User

Opened read-only, keyed by internal user number. Used to resolve the creating/
updating user names (SCHNAM 40) shown on SCRN2; blank when the user no longer
exists. Layout staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### 12.4 MENUPRF -- Menu User Preference

Opened read-only, keyed by OS user ID (chained with QUSER). Used at start-up to
obtain the internal user number (MENUSR 5,0) stamped on writes; zero when the chain
fails. Layout staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### 12.5 MENUCTL -- System Control

Opened read-only; provides the centred system name (CTLCTR) and screen title
(CTLSCR). Layout staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LETTER_OF_APPOINTMENT {
        numeric TeacherNumber FK
        numeric LAEffectiveDate
        numeric LAEndDate
        numeric LASignedDate
        decimal PeakHours
        decimal NonPeakHours
        numeric CreatedBy FK
        numeric CreatedDate
        numeric UpdatedBy FK
        numeric UpdatedDate
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
        numeric JoinedDate
        numeric QuitDate
    }
    SCHOOL_USER {
        numeric InternalNumber PK
        string UserName
    }
    MENU_USER_PREFERENCE {
        string OsUserId PK
        numeric InternalNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    LETTER_OF_APPOINTMENT }o--|| TEACHER_MASTER : "held by teacher"
    LETTER_OF_APPOINTMENT }o--o| SCHOOL_USER : "created by"
    LETTER_OF_APPOINTMENT }o--o| SCHOOL_USER : "updated by"
    MENU_USER_PREFERENCE ||--o{ LETTER_OF_APPOINTMENT : "supplies audit user number"
    SYSTEM_CONTROL ||--o{ LETTER_OF_APPOINTMENT : "screen header for"
```

(The created/updated lines both point to the School User store because the record
stores internal user numbers resolved at display time; the Menu User Preference
store supplies the internal user number at start-up, zero when the OS user has no
record.)

---

## 13. Data Flow

```
User entry (SCRN1)
  |  Teacher Number, Effective Date
  v
STC653 entry validation
  |-- read: Teacher Master (existence, name via SST508, joined/quit dates)
  |-- call: DAT507 (day-month-year to year-month-day)
  |-- read: STCLAP (existence check, 2-part key)
  v
RETRY lock check (DEV500 quit/retry loop)
  v
SCRN2 (maintenance screen; LDHDR loads record + audit; Add mode = blank)

User edit (SCRN2): end date, signed date, hours (Add mode: also teacher, effective date)
  v
STC653 maintenance validation
  |-- read: Teacher Master (Add mode)
  |-- call: SGM525 (calendar check) and DAT506 (year-range check) on the dates
  |-- read: STCLAP (Add mode: existence + active check; both modes: clash scan by teacher)
  v
Final save (Cmd07)
  |-- read: STCLAP (final 2-part key chain)
  |-- write: STCLAP (UPDATR update, or WRITER new record, audit stamped from INUSR#)
  v
SCRN1 re-displayed (maintenance fields cleared)

Cmd24 (update mode) --> read: STCLAP (key chain) --> write: DELET if found
Roll keys --> sequential read of STCLAP --> display fields
Cmd03 --> STC654 (search, 'M' flag) --> RETRY (DEV500 lock check) --> SCRN2
Cmd05 --> STC655CL (foreground listing, not staged)
```

All data written by the module is the validated screen data plus the audit stamps
derived from INUSR# (from MENUPRF), WSYSD (system date), and TIME.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Maintain Teacher Letter Of Appointment, part 1 (STC653FM, record format: SCRN1)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'STC653-1' | Text | Screen identifier |
| 1,18 | Centred system name | Output (System Control) | System branding in header |
| 1,71 | Current date SCDATE (yellow, DD/MM/YYYY) | Output (DAT508) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,18 | Title " Maintain Teacher Letter Of Appointment " | Text | Screen purpose |
| 21,2 | Screen title (System Control) | Output | Screen name |
| 6,30 | Teacher Number | Input, 5-digit numeric, zero-edited | The teacher to maintain (highlight/protection on indicator 21) |
| 6,36 | Teacher Name | Output, 40 chars, blue | Resolved from Teacher Master via SST508 |
| 8,30 | Effective Date | Input, 8-digit numeric, DD/MM/YYYY | The LA effective date (highlight/protection on indicator 22) |
| 19,11 | Error message | Output, 60 chars, red | Validation failures |
| 22,2 | 'Cmd 01 = Return' | Key label | Exit |
| 22,39 | 'Cmd 04 = Srch Tchr' | Key label | Teacher search (STC501) |
| 22,65 | 'Cmd 07 = Accept' (pink) | Key label | Validate and move to SCRN2 |
| 23,2 | 'Cmd 03 = Srch Letter Appointment' | Key label | LA search (STC654) |
| 23,39 | 'Cmd 05 = Print' | Key label | Foreground listing (STC655CL) |
| 23,65 | 'Cmd 09 = Add' | Key label | Start a new record |
| 24,62 | 'Roll keys To Page' (green) | Text | Browse hint |

### 14.2 SCRN2 -- Maintain Teacher Letter Of Appointment, part 2 (STC653FM, record format: SCRN2)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,4 | 'STC653-2' | Text | Screen identifier |
| 1,18 | Centred system name | Output (System Control) | System branding in header |
| 1,71 | Current date SCDATE (yellow, DD/MM/YYYY) | Output (DAT508) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,18 | Title " Maintain Teacher Letter Of Appointment " | Text | Screen purpose |
| 21,2 | Screen title (System Control) | Output | Screen name |
| 4,27 | Teacher Number | Input, 5-digit numeric | Editable in Add mode (indicator 51); protected (pink) in update mode |
| 4,33 | Teacher Name | Output, 40 chars, yellow | Resolved from Teacher Master |
| 5,27 | Teacher Joined Date (green, DD/MM/YYYY) | Output (STCMST) | Context information |
| 6,27 | Teacher Quit Date (green, DD/MM/YYYY) | Output (STCMST) | Context information |
| 8,27 | LA Signed Date | Input, 8-digit numeric, DD/MM/YYYY | Optional; protected in neither mode (editable in both; highlight indicator 24) |
| 9,27 | Effective Date | Input, 8-digit numeric, DD/MM/YYYY | Editable in Add mode; protected (green) in update mode (highlight indicator 22) |
| 10,27 | End Date | Input, 8-digit numeric, DD/MM/YYYY | Optional; blank = open-ended (highlight indicator 23) |
| 12,27 | Peak Hours | Input, 2-decimal numeric | 0 to 60 per week (highlight indicator 25) |
| 13,27 | Non-Peak Hours | Input, 2-decimal numeric | 0 to 60 per week (highlight indicator 26) |
| 15,27 / 15,39 | Created By (user number, green) / Created Name (green) | Output (N51 only) | Creation audit |
| 16,27 / 16,39 | Created Date / Created Time (blue) | Output (N51 only) | Creation audit |
| 17,27 / 17,39 | Updated By (user number) / Updated Name (green) | Output (N51 only) | Update audit |
| 18,27 / 18,39 | Updated Date / Updated Time (blue) | Output (N51 only) | Update audit |
| 20,11 | Error message | Output, 60 chars, red | Validation failures |
| 22,2 | 'Cmd 01 = Return' | Key label | Back to SCRN1 |
| 22,39 | 'Cmd 04 = Srch Tchr' | Key label | Teacher search; available in Add mode only |
| 22,65 | 'Cmd 24 = Delete' (red) | Key label | Delete the record; available in update mode only |
| 23,39 | 'Cmd 07 = Accept' (pink) | Key label | Validate and save |

Field-highlight indicators 21-26 (reverse-video plus protection) point at Teacher
Number, Effective Date, End Date, LA Signed Date, Peak Hours, and Non-Peak Hours
respectively, and are reset at the start of every screen pass.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| LA Listing | Cmd05 on SCRN1 | Foreground call of STC655CL (the user waits) | Unable to determine from source code (STC655CL not staged) |

The module waits for the listing program to finish before re-displaying the entry
screen (unlike the sibling modules, which submit to a background job).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| STC653 | STC653CL | Main program launch (zero teacher, zero effective date) | This module |
| STC654 | STC653 (Cmd03) | LA search popup in maintenance mode ('M' flag; parms: teacher, effective date, mode flag) | Available (SCSRC, staged in own folder) |
| STC501 | STC653 (Cmd04, both screens) | Teacher search popup | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC655CL | STC653 (Cmd05) | LA listing controller (foreground) | Not found |
| DEV500 | STC653 (RETRY) | Record-in-use lock identification and quit/retry prompt | Available (CTLSRC) |
| SST508 | STC653 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub, interface per README) |
| SGM525 | STC653 | Calendar date validation (date in, valid-flag out) | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT506 | STC653 | Year-range date check (date in, valid-flag and message out) | Available (staged in _SUBPROGRAMS) |
| DAT508 | STC653 (initialisation) | Current date with century (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC653 | Date format conversion (DMY<->YMD) on all date paths | Available (CTLSRC) |

Note: SGM580 is NOT called anywhere in this module (no authentication gate).
STC564 (Teacher Search Enquiry, staged and available) is the context for the 'M'
flag passed to STC654 (modification 13/07/12 "Add parameter for STC564"); STC653
itself does not call STC564.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC653FM | SCRN1, SCRN2 | Entry/browse and maintenance screens |

---

## 17. Error Handling

Errors are handled with a compile-time message table (17 elements, 60 characters
each) and six field-highlight indicators (21-26). No errors are raised to the
operating system; all failures are shown on screen and the user corrects and
retries. One message is passed to the external lock program DEV500 for its prompt.
The year-range check (DAT506) bypasses the table and writes its own message text
into the error line.

| ID | Message Text | When Shown | Fields Highlighted |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero." | Teacher Number zero on SCRN1 or SCRN2 (Add mode) | Teacher Number |
| ERR,2 | "Teacher Number not exist, please check !" | Teacher not found in Teacher Master | Teacher Number |
| ERR,3 | "Effective date cannot be zeros." | Effective Date zero on SCRN1 or SCRN2 (Add mode) | Effective Date |
| ERR,4 | "Teacher's letter of appointment record does not exist." | Record not found for teacher + effective date (entry validation, or vanished at the RETRY lock check) | Teacher Number, Effective Date |
| ERR,5 | "Determine who is using LA record before pressing Cmd 05." | Passed to DEV500 when the record is locked by another user | (DEV500 prompt) |
| ERR,6 | "Teacher's letter of appointment record already exist." | Add mode: record already exists for the key | Teacher Number, Effective Date |
| ERR,7 | "Effective date must be in DDMMYYYY format." | SGM525 flags the effective date as invalid | Effective Date |
| ERR,8 | "End date must be in DDMMYYYY format." | SGM525 flags the end date as invalid | End Date |
| ERR,9 | "End date must be >= effective date." | End date earlier than the effective date | Teacher Number, Effective Date, End Date |
| ERR,10 | "LA signed date must be in DDMMYYYY format." | SGM525 flags the signed date as invalid | LA Signed Date |
| ERR,11 | "Peak hours must not greater than 60 hours per week." | Peak hours greater than 60 | Peak Hours |
| ERR,12 | "Non-peak hours must not greater than 60 hours per week." | Non-peak hours greater than 60 | Non-Peak Hours |
| ERR,13 | "Teacher has active LA record. Not allow to add new rec." | Add while an open-ended LA of the teacher exists | Teacher Number, Effective Date |
| ERR,14 | "Teacher's LA active period clashes with other rec." | LA periods overlap another record of the same teacher | Teacher Number, Effective Date, End Date |
| ERR,15 | "Either Peak hours or Non-peak hours must be enter." | Both hours fields zero (wording as in source) | Peak Hours, Non-Peak Hours |
| ERR,16 | "Total of peak & non-peak hours must not > 60 hours." | Peak + non-peak greater than 60 | Peak Hours, Non-Peak Hours |
| ERR,17 | "LA signed date must not >= LA end date." | Signed date on or after the end date | End Date, LA Signed Date |

All 17 declared messages are assigned; none are unused.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- STC653CL calls STC653 directly; no SGM580, no RTVUSRPRF-based check, no access level |
| User identity | Internal user number from the MENUPRF chain by the OS user ID (QUSER); zero when no record is found |
| Write authority | STC653 writes STCLAP directly (insert, update, delete) |
| Delete | Allowed (Cmd24, update mode, no confirmation prompt) |
| Concurrent use | Record-in-use check (DEV500) on the Accept path; the final-save re-chain guards the update |
| Audit reliability | Writes are stamped with INUSR#; without a MENUPRF record the stamp is user number 0 |
| Failure behaviour | n/a -- there is no failure path to reject (no access check) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC653CL]
    CLP --> MAIN[STC653 main program]
    MAIN --> STC654[STC654 LA search]
    MAIN --> STC501[STC501 teacher search]
    MAIN --> STC655CL[STC655CL listing, not staged]
    MAIN --> DEV500[DEV500 lock check]
    MAIN --> SST508[SST508 name assembly]
    MAIN --> SGM525[SGM525 calendar date check]
    MAIN --> DAT506[DAT506 year-range check]
    MAIN --> DAT508[DAT508 current date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN -->|update| STCLAP[(STCLAP Letter Of Appointment)]
    MAIN -->|read| STCMST[(STCMST Teacher Master)]
    MAIN -->|read| SCHUSR[(SCHUSR School User)]
    MAIN -->|read| MENUPRF[(MENUPRF Menu User Preference)]
    MAIN -->|read| MENUCTL[(MENUCTL System Control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC653CL | 1 |
| 2 | STC653 | 2 |
| 3 | STC654, STC501, STC655CL, DEV500, SST508, SGM525, DAT506, DAT508, DAT507 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC653FM screen file] --> RPG[STC653]
    CLP[STC653CL] --> RPG
    RPG --> STCLAP[STCLAP]
    RPG --> STCMST[STCMST]
    RPG --> SCHUSR[SCHUSR]
    RPG --> MENUPRF[MENUPRF]
    RPG --> MENUCTL[MENUCTL]
    RPG --> STC654[STC654]
    RPG --> STC501[STC501]
    RPG --> STC655CL[STC655CL not staged]
    RPG --> UTILS[DAT508, DAT507, DAT506, SGM525, SST508, DEV500]
```

The only called program not available in staging is STC655CL (marked Not found);
the STCLAP file definition is also not staged (the file itself is accessed by the
program).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III. The
  program references database files and other programs by simple name without
  library qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file with two EXFMT-driven
  loops (SCRN1, SCRN2) and command-key routing; mode control through indicator 51
  (Add mode). The display file uses CHGINPDFT, so the command-key indicators are
  CFnn = K(letter position nn): every handler in the program matches a declared CF
  function (Section 23.2).
- **Data access:** direct keyed reads (chain) for validation and final save;
  SETLL-positioned sequential scans for the active-LA and clash checks; sequential
  read with manual repositioning for the roll-key browse; UPDATR/WRITER/DELET
  writes with no COMMIT statements in the staged source.
- **Error model:** screen-level message table (17 messages) with field highlighting;
  one external prompt via DEV500 for lock conflicts; one external program (DAT506)
  that writes its own message text into the error line.
- **Sharing:** date handling (DAT507, DAT508, DAT506, SGM525), name assembly
  (SST508), and lock handling (DEV500) are shared utility programs; the search
  screens are separate programs (STC654, STC501) called synchronously.
- **Authentication:** absent by design (or by omission) -- the controller has no
  security logic, which differs from every other module in this batch.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.6 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Medium: 635 lines, two EXFMT loops, three subroutines, two positioned SETLL/READ
  scans (active-LA check, clash check), and a two-level nested hours/total
  validation.
- The most intricate logic is the SCRN2 validation block (lines 255-452): the
  Add-mode DO group plus the shared date/hours/clash checks with the multi-condition
  overlap expression.
- Control flow is tag/goto based (START, SCR01, RETRY, SCR02, END), typical of OPM
  RPG III. Two DO groups (the Cmd04 handler at line 100 and the Roll-Up handler at
  line 131) are closed with the END opcode instead of ENDDO -- OPM accepts both
  forms for DO groups; there is no functional difference.
- DAT507 date conversion is called 20 times across the program; dates are passed
  between screen (DMY) and storage (YMD) representations at every boundary.

### 23.2 Notable Patterns

- **No-auth controller:** STC653CL contains no security logic at all; the audit user
  number is derived at program start from the MENUPRF chain by the OS user ID
  (zero when not found). This is the outlier in the module family, where the
  standard pattern is RTVUSRPRF + SGM580 in the controller.
- **Command-key mapping (CHGINPDFT):** the display file declares CHGINPDFT, which
  maps command function CFnn to the K indicator at letter position nn (CF01=KA,
  CF02=KB, CF03=KC, CF04=KD, CF05=KE, CF06=KF, CF07=KG, CF08=KH, CF09=KI, ...,
  CF24=KY, CF25=KZ). Under this mapping every handler in the program matches its
  declared CF function exactly: Cmd01=KA/CF01, Cmd03=KC/CF03, Cmd04=KD/CF04,
  Cmd05=KE/CF05, Cmd07=KG/CF07, Cmd09=KI/CF09, Cmd24=KY/CF24. There is no
  key/indicator mismatch in this module.
- **Double date validation:** each date field is checked twice -- SGM525 for
  calendar validity (message from the ERR table) and DAT506 for the allowed year
  range (message written directly into the error line by DAT506).
- **Mode encoding via indicator 51:** one indicator drives Add vs update mode in the
  DSPF (field protection, key availability, audit block visibility) and in the RPG
  (Add-mode-only validation group, save branch selection).
- **Foreground listing:** Cmd05 calls the listing controller synchronously instead
  of submitting via SBMPGM, so the user waits for the report.
- **Search cancel re-prompts:** both search handlers are wrapped in DO/ENDDO loops,
  so cancelling a search re-opens the search screen rather than returning to the
  entry screen.
- **Redundant indicator clear after WRITER:** the Add save path executes SETOF 51
  after the write (line 506); the following EXSR INTDTL and GOTO START (which runs
  SETOF 51 again) clear it regardless, so the explicit clear is redundant.
- **Defensive save branch:** the Cmd07 save re-chains the record and branches on
  found + Add-mode flag; the only non-writing combination (not found + update mode,
  a narrow delete race) results in no write and a clean return to SCRN1.

### 23.3 Missing Documentation

- STCLAP physical file definition not staged; key definitions and full layout
  inferred from program usage only.
- STC655CL source not staged; listing contents cannot be confirmed.
- The RPG comment at line 235 says "Cmd 02 = Search Teacher#" for the SCRN2 search
  handler, but the display file labels that key 'Cmd 04 = Srch Tchr' (CF04 under
  indicator 51). The display file label is what the user sees; the comment is stale.
- The parameter is named ZLTAED (line 28) while the storage field is ZTLAED -- a
  one-letter naming inconsistency between the caller interface and the program's
  working field (the controller always passes zero, so the two names never appear
  side by side in a way that changes behaviour).
- The purpose of the 'M' flag passed to STC654 is confirmed from STC654's parameter
  comment ('M'-Mtd, 'I'-Enq): it selects maintenance-mode search as opposed to
  enquiry-mode search. STC564 (the modification's namesake) is not called by
  STC653.

### 23.4 Commented-out / Removed Code

No functional code is commented out in the staged source. There are no column-7
comment markers that disable an otherwise-active statement, and no removed-code
blocks (unlike the Teacher Contract module, whose delete function was commented out
in 2011 -- here the delete function is fully active).

Sequence-area residue (no effect on compilation):

- Line 79 carries the modification stamp "13072" (13/07/12) in the leading
  sequence-number area (columns 1-5) of the line `PARM 'M' QFLG 1`. In OPM
  fixed-format RPG the sequence-number area is ignored by the compiler; a line is a
  comment only when column 7 holds a star (or dash). Column 7 is blank on this
  line, so it is ACTIVE code -- the third parameter of the STC654 call added by the
  13/07/12 modification ("Add parameter for STC564"). The stamp is residue of the
  edit convention and should be cleaned up in any modernisation; it has no effect
  on behaviour.
- Lines 115, 224, and 229 begin with one or two leading spaces before a C* comment
  marker; these are plain comment lines (no operation) with an irregular leading
  gap and carry no code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCLAP | Update (UF, K, A) | Not found (definition) | Primary entity; written and deleted directly; file definition not staged |
| STCMST | Read (IF, K) | Available (staged .pf) | Teacher validation, name, joined/quit dates |
| SCHUSR | Read (IF, K) | Available (staged .pf) | Audit user names |
| MENUPRF | Read (IF, K) | Available (staged .pf) | Audit user number at start-up |
| MENUCTL | Read (IF) | Available (CTLSRC; staged .pf) | Screen header text |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC653 | This module | This module |
| STC654 | LA search (Cmd03, 'M' maintenance flag) | Available (SCSRC, staged in own folder) |
| STC501 | Teacher search (Cmd04, both screens) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC655CL | Foreground listing (Cmd05) | Not found |
| DEV500 | Lock identification / quit-retry prompt | Available (CTLSRC) |
| SST508 | Name assembly | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub) |
| SGM525 | Calendar date validation | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT506 | Year-range date check | Available (staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC) |

Note: SGM580 (Available, SCSRC) is not called -- this module has no authentication
gate. STC564 (Available, SCSRC, staged in own folder) is not called directly; it is
the context of the 'M' flag passed to STC654.

### A.3 Display Files

| File | Availability |
|---|---|
| STC653FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC653) | -- |

The print path calls STC655CL in the foreground; any printer file used is inside
STC655CL (Not found).

### A.5 Summary

5 database files (4 available, 1 not found: STCLAP definition). 10 programs in the
call map (9 available, 1 not found: STC655CL; plus this module). 1 display file
(staged). 0 printer files in the module.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC653CL.CLP | 10 | 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653CL.CLP |
| STC653.RPG | 635 | 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653.RPG |
| STC653FM.DSPF | 183 | 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653FM.DSPF |
| STC654.RPG / STC654FM.DSPF / STC654CL.CLP (reference) | staged | 01_SOURCE_FILE\STC654_Teacher_Letter_Of_Appointment_Enquiry\ |
| STCMST.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUPRF.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT508.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT506.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| SGM525.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S301_S350_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC653CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| STC653 | Main program (parms: zero teacher number, zero effective date) | This module |

### D.2 STC653 (33 active external calls, 10 distinct programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Current date with century (initialisation) | 41 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (initialisation x2, Cmd03 pick, browse x2, SCRN1 validation, SCRN2 add effective date, end date, signed date, update save x2, add save x3, LDHDR x4, RTRTCH x2) | 46, 54, 83, 125, 142, 174, 302, 357, 394, 460, 465, 482, 487, 492, 523, 530, 541, 552, 604, 610 | Available (CTLSRC) |
| STC654 | LA search (Cmd03, with 'M' maintenance flag) | 76 | Available (SCSRC, staged in own folder) |
| STC501 | Teacher search (Cmd04 SCRN1, Cmd04 SCRN2 Add mode) | 94, 238 | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC655CL | Foreground listing (Cmd05) | 112 | Not found |
| DEV500 | Lock check (RETRY) | 203 | Available (CTLSRC) |
| SGM525 | Calendar date validation (effective, end, signed dates) | 284, 339, 376 | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date check (effective, end, signed dates) | 294, 349, 386 | Available (staged in _SUBPROGRAMS) |
| SST508 | Teacher display-name assembly (RTRTCH) | 597 | Available (SCSRC, staged in _SUBPROGRAMS) |

### D.3 Summary Statistics

- Total CALL sites in STC653: 33 (all active; 10 distinct programs).
- Total database files opened: 5 (1 update: STCLAP; 4 read-only).
- Total subroutines: 3 (LDHDR, INTDTL, RTRTCH).
- Error messages assigned: 17 of 17 declared.
- Write operations: UPDATR STCLAP (1 site), WRITER STCLAP (1 site), DELET STCLAP
  (1 site, Cmd24).

---

*End of STC653 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC653CL.CLP, STC653.RPG, STC653FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*

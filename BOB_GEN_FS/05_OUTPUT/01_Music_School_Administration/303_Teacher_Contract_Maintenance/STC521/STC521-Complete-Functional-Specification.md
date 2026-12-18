# STC521 -- Teacher Contract Maintenance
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

The Teacher Contract Maintenance module (STC521) maintains the contract records of
teachers. Each record registers that a teacher holds a contract of a given single-
character type, from a start date and (optionally) to an end date, with full creation
and update audit details.

The module is a two green-screen module: a quick-entry/browse screen (SCRN1) and a
full maintenance screen (SCRN2). Unlike the other modules in this batch, STC521
performs its own writes: it inserts and updates the Teacher Contract file (STCCNT)
directly, and when a contract end date is set it also closes the teacher's covering
fixed-pay records in STCPYH.

Key business controls enforced by this module:

- one active (open-ended) contract per teacher per contract type;
- no overlapping contract periods for the same teacher and type;
- the teacher, type, and start date of an existing contract cannot be changed (only
  the end date);
- expired contracts (end date before today) are read-only;
- deletion is not allowed (removed 16 Sept 2011);
- a record-in-use check (DEV500) protects against concurrent edits.

The module targets the OPM (Open Production Library) compilation environment on IBM i
(AS/400) and uses classic fixed-format RPG III with command-key driven processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC521CL.CLP | CL controller (auth and launch) | 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521CL.CLP |
| STC521.RPG | Main RPG program (688 lines) | 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521.RPG |
| STC521FM.DSPF | Display file (SCRN1, SCRN2) | 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521FM.DSPF |
| STC524.RPG / STC524FM.DSPF / STC524CL.CLP | Contract search program (Cmd03 target, reference) | 01_SOURCE_FILE\STC524_Teacher_Contract_Enquiry\ |
| STCMST.pf | Teacher Master layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| TBLFLD.pf | Reference Table layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf |
| SCHUSR.pf | School User layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT508.rpg | Current-date-with-century utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| SGM525.rpg | Date validation program (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |

### 1.2 Scope

**In scope:** everything done by STC521CL and STC521 with the staged sources, including
both screen loops, the validation chains, the record-in-use retry loop, the direct
writes to STCCNT and STCPYH, the batch print submission, and the browse behaviour.

**Out of scope (source not staged, marked Not found in Appendix A):** the listing
program STC523 (Cmd05 print target), and the physical file definitions of STCCNT and
STCPYH themselves.

---

## 2. Program Overview

### 2.1 STC521CL -- CL Controller

The controller performs the entry security check and launches the main program:

1. Retrieves the current IBM i user profile (RTVUSRPRF).
2. Calls the shared School User authentication program SGM580 with minimum access
   level 1 and the program name 'STC521'.
3. If the check returns anything other than 'OK', the program ends immediately and
   silently (no message).
4. If authorised, it calls STC521 passing the internal school user number (&INNBR).

Called programs: SGM580, STC521.

### 2.2 STC521 -- Teacher Contract Maintenance RPG

A fixed-format OPM RPG program (688 lines staged). Main characteristics:

- Opens the work-station display file STC521FM and the database files MENUCTL (system
  header), STCCNT (teacher contracts, UPDATE allowed, the A option), STCPYH (teacher
  fixed pay, UPDATE allowed -- added by modification 171122), STCMST (teacher master),
  TBLFLD (reference table), and SCHUSR (school user). The four IF files are opened for
  input only.
- Accepts one parameter: the internal school user number (5 digits).
- Initialises the entry fields, builds the two key lists (CTRKEY: teacher + type +
  start date; CTRKY2: teacher + type, added by modification 090221), reads the system
  control record, obtains the current date with century via DAT508 (the former DATE10
  call is commented out) and converts it to year-month-day into WSYSDT via DAT507.
- Runs two EXFMT loops: SCRN1 (entry/browse) under tag START, and SCRN2
  (maintenance) under tag START2.
- Contains 5 subroutines: ASSIGN (load a record into the maintenance screen), INITVA
  (clear the maintenance screen), RTRTCH (teacher name), RTRCTR (contract type
  description), RTRFLD (contract type lookup with '?' pick-list).
- Contains a compile-time error message table with 15 elements; 12 messages are
  assigned (see Section 17).
- Writes STCCNT (UPDATR/WRITER) and STCPYH (UPDATR) directly. No COMMIT statements
  appear in the staged source.

### 2.3 STC521FM -- Display File

Two record formats on a 24 x 80 form.

**SCRN1 (entry and browse):**

- Command keys declared: CF01, CF03, CF04, CF05, CF07, CF09; KEEP; ROLLUP(88) /
  ROLLDOWN(89); MSGLOC(24).
- Header: 'STC521-1' (2,2), centred system name from System Control (1,18), title
  "Maintain Teacher Contract" (2,18), current date SCDATE (1,71, DD/MM/YYYY display)
  and time (2,71).
- Input fields: Teacher Number TCHNUM (8,32, 5-digit zero-edited numeric), Contract
  Type CTRTYP (10,32, 1 character), Contract Start Date STRDTE (12,32, 8-digit numeric
  displayed day/month/year). A red '?' hint at (10,34).
- Output fields: Teacher Name TCHNAM (8,38, 40 chars, blue), Contract Description
  CTRDSC (10,36, 35 chars, pink), error message ERROR (19,11, 60 chars, red).
- On-screen labels: 'Cmd 01 = Return' (22,2), 'Cmd 03 = Srch Tchr Contract' (22,27),
  'Cmd 04 = Srch Tchr' (22,62), 'Cmd 05 = Print' (23,2), 'Cmd 07 = Accept' (23,27,
  red), 'Cmd 09 = Add' (23,62, red), 'Roll keys To Page' (24,62, green).
- Field-highlight indicators: 21 on Teacher Number, 22 on Contract Type, 23 on
  Contract Start Date (all reverse-video plus protection).

**SCRN2 (maintenance):**

- Command keys declared: CF01; CF02 under N33 (Add mode only); CF07 under N34 (hidden
  when read-only); KEEP.
- Header: 'STC521-2' (2,2), same system name and title as SCRN1, date SCDATE (1,71)
  and time (2,71).
- Input fields: Teacher Number TCHNUM (5,33, 5-digit numeric), Contract Type CTRTYP
  (7,33, 1 character, red '?' hint at 7,35), Contract Start Date STRDTE (9,33),
  Contract Expired Date ENDDTE (11,33, optional).
- Output fields: Teacher Name TCHNAM (5,39, 40 chars, blue), Contract Description
  CTRDSC (7,37, 35 chars, pink), Created By CREID (13,33, green) / CRENAM (13,39,
  pink) / CREDTE (14,33) / CRETIM (14,44), Updated By UPDID (16,33) / UPDNAM (16,39,
  pink) / UPDDTE (17,33) / UPDTIM (17,44), error message ERROR (20,11, 60 chars,
  red).
- On-screen labels: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Srch Tchr' (22,32, dimmed
  when indicator 33 is set), 'Cmd 07 = Accept' (22,65, red; dimmed when indicator 34
  is set).
- Field-highlight indicators: 21 on Teacher Number, 22 on Contract Type, 23 on
  Contract Start Date, 24 on Contract Expired Date (reverse-video plus protection).
- Protection indicators: 33 protects TCHNUM, CTRTYP, and STRDTE (update mode); 34
  protects ENDDTE and hides Cmd07 (expired read-only mode).

---

## 3. Functional Specification

### 3.1 STC521CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i
user profile and calls SGM580 (School User check, minimum level 1, program name
'STC521'). If the returned code is not 'OK', the program ends without any message.
Otherwise STC521 is launched with the internal school user number.

Business effect: only registered school users at level 1 or higher ever see the
screen; everyone else is returned to the menu silently.

### 3.2 STC521 -- Mainline Initialisation (before the loops)

Before the first screen appears, the program:

1. Accepts the internal user number (INNUMB) and zeroes the Teacher Number.
2. Builds the key list CTRKY2 (Teacher Number + Contract Type; modification 090221)
   used by the duplicate/overlap scan.
3. Reads the system control record for the screen header text.
4. Calls DAT508 to obtain the current date with century (DDMMYYYY in SCDATE); the
   earlier DATE10 call is commented out (modification 050521).
5. Calls DAT507 to convert SCDATE from day-month-year to year-month-day, stored in
   WSYSDT (used later for the expired/read-only test).
6. Reads the current time (TTIME) and blanks the add flag.

### 3.3 STC521 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Exit | Ends the program normally. |
| Cmd03 (Srch Tchr Contract, CF03) | Contract search | Opens STC524 with the current teacher, contract type, and start date. On cancel (no teacher returned): the entry screen re-displays. On pick: the picked start date is converted to year-month-day and processing goes to the RETRY lock check, then to the maintenance screen in update mode. |
| Cmd04 (Srch Tchr, CF04) | Teacher search | Opens STC501 with the Teacher Number. On cancel: the entry screen re-displays. On pick: the Teacher Number is filled and normal validation continues. |
| Cmd05 (Print, CF05) | Batch listing | Submits the listing program STC523 to batch via SBMPGM, then returns to the entry screen. |
| Cmd07 (Accept, CF07) | Validate and continue | Runs the entry validation chain (Section 3.4); on success moves to the maintenance screen (SCRN2) in update mode. |
| Cmd09 (Add, CF09) | New contract | Sets the add flag to 'A', clears the Teacher Number and Contract Type, and opens the maintenance screen in Add mode (blank fields). |
| Roll-Up / Roll-Down | Browse | Pages through contracts with wrap-around (Section 3.6). |
| Enter (no key) | Validate only | Runs the same validation chain as Cmd07 but returns to the entry screen without moving to maintenance. |

Before every screen pass, the program blanks indicators 21-24 and clears the error
message line.

### 3.4 STC521 -- SCRN1 Entry Validation Chain (Enter / Cmd07)

The following checks run in strict order. Any failure shows the corresponding message
on row 19, highlights the field at fault, and returns to SCRN1.

1. **Teacher Number not zero** -- else "Teacher Number cannot be zero !" (the teacher
   name is also blanked).
2. **Teacher exists** -- the Teacher Number is looked up in the Teacher Master; the
   name is assembled via SST508. (A missing teacher is caught by the contract
   existence check below; the name is simply blank if the teacher is unknown.)
3. **Contract Type not blank** -- else "Contract Type cannot be blank !" (the
   description is blanked).
4. **Contract Type exists** -- looked up in the Reference Table ('STNCNT'); if the
   type field contains '?' the pick-list popups (TBLF03/TBLF04) are offered first. If
   the description ends up blank: "Contract Type not exist, please check !".
5. **Contract exists for the key** -- the start date is converted from
   day/month/year to year-month-day, and the contract is looked up by the 3-part key
   (teacher + type + start date). If not found: "Teacher Contract record not exist,
   please check !".

After all checks pass: if plain Enter was pressed, the program returns to SCRN1
(nothing is saved). If a command key (Cmd07) was pressed, processing moves to SCRN2
(tag START2) -- no lock check on this path (the record fields are already loaded by
the chain).

### 3.5 STC521 -- SCRN2 Maintenance Screen

**Entry.** SCRN2 is reached two ways:

- **Update mode:** from SCRN1 Cmd07 (record loaded by the entry chain) or from a
  Cmd03 search pick (record re-chained at RETRY, then loaded via ASSIGN). The add flag
  is blank; indicators 33 and 34 are set (33 protects teacher/type/start date; 34 is
  then cleared unless the contract has expired).
- **Add mode:** from SCRN1 Cmd09. The add flag is 'A', indicators 33 and 34 are
  cleared, and INITVA clears all maintenance fields. Teacher, type, start date (and
  Cmd02 teacher search) are editable.

**SCRN2 command keys:**

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Back | Blanks the add flag and returns to SCRN1. |
| Cmd02 (Srch Tchr, CF02, Add mode only) | Teacher search | Opens STC501; on pick the Teacher Number is filled, on cancel the screen re-displays. |
| Cmd07 (Accept, CF07, hidden when read-only) | Validate and save | Runs the maintenance validation chain (Section 3.6) and the final save (Section 3.7). |
| Enter (no key) | Validate only | Runs the maintenance validation chain; nothing is saved. |
| Delete (former Cmd09/F24) | -- | Removed 16 Sept 2011; the handler is entirely commented out (Section 23.4). |

**Read-only mode.** When ASSIGN loads a contract whose end date is earlier than today
(modification 050521), indicators 33 and 34 are set: the Cmd07 key is hidden, the
expired date field is protected, and the entire maintenance validation chain (which
runs "if indicator 34 is NOT set") is skipped. Only Cmd01 and the roll keys remain
effective.

### 3.6 STC521 -- SCRN2 Maintenance Validation Chain (Enter / Cmd07)

Runs under the guard "indicator 34 not set" (i.e. skipped for read-only records). Any
failure shows the message on row 20, highlights the field, and returns to SCRN2.

1. **Teacher Number not zero** -- else "Teacher Number cannot be zero !".
2. **Teacher exists** -- looked up in the Teacher Master; if the resolved name is
   blank: "Teacher Number not exist, please check !".
3. **Contract Type not blank** -- else "Contract Type cannot be blank !".
4. **Contract Type exists** -- via the Reference Table; if the description is blank:
   "Contract Type not exist, please check !".
5. **Start Date present** -- else "Contract Start Date must not be blank !".
6. **Start Date valid** -- shared calendar check (SGM525); if invalid: "Invalid Date
   input, please check !".
7. **Expired date checks** (only when the expired date is entered):
   - Calendar check: the program passes the START date to SGM525 (not the expired
     date) -- see Known Gaps; on failure: "Invalid Date input, please check !".
   - Order check: expired date (year-month-day) earlier than start date: "Expired
     Date must be equal or later than Start Date !".
8. **No active duplicate (Add mode only)** -- the file is positioned by teacher +
   contract type (CTRKY2) and scanned; if any existing contract of this teacher and
   type has no end date, the add is rejected: "Teacher Contract is active. Not allow
   to add new rec."
9. **No period overlap** -- for each existing contract of this teacher and type whose
   start date differs from the screen start date, the screen period (start to end) is
   compared with the stored period using a three-condition overlap test (screen start
   inside stored period, screen end inside stored period, or screen period covering
   the stored period). Any overlap is rejected: "Teacher Contract clashes with
   existing record."

After all checks pass: if plain Enter was pressed, the screen re-displays (nothing
saved). If Cmd07 was pressed, processing continues to the save (Section 3.7).

### 3.7 STC521 -- Final Save (Cmd07 on SCRN2)

The save re-looks-up the contract by the 3-part key (teacher + type + start date,
year-month-day):

- **Found, and the operation is an Add:** rejected with "Teacher Contract record
  already eixts, <ADD> is not allowed!" (spelling as in source).
- **Found, and the operation is an update:** the start and expired dates (converted
  to year-month-day), the update date (from SCDATE), update time, and updating user
  are written with UPDATR. Then, if the expired date changed (compared with the
  previously loaded value XTNEDT, modification 171122) and is not blank, the fixed-
  pay close-out runs (Section 3.8).
- **Not found:** a new record is written with WRITER: teacher number, contract type,
  start and expired dates (year-month-day), and both creation and update audit fields
  stamped with the current user number, date, and time.

After the save (or rejection-free path) the maintenance screen is cleared (INITVA),
the add flag is blanked, and the program returns to SCRN1.

Edge case: because the not-found branch always writes, a Cmd07 update in which the
record is deleted between the entry validation and the final save would silently
re-create the record. This is a narrow concurrency race; see Technical Observations
23.2.

### 3.8 STC521 -- Fixed-Pay Close-Out (STCPYH update)

Executed in the update path of the final save when the expired date changed and is
not blank (modifications 171122 and 21084):

1. The fixed-pay file is positioned by the teacher number (SETLL).
2. Each pay record is read in sequence. A pay record with a blank end date is
   treated as open-ended (equivalent to 99999999).
3. If the new contract end date falls within the pay period (end date <= pay end
   date AND end date >= pay start date), the pay record is closed: its end date is
   set to the contract end date, and its update audit fields (time, date, user) are
   refreshed with UPDATR.
4. The scan continues through all of the teacher's pay records.

Note: the conditional selecting the pay record has two branches that perform the
identical assignment (see Technical Observations 23.2), so the effective rule is that
every covering pay period is closed at the new end date.

### 3.9 STC521 -- Record-in-Use Check (RETRY)

Reached from a Cmd03 search pick:

1. The contract is re-chained by the 3-part key.
2. **Locked (another user has it open):** the shared lock-identification program
   DEV500 is called (program 'STC521', file 'STCCNT', with the warning message
   "Determine who is using TEACHER Contract.  press Cmd 05." and a response field).
   If the user answers "end" (CMDKEY '1'), the program exits. Otherwise the check is
   repeated in a loop until the record is free or the user quits.
3. **Not found:** "Teacher Contract record not exist, please check !" and return to
   SCRN1.
4. **Found:** processing continues to NEXTRC, which loads the record into the
   maintenance screen (ASSIGN) in update mode.

### 3.10 STC521 -- Roll-Key Browse (SCRN1)

- **Roll-Up (forward):** positions at the first contract record and reads forward.
- **Roll-Down (backward):** positions at the last contract record and reads backward.
- If the sequence runs past the end (forward) or the beginning (backward), the list
  wraps: the program repositions to the start (SETLL at the lowest teacher number) or
  the end (SETGT at the highest value) and reads again.
- For each record found, the screen shows: Teacher Number, Contract Type, the start
  date converted from year-month-day to day/month/year (DAT507), the teacher name
  (SST508 via Teacher Master), and the contract description (Reference Table).
- Missing references during browse are tolerated: the corresponding name field is
  left blank and no error is shown.

### 3.11 STC521 -- Subroutines

| Subroutine | Purpose |
|---|---|
| ASSIGN | Loads a browsed/selected record into SCRN2: resolves teacher name and contract description, converts start/end dates to day/month/year, remembers the old end date (XTNEDT), applies the expired read-only test (indicators 33/34), loads the audit fields and resolves the creating/updating user names via the School User file (blank if the user no longer exists). |
| INITVA | Clears all SCRN2 fields (teacher, type, description, dates, audit lines, indicators 21-24, error). |
| RTRTCH | Looks up the teacher by Teacher Number; if found, assembles the 40-character display name from the three name parts via SST508; if not found, blanks the name. |
| RTRCTR | Looks up the contract type in the Reference Table ('STNCNT'); if found, loads the description; if not found, blanks it. |
| RTRFLD | Looks up the contract type as RTRCTR does; if the type field contains '?', offers the TBLF03 pick-list to choose a type and then the TBLF04 popup for the description. |

---

## 4. Logical Application Structure

```
STC521CL (CL controller)
 |-- SGM580            School User authentication (MINLVL = 1)
 |-- STC521            Main program
      |-- SCRN1        Entry/browse screen (STC521FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd03   Contract search (STC524) -> RETRY -> SCRN2 update mode
      |    |-- Cmd04   Teacher search (STC501) -> fill Teacher Number
      |    |-- Cmd05   Batch print (SBMPGM -> STC523)
      |    |-- Cmd09   Add mode -> SCRN2 blank
      |    |-- Cmd07   Entry validation -> SCRN2 update mode
      |    |-- Enter   Entry validation only
      |    |-- Roll    Browse STCCNT with wrap-around
      |-- SCRN2        Maintenance screen (STC521FM)
      |    |-- Cmd01   Back to SCRN1
      |    |-- Cmd02   Teacher search (Add mode only, STC501)
      |    |-- Cmd07   Maintenance validation -> final save
      |    |-- Enter   Maintenance validation only
      |    |-- (delete removed 16 Sept 2011)
      |-- RETRY        Record-in-use check (DEV500 quit/retry loop)
      |-- Save         UPDATR/WRITER STCCNT + UPDATR STCPYH close-out
      |-- Validation references
      |    |-- STCMST  Teacher Master (existence, name via SST508)
      |    |-- TBLFLD  Contract types ('STNCNT') via TBLF03/TBLF04 popups
      |    |-- SCHUSR  Audit user name resolution
      |    |-- SGM525  Calendar date check
      |-- Utilities
      |    |-- DAT508  Current date with century
      |    |-- DAT507  Date format conversion
      |    |-- SBMPGM  Batch job submission
      |-- Subroutines
           |-- ASSIGN, INITVA, RTRTCH, RTRCTR, RTRFLD
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Teacher Contract Maintenance" from the menu. STC521CL runs the
   SGM580 School User check (minimum level 1). On failure the program ends silently.
2. SCRN1 opens. The user may: exit (Cmd01); print (Cmd05, batch); start a new
   contract (Cmd09); search a contract (Cmd03, STC524) or a teacher (Cmd04, STC501);
   browse (roll keys); or key in teacher + contract type + start date and press Enter
   (validate only) or Cmd07 (validate and continue).
3. On Cmd07 at SCRN1 the entry validation chain runs and the contract must exist for
   teacher + type + start date. On success SCRN2 opens in update mode with the full
   record and audit lines. A Cmd03 pick goes through the RETRY lock check (DEV500
   quit/retry loop) and then opens SCRN2 in update mode.
4. On SCRN2, if the contract has already expired it is read-only (Cmd07 hidden, no
   validation). Otherwise the user may change the expired date and press Cmd07. The
   maintenance validation chain (including the no-active-duplicate and no-overlap
   scans) runs, then the final save re-looks-up the record: Add + exists is rejected;
   an update is written (with the fixed-pay close-out when the end date changed); a
   missing record is created.
5. After the save the maintenance screen is cleared and SCRN1 is re-displayed.
   Browsing loads records sequentially with wrap at both ends and best-effort name
   resolution.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Contract Maintenance] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1: entry screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Submit STC523 listing to batch via SBMPGM] --> D
    E -- Cmd09 Add --> H[Add mode: clear fields, open SCRN2 blank]
    E -- Cmd03 Srch Tchr Contract --> I[Open contract search STC524] --> I2{Contract picked?}
    I2 -- no --> D
    I2 -- yes --> L
    E -- Cmd04 Srch Tchr --> I3[Open teacher search STC501] --> I4{Teacher picked?}
    I4 -- no --> D
    I4 -- yes --> J
    E -- Roll keys --> K[Page through contracts with wrap, refresh names and dates] --> D
    E -- Enter or Cmd07 --> J{Teacher, type, start date valid?}
    J -- no --> M[Error message, stay on SCRN1] --> D
    J -- yes --> N{Contract exists for teacher + type + start date?}
    N -- no --> O[Error: record not exist, stay on SCRN1] --> D
    N -- yes --> P[SCRN2: maintenance screen in update mode]
    L -- yes --> P
    E2{SCRN2: contract expired already?} --> P
    P --> E2
    E2 -- yes, read-only --> R1[Cmd07 hidden; only back or browse] --> D
    E2 -- no --> Q{User action on SCRN2}
    Q -- Cmd01 Return --> D
    Q -- Cmd02 Srch Tchr (Add mode only) --> R[Teacher search STC501, fill Teacher Number] --> Q
    Q -- Enter --> S[Maintenance validation; stay on SCRN2] --> Q
    Q -- Cmd07 Accept --> T{Teacher, type, start date valid?}
    T -- no --> U[Error, stay on SCRN2] --> Q
    T -- yes --> W{Expired date before start date?}
    W -- yes --> U
    W -- no --> X{Add while an active contract of same type exists?}
    X -- yes --> U2[Error: contract is active, add not allowed] --> Q
    X -- no --> Y{Periods overlap an existing contract of same type?}
    Y -- yes --> U3[Error: contract clashes with existing record] --> Q
    Y -- no --> Z{Final save: contract record exists?}
    Z -- yes, and it is an Add --> U4[Error: record already exists] --> Q
    Z -- yes, update --> AA[Update contract dates and audit; close covering fixed-pay records if end date changed] --> AB[Clear screen, return to SCRN1]
    Z -- no --> AC[Write new contract with audit fields] --> AB
```

(The I2 yes branch reaches the RETRY lock check before SCRN2; the diagram shows the
lock check on the Cmd03 path: L = "record locked by another user?" with DEV500
quit/retry -- quit ends the program, retry re-checks.)

---

## 6. Decision Logic

### 6.1 Enter vs Cmd07 (both screens)

Both keys run the identical validation chain for their screen. Plain Enter re-displays
the same screen after validation (nothing saved); Cmd07 falls through to the next
step -- moving to SCRN2 on SCRN1, or the final save on SCRN2.

### 6.2 Add mode vs Update mode

- Cmd09 at SCRN1 sets the add flag to 'A' and opens SCRN2 blank (INITVA) with
  indicators 33/34 cleared: teacher, type, and start date are editable and Cmd02
  (teacher search) is available.
- SCRN1 Cmd07 and a Cmd03 pick load the record via the chain/ASSIGN with the add flag
  blank and indicator 33 set: teacher, type, and start date are protected; only the
  expired date can be changed.
- The add flag also gates the "no active duplicate" check (Add mode only) and the
  "record already exists" rejection (final save only).

### 6.3 Record In Use (DEV500 loop)

On a Cmd03 pick, the re-chain at RETRY can find the record locked by another user.
DEV500 is called and returns a choice: '1' ends the program; anything else repeats
the chain (loop). A not-found result at this point raises the "record not exist"
error.

### 6.4 Active-duplicate and Overlap Checks

The scan is positioned by teacher + contract type (CTRKY2) and reads all matching
records:

- A scanned record with a blank end date while adding a new contract rejects the add
  (one ongoing contract per type).
- A scanned record with a different start date is compared with the screen period
  using the three-condition overlap test; any overlap rejects the save. A scanned
  record with the same start date is the record itself (update case) and is skipped.

### 6.5 Expired vs Active Contract (read-only test)

In ASSIGN, if the loaded contract's end date is earlier than today (WSYSDT) and not
blank, indicators 33 and 34 are set: the record becomes read-only (Cmd07 hidden,
expired date protected, validation chain skipped). This test was added by
modification 050521 ("If not active, not allow mtd").

### 6.6 Fixed-Pay Close-Out Condition

After an update, if the new end date differs from the previously loaded end date
(XTNEDT) and is not blank, the STCPYH scan runs; every pay period of the teacher
covering the new end date (pay start <= end date <= pay end, with a blank pay end
treated as 99999999) is closed at the new end date with fresh audit fields.

---

## 7. State Transitions

The module has one working flag (the add flag), two screens, and two mode indicators
(33, 34).

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | SCRN1; no record loaded; entry fields empty | Program start; after every save; after every validation failure; Cmd03 cancel; Cmd04 cancel | Any user action |
| Browsed record (SCRN1) | A contract is loaded on the entry screen | Roll key | Any user action |
| Add mode (SCRN2) | SCRN2; add flag 'A'; indicators 33/34 off; teacher/type/start editable | Cmd09 at SCRN1 | Cmd01 back (flag blanked); save completes, fields cleared |
| Update mode (SCRN2) | SCRN2; add flag blank; indicator 33 on (teacher/type/start protected); indicator 34 off | SCRN1 Cmd07; Cmd03 pick via RETRY | Cmd01 back; save completes, fields cleared |
| Read-only (SCRN2) | SCRN2; indicators 33 and 34 on; contract expired; Cmd07 hidden | ASSIGN detects end date before today | Cmd01 back (only exit path) |
| Lock prompt | DEV500 asking who is using the record and whether to quit or retry | RETRY chain finds the record locked | User quits (program ends) or retries (record free -> update mode) |
| Program ended | Return to menu | Cmd01; SGM580 failure in controller; DEV500 quit choice | -- |

Screen state note: after any failed validation the fields remain as entered so the
user can correct and retry; after a successful save all maintenance fields are
cleared and SCRN1 is re-displayed.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL
controller (STC521CL) retrieves the IBM i user profile and calls SGM580 before
launching STC521; on failure the program ends silently with no message.

Source: STC521CL.CLP lines 20-29.

### BR-002: Access Level Minimum of 1 Required

The required School User access level is fixed at 1 in STC521CL (hardcoded; a code
change and recompile are needed to modify it).

Source: STC521CL.CLP line 6.

### BR-003: Two-Screen Workflow -- Quick Entry First, Maintenance Second

Contract maintenance is a two-step process: SCRN1 captures teacher, contract type,
and start date (and browses existing records); SCRN2 shows the full record with audit
lines and performs the final save. Plain Enter on either screen only validates.

Source: STC521.RPG lines 169-221 (SCRN1) and 265-416 (SCRN2).

### BR-004: Teacher, Contract Type, and Start Date Are Locked Once a Contract Exists

In update mode the teacher, type, and start date fields are protected (indicator 33);
only the expired date can be changed. In Add mode all three are editable.

Source: STC521FM.DSPF lines 124, 162, 168; STC521.RPG lines 256-263.

### BR-005: Teacher Number Is Mandatory and Must Exist

On both screens the Teacher Number must be non-zero and must exist in the Teacher
Master; the display name is resolved from the three name parts.

Source: STC521.RPG lines 169-174, 303-317; subroutine RTRTCH lines 612-624.

### BR-006: Contract Type Is Mandatory and Must Exist in the Reference Table

The single-character Contract Type must not be blank and must exist in the reference
table ('STNCNT'). The description is shown beside the type; '?' offers the pick-list
popups (TBLF03/TBLF04).

Source: STC521.RPG lines 178-193, 321-334; subroutine RTRFLD lines 650-672.

### BR-007: Contract Start Date Is Mandatory and Must Be a Valid Calendar Date

On the maintenance screen the start date must be present and must pass the shared
calendar-date check (SGM525).

Source: STC521.RPG lines 336-350.

### BR-008: Contract Expired Date Is Optional, Must Not Precede the Start Date

The expired date may be blank (active/open-ended). If entered, it must not be earlier
than the start date. Known defect: the calendar check re-validates the start date
instead of the expired date (wrong parameter passed to SGM525), so calendar-impossible
expired dates are not rejected by the calendar check.

Source: STC521.RPG lines 361-371 (CALL SGM525 PARM STRDTE) and 381-386.

### BR-009: Accepting on the Entry Screen Requires the Contract Record to Already Exist

On SCRN1, after the field checks, the contract is looked up by the 3-part key
(teacher + type + start date); if it does not exist the operation is rejected. New
contracts are created only through Add (Cmd09) or a Cmd03 search pick.

Source: STC521.RPG lines 198-219.

### BR-010: A Contract In Use by Another User Triggers a Lock-Prompt Retry Loop

A Cmd03 pick re-chains the record (RETRY). If locked, DEV500 displays who is using
the record ("Determine who is using TEACHER Contract.  press Cmd 05.") and asks to
quit or retry; quitting ends the program, retrying re-checks in a loop. If the record
has disappeared, the "record not exist" error is shown.

Source: STC521.RPG tag RETRY lines 225-254.

### BR-011: An Active Contract of the Same Type Blocks Adding a New Contract

When adding, all existing contracts of the same teacher and type are scanned; if any
has no end date the add is rejected ("Teacher Contract is active. Not allow to add
new rec."). One ongoing contract per teacher per type.

Source: STC521.RPG lines 391-399.

### BR-012: Overlapping Contract Periods of the Same Type Are Rejected

For each existing contract of the same teacher and type with a different start date,
the screen period is compared with the stored period by a three-condition overlap
test (screen start inside stored period, screen end inside stored period, or screen
period covering stored period). Any overlap rejects the save ("Teacher Contract
clashes with existing record.").

Source: STC521.RPG lines 400-413.

### BR-013: Add Is Rejected If the Contract Record Already Exists

The final save re-looks-up the contract by the 3-part key. If it exists and the
operation is an Add, the save is rejected ("Teacher Contract record already eixts,
<ADD> is not allowed!" -- spelling as in source). If it does not exist, a new record
is written with full creation and update audit fields.

Source: STC521.RPG lines 420-427 and 483-519.

### BR-014: Changing the End Date Closes the Teacher's Fixed-Pay Records

When an update changes the expired date (and the new value is not blank), every
fixed-pay record of the teacher whose pay period covers the new end date (blank pay
end treated as open-ended) is closed at that date with refreshed update audit fields,
in the same operation as the contract update.

Source: STC521.RPG lines 455-478 (modifications 171122, 21084).

### BR-015: Expired Contracts Are Read-Only

When a loaded contract's end date is earlier than today, SCRN2 becomes read-only:
Cmd07 is hidden, the expired date is protected, and the maintenance validation chain
is skipped (guard "if indicator 34 is not set"). Only back and browse remain.

Source: STC521.RPG subroutine ASSIGN lines 552-557; STC521FM.DSPF lines 86, 116, 145, 173; STC521.RPG line 302.

### BR-016: Deletion of Contract Records Is Not Allowed

The delete handler (former Cmd09/F24 on SCRN2) was removed on 16 Sept 2011 ("Do Not
allow DELETION of records") and is entirely commented out in the staged source.
Contracts end by setting the expired date instead.

Source: STC521.RPG header lines 7-9; delete block lines 293-299 (all column-7 comments).

### BR-017: Roll-Up / Roll-Down Browse Wraps at Both Ends

The roll keys page through all contracts sequentially, wrapping from last to first
and from first to last; each record shows teacher number/name, contract type/
description, and the start date in day/month/year.

Source: STC521.RPG lines 127-167.

### BR-018: Print (Cmd05) Submits the Listing Program to Batch

Cmd05 submits the listing program STC523 to the background via SBMPGM; the user
returns to SCRN1 immediately. Contents of the listing: Unable to determine from
source code (STC523 not staged).

Source: STC521.RPG lines 121-125.

### BR-019: Search Functions -- Contract Search to Maintenance, Teacher Search Fills the Number

Cmd03 (SCRN1) opens STC524 with the current teacher/type/start date; cancel re-
displays SCRN1, a pick goes through the RETRY lock check and opens SCRN2 in update
mode (not saved automatically). Cmd04 (SCRN1) and Cmd02 (SCRN2, Add mode only) open
STC501; a pick fills the Teacher Number.

Source: STC521.RPG lines 77-98 (Cmd03, GOTO RETRY at line 95; former GOTO NEXTRC
commented at line 96), 102-108 (Cmd04), 279-287 (Cmd02).

### BR-020: Dates Are Stored as Year-Month-Day Numerics and Displayed as Day/Month/Year

All stored dates are 8-digit year-month-day numerics; the screens show day/month/year.
DAT507 converts on every read/validation/write path. The current date comes from
DAT508 (converted once at start-up into WSYSDT); the earlier DATE10 call is
commented out.

Source: STC521.RPG lines 44-53 and all DAT507 call sites (Section D.2).

### BR-021: Full Audit Trail on Every Record and on Every Write

Each record stores creating and updating user, date, and time; SCRN2 displays the
user names resolved from the School User file (blank if the user no longer exists).
Every write stamps the current user number, date, and time into the update audit
fields (new records also get creation fields).

Source: STC521.RPG lines 443-453, 501-515; subroutine ASSIGN lines 559-584.

### BR-022: Reference Names Are Best-Effort During Browse

On the browse path, missing teacher or contract-type references leave the name
fields blank without an error.

Source: STC521.RPG subroutines RTRTCH (612-624) and RTRCTR (629-644).

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are testable and
traceable to the staged source.

### US-001 | Secure Access to Teacher Contract Maintenance

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Teacher Contract
Maintenance module,
**so that** teacher contract data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users, then only users with a School User
  account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the entry screen (SCRN1)
  opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never
  appears and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Browse Teacher Contract Records

**As a** Teacher Administration user,
**I want to** page through all teacher contract records using the roll keys,
**so that** I can review contracts and note down the details.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press the Roll-Up key: the next contract is loaded showing teacher number
  and name, contract type and description, and start date in DD/MM/YYYY.
- Given I press the Roll-Down key: the previous record is loaded the same way.
- Given I roll past the last record forward: the list wraps to the first record.
- Given I roll past the first record backward: the list wraps to the last record.
- Given a reference record cannot be found while browsing: the corresponding name
  field is left blank and no error is shown.
- Given I press the Return key at any time: the module closes and I return to the
  menu.

**Business Rules Covered:** BR-017, BR-022

### US-005 | Search a Contract or a Teacher

**As a** Teacher Administration user,
**I want to** look up a teacher contract or a teacher from a search screen,
**so that** I can quickly load a record and continue working on it.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd03 (Srch Tchr Contract): the contract enquiry program (STC524)
  opens, pre-filled with the teacher, type, and start date on screen.
- Given I pick a contract: the record goes straight to the maintenance screen (SCRN2)
  in update mode after the lock check; nothing is saved until I press Cmd07.
- Given I cancel the contract search: the entry screen re-displays.
- Given I press Cmd04 (Srch Tchr) on SCRN1, or Cmd02 (Srch Tchr) on SCRN2 in Add
  mode: the teacher search (STC501) opens; a pick fills the Teacher Number.
- Given I cancel the teacher search: the current screen re-displays with the Teacher
  Number unchanged.

**Business Rules Covered:** BR-019, BR-010

### US-003 | Add a New Teacher Contract

**As a** Teacher Administration user,
**I want to** record that a teacher holds a new contract of a given type from a start
date,
**so that** the teacher's contract history is complete.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd09 (Add): the maintenance screen opens in Add mode with empty
  fields; teacher, type, and start date are editable and Cmd02 is available.
- Given I enter a teacher, a valid type, and a valid start date, when I press Cmd07:
  the system checks that the teacher exists, the type exists, the start date is a
  valid calendar date, the teacher has no active contract of the same type, and the
  new period does not overlap any existing contract of the same type.
- Given I leave the expired date blank: the contract is stored as active (open-
  ended).
- Given I enter an expired date: it must be equal to or later than the start date.
- Given all checks pass: a new record is written with creation and update audit
  stamped, the screen clears, and I return to the entry screen.
- Given the teacher has an active contract of the same type: "Teacher Contract is
  active. Not allow to add new rec." is shown and nothing is saved.
- Given the period overlaps an existing contract of the same type: "Teacher Contract
  clashes with existing record." is shown and nothing is saved.
- Given the record already exists when I save: "Teacher Contract record already eixts,
  <ADD> is not allowed!" is shown.

**Business Rules Covered:** BR-003, BR-005, BR-006, BR-007, BR-011, BR-012, BR-013,
BR-020, BR-021

### US-004 | End a Teacher Contract by Changing the Expired Date

**As a** Teacher Administration user,
**I want to** set the expired date of an existing contract,
**so that** the contract ends at the right time and the teacher's fixed pay is closed
out at the same date.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I load an existing contract: the maintenance screen shows the full record
  with creation and update audit lines; teacher, type, and start date are displayed
  but protected.
- Given I enter a new expired date (equal to or later than the start date) and press
  Cmd07: the end date is updated, the update audit is stamped, and I return to the
  entry screen.
- Given I change the expired date: every fixed-pay record of the teacher whose pay
  period covers the new end date is closed at that date with refreshed audit, in the
  same operation.
- Given the contract's expired date is earlier than today: the maintenance screen is
  read-only (Cmd07 hidden, no field editable); I can only go back or browse.
- Given I leave the expired date unchanged: the record is re-saved with a fresh
  update audit stamp and no fixed-pay records are modified.
- Given I press plain Enter instead of Cmd07: the validations run but nothing is
  saved.

**Business Rules Covered:** BR-004, BR-008, BR-010, BR-012, BR-014, BR-015, BR-021

### US-006 | Print the Teacher Contract Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the teacher contracts,
**so that** management can review the contracts on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (STC523 not staged)

**Acceptance Criteria**

- Given I press Cmd05 (Print): the listing program (STC523) is submitted as a
  background batch job.
- Given the job is submitted: I return to the entry screen immediately without
  waiting.
- Given the report runs: its contents and layout are defined in STC523: Unable to
  determine from source code (STC523 not staged).

**Business Rules Covered:** BR-018

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter or Cmd07) | Must not be zero | "Teacher Number cannot be zero !" |
| V-002 | SCRN1 | Contract Type (Enter or Cmd07) | Must not be blank | "Contract Type cannot be blank !" |
| V-003 | SCRN1 | Contract Type (Enter or Cmd07) | Must exist in Reference Table ('STNCNT') | "Contract Type not exist, please check !" |
| V-004 | SCRN1 | Contract (Enter or Cmd07) | Record must exist for teacher + type + start date | "Teacher Contract record not exist, please check !" |
| V-005 | SCRN2 | Teacher Number | Must not be zero | "Teacher Number cannot be zero !" |
| V-006 | SCRN2 | Teacher Number | Must exist in Teacher Master | "Teacher Number not exist, please check !" |
| V-007 | SCRN2 | Contract Type | Must not be blank | "Contract Type cannot be blank !" |
| V-008 | SCRN2 | Contract Type | Must exist in Reference Table | "Contract Type not exist, please check !" |
| V-009 | SCRN2 | Contract Start Date | Must not be blank | "Contract Start Date must not be blank !" |
| V-010 | SCRN2 | Contract Start Date | Must be a valid calendar date (SGM525) | "Invalid Date input, please check !" |
| V-011 | SCRN2 | Contract Expired Date (if entered) | Calendar check is applied to the start date by defect (wrong parameter) | "Invalid Date input, please check !" |
| V-012 | SCRN2 | Contract Expired Date (if entered) | Must be equal to or later than the start date | "Expired Date must be equal or later than Start Date !" |
| V-013 | SCRN2 | Contract (Add mode only) | No active (open-ended) contract of the same type for this teacher | "Teacher Contract is active. Not allow to add new rec." |
| V-014 | SCRN2 | Contract periods | No overlap with existing contracts of the same type for this teacher | "Teacher Contract clashes with existing record." |
| V-015 | SCRN2 | Contract (Add mode only, final save) | Record must not already exist for the 3-part key | "Teacher Contract record already eixts, <ADD> is not allowed!" |

Note: the SCRN2 validations (V-005 to V-014) are skipped entirely for an expired
(read-only) contract (BR-015).

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Contract Entry | The screen data: teacher, contract type, start date, optional expired date, plus the add flag. | Created on the screens; written to STCCNT on save; cleared afterwards. |
| Contract Record | A stored contract in STCCNT, addressed by teacher + type + start date. | Browsed with the roll keys; existence-checked; written directly (add/update). |
| Fixed-Pay Record | A stored pay record in STCPYH for a teacher. | Scanned and closed (end date + audit) when a contract end date is set. |
| Teacher Reference | Teacher number + resolved display name from the Teacher Master. | Resolved on validation and browse. |
| Contract Type Reference | Type character + description from the Reference Table ('STNCNT'), including the '?' pick-list popups. | Resolved on validation and browse. |
| Audit Line | Creating/updating user, name, date, time shown on SCRN2. | Loaded by ASSIGN; names resolved from the School User file. |
| Lock Prompt | The DEV500 who-is-using display and quit/retry choice. | Created at RETRY when the record is locked; ends in quit or retry. |
| Batch Print Request | A submission of the listing program STC523 to the background job queue. | Created on Cmd05; the module does not track its outcome. |

---

## 12. Database Analysis

### 12.1 STCCNT -- Teacher Contract

Opened for update (UF, keyed, A option). No physical file definition is staged: the
full layout is Unable to determine from source code. Fields provable from program
usage: Teacher Number (STCNUM), Contract Type (STNCNT, 1 character), Start Date
(STNSDT, YYYYMMDD), End Date (STNEDT, YYYYMMDD), creation audit (STNCID, STNCDT,
STNCTI), update audit (STNUID, STNUDT, STNUTI). Keys used by this program: the
3-part key (STCNUM, STNCNT, STNSDT) for CHAIN, and the 2-part key (STCNUM, STNCNT)
for the SETLL scan (CTRKY2).

### 12.2 STCPYH -- Teacher Fixed Pay

Opened for update (UF, keyed; added to the file spec by modification 171122). No
physical file definition is staged. Fields provable from program usage: Teacher
Number (STCNUM, SETLL key), Pay Start Date (STYSDT), Pay End Date (STYEDT, blank
treated as open-ended), update audit (STYUID, STYUDT, STYUTI).

### 12.3 STCMST -- Teacher Master

Opened read-only, keyed by Teacher Number (STCNUM). Fields used: the three name parts
(STFNAM 12, STLNAM 16, STONAM 16) passed to SST508 for display-name assembly. Full
layout staged at 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

### 12.4 TBLFLD -- Reference Table

Opened read-only, keyed by Table Name + Table Value (TBLNAM 6, TBLVAL 6). Used with
TBLNAM='STNCNT' to validate contract types and resolve descriptions (TBLDSC 35). The
'?' pick-list (TBLF03) and description popup (TBLF04) are MMSRC programs fed by the
same table. Layout staged at 01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf.

### 12.5 SCHUSR -- School User

Opened read-only, keyed by internal user number. Used to resolve the creating/
updating user names (SCHNAM 40) shown on SCRN2; blank when the user no longer
exists. Layout staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_CONTRACT {
        numeric TeacherNumber FK
        string ContractType FK
        numeric ContractStartDate
        numeric ContractEndDate
        numeric CreatedBy FK
        numeric CreatedDate
        numeric UpdatedBy FK
        numeric UpdatedDate
    }
    TEACHER_FIXED_PAY {
        numeric TeacherNumber FK
        numeric PayStartDate
        numeric PayEndDate
        numeric PayUpdatedBy FK
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    REFERENCE_TABLE {
        string TableName PK
        string TableValue PK
        string TableDescription
    }
    SCHOOL_USER {
        numeric InternalNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_CONTRACT }o--|| TEACHER_MASTER : "held by teacher"
    TEACHER_FIXED_PAY }o--|| TEACHER_MASTER : "paid to teacher"
    TEACHER_CONTRACT ||--o{ TEACHER_FIXED_PAY : "closes covering pay periods when ended"
    TEACHER_CONTRACT }o--|| REFERENCE_TABLE : "contract type defined in table STNCNT"
    TEACHER_CONTRACT }o--o| SCHOOL_USER : "created by"
    TEACHER_CONTRACT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ TEACHER_CONTRACT : "screen header for"
```

(The reference-table lookup is a many-to-one on table name + value; the created/
updated lines both point to the School User store because the record stores internal
user numbers resolved at display time.)

---

## 13. Data Flow

```
User entry (SCRN1)
  |  Teacher Number, Contract Type, Contract Start Date
  v
STC521 entry validation
  |-- read: Teacher Master (name via SST508)
  |-- read: Reference Table (type description; '?' popups TBLF03/TBLF04)
  |-- call: DAT507 (day-month-year to year-month-day)
  |-- read: STCCNT (existence check, 3-part key)
  v
SCRN2 (maintenance screen; ASSIGN loads record + audit, read-only if expired)

User edit (SCRN2): expired date (and teacher/type/start in Add mode)
  v
STC521 maintenance validation
  |-- read: Teacher Master, Reference Table (as above)
  |-- call: SGM525 (start-date validity; expired-date check defective, see BR-008)
  |-- read: STCCNT scan by teacher + type (active-duplicate + overlap checks)
  v
Final save (Cmd07)
  |-- read: STCCNT (final 3-part key chain)
  |-- write: STCCNT (UPDATR update or WRITER new record, audit stamped)
  |-- write: STCPYH (UPDATR close-out when the end date changed)
  v
SCRN1 re-displayed (maintenance fields cleared)

Roll keys --> sequential read of STCCNT --> display fields
Cmd03 --> STC524 (search) --> RETRY (DEV500 lock check) --> SCRN2
Cmd05 --> SBMPGM --> background job running STC523 (listing, not staged)
```

All data written by the module is the validated screen data plus the audit stamps
derived from the authenticated user number, SCDATE, and TIME.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Maintain Teacher Contract, part 1 (STC521FM, record format: SCRN1)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name | Output (System Control) | System branding in header |
| 1,71 | Current date SCDATE (yellow, DD/MM/YYYY) | Output (DAT508) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,18 | Title "Maintain Teacher Contract" | Text | Screen purpose |
| 8,32 | Teacher Number | Input, 5-digit numeric, zero-edited | The teacher to maintain (highlight/protection on indicator 21) |
| 8,38 | Teacher Name | Output, 40 chars, blue | Resolved from Teacher Master via SST508 |
| 10,32 | Contract Type | Input, 1 character | The contract type (highlight/protection on indicator 22) |
| 10,34 | '?' | Text, red | Pick-list hint for the type |
| 10,36 | Contract Description | Output, 35 chars, pink | Resolved from the Reference Table |
| 12,32 | Contract Start Date | Input, 8-digit numeric, DD/MM/YYYY | Contract start (highlight/protection on indicator 23) |
| 19,11 | Error message | Output, 60 chars, red | Validation failures |
| 22,2 | 'Cmd 01 = Return' | Key label | Exit |
| 22,27 | 'Cmd 03 = Srch Tchr Contract' | Key label | Contract search (STC524) |
| 22,62 | 'Cmd 04 = Srch Tchr' | Key label | Teacher search (STC501) |
| 23,2 | 'Cmd 05 = Print' | Key label | Batch listing (STC523) |
| 23,27 | 'Cmd 07 = Accept' (red) | Key label | Validate and move to SCRN2 |
| 23,62 | 'Cmd 09 = Add' (red) | Key label | Start a new contract |
| 24,62 | 'Roll keys To Page' (green) | Text | Browse hint |

### 14.2 SCRN2 -- Maintain Teacher Contract, part 2 (STC521FM, record format: SCRN2)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name | Output (System Control) | System branding in header |
| 1,71 | Current date SCDATE (yellow, DD/MM/YYYY) | Output (DAT508) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,18 | Title "Maintain Teacher Contract" | Text | Screen purpose |
| 5,33 | Teacher Number | Input, 5-digit numeric | Editable in Add mode; protected by indicator 33 in update/read-only mode |
| 5,39 | Teacher Name | Output, 40 chars, blue | Resolved from Teacher Master |
| 7,33 | Contract Type | Input, 1 character | Editable in Add mode; protected by indicator 33 otherwise |
| 7,35 | '?' | Text, red | Pick-list hint for the type |
| 7,37 | Contract Description | Output, 35 chars, pink | Resolved from the Reference Table |
| 9,33 | Contract Start Date | Input, 8-digit numeric, DD/MM/YYYY | Editable in Add mode; protected by indicator 33 otherwise |
| 11,33 | Contract Expired Date | Input, 8-digit numeric, DD/MM/YYYY | The only editable field in update mode; protected by indicator 34 when read-only |
| 13,33 / 13,39 | Created By (user number, green) / Created Name (pink) | Output | Creation audit |
| 14,33 / 14,44 | Created Date / Created Time | Output, DD/MM/YYYY and HH:MM:SS | Creation audit |
| 16,33 / 16,39 | Updated By (user number) / Updated Name (pink) | Output | Update audit |
| 17,33 / 17,44 | Updated Date / Updated Time | Output, DD/MM/YYYY and HH:MM:SS | Update audit |
| 20,11 | Error message | Output, 60 chars, red | Validation failures |
| 22,2 | 'Cmd 01 = Return' | Key label | Back to SCRN1 |
| 22,32 | 'Cmd 02 = Srch Tchr' | Key label | Teacher search; available in Add mode only (dimmed otherwise) |
| 22,65 | 'Cmd 07 = Accept' (red) | Key label | Validate and save; hidden when read-only (indicator 34) |

Field-highlight indicators 21-24 (reverse-video plus protection) point at Teacher
Number, Contract Type, Start Date, and Expired Date respectively, and are reset at
the start of every screen pass.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| Teacher Contract Listing | Cmd05 on SCRN1 | Background batch job via SBMPGM (program STC523) | Unable to determine from source code (STC523 not staged) |

The module does not wait for or confirm completion of the report; the user returns to
the entry screen immediately after submission.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC521CL | School User authentication gate (minimum level 1) | Available (SCSRC) |
| STC521 | STC521CL | Main program launch with user number | This module |
| STC524 | STC521 (Cmd03) | Teacher contract enquiry/search (parms: teacher, type, start date; returns the picked values) | Available (SCSRC, staged in own folder) |
| STC501 | STC521 (Cmd04, Cmd02) | Teacher search popup | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC523 | STC521 (via SBMPGM, Cmd05) | Teacher contract listing | Not found |
| DEV500 | STC521 (RETRY) | Record-in-use lock identification and quit/retry prompt | Available (CTLSRC) |
| SST508 | STC521 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub, interface per README) |
| TBLF03 | STC521 (RTRFLD) | Reference-table pick-list popup ('?' on Contract Type) | Available (MMSRC) |
| TBLF04 | STC521 (RTRFLD) | Reference-table description popup ('?' on Contract Type) | Available (MMSRC) |
| SGM525 | STC521 | Calendar date validation (date in, valid-flag out) | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT508 | STC521 (initialisation) | Current date with century (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC521 | Date format conversion (DMY<->YMD) on all date paths | Available (CTLSRC) |
| SBMPGM | STC521 (Cmd05) | Batch job submission (target STC523) | Available (CTLSRC) |

Note: the earlier DATE10 call is commented out in the staged source and replaced by
DAT508 (modification 050521).

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC521FM | SCRN1, SCRN2 | Entry/browse and maintenance screens |

---

## 17. Error Handling

Errors are handled with a compile-time message table (15 elements, 60 characters each)
and four field-highlight indicators (21-24). No errors are raised to the operating
system; all failures are shown on screen and the user corrects and retries. One
message is passed to the external lock program DEV500 for its prompt.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero !" | Teacher Number zero on SCRN1 or SCRN2 | Teacher Number |
| ERR,2 | "Teacher Contract record not exist, please check !" | Contract not found for the 3-part key (entry validation, or vanished at the RETRY lock check) | Teacher Number |
| ERR,3 | "Contract Type cannot be blank !" | Contract Type blank on SCRN1 or SCRN2 | Contract Type |
| ERR,4 | "Teacher Number not exist, please check !" | Teacher name blank on the maintenance screen | Teacher Number |
| ERR,5 | "Contract Type not exist, please check !" | Type not found in the Reference Table | Contract Type |
| ERR,6 | "Contract Start Date must not be blank !" | Start date blank on SCRN2 | Contract Start Date |
| ERR,7 | "Invalid Date input, please check !" | SGM525 flags the start date as invalid (or, by defect, the re-checked start date when an expired date is present) | Start Date / Expired Date |
| ERR,8 | "Expired Date must be equal or later than Start Date !" | Expired date earlier than start date on SCRN2 | Expired Date |
| ERR,9 | "Teacher Contract record already eixts, <ADD> is not allowed!" | Final save in Add mode finds the record already exists (spelling as in source) | Teacher Number |
| ERR,10 | "Teacher Contract is active. Not allow to add new rec." | Add while an active contract of the same type exists | Teacher Number |
| ERR,11 | "Teacher Contract clashes with existing record." | Periods overlap an existing contract of the same type | Teacher Number |
| ERR,12 | "Determine who is using TEACHER Contract.  press Cmd 05." | Passed to DEV500 when the record is locked by another user | (DEV500 prompt) |

Messages ERR,13 through ERR,15 are declared but never assigned in the staged source.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC521CL with minimum level 1 |
| Access level | Hardcoded as 1 in STC521CL (fixed value) |
| User identity | Internal school user number passed to STC521 and stamped on every write (creation and update audit fields in STCCNT and STCPYH) |
| Write authority | STC521 writes STCCNT and STCPYH directly; no other module in this batch does its own writes |
| Delete | Not allowed (function removed 16 Sept 2011); contracts end via the expired date |
| Concurrent use | Record-in-use check (DEV500) on the search-pick path; the final-save re-chain guards the update |
| Historical data | Expired contracts are read-only on the maintenance screen |
| Failure behaviour | Unauthorised access ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC521CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[STC521 main program]
    MAIN --> STC524[STC524 contract search]
    MAIN --> STC501[STC501 teacher search]
    MAIN --> SBMPGM[SBMPGM batch submission]
    MAIN --> DEV500[DEV500 lock check]
    MAIN --> SST508[SST508 name assembly]
    MAIN --> TBLF03[TBLF03 pick-list popup]
    MAIN --> TBLF04[TBLF04 description popup]
    MAIN --> SGM525[SGM525 date check]
    MAIN --> DAT508[DAT508 current date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> STC523[STC523 listing, not staged]
    SBMPGM -. submits .-> STC523
    MAIN -->|update| STCCNT[(STCCNT Teacher Contract)]
    MAIN -->|update| STCPYH[(STCPYH Teacher Fixed Pay)]
    MAIN -->|read| STCMST[(STCMST Teacher Master)]
    MAIN -->|read| TBLFLD[(TBLFLD Reference Table)]
    MAIN -->|read| SCHUSR[(SCHUSR School User)]
    MAIN -->|read| MENUCTL[(MENUCTL System Control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC521CL | 1 |
| 2 | SGM580, STC521 | 2 |
| 3 | STC524, STC501, SBMPGM, DEV500, SST508, TBLF03, TBLF04, SGM525, DAT508, DAT507 | 3 |
| 4 | STC523 (via batch submission) | 4 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC521FM screen file] --> RPG[STC521]
    CLP[STC521CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> STCCNT[STCCNT]
    RPG --> STCPYH[STCPYH]
    RPG --> STCMST[STCMST]
    RPG --> TBLFLD[TBLFLD]
    RPG --> SCHUSR[SCHUSR]
    RPG --> MENUCTL[MENUCTL]
    RPG --> STC524[STC524]
    RPG --> STC501[STC501]
    RPG --> STC523[STC523 not staged]
    RPG --> UTILS[DAT508, DAT507, SGM525, SST508, DEV500, TBLF03, TBLF04, SBMPGM]
```

Dependencies not available in staging are STC523 (marked Not found) and the file
definitions of STCCNT and STCPYH (file sources not staged; the files themselves are
accessed by the program). All called programs other than STC523 are available.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III. The
  program references database files and other programs by simple name without library
  qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file with two EXFMT-driven
  loops (SCRN1, SCRN2) and command-key routing; mode control through indicators 33
  (update) and 34 (read-only) plus the add flag.
- **Data access:** direct keyed reads (chain) for validation and final save;
  SETLL-positioned sequential scan for the duplicate/overlap checks; sequential read
  with manual repositioning for the roll-key browse; UPDATR/WRITER writes with no
  COMMIT statements in the staged source.
- **Error model:** screen-level message table with field highlighting; no message
  file or job-log errors; one external prompt via DEV500 for lock conflicts.
- **Sharing:** date handling (DAT507, DAT508, SGM525), name assembly (SST508),
  reference popups (TBLF03, TBLF04), batch submission (SBMPGM), and lock handling
  (DEV500) are all shared utility programs.
- **Side effects:** the module writes two files (STCCNT and STCPYH) in one operation
  when a contract end date changes -- a cross-entity business effect that must be
  preserved in any re-implementation.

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

- Medium: 688 lines, two EXFMT loops, five subroutines, and a SETLL/READ scan with a
  multi-line boolean overlap condition.
- The most intricate logic is the SCRN2 duplicate/overlap check (lines 391-413): a
  positioned scan with a nested DO loop and a six-line overlap expression, added by
  modification 090221.
- Control flow is tag/goto based (START, RETRY, NEXTRC, START2, END), typical of OPM
  RPG III.
- Dat507 date conversion is called 17 times across the program; dates are passed
  between screen (DMY) and storage (YMD) representations at every boundary.

### 23.2 Notable Patterns

- Standard SGM580 School User gate in the CL controller with a hardcoded minimum
  level (1) and the program name passed for menu-control checks.
- Direct writes with audit stamping: every UPDATR/WRITER is preceded by TIME, date
  (from SCDATE), and user-number assignments -- the audit is built from the
  authenticated user number, not the display user ID.
- Screen-vs-stored date split: the 090221 modification introduced WTNSDT/WTNEDT
  (screen dates in YMD) so the overlap test compares screen values against the
  chained record values (STNSDT/STNEDT) without destroying either; the earlier
  Z-ADD into STNSDT/STNEDT is commented out (lines 357, 378).
- Mode encoding via indicators: SETON 3334 / SETOF 3334 pair at NEXTRC; ASSIGN then
  clears 34 unless the contract is expired, so 33=update, 34=read-only.
- DEFensive final save: the Cmd07 save re-chains the record and branches on
  found/not-found. Side effect: in the narrow race where a record is deleted between
  the entry validation and the final save on the update path, the not-found branch
  would WRITER a new record (the record would be re-created with the screen data).
- Redundant conditional in the STCPYH close-out: lines 464-469 test whether the new
  end date falls within the pay period, but both the true and false branches execute
  the identical assignment (STYEDT = STNEDT). The 21084 modification inserted the
  ENDIF at line 463 inside this block. As staged, the effective rule is: every pay
  record whose period covers the new end date is closed at that date.
- DEV500 lock handling on the search-pick path only; the SCRN1 Cmd07 path chains the
  record without a lock check (the lock is re-tested implicitly at the final save).

### 23.3 Missing Documentation

- STCCNT and STCPYH physical file definitions not staged; key definitions and full
  layouts inferred from program usage only.
- STC523 source not staged; listing contents cannot be confirmed.
- STC521CL declares variables &FLAG, &INCNTR, &NAME, &CMD that are never used --
  leftovers of a copy-pasted controller template.
- The parameter names of the STC524 call differ between caller and callee (STC521
  passes TCHNUM/CTRTYP/CSTRDT; STC524 declares INCDEX/CTRTYP/EFFDTX). Position and
  length match (5,0 / 1 / 8,0); the naming mismatch is cosmetic.

### 23.4 Commented-out / Removed Code

Genuine comment lines (column-7 star) that remove or replace code:

- **Line 44 (050521):** `CALL 'DATE10'` commented out and replaced by
  `CALL 'DAT508'` (line 45) for the current date.
- **Line 93 (Cmd03 handler):** the former `CTRKEY CHAINSTCCNT 9998` existence check
  is commented out; the search pick now goes through the RETRY lock check instead.
- **Line 96 (Cmd03 handler):** the former `GOTO NEXTRC` is commented out and replaced
  by `GOTO RETRY` (line 95).
- **Lines 214-215 (entry validation, not-found branch):** the blanking of TCHNAM and
  CTRDSC is commented out; only the error message and highlight remain.
- **Line 233 (050521, RETRY lock path):** `MOVEL ERR,11 WRNMSG` commented out and
  replaced by `MOVEL ERR,12 WRNMSG` (line 234) -- the DEV500 prompt message was
  reworded from a clash message to the who-is-using message.
- **Line 250 (090221, RETRY not-found branch):** `MOVEL ERR,10 ERROR` commented out
  and replaced by `MOVEL ERR,2 ERROR` (line 251).
- **Lines 293-299 (SCRN2):** the entire delete handler (former Cmd09/F24: chain the
  key, DELET, back to SCRN1) is commented out. Header lines 7-9 record the change:
  "16th Sept,2011 -- Do Not allow DELETION of records".
- **Line 357 (090221):** `Z-ADD OTDATE STNSDT` commented out; the converted start
  date now goes to WTNSDT (line 358) and STRDT1 (line 359) instead of overwriting
  the stored field.
- **Line 378 (090221):** `Z-ADD OTDATE STNEDT` commented out; the converted expired
  date now goes to WTNEDT (line 379).
- **Line 381 (090221):** the former order check `STNEDT IFLT STNSDT` is commented out
  and replaced by `WTNEDT IFLT WTNSDT` (line 382) -- same rule, screen-vs-stored
  variables.

Sequence-area residue (no effect on compilation):

- Lines 38, 49-52, 392-393, 397-398, 402-409, 412, 458-462, 464-475, and 553-556
  carry a dash or a vertical-bar character in the leading sequence-number area
  (columns 1-5). In OPM fixed-format RPG the sequence-number area is ignored by the
  compiler; a line is a comment only when column 7 holds a star (or dash). Column 7
  is blank on every one of these lines, so all of them are ACTIVE code (the CTRKY2
  KFLD TCHNUM, the DAT507 start-up conversion, the duplicate/overlap check, the
  STCPYH close-out, and the expired read-only test). The markers are residue of an
  earlier edit and should be cleaned up in any modernisation; they have no effect on
  behaviour.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCCNT | Update (UF, K, A) | Not found (definition) | Primary entity; written directly; file definition not staged |
| STCPYH | Update (UF, K) | Not found (definition) | Fixed-pay close-out; file definition not staged |
| STCMST | Read (IF, K) | Available (staged .pf) | Teacher validation and name |
| TBLFLD | Read (IF, K) | Available (staged .pf) | Contract types ('STNCNT') |
| SCHUSR | Read (IF, K) | Available (staged .pf) | Audit user names |
| MENUCTL | Read (IF) | Available (CTLSRC; staged .pf) | Screen header text |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication | Available (SCSRC) |
| STC521 | This module | This module |
| STC524 | Contract search (Cmd03) | Available (SCSRC, staged in own folder) |
| STC501 | Teacher search (Cmd04, Cmd02) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC523 | Batch listing (Cmd05) | Not found |
| DEV500 | Lock identification / quit-retry prompt | Available (CTLSRC) |
| SST508 | Name assembly | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub) |
| TBLF03 | Reference pick-list popup | Available (MMSRC) |
| TBLF04 | Reference description popup | Available (MMSRC) |
| SGM525 | Date validation | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC) |
| SBMPGM | Batch submission | Available (CTLSRC) |

Note: DATE10 (Available, CTLSRC) is no longer called -- the call is commented out and
replaced by DAT508.

### A.3 Display Files

| File | Availability |
|---|---|
| STC521FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC521) | -- |

The print path submits STC523 to batch; any printer file used is inside STC523 (Not
found).

### A.5 Summary

6 database files (4 available, 2 not found: STCCNT and STCPYH definitions). 13
programs in the call map (12 available, 1 not found: STC523; plus this module).
1 display file (staged). 0 printer files in the module.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC521CL.CLP | 31 | 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521CL.CLP |
| STC521.RPG | 688 | 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521.RPG |
| STC521FM.DSPF | 176 | 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521FM.DSPF |
| STC524.RPG / STC524FM.DSPF / STC524CL.CLP (reference) | staged | 01_SOURCE_FILE\STC524_Teacher_Contract_Enquiry\ |
| STCMST.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| TBLFLD.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT508.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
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

### D.1 STC521CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='STC521') | Available (SCSRC) |
| STC521 | Main program (parm: internal user number) | This module |

### D.2 STC521 (28 active external calls, 10 distinct programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Current date with century (initialisation) | 45 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (initialisation, Cmd03 pick, browse x2, entry validation, SCRN2 validation x2, save x3, add write x3, ASSIGN x4) | 49, 86, 136, 157, 205, 352, 373, 429, 436, 443, 487, 494, 501, 537, 544, 564, 571 | Available (CTLSRC) |
| STC524 | Contract search (Cmd03) | 78 | Available (SCSRC, staged in own folder) |
| STC501 | Teacher search (Cmd04, Cmd02) | 103, 281 | Available (SCSRC, staged in _SUBPROGRAMS) |
| SBMPGM | Batch submit (Cmd05, target STC523) | 122 | Available (CTLSRC) |
| DEV500 | Lock check (RETRY) | 235 | Available (CTLSRC) |
| SGM525 | Calendar date validation (start date; expired-date check defective) | 342, 363 | Available (staged in _SUBPROGRAMS) |
| SST508 | Teacher display-name assembly (RTRTCH) | 616 | Available (SCSRC, staged in _SUBPROGRAMS) |
| TBLF03 | Contract type pick-list popup (RTRFLD, '?' path) | 660 | Available (MMSRC) |
| TBLF04 | Contract type description popup (RTRFLD, '?' path) | 667 | Available (MMSRC) |

### D.3 Summary Statistics

- Total CALL sites in STC521: 28 (all active; 10 distinct programs).
- Total database files opened: 6 (2 update: STCCNT, STCPYH; 4 read-only).
- Total subroutines: 5 (ASSIGN, INITVA, RTRTCH, RTRCTR, RTRFLD).
- Error messages assigned: 12 of 15 declared.
- Write operations: UPDATR STCCNT (1 site), WRITER STCCNT (1 site), UPDATR STCPYH
  (1 site in a loop).

---

*End of STC521 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC521CL.CLP, STC521.RPG, STC521FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*

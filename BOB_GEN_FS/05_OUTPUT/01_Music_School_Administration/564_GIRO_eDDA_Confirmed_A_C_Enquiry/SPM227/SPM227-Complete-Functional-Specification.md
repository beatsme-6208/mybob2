# SPM227 -- GIRO eDDA Confirmed A/C Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A / 12.x |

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
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM227.RPG | 533 | Main subfile enquiry program |
| SPM227CL.clp | 15 | CLP for S564: passes sentinel student 99999999, type 1, batch 0 |
| SPM227FM.DSPF | 191 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (command line), SCRN4 (available searches) |

All files are staged in `01_SOURCE_FILE\SPM227_GIRO_eDDA_Confirmed_AC_Enquiry\`.

### 1.2 Scope

This specification covers the S564 menu entry (GIRO eDDA Confirmed A/C
Enquiry): SPM227 executed via SPM227CL. The module is read-only: it lists
confirmed GIRO eDDA account records (student, name, batch, bank details,
payee, record status, eDDA creation date), supports an "S" action opening the
Student Class Enquiry (SST604) and an "X" selection that returns the chosen
line to a caller program. Several advertised commands (key toggle, key list,
roll paging) are commented out in the staged source and are documented as such
(see BR-010/BR-011 and Technical Observations).

## 2. Program Overview

### 2.1 SPM227CL.clp (controller for S564)

- Created 24/02/22 by Janice Tay.
- Declares &YTNUMB = 99999999 (sentinel: no specific student), &YTTYPE = '1',
  &YWBNUM = 0.
- CALL PGM(SPM227) PARM(&YTNUMB &YTTYPE &YWBNUM); then ENDPGM.
- No authority check (no SGM580, no GETUSR).

### 2.2 SPM227.RPG (main program)

- Created 25 Feb 2022 by TAYLH; change 29/03/2022 "Allow to view student class
  details" (replaced the "I" selection calling SPM775 with the "S" selection
  calling SST604).
- Entry parameters: student number (8-digit), type (1-char), batch number
  (8-digit; also output).
- Initialisation:
  - MENUCTL chain (record 1) for the system name.
  - MENUPRF chain by signed-on user ID: user number (INUSR#) or 0 if absent.
  - Default student type '1'; user's school via SCHUALL1 chain (user number)
    and short name via TBLSTR chain.
  - Record status default 'E', description via TBLF04 (table SWGSTS).
  - Search key mode set to 3 (Waiting List Class School) by the TOGGLE/SETSRC
    initialisation (start TOG = 2, TOGGLE increments to 3).
  - Return-mode indicator on when the passed student is not 99999999; in menu
    mode the student/type are reset to 0/'1'.
  - A specific passed student is loaded into the student search field.
  - DAT508 returns the header date with century; DAT507 formats it.
- NEWOPT: builds the key lists (student+type; user+school), clears the
  subfile, positions SSTWGHL1 (modes 1/3) or SSTWGHL2 (mode 2) and loads a
  page.
- LDSFLE: per page (up to 11 lines): read the active index file; skip lines
  whose record status does not match the entered status (blank = all); in mode
  3 verify the line's batch class school equals the entered school (via
  SSTWGD + SGMCLS), skipping non-matching lines; resolve the student name
  (SSTMST + SST508); format the eDDA creation date (DAT507 YMD to DMY); write
  the line.
- Selection: "S" calls SST604 (student class enquiry) for the line's student;
  "X" in return mode copies the student number, type and batch number to the
  output parameters and ends; any other character is cleared.
- Subroutines: NEWOPT, LDSFLE, GETNAM, TOGGLE, SETSRC, KEYS.

### 2.3 SPM227FM.DSPF (display file)

- SCRN1: subfile control (SFLSIZ 12, SFLPAG 11); CF01, CF04, CF05; CF03 active
  only when key mode 1 is on ("Cmd 03 = Search Student#"); roll key defined but
  its RPG handler is commented out; "Now Searching on.." + 30-char key
  description; student number entry (mode 1), student name display; GIRO
  account entry (mode 2); school number entry + short name display (mode 3);
  record status entry with description; column heads for the subfile.
- SCRN2: subfile record: select character (CHECK ER), student number (8),
  student name (14), batch number (8), bank branch code (4), bank code (3),
  GIRO account (11), payee name (10), eDDA creation date (DDMMYYYY), record
  status (1).
- SCRN3: command line with prompts: "Cmd 01 = Return", "Cmd 03 = Search
  Student#", "Cmd 04 = Search Key Fields", "Cmd 05 = Toggle", "Roll Keys to
  Page", "I- Waiting A/C Dtl" (stale), "S- Student Class Enq", and the red
  60-char ERROR message line.
- SCRN4: "Display Available Searches" overlay: three select characters
  (SL01/SL02/SL03) with the key descriptions (Student Number, Student Account
  Number, Waiting List Class School); driven by the KEYS subroutine (handler
  commented out in the staged source).

## 3. Functional Specification

### 3.1 Start (from menu S564)
The CLP runs SPM227 with sentinel student 99999999, type 1, batch 0. The
program resolves the signed-on user's number (MENUPRF) and school
(SCHUALL1 + TBLSTR), defaults the record status to E, sets key mode 3
(Waiting List Class School) at the user's school, and loads the first page.

### 3.2 Main screen
The subfile lists eDDA records from the search position. Each line shows:
select character, student number, student name, batch number, bank branch
code, bank code, GIRO account number, payee name, eDDA creation date
(DDMMYYYY) and record status. The header shows the system name, date and
time, the "Now Searching on.." key description, and the search fields for the
active key mode.

### 3.3 Search (CHG key)
Changing a search field (student number, GIRO account, school, or record
status) and pressing CHG validates the fields (V-1..V-3) and re-positions and
reloads the subfile.

### 3.4 Validation
- Key mode 1: the student number must exist in SSTMST; the name is displayed.
- Key mode 3: the school number must exist in TBLSTR; the short name is
  displayed.
- Record status: must be a valid SWGSTS value or blank.

### 3.5 Selection
- "S": calls SST604 (Student Class Enquiry) with the line's student number.
- "X": in return mode (caller passed a specific student) returns the student
  number, type and batch number to the caller and ends; in menu mode the mark
  is cleared.

### 3.6 Exit (Cmd 01)
Cmd 01 ends the program normally.

### 3.7 Advertised but inactive commands (staged source)
Cmd 04 (search key fields), Cmd 05 (toggle key) and the roll-key paging
handler are present as prompts/definitions but their RPG handlers are
commented out in the staged source; see BR-010/BR-011 and Section 23.4.

## 4. Logical Application Structure

```
SPM227CL (CL, S564 entry)
  +-- SPM227 (RPG, main)
       |   +-- DAT508 (header date with century)
       |   +-- DAT507 (date conversion)
       |   +-- TBLF04 (record status description)
       |   +-- SST508 (student name concatenation)
       |   +-- SST604 (student class enquiry, S selection)
       |   +-- MENUCTL / MENUPRF / SCHUALL1 (system name, user, school)
       |   +-- TBLSTR (school validation / short name)
       |   +-- SSTMST (student validation / name)
       |   +-- SSTWGHL1 / SSTWGHL2 (eDDA records, two index paths)
       |   +-- SSTWGD + SGMCLS (mode 3 school check)
       +-- subroutines: NEWOPT, LDSFLE, GETNAM, TOGGLE, SETSRC, KEYS
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SPM227CL passes the sentinel student (99999999), type 1 and batch 0.
2. SPM227 fetches the system name (MENUCTL), the user number (MENUPRF) and the
   user's school (SCHUALL1 + TBLSTR short name).
3. The record status defaults to E (description via TBLF04); the key mode is
   initialised to 3 (Waiting List Class School) at the user's school; the
   return-mode indicator is off (menu mode).
4. The header date is fetched (DAT508) and formatted (DAT507).
5. On each search: the entered fields are validated (student, school, status);
   NEWOPT positions the active index file and LDSFLE loads up to 11 lines:
   status filter, then (mode 3) the batch-to-class-to-school check; each kept
   line resolves the student name and formats the eDDA creation date.
6. The user may: press CHG (validate + re-search), mark a line "S" (open SST604
   for that student), mark a line "X" (return mode only: return and end), or
   press Cmd 01 (end).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: GIRO eDDA Confirmed A/C Enquiry S564] --> B[SPM227CL: sentinel student, type 1, batch 0]
    B --> C[SPM227: system name, user number, user school]
    C --> D[Defaults: key mode 3 at user school, status E, return mode off]
    D --> E{Validate entered fields}
    E -- error message --> F[Show error, re-display]
    F --> E
    E -- OK --> G[Position active index file]
    G --> H[Load page of 11 lines with status and school filters]
    H --> I[Resolve student names, format eDDA dates]
    I --> J{User action}
    J -- CHG --> E
    J -- S on a line --> K[Open Student Class Enquiry SST604]
    K --> I
    J -- X, return mode --> L[Return student, type, batch; end]
    J -- Cmd 01 --> M[End]
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | MENUPRF found for signed-on user? | Yes: user number set. No: user number 0 (no school default). | SPM227.RPG lines 72-74 |
| D-2 | SCHUALL1 found for user number? | Yes: default school + short name. No: start school 0. | SPM227.RPG lines 81-85 |
| D-3 | Passed student = 99999999 (menu mode)? | Yes: student 0, type 1, return mode off. No: load the specific student, return mode on. | SPM227.RPG lines 111-122 |
| D-4 | Key mode 1 and student entered? | Chain SSTMST: found -> show name; not found -> error 01. | SPM227.RPG lines 179-194 |
| D-5 | Key mode 3 and school entered? | Chain TBLSTR: found -> show short name; not found -> error 04. | SPM227.RPG lines 199-207 |
| D-6 | Record status entered? | TBLF04 lookup: valid -> continue; invalid -> error 02. | SPM227.RPG lines 217-232 |
| D-7 | Active key mode (1/2/3)? | SETLL SSTWGHL1 (1/3) or SSTWGHL2 (2). | SPM227.RPG NEWOPT lines 313-315 |
| D-8 | Line status matches entered status (blank = all)? | No: skip line. | SPM227.RPG LDSFLE lines 335-338 |
| D-9 | Mode 3 and line's batch class school differs from entered school? | Yes: skip line. | SPM227.RPG LDSFLE mode-43 block |
| D-10 | Line marked "S"? | Call SST604 with the student number; clear the mark. | SPM227.RPG lines 260-268 |
| D-11 | Line marked "X" and return mode on? | Return student, type, batch; end. Otherwise clear the mark. | SPM227.RPG lines 270-282 |
| D-12 | Cmd 01? | End program. | SPM227.RPG line 147 |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| Start defaults | Program start (user/school/status/mode resolved) | CHG, X, Cmd 01 |
| Validation error | Failed field validation | CHG (re-validate) |
| List displayed | NEWOPT + LDSFLE complete | CHG, S, X, Cmd 01 |
| Student class enquiry | "S" selection | SST604 returns, mark cleared |

No persistent state changes: the module writes nothing.

## 8. Business Rules

Full list from `SPM227-Business-Rules-Wiki.md` (embedded in full):

### BR-001: No program-level authority check in the CLP
The CLP (SPM227CL) contains no call to an authority program (no SGM580, no GETUSR). It only builds the three parameters and calls SPM227. Access is enforced by the calling menu and by IBM i object authority; the program additionally scopes the default search to the signed-on user's own school.
Source: SPM227CL (whole file); SPM227.RPG MENUPRF/SCHUALL1 defaults.

### BR-002: Default search is the user's own school (key mode 3)
On start, the program reads the signed-on user's menu preference record (MENUPRF) to obtain the user number; if present, it reads the user's school authorisation list (SCHUALL1) to obtain the user's school number, and looks up the school short name in the store table (TBLSTR). The search key mode is set to 3 ("Waiting List Class School") and the search starts at that school. If the user has no preference or no school authorisation, the start school is 0.
Source: SPM227.RPG lines 68-85 and SETSRC (mode 3).

### BR-003: Record status filter defaults to "E"; blank means all
The "Select rec base on rec status" field defaults to the character E (its description is looked up in the record status table SWGSTS via TBLF04). When a status is entered, only lines with that status are displayed; a blank status displays all lines. An entered status that is not a valid table value is rejected with the message "Please enter valid record status or blank."
Source: SPM227.RPG lines 87-104 and lines 217-232.

### BR-004: Student number must exist (key mode 1)
In key mode 1, if a student number is entered it must exist in the student master file; the student's concatenated name is then shown next to the field. A student number that does not exist is rejected with the message "Student number does not exist."
Source: SPM227.RPG lines 179-194.

### BR-005: School must exist in the store table (key mode 3)
In key mode 3, if a school number is entered it must exist in the store table (TBLSTR); the school short name is then displayed. A school number that does not exist is rejected with the message "Please enter valid school code."
Source: SPM227.RPG lines 199-207.

### BR-006: In key mode 3, only lines for the entered school are shown
In key mode 3, each candidate line's batch is checked: the batch's waiting-list class (via SSTWGD and SGMCLS) must belong to the entered school number; lines from other schools are skipped silently. If no school is entered, the check is bypassed.
Source: SPM227.RPG LDSFLE mode-43 block.

### BR-007: "S" opens the student class enquiry for the selected student
Marking a line with "S" and confirming calls the Student Class Enquiry program (SST604) with the selected line's student number (remaining parameters 0, 0 and blank). Added 29/03/2022 ("Allow to view student class details").
Source: SPM227.RPG lines 260-268.

### BR-008: "X" returns the selection to the caller (caller mode only)
When SPM227 is called with a specific student number (not the 99999999 sentinel), the return-mode indicator is on; marking a line with "X" then copies the selected line's student number, the key type and the batch number into the output parameters and ends. From the menu the "X" selection is ignored and the mark is cleared.
Source: SPM227.RPG lines 111-117 and lines 270-277.

### BR-009: Dates are stored year-month-day and shown day-month-year
The eDDA creation date is stored as a numeric year-month-day value and converted to day-month-year display format by DAT507. The header date is the system date with century (DAT508).
Source: SPM227.RPG LDSFLE and lines 126-134.

### BR-010: Page size is 11 lines
The subfile holds 12 records and displays 11 per page. In the staged source the roll-key (next page) handler in the main loop is commented out, so paging beyond the first 11 lines is not provable from the staged source.
Source: SPM227FM.DSPF (SFLSIZ(0012) / SFLPAG(0011)); SPM227.RPG main loop.

### BR-011: Key-switching and key-list commands are not active in the staged source
The command-line prompts advertise "Cmd 04 = Search Key Fields" and "Cmd 05 = Toggle". In the staged source the handlers for both commands are commented out (as is the code inside the toggle subroutine that sets the active-key indicators), so the only demonstrably active search is the default mode 3 from the user's school, with the record-status filter. The mode 1 and mode 2 positioning and validation code is present but has no active user command routing to it in the staged source.
Source: SPM227.RPG lines 155-174 and lines 445-465.

### BR-012: Read-only access to all files
The module performs only chains, keyed positioning and relative reads; no write, update or delete exists in the staged source.
Source: SPM227.RPG file specs and operations.

## 9. User Stories

Full list from `SPM227-User-Stories.md` (embedded in full):

### US-001 | View confirmed eDDA accounts for my school
As a **school administration user**, I want to see the list of confirmed GIRO eDDA account records belonging to my school, so that I can check which students have eDDA setups and their bank details.

Acceptance Criteria:
- Given I open the module from the menu, when the first screen appears, then it shows the system name, the system date and time, the "Now Searching on.." key description, and a subfile with columns for student number/name, batch number, bank branch/bank code/account, payee name, eDDA creation date and record status.
- Given my user profile includes a school, when the list loads, then it is scoped to my school's waiting-list classes (lines from other schools are not shown).
- Given I have no school in my profile, when the list loads, then the school scoping check is bypassed (start school 0).

### US-002 | Search by student number
As a **school administration user**, I want to enter a student number and run the student-number search, so that I can find one student's eDDA records quickly.

Acceptance Criteria:
- Given the student-number search is active, when I enter a valid student number and confirm the search, then the list starts at that student's eDDA records and the student's name is shown next to the search field.
- Given the student-number search is active, when I enter a student number that does not exist, when I confirm the search, then the message "Student number does not exist." is shown and the list is not loaded.
- Note: in the staged source the command that switches to this key mode is commented out; see Known Gaps.

### US-003 | Search by GIRO account number
As a **school administration user**, I want to enter a GIRO account number and run the account-number search, so that I can trace which student a bank account belongs to.

Acceptance Criteria:
- Given the account-number search is active, when I enter an account number and confirm the search, then the list starts at that account's eDDA record.
- Note: in the staged source the command that switches to this key mode is commented out; see Known Gaps.

### US-004 | Filter the list by record status
As a **school administration user**, I want to filter the displayed eDDA records by record status (default "E"), so that I can focus on records in a particular state; I also want to be able to clear the filter to see all records.

Acceptance Criteria:
- Given the default status "E" is shown with its description, when the list loads, then only records with status E are displayed.
- Given I clear the status field to blank, when I re-run the search, then all record statuses are displayed.
- Given I enter a character that is not a valid record status, when I confirm the search, then the message "Please enter valid record status or blank." is shown and the list is not loaded.

### US-005 | Open the student class enquiry from a line
As a **school administration user**, I want to mark an eDDA line with "S" and confirm, so that the Student Class Enquiry for that student opens and I can see the student's classes without re-keying the student number.

Acceptance Criteria:
- Given I mark a line with "S" and confirm, when the action runs, then the Student Class Enquiry program (SST604) is called with that line's student number.
- Given the enquiry for the student opens, when it finishes, then control returns to the eDDA list with the line's selection cleared.

### US-006 | Select a line for the caller program
As a **calling program** (for example a payment or eDDA maintenance screen), I want to position the enquiry at a specific student and have the user mark a line with "X", so that the chosen student number, type and batch number are returned to me.

Acceptance Criteria:
- Given I call the program with a specific student number (not the 99999999 sentinel), when the user marks a line with "X" and confirms, then the program returns that line's student number, the key type and the batch number, and ends.
- Given the module was opened from the menu, when the user marks a line with "X" and confirms, then the selection is ignored (the mark is cleared) because return mode is off.

### US-007 | See clear error messages for invalid entries
As a **school administration user**, I want a specific on-screen message for each kind of invalid entry, so that I can correct my input without guessing.

Acceptance Criteria:
- Given an unknown student number (student-number search), when I confirm the search, then the message "Student number does not exist." is shown in the message line.
- Given an unknown school number (school search), when I confirm the search, then the message "Please enter valid school code." is shown.
- Given an invalid record status, when I confirm the search, then the message "Please enter valid record status or blank." is shown.
- Given an error is shown, when I correct the field and re-run the search, then the message is cleared and the list loads.

## 9A. Embedded ERD (Business View)

Full content of `SPM227-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| eDDA Confirmed Account (by student) | SSTWGHL1 | Student Number + Type | Primary subfile source (key modes 1 and 3) |
| eDDA Confirmed Account (by account) | SSTWGHL2 | GIRO Account Number | Alternate index of the same records (key mode 2) |
| Waiting List Detail | SSTWGD | Batch Number | Maps a batch number to its waiting-list class |
| Class Master | SGMCLS | Class Number | Provides the class's school number (mode 3 filter) |
| Student Master | SSTMST | Student Number | Validates the student number; supplies name parts |
| Store | TBLSTR | Store Number | Validates the school number; supplies the short name |
| User School Authorisation | SCHUALL1 | User Number + Default Flag + Store Number | The signed-on user's school |
| Menu User Preference | MENUPRF | Menu Profile (user ID) | The signed-on user's user number |
| System Control | MENUCTL | Control key (record 1) | System name for the header and command line |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EDDA_CONFIRMED_ACCOUNT }o--|| STUDENT_MASTER : "belongs to"
    EDDA_CONFIRMED_ACCOUNT ||--o| WAITING_LIST_DETAIL : "batch maps to"
    WAITING_LIST_DETAIL }o--|| CLASS_MASTER : "class of"
    CLASS_MASTER }o--|| STORE : "runs at school"
    USER_SCHOOL_AUTH }o--|| STORE : "authorised for school"
    MENU_USER_PREFERENCE ||--o| USER_SCHOOL_AUTH : "user number of"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    EDDA_CONFIRMED_ACCOUNT {
        int BatchNumber "Batch of the eDDA run"
        int StudentNumber "Student the eDDA belongs to"
        string RecordStatus "Status character from SWGSTS table"
        int StudentType "Type, default 1"
        string BankBranchCode "Bank branch code"
        string BankCode "Bank code"
        string GiroAccount "GIRO account number"
        string PayeeName "Payee name on the account"
        int EDDACreationDate "eDDA creation date, YMD"
    }
    STUDENT_MASTER {
        int StudentNumber "Student number"
        string FirstName "First name"
        string MiddleName "Middle or last name"
        string LastName "Last or maiden name"
    }
    WAITING_LIST_DETAIL {
        int BatchNumber "Waiting list batch number"
        int ClassName "Waiting list class"
    }
    CLASS_MASTER {
        int ClassNumber "Class number"
        int SchoolNumber "School the class belongs to"
        string ClassStatus "Class status"
    }
    STORE {
        int StoreNumber "School/store number"
        string StoreShortName "Short name shown on screen"
        string StoreName "Full store name"
    }
    USER_SCHOOL_AUTH {
        int UserNumber "User number"
        int SchoolNumber "Authorised school"
    }
    MENU_USER_PREFERENCE {
        string UserId "Signed-on user ID"
        int UserNumber "User number used for school lookup"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "GIRO eDDA Confirmed Account Enquiry"
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 eDDA Confirmed Account (SSTWGHL1 / SSTWGHL2)

The physical file definitions are not staged; the fields below are the business meaning of the fields used by the program and display file. SSTWGHL1 and SSTWGHL2 are two access paths to the confirmed eDDA account records (one keyed by student number and type, the other keyed by GIRO account number).

| Field | Type | Business meaning |
|---|---|---|
| Batch Number (SWBNUM) | 8-digit | Batch number of the eDDA run |
| Student Number (SWGNUM) | 8-digit | Student the eDDA belongs to |
| Bank Branch Code (SWGBKC) | 4-char | Bank branch code |
| Bank Code (SWGBRC) | 3-char | Bank code |
| GIRO Account (SWGACC) | 11-char | GIRO account number |
| Payee Name (SWGNAM) | 10-char | Payee name on the account |
| Record Status (SWGSTS) | 1-char | Status character (table SWGSTS via TBLF04) |
| eDDA Creation Date (SWEDDD) | 8-digit | Date the eDDA was created (YYYYMMDD; shown DDMMYYYY) |

Keys: SSTWGHL1 keyed by (Student Number, Type); SSTWGHL2 keyed by GIRO Account Number (inferred from the RPG SETLL usage).

#### 9A.3.2 Waiting List Detail (SSTWGD)

| Field | Type | Business meaning |
|---|---|---|
| Batch Number (SWBNUM) | 8-digit | Waiting list batch (the file key used by this module) |
| Class Name (SWCLNM) | 8-digit | The waiting-list class for the batch |

#### 9A.3.3 Class Master (SGMCLS)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf` (Class Master).

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | 8-digit | Class number (key) |
| STRNUM | 3-digit | Store (school) number the class belongs to |
| SGUNUM | 6-digit | Course unit number |
| SCLSTS | 1-char | Class status |
| SCLCDT / SCLUDT | 8-digit | Created / updated date |

#### 9A.3.4 Student Master (SSTMST)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SSTMST.pf` (Student Master File).

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | 8-digit | Student number (key; the CHAIN key used by this module) |
| SSFNAM | 12-char | First name (surname) |
| SSLNAM | 16-char | Middle or last name |
| SSONAM | 16-char | Last or maiden name |

The name parts are concatenated into a display name by SST508.

#### 9A.3.5 Store (TBLSTR)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (MMS Store Table).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3-digit | Store (school) number (key) |
| STRNAM | 30-char | Store name |
| STSHRT | 8-char | Short name (shown on screen) |
| REGNUM | 3-digit | Region number |

#### 9A.3.6 User School Authorisation (SCHUALL1)

Logical file over the school authorisation file, staged in `01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf`; keys: user number, default flag (descend), store number.

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5-digit | User number |
| SCHDFS | 1-char | Default flag |
| STRNUM | 3-digit | Authorised store (school) number |

#### 9A.3.7 Menu User Preference (MENUPRF)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10-char | User profile (key; the signed-on user ID) |
| MENUSR | 5-digit | User number (used to find the user's school) |
| MENDEF | 6-char | Default menu |

#### 9A.3.8 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

### 9A.4 Relationship Descriptions

- **EDDA_CONFIRMED_ACCOUNT }o--|| STUDENT_MASTER ("belongs to")**: each eDDA record carries a student number that references the student master; the name is resolved for display (blank when the student is not found).
- **EDDA_CONFIRMED_ACCOUNT ||--o| WAITING_LIST_DETAIL ("batch maps to")** and **WAITING_LIST_DETAIL }o--|| CLASS_MASTER ("class of")**: in key mode 3 the record's batch number is looked up in the waiting-list detail to find its class, and the class is chained in the class master to obtain the school.
- **CLASS_MASTER }o--|| STORE ("runs at school")**: the class's school number references the store; mode 3 keeps only lines whose class school equals the entered school.
- **USER_SCHOOL_AUTH }o--|| STORE ("authorised for school")** and **MENU_USER_PREFERENCE ||--o| USER_SCHOOL_AUTH ("user number of")**: the signed-on user ID is mapped to a user number, then to the user's school, which is the default start school for the search.
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the system control file provides the header name and command-line text.

### 9A.5 Key Design Notes

- The eDDA confirmed account data is kept in two indexed files (by student and by account) that mirror each other; this is the OPM pattern of physical indexes instead of secondary keys.
- The record status is a character decoded through a business table (SWGSTS) looked up by TBLF04; the default status is "E".
- The module is read-only against every file.
- The mode-3 school filter joins eDDA record to waiting-list detail to class master to store -- a three-step derivation per candidate line.

### 9A.6 Known Gaps and Migration Notes

- SSTWGHL1, SSTWGHL2 and SSTWGD definitions are not staged; field names/types are from the RPG/DSPF usage and the keys are inferred from the SETLL usage.
- The relationship between SSTWGHL1 and SSTWGHL2 (same underlying records, two indexes) is inferred; not provable from the staged source.
- Migration: the two eDDA index files map to one table with composite indexes on (student_number, type) and (giro_account); the batch-to-class-to-school derivation becomes a SQL join with server-side school filtering.

## 10. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Key mode 1: entered student number must exist in SSTMST | "Student number does not exist." | SPM227.RPG lines 179-194 |
| V-2 | Key mode 3: entered school number must exist in TBLSTR | "Please enter valid school code." | SPM227.RPG lines 199-207 |
| V-3 | Record status: must be a valid SWGSTS table value or blank | "Please enter valid record status or blank." | SPM227.RPG lines 217-232 |
| V-4 | Select column accepts only X/E (CHECK(ER)); other characters are cleared on confirm | (none) | SPM227FM.DSPF; SPM227.RPG selection loop |

## 11. Business Objects

| Business object | Description |
|---|---|
| eDDA Account Line | One confirmed eDDA account: batch, student, bank details, payee, status, creation date |
| Search Key Mode | One of three active search keys (student number / account number / waiting list class school) |
| User School Scope | The signed-on user's school used as the default search school |
| Selection | The (student, type, batch) triple returned to a caller in return mode |

## 12. Database Analysis

### 12.1 SSTWGHL1 (eDDA Confirmed Account by Student)
- Access: SETLL by (student number, type); READ ahead per page.
- Read-only. Definition not staged (Not found in Appendix A).

### 12.2 SSTWGHL2 (eDDA Confirmed Account by Account)
- Access: SETLL by GIRO account number; READ ahead per page.
- Read-only. Definition not staged (Not found in Appendix A).

### 12.3 SSTWGD (Waiting List Detail)
- Access: SETLL/READ by batch number (mode 3 school check).
- Read-only. Definition not staged (Not found in Appendix A).

### 12.4 SGMCLS (Class Master)
- Access: CHAIN by class number (mode 3 school check).
- Definition staged in _SUBPROGRAMS.

### 12.5 SSTMST (Student Master)
- Access: CHAIN by student number (validation + name).
- Definition staged in _SUBPROGRAMS.

### 12.6 TBLSTR (Store)
- Access: CHAIN by school number (validation + short name).
- Definition staged in _SUBPROGRAMS.

### 12.7 SCHUALL1 (User School Authorisation)
- Access: CHAIN by user number (user's school).
- Definition staged in _SUBPROGRAMS.

### 12.8 MENUPRF (Menu User Preference)
- Access: CHAIN by signed-on user ID.
- Definition staged in _SUBPROGRAMS.

### 12.9 MENUCTL (System Control)
- Access: CHAIN record 1.
- Opened UC; read-only in practice.

### 12.10 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Menu (S564) --> SPM227CL: (none)
SPM227CL --> SPM227: (99999999, '1', 0)  [student/type/batch; batch is output]
DAT508 --> SPM227: header date with century
DAT507 --> SPM227: formatted header date and per-line eDDA creation date
MENUCTL --> SPM227: centred system name, command-line text
MENUPRF --> SPM227: user number (or 0)
SCHUALL1 --> SPM227: user's school number
TBLSTR --> SPM227: school short name (+ validation in mode 3)
TBLF04 --> SPM227: record status description (table SWGSTS)
SSTMST + SST508 --> SPM227: student name (+ validation in mode 1)
SSTWGHL1/SSTWGHL2 --> SPM227: page of eDDA lines
SSTWGD + SGMCLS --> SPM227: batch class school (mode 3 filter)
SPM227 --> screen: subfile lines + header + error line
SPM227 --> SST604: student number (S selection)
SPM227 --> SPM227CL (back): selected student, type, batch (X selection, return mode)
```

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control screen)
- Header: system name (centred), "GIRO eDDA Confirmed Account Enquiry" label,
  Date and Time.
- "Now Searching on.." + 30-char key description (from the key table).
- Search fields (attributes switch with the active key mode):
  - Student # (8-digit) + student name display (mode 1, Cmd 03 searches it);
  - GIRO Account (20-char entry) (mode 2);
  - School (3-digit) + school short name display (mode 3).
- Record status entry (1 char) + status description; hint "(Blank - All)".
- 11 subfile lines (SFLPAG 11).
- Keys: CF01, CF04, CF05, CF03 (active in key mode 1), CHG, roll (handler
  commented out in staged source), Cmd 01 = Return.

### 14.2 SCRN2 (subfile record)
Per line: select character (X/E), student number (8), student name (14), batch
number (8), bank branch code (4), bank code (3), GIRO account (11), payee name
(10), eDDA creation date (DDMMYYYY), record status (1).

### 14.3 SCRN3 (command line screen)
- Control text from MENUCTL (CTLSCR).
- Prompts: "Cmd 01 = Return", "Cmd 03 = Search Student#", "Cmd 04 = Search Key
  Fields", "Cmd 05 = Toggle", "Roll Keys to Page", "I- Waiting A/C Dtl" (stale),
  "S- Student Class Enq".
- Red 60-char error message line.

### 14.4 SCRN4 (available searches overlay)
- "Display Available Searches" with three selectable key descriptions:
  Student Number, Student Account Number, Waiting List Class School.
- Driven by the KEYS subroutine (handler commented out in the staged source).

## 15. Reports

None. This module is an on-screen enquiry only; it produces no printed report
and no printer file. The display file has a PRINT keyword (standard) but no
print records are used by the program.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SPM227 | Main enquiry program | this module's folder | Available |
| DAT508 | Header date with century | shared utility | Available (CTLSRC) |
| DAT507 | Date conversion | shared utility | Available (CTLSRC) |
| TBLF04 | Business table lookup (status description) | shared utility | Available (MMSRC) |
| SST508 | Student name concatenation | shared utility | Available (CTLSRC / staged) |
| SST604 | Student Class Enquiry (S selection) | staged folder | Available |
| SPM775 | Waiting A/C detail (commented-out "I" selection) | -- | Not found |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SPM227FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (command line), SCRN4 (overlay) |

## 17. Error Handling

- Four messages in the ERR table (Section 10 of the wiki / V-1..V-3): shown in
  the red message line; the program re-displays the screen (does not end).
- Message 03 ("You are not authorised to access this school.") is defined but
  only referenced by commented-out code in the staged source.
- CHAIN misses in the display lookups (student name, school short name, user
  preference) produce blank/zero defaults, not errors.
- No explicit file-error handling in the staged RPG.

## 18. Security

- No SGM580 or GETUSR call exists in SPM227CL (BR-001).
- User scoping: MENUPRF -> user number; SCHUALL1 -> user's school (default
  search school). This scopes the default, not the whole screen.
- The commented-out SCHUAL chain (error 03) would have enforced per-school
  authorisation; it is not active in the staged source.
- All files are read-only in practice (BR-012).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S564: GIRO eDDA Confirmed A/C Enquiry] --> CL[SPM227CL]
    CL --> P[SPM227]
    P --> D8[DAT508]
    P --> D7[DAT507]
    P --> T4[TBLF04]
    P --> N8[SST508]
    P --> E4[SST604 student class enquiry, S selection]
    P --> MC[MENUCTL, MENUPRF, SCHUALL1 CHAIN]
    P --> ST[TBLSTR CHAIN]
    P --> SM[SSTMST CHAIN]
    P --> H1[SSTWGHL1 SETLL and READ]
    P --> H2[SSTWGHL2 SETLL and READ]
    P --> GD[SSTWGD SETLL and READ]
    P --> CM[SGMCLS CHAIN]
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S564) | SPM227CL | Entry |
| SPM227CL | SPM227 | Main enquiry (99999999, 1, 0) |
| SPM227 | DAT508 / DAT507 / TBLF04 / SST508 | Dates, status text, names |
| SPM227 | SST604 | Student class enquiry (S selection) |
| (any calling program) | SPM227 | Direct call with a specific student (return mode) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM227CL] --> RPG[SPM227.RPG]
    RPG --> DSPF[SPM227FM display file]
    RPG --> H1[SSTWGHL1]
    RPG --> H2[SSTWGHL2]
    RPG --> GD[SSTWGD]
    RPG --> CM[SGMCLS]
    RPG --> SM[SSTMST]
    RPG --> ST[TBLSTR]
    RPG --> UA[SCHUALL1]
    RPG --> MP[MENUPRF]
    RPG --> MC[MENUCTL]
    RPG --> UTIL[DAT508, DAT507, TBLF04, SST508]
    RPG --> E4[SST604]
```

## 21. Logical Architecture

The most complex module of the five: a multi-key subfile enquiry with
indicator-driven key modes, per-line status and school filtering, display
lookups (student name, school short name, status description) and two line
actions (drill-down to SST604; selection return to a caller). The two eDDA
index files plus the batch-class-school derivation replace what would be a
single table with secondary indexes and a SQL join in a modern design.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Moderate-high for this family: 533 lines, six subroutines (NEWOPT, LDSFLE,
GETNAM, TOGGLE, SETSRC, KEYS), indicator-driven key modes (41/42/43), and a
per-line multi-file derivation in mode 3.

### 23.2 Notable Patterns
- Sentinel student 99999999 = menu mode; a specific student = return mode
  (indicator 72) with output parameters.
- Physical index pairs (SSTWGHL1/SSTWGHL2) instead of secondary keys.
- Business-table lookup via TBLF04 for the record status description
  (SWGSTS), defaulting to "E".
- User-school defaulting via MENUPRF -> SCHUALL1 -> TBLSTR.

### 23.3 Missing Documentation
- SSTWGHL1, SSTWGHL2, SSTWGD definitions not staged (marked Not found).
- The record status table SWGSTS content is not staged; only the default
  character "E" and the TBLF04 lookup are provable.
- The intended runtime behaviour of Cmd 04/Cmd 05/roll (commented out in the
  staged source) cannot be confirmed; see 23.4.

### 23.4 Commented-out / removed code
- SPM227.RPG: the "I" selection branch (CALL SPM775, Waiting A/C Detail) is
  removed; the 29/03/2022 change added the "S" branch (CALL SST604). The DSPF
  still shows the stale "I- Waiting A/C Dtl" prompt.
- SPM227.RPG: the Cmd 04 (KEYS) and Cmd 05 (TOGGLE) handlers in the main loop
  are commented out; the TOGGLE subroutine's wrap-around (TOG > 3) and the
  loop that sets the active-key indicators are commented out. The KEYS
  subroutine (SCRN4) is intact but unreferenced by active code.
- SPM227.RPG: the roll-key (03) next-page handler in the main loop is
  commented out; paging beyond 11 lines is not provable from the staged source.
- SPM227.RPG: the SCHUAL school-authorisation chain (error 03, "You are not
  authorised to access this school.") is commented out in both the validation
  section and the mode-3 filter (older 07/05/09 edits also present).
- SPM227.RPG: several legacy lines in the mode-3 filter (SWGCID/SCHUAL-based
  logic) are commented out and replaced by the SSTWGD/SGMCLS logic.
- SPM227FM.DSPF: two "Cmd 01 = Return" prompts on rows 22 and 23 (row 22
  duplicate).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SSTWGHL1 | eDDA confirmed account (by student) | Not found (definition not staged; usage confirmed in RPG) |
| SSTWGHL2 | eDDA confirmed account (by account) | Not found (definition not staged; usage confirmed in RPG) |
| SSTWGD | Waiting list detail (batch to class) | Not found (definition not staged; usage confirmed in RPG) |
| SGMCLS | Class master | Available (definition staged in _SUBPROGRAMS) |
| SSTMST | Student master | Available (definition staged in _SUBPROGRAMS) |
| TBLSTR | Store table | Available (definition staged in _SUBPROGRAMS) |
| SCHUALL1 | User school authorisation (LF) | Available (definition staged in _SUBPROGRAMS) |
| SCHUAL | School authorisation (commented-out usage) | Available (definition staged in _SUBPROGRAMS) |
| MENUPRF | Menu user preference | Available (definition staged in _SUBPROGRAMS) |
| MENUCTL | System control | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SPM227 | Main program | Available |
| SPM227CL | CLP (this entry) | Available |
| DAT508 | Header date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBLF04 | Business table lookup | Available (MMSRC) |
| SST508 | Student name concatenation | Available (CTLSRC / staged) |
| SST604 | Student Class Enquiry | Available (staged folder) |
| SPM775 | Waiting A/C detail (commented out) | Not found |

### A.3 Display Files

| File | Mark |
|---|---|
| SPM227FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Staged and read: 3 module files + 6 file definitions from the shared library
  area.
- Not found: SSTWGHL1, SSTWGHL2, SSTWGD definitions; SPM775.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM227.RPG | 533 | 01_SOURCE_FILE\SPM227_GIRO_eDDA_Confirmed_AC_Enquiry\SPM227.RPG |
| SPM227CL.clp | 15 | 01_SOURCE_FILE\SPM227_GIRO_eDDA_Confirmed_AC_Enquiry\SPM227CL.clp |
| SPM227FM.DSPF | 191 | 01_SOURCE_FILE\SPM227_GIRO_eDDA_Confirmed_AC_Enquiry\SPM227FM.DSPF |
| SGMCLS.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf |
| SSTMST.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\SSTMST.pf |
| TBLSTR.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| SCHUALL1.lf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf |
| MENUPRF.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| MENUCTL.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S564 from staged source |

## Appendix D: Program Call Matrix

### From SPM227CL.clp
| Call target | Purpose | Where staged |
|---|---|---|
| SPM227 | Main enquiry (99999999, '1', 0) | This module's folder |

### From SPM227.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DAT508 | Header date with century | CTLSRC |
| DAT507 | Header date and eDDA date conversion | CTLSRC |
| TBLF04 | Record status description (SWGSTS) | MMSRC |
| SST508 | Student name concatenation (validation and per line) | CTLSRC / staged |
| SST604 | Student Class Enquiry (S selection) | Staged folder |
| SPM775 | (commented out; I selection) | Not found |

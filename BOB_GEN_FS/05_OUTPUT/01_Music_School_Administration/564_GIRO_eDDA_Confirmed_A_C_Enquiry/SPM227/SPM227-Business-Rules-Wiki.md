# GIRO eDDA Confirmed A/C Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern
the **GIRO eDDA Confirmed A/C Enquiry** module (S564). The module lists the
confirmed GIRO eDDA (electronic Direct Debit Authorization) account records for
students, with the student number, student name, batch number, bank details
(branch code, bank code, account number), payee name, record status and eDDA
creation date. From a line the user can open the student class enquiry ("S") or
select the line ("X", caller mode only).

The program header describes it as the "GIRO eDDA Confirm records Enquiry"; the
screen is labelled "GIRO eDDA Confirmed Account Enquiry".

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

## 1. System Overview

The system keeps confirmed GIRO eDDA account records (one per student eDDA
authorization, with a batch number, student number, type, bank branch code,
bank code, account number, payee name, record status and eDDA creation date).
The records are indexed two ways: by student number/type and by GIRO account
number.

This module is a subfile enquiry with three possible search key modes:

| Mode | Key | Description |
|---|---|---|
| 1 | Student Number | Start at a specific student number (type 1) |
| 2 | Student Account Number | Start at a specific GIRO account number |
| 3 | Waiting List Class School | Start at the (user's) school's waiting list classes |

Mode 3 is the default when the module is opened from the menu: the search
starts at the signed-on user's own school (looked up from the user's menu
preference and the user's school authorisation list). The user may also filter
the displayed lines by record status (default "E"; blank = all).

## 2. How to Access This Module

- From the menu: select **GIRO eDDA Confirmed A/C Enquiry** (S564). The menu
  runs SPM227CL, which passes the "no specific student" sentinel
  (99999999), type 1 and batch 0, and calls SPM227.
- A calling program may also run SPM227 directly with a specific student
  number and type (and a batch number) to position the enquiry and receive the
  user's selection back (caller mode).
- The CLP performs no SGM580/GETUSR authority check; inside the program the
  signed-on user's menu preference record is read to determine the user's
  school.

## 3. User Stories

Short list -- full stories in `SPM227-User-Stories.md`:

1. US-001 View confirmed eDDA accounts for my school
2. US-002 Search by student number
3. US-003 Search by GIRO account number
4. US-004 Filter the list by record status
5. US-005 Open the student class enquiry from a line
6. US-006 Select a line (caller mode)
7. US-007 See invalid-entry errors

## 4. Business Rules

### BR-001: No program-level authority check in the CLP
The CLP (SPM227CL) contains no call to an authority program (no SGM580, no
GETUSR). It only builds the three parameters and calls SPM227. Access is
enforced by the calling menu and by IBM i object authority; the program
additionally scopes the default search to the signed-on user's own school.
Source: SPM227CL (whole file); SPM227.RPG MENUPRF/SCHUALL1 defaults.

### BR-002: Default search is the user's own school (key mode 3)
On start, the program reads the signed-on user's menu preference record
(MENUPRF) to obtain the user number; if present, it reads the user's school
authorisation list (SCHUALL1) to obtain the user's school number, and looks up
the school short name in the store table (TBLSTR). The search key mode is set
to 3 ("Waiting List Class School") and the search starts at that school. If the
user has no preference or no school authorisation, the start school is 0.
Source: SPM227.RPG lines 68-85 (MENUPRF/SCHUALL1/TBLSTR chains) and SETSRC (mode 3 sets the school to the user's default school).

### BR-003: Record status filter defaults to "E"; blank means all
The "Select rec base on rec status" field defaults to the character E (its
description is looked up in the record status table SWGSTS via TBLF04). When a
status is entered, only lines with that status are displayed; a blank status
displays all lines. An entered status that is not a valid table value is
rejected with the message "Please enter valid record status or blank."
Source: SPM227.RPG lines 87-104 (default E + TBLF04 description) and lines 217-232 (status validation and LDSFLE filter).

### BR-004: Student number must exist (key mode 1)
In key mode 1, if a student number is entered it must exist in the student
master file; the student's concatenated name is then shown next to the field.
A student number that does not exist is rejected with the message "Student
number does not exist."
Source: SPM227.RPG lines 179-194 (SSTMST chain + SST508 name build + error 01).

### BR-005: School must exist in the store table (key mode 3)
In key mode 3, if a school number is entered it must exist in the store table
(TBLSTR); the school short name is then displayed. A school number that does
not exist is rejected with the message "Please enter valid school code."
Source: SPM227.RPG lines 199-207 (TBLSTR chain + error 04).

### BR-006: In key mode 3, only lines for the entered school are shown
In key mode 3, each candidate line's batch is checked: the batch's waiting-list
class (via the waiting-list detail file SSTWGD and the class master SGMCLS)
must belong to the entered school number; lines from other schools are skipped
silently. If no school is entered, the check is bypassed.
Source: SPM227.RPG LDSFLE mode-43 block (SSTWGD SETLL/READES + SGMCLS chain + school comparison).

### BR-007: "S" opens the student class enquiry for the selected student
Marking a line with "S" and confirming calls the Student Class Enquiry program
(SST604) with the selected line's student number (the remaining parameters are
passed as 0, 0 and blank). This capability was added 29/03/2022 ("Allow to view
student class details").
Source: SPM227.RPG lines 260-268 (29032 change; SEL = 'S' branch calling SST604).

### BR-008: "X" returns the selection to the caller (caller mode only)
When SPM227 is called with a specific student number (not the 99999999
sentinel), the "return mode" indicator is on; marking a line with "X" then
copies the selected line's student number, the key type and the batch number
into the program's output parameters and ends. From the menu (sentinel value)
the "X" selection is ignored and the mark is cleared.
Source: SPM227.RPG lines 111-117 (return-mode indicator) and lines 270-277 (SEL = 'X' test with the indicator).

### BR-009: Dates are stored year-month-day and shown day-month-year
The eDDA creation date is stored as a numeric year-month-day value and is
converted to day-month-year display format by DAT507. The header date is the
system date with century (DAT508).
Source: SPM227.RPG LDSFLE (DAT507 call on the eDDA creation date) and lines 126-134.

### BR-010: Page size is 11 lines
The subfile holds 12 records and displays 11 per page. Note: in the staged
source the roll-key (next page) handler in the main loop is commented out, so
the ability to page beyond the first 11 lines in the current build is not
provable from source (see Known Gaps).
Source: SPM227FM.DSPF (SFLSIZ(0012) / SFLPAG(0011)); SPM227.RPG main loop (03 handler commented out).

### BR-011: Key-switching and key-list commands are not active in the staged source
The command-line prompts advertise "Cmd 04 = Search Key Fields" (a screen
listing the three available keys) and "Cmd 05 = Toggle" (cycle the active key).
In the staged source the handlers for both commands are commented out (as is
the code inside the toggle subroutine that actually sets the active-key
indicators), so the only demonstrably active search is the default mode 3 from
the user's school, with the record-status filter. The mode 1 and mode 2
positioning and validation code is present but has no active user command
routing to it in the staged source.
Source: SPM227.RPG lines 155-174 (commented-out 04/05/03 handlers) and lines 445-465 (TOGGLE subroutine with the indicator-setting loop commented out).

### BR-012: Read-only access to all files
The module performs only chains, keyed positioning and relative reads; no
write, update or delete exists in the staged source.
Source: SPM227.RPG file specs (all IF E / K) and operations.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: GIRO eDDA Confirmed A/C Enquiry S564] --> B[SPM227CL: student 99999999, type 1, batch 0]
    B --> C[SPM227 entry: fetch system name, menu user number]
    C --> D[Resolve user school from SCHUALL1 and short name from TBLSTR]
    D --> E[Default key mode 3: Waiting List Class School at user school, status filter E]
    E --> F{Validate entered fields}
    F -- errors --> G[Show error message, re-display]
    G --> F
    F -- OK --> H[Position file by active key, load page of 11 lines]
    H --> I[Per line: keep only matching status; in mode 3 keep only lines of the entered school]
    I --> J[Resolve student name, format eDDA creation date]
    J --> K{User action}
    K -- CHG: new search --> F
    K -- S on a line --> L[Open Student Class Enquiry SST604 for that student]
    L --> K
    K -- X on a line, caller mode --> M[Return student, type and batch to caller]
    M --> N[End]
    K -- Cmd 01 --> N
```

## 6. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Key mode 1: entered student number must exist in the student master | "Student number does not exist." | SPM227.RPG lines 179-194 |
| V-2 | Key mode 3: entered school number must exist in the store table | "Please enter valid school code." | SPM227.RPG lines 199-207 |
| V-3 | Record status: must be a valid SWGSTS table value or blank | "Please enter valid record status or blank." | SPM227.RPG lines 217-232 |
| V-4 | Select column accepts only X/E (CHECK(ER)); other characters are cleared on confirm | (none) | SPM227FM.DSPF; SPM227.RPG selection loop |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| GIRO eDDA confirmed account (by student) | SSTWGHL1 | Read-only subfile source; keyed by student number and type |
| GIRO eDDA confirmed account (by account) | SSTWGHL2 | Read-only subfile source; keyed by GIRO account number |
| Waiting list detail | SSTWGD | Read-only; maps a batch number to its waiting-list class |
| Class master | SGMCLS | Read-only; the class's school number (mode 3 school filter) |
| Student master | SSTMST | Read-only; validates the student number and supplies name parts |
| Store | TBLSTR | Read-only; validates the school number and supplies the short name |
| User school authorisation | SCHUALL1 | Read-only; the signed-on user's school |
| Menu user preference | MENUPRF | Read-only; the signed-on user's user number |
| System control | MENUCTL | Read-only; system name for the header and command line |
| Record status table (SWGSTS) | via TBLF04 | Lookup of the record status character description |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM227 | Main subfile enquiry program (called by SPM227CL) | Available (staged in this module's folder) |
| DAT508 | System date with century (header) | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY) | Available (CTLSRC) |
| TBLF04 | Business table lookup (record status description) | Available (MMSRC) |
| SST508 | Concatenate the student's name parts | Available (CTLSRC / staged) |
| SST604 | Student Class Enquiry (opened by the "S" selection) | Available (staged folder) |
| SPM775 | Waiting A/C detail (commented-out "I" selection, superseded by "S") | Not found |

### Database Files Used

| File | Access |
|---|---|
| SSTWGHL1 | SETLL by student number and type; READ ahead |
| SSTWGHL2 | SETLL by GIRO account number; READ ahead |
| SSTWGD | SETLL/READ by batch number (mode 3 school check) |
| SGMCLS | CHAIN by class number (mode 3 school check) |
| SSTMST | CHAIN by student number (validation + name) |
| TBLSTR | CHAIN by school number (validation + short name) |
| SCHUALL1 | CHAIN by user number (user's school) |
| MENUPRF | CHAIN by signed-on user (user number) |
| MENUCTL | CHAIN (key 1) |
| SCHUAL | CHAIN in commented-out authorisation block |

## 9. Security and Authorization

- The CLP performs NO SGM580/GETUSR authority check (BR-001).
- The program reads the signed-on user's menu preference (MENUPRF) and school
  authorisation list (SCHUALL1) to scope the default search to the user's own
  school; this is a defaulting/scope mechanism, not an access decision for the
  whole screen.
- An authorisation message "You are not authorised to access this school."
  (error 03) exists in the message table, but the code that raised it (a chain
  of the school authorisation file) is commented out in the staged source.
- All files are opened read-only in practice (see BR-012).

## 10. Error Messages

| # | Message | Trigger |
|---|---|---|
| 01 | Student number does not exist. | Key mode 1, unknown student number |
| 02 | Please enter valid record status or blank. | Record status not in the SWGSTS table |
| 03 | You are not authorised to access this school. | Defined in the table; the only code referencing it is commented out in the staged source |
| 04 | Please enter valid school code. | Key mode 3, unknown school number |

Errors are shown in the red message line at the top of the screen and the
screen re-displays; they do not end the program.

## 11. Known Gaps and Business Risks

- **Inactive search keys**: the toggle (Cmd 05) and search-key-list (Cmd 04)
  handlers are commented out in the staged source, as is the code that sets the
  active-key indicators; the student-number and account-number key modes have
  no active command routing. The DSPF still defines CF04/CF05 and shows their
  prompts, so the user sees commands that have no effect. The exact intended
  runtime behaviour (e.g. whether a compiled build differs from the staged
  source) is not provable from the staged source.
- **Paging**: the roll-key (next page) handler in the main loop is commented
  out; whether the current build can page beyond 11 lines is not provable from
  the staged source.
- **Stale command prompt**: the command line still shows "I- Waiting A/C
  Dtl" (the old selection, whose SPM775 call is commented out) alongside the
  new "S- Student Class Enq" prompt.
- **SPM775 not staged**: the superseded "I" selection target is marked Not
  found.
- **File definitions not staged**: SSTWGHL1, SSTWGHL2, SSTWGD, TBLSTR and the
  record status table definition are not fully staged (TBLSTR/SCHUALL1/SGMCLS/
  SSTMST definitions ARE staged in the shared library area).
- **No CLP authority check**: access relies on menu and object authority plus
  the user-school defaulting.

## 12. Considerations for Modernisation

- Restore (or formally remove) the key-toggle and key-list commands so the
  advertised F4/F5 functions match the code, and re-test paging.
- Replace the three physical key modes (two index files + one filter) with a
  single searchable table and server-side filtering.
- Move the user-school scoping into an explicit authorisation check so the
  security posture is visible in source; remove or re-enable the commented-out
  school-authorisation chain.
- Remove the stale "I- Waiting A/C Dtl" prompt and the SPM775 call remnants.
- Convert numeric YYYYMMDD date fields to native dates.

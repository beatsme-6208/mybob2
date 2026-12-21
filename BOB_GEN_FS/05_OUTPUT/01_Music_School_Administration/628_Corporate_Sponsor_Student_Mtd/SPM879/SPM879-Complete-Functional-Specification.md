# SPM879 -- Corporate Sponsor Student Mtd
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**Corporate Sponsor Student Mtd** (menu S628) is the entry point for working with
corporate sponsor students. A corporate sponsor is a customer (typically a company)
whose people study at the school. The module lets a school administration user enter
or search the sponsor's customer number, see the sponsor name, and then either add new
student master records for that sponsor (Cmd 07, one after another in an immediate
re-entry loop) or open student master maintenance in change mode (Cmd 08).

The controller authorises the user through the standard school user check (SGM580,
group 'SCH', minimum level 1) -- notably with program name 'SPM865', not its own ID --
and then runs the main program with no parameters. The main program does no direct
data writes; all student record changes happen inside the called programs SST511
(student add) and SST500 (student maintenance, via its controller SST500CL, which runs
a second SGM580 check under program name 'SST500').

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM879CL.CLP | 27 | Controller: SGM580 auth (PRGNM 'SPM865'), call to SPM879 |
| SPM879.RPG | 151 | Main program: entry screen, customer validation, dispatch to search/add/maintenance (staged member has no D-spec section) |
| SPM879FM.DSPF | 240 | Display file: SCRN1 (entry), SCRN2 (student detail layout, not referenced) |

Source header (SPM879.RPG): Created By Tay Lai Hoon Janice (Janice Tay), 23/06/2005;
Yamaha Req "Corporate Sponsor Student Master Maintenance"; modification 161105 TAYLH
"Add para for SST511".

### 1.2 Scope

In scope: the controller call chain and authorisation, the entry screen, all
entry-level validations, the customer search loop, the student add flow (Cmd 07) and
the student maintenance dispatch (Cmd 08) as visible from this module's boundary.
Out of scope / not traceable: the internal screens, validations and writes of SST511
(student add) and SST500 (student maintenance) -- "Unable to determine from source
code." (both not staged); the declarations of internal fields of SPM879 (the staged
member contains no D-specification section) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SPM879CL (CLP, controller)

1. Declares control variables: minimum level 1, internal number 0, program name
   'SPM865', and the returned user level, school number, special level and cancel code.
2. Retrieves the signed-in user profile (RTVUSRPRF).
3. Calls SGM580 with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM
   &SPELVL) -- group 'SCH', user profile, minimum level 1, program name 'SPM865'. If
   the returned cancel code is not 'OK', the program jumps to END and stops.
4. Calls SPM879 with no parameters.
5. Ends (END label).

### 2.2 SPM879 (RPG, main program)

A fixed-format OPM display program (151 lines as staged; no D-spec section). It:

- chains the menu user profile (MENUPRF) with the signed-in user to derive the acting
  user number (as written: zero when the profile is found, copied from the profile's
  user number field when it is not -- see BR-003);
- loads the menu control record (key '1') for the header control and command help text;
- obtains the system date with century (DAT508), converts it for display (DAT507, DMY
  display / YMD storage) and loads the system time;
- runs the entry screen loop (EXFMT SCRN1) with the customer number validation (V01/V02);
- dispatches Cmd 03 (customer search via ARR830 in a loop), Cmd 07 (student add via
  SST511 in add mode, immediate re-entry loop) and Cmd 08 (student maintenance via
  SST500CL);
- prepares the success message ("Student# ... created successfully. Continue for new
  rec.") after an accepted add, using GETALP to convert the new student number to
  text.

Subroutines: GETALP (numeric student number to alphabetic, left-justified, for the
success message).

### 2.3 SPM879FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: date/time header, control text, customer number (editable, Z edit code), sponsor name display, error line, command help line. Keys: Cmd01 (Return), Cmd03 (Search Customer), Cmd07 (Add New Student Master), Cmd08 (Mtd Student Master) |
| SCRN2 | Student detail layout (name, addresses, postal/state/country, phones, e-mail, birth date/age, gender, marital status, race, NRIC/BC/PP, nationality, citizenship, mail status) -- defined in the display file but NOT referenced by the staged program |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date and time, the header control text (from the menu
control file), the customer number input, the sponsor name display and the command help
line at the bottom (Cmd 01 = Return, Cmd 03 = Search Customer, Cmd 07 = Add New
Student Master, Cmd 08 = Mtd Student Master).

Sequence per screen entry:

1. The command key is cleared and the error line is blanked (the error line is blanked
   AFTER the screen display, so a previously prepared success message remains visible
   on the screen for this pass).
2. Cmd 01 (Return): end the program.
3. Cmd 03 (Search Customer): open the customer index search (ARR830) in a loop -- the
   search is repeated until a non-zero customer number is selected; the selected number
   fills the customer number field.
4. Cmd 08 (Mtd Student Master): call the student maintenance controller (SST500CL);
   return to the entry screen when it ends.
5. Customer number validation (every pass):
   - zero/blank -> error 01 "Customer # must be entered."; name display cleared;
     customer number field flagged (highlight/prompt); back to the entry screen.
   - non-zero -> chain the customer master (ARCUST). As written: FOUND -> error 02
     "Customer # is not valid." and back to the entry screen; NOT FOUND -> the sponsor
     name display is filled (business name if present, otherwise the name compressed
     from first, middle/last and last/maiden parts via ARR004) and the commands are
     available.
6. Cmd 07 (Add New Student Master): with the customer number that passed the step-5
   check, open a student add session (section 3.3).

### 3.2 Customer Search (Cmd 03)

The search call passes the current customer number, the "allow inquiry" flag 'N'
(in-search customer detail inquiry disabled) and a zero invoice/return value; it
repeats until the returned customer number is non-zero, then copies it to the customer
number field and resumes the entry screen. The search's own screens and selection
behaviour come from ARR830 (staged; documented from its source).

### 3.3 Student Add Flow (Cmd 07)

The program calls SST511 with eight named parameters: the acting user number (from the
menu user profile), go-to-page value 1, the student number (initialised to 0, returned
by SST511), the add flag 'A', the command key (initialised to blank, returned by
SST511), the sponsor customer number, the membership value 0 and a blank control flag.

- If SST511 returns a command key other than Return (record accepted): the student
  number is converted to alphabetic form (GETALP, left-justified) and overlaid into the
  third error message text ("Student# ... created successfully. Continue for new
  rec."), which is placed on the error line; the program then IMMEDIATELY calls SST511
  again (a fresh add session, student number re-initialised to 0) for the same
  customer. The success message becomes visible when the entry screen is next shown.
- If SST511 returns Return (no record accepted): control returns to the entry screen.
- The student add session's screens and rules are "Unable to determine from source
  code." (SST511 not staged).

### 3.4 Student Maintenance Dispatch (Cmd 08)

SST500CL (staged controller) retrieves the user profile, runs its own SGM580 check
(group 'SCH', minimum level 1, program name 'SST500') and, on 'OK', calls SST500 with
the internal user number, student number 0, membership number 0, a blank control flag
and a blank add flag (change mode). Control returns to the SPM879 entry screen when the
maintenance run ends. SST500's screens and rules are "Unable to determine from source
code." (SST500 not staged).

## 4. Logical Application Structure

```
Menu S628
  +-- SPM879CL (controller)
      +-- SGM580 ............ school user authority gate (PRGNM 'SPM865')
      +-- SPM879 ............ main program (called with no parameters)
            +-- MENUPRF .............. user number source (chain by signed-in user)
            +-- MENUCTL .............. control / command help text (chain key '1')
            +-- DAT508, DAT507 ....... system date with century + display format
            +-- ARR830 ................ customer index search (Cmd 03)
            +-- ARR004 ................ name compression for the name display
            +-- ARCUST ................ customer master (name display + validity check)
            +-- SST511 ................ student add, Cmd 07 (add mode, re-entry loop)
            +-- SST500CL ............. student maintenance controller, Cmd 08
            |     +-- SGM580 .......... second auth gate (PRGNM 'SST500')
            |     +-- SST500 .......... student maintenance program (change mode)
            +-- GETALP ................ student number to alpha (success message)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
(under program name 'SPM865'). Only an authorised user reaches the entry screen. The
entry screen always requires a customer number: a zero number is rejected with
"Customer # must be entered."; a non-zero number is checked against the customer
master, and -- as the code is written -- a number found there is rejected with
"Customer # is not valid." while a number not found there displays the sponsor name
(business name, or the compressed personal name) and enables the commands. Cmd 03
searches for a customer number (repeated until one is selected). Cmd 07 opens the
student add session for that customer; each accepted student immediately opens the next
add session, and the "created successfully" confirmation appears on the entry screen
after the user returns from a session. Cmd 08 opens student master maintenance (with
its own SGM580 check under 'SST500'). Cmd 01 ends the run. The module itself writes no
data; all student records are created or maintained inside the called programs.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S628 Corporate Sponsor Student Mtd] --> B[Controller SPM879CL]
    B --> C[SGM580 school user auth, group SCH, level 1, program name SPM865]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Run SPM879 with no parameters]
    E --> F[Derive user number from menu user profile, load menu control text, system date and time]
    F --> G[Entry screen: customer number, sponsor name, commands]
    G --> H{Cmd 01 Return}
    H -- yes --> X[End]
    H -- no --> I{Cmd 03 Search Customer}
    I -- yes --> J[ARR830 customer search, repeated until a customer number is selected]
    J --> G
    I -- no --> K{Cmd 08 Mtd Student Master}
    K -- yes --> L[SST500CL runs own SGM580 check, then SST500 in change mode]
    L --> G
    K -- no --> M{Customer number non-zero}
    M -- no --> N[Error: Customer # must be entered]
    N --> G
    M -- yes --> O{Customer number found in customer master, as written}
    O -- yes --> P[Error: Customer # is not valid]
    P --> G
    O -- no --> Q[Display business name or compressed personal name]
    Q --> R{Cmd 07 Add New Student Master}
    R -- no --> G
    R -- yes --> S[Call SST511 in add mode for this customer]
    S --> T{Record accepted in SST511}
    T -- no, Return --> G
    T -- yes --> U[Prepare success message with new student number]
    U --> V[Immediately open a new SST511 add session]
    V --> T
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (END), module not run |
| D2 | Cmd 01 Return pressed | command key | program ends |
| D3 | Cmd 03 Search pressed | command key | ARR830 search loop |
| D4 | Search returned a non-zero customer number | ARR830 result | loop repeats the search |
| D5 | Cmd 08 Mtd Student Master pressed | command key | SST500CL maintenance run |
| D6 | Customer number non-zero | entry input | error 01, name display cleared, field flagged |
| D7 | Customer number chain to customer master -- FOUND (as written) | ARCUST chain indicator | error 02 "Customer # is not valid." |
| D8 | Business name field not blank (on the not-found branch) | ARCUST business name | name display from ARR004-compressed name parts |
| D9 | Cmd 07 Add New Student Master pressed | command key (KG gate) | return to entry screen |
| D10 | SST511 returned command key other than Return | CMDKEY | success message prepared; new add session opened |
| D11 | SST500CL auth returns 'OK' (inside Cmd 08 path) | SGM580 under 'SST500' | SST500 not run (behaviour inside SST500CL after failure: "Unable to determine from source code." beyond the staged IF) |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (module not run) |
| Authorising | SGM580 'OK' | Entry screen (initialisation done) |
| Entry screen | Cmd 01 Return | Ended |
| Entry screen | Cmd 03 | Customer search (loops until a number is selected) |
| Entry screen | Cmd 08 | Student maintenance (own auth gate) |
| Entry screen | Cmd 07 with eligible customer number | Student add session (SST511) |
| Entry screen | customer number zero / invalid (as written) | Entry screen (error shown) |
| Student add session | record accepted | Success message prepared; new add session |
| Student add session | Return without accepting | Entry screen |
| Student maintenance | ends | Entry screen |

## 8. Business Rules

(Embedded in full from `SPM879-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required, Checked Under Program Name 'SPM865'
Before any module processing, the controller retrieves the signed-in user profile and
checks it against the school user authority table: group 'SCH', the user profile,
minimum access level 1 (initialised to 1), and program name **'SPM865'** (the
controller declares PRGNM = 'SPM865', not its own name). If the returned cancel code
is not 'OK', the controller jumps to its end label and the module never runs. No
screen is displayed and no message is produced on failure.
Source: SPM879CL.CLP lines 4-19 (DCL &MINLVL 1; DCL &PRGNM 'SPM865'; RTVUSRPRF;
CALL SGM580 'SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL;
IF &CANCOD *NE 'OK' GOTO END).

### BR-002: The Main Program Is Called With No Parameters
After authorisation succeeds, the controller calls SPM879 with no parameters. The
internal user number, user level, school number and special level returned by SGM580
stay in the controller and are not passed to the main program; the main program
re-derives the user identity itself (see BR-003).
Source: SPM879CL.CLP line 25 (CALL PGM(SPM879) with no PARM list).

### BR-003: The User Number Is Derived From The Menu User Profile
On start-up the program chains the menu user profile file (MENUPRF) with the signed-in
user ID. As the code is written: if the chain succeeds, the internal user number used
later is set to zero; if the chain fails, the internal user number is copied from the
profile's user number field. The internal user number is passed to the student add
program as the acting user. The apparent inversion of the chain indicators (zero on
found, copied value on not found) is documented as written; the business intent is
"Unable to determine from source code." (the same pattern appears in other legacy
programs of this system).
Source: SPM879.RPG lines 32-34 (CHAIN MENUPRF, indicator 95; N95 -> Z-ADD MENUSR
INUSR#; 95 -> Z-ADD 0 INUSR#); line 115 (INUSR# passed to SST511).

### BR-004: System Date And Time Are Displayed
The system date is obtained with the century included (utility DAT508) and converted
to a display format (utility DAT507, DMY display / YMD storage). The current system
time is also loaded. Both are shown in the screen header.
Source: SPM879.RPG lines 41-53 (CALL DAT508 -> SCDATE; CALL DAT507 with 'DMY' input /
'YMD' output -> INDATE/OTDATE; TIME -> TTIME).

### BR-005: Control And Command Text Comes From The Menu Control File
On start-up the program opens the menu control file, chains its control record (key
'1') and closes the file. The control record supplies the on-screen header control
text and the command help line shown at the bottom of the entry screen.
Source: SPM879.RPG lines 36-38 (OPEN MENUCTL; CHAIN '1'; CLOSE MENUCTL); SPM879FM.DSPF
CTLCTR / CTLSCR fields.

### BR-006: A Customer Number Is Mandatory On The Entry Screen
On every pass of the entry screen the entered customer number is checked: if it is
zero (nothing entered), the error "Customer # must be entered." is shown, the customer
name display is cleared and the customer number field is flagged for attention
(highlight/prompt attribute via the display file). The user must return to the entry
screen and enter a number.
Source: SPM879.RPG lines 83-87 (WPSSNM IFEQ *ZEROS -> MOVEL ERROR message 01; SETON
21; GOTO START); SPM879FM.DSPF lines 40-44 (WPSSNM attributes keyed on indicator 21).

### BR-007: Customer Number Validity Against The Customer Master
A non-zero customer number is chained to the customer master file (ARCUST). As the
code is written:
- If the customer number IS found in the customer master, the error "Customer # is not
  valid." is shown and the user returns to the entry screen.
- If the customer number is NOT found, the sponsor name display is filled: with the
  business name when that field is not blank, otherwise with the person's name
  compressed from first, middle/last and last/maiden name parts (utility ARR004). The
  user may then continue to the commands.

Read literally, the module rejects customer numbers that exist in the customer master
and proceeds with numbers that do not -- consistent with the idea that a new corporate
sponsor is not yet a customer master record. The intent of the check, and the apparent
inversion of the chain indicator relative to the error text, are "Unable to determine
from source code." and are flagged in Technical Observations (section 23.4).
Source: SPM879.RPG lines 88-110 (CHAIN ARCUST, indicator 96; N96 branch: CSBUSN or
ARR004-built name -> WPSSNT; 96 branch: MOVEL ERROR message 02; NKG gate to the
NEWREC tag).

### BR-008: Cmd 03 Searches The Customer Number
Cmd 03 (Search Customer) calls the customer index search program (ARR830) with the
current customer number, with the "allow inquiry" flag set to 'N' (the in-search
customer detail inquiry is disabled for this call), and repeats the call in a loop
until a non-zero customer number is returned; the selected number then fills the
customer number field. (The in-search behaviour of ARR830 -- search screens, selection
-- is documented from its staged source; the caller's observable contract is the
loop-until-number behaviour above.)
Source: SPM879.RPG lines 65-75 (KC DO: Z-ADD 0 QPSSNM; CALL ARR830 PARM WPSSNM / 'N' /
0; QPSSNM CABEQ 0 START; Z-ADD QPSSNM WPSSNM; ENDDO).

### BR-009: Cmd 07 Adds A New Student Master Record For The Sponsor Customer
When the entry screen is displayed for a customer number that passed the BR-07 check
(i.e. not found in the customer master) and the user presses Cmd 07 (Add New Student
Master), the program calls the student master maintenance program (SST511) in add mode
with: the internal user number (BR-003), a "go to page" value of 1, a student number
initialised to zero (returned by SST511), the add flag 'A', a command key initialised
to blank (returned by SST511), the sponsor customer number, a membership value of 0 and
a control flag of blank.
- If SST511 returns a command key other than Return (the record was accepted), the
  program converts the returned student number to alphabetic form (utility GETALP,
  left-justified), assembles the message "Student# <number> created successfully.
  Continue for new rec." and immediately calls SST511 again (a fresh add session for
  the same customer). The success message becomes visible when the entry screen is
  next displayed (it is cleared at the start of the next screen pass).
- If SST511 returns Return (no record accepted), control goes back to the entry screen.
The internal screens and validation rules of SST511 are "Unable to determine from
source code." (SST511 not staged).
Source: SPM879.RPG lines 111-131 (NEWREC tag: Z-ADD 0 WSNUMB/OUTNM3; CALL SST511 with
8 PARMs; CMDKEY IFNE 'KA' -> EXSR GETALP; MOVEL ERROR message 3; MOVEL XALPHA ERRSTU;
GOTO NEWREC; ELSE GOTO START); subroutine GETALP lines 138-146.

### BR-010: Cmd 08 Opens Student Master Maintenance In Change Mode
Cmd 08 (Mtd Student Master) calls the student maintenance controller (SST500CL). That
controller (staged) performs its own school user authority check -- SGM580, group
'SCH', minimum level 1, program name 'SST500' -- and then runs program SST500 with a
blank control flag and blank add flag (change mode), a student number of 0 and a
membership number of 0. When the maintenance run ends, control returns to the SPM879
entry screen. The screens and rules inside SST500 are "Unable to determine from source
code." (SST500 not staged).
Source: SPM879.RPG lines 76-80 (KH DO: CALL SST500CL; GOTO START; ENDDO);
SST500CL.clp lines 25-35 (RTVUSRPRF; CALL SGM580 'SCH' ... 'SST500'; CALL SST500 with
&INNBR, &STD# 0, &XMEM# 0, &CTLFLG ' ', &ADDFLG ' ').

### BR-011: Cmd 01 Returns And Ends
Cmd 01 (Return) on the entry screen ends the program. The module itself performs no
direct data writes; all student record changes happen inside the called programs
(SST511 / SST500), so returning leaves no partial state in this module.
Source: SPM879.RPG lines 62-63 (KA -> GOTO END; SETON LR).

## 9. User Stories

(Embedded in full from `SPM879-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can work with corporate sponsor
students.
Acceptance criteria:
- The controller retrieves the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SPM865' -- the authority
  check runs under another program's ID, not the controller's own).
- If the check does not return 'OK', the controller ends immediately; no screen is
  shown and no message is displayed.
- On success, the controller runs the main program (SPM879) with no parameters.

### US-002 | See the system date, time and control text on the entry screen
As a **school administration user**, I want the entry screen to show the current date,
time and the standard control/help text, so that I know the context of what I am
recording.
Acceptance criteria:
- The screen header shows the system date (fetched with century and formatted for
  display) and the current system time.
- The header control text and the command help line at the bottom come from the menu
  control file (control record key '1').

### US-003 | Enter the sponsor customer number, or find it by searching
As a **school administration user**, I want to enter the corporate sponsor's customer
number or look it up, so that I can target the right sponsor quickly.
Acceptance criteria:
- I can type the customer number into the entry screen.
- Cmd 03 (Search Customer) opens the customer index search (ARR830); the in-search
  customer detail inquiry is disabled for this call.
- The search is repeated until I select a customer number; the selected number then
  fills the customer number field on the entry screen.

### US-004 | Have the customer number validated and see the sponsor name
As a **school administration user**, I want the customer number I enter to be checked
and the sponsor's name shown, so that I can confirm I have the right sponsor before
adding students.
Acceptance criteria:
- If the customer number is zero (not entered), the error "Customer # must be
  entered." is shown and the customer number field is flagged for attention.
- A non-zero customer number is checked against the customer master. As the code is
  written: if the number IS found in the customer master, the error "Customer # is not
  valid." is shown and I stay on the entry screen; if the number is NOT found, I may
  proceed to the commands.
- The sponsor name display shows the business name when available, otherwise the
  person's name compressed from the first, middle/last and last/maiden name parts.
- The intent of the found/not-found behaviour and the apparent inversion of the check
  against its error text are flagged in the Business Rules Wiki (BR-007) as "Unable to
  determine from source code."

### US-005 | Add a new student master record for the sponsor customer
As a **school administration user**, I want to create a new student master record for
the corporate sponsor I have entered, so that the sponsor's students can be registered
against the sponsor customer.
Acceptance criteria:
- With a customer number displayed that passed the BR-007 check, Cmd 07 (Add New
  Student Master) opens the student master maintenance program (SST511) in add mode.
- The call carries: my internal user number (derived from the menu user profile),
  "go to page" value 1, a student number starting at 0, the add flag 'A', the sponsor
  customer number, membership 0 and a blank control flag.
- The internal screens and validation rules of the student add session are "Unable to
  determine from source code." (SST511 not staged).
- If I return from the session without accepting, I am back on the entry screen with
  no record created by this module.

### US-006 | Keep adding students for the same sponsor without re-entry
As a **school administration user**, I want to add several students for the same
sponsor in one sitting, so that batch set-up for a corporate sponsor is fast.
Acceptance criteria:
- When a student record is accepted in the add session, the system converts the new
  student number to text and prepares the message "Student# <number> created
  successfully. Continue for new rec."
- A new add session for the same customer opens immediately afterwards, so I can add
  the next student without re-entering the customer number.
- The success message becomes visible on the entry screen when I next return to it (it
  is cleared at the start of the next screen pass).

### US-007 | Maintain existing student master records
As a **school administration user**, I want to open student master maintenance for
existing records, so that I can correct or update student data.
Acceptance criteria:
- Cmd 08 (Mtd Student Master) calls the student maintenance controller (SST500CL).
- The controller performs its own school user authority check (SGM580, group 'SCH',
  minimum level 1, program name 'SST500'); if I fail it, the maintenance program does
  not run.
- The maintenance program (SST500) runs in change mode (blank add flag, blank control
  flag, student number 0, membership number 0).
- When the maintenance run ends, I am returned to the Corporate Sponsor Student Mtd
  entry screen.
- The screens and rules inside the maintenance program are "Unable to determine from
  source code." (SST500 not staged).

### US-008 | Leave the module without making changes
As a **school administration user**, I want to leave the module at any point, so that
I can exit once my work for the sponsor is done.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run.
- This module performs no direct data writes; all student record changes happen inside
  the called student programs, so returning leaves no partial state.

## 9A. Embedded ERD (Business View)

(Full content of `SPM879-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Customer Master | ARCUST | Customer number | The corporate sponsor; validity check and name display source |
| Menu User Profile | MENUPRF | User profile (signed-in user) | Source of the acting user number passed to the student add program |
| Menu Control | MENUCTL | Control key '1' | Header control text and command help line for the entry screen |
| Student Master | Managed by SST511 / SST500 (file not staged) | Student number | The record created (Cmd 07) or maintained (Cmd 08) for the sponsor customer |
| Student Household | Managed via SST500 (file not staged) | Unable to determine from source code | Maintained through the Cmd 08 maintenance program per its module title |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER_MASTER ||--o{ STUDENT_MASTER : "sponsors via customer number"
    MENU_USER_PROFILE ||--o{ STUDENT_MASTER : "user number recorded on creation"
    STUDENT_MASTER ||--o{ STUDENT_HOUSEHOLD : "household maintained via SST500"

    CUSTOMER_MASTER {
        numeric CustomerNumber
        string FirstName
        string MiddleLastName
        string LastMaidenName
        string BusinessName
    }
    MENU_USER_PROFILE {
        string UserProfile
        numeric UserNumber
        string DefaultMenu
    }
    MENU_CONTROL {
        char ControlKey
        string HeaderControlText
        string CommandHelpText
    }
    STUDENT_MASTER {
        numeric StudentNumber
        numeric SponsorCustomerNumber
        numeric Membership
        numeric ActingUserNumber
    }
    STUDENT_HOUSEHOLD {
        string Details
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Customer Master (ARCUST)

Staged file definition (`_SUBPROGRAMS/ARCUST.pf`); fields as referenced by this module:

| Field | Type | Business meaning |
|---|---|---|
| CSNUMB | Numeric 9 0 | Customer number (unique key; the corporate sponsor number) |
| CSFRST | Char 12 | First name (personal customer) |
| CSLAST | Char 16 | Middle or last name |
| CSMAID | Char 16 | Last or maiden name |
| CSBUSN | Char 30 | Business name -- present when the customer is a business (the typical corporate sponsor); shown in the name display when not blank |

#### 9A.3.2 Menu User Profile (MENUPRF)

Staged file definition (`_SUBPROGRAMS/MENUPRF.pf`); fields as referenced by this module:

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User profile, unique key (chained with the signed-in user ID) |
| MENUSR | Numeric 5 0 | User number -- source of the acting user number passed to the student add program (see BR-003 for the as-written indicator behaviour) |
| MENDEF | Char 6 | Default menu (not used by this module) |

#### 9A.3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char 1 | Control record (key '1' chained at start-up) |
| Header control text | Char 40 | Displayed at the top of the entry screen (CTLCTR) |
| Command help text | Char 78 | Command help line at the bottom of the entry screen (CTLSCR) |

(Exact control-record field mapping beyond the display-file field sizes is "Unable to
determine from source code." for the parts of MENUCTL not referenced by the staged
RPG.)

#### 9A.3.4 Student Master (managed by SST511 / SST500)

The physical file is not staged. Attributes listed are those passed across the program
boundary by this module:

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric 8 0 | Assigned/returned by the add session (SST511 OUTNM3 parameter; shown in the success message) |
| Sponsor customer number | Numeric 9 0 | The corporate sponsor customer number (SST511 OUTNM9 parameter) |
| Membership | Numeric 9 0 | Passed as 0 in this module (SST511 MBRSHP parameter) |
| Acting user number | Char 50 | The user number from the menu user profile (SST511 OUTNM1 parameter; see BR-003) |
| Add / change flag | Char 1 | 'A' (add) from this module via SST511; blank (change) via SST500CL to SST500 |

#### 9A.3.5 Student Household (managed via SST500)

Not staged. The Cmd 08 path runs SST500CL, whose staged module title is "Student
Household Maintenance"; the household entity's layout is "Unable to determine from
source code."

### 9A.4 Relationship Descriptions

- **CUSTOMER_MASTER -- STUDENT_MASTER:** a customer (corporate sponsor) can have many
  student master records; this module creates and maintains those student records
  against the sponsor's customer number (Cmd 07 add via SST511, Cmd 08 maintain via
  SST500). As written, the entry screen only offers the commands for customer numbers
  NOT found in the customer master (BR-007) -- verify in production.
- **MENU_USER_PROFILE -- STUDENT_MASTER:** the acting user number recorded on student
  creation comes from the signed-in user's menu user profile record (as written, see
  BR-003 for the indicator behaviour).
- **STUDENT_MASTER -- STUDENT_HOUSEHOLD:** student household records are maintained
  through the Cmd 08 maintenance program (SST500); the relationship detail is "Unable
  to determine from source code." (file not staged).
- **MENU_CONTROL:** standalone control data; it supplies screen text only and has no
  data relationship to the other entities.

### 9A.5 Key Design Notes

- This module is a hub, not a data writer: it performs no direct writes. All student
  record creation and maintenance happens inside the called programs (SST511, SST500),
  so the module's own file access is strictly read (MENUPRF, MENUCTL, ARCUST) plus the
  display file.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The student-side entities (student master, student household) are deliberately kept
  at the attributes this module can prove; their full layouts live with the SST500/
  SST511 modules, which are not staged for this batch.
- The second display screen (SCRN2) in SPM879FM is a student detail layout (names,
  addresses, phone numbers, birth date, gender, marital status, race, nationality,
  citizenship, NRIC/BC/PP, mail status) that is not referenced by the staged program;
  it is therefore not modelled as a data entity.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Customer number must not be zero/blank on the entry screen | 01 "Customer # must be entered." |
| V02 | Customer number validity against the customer master -- as written: a number FOUND in the customer master is rejected; a number NOT found proceeds to the name display and commands | 02 "Customer # is not valid." |
| V03 | Cmd 03 search: a non-zero customer number must be selected (the search call repeats until one is) | no error text (loop) |
| V04+ | Student record creation and maintenance validations | Inside SST511 / SST500 -- "Unable to determine from source code." (programs not staged) |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Sponsor customer selection | Entry screen | Customer number + sponsor name display |
| New student master record | Via SST511 (Cmd 07) | Created in add mode against the sponsor customer |
| Student master maintenance session | Via SST500CL / SST500 (Cmd 08) | Change mode for existing records |
| Success confirmation | In-session (error line) | "Student# <number> created successfully. Continue for new rec." |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM879FM | Display | read/write | SCRN1 entry screen only (SCRN2 defined, not referenced) |
| MENUPRF | Disk | read (chain by signed-in user) | Acting user number source |
| MENUCTL | Disk | read (chain key '1') | Header control text and command help line |
| ARCUST | Disk | read (chain by customer number) | Name display (business name / name parts) and V02 check |

The module performs no file writes of its own; student records are written (if at all)
inside SST511 / SST500.

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the customer number (typed or via Cmd 03 search, ARR830) and
   issues command keys (01/03/07/08).
2. **Derivation:** acting user number from MENUPRF (chain by signed-in user); control
   and command help text from MENUCTL (control record '1'); system date via DAT508 +
   DAT507; system time via the time opcode; sponsor name from ARCUST (business name, or
   ARR004-compressed name parts).
3. **Validation:** V01 (zero customer number) and V02 (customer master chain, as
   written).
4. **Output / hand-off:** Cmd 07 -> SST511 add session (user number, customer number,
   membership 0, add flag 'A'; returns student number + command key); Cmd 08 ->
   SST500CL -> SST500 change session; success confirmation assembled with GETALP and
   shown on the entry screen error line.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date (century-inclusive, display-formatted) and system time (display only) |
| Header control text (CTLCTR) | From the menu control file (display only) |
| Customer number | Editable numeric (Z edit code); Cmd03 search; highlighted/prompted when an error is raised |
| Sponsor name (40 chars) | Display only; business name or compressed personal name after the customer check |
| Error line (60 chars) | Validation messages 01/02 and the success confirmation 03 |
| Command help line (CTLSCR) | From the menu control file (display only) |
| Keys | Cmd01 Return, Cmd03 Search Customer, Cmd07 Add New Student Master, Cmd08 Mtd Student Master |

### 14.2 SCRN2 -- Student detail layout (defined, not used)

The display file defines a second screen with student name parts, three address lines,
postal code, state/country codes and descriptions, four phone fields, e-mail, birth
date/age, gender, marital status, race, NRIC/BC/PP number, nationality, citizenship and
mail status, with Cmd01 (Return) and Cmd07 (Accept). The staged program never displays
this screen (only EXFMT SCRN1 executes). Its intended use is "Unable to determine from
source code."

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM879CL | School user authority check ('SCH', level 1, PRGNM 'SPM865') | Available |
| 2 | SPM879 | SPM879CL | Main program, called with no parameters | Available (staged) |
| 3 | DAT508 | SPM879 | System date with century | Available (CTLSRC) |
| 4 | DAT507 | SPM879 | Date format conversion (DMY display / YMD storage) | Available (CTLSRC) |
| 5 | ARR830 | SPM879 | Customer index search (Cmd 03, inquiry disabled) | Available (staged) |
| 6 | ARR004 | SPM879 | Compress first/middle/last name parts into a 40-character name | Available (staged) |
| 7 | SST511 | SPM879 | Student master maintenance in add mode (Cmd 07) | Not found |
| 8 | SST500CL | SPM879 | Student maintenance controller (Cmd 08), performs its own SGM580 check | Available (staged) |
| 9 | SST500 | SST500CL | Student maintenance program (change mode) | Not found |
| 10 | GETALP | SPM879 | Student number to alphabetic form (success message) | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM879FM | SCRN1 (used), SCRN2 (defined, not referenced) | SPM879 |

## 17. Error Handling

- V01/V02 failures raise the numbered message on the error line, clear the sponsor name
  display, flag the customer number field for attention (display-file prompt/highlight
  attribute) and return to the entry screen; no data is lost on re-entry.
- The success confirmation (message 03) is prepared after an accepted add and shown on
  the error line when the entry screen next appears; it is cleared in memory at the
  start of the following screen pass.
- The controller has no error handling beyond the SGM580 cancel-code check; a failed
  auth simply ends the program with no message.
- There is no cross-school SGM527 check in this module.
- Failure behaviour inside SST511 / SST500 is "Unable to determine from source code."
  (programs not staged); SST500CL's own behaviour on a failed SGM580 check is to end
  without running SST500 (per its staged IF).

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM **'SPM865'** -- the authority check
  runs under another program's ID, the S631 School Debit Note Creation entry, not the
  controller's own 'SPM879'). This mirrors the documented SGM664CL/SGM664 pass-through
  pattern; whether it is intentional shared authority is "Unable to determine from
  source code." A failed check ends the run at once, with no screen and no message.
- Secondary gate on Cmd 08: SST500CL re-runs SGM580 with group 'SCH', minimum level 1,
  program name 'SST500' before running the student maintenance program.
- No SGM527 cross-school check exists in the staged source of this module.
- The SGM580-returned school number and internal user number are NOT forwarded to the
  main program; the acting user number passed to SST511 is re-derived from the menu
  user profile (BR-003, as-written indicator behaviour).
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S628 Corporate Sponsor Student Mtd] --> L2[Level 2: SPM879CL controller]
    L2 --> L3a[SGM580 auth gate, PRGNM SPM865]
    L2 --> L3b[SPM879 main program]
    L3b --> L4a[DAT508 system date with century]
    L3b --> L4b[DAT507 date format conversion]
    L3b --> L4c[ARR830 customer search, Cmd 03]
    L3b --> L4d[ARR004 name compression]
    L3b --> L4e[SST511 student add, Cmd 07]
    L3b --> L4f[SST500CL student maintenance controller, Cmd 08]
    L3b --> L4g[GETALP number to alpha]
    L4f --> L5a[SGM580 second auth gate, PRGNM SST500]
    L4f --> L5b[SST500 student maintenance program]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S628 | 1 |
| 2 | SPM879CL | 1 |
| 3 | SGM580, SPM879 | 2 |
| 4 | DAT508, DAT507, ARR830, ARR004, SST511, SST500CL, GETALP | 7 |
| 5 | SGM580 (via SST500CL), SST500 | 2 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S628] --> CLP[SPM879CL controller]
    CLP --> A1[SGM580 auth, PRGNM SPM865]
    CLP --> P[SPM879 main program]
    P --> B1[MENUPRF user profile]
    P --> B2[MENUCTL control text]
    P --> B3[ARCUST customer master]
    P --> B4[DAT508 date with century]
    P --> B5[DAT507 date conversion]
    P --> B6[ARR830 customer search]
    P --> B7[ARR004 name compression]
    P --> B8[SST511 student add]
    P --> B9[SST500CL student maintenance controller]
    P --> B10[GETALP alpha conversion]
    B9 --> C1[SGM580 auth, PRGNM SST500]
    B9 --> C2[SST500 maintenance program]
    P --> F1[SPM879FM display file]
```

## 21. Logical Architecture

- **Presentation:** one 5250 entry screen (SCRN1) plus a defined-but-unused second
  screen (SCRN2); the heavy lifting is delegated to full-screen sub-programs (ARR830,
  SST511, SST500).
- **Business logic:** single short OPM RPG program (SPM879) implementing the
  customer-number validation and command dispatch; it is a hub, not a data writer.
- **Control/orchestration:** OPM CL controller (SPM879CL) owning the SGM580
  authorisation; the Cmd 08 path adds a second controller (SST500CL) with its own
  SGM580 gate.
- **Data:** read-only master data (customer master, menu user profile, menu control);
  all student data writes happen inside the called programs.
- **External:** student record creation (SST511) and maintenance (SST500) are outside
  the staged source; their behaviour is "Unable to determine from source code."

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 151-line fixed-format OPM RPG with tag-based GOTO control flow (START / NEWREC /
  END tags) and a single subroutine (GETALP); straightforward hub structure.
- The staged SPM879.RPG member contains NO D-specification section; the declarations
  of the internal fields (QPSSNM, INUSR#, SYSDAT, INDATE, OTDATE, WSNUMB, XALPHA,
  XSTU#, CMDKEY, ADDFLG, MBRSHP, CTLFLG, OUTNM1/OUTNM3/OUTNM9, GOPAGE, NAME1, SFLLOC
  and the error-message fields) are "Unable to determine from source code." and are
  documented from usage sites.
- The display file defines a full second screen (SCRN2) that the staged program never
  uses; only EXFMT SCRN1 is executed.

### 23.2 Notable Patterns

- Controller auth gate via SGM580 with a PRGNM that is NOT the controller's own ID
  ('SPM865') -- the deliberate pass-through pattern also documented for
  SGM664CL/SGM664 (PRGNM 'SWS556').
- Main program called with NO parameters (unlike the SST896CL pattern, which forwards
  the SGM580-returned user/school numbers); the main program re-derives a user number
  from MENUPRF.
- Search-until-found loop: ARR830 is re-invoked in a DO loop until it returns a
  non-zero customer number (the search's own inquiry option is disabled with the 'N'
  flag).
- Immediate re-entry add loop: after an accepted student record, a new SST511 add
  session opens immediately ("Continue for new rec."), and the confirmation message is
  only visible on the next entry-screen display because the error line is blanked in
  memory after each EXFMT.
- Success message built by overlay: the alphabetic student number (GETALP output) is
  moved over positions 10-17 of the fixed message text before display.

### 23.3 Missing Documentation

- SST511 and SST500 (and the student files they manage) are not staged -- interfaces
  documented from call sites only.
- D-specification section of SPM879.RPG missing from the staged member -- field
  declarations and sizes not auditable.
- The RPG comment labels the Cmd 03 block "CMD 09"; the display file and the command
  letter confirm Cmd 03 (source comment typo).
- The third error message carries the source label "29" in the message-number column;
  the code references it by position (MOVEL ERROR message 3).
- The EXFMT opcode carries the format factor SCRN1 (written as EXFMTSCRN1 in the
  listing); the module therefore only ever displays SCRN1.

### 23.4 Commented-out / Removed Code (Modification History)

No commented-out code lines (column-7 '-') were found in the staged SPM879.RPG,
SPM879CL.CLP or SPM879FM.DSPF members; nothing was silently ignored.

| Location | Change marker | What the source records |
|---|---|---|
| SPM879.RPG header | 161105 (15/11/2016) TAYLH | "Add para for SST511" -- parameters were added to the SST511 call (the eight-parameter call documented in BR-009) |
| SPM879.RPG header | created 23/06/2005, Tay Lai Hoon Janice | Original module creation (Yamaha Req: Corporate Sponsor Student Master Maintenance) |
| SPM879FM.DSPF save markers | 2005/09/09 TAYLH REL-V5R2M0 | Display file re-saved by TAYLH; no commented-out (A-) fields present |

Apparent logic inversions documented (NOT commented-out code, flagged for production
verification):

| Lines | Observation |
|---|---|
| SPM879.RPG 32-34 | MENUPRF chain: as written, the acting user number is set to ZERO when the user's profile IS found and copied from the profile's user number field when it is NOT found (indicator 95 / N95 branches appear inverted relative to the likely intent) |
| SPM879.RPG 88-110 | ARCUST chain: as written, a customer number FOUND in the customer master produces the error "Customer # is not valid." while a NOT-found number proceeds with the name display (indicator 96 / N96 branches appear inverted relative to the error text) |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM879FM | Display file (staged) | Available (staged) |
| MENUPRF | Menu user profile (chain by signed-in user) | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Menu control (control text) | Available (CTLSRC) |
| ARCUST | Customer master (name display + V02 check) | Available (staged in _SUBPROGRAMS) |
| Student master file | Managed by SST511 / SST500 | Not found (file not staged) |
| Student household file | Managed via SST500 | Not found (file not staged) |

(Physical file definitions beyond the staged _SUBPROGRAMS copies are not in this
module's folder; file layouts documented only where fields are referenced in the
staged RPG/DSPF.)

### A.2 Programs

| Program | Availability |
|---|---|
| SPM879CL | Available (staged) |
| SPM879 | Available (staged) |
| SGM580 | Available |
| DAT508 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| ARR830 | Available (staged) |
| ARR004 | Available (staged) |
| SST511 | Not found |
| SST500CL | Available (staged) |
| SST500 | Not found |
| GETALP | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM879FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 10 external program dependencies: 8 Available (SGM580, DAT508, DAT507, ARR830,
  ARR004, SST500CL, GETALP, plus the staged SPM879 itself) and 2 Not found (SST511,
  SST500).
- 1 display file staged (SCRN2 format unused); 0 printer files.
- No MBRGET/ADDMBR/ZAPMBR-type utilities are used by this module.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM879CL.CLP | 27 | 01_SOURCE_FILE/SPM879CL_Corporate_Sponsor_Student_Mtd/SPM879CL.CLP |
| SPM879.RPG | 151 | 01_SOURCE_FILE/SPM879CL_Corporate_Sponsor_Student_Mtd/SPM879.RPG |
| SPM879FM.DSPF | 240 | 01_SOURCE_FILE/SPM879CL_Corporate_Sponsor_Student_Mtd/SPM879FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM879CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, PRGNM 'SPM865') | _SUBPROGRAMS (SGM580.rpg) |
| SPM879 | Main program (called with no parameters) | This module folder |

### D.2 SPM879 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | DMY/YMD date conversion | _SUBPROGRAMS (DAT507.rpg) |
| ARR830 | Customer index search (Cmd 03, 'N' inquiry flag) | _SUBPROGRAMS (ARR830.rpg) |
| ARR004 | Name compression (business name fallback) | _SUBPROGRAMS (ARR004.rpg) |
| SST511 | Student master maintenance, add mode (Cmd 07) | Not found |
| SST500CL | Student maintenance controller (Cmd 08) | 01_SOURCE_FILE/SST500_Student_Household_Maintenance |
| GETALP | Student number to alphabetic (success message) | _SUBPROGRAMS (GETALP.rpg) |

### D.3 SST500CL (staged dependency, invoked on Cmd 08)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, PRGNM 'SST500') | _SUBPROGRAMS (SGM580.rpg) |
| SST500 | Student maintenance program (change mode; 5 parameters) | Not found |

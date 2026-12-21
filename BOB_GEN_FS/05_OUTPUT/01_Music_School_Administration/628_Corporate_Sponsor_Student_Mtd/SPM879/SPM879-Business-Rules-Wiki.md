# Corporate Sponsor Student Mtd
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S628 | Primary Program: SPM879 | Controller: SPM879CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Corporate Sponsor
Student Mtd** module (menu S628). The module lets a school administration user work
with corporate sponsor (customer) numbers and, for a sponsor customer, add new student
master records or open student master maintenance for existing records.

The content is derived strictly from the staged source:

- `SPM879CL.CLP` (controller, 27 lines)
- `SPM879.RPG` (main program, 151 lines; note: the staged member contains no
  D-specification section, so declarations of internal fields are "Unable to
  determine from source code." and behaviour is documented from usage sites)
- `SPM879FM.DSPF` (display file, 2 record formats: SCRN1 entry, SCRN2 student detail
  layout -- SCRN2 is not referenced by the staged program)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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

**Corporate Sponsor Student Mtd** is an entry/maintenance hub for corporate sponsor
students of the Music School Administration System. A corporate sponsor is a customer
(company) whose staff or dependants study as students. From this module the user:

1. Enters the corporate sponsor's customer number (typed, or found via the customer
   search screen).
2. Sees the sponsor name displayed: the business name, or the person's name compressed
   from first, middle/last and last/maiden name parts.
3. Presses Cmd 07 (Add New Student Master) to create a new student master record for
   that sponsor customer, inside the student master maintenance program running in add
   mode. Each accepted creation immediately opens the next new-record session ("Student#
   ... created successfully. Continue for new rec."), so several students can be added
   for the same sponsor in one go.
4. Presses Cmd 08 (Mtd Student Master) to open student master maintenance in change
   mode for existing records.
5. Presses Cmd 01 (Return) to leave.

The screen carries the system date and time and control/command text loaded from the
menu control file. The entry screen also offers Cmd 03 (Search Customer) to look the
sponsor customer number up via the standard customer search program.

## 2. How to Access This Module

- Menu S628 "Corporate Sponsor Student Mtd" calls controller program **SPM879CL**.
- The controller retrieves the signed-in user profile and calls the standard school
  user authority check (program SGM580, group 'SCH', minimum access level 1). Note:
  the program name it passes to the authority check is **'SPM865'**, not the
  controller's own ID 'SPM879' (a deliberate pass-through of another program's
  authority entry, analogous to the documented SGM664CL/SGM664 pattern). If the
  authority check does not return 'OK', the controller ends without running the module.
- The controller then calls program **SPM879** with no parameters. The school number,
  internal user number and special level returned by SGM580 are NOT forwarded to the
  main program.
- SPM879 presents the entry screen (SCRN1), validates the customer number on every
  pass, and dispatches Cmd 03 / Cmd 07 / Cmd 08 to the search, student-add and
  student-maintenance programs as described above.

## 3. User Stories

Full stories with acceptance criteria are in `SPM879-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | See the system date, time and control text on the entry screen
- US-003 | Enter the sponsor customer number, or find it by searching
- US-004 | Have the customer number validated and see the sponsor name
- US-005 | Add a new student master record for the sponsor customer
- US-006 | Keep adding students for the same sponsor without re-entry
- US-007 | Maintain existing student master records
- US-008 | Leave the module without making changes

## 4. Business Rules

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
Source: SPM879CL.CLP lines 25 (CALL PGM(SPM879) with no PARM list).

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
from source code." and are flagged in Technical Observations (FS section 23.4).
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

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Customer number must not be zero/blank on the entry screen | 01 "Customer # must be entered." |
| V02 | Customer number validity against the customer master -- as written: a number FOUND in the customer master is rejected; a number NOT found proceeds to the name display and commands | 02 "Customer # is not valid." |
| V03 | Cmd 03 search: a non-zero customer number must be selected (the search call repeats until one is) | no error text (loop) |
| V04+ | Student record creation and maintenance validations | Inside SST511 / SST500 -- "Unable to determine from source code." (programs not staged) |

## 7. Data Entities

Business names; physical file names in parentheses:

- Customer Master (ARCUST) -- customer number (key), first / middle-last /
  last-maiden name parts, business name
- Menu User Profile (MENUPRF) -- user profile (key, = signed-in user), user number,
  default menu
- Menu Control (MENUCTL) -- control record key '1' supplying the header control text
  and the command help line
- Student Master (record created/maintained by SST511 / SST500; the physical file is
  not staged and not traceable from this module) -- student number, student detail,
  linked to the sponsor customer number
- Student Household (maintained via SST500 per its staged controller's module title
  "Student Household Maintenance"; physical file not staged) -- "Unable to determine
  from source code." beyond the controller's parameter list

## 8. External Interfaces

### Programs Called By This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM879CL | School user authority check ('SCH', level 1, PRGNM 'SPM865') | Available |
| SPM879 | SPM879CL | Main program (this module), called with no parameters | Available (staged) |
| DAT508 | SPM879 | System date with century | Available (CTLSRC) |
| DAT507 | SPM879 | Date format conversion (DMY display / YMD storage) | Available (CTLSRC) |
| ARR830 | SPM879 | Customer index search (Cmd 03) | Available (staged) |
| ARR004 | SPM879 | Compress first/middle/last name parts into a 40-character name | Available (staged) |
| SST511 | SPM879 | Student master maintenance in add mode (Cmd 07) | Not found |
| SST500CL | SPM879 | Student maintenance controller (Cmd 08), performs its own SGM580 check | Available (staged) |
| SST500 | SST500CL | Student maintenance program (change mode) | Not found |
| GETALP | SPM879 | Convert the new student number to alphabetic form (left-justified) | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM879FM | Display (SCRN1 entry; SCRN2 defined but not referenced) |
| MENUPRF | Read (chain by signed-in user; user number source) |
| MENUCTL | Read (chain control record '1'; control/command text) |
| ARCUST | Read (chain by customer number; name display and V02 check) |

## 9. Security and Authorization

- Entry authorisation: controller SPM879CL calls SGM580 with group 'SCH', the signed-in
  user profile, minimum access level 1, and program name **'SPM865'** (NOT the
  controller's own ID 'SPM879'). This is the deliberate pass-through pattern also
  documented for SGM664CL/SGM664: the user is authorised against the SPM865 (School
  Debit Note Creation) authority entry. A non-'OK' result ends the program at once,
  with no screen and no message.
- Secondary authorisation on Cmd 08: SST500CL re-runs SGM580 with group 'SCH', minimum
  level 1, program name 'SST500' before running the student maintenance program.
- There is NO cross-school SGM527 check anywhere in the staged source of this module.
- The SGM580-returned school number and internal user number are not forwarded to the
  main program (BR-002); the main program re-derives a user number from MENUPRF.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program's error message file (60-character text):

| # | Text |
|---|---|
| 01 | Customer # must be entered. |
| 02 | Customer # is not valid. |
| 03 (source label 29) | Student#          created successfully.Continue for new rec. (positions 10-17 replaced with the new student number in alphabetic form) |

## 11. Known Gaps and Business Risks

- **SST511 and SST500 are not staged.** All student-record creation, validation and
  maintenance behaviour is "Unable to determine from source code."; their roles are
  documented from the call sites only.
- **PRGNM 'SPM865' in the authority check.** The controller checks the user against the
  SPM865 authority entry, not its own. If SPM865 entries are administered differently
  from this module's intended user base, the wrong population could be authorised.
  Whether this is intentional (shared SPM-family authority) is "Unable to determine
  from source code." (it mirrors the documented SGM664CL pattern).
- **V02 indicator logic appears inverted.** As written, a customer number FOUND in the
  customer master produces "Customer # is not valid." while a NOT-found number
  proceeds. The business intent (sponsor must not yet be a customer?) is plausible but
  unproven; verify against production behaviour before relying on it.
- **BR-003 indicator logic appears inverted** (user number zero when the profile is
  found, copied from an unfound record otherwise). The acting user number passed to
  SST511 may therefore be 0 or undefined; verify in production.
- **The staged SPM879.RPG member has no D-specification section.** Field declarations
  (types and sizes) for the internal fields are "Unable to determine from source
  code."
- **SCRN2 is defined in the display file but not used** by the staged program (only
  EXFMT SCRN1 executes).
- **Success message visibility (BR-009):** the "created successfully" message is
  prepared and then a new SST511 session opens immediately; the message only becomes
  visible on the entry screen after the user returns from that session.
- The RPG comment labels the Cmd 03 block "CMD 09"; the display file and the command
  letter (KC) confirm it is Cmd 03 (a source comment typo).

## 12. Considerations For Modernisation

- Reconcile the authority program name: either check under the controller's own ID
  'SPM879' or explicitly document and test the shared 'SPM865' authority population.
- Correct or confirm the two chain-indicator branches (MENUPRF user number, ARCUST
  validity) -- both are inverted relative to their message text as written.
- Restore the missing D-specification section so field layouts are auditable.
- Remove the unused SCRN2 display format (or restore its intended use).
- Consider passing the SGM580-returned school/user numbers from the controller into
  the main program instead of re-deriving them from MENUPRF.
- Surface a confirmation of the newly created student number on the entry screen
  without requiring a full screen return cycle (currently the message shows only after
  the next SST511 session ends).

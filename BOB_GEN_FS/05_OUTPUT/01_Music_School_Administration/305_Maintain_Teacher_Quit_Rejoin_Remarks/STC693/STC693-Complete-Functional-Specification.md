# STC693 -- Maintain Tchr Quit/Rejoin Remarks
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

All figures are provided as Mermaid source in this document; the rendered images
are to be created separately.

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
12. Database Analysis (12.4 ERD)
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

The Maintain Tchr Quit/Rejoin Remarks module (STC693) is the entry and validation
half of a teacher feature. The program presents a single screen where the user
identifies a teacher (by direct entry or the shared teacher search), and the
program validates that (1) the teacher number is present, (2) the teacher exists
in the Teacher Master, and (3) the teacher already has a Quit/Rejoin Remarks
record. On Cmd07 (Accept) the program hands the internal user number, the teacher
number, and the resolved teacher name to the maintenance program STC694, which
performs the actual maintenance of the remarks.

STC693 performs NO writes: all three of its database files are opened read-only.
It contains no subroutines, no positioned reads, no browse, and no printer file.
It is one of the smallest programs in the batch (109 lines).

Key business controls:

- standard access gate: the controller calls SGM580 (school area, minimum level
  1, program 'STC693'); a non-'OK' result ends the controller silently;
- the remarks record must already exist before the maintenance screen can be
  opened;
- the authenticated internal user number (from SGM580) is carried through to the
  maintenance program for audit purposes.

**Scope limitation:** STC694 (the maintenance screen) is not staged; everything
about the remarks screen itself is marked "Unable to determine from source code"
where relevant.

The module targets the OPM (Open Production Library) compilation environment on
IBM i (AS/400) and uses classic fixed-format RPG III with command-key driven
processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC693CL.CLP | CL controller (standard SGM580 auth) | 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693CL.CLP |
| STC693.RPG | Main RPG program (109 lines) | 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693.RPG |
| STC693FM.DSPF | Display file (SCRN1, the only format) | 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693FM.DSPF |
| STCMST.pf | Teacher Master layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DATE10.rpg | Current-date-with-century utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |

### 1.2 Scope

**In scope:** everything done by STC693CL and STC693 with the staged sources:
authentication in the controller, the single screen loop, the validation chain,
the teacher search handler, and the hand-off call to STC694.

**Out of scope (source not staged, marked Not found in Appendix A):** STC694 (the
remarks maintenance screen -- the entire second half of the feature) and the
physical file definition of STCMSA.

---

## 2. Program Overview

### 2.1 STC693CL -- CL Controller

The controller follows the standard authentication pattern:

1. Declares the working variables; &PRGNM is set to 'STC693' and &MINLVL to 1.
2. Retrieves the current OS user ID into &ASUSR (RTVUSRPRF RTNUSRPRF).
3. Calls the shared access-check program SGM580 with parameters: area 'SCH', the
   OS user ID, minimum level 1, and (returned) the internal user number &INNBR,
   the user level &USRLVL, the program name 'STC693', the cancel code &CANCOD,
   and the remaining return parameters.
4. If &CANCOD is not 'OK', the controller ends (GOTO END) -- the user returns to
   the menu with no message.
5. Otherwise it calls STC693 passing &INNBR (the internal user number).

Called programs: SGM580, STC693.

### 2.2 STC693 -- Entry And Validation RPG

A fixed-format OPM RPG program (109 lines staged). Main characteristics:

- Header comment: Program STC693, written by TEECH on 13 Oct 2010, description
  "Maintain Teacher Quit/Rejoin date."
- Opens the work-station display file STC693FM and three database files, all for
  input: MENUCTL (system header), STCMST (teacher master, keyed), STCMSA (teacher
  quit/rejoin remarks, keyed). No file is opened for update.
- Accepts one parameter: INNUMB (5,0) -- the internal user number from the
  controller's access check.
- Initialises the screen header (MENUCTL chain, silent on failure), the screen
  date with century (CALL DATE10 into SCDATE), and the time (TIME into TTIME).
- Runs one EXFMT loop (SCRN1) under tag START, with a NEXTS tag for the Cmd07
  hand-off and an END tag that sets the return indicator.
- Contains no subroutines.
- Contains a compile-time error message table declared with 15 elements of 60
  characters; only 3 messages are assigned (see Section 17).
- Performs no write, delete, or commit operation anywhere.
- External calls: DATE10, STC501 (teacher search), SST508 (name assembly, 2 sites),
  STC694 (the hand-off). Five CALL sites, four distinct programs (Appendix D).

### 2.3 STC693FM -- Display File

One record format (SCRN1) on a 24 x 80 form. The specification carries
CHGINPDFT (which maps command function CFnn to the K indicator at letter position
nn: CF01=KA, CF02=KB, CF07=KG -- the three declared functions all match their
handlers), MSGLOC(24), PRINT, ROLLUP(88), ROLLDOWN(89).

**SCRN1 (entry and validation):**

- Command keys declared: CF02, CF07, CF01; KEEP.
- Header: 'STC693' (2,2, white), centred system name from System Control (1,18,
  reverse video, white), title "  Maintain Teacher Quit/Rejoin Rem-arks  "
  (2,18, reverse video, white, wrapped over two display lines), screen name from
  System Control (21,2, white, underlined).
- Date/time: 'Date:' (1,65), current date SCDATE (1,71, 8-digit numeric displayed
  DD/MM/YYYY, high intensity yellow), 'Time:' (2,65), current time (2,71, yellow).
- Input field: Teacher Number TCHNUM (8,27, 5-digit numeric, zero-edited,
  turquoise); highlight indicator 21 applies reverse video plus protection.
- Output field: Teacher Name TNAME (8,33, 40 chars, pink); error message ERROR
  (19,11, 60 chars, red).
- On-screen labels: 'Teacher#..:' (8,15), 'Cmd 01 = Return' (22,2), 'Cmd 02 =
  Search Teacher' (22,30), 'Cmd 07 = Accept' (22,65, red).
- The ROLLUP(88)/ROLLDOWN(89) functions are declared but the program has no
  88/89 handlers: the roll keys do nothing (Section 23.2).

---

## 3. Functional Specification

### 3.1 STC693CL -- Launch With Authentication

See Section 2.1. The user either reaches STC693 (with the internal user number)
or is returned silently to the menu.

### 3.2 STC693 -- Mainline Initialisation (before the loop)

1. Accepts the parameter INNUMB (internal user number).
2. Chains the system control record (MENUCTL) with a silent failure indicator
   (99) -- if the record is missing the header is simply blank.
3. Calls DATE10 to obtain the current date with century (SCDATE).
4. Reads the current time (TTIME).
5. Tag START: displays SCRN1; clears the field-highlight indicator group
   (MOVEA '0000000' to indicators starting at 21) and blanks the error line.

### 3.3 STC693 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Exit | Ends the program normally (SETON LR at tag END). |
| Cmd02 (Search Teacher, CF02) | Teacher search | Opens the teacher search STC501, which fills TCHNUM. Cancel (TCHNUM zero) returns to the entry screen. A picked number is chained in the Teacher Master; if found, processing continues into the common validation; if not found (a data anomaly), the name is left blank and the entry screen re-displays without an error (Section 3.5). |
| Cmd07 (Accept, CF07) | Validate and continue | Runs the common validation chain (Section 3.4); on success calls STC694 (Section 3.6). |
| Enter (no key) | Validate only | Runs the same validation chain and returns to the entry screen; STC694 is NOT called. |
| Roll-Up / Roll-Down | (declared, not handled) | No effect -- the program contains no 88/89 processing. |

### 3.4 STC693 -- Common Validation Chain (Enter / Cmd07 / Cmd02 pick)

The following checks run in strict order. Any failure shows the corresponding
message on row 19, highlights the Teacher Number field (indicator 21: reverse
video plus protected), and returns to SCRN1.

1. **Teacher Number not zero** -- else "Teacher Number cannot be blank !".
2. **Teacher exists** -- the Teacher Master is chained by Teacher Number; if not
   found: "Teacher not exist, please check !". If found, the display name is
   assembled from the three name parts (STFNAM 12, STLNAM 16, STONAM 16) via
   SST508 into TNAME.
3. **Remarks record exists** -- the Quit/Rejoin Remarks file (STCMSA) is chained
   by Teacher Number; if not found: "Teacher has no Quit/Rejoin Remarks to
   maitain !".

After all checks pass: plain Enter (or a Cmd02 pick) returns to SCRN1 (nothing
else happens). Cmd07 continues to the hand-off (Section 3.6).

### 3.5 STC693 -- Teacher Search Handler Detail (Cmd02)

The handler is wrapped in a DO/ENDDO, but every branch exits the loop with GOTO
START, so the search is never re-prompted from this loop:

- STC501 is called and returns a teacher number in TCHNUM (or zero on cancel).
- Cancel (TCHNUM = 0): return to the entry screen with the previous field state.
- Picked number found in the Teacher Master: the name is resolved (SST508) and
  processing falls through into the common validation chain, where the
  remarks-record check (item 3) still applies.
- Picked number not in the Teacher Master: the not-found branch assembles a name
  from the (blank) chain fields and returns to the entry screen with no error
  message (Section 23.3).

### 3.6 STC693 -- Cmd07 Hand-Off To STC694

At tag NEXTS the program calls STC694 with three parameters: INNUMB (the
authenticated internal user number), TCHNUM (the teacher number), and TNAME (the
resolved 40-character teacher name). After STC694 returns, the entry screen
re-displays (GOTO START). STC694's behaviour: Unable to determine from source
code (STC694 not staged).

### 3.7 STC693 -- Subroutines

None. The program is a single EXFMT loop with tag-based flow.

---

## 4. Logical Application Structure

```
STC693CL (CL controller)
 |-- SGM580            Access check (area SCH, min level 1, program STC693)
 |-- STC693            Main program (parm: internal user number)
      |-- init         MENUCTL chain (silent), DATE10 (screen date), TIME
      |-- SCRN1        Entry and validation screen (STC693FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd02   Teacher search (STC501) -> name via SST508 -> validation
      |    |-- Cmd07   Validation -> STC694 hand-off
      |    |-- Enter   Validation only
      |-- Validation references
      |    |-- STCMST  Teacher Master (existence, name via SST508)
      |    |-- STCMSA  Quit/Rejoin Remarks (existence check only)
      |-- Hand-off
           |-- STC694  Remarks maintenance (not staged)
                parms: internal user number, teacher number, teacher name
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Maintain Tchr Quit/Rejoin Remarks" from the menu. STC693CL
   retrieves the OS user ID and runs the SGM580 access check (school area,
   minimum level 1, program 'STC693'). On failure the user silently returns to
   the menu; on success STC693 starts with the internal user number.
2. SCRN1 opens blank. The user may: exit (Cmd01); search a teacher (Cmd02,
   STC501); or key in a Teacher Number and press Enter (validate only) or Cmd07
   (validate and continue).
3. The validation chain runs in order: teacher number present, teacher exists
   (name resolved via SST508), remarks record exists. Any failure shows the
   message and highlights the Teacher Number field; the user corrects and
   retries.
4. On Cmd07 with all checks passed, STC694 is called with the internal user
   number, the teacher number, and the teacher name. When STC694 finishes, the
   entry screen re-displays.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Maintain Tchr Quit/Rejoin Remarks] --> B[STC693CL: get OS user ID, call SGM580 area SCH min level 1 program STC693]
    B --> B2{Access check returned OK?}
    B2 -- no --> C[Controller ends silently, user returns to menu]
    B2 -- yes --> D[STC693 called with internal user number, SCRN1 opens blank]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 Search Teacher --> G[Open teacher search STC501] --> G2{Teacher picked?}
    G2 -- no, cancel --> D
    G2 -- yes --> H
    E -- Enter or Cmd07 --> H{Teacher number non-zero?}
    H -- no --> I[Error: Teacher Number cannot be blank, field highlighted] --> D
    H -- yes --> J{Teacher exists in Teacher Master?}
    J -- no --> K[Error: Teacher not exist, please check, field highlighted] --> D
    J -- yes --> L{Teacher has a Quit/Rejoin Remarks record?}
    L -- no --> M[Error: Teacher has no Quit/Rejoin Remarks to maitain, field highlighted] --> D
    L -- yes --> N{Cmd07 pressed?}
    N -- no, plain Enter --> D
    N -- yes --> O[Call STC694 with internal user number, teacher number, teacher name]
    O --> P[STC694 maintenance screen -- source not staged, behaviour Unable to determine from source code]
```

---

## 6. Decision Logic

### 6.1 Access Gate (Controller)

The controller branches once: &CANCOD from SGM580. 'OK' leads to the CALL of
STC693; anything else ends the program. There is no user-visible difference
between "no record" and "level too low" -- both return to the menu silently.

### 6.2 Enter vs Cmd07

Both keys run the identical three-step validation chain. Plain Enter (NKG)
returns to the entry screen after validation; Cmd07 (KG set, so NKG false)
falls through to the NEXTS tag and the STC694 call.

### 6.3 Cmd02 Search Outcome

- TCHNUM zero after STC501: cancel -- back to the entry screen.
- TCHNUM non-zero and found in STCMST: fall through to the common validation.
- TCHNUM non-zero and not found in STCMST: name assembled from blank parts and
  return to the entry screen without an error (anomaly path, Section 23.3).

### 6.4 Hand-Off Gate

STC694 is reached only when all three validations pass AND Cmd07 was pressed.
The hand-off carries the identity (INNUMB), the key (TCHNUM), and the display
name (TNAME); STC694 does not receive the screen date or any other context.

---

## 7. State Transitions

The module has one screen and one field-highlight indicator (21).

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | SCRN1; Teacher Number zero; no name shown | Program start; after Cmd02 cancel; after any validation failure | Any user action |
| Teacher entered | SCRN1; a number is present; name blank until validated | Direct entry or Cmd02 pick | Enter / Cmd07 / Cmd01 |
| Teacher confirmed | SCRN1; number validated, name displayed, remarks record exists | Validation chain pass | Cmd07 (hand-off), Cmd01 (exit), field change |
| Error shown | SCRN1; error message on row 19, Teacher Number highlighted | Any validation failure | Field change and re-submit |
| Hand-off in progress | STC694 running (its screen) | Cmd07 after full validation | STC694 returns -> Entry blank equivalent |
| Program ended | Return to menu | Cmd01; controller auth failure | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language;
the evidence reference identifies the staged source location.

### BR-001: Access Is Checked With A Standard Minimum Level

The controller retrieves the OS user ID and calls SGM580 (area 'SCH', minimum
level 1, program 'STC693'); a non-'OK' result ends the controller silently.

Source: STC693CL.CLP lines 20-23.

### BR-002: STC693 Performs No Writes -- It Is A Validated Hand-Off

All three database files are opened read-only; the program contains no insert,
update, or delete. Its only data effect is the validated call to STC694.

Source: STC693.RPG lines 8-10 (file specs, all IF) and lines 95-98 (CALL
STC694).

### BR-003: The Audit Identity Passed On Is The Authenticated Internal User Number

The internal user number returned by SGM580 is passed to STC693 and on to
STC694; whatever audit stamping the maintenance screen performs is based on this
authenticated number.

Source: STC693CL.CLP line 29; STC693.RPG lines 21-22 and 96.

### BR-004: A Single Screen Captures The Teacher Number

SCRN1 is the only screen; the only input field is the Teacher Number (5-digit,
zero-edited); the name is displayed as output.

Source: STC693FM.DSPF lines 47-51; STC693.RPG line 33 (single EXFMT).

### BR-005: Teacher Number Is Mandatory

A zero (blank) Teacher Number is rejected on Enter, Cmd07, and the Cmd02
fall-through path.

Source: STC693.RPG lines 60-65.

### BR-006: The Teacher Must Exist In The Teacher Master

The Teacher Master is chained by Teacher Number; a miss is rejected; a hit
resolves the display name via SST508.

Source: STC693.RPG lines 67-80.

### BR-007: The Teacher Must Already Have A Quit/Rejoin Remarks Record

The STCMSA chain by Teacher Number must succeed; a miss rejects the entry. The
record is created elsewhere in the system (Unable to determine from source code
which module creates it).

Source: STC693.RPG lines 82-87.

### BR-008: Cmd07 Accepts And Hands Over To The Maintenance Program

Cmd07 with full validation calls STC694 (INNUMB, TCHNUM, TNAME); plain Enter
validates only and never calls STC694.

Source: STC693.RPG lines 89 (NKG GOTO START) and 93-100 (NEXTS).

### BR-009: The Roll Keys Are Declared But Do Nothing

ROLLUP(88)/ROLLDOWN(89) are declared in the display file; the program has no
handlers; the keys have no effect.

Source: STC693FM.DSPF lines 9-10; no 88/89 processing in STC693.RPG.

### BR-010: Teacher Search (Cmd02) -- Cancel Returns To The Entry Screen

STC501 fills TCHNUM; cancel returns to the entry screen (not re-prompted); a
pick continues into the common validation; a picked-but-missing number returns
with a blank name and no error.

Source: STC693.RPG lines 42-58.

### BR-011: Error Handling Is Screen-Level With Field Highlighting

Failures show on the red error line (row 19) with the Teacher Number field
highlighted and protected (indicator 21); the highlight group and the error line
are reset at the start of every screen pass.

Source: STC693.RPG lines 34-35 and 62, 70, 84.

### BR-012: Screen Header And Date/Time

The screen shows the system name and title from System Control (chain failure
silent), the current date with century via DATE10 (DD/MM/YYYY display), and the
current time.

Source: STC693.RPG lines 24-30; STC693FM.DSPF lines 19-39.

### BR-013: The Maintenance Screen (STC694) Scope

The remarks fields, validations, save and delete behaviour, and audit of the
maintenance screen are defined entirely by STC694: Unable to determine from
source code (STC694 not staged).

Source: the staged evidence is limited to the hand-off call (STC693.RPG
lines 95-98).

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are
testable and traceable to the staged source.

### US-001 | Open The Module

**As a** authorised teacher administration user,
**I want to** open Maintain Tchr Quit/Rejoin Remarks from the menu,
**so that** I can go on to maintain a teacher's quit/rejoin remarks.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module and my access permits it (minimum level 1): the entry
  screen opens blank with the system name, title, and current date/time.
- Given I select the module but my access does not permit it: the module does not
  open and I return to the menu with no message.
- Given I open the module: the identity used for later audit stamping by the
  maintenance screen is the internal user number returned by the access check.

**Business Rules Covered:** BR-001, BR-003, BR-012

### US-002 | Search A Teacher

**As a** Teacher Administration user,
**I want to** look up a teacher from a search screen instead of remembering the
number,
**so that** I can quickly bring the right teacher onto the entry screen.

**Priority:** P1 -- Should Have | **Confidence:** High (STC501 staged)

**Acceptance Criteria**

- Given I press Cmd02 (Search Teacher): the teacher search (STC501) opens.
- Given I pick a teacher: the Teacher Number is filled, the name is resolved,
  and the remarks-record check still applies.
- Given I cancel the search: the entry screen re-displays with the Teacher
  Number unchanged (the search is not re-opened).
- Given I press the Return key at any time: the module closes.

**Business Rules Covered:** BR-010, BR-006

### US-003 | Validate A Teacher For Remarks Maintenance

**As a** Teacher Administration user,
**I want** the system to check that the teacher is real and has remarks to
maintain,
**so that** I do not open a maintenance screen for an impossible case.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a blank Teacher Number on Enter or Cmd07: "Teacher Number cannot be
  blank !" with the field highlighted.
- Given a number not in the Teacher Master: "Teacher not exist, please check !"
  with the field highlighted.
- Given a teacher with no Quit/Rejoin Remarks record: "Teacher has no
  Quit/Rejoin Remarks to maitain !" (spelling as in source) with the field
  highlighted.
- Given all checks pass: the teacher's name is displayed.
- Given plain Enter instead of Cmd07: the checks run but the maintenance screen
  is not opened.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-011

### US-004 | Open The Remarks Maintenance Screen

**As a** Teacher Administration user,
**I want to** open the quit/rejoin remarks maintenance screen for a validated
teacher,
**so that** I can update the teacher's remarks.

**Priority:** P0 -- Must Have | **Confidence:** High for the hand-off (target
screen not staged)

**Acceptance Criteria**

- Given all validations pass and I press Cmd07: the maintenance program (STC694)
  is opened with the internal user number, the teacher number, and the teacher
  name.
- Given the validations do not pass: the maintenance screen is not opened.
- Given the maintenance program finishes: the entry screen re-displays.

**Business Rules Covered:** BR-008, BR-002

### US-005 | Maintain The Teacher's Quit/Rejoin Remarks

**As a** Teacher Administration user,
**I want to** change a teacher's quit/rejoin remarks on the maintenance screen,
**so that** the remarks stay accurate.

**Priority:** P1 -- Should Have | **Confidence:** Low (STC694 not staged)

**Acceptance Criteria**

- Given I am on the maintenance screen: the screen, its fields, its
  validations, and its save behaviour are defined in STC694: Unable to determine
  from source code (STC694 not staged).
- Given I save changes there: they are written to the STCMSA record by STC694,
  with the identity this module passed on available for audit stamping.

**Business Rules Covered:** BR-013, BR-002, BR-003

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter, Cmd07, Cmd02 pick) | Must not be zero | "Teacher Number cannot be blank !" |
| V-002 | SCRN1 | Teacher Number (Enter, Cmd07, Cmd02 pick) | Must exist in Teacher Master (STCMST) | "Teacher not exist, please check !" |
| V-003 | SCRN1 | Teacher Number (Enter, Cmd07, Cmd02 pick) | Must have a Quit/Rejoin Remarks record (STCMSA) | "Teacher has no Quit/Rejoin Remarks to maitain !" |

All three run in order on every path that reaches the common validation. The
only difference between Enter and Cmd07 is what happens after a full pass.

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Access Result | The SGM580 outcome (cancel code and internal user number). | Created in the controller; the number is passed to STC693. |
| Teacher Entry | The screen data: the Teacher Number (and the resolved name). | Created on SCRN1; validated; passed onward or cleared on the next pass. |
| Teacher Reference | Teacher number + resolved 40-character display name from the Teacher Master. | Resolved on validation and on Cmd02 pick. |
| Remarks Existence | The boolean outcome of the STCMSA chain (the record must exist). | Checked on each validation pass. |
| Hand-Off Set | The three parameters to STC694: internal user number, teacher number, teacher name. | Created at Cmd07 after full validation. |
| Error Display | The error line text plus the Teacher Number highlight. | Shown on failure; reset at the start of the next screen pass. |

---

## 12. Database Analysis

### 12.1 STCMSA -- Teacher Quit/Rejoin Remarks

Opened read-only, keyed (chained by Teacher Number). STC693 performs an
existence check only; all writes for this feature are in STC694 (not staged).
The physical file definition is not staged: full layout, field list, and key
definitions are Unable to determine from source code. The single-record-per-
teacher expectation is inferred from the chain usage and the terminal error.

### 12.2 STCMST -- Teacher Master

Opened read-only, keyed by Teacher Number (STCNUM). Fields used: the three name
parts (STFNAM 12, STLNAM 16, STONAM 16) passed to SST508 for the display name.
Full layout staged at 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

### 12.3 MENUCTL -- System Control

Opened read-only; provides the centred system name (CTLCTR) and screen title
(CTLSCR) shown on the entry screen. Chained with a silent failure indicator (99).
Layout staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_QUIT_REJOIN_REMARKS {
        numeric TeacherNumber FK
        string Remarks "fields not staged -- Unable to determine"
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MASTER ||--o| TEACHER_QUIT_REJOIN_REMARKS : "has at most one remarks record"
    SYSTEM_CONTROL ||--o{ TEACHER_QUIT_REJOIN_REMARKS : "screen header for"
```

(The write side of the Teacher Master to Remarks relationship belongs to
STC694, which is not staged; STC693 itself only reads.)

---

## 13. Data Flow

```
Menu option
  v
STC693CL
  |-- RTVUSRPRF (OS user ID)
  |-- CALL SGM580 (area SCH, min level 1, program STC693) -> cancel code, internal user number
  |-- not OK: end (silent)
  v
STC693 (parm: internal user number)
  |-- read: System Control (header, silent on failure)
  |-- call: DATE10 (screen date), TIME
  v
SCRN1 (entry screen)

User entry: Teacher Number (directly or via Cmd02 -> STC501)
  v
STC693 validation
  |-- read: Teacher Master (existence; name parts via SST508)
  |-- read: Quit/Rejoin Remarks (existence check)
  v
Cmd07 with full pass:
  |-- call: STC694 (internal user number, teacher number, teacher name)
  |-- STC694 writes the remarks (not staged)
  v
SCRN1 re-displayed
```

No data is written by STC693 or STC693CL. The only data flowing out of the module
is the three-parameter hand-off to STC694.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Maintain Teacher Quit/Rejoin Remarks (STC693FM, record format: SCRN1)

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 2,2 | 'STC693' | Text (white) | Screen identifier |
| 1,18 | Centred system name | Output (System Control, reverse video) | System branding in header |
| 1,71 | Current date SCDATE (yellow, DD/MM/YYYY) | Output (DATE10) | Today's date with century |
| 2,71 | Current time (yellow) | Output | Current time |
| 2,18 | Title "  Maintain Teacher Quit/Rejoin Rem-arks  " (reverse video, white) | Text | Screen purpose (wrapped over two display lines) |
| 21,2 | Screen title (System Control, white, underlined) | Output | Screen name |
| 8,15 | 'Teacher#..:' | Label | Field label |
| 8,27 | Teacher Number | Input, 5-digit numeric, zero-edited, turquoise | The teacher to open (highlight/protection on indicator 21) |
| 8,33 | Teacher Name | Output, 40 chars, pink | Resolved from Teacher Master via SST508 |
| 19,11 | Error message | Output, 60 chars, red | Validation failures |
| 22,2 | 'Cmd 01 = Return' | Key label | Exit |
| 22,30 | 'Cmd 02 = Search Teacher' | Key label | Teacher search (STC501) |
| 22,65 | 'Cmd 07 = Accept' (red) | Key label | Validate and open STC694 |

The roll keys are declared on the form (ROLLUP/ROLLDOWN) but produce no effect;
no label advertises them.

---

## 15. Reports

None. The module uses no printer file and performs no listing.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC693CL | Access check (area 'SCH', min level 1, program 'STC693'); returns internal user number and cancel code | Available (SCSRC) |
| STC693 | STC693CL | Main program (parm: internal user number) | This module |
| STC501 | STC693 (Cmd02) | Teacher search popup; fills the Teacher Number | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC694 | STC693 (Cmd07) | Quit/Rejoin Remarks maintenance (parms: internal user number, teacher number, teacher name) | Not found |
| SST508 | STC693 | Concatenate the three teacher name parts into a 40-character display name (2 sites: search pick and common validation) | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub, interface per README) |
| DATE10 | STC693 (initialisation) | Current date with century (DDMMYYYY) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC693FM | SCRN1 | Entry and validation screen (the only format) |

---

## 17. Error Handling

Errors are handled with a compile-time message table and one field-highlight
indicator (21). The table is declared with 15 elements of 60 characters, but
only 3 messages are assigned and used. No errors are raised to the operating
system; all failures are shown on screen and the user corrects and retries.

| ID | Message Text | When Shown | Fields Highlighted |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be blank !" | Teacher Number is zero | Teacher Number |
| ERR,2 | "Teacher not exist, please check !" | Teacher not found in Teacher Master | Teacher Number |
| ERR,3 | "Teacher has no Quit/Rejoin Remarks to maitain !" (spelling as in source) | No Quit/Rejoin Remarks record for the teacher | Teacher Number |

12 of the 15 declared slots are unused in this program (see Section 23.3).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, area 'SCH', minimum level 1, program 'STC693' |
| Rejection behaviour | Silent -- the controller ends and the user returns to the menu with no message |
| User identity | Internal user number returned by SGM580 (&INNBR), passed to STC693 and on to STC694 |
| Write authority | None in this module (all files read-only); all writes are in STC694 |
| Delete | Not present in this module; in STC694: Unable to determine from source code |
| Concurrent use | No lock handling in this module (no writes); in STC694: Unable to determine from source code |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC693CL]
    CLP --> SGM580[SGM580 access check]
    CLP --> MAIN[STC693 main program]
    MAIN --> STC501[STC501 teacher search]
    MAIN --> SST508[SST508 name assembly]
    MAIN --> DATE10[DATE10 current date]
    MAIN --> STC694[STC694 remarks maintenance, not staged]
    MAIN -->|read| STCMST[(STCMST Teacher Master)]
    MAIN -->|read| STCMSA[(STCMSA Quit/Rejoin Remarks)]
    MAIN -->|read| MENUCTL[(MENUCTL System Control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC693CL | 1 |
| 2 | SGM580, STC693 | 2 |
| 3 | STC501, SST508, DATE10, STC694 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC693FM screen file] --> RPG[STC693]
    CLP[STC693CL] --> SGM580[SGM580]
    CLP --> RPG
    RPG --> STCMST[STCMST]
    RPG --> STCMSA[STCMSA]
    RPG --> MENUCTL[MENUCTL]
    RPG --> STC501[STC501]
    RPG --> SST508[SST508]
    RPG --> DATE10[DATE10]
    RPG --> STC694[STC694 not staged]
```

The only called program not available in staging is STC694 (marked Not found);
the STCMSA file definition is also not staged (the file itself is accessed by the
program).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III.
  The program references database files and other programs by simple name
  without library qualification, consistent with OPM binding.
- **Screen processing:** a single EXFMT loop (SCRN1) with command-key routing
  under CHGINPDFT (CF01=KA, CF02=KB, CF07=KG -- every handler matches its
  declared function, Section 23.2).
- **Data access:** three plain keyed chains (MENUCTL, STCMST, STCMSA); no
  positioned reads, no sequential reads, no writes.
- **Error model:** screen-level message table (3 of 15 slots used) with one
  field-highlight indicator.
- **Sharing:** date (DATE10), name assembly (SST508), and the teacher search
  (STC501) are shared programs called synchronously; the access check (SGM580)
  is a controller-level shared program.
- **Authentication:** standard controller-level SGM580 gate (minimum level 1),
  in line with the sibling modules of this batch.
- **Feature split:** the feature is split into a validating entry program
  (staged) and a maintenance program (not staged) that receives the confirmed
  teacher as parameters.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.4 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the
companion Business Rules Wiki / ERD documents; image rendering is to be done
separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low: 109 lines, one EXFMT loop, no subroutines, three keyed chains, and a
  three-step validation chain. This is the simplest main program in the batch.
- Control flow is tag/goto based (START, NEXTS, END), typical of OPM RPG III.
- The Cmd02 handler is wrapped in a DO/ENDDO, but every branch exits the loop
  with GOTO START, so the loop can never iterate a second time -- it is a
  structural wrapper rather than a re-prompt loop.

### 23.2 Notable Patterns

- **Standard auth controller:** STC693CL follows the standard pattern of the
  batch (RTVUSRPRF + SGM580 with minimum level 1, silent rejection on
  non-'OK'), unlike STC653 which has no gate at all.
- **Command-key mapping (CHGINPDFT):** the display file declares CHGINPDFT,
  mapping CFnn to the K indicator at letter position nn (CF01=KA, CF02=KB,
  CF07=KG). All three declared functions match their handlers exactly; there is
  no key/indicator mismatch in this module.
- **Validated hand-off:** the program's entire purpose is to confirm the teacher
  and pass (internal user number, teacher number, teacher name) to STC694; it
  writes nothing itself.
- **Dead roll keys:** ROLLUP(88)/ROLLDOWN(89) are declared on the form but
  unhandled in the program -- residue of a template (see 23.3).
- **Silent header chain:** the MENUCTL chain uses indicator 99 with no error
  path; a missing control record degrades the header rather than failing the
  program.

### 23.3 Missing Documentation

- STC694 source not staged; the entire maintenance screen (fields, validation,
  save/delete, audit) cannot be confirmed.
- STCMSA physical file definition not staged; layout and keys inferred from the
  chain usage only.
- The RPG comment at line 40 says "CMD 02 = SEARCH Student General Payment" -- a
  stale comment copied from a different (student) module. The actual function is
  the teacher search, as shown by the display file label 'Cmd 02 = Search
  Teacher' and the STC501 call.
- The display file header carries template lineage stamps (91/05/15 VINCENT
  R03M0, 13:19:47 QPGMR R08M0, 13/10/2013-area TEECH 20101013 V5R4M0), indicating
  this screen was derived from an older module and re-purposed for teachers.
- The error table declares 15 slots but uses 3; the unused slots are residue of
  the same template reuse.
- The ERR,3 message contains the spelling "maitain" (for "maintain"); reproduced
  verbatim in this document.

### 23.4 Commented-out / Removed Code

No functional code is commented out in the staged source. There are no column-7
comment markers that disable an otherwise-active statement, and no removed-code
blocks.

Sequence-area / alignment residue (no effect on compilation):

- Line 31 begins with a single leading space before its C* comment marker
  ("  C*"); the column-7 rule applies, and the line is a plain comment with an
  irregular leading gap and no code.
- Line 11 is an F-spec comment line (F* banner) between file specifications; it
  has no effect.
- The unused error-table slots (4-15) are declared but unassigned; they occupy
  the table's compile-time array but are never loaded (MOVEL ERR,n is used only
  for n = 1, 2, 3).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCMSA | Read (IF, K) | Not found (definition) | Central entity of the feature; existence check only in STC693; written by STC694 (not staged) |
| STCMST | Read (IF, K) | Available (staged .pf) | Teacher validation and name parts |
| MENUCTL | Read (IF) | Available (CTLSRC; staged .pf) | Screen header text |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (controller) | Available (SCSRC) |
| STC693 | This module | This module |
| STC501 | Teacher search (Cmd02) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC694 | Remarks maintenance (Cmd07 hand-off) | Not found |
| SST508 | Name assembly | Available (SCSRC, staged in _SUBPROGRAMS; staged copy is a stub) |
| DATE10 | Current date with century | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC693FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none) | -- |

The module uses no printer file.

### A.5 Summary

3 database files (2 available, 1 not found: STCMSA definition). 6 programs in
the call map (5 available, 1 not found: STC694; plus this module). 1 display
file (staged). 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC693CL.CLP | 31 | 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693CL.CLP |
| STC693.RPG | 109 | 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693.RPG |
| STC693FM.DSPF | 53 | 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693FM.DSPF |
| STCMST.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DATE10.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S301_S350_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC693CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Access check (area 'SCH', min level 1, program 'STC693'); returns internal user number and cancel code | Available (SCSRC) |
| STC693 | Main program (parm: internal user number) | This module |

### D.2 STC693 (5 active external calls, 4 distinct programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Current date with century (initialisation) | 28 | Available (CTLSRC) |
| STC501 | Teacher search (Cmd02) | 43 | Available (SCSRC, staged in _SUBPROGRAMS) |
| SST508 | Teacher display-name assembly (Cmd02 not-found branch and common validation) | 50, 75 | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC694 | Remarks maintenance hand-off (Cmd07; parms: internal user number, teacher number, teacher name) | 95 | Not found |

### D.3 Summary Statistics

- Total CALL sites in STC693CL: 2 (SGM580, STC693).
- Total CALL sites in STC693: 5 (all active; 4 distinct programs).
- Total database files opened: 3 (all read-only).
- Total subroutines: 0.
- Error messages assigned: 3 of 15 declared.
- Write operations: none.

---

*End of STC693 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC693CL.CLP, STC693.RPG, STC693FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*

# Tchr Entitlement Type Entitlement
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes, in business language, how the Tchr
Entitlement Type Entitlement module (screen title: "Teacher Entitlement Type
Maintenance") works. The module lets an authorised school administration user
maintain a teacher's entitlement type (Days or Hours) and the effective/end
period of that entitlement, with a full audit trail.

Every rule in this document is traceable to the staged source of the module
(CLP, RPG and display file). Where the source cannot prove a behaviour, the
document says so explicitly.

Related deliverables:

- `STC707-User-Stories.md` -- user stories and acceptance criteria
- `STC707-ERD.md` -- entity relationship diagram (Business View)
- `STC707-Complete-Functional-Specification.md` -- full functional specification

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

The module consists of:

- A controller program (CL) that performs the user authority check and calls
  the screen program with the signed-on user number.
- A screen program (RPG) with two screens:
  - Screen 1 (STC707-1): entry of Teacher#, Entitlement Type (D=Days,
    H=Hours) and Effective Date (YYYYMM), with teacher search, record
    search and add-record command keys, and roll-up/roll-down paging.
  - Screen 2 (STC707-2): a record display with the creation and update audit
    trail; only the End YYYYMM field is editable. On acceptance the end date
    is normalised to the last day of the month and the record is updated.
- The entitlement record itself (file STCEMT) is keyed by teacher number,
  entitlement type and effective date.

New entitlement records are created by a separate program invoked by the
Cmd09 "Add Rec" key (STC733, source Not found in staging). This program
itself does not write new records.

## 2. How to Access This Module

- The module is launched from the menu (the exact menu path is not defined in
  the staged source -- Unable to determine from source code).
- The entry point is the controller program. The screen header shows
  "Teacher Entitlement Type Maintenance" and the control text from the system
  control file; the program identifier STC707 appears at the top left.
- The user must be a School (SCH) group user with access level at least 1.

## 3. User Stories

Short list -- full stories with acceptance criteria are in
`STC707-User-Stories.md`:

1. US-001: Secure Access to Entitlement Type Maintenance
2. US-002: Find a Teacher
3. US-003: Find an Existing Entitlement Record
4. US-004: Request Creation of a New Entitlement Record
5. US-005: Change the End Month of an Entitlement
6. US-006: See the Audit Trail of a Record

## 4. Business Rules

### BR-001: School User Authentication Required
The controller verifies the calling user against the School (SCH) user group
before anything else, with minimum level 1 and program identifier STC707. If
the check does not return OK, the module terminates.
Source: STC707CL.CLP lines 20-23.

### BR-002: Teacher Number Is Mandatory
On Screen 1 the Teacher# field must not be blank.
Source: STC707.RPG lines 161-164 (ERR,1).

### BR-003: The Teacher Must Exist and Be Active
The entered teacher must exist in the teacher master. A teacher with a
non-zero quit date is rejected as not ACTIVE.
Source: STC707.RPG lines 166-177 (CHAIN STCMST, ERR,2; STQDAT test, ERR,3).

### BR-004: The Teacher Display Name Comes From the Extended Master
The teacher name shown on the screen is the alias name from the teacher
master extension file (STCMSX); if that record does not exist the name is
shown blank.
Source: STC707.RPG lines 74-76, 91-93, 131-133, 154-156, 178-180 (CHAIN
STCMSX, MOVEL STASNM).

### BR-005: Entitlement Type Is Days or Hours
The screen presents the Entitlement Type as a single character with the hint
"( D=Days, H=Hours )" and a dedicated error message "Teacher Entitlement
must be 'D=Days' or 'H=Hours' !". However, the visible code of this program
does not apply that check -- the message is defined but not referenced from
any live test in the current logic (see Known Gaps).
Source: STC707FM.DSPF line 68; STC707.RPG line 392 (message defined), no
live ERR,4 reference.

### BR-006: Effective Date Is Mandatory and Formatted YYYYMM
The Effective Date field (keyed as a 6-digit YYYYMM) must not be blank
(error 5) and must be in a valid date format (error 6). A year-range check
is delegated to the shared month validation program (SST510), which returns
its own error text when the month is outside the accepted range.
Source: STC707.RPG lines 184-208 (ERR,5; SGM525 -> ERR,6; SST510 -> ERRMSG).

### BR-007: One Entitlement Record per Teacher/Type/Effective-Month
A record for the same teacher, entitlement type and effective month cannot
be accepted twice. The duplicate check is keyed on (teacher, type, effective
date). Note: the message shown for this condition is message 8, whose text
reads "Teacher Entitlement Record not exist, please check !" -- the text does
not match the condition (see Known Gaps).
Source: STC707.RPG lines 218-228 (KLIST KEYCD, CHAIN STCEMT, ERR,8).

### BR-008: Cmd02 Finds a Teacher
Cmd02 opens the shared teacher search program (STC501). When a teacher is
returned, its alias name is displayed; when no teacher is returned the
program returns to the screen without changes.
Source: STC707.RPG lines 68-79.

### BR-009: Cmd03 Finds an Entitlement Record
Cmd03 opens the record search program (STC717) passing the teacher number,
entitlement type and an 80-character effective-month work area. Since
revision 06014 the program calls STC717 with three parameters; the former
fourth parameter (start/end month display) was removed. After the search the
program loads the found record (subroutine GETREC) and goes to Screen 2.
Source: STC707.RPG lines 83-98 (06014 revision markers, lines 87-88).

### BR-010: Cmd09 Adds a New Record via a Separate Program
Cmd09 calls the add-record program (STC733) with the signed-on user number.
This program does not create records itself.
Source: STC707.RPG lines 107-111.

### BR-011: Roll-Up / Roll-Down Page Through the Teacher's Records
The roll-up and roll-down keys position the entitlement file relative to the
current teacher (SETLL / SETGT on the teacher number) and display the
teacher number, entitlement type and effective month (reformatted from
YYYYMMDD to DD/MM/YYYY) of the adjacent record.
Source: STC707.RPG lines 114-158 (indicators 88/89; DAT507 YMD-to-DMY).

### BR-012: Screen 2 Shows the Audit Trail
When a record is loaded, Screen 2 displays the creation and update audit
information: the creating and updating user numbers with their names
(resolved from the school user master via SCHUSR) and the creation/update
dates and times.
Source: STC707.RPG GETREC subroutine, lines 232-272 (STEECM/STEECD/STEECH;
STEEUM/STEEUD/STEEUH; CHAIN SCHUSR 97/92).

### BR-013: Only the End Month Is Editable
On Screen 2 the teacher number, entitlement type and effective month are
display-only; the only input field is End YYYYMM.
Source: STC707FM.DSPF SCRN2 (fields O vs B; only EYM is B, line 146).

### BR-014: End Month Validation
A keyed End YYYYMM must be in a valid date format (error 7), within the
accepted year range (checked by DAT506, which supplies its own message), and
must not be earlier than the effective month (message 6 text is used for
this comparison).
Source: STC707.RPG lines 284-324 (SGM525 -> ERR,07; DAT506 -> own message;
EYM IFLT SYM -> ERR,6).

### BR-015: The End Month Is Normalised to the Last Day of the Month
On acceptance the keyed End YYYYMM is converted to a full date using the
last day of that month: February -> 28; months 1, 3, 5, 7, 8, 10, 12 -> 31;
months 4, 6, 9, 11 -> 30. A blank end month is stored as 0.
Source: STC707.RPG lines 328-353 (CMM month tests, CAT '28'/'31'/'30').

### BR-016: The Update Touches Only the End Date and Audit Fields
The final update writes only the normalised end date, the update date
(current system date), the update time and the updating user number. The
effective date, entitlement type and teacher are not changed by this
program.
Source: STC707.RPG lines 355-359 (Z-ADD STEEDT/STEEUD/STEEUH/STEEUM; UPDATR
STCEMT).

### BR-017: The Print Command Is Present in Code but Not Reachable
The program contains a Cmd05 "Print File" branch that would submit the
report program SGM532 via SBMPGM. The display file does not define CF05, so
the command key cannot be entered and the branch (and the SGM532 submission)
is unreachable.
Source: STC707.RPG lines 100-104 and 366-369 (PRINT subroutine); STC707FM.
DSPF SCRN1 command key list (no CF05, lines 14-20).

### BR-018: The System Options File Specification Is Disabled
The file specification for the system options file is commented out, so this
program does not read any system option.
Source: STC707.RPG line 15 (`F*PTIONS ...`).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu invokes STC707CL] --> B[SGM580 authority check - SCH group level 1]
    B --> C{Check OK}
    C -- No --> Z[End of program]
    C -- Yes --> D[CALL STC707 with user number]
    D --> E[Screen 1 opens - control text and system date loaded]
    E --> F{Command key}
    F -- Cmd01 Return --> Z
    F -- Cmd02 Teacher Search --> G[STC501 teacher search]
    G --> E
    F -- Cmd03 Search Record --> H[STC717 record search]
    H --> I[GETREC loads record and audit data]
    I --> J[Screen 2 - record and audit trail]
    F -- Cmd09 Add Rec --> K[STC733 add-record program]
    K --> E
    F -- Roll up or down --> L[SETLL or SETGT on teacher number]
    L --> E
    F -- Cmd07 Accept on Screen 1 --> M{Validate teacher and effective month}
    M -- Error --> E
    M -- OK - duplicate check --> N{Record already exists}
    N -- Yes --> O[Error message 8 shown]
    O --> E
    N -- No --> I
    J --> P{Command key}
    P -- Cmd01 Return --> E
    P -- Cmd07 Accept --> Q{Validate End YYYYMM}
    Q -- Error --> J
    Q -- OK --> R[Normalise end month to last day]
    R --> S[UPDATE record - end date and audit fields only]
    S --> E
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| 1 | Teacher# | Must not be blank | Teacher# must not be blank ! |
| 2 | Teacher# | Must exist in teacher master | Teacher not exist, please check ! |
| 3 | Teacher# | Must not have a quit date (active) | Teacher is not ACTIVE, please check ! |
| 4 | Entitlement Type | D=Days or H=Hours per screen hint (message defined but not applied in visible logic) | Teacher Entitlement must be 'D=Days' or 'H=Hours' ! (unreachable) |
| 5 | Effective Date | Must not be blank | Effective Date must not be blank ! |
| 6 | Effective Date | Must be a valid date format | Invalid Date keyed in ! |
| 7 | Effective Date | Must be within the accepted year range (SST510) | Message text supplied by SST510 |
| 8 | Effective Date | No duplicate record for same teacher/type/effective month | Teacher Entitlement Record not exist, please check ! (text does not match condition) |
| 9 | End YYYYMM | Must be a valid date format | Please key in YYYYMM format ! |
| 10 | End YYYYMM | Must be within the accepted year range (DAT506) | Message text supplied by DAT506 |
| 11 | End YYYYMM | Must not be earlier than the effective month | Invalid Date keyed in ! |

## 7. Data Entities

- **Teacher Entitlement** (STCEMT) -- the maintained record: teacher number,
  entitlement type, effective date, end date, creation and update audit
  fields. Keyed by teacher number, entitlement type and effective date.
- **Teacher Master** (STCMST) -- validates that the teacher exists and is
  active (quit-date test).
- **Teacher Master Extension** (STCMSX) -- provides the alias name shown on
  the screen.
- **School User Master** (SCHUSR) -- resolves user numbers to user names for
  the audit display.
- **Menu Control** (MENUCTL) -- screen and system titles (record 1).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (SCH group, level 1, program STC707) | Available (CTLSRC) |
| STC501 | Teacher search (Cmd02); returns teacher number | Available (CTLSRC) |
| STC717 | Entitlement record search (Cmd03); 3 params since 06014 | Not found |
| STC733 | Add entitlement record (Cmd09); param = user number | Not found |
| SGM532 | Entitlement print report via SBMPGM -- unreachable (no CF05) | Not found |
| SBMPGM | Submit report program (only used by the unreachable print branch) | Available (CTLSRC) |
| SGM525 | Date format validation | Available (CTLSRC) |
| SST510 | Month year-range validation (returns its own message) | Available (CTLSRC) |
| DAT506 | Date year-range validation (supplies message text) | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| DAT508 | System date with century | Available (CTLSRC) |

### Database Files Used

| File | Open | Purpose |
|---|---|---|
| STC707FM | CF (workstation) | Screen 1 and Screen 2 |
| MENUCTL | IF | Control/screen text |
| SCHUSR | IF K | Audit user name resolution |
| STCMST | IF K | Teacher existence / active check |
| STCMSX | IF K | Teacher alias name |
| STCEMT | UF K | Entitlement record (update only) |
| OPTIONS | commented out (line 15) | Not used |

## 9. Security and Authorization

- The controller calls SGM580 with user group SCH, the IBM i user profile,
  minimum level 1 and program identifier STC707. Any result other than OK
  ends the program before the screen opens.
- The signed-on user number (returned by SGM580) is passed to the RPG
  program and recorded as the updating user on every update (STEEUM).
- The creating user (STEECM) is recorded by the add-record program (STC733),
  whose source is Not found.

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 1 | Teacher# must not be blank ! |
| 2 | Teacher not exist, please check ! |
| 3 | Teacher is not ACTIVE, please check ! |
| 4 | Teacher Entitlement must be 'D=Days' or 'H=Hours' ! (defined, not applied) |
| 5 | Effective Date must not be blank ! |
| 6 | Invalid Date keyed in ! |
| 7 | Please key in YYYYMM format ! |
| 8 | Teacher Entitlement Record not exist, please check ! (used by the duplicate check) |

## 11. Known Gaps and Business Risks

1. **Search and add programs unavailable.** STC717 (record search), STC733
   (add record) and SGM532 (print report) are Not found in staging; their
   behaviour cannot be verified from source.
2. **Entitlement type is not validated.** Message 4 ("D=Days or H=Hours")
   exists but no live check references it; an invalid single character can
   therefore be accepted on Screen 1.
3. **Duplicate-check message text is wrong.** The duplicate condition shows
   message 8 whose text reads "Teacher Entitlement Record not exist, please
   check !".
4. **Print branch is dead code.** Cmd05 is not defined in the display file,
   so the SBMPGM/SGM532 print path cannot be reached.
5. **Screen 1 accept path is legacy.** The Screen 1 Cmd07 path validates,
   performs the duplicate check and then loads the record for Screen 2; a
   key that is not a duplicate is guaranteed to fail the subsequent record
   load (the record does not exist), and the program has no WRITE path, so a
   later Screen 2 acceptance would attempt to update a non-existent record.
   The productive edit path is Cmd03 (record search) -> Screen 2 -> Cmd07.
   The exact runtime behaviour of the legacy path is Unable to determine
   from source code.
6. **Audit display fields are conditioned on indicator 51.** The SCRN2 audit
   fields carry the display condition N51, but the RPG never resets
   indicator 51 (all indicators are ON at program start), so the audit block
   may never be displayed. The audit load logic does execute. Unable to
   determine the intended display condition from source code.
7. **Staged RPG has no D-specification section.** The staged STC707.RPG
   contains no D-spec; local field definitions (e.g. YMD8, CMM, EYMC, WEYM,
   EYMD, KEYCD, FLG) are inferred from their usage only.

## 12. Considerations for Modernisation

- Restore or replace the entitlement type validation so only D and H are
  accepted.
- Correct the duplicate-condition message text and the effective-vs-end
  month comparison message.
- Remove the dead Cmd05/SGM532 branch or re-add the CF05 command key with a
  working report program.
- Consolidate the Screen 1 accept path with the Screen 2 edit path so there
  is a single, tested validation/update route.
- Stage the missing sources (STC717, STC733, SGM532) to make the module
  auditable end to end.

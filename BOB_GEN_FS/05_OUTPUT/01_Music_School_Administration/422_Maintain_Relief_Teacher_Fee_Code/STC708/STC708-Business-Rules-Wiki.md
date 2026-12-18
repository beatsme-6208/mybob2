# Maintain Relief Teacher Fee Code
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes, in business language, how the Maintain
Relief Teacher Fee Code module works. The module is a selection and
launching screen: the user identifies a teacher, a course (by course short
name), a course type and an effective date, and the program validates the
selection and opens the fee-code maintenance program (STC709) for that
existing record.

Every rule in this document is traceable to the staged source of the module
(CLP, RPG and display file). Where the source cannot prove a behaviour, the
document says so explicitly.

Related deliverables:

- `STC708-User-Stories.md` -- user stories and acceptance criteria
- `STC708-ERD.md` -- entity relationship diagram (Business View)
- `STC708-Complete-Functional-Specification.md` -- full functional specification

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
- A screen program (RPG) with one screen that accepts:
  - Teacher Number (and displays the teacher name),
  - Course Short Name (course code, 8 characters; the program resolves the
    course number and description from it),
  - Course Type (1 character, or "?" for the table default; description
    shown),
  - Effective Date.
- Helper command keys: Cmd03 searches existing fee-code records, Cmd04
  searches teachers, Cmd06 searches courses, and the roll-up/roll-down keys
  page through existing records.
- On acceptance (Cmd07) the validated selection is passed to the fee-code
  maintenance program (STC709). This module does not itself create, update
  or delete fee-code records -- the fee-code file is opened read-only.

## 2. How to Access This Module

- The module is launched from the menu (the exact menu path is not defined
  in the staged source -- Unable to determine from source code).
- The entry point is the controller program. The screen header shows
  "Maintain Relief Teacher Fee Code" and the control text from the system
  control file; the program identifier STC708 appears at the top left.
- The user must be a School (SCH) group user with access level at least 1.

## 3. User Stories

Short list -- full stories with acceptance criteria are in
`STC708-User-Stories.md`:

1. US-001: Secure Access to Relief Teacher Fee Code Maintenance
2. US-002: Find the Teacher and the Course
3. US-003: Find an Existing Fee Code Record
4. US-004: Validate the Selection Before Maintenance
5. US-005: Open the Fee Code Maintenance Screen

## 4. Business Rules

### BR-001: School User Authentication Required
The controller verifies the calling user against the School (SCH) user group
with minimum level 1 and program identifier STC708. If the check does not
return OK, the module terminates.
Source: STC708CL.CLP lines 20-23.

### BR-002: Teacher Number Is Mandatory
The Teacher Number field must not be zero; the teacher name line is
cleared when no teacher is set.
Source: STC708.RPG lines 55-57, 200-204 (ERR,1).

### BR-003: The Teacher Must Exist
The teacher number must exist in the teacher master; when it does, the
display name is assembled from the first, middle/last and last/maiden name
fields by the shared name-formatting program (SST508).
Source: STC708.RPG lines 206-220 (CHAIN STCMST, ERR,2; SST508).

### BR-004: Course Short Name Is Mandatory and Must Exist
The Course Short Name (course code) must not be blank (error 4) and must
exist in the course code table (error 12). When it exists, the course
number and description are resolved from the table.
Source: STC708.RPG lines 222-237 (ERR,4; CHAIN CRSTBL, ERR,12).

### BR-005: Course Type Is Mandatory, Table-Checked, "?" Gives the Default
The Course Type must not be blank (error 5). Entering "?" substitutes the
default value from the SGUTYP code-table partition. Any other value must
exist in the SGUTYP partition and be active (table status "Y"); otherwise
error 10 is shown. The type description is displayed next to the field.
Source: STC708.RPG lines 241-292 (ERR,5; TBLF03 default; TBLF04 lookup and
TBLYN test, ERR,10).

### BR-006: Effective Date Is Mandatory and Valid
The Effective Date must not be blank (error 6) and must be a valid
calendar date (error 7).
Source: STC708.RPG lines 294-311 (ERR,6; SGM525 -> ERR,7).

### BR-007: Only Existing Records Can Be Maintained
The combination (teacher, course, course type, effective date) must already
exist in the relief teacher fee-code file; otherwise error 3
("Teacher Fee Code not exist, please check !") is shown and the screen is
returned. The fee-code file is opened read-only by this module -- it
creates, updates and deletes nothing.
Source: STC708.RPG line 13 (FSTCRTF IF); lines 320-327 (CHAIN STCRTF,
ERR,3).

### BR-008: Cmd03 Searches Existing Fee Code Records
Cmd03 calls the fee-code record search program (STC710) with the teacher,
course, course type and effective-date work area (the commission-code
parameter is commented out). When a record is returned (teacher non-zero),
the program proceeds to open the maintenance program (STC709). When nothing
is found, the teacher field is cleared and the screen is returned.
Source: STC708.RPG lines 73-98.

### BR-009: Cmd04 Searches Teachers
Cmd04 calls the shared teacher search program (STC501); the returned
teacher number is filled into the screen.
Source: STC708.RPG lines 102-108.

### BR-010: Cmd06 Searches Courses
Cmd06 calls the shared course search program (SGM507) with the course short
name; the returned course number is displayed and the course description is
resolved from the course code table.
Source: STC708.RPG lines 112-121.

### BR-011: Accept Opens the Maintenance Program
After all validations pass, Cmd07 passes the signed-on user number, teacher
number, course number, course type, effective date (YYYYMMDD) and a blank
add flag to the maintenance program (STC709), then clears the screen fields
for the next selection.
Source: STC708.RPG NEXTRC subroutine, lines 329-355.

### BR-012: The Add Command Was Removed
The Cmd09 "Add Record" block was removed by revision 07104: new relief
teacher fee-code records are now created from the fee-code maintenance
program instead. The command key no longer appears on the screen.
Source: STC708.RPG lines 123-134 (commented block, 07104 marker); STC708FM.
DSPF (no CF09).

### BR-013: Printing Is a Stub
A Cmd05 "Print Listing" branch exists in the code but only contains a
commented-out call (STC671CL) and a return to the screen; the display file
also defines no CF05, so the branch is unreachable in any case.
Source: STC708.RPG lines 66-69; STC708FM.DSPF command key list.

### BR-014: Roll-Up / Roll-Down Page Through Fee Code Records
The roll keys position the fee-code file (first record / next record) and
display the record's teacher, course, course type and effective date
(reformatted to DD/MM/YYYY), the teacher name, the course name, the course
code and the course-type description. The loaded values then pass the
standard validation before being shown.
Source: STC708.RPG lines 136-198 (indicators 88/89; RNAME/RCRSE
subroutines; TBLFLD SGUTYP description).

### BR-015: The Commission Code Was Retired
The commission code parameter of the search and maintenance programs and
the screen copy of the record's commission code are commented out; the
commission-code error messages (8 and 9) are defined but never referenced
by live logic.
Source: STC708.RPG lines 81, 145, 178, 343 (commented); message table lines
399-400.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu invokes STC708CL] --> B[SGM580 authority check - SCH group level 1]
    B --> C{Check OK}
    C -- No --> Z[End of program]
    C -- Yes --> D[CALL STC708 with user number]
    D --> E[Screen opens - control text and system date loaded]
    E --> F{Command key}
    F -- Cmd01 Return --> Z
    F -- Cmd03 Search Fee Code --> G[STC710 record search]
    G -- Record found --> H[NEXTRC - open STC709 maintenance]
    G -- Nothing found --> E
    F -- Cmd04 Search Teacher --> I[STC501 teacher search]
    I --> E
    F -- Cmd06 Search Course --> J[SGM507 course search + name lookup]
    J --> E
    F -- Roll up or down --> K[Position fee code file - load record display fields]
    K --> L
    F -- Cmd07 Accept --> L{Validate teacher, course, type, effective date}
    L -- Error --> E
    L -- OK - record exists? --> M{Fee code record found}
    M -- No --> N[Error 3 - Teacher Fee Code not exist]
    N --> E
    M -- Yes - Accept pressed --> H
    H --> O[STC709 maintenance program opens]
    O --> P[Fields cleared - back to screen]
    P --> E
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| 1 | Teacher Number | Must not be zero | Teacher Number cannot be zero ! |
| 2 | Teacher Number | Must exist in teacher master | Teacher not exist, please check ! |
| 3 | Course Short Name | Must not be blank | Course Short Name cannot be blank ! |
| 4 | Course Short Name | Must exist in course code table | Course Short Name not exist, please check ! |
| 5 | Course Type | Must not be blank | Course Type cannot be blank ! |
| 6 | Course Type | Must exist in SGUTYP table and be active; "?" uses the table default | Course Type not exist, please check ! |
| 7 | Effective Date | Must not be blank | Effective Date cannot be blank ! |
| 8 | Effective Date | Must be a valid calendar date | Invalid Date, please check ! |
| 9 | Selection as a whole | Fee code record must already exist for the keyed combination | Teacher Fee Code not exist, please check ! |

## 7. Data Entities

- **Relief Teacher Fee Code** (STCRTF) -- the maintained record: teacher,
  course, course type, course code, commission code and start date. Keyed
  by teacher, course, course type and effective date. Opened read-only by
  this module.
- **Teacher Master** (STCMST) -- validates the teacher and supplies the
  name components.
- **Course Code Table** (SGMCCT, keyed views CRSTBL and SGMCCT) -- resolves
  course short names to course numbers and descriptions.
- **Course Code Table (extended)** (SGMCCTL1) -- opened by the program; not
  referenced by the visible logic.
- **Code Table** (TBLFLD, partition SGUTYP) -- valid course types, default
  and active-status checks.
- **Menu Control** (MENUCTL) -- screen and system titles (record 1).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (SCH group, level 1, program STC708) | Available (CTLSRC) |
| STC710 | Fee code record search (Cmd03) | Not found |
| STC709 | Fee code maintenance program (accept and after search) | Not found |
| STC501 | Teacher search (Cmd04) | Available (CTLSRC) |
| SGM507 | Course search (Cmd06); code in, course number out | Available (CTLSRC) |
| SST508 | Assemble teacher display name from name components | Available (CTLSRC) |
| SGM525 | Date validation | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATE10 | Screen system date with century | Available (CTLSRC) |
| TBLF03 / TBLF04 | Code table default / lookup (SGUTYP partition) | Available (MMSRC) |
| STC671CL | Print listing -- CALL commented out and branch unreachable | Not found (not called) |

### Database Files Used

| File | Open | Purpose |
|---|---|---|
| STC708FM | CF (workstation) | The single screen |
| MENUCTL | IF | Control/screen text |
| STCRTF | IF K | Fee code records (read-only; roll and existence check) |
| STCMST | IF K | Teacher validation and name |
| SGMCCT | IF K (+ key rename CRSTBL) | Course code / number / description resolution |
| SGMCCTL1 | IF K | Opened, not referenced in visible logic |
| TBLFLD | IF K | Course type validation (SGUTYP) |

## 9. Security and Authorization

- The controller calls SGM580 with user group SCH, the IBM i user profile,
  minimum level 1 and program identifier STC708. Any result other than OK
  ends the program before the screen opens.
- The signed-on user number is passed to the screen program and forwarded
  to the maintenance program (STC709) on every acceptance.

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 1 | Teacher Number cannot be zero ! |
| 2 | Teacher not exist, please check ! |
| 3 | Teacher Fee Code not exist, please check ! |
| 4 | Course Short Name cannot be blank ! |
| 5 | Course Type cannot be blank ! |
| 6 | Effective Date cannot be blank ! |
| 7 | Invalid Date, please check ! |
| 8 | Commission Code cannot be blank ! (defined, not referenced by live logic) |
| 9 | Commission Code not exist, please check ! (defined, not referenced by live logic) |
| 10 | Course Type not exist, please check ! |
| 11 | Teacher Teaching Course record not exist, please check ! (defined, not referenced by live logic) |
| 12 | Course Short Name not exist, please check ! |

## 11. Known Gaps and Business Risks

1. **Search and maintenance programs unavailable.** STC710 (record search)
   and STC709 (maintenance program -- the actual fee-code editor) are Not
   found in staging; the maintenance screen behaviour, and any updates to
   STCRTF, cannot be verified from source.
2. **No update path in this module.** STCRTF is opened read-only; all data
   changes happen inside STC709.
3. **Orphaned error messages.** Messages 8, 9 and 11 are defined but never
   used by the live logic (commission-code retirement and earlier design).
4. **Printing removed.** The print branch is a commented stub with no
   command key; there is no listing from this module.
5. **Add removed in 07104.** New records can only be created via the
   fee-code maintenance program path; users of this screen cannot add
   directly.
6. **StCRTF has no staged DDS.** Field lengths beyond those inferable from
   usage are Unable to determine from source code.
7. **SGMCCTL1 opened but unused.** The extended course-code file is opened
   in the file specification but no visible logic references it.

## 12. Considerations for Modernisation

- Consolidate this selection screen with the STC709 maintenance program so
  create/edit of fee-code records happens in one place (re-introducing add,
  which was removed in 07104).
- Replace the course short name + separate course search with a single
  searchable course field.
- Remove the orphaned commission-code messages and the dead print branch.
- Provide a proper listing of fee-code records to replace the removed
  print function.

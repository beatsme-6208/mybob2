# Exam History Records Entry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Exam History Records Entry** module
(SXM580CL / SXM580 / SXM580FM), module S516. It is written for business users, auditors and
analysts. All statements are traceable to the staged source files listed in section 8.

This S516 set was copied+adapted from the S477 documentation set (same program SXM580) and
spot-checked against the staged source; only the S-No metadata differs.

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

Exam History Records Entry lets an examination administration user record exam history for an
applicant -- either a standard student candidate or a non-standard (non-student) candidate.
The user identifies the candidate by reference number and type (Cmd 02 searches standard
students, Cmd 03 searches non-standard candidates, Cmd 09 starts adding a new candidate), then
confirms with Cmd 07 (Accept). The program validates the candidate against the student master
or the non-student candidate file, resolves the display name, and hands the record over to the
companion programs SXM581 (command entry) and SXM582 (the actual history record add). This
program itself writes no database records -- all record creation is delegated to those
companions.

Source: SXM580.RPG header (Exam Candidates History Entry; amendments 09 Apr 2007 and
14 Feb 2011 by TeeCH).

## 2. How to Access This Module

- From the examination menu via SXM580CL, which authenticates through SGM580 (school-user
  check, minimum level 1, program name 'SXM580') and then starts SXM580 with the signed-on
  user number.
- Screen 1 (SXM580FM) title "Exam Candidates History Record Entry" offers: Candidate Ref#
  input (Student# or Non-Student), Candidate Type input ('?' prompts the type list), and
  "Cmd 01 = Return", "Cmd 02 = Srch Std Candidate", "Cmd 03 = Srch Non-Std Candidate",
  "Cmd 07 = Accept", "Cmd 09 = Add Candidate".

Source: SXM580CL.CLP lines 20-29; SXM580FM.DSPF SCRN1 lines 26-70.

## 3. User Stories

- US-001: Record exam history for a standard student candidate
- US-002: Record exam history for a non-standard candidate
- US-003: Add a new candidate from the history screen
- US-004: Search and scroll candidates before recording
- US-005: Be limited by school-user authority

See `SXM580-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM580CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM580', and ends unless the cancel code is 'OK'.
Source: SXM580CL.CLP lines 20-23.

### BR-002: The candidate type defaults to student and drives every lookup
The program initialises the candidate type to '1' (student). Type '1' resolves the candidate
against the student master (SSTMST); any other type resolves against the non-student candidate
file (SXMCAN). The type description is read from the field table (key 'STTYPE' + type); a
missing description is left blank.
Source: SXM580.RPG lines 36-50, 246-267.

### BR-003: Candidate name is joined from name components
For students the name is joined by SST508 from the student master's family/last/other name
fields; for non-students from the candidate file's name fields. If the candidate reference
number is zero the displayed name is cleared.
Source: SXM580.RPG subroutines RTRNAM / RTRPAY lines 324-344; lines 312-314.

### BR-004: Reference number and type are mandatory
A blank candidate reference number raises error 01 "Applicant Ref# cannot be blank !". A
blank candidate type raises error 02 "Applicant Type must not be blank !". A reference number
that does not exist in the student master (type '1') or the candidate file (other types)
raises error 03 "Applicant record not exist, please check !".
Source: SXM580.RPG lines 178-190, 239-267; ERR lines 349-351.

### BR-005: Type '?' opens the STTYPE table prompt
When the candidate type is set to '?', the program calls TBLF03 to prompt for a value from
the STTYPE table, then TBLF04 to fetch its description. If the table reports the value not
available (YN flag not 'Y') and the type is still not '?', error 02 is raised.
Source: SXM580.RPG lines 207-227.

### BR-006: Candidate searches by type
Cmd 02 (Srch Std Candidate) sets type '1', clears the reference number and calls SST501
(Common Student Search); a zero return redisplays the screen. Cmd 03 (Srch Non-Std Candidate)
sets type '0' and calls SXM524, which returns the candidate number and name components; the
name is then joined by SST508. A zero return redisplays.
Source: SXM580.RPG lines 78-113.

### BR-007: Cmd 09 starts the add-candidate flow
Cmd 09 (Add Candidate) clears the application type, sets the add flag to 'A' and jumps to the
accept point -- the candidate is treated as a new add rather than a lookup of an existing
record.
Source: SXM580.RPG lines 118-122.

### BR-008: First/last candidate scrolling depends on the type
The roll-up / roll-down keys move the reference number to the first or last record of the
student master (type '1') or of the candidate file (other types), refreshing the name each
time.
Source: SXM580.RPG lines 126-176.

### BR-009: Cmd 07 accept delegates to SXM581 / SXM582
At the accept point the program calls SXM581 with the user number, candidate reference, type,
add flag, application type and a command-key work area. If SXM581 returns command key 'KA'
the screen redisplays; if it returns 'KG' with the add flag set, the program calls SXM582
(the actual history record add) with the same identifiers plus an application-number work
area and a second command-key area. A 'KA' return from SXM582 loops back to SXM581 (further
commands); any other return clears the add flag and redisplays.
Source: SXM580.RPG lines 273-317.

### BR-010: This program writes no records
SXM580 only reads MENUCTL, SSTMST, SXMCAN and TBLFLD; all history record creation is
performed inside SXM581 / SXM582, which are not staged.
Source: SXM580.RPG file table lines 18-22; no UPDATE/WRITE operations in the C-specs.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM580CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Show candidate screen, type defaults to student]
    C --> D{Command key}
    D -- Cmd01 --> Z
    D -- Cmd02 --> E[Search std student via SST501]
    E --> F{Reference returned}
    F -- zero --> C
    F -- ok --> G[Resolve name from student master]
    D -- Cmd03 --> H[Search non-std candidate via SXM524]
    H --> I{Reference returned}
    I -- zero --> C
    I -- ok --> J[Join name via SST508]
    D -- Cmd09 --> K[Set add flag, clear application type]
    G --> L[Validate reference and type]
    J --> L
    K --> L
    L -- missing --> M[Error 01 or 02 or 03]
    M --> C
    L -- ok --> N{Cmd07 pressed}
    N -- no --> C
    N -- yes --> O[Call SXM581 command entry]
    O --> P{SXM581 returned KG with add flag}
    P -- no --> C
    P -- yes --> Q[Call SXM582 history record add]
    Q --> R{SXM582 returned KA}
    R -- yes --> O
    R -- no --> C
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| Candidate Ref# | Mandatory; must exist in SSTMST (type '1') or SXMCAN (other types) | 01 / 03 |
| Candidate Type | Mandatory; '?' opens STTYPE prompt; value must be available in STTYPE | 02 |
| Cmd 02 / Cmd 03 return | Zero return simply redisplays | n/a |

## 7. Data Entities

- **Student Master** (SSTMST) -- standard students (type '1'); name components for display.
- **Non-Student Candidate** (SXMCAN) -- non-standard candidates; name components for display.
- **Exam Candidate History Record** -- the record created by SXM582; the physical file is not
  referenced by this program: "Unable to determine from source code."
- **Field Table** (TBLFLD) -- candidate type descriptions (STTYPE table values).
- **Menu Control** (MENUCTL) -- menu control record.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DATE10 / DAT507 | System date, date conversion | Available (CTLSRC) |
| SST501 | Common Student Search (Cmd 02) | Available (_SUBPROGRAMS) |
| SST508 | Name component join | Available (_SUBPROGRAMS) |
| SXM524 | Non-standard candidate search (Cmd 03) | Not found |
| TBLF03 / TBLF04 | STTYPE table prompt / description | Available (MMSRC) |
| SXM581 | Command entry around the history add | Not found |
| SXM582 | History record add | Not found |

### Database Files Used

| File | Access |
|---|---|
| SSTMST, SXMCAN | Read (key) |
| TBLFLD, MENUCTL | Read |

No file is written by this program.

## 9. Security and Authorization

- CLP: SGM580 'SCH' check, MINLVL 1, PRGNM 'SXM580'; exit unless CANCOD = 'OK'.
- No further runtime authority checks in the program itself; the sensitive work (record
  creation) happens inside SXM581 / SXM582, whose own authority behaviour cannot be examined
  (not staged).

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Applicant Ref# cannot be blank ! |
| 02 | Applicant Type must not be blank ! |
| 03 | Applicant record not exist, please check ! |

## 11. Known Gaps and Business Risks

- **SXM581 and SXM582 are not staged** (no folder, no README entries). The actual history
  record creation, the application-type semantics and the command loop are "Unable to
  determine from source code." beyond their call parameters.
- **SXM524 is not staged** -- the Cmd 03 non-standard search is undocumented beyond its
  return parameters (candidate #, surname, first name, other name).
- The physical file holding the exam candidate history records is not referenced by this
  program; its name and layout are unknown from staged source.
- The screen title says "Candidate" while the error texts say "Applicant" -- the family uses
  the two terms for the same person.

## 12. Considerations for Modernisation

- Document SXM581 / SXM582 (the actual writers) before migrating this module.
- The type '?' prompt and the STTYPE validation could be standardised into one table-prompt
  utility.
- Align the "Candidate" / "Applicant" wording between screen and messages.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Copied+adapted from S477 set; S-No metadata 477 to 516; spot-checked against staged source |
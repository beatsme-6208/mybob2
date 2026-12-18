# CRH Candidate Application Entry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **CRH Candidate Application Entry**
module (SXM577CL / SXM577 / SXM577FM), module S478. It is written for business users,
auditors and analysts. All statements are traceable to the staged source files listed in
section 8.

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

CRH Candidate Application Entry lets an examination administration user maintain examination
application records for candidates from the Crestar Centre or Licencee schools -- the program
header notes the 02 Oct 2007 amendment "to allow Licencee candidate to be maintained here".
The user searches an existing examination application (Cmd 02), views the subjects taken for
an application (Cmd 03), or starts a new entry (Cmd 09). The program validates that the
candidate behind the application is a Crestar ('C') or Licencee ('L') candidate -- any other
candidate type is rejected with error 03 -- and then hands the record to the application
entry program SXM578, which performs the actual entry. This program itself writes no
database records.

Source: SXM577.RPG header (Examination Application Entry Request Screen; created 14 Sep 2003
by TEECH; amendments through 14 Feb 2011).

## 2. How to Access This Module

- From the examination menu via SXM577CL, which authenticates through SGM580 (school-user
  check, minimum level 1, program name 'SXM577') and then starts SXM577 with the signed-on
  user number.
- Screen 1 (SXM577FM) offers: Examination Application# input, candidate name/type display,
  and the command keys "Cmd 01 = Return", "Cmd 02 = Srch Application", "Cmd 03 = View
  Subject Taken", "Cmd 07 = Accept", "Cmd 09 = Add Record" (screen help lines).

Source: SXM577CL.CLP lines 20-29; SXM577FM.DSPF SCRN1.

## 3. User Stories

- US-001: Maintain an examination application for a Crestar / Licencee candidate
- US-002: Be restricted to Crestar and Licencee candidates
- US-003: View the subjects taken for an application
- US-004: Search and scroll applications before maintaining
- US-005: Be limited by school-user authority

See `SXM577-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM577CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM577', and ends unless the cancel code is 'OK'.
Source: SXM577CL.CLP lines 20-23.

### BR-002: Only Crestar and Licencee candidates may be maintained here
On the Enter validation path the candidate's type is read from the non-student candidate file
(SXNTYP) into the candidate-type work field, and any value other than 'C' (Crestar) or 'L'
(Licencee) raises error 03 "Candidate not from Crestar Ctr/Licencee, not allow to maintain!".
The work field is only set on the non-student path, so a student (type '1') application leaves
it blank and is also rejected by this check; the Cmd 02 search and Cmd 09 add paths jump to
the accept point before the gate and are not subject to it. The 02 Oct 2007 amendment added
the Licencee allowance.
Source: SXM577.RPG lines 261-268, 290-295; ERR line 372; header amendment 02 Oct 2007.

### BR-003: Application search (Cmd 02)
Cmd 02 clears the application number and add flag and calls SXM579 (application search). A
zero return redisplays. When the returned application number exists in the exam application
file the candidate number and type are loaded from it and the program jumps to the accept
point; when it does not exist, error 02 "Examination Application# not exist, please check !"
is raised.
Source: SXM577.RPG lines 76-100.

### BR-004: View subjects taken (Cmd 03)
Cmd 03 requires an application number (error 01) and an existing application (error 02). It
loads the candidate number, candidate type, exam grade number, the completed flag (FLAG = 'C'
when the application status SXESTS is 'C'), the candidate name (student master via SST508),
the type description (field table) and the grade name (grade master GMGRD, field SXMGNM),
then calls SXM537 with all of these to show the subjects taken, and
redisplays.
Source: SXM577.RPG lines 105-161.

### BR-005: Add record (Cmd 09)
Cmd 09 sets the add flag to 'A' and jumps to the accept point -- the application is treated
as a new entry rather than a maintenance of an existing one.
Source: SXM577.RPG lines 165-168.

### BR-006: Application existence and candidate resolution
On Enter the application number is mandatory (error 01); the application must exist in the
exam application file (error 02 otherwise). Its candidate number and type are loaded; type
'1' candidates resolve their name against the student master (SSTMST, joined by SST508), any
other type against the non-student candidate file (SXMCAN, joined by SST508) -- and for
non-students the candidate type SXNTYP is also captured for the Crestar/Licencee check. A
missing name record leaves the displayed name blank.
Source: SXM577.RPG lines 244-288.

### BR-007: First/last application scrolling
The roll-up / roll-down keys move to the first / last record of the exam application file
(SXMEAP), loading the application #, candidate #, type and name (student or non-student) and
the type description. (A previous filter that skipped records whose type was not 'C' is
commented out in the source.)
Source: SXM577.RPG lines 170-240; commented lines 177-179, 213-215.

### BR-008: Cmd 07 accept delegates to SXM578
At the accept point the program calls SXM578 with the user number, application #, candidate
#, candidate type and add flag -- SXM578 performs the actual application entry/update. After
the call the screen fields are refreshed (name re-resolved for type '1' from the student
master and for type 'O' from the candidate file, description from the field table), the add
flag and candidate type are cleared, and the screen redisplays.
Source: SXM577.RPG lines 301-338.

### BR-009: This program writes no records
SXM577 only reads MENUCTL, SSTMST, SXMCAN, SXMEAP, GMGRD and TBLFLD; all application
maintenance is delegated to SXM578 (not staged).
Source: SXM577.RPG file table lines 23-29; no UPDATE/WRITE operations in the C-specs.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM577CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Show application screen]
    C --> D{Command key}
    D -- Cmd01 --> Z
    D -- Cmd02 --> E[Search application via SXM579]
    E --> F{Application exists}
    F -- no --> G[Error 02 not exist]
    G --> C
    F -- yes --> H[Load candidate and type, go to accept point]
    D -- Cmd03 --> I{Application exists}
    I -- no --> G
    I -- yes --> J[Load grade, name, completed flag, call SXM537 view subjects taken]
    J --> C
    D -- Cmd09 --> K[Set add flag, go to accept point]
    D -- Enter --> L{App number and candidate checks}
    L -- blank app --> M[Error 01]
    L -- app missing --> G
    L -- candidate not C or L --> N[Error 03 not Crestar or Licencee]
    M --> C
    N --> C
    L -- ok, no Cmd07 --> C
    D -- Cmd07 Accept --> O[Call SXM578 application entry]
    O --> P[Refresh display, clear add flag]
    P --> C
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| Examination Application# | Mandatory; must exist in SXMEAP | 01 / 02 |
| Candidate type (SXNTYP) | Must be 'C' (Crestar) or 'L' (Licencee) for non-student candidates | 03 |
| Cmd 02 / Cmd 03 return | Zero application # simply redisplays | n/a |

## 7. Data Entities

- **Exam Application** (SXMEAP) -- the application being searched / maintained; read-only
  here (SXM578 writes).
- **Student Master** (SSTMST) -- name for type-'1' candidates.
- **Non-Student Candidate** (SXMCAN) -- name and candidate type (SXNTYP: 'C' Crestar, 'L'
  Licencee) for other candidates.
- **Grade Master** (GMGRD) -- grade name for the subjects-taken view.
- **Field Table** (TBLFLD) -- candidate type descriptions (STTYPE).
- **Menu Control** (MENUCTL) -- menu control record.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DATE10 / DAT507 | System date, date conversion | Available (CTLSRC) |
| SXM579 | Application search (Cmd 02) | Not found |
| SXM537 | View subjects taken (Cmd 03) | Not found |
| SST508 | Candidate name join | Available (_SUBPROGRAMS) |
| SXM578 | Application entry / update (Cmd 07) | Not found |

### Database Files Used

| File | Access |
|---|---|
| SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD, MENUCTL | Read |

No file is written by this program.

## 9. Security and Authorization

- CLP: SGM580 'SCH' check, MINLVL 1, PRGNM 'SXM577'; exit unless CANCOD = 'OK'.
- Business gate: only Crestar ('C') / Licencee ('L') candidates may be maintained here
  (error 03).
- The actual writes happen in SXM578, whose authority behaviour cannot be examined (not
  staged).

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Examination Application# cannot be blank ! |
| 02 | Examination Application# not exist, please check ! |
| 03 | Candidate not from Crestar Ctr/Licencee, not allow to maintain! |

## 11. Known Gaps and Business Risks

- **SXM578, SXM579 and SXM537 are not staged** (no folder, no README entries). The actual
  application entry, the search popup and the subjects-taken view are "Unable to determine
  from source code." beyond their call parameters.
- The Crestar/Licencee gate only runs on the Enter validation path and only reads the
  candidate type for non-student candidates (SXNTYP from SXMCAN); student (type '1')
  applications leave the gate work field blank and are therefore also rejected with
  error 03 on that path, while the Cmd 02 search and Cmd 09 add paths jump to the accept
  point before the gate.
- A previous record filter in the scroll keys (skip records whose type was not 'C') is
  commented out in the source.
- Physical definitions of the SX*/GM* files are not staged; field meanings are inferred from
  usage.

## 12. Considerations for Modernisation

- Document SXM578 / SXM579 / SXM537 before migrating this module; SXM578 owns the writes.
- Reconcile the inconsistent Crestar/Licencee gate: it rejects student candidates on the
  Enter path (blank gate work field) but is bypassed entirely by the Cmd 02 search and
  Cmd 09 add paths.
- Reinstate or delete the commented-out scroll filter.
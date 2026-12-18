# Exam Grade Subjects Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Grade Subjects Master Maintenance module (SXM586) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a single-screen grade-selection program: the user keys an Exam Grade Code
(SHRTNM, 8 chars) on screen 'SXM586' ("Maintain Grade Subject Master"). The code is
resolved against the examination grade master (SGMGRD, referenced as GRDTBL): the grade
number (GRDNUM) and grade description (GRDDSC) are displayed. Cmd02 searches exam
grade-subject combinations (companion program SXM530), Cmd03 searches the exam grade
master (companion program SXM508), Cmd05 submits the listing print job (SXM531 via
SBMPGM), and Cmd07 (Accept) hands off to companion program SXM583 -- the grade-subject
detail maintenance program -- passing the grade number and the internal user number.
The program itself performs NO file writes: it is read-only (grade master + system
control) and delegates all grade-subject maintenance to SXM583, whose source is NOT
staged. Roll keys page through grade records.

**DDS screen references:** SCRN1 only ('SXM586', title "Maintain Grade Subject Master")
-- confirmed from local read of
01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Exam Grade Subjects Master Maintenance module ("Maintain Grade Subject Master" on
screen) lets an authorised user select an examination grade and proceed to maintain the
subjects attached to that grade.

The module works on ONE screen:

- **Grade screen (SCRN1):** the user enters an Exam Grade Code (8 characters). Enter
  resolves the code against the grade master and displays the grade number and grade
  description. Cmd02 searches grade-subject combinations (SXM530); a code found there is
  loaded and the module hands off directly to SXM583. Cmd03 searches the grade master
  (SXM508) and loads the header only. Cmd07 (Accept) hands off to SXM583 (grade-subject
  detail maintenance) with the resolved grade number and the user's internal number.
  Cmd05 submits the listing print (SXM531 via SBMPGM). Roll keys page through grade
  records. Cmd01 ends the program.

A blank grade code shows "Grade Code must not be blanks !" (ERR,8); an unknown code
shows "Grade Code not exist, please check !" (ERR,5).

| Property | Value |
|---|---|
| Module Name | Exam Grade Subjects Master Maintenance |
| Primary Program | SXM586 |
| Controller | SXM586CL |
| Screen File | SXM586FM (record format SCRN1 only) |
| Primary Database Files | SGMGRD (Examination Grade master -- read-only, referenced as GRDTBL) |
| Related Files | MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs the
School User security check (SGM580, program type 'SCH', minimum access level 1, program
name 'SXM586') before launching the screen program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Grade Subjects Master Maintenance |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM586') |
| 5 | If authorised, the Maintain Grade Subject Master screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM586-User-Stories.md.

- **US-001:** Secure access to the grade-subject maintenance
- **US-002:** Locate a grade by grade code
- **US-003:** Search exam grade-subject combinations (Cmd02)
- **US-004:** Search the exam grade master (Cmd03)
- **US-005:** Proceed to grade-subject maintenance (Cmd07)
- **US-006:** Print the grade-subject listing
- **US-007:** Page through grade records with the roll keys

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM586CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM586') before launching SXM586. If the
check fails, the program ends silently with no message.

Source: SXM586CL.CLP lines 6, 13, 21-22, 29 (DCL &MINLVL 1; DCL &PRGNM 'SXM586'; CALL
PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR ...); CALL PGM(SXM586) PARM(&INNBR)).

---

### BR-002: Grade Code Entry and Enter Resolution

**Rule:** The user keys an Exam Grade Code (8 characters). On Enter, a blank code shows
"Grade Code must not be blanks !" (ERR,8); the code is then chained against the grade
master (SGMGRD/GRDTBL): when found, the grade number (SXMGNU) and grade description
(SXMGDS) are loaded into the screen fields and the screen redisplays; when not found,
"Grade Code not exist, please check !" (ERR,5) is shown and the screen redisplays.

Source: SXM586.RPG lines 148-167 (SHRTNM IFEQ *BLANK -> ERR,8 + SETON 21 + START;
IFNE *BLANK: CHAIN GRDTBL 99 -- N99: GRDDSC=SXMGDS, GRDNUM=SXMGNU; 99: clear + ERR,5 +
SETON 21 + START); 169 (NKG -> START).

---

### BR-003: Cmd02 -- Exam Grade-Subject Search and Handoff (Companion SXM530)

**Rule:** Cmd02 calls companion program SXM530 (Exam Grade-Subject Search), which
returns a grade code (SHRTNM), a grade number (GRDNUM), and a subject code (SCODE). A
blank return clears the description and grade number and returns to the screen. A
returned grade code is chained against the grade master: when found, the grade number
and description are loaded and the module hands off DIRECTLY to SXM583 (the
grade-subject detail maintenance program) via the NEXT block; when not found, "Grade
Code not exist, please check !" (ERR,5) is shown. The subject code returned by SXM530
is not used anywhere else in this module (SXM583 receives only the grade number and
user number); the purpose of SCODE: Unable to determine from source code.

Source: SXM586.RPG lines 49-80 (KB: CALL 'SXM530' PARM SHRTNM, GRDNUM, SCODE 8; blank
-> reset + START; ELSE SETOF 91, CHAIN GRDTBL 91: N99 -> GRDNUM=SXMGNU, GRDDSC=SXMGDS,
GOTO NEXT; 99 -> ERR,5 + SETON 21 + START). Note: a residual SETOF 33 / GOTO START tail
after the branches is unreachable (see 23.5 of the FS).

---

### BR-004: Cmd03 -- Exam Grade Master Search (Companion SXM508, Header Load Only)

**Rule:** Cmd03 calls companion program SXM508 (Exam Grade Master Search), which returns
a grade code (SHRTNM). A blank return clears the description and grade number and
returns to the screen. A returned code is chained against the grade master: when found,
the grade number (SXMGNU) and grade NAME (SXMGNM -- note: the name, not the description)
are loaded and the screen redisplays WITHOUT handing off to SXM583; when not found,
"Grade Code not exist, please check !" (ERR,5) is shown. SXM508's source is NOT staged
-- its internal behaviour is Unable to determine from source code.

Source: SXM586.RPG lines 85-111 (KC: CALL 'SXM508' PARM SHRTNM; blank -> reset + START;
ELSE CHAIN GRDTBL 56: N56 -> GRDNUM=SXMGNU, GRDDSC=SXMGNM; 56 -> ERR,5 + SETON 21 +
START; then GOTO START).

---

### BR-005: Cmd07 -- Accept Hands Off to Grade-Subject Maintenance (Companion SXM583)

**Rule:** Cmd07 (Accept) proceeds to grade-subject maintenance only when the entered
grade code is present AND exists in the grade master (the same blank/unknown checks as
Enter apply first: ERR,8 / ERR,5). On success, the module calls companion program SXM583
(Grade Subject detail maintenance) passing the grade number (GRDNUM) and the internal
user number (INNUMB), then returns to the grade screen when SXM583 ends. SXM583's source
is NOT staged -- all add/update/delete behaviour for grade-subject records happens there
and is Unable to determine from source code.

Source: SXM586.RPG lines 148-178 (blank/unknown checks run first; KG falls through to
NEXT: CALL 'SXM583' PARM GRDNUM, PARM INNUMB; GOTO START); DSPF 'Cmd 07 = Accept' label
row 23 col 24 (red).

---

### BR-006: Cmd05 -- Print the Listing via Batch Print Utility

**Rule:** Cmd05 calls the shared batch-print utility SBMPGM with program name 'SXM531',
submitting the grade-subject listing as a batch print job. The print program SXM531 is
NOT staged -- its behaviour is Unable to determine from source code.

Source: SXM586.RPG lines 117-121 (KE: CALL 'SBMPGM' PARM 'SXM531' PGMNAM 10; GOTO
START); DSPF label 'Cmd 05 = Print' at row 23, col 2.

---

### BR-007: Roll Keys Page Through Grade Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one grade record at a time against the grade master: Roll-Up reads the NEXT record
after the current position and Roll-Down the PREVIOUS record, refreshing the header
(grade code = SXMGNM, grade number = SXMGNU, grade description = SXMGDS).

Source: SXM586.RPG lines 124-146 (88: READ, SETLL/READ on 55; 89: READP, SETGT *HIVAL,
READP); DSPF ROLLUP(88) ROLLDOWN(89). Note: the roll-up block references the file by
its original name (line 126, READ SGMGRD) while the rest of the program uses the renamed
name GRDTBL -- a source quirk noted in the FS (23.4); the effective file in both cases
is the grade master.

---

### BR-008: The Module Is Read-Only -- All Maintenance Is Delegated

**Rule:** SXM586 never writes, updates, or deletes any database record. It opens the
grade master (SGMGRD) read-only (IF) and the system control file read-only. All
grade-subject add/change/delete behaviour is performed by the companion program SXM583
(Cmd07 handoff and Cmd02-found handoff), whose source is not staged.

Source: F-specs (SXM586.RPG lines 7-12: SXM586FM WORKSTN, MENUCTL IF, SGMGRD IF/K,
SGMGRDL1 IF/K declared but never referenced, CHUSR commented out); no WRIT/UPDAT/DELE
operations exist in the program body.

---

### BR-009: The Internal User Number Is Passed Through for Audit

**Rule:** The internal user number resolved by the controller (parameter INNUMB) is not
used for stamping inside this module; it is passed as the second parameter to SXM583 so
that the grade-subject maintenance program can stamp its own audit fields.

Source: SXM586.RPG lines 23-24 (PARM INNUMB 50), 174-176 (CALL 'SXM583' PARM GRDNUM,
PARM INNUMB).

---

### BR-010: The Error Table Is Inherited and Mostly Unused

**Rule:** Only two of the fourteen defined error messages are reachable in this module:
ERR,5 ("Grade Code not exist, please check !" -- unknown grade code on Enter, Cmd02, or
Cmd03) and ERR,8 ("Grade Code must not be blanks !" -- blank code on Enter/Cmd07). The
other twelve messages (subject-code blank, A/I status, P/W status, DEV500 prompt text,
grade-subject record not exist / already exist, Y/N, M/G, maximum mark/grade, passing
mark/grade) are declared but never referenced -- the table was inherited from a
maintenance template (as in sibling modules). Their meaning here: not applicable.

Source: SXM586.RPG error table lines 184-198; references at lines 71, 103, 151, 163 only.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Subjects Master Maintenance] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM586: grade screen SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 --> F[Program ends]
    E -- Cmd02 --> G[Call SXM530 grade-subject search]
    G -- blank --> D
    G -- found --> H[Load grade number and description, hand off to SXM583]
    G -- not found --> I[ERR,5 grade code not exist] --> D
    E -- Cmd03 --> J[Call SXM508 grade master search]
    J -- blank --> D
    J -- found --> K[Load grade number and grade name, redisplay header only] --> D
    J -- not found --> I
    E -- Cmd05 --> L[Submit SXM531 listing via SBMPGM batch print] --> D
    E -- Roll keys --> M[Page grade records, refresh header] --> D
    E -- Enter or Cmd07 --> N{Grade code blank?}
    N -- yes --> O[ERR,8 grade code blank] --> D
    N -- no --> P{Grade record exists?}
    P -- yes --> Q{Cmd07 pressed?}
    P -- no --> R[ERR,5 grade code not exist] --> D
    Q -- no, Enter only --> S[Load grade number and description, redisplay] --> D
    Q -- yes --> T[Call SXM583 grade-subject maintenance with grade number and user number] --> D
```

Narrative:

1. The user selects the module from the menu. SXM586CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. The grade screen opens. The user keys a grade code; Enter resolves and redisplays the
   header; Cmd03 searches the grade master (header load only); Cmd02 searches
   grade-subject combinations and, when found, hands off directly to SXM583; Cmd07 with
   a valid code hands off to SXM583; Cmd05 prints; roll keys page.
3. All grade-subject record maintenance (add/change/delete) happens inside SXM583; when
   SXM583 ends, control returns to the grade screen.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Exam Grade Code | Must not be blank (Enter or Cmd07) | ERR,8 "Grade Code must not be blanks !", error line + indicator 21 |
| V-003 | SCRN1 | Grade record existence | Chain SGMGRD/GRDTBL by grade code | ERR,5 "Grade Code not exist, please check !", error line + indicator 21 |
| V-004 | SCRN1 (Cmd02) | Returned grade code | Chain GRDTBL | Blank return: clear and redisplay; not found: ERR,5 |
| V-005 | SCRN1 (Cmd03) | Returned grade code | Chain GRDTBL | Blank return: clear and redisplay; not found: ERR,5 |

---

## 7. Data Entities

### Examination Grade Master (SGMGRD, referenced as GRDTBL)

**Purpose:** The read-only lookup file for this module: examination grade records keyed
by grade code (field SHRTNM chains against it). Fields provable from this module's
source: grade number (SXMGNU, numeric), grade name (SXMGNM), grade description (SXMGDS).
The complete physical layout and key definition are Unable to determine from source code
(the file source is not staged). The same file is the maintained master of the sibling
Exam Grade Master Maintenance module (SXM507).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only (staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

### Grade Subject Detail (maintained by SXM583 -- not staged)

**Purpose:** The actual grade-subject records are added/changed/deleted by companion
program SXM583. SXM586 does not open any grade-subject file. The file name and layout:
Unable to determine from source code.

### Declared-but-unused: SGMGRDL1

The program declares file SGMGRDL1 (IF/K) but never references it -- a leftover from the
sibling module template. Its purpose: Unable to determine from source code.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM586CL | Controller (SGM580 gate + launch) | This module |
| SXM586 | Main screen program | This module |
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM530 | Exam Grade-Subject Search (called by Cmd02) | Not found (not staged) |
| SXM508 | Exam Grade Master Search (called by Cmd03) | Not found (not staged) |
| SXM583 | Grade Subject detail maintenance (Cmd07 / Cmd02-found handoff) | Not found (not staged) |
| SBMPGM | Batch print submission utility (Cmd05 -> SXM531) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM531 | Grade-subject listing print program (submitted via SBMPGM) | Not found (not staged) |
| DATE10 | Screen date with century (startup) | Available (CTLSRC; staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMGRD (GRDTBL) | Read (IF, chain/read/readp/setll/setgt) | Grade master; definition not staged |
| MENUCTL | Read (chain key 1) | Screen header/footer |
| SGMGRDL1 | Declared only | Never referenced (vestigial) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM586CL with program type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM586CL; requires a source change to modify |
| Internal user number | Passed to the program and forwarded to SXM583 for audit stamping there |
| Per-school authority | None visible in the module -- any authorised user can open the grade screen |
| Write authority | None -- the module is read-only; all writes happen inside SXM583 (authority model not visible from this source) |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements declared, 14
messages defined, 60 characters). Only ERR,5 and ERR,8 are reachable in this module.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Subject Code must not be blank !" | Declared but never used in this module | -- |
| ERR,2 | "Please key in A or I only !" | Declared but never used | -- |
| ERR,3 | "Please key in P or W only !" | Declared but never used | -- |
| ERR,4 | "Determine who is using Grade Subject before pressing Cmd 05" | Declared but never used | -- |
| ERR,5 | "Grade Code not exist, please check !" | Unknown grade code on Enter, Cmd02, or Cmd03 | Error line + indicator 21 |
| ERR,6 | "Grade Subject Record not exist, please check !" | Declared but never used | -- |
| ERR,7 | "Grade Subject Record already exist,<ADD> not Allowed !" | Declared but never used | -- |
| ERR,8 | "Grade Code must not be blanks !" | Grade code blank on Enter or Cmd07 | Error line + indicator 21 |
| ERR,9 | "Please key in Y or N only !" | Declared but never used | -- |
| ERR,10 | "Please key in M or G only !" | Declared but never used | -- |
| ERR,11 | "Please key in Maximum Mark for the subject !" | Declared but never used | -- |
| ERR,12 | "Please key in Maximum Grade for the subject !" | Declared but never used | -- |
| ERR,13 | "Please key in Passing Mark for the subject !" | Declared but never used | -- |
| ERR,14 | "Please key in Passing Grade for the subject !" | Declared but never used | -- |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Companion programs not staged | SXM530 (grade-subject search), SXM508 (grade search), SXM583 (grade-subject maintenance -- where ALL the real editing happens), and SXM531 (listing print) are called but not in staging; their internal behaviour cannot be documented. | BR-003, BR-004, BR-005, BR-006 |
| File definitions not staged | The SGMGRD (grade master) layout is inferred from usage only; the grade-subject file(s) owned by SXM583 are not visible at all from this source. | Data Entities |
| Cmd03 loads the grade NAME, not the description | On the Cmd03 path the description field is populated with the grade NAME (SXMGNM); on the Enter and Cmd02 paths it is populated with the grade DESCRIPTION (SXMGDS). The two paths can show different text in the same field. | BR-004 |
| Unreachable tail in the Cmd02 path | After the found/not-found branches (both of which jump away), a residual SETOF 33 / GOTO START block remains unreachable. | BR-003 |
| Inherited error table | Twelve of fourteen error messages are unused; the table came from a maintenance template and can mislead readers. | BR-010 |
| Vestigial declarations | SGMGRDL1 is declared but never referenced; CHUSR is commented out; indicators 14 and 33 are set at startup but not referenced by the display file; SCODE and TTIME have no visible declaration in the staged source (no D-spec section). | Technical Observations (FS sec 23) |
| Roll-block file-name quirk | The roll-up block references the grade file by its original name (SGMGRD) while the rest of the program uses the renamed name (GRDTBL). | BR-007 |

---

## 12. Considerations for Modernisation

1. **Recover the SXM530, SXM508, SXM583 and SXM531 sources** (and the grade-subject file
   definition(s)) from the live system before migration -- the maintenance behaviour
   lives in SXM583.
2. **Recover or rebuild the SGMGRD file definition**; confirm the grade-code key.
3. **Align the Cmd03 field population** with the Enter/Cmd02 paths (grade name vs grade
   description) or document the difference as intended behaviour.
4. **Remove dead declarations** (SGMGRDL1 F-spec, commented-out CHUSR, indicators 14/33,
   unused ERR slots, the unreachable Cmd02 tail) when re-implementing.
5. **Normalise the file-name references** in the roll blocks (SGMGRD vs GRDTBL).
6. **Replace shared utilities** (DATE10, SBMPGM) with native IBM i handling or documented
   services.

---

*End of SXM586 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586FM.DSPF*
*Business rules traced to local staged source: SXM586.RPG, SXM586CL.CLP, SXM586FM.DSPF, plus staged references MENUCTL.pf, DATE10.rpg, SBMPGM*
*Document standard: Business View v2 | December 2026*
# Exam Candidate Application Entry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Candidate Application Entry module (S470, SXM523CL / SXM523) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is the entry point for examination applications. Each application record
links an Exam Application# to a candidate -- either a school student (type '1', name
from the Student Master) or an external candidate (any other type, name from the Exam
Candidate file). From the single screen the user can locate an application (typed
number, application search, or roll-key browsing), view the subjects taken for it, and
add or maintain it. The actual application maintenance happens inside the detail
program SXM525, whose source is not staged. Candidates originating from Crestar
(candidate type 'C') are blocked from maintenance.

**DDS screen reference:** SCRN1 (the only screen of this program) -- confirmed from
local read of
01_SOURCE_FILE\SXM523CL_Exam_Candidate_Application_Entry\SXM523FM.DSPF. Screen title:
"Examination Application Entry" (SXM523).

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

The Exam Candidate Application Entry module maintains examination application records.
Each application record holds: Exam Application# (key), the candidate reference number,
the candidate type ('1' = school student, other = external candidate), the application
status, and the exam grade number.

The user can:

- on the screen (SCRN1), type an Exam Application# and press Cmd07 (Accept): the
  program validates the record exists, resolves the candidate name (from the Student
  Master for type '1', from the Exam Candidate file otherwise) and the candidate type
  description, then calls the application maintenance detail program (SXM525);
- press Cmd02 to open the Application search screen (SXM536), which returns an
  application number; when one is returned the record is loaded and the detail program
  is called;
- press Cmd03 to view the subjects taken for the loaded application (SXM537), passing
  the application number, exam grade name, candidate name, type description, and a
  status flag;
- use the Roll up / Roll down keys to step to the first / last application record in
  file order (wrapping at the ends);
- press Cmd09 (Add Record) to open the detail program in add mode -- unlike the
  candidate master module, no special store authority is required for this;
- press Cmd01 to return / exit.

Candidates whose candidate record carries type 'C' (Crestar) are refused maintenance
with "Candidate is from Crestar, not allowed to maintain record !".

| Property | Value |
|---|---|
| Module Name | Exam Candidate Application Entry (S470) |
| Primary Program | SXM523 |
| Controller | SXM523CL |
| Screen File | SXM523FM (SCRN1 only) |
| Primary Database File | SXMEAP -- Examination Application records (read-only in this program) |
| Related Files | SSTMST (Student Master), SXMCAN (Exam Candidate), GMGRD (Exam Grade Master), TBLFLD (Field Description table), MENUCTL (System Control) |
| Detail Program | SXM525 (not staged) -- performs the actual application maintenance |
| View Program | SXM537 (not staged) -- subjects-taken view |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Candidate Application Entry |
| 3 | Select the option; the system runs SXM523CL |
| 4 | SXM523CL checks the School User registration via SGM580 (minimum level 1, program 'SXM523') and resolves the user number |
| 5 | If authorised, SXM523 is called with the user number and the entry screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM523-User-Stories.md.

- **US-001:** Secure access to Exam Candidate Application Entry
- **US-002:** Locate an examination application (search, roll keys)
- **US-003:** View the subjects taken for an application
- **US-004:** Add a new examination application
- **US-005:** Maintain an existing application (with Crestar protection)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM523' and minimum level 1. If the check fails, the program ends
silently. When it passes, SXM523 is called with the resolved user number, which is
passed on to the detail program and the subjects-taken view.

Source: SXM523CL.CLP lines 13, 20-29 (RTVUSRPRF, CALL SGM580 'SCH' MINLVL=1,
PRGNM='SXM523', IF &CANCOD *NE 'OK' GOTO END, CALL SXM523 PARM(&INNBR)).

### BR-002: Application Search (Cmd02)

**Rule:** Cmd02 clears the current application number and add flag and opens the
Application search screen (SXM536), which returns an application number. When nothing is
returned, the screen is simply re-displayed. When a number is returned, the program
chains the application file: if the record does not exist, "Examination Application# not
exist, please check !" is shown; if it exists, the candidate reference number and
candidate type are loaded from the record and the detail program is called.

Source: SXM523.RPG lines 76-100 (CALL SXM536 par APP#; APP#=0 -> GOTO START; APP#
CHAIN SXMEAP: not found -> ERR,2; found -> STUDN=SXNUMB, TYPE=SXTYPE, GOTO TAG02).

### BR-003: View Subjects Taken (Cmd03)

**Rule:** Cmd03 requires a loaded application: with no application number the message
"Examination Application# cannot be blank !" is shown; if the record does not exist,
"Examination Application# not exist, please check !". Otherwise the program prepares
the view parameters -- a flag set to 'C' when the application status is 'C' (otherwise
blank), the candidate reference, the candidate type and its description (from the Field
Description table under 'STTYPE'), the candidate name (Student Master for type '1',
Exam Candidate file otherwise, concatenated by SST508), and the exam grade name (chained
from the Exam Grade Master on the application's grade number) -- and calls the
subjects-taken view program SXM537. SXM537's internals: Unable to determine from source
code (not staged).

Source: SXM523.RPG lines 105-161 (APP#=0 -> ERR,1; CHAIN SXMEAP -> ERR,2; SXESTS='C'
-> FLAG='C'; CHAIN SSTMST -> RTRNAM; TBLFLD -> TDESC; EXMGRD CHAIN GMGRD -> GRADE =
SXMGNM; CALL SXM537 par INNUMB/APP#/GRADE/STUDN/SNAME/SXSCAT/TDESC/FLAG).

### BR-004: Add Record (Cmd09) Is Unconditional

**Rule:** Cmd09 sets the add flag and calls the detail program (SXM525) in add mode.
Unlike the candidate master module (SXM522), no store-specific authority scan gates
this key -- any authorised School User can start a new application.

Source: SXM523.RPG lines 165-168 (KI: MOVEL'A' ADDFLG; GOTO TAG02); SXM523FM.DSPF
line 18 (CF09 declared without indicator conditioning).

### BR-005: Roll-Key Browsing of Application Records

**Rule:** The Roll up / Roll down keys step through the application file in record
order: Roll up loads the first record (wrapping to the first when at the start), Roll
down loads the last record (wrapping to the last when at the end). Each loaded record
supplies the application number, candidate reference number, and candidate type; the
candidate name is resolved by type -- type '1' reads the Student Master, any other type
reads the Exam Candidate file -- and the type description is resolved from the Field
Description table.

Source: SXM523.RPG lines 170-200 (Roll up: SETLL + READ SXMEAP), lines 202-232 (Roll
down: READP with *HIVAL + SETGT), lines 179-197 (type-driven name resolution + TBLFLD
lookup).

### BR-006: Candidate Type Semantics

**Rule:** The candidate type distinguishes the source of the applicant: type '1' means
a school student (reference number resolved against the Student Master, name from its
name fields); any other non-blank type means an external candidate (reference number
resolved against the Exam Candidate file, name from its name parts). For external
candidates the program also carries the candidate file's own candidate-type sub-code
for the Crestar check (BR-007). After the detail program returns, the same type-driven
name resolution refreshes the screen (type '1' -> Student Master, type 'O' -> Exam
Candidate file).

Source: SXM523.RPG lines 249-261 (entry path: TYPE='1' -> CHAIN SSTMST + RTRNAM; else
CHAIN SXMCAN + RTRPAY + CTYPE=SXNTYP), lines 307-317 (post-detail refresh: TYPE='1' /
TYPE='O' branches).

### BR-007: Crestar Candidates Are Blocked from Maintenance

**Rule:** When the linked candidate record (Exam Candidate file) carries candidate type
'C' (Crestar), maintenance is refused: "Candidate is from Crestar, not allowed to
maintain record !" is shown and the detail program is not called. The check runs on the
entry/validation path whenever a candidate type sub-code 'C' has been loaded.

Source: SXM523.RPG lines 283-289 (CTYPE <> blank AND CTYPE = 'C' -> ERR,3, SETON 21,
GOTO START); line 259 (CTYPE loaded from SXMCAN field SXNTYP).

### BR-008: Entry Validation on the Screen

**Rule:** When the user accepts the screen, the program validates: the Exam Application#
must not be blank ("Examination Application# cannot be blank !"); the application record
must exist in the application file ("Examination Application# not exist, please
check !"). On success the candidate reference, type, name, type description, and (for
Crestar checks) candidate sub-type are loaded, and the Crestar rule (BR-007) applies.

Source: SXM523.RPG lines 237-289 (APP#=0 -> ERR,1; CHAIN SXMEAP not found -> ERR,2;
found -> load STUDN/TYPE, name resolution, TBLFLD description; CTYPE='C' -> ERR,3).

### BR-009: Detail Maintenance Delegated to SXM525

**Rule:** The accept action does not itself write any application record. It calls the
application maintenance detail program SXM525 with the user number, application number,
candidate reference number, candidate type, and add flag; SXM525 performs the actual
record display/maintenance. SXM525's source is not staged, so its internal behaviour is
Unable to determine from source code. After SXM525 returns, the screen fields are
refreshed (name by type, type description) and the add flag and candidate sub-type are
cleared.

Source: SXM523.RPG lines 293-330 (TAG02: CALL SXM525 par INNUMB/APP#/STUDN/TYPE/
ADDFLG; refresh branches; ADDFLG and CTYPE cleared; GOTO START).

### BR-010: Name Concatenation

**Rule:** Display names are always built by the shared utility SST508: from the Student
Master's first / last / other name fields for student applicants, or from the Exam
Candidate file's first / last / other name parts for external candidates.

Source: SXM523.RPG lines 337-345 (RTRNAM: SST508 with SSFNAM/SSLNAM/SSONAM), lines
350-357 (RTRPAY: SST508 with SXCFNA/SXCLNA/SXCONA).

### BR-011: Exam Grade Name Resolution

**Rule:** For the subjects-taken view, the application's grade number is chained to the
Exam Grade Master to obtain the 8-character grade name; when the grade is not found, the
grade name is shown blank.

Source: SXM523.RPG lines 127, 142-145 (EXMGRD = SXGRDN; EXMGRD CHAIN GMGRD: found ->
GRADE = SXMGNM; not found -> blank).

### BR-012: Screen Date and Time Display

**Rule:** The system date shown at the top of the screen (with century) is retrieved at
startup by DATE10; a DAT507 conversion also computes an internal current-date value
(YYYYMMDD) used by the program.

Source: SXM523.RPG lines 52-64 (CALL DATE10 par SCDATE; TIME TTIME; CALL DAT507
DMY->YMD -> CURYMD); SXM523FM.DSPF lines 35-43 (Date/Time display fields).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Application Entry] --> B{SGM580 School User check, minimum level 1, program SXM523}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM523 called, SCRN1 opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 application search --> G[SXM536 pick or cancel]
    G -- application returned --> H{Application record exists?}
    H -- no --> I[Error: application not exist] --> E
    H -- yes --> J[Load candidate ref and type, call SXM525 detail]
    G -- nothing returned --> E
    E -- Cmd03 view subjects --> K{Application loaded and exists?}
    K -- no --> L[Error message] --> E
    K -- yes --> M[Resolve grade name and candidate data, call SXM537 view] --> E
    E -- Roll up or down --> N[Step to first or last application record, resolve name by type] --> E
    E -- Cmd09 Add --> O[Set add flag, call SXM525 in add mode] --> E
    E -- Cmd07 Accept --> P{Application not blank and record exists?}
    P -- no --> Q[Show error message, stay on SCRN1] --> E
    P -- yes --> R{Candidate type C, Crestar?}
    R -- yes --> S[Error: Crestar candidates not allowed to maintain] --> E
    R -- no --> J
    J --> T[Detail program returns, refresh screen, clear add flag] --> E
```

Narrative:

1. SXM523CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SCRN1 is the entry/search screen: type an Exam Application# and press Cmd07 (Accept)
   to maintain it, or use Cmd02/roll keys to find one, Cmd03 to view subjects taken, or
   Cmd09 to add a new application.
3. All actual record maintenance happens inside SXM525 (not staged); the subjects-taken
   view happens inside SXM537 (not staged).

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM523' | Program ends silently, no screen shown |
| V-002 | SCRN1 Cmd03/Cmd07 | Exam Application# | Not blank | "Examination Application# cannot be blank !" |
| V-003 | SCRN1 Cmd02/Cmd03/Cmd07 | Application record | Must exist in SXMEAP | "Examination Application# not exist, please check !" |
| V-004 | SCRN1 Cmd07 | Candidate type sub-code | Must not be 'C' (Crestar) | "Candidate is from Crestar, not allowed to maintain record !" |

---

## 7. Data Entities

### Examination Application (SXMEAP)

**Purpose:** The central data store. Each record holds one examination application:
Exam Application# (key), candidate reference number, candidate type, application status,
and exam grade number. This program only reads it; the actual maintenance happens in
SXM525 (not staged). Complete layout: Unable to determine from source code (SXMEAP file
source is not staged).

### Student Master (SSTMST)

**Purpose:** Register of school students. Read-only; chained by student number for
type-'1' applications to supply the name parts. Not staged; full layout Unable to
determine from source code.

### Exam Candidate (SXMCAN)

**Purpose:** Register of non-student exam candidates. Read-only; chained by candidate
reference number for external applications to supply the name parts and the candidate
type sub-code (Crestar check). Not staged.

### Exam Grade Master (GMGRD)

**Purpose:** Register of exam grades. Read-only; chained by grade number for the
subjects-taken view to supply the grade name. Not staged.

### Field Description Table (TBLFLD)

**Purpose:** Generic table-name + value + description lookup. Read-only; resolves the
candidate type description under table 'STTYPE'. Not staged as a file; the TBLF03/
TBLF04 utilities are Available (MMSRC).

### System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read-only; staged in _SUBPROGRAMS.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM536 | Application search screen (Cmd02) | Not found (not staged) |
| SXM537 | Subjects-taken view (Cmd03) | Not found (not staged) |
| SXM525 | Application maintenance detail program (Cmd07/Cmd09 target) | Not found (not staged) |
| SST508 | Name concatenation into 40-char display name | Available (staged in _SUBPROGRAMS) |
| SGM580 | School User authentication gate (MINLVL=1), called by SXM523CL | Available (SCSRC, staged: SGM534_Opening_Hours_Administration) |
| DATE10 | Current screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY->YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMEAP | Read (chain + sequential roll) | Primary entity; writes happen in SXM525 (not staged) |
| SSTMST | Read (chain) | Student name for type '1'; not staged |
| SXMCAN | Read (chain) | Candidate name + Crestar sub-type; not staged |
| GMGRD | Read (chain) | Grade name for the subjects-taken view; not staged |
| TBLFLD | Read (chain) | Candidate type description; not staged |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM523' from SXM523CL |
| Access level | Hardcoded as 1 in SXM523CL; requires a source change to modify |
| Add authority | No extra gate -- any authorised School User can add (unlike SXM522's store-150 scan) |
| Crestar protection | Applications linked to Crestar-type candidates ('C') are refused maintenance |
| Write authority | This program writes nothing; SXMEAP is opened keyed-read only. All writes occur in SXM525 (not staged) |
| Audit trail | Stamping happens inside SXM525 -- Unable to determine from source code |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, elements referenced up to 3);
3 are assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Examination Application# cannot be blank !" | Application number blank on Cmd03/Cmd07 | SCRN1 (indicator 21) |
| ERR,2 | "Examination Application# not exist, please check !" | Application record not found (Cmd02 pick, Cmd03, Cmd07) | SCRN1 (indicator 21) |
| ERR,3 | "Candidate is from Crestar, not allowed to maintain record !" | Candidate type sub-code is 'C' on the accept path | SCRN1 (indicator 21) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Detail program not staged | SXM525 performs all actual application maintenance; its rules cannot be documented from staging. | BR-009 |
| View program not staged | SXM537 (subjects-taken view) behaviour is documented from its call parameters only. | BR-003 |
| Application search not staged | SXM536 (Cmd02) behaviour is documented from its call interface only. | BR-002 |
| File definitions missing | SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD sources are not staged; full layouts cannot be confirmed. | BR-005, BR-008 |
| Crestar check is accept-path only | The Crestar block runs only on the validation/accept path; browsing records with roll keys does not trigger it. | BR-007 |
| No add gate | Any authorised user can add applications from this module (contrast with SXM522's store-150 gate). | BR-004 |

---

## 12. Considerations for Modernisation

1. **Recover SXM525, SXM536, SXM537** before migration -- without them the application
   data model, its maintenance rules, and the subjects-taken view are undocumented.
2. **Recover SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD definitions** (or rebuild from the
   live system).
3. **State the Crestar policy explicitly.** The 'C' block is a single-character
   sentinel; its business meaning (Crestar-origin candidates maintained elsewhere)
   should be confirmed and documented.
4. **Unify the add authority model** with the candidate master module (which gates add
   by store-150 access) or document why the difference is intentional.
5. **Make the access level configurable** instead of hardcoding MINLVL=1 in the
   controller.
6. **Replace shared utilities** (DATE10, DAT507, SST508) with native platform services.

---

*End of SXM523 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM523CL_Exam_Candidate_Application_Entry\SXM523FM.DSPF*
*Business rules traced to local staged source: SXM523.RPG, SXM523CL.CLP*
*Document standard: Business View v2 | December 2026*
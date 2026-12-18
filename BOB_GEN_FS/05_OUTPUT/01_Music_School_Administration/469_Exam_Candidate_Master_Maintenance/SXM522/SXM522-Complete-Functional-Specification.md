# SXM522 -- Exam Candidate Master Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (and BR wiki section 5) |
| Figure 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and 12.1 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
Appendix A: [Dependency Inventory](#appendix-a-dependency-inventory)
Appendix B: [Source Code Listing](#appendix-b-source-code-listing)
Appendix C: [Prompt Version History](#appendix-c-prompt-version-history)
Appendix D: [Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Exam Candidate Master Maintenance module (S469, SXM522CL / SXM522; screen title
"Non-Student Exam Candidate Maintenance") is the entry point for maintaining exam
candidate records for people who are not school students. The program validates the
Candidate Reference#, resolves the candidate type description, checks that the record
exists (or enables add for head-office users), and delegates the actual record
maintenance to the detail program SXM521. This program itself writes nothing.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM522CL.CLP | 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ | Controller: SGM580 auth gate, then CALL SXM522 |
| SXM522.RPG | 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ | Main program: search screen, validation, delegation |
| SXM522FM.DSPF | 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ | Display file: SCRN1 (the only screen) |

### 1.2 Scope

In scope: everything provable from the three staged files plus the staged callee
sources used for interface description (SPM512, SST508, TBLF03, TBLF04, DATE10, DAT507,
SGM580, ECM611 -- the last only because its call was removed). Out of scope (not
staged): SXM521 (candidate detail maintenance), SXM524 (candidate search), and the
physical files SXMCAN, TBLFLD, SCHUALL1 -- their full layouts are marked "Unable to
determine from source code."

---

## 2. Program Overview

### 2.1 SXM522CL (Controller, CLP)

Retrieves the job's user profile (RTVUSRPRF), declares variables (minimum level 1,
program name 'SXM522'), and calls SGM580 with parameters: 'SCH', user profile, minimum
level 1, user number (INNBR), user level, program name, cancel code (CANCOD), store
number (STRNUM), special level. If CANCOD is not 'OK' the program ends. Otherwise it
calls SXM522 with the user number only.

### 2.2 SXM522 (RPG)

OPM RPG III program. Entry parameter: user number (INNUMB). Opens SXM522FM
(workstation), MENUCTL, SXMCAN, TBLFLD as keyed disk files; SCHUALL1 is read at startup
(the SCHUAL declaration was commented out by the 03/2007 change). Startup: resolve the
type description from TBLFLD; scan SCHUALL1 for a store-150 record to enable add; chain
MENUCTL; DATE10/DAT507 for the screen date. Main loop: EXFMT SCRN1 -> handle command
key (Cmd01/02/03/09/07, roll 88/89) -> validate -> TAG02: call SXM521 with the keys ->
back to SCRN1. Subroutine: RTRPAY (name concatenation via SST508).

### 2.3 SXM522FM (Display File)

One record (SCRN1, "SXM522", title "Non-Student Exam Candidate Maintenance"):
Candidate Reference# (input), candidate name (output), Candidate Type (output only) with
its description (output), error line, command prompts Cmd01/02/03/07/09. The Cmd09
function key is declared under indicator 14 (the store-150 add gate). Roll up (88) /
Roll down (89) supported.

---

## 3. Functional Specification

### 3.1 Authentication Gate

SGM580 is called by the controller with MINLVL=1 for program 'SXM522'. On failure the
module ends silently. On success the user number is passed to SXM522.

### 3.2 Startup

Initialise the candidate type to '0' and resolve its description from the Field
Description table ('STTYPE'). Scan the School Access List (SCHUALL1) for the signed-on
user: when any authorised store number equals 150, set the add indicator and allow flag
(enabling Cmd09). Chain MENUCTL for the header; call DATE10 for the screen date and
DAT507 for the internal current-date value.

### 3.3 Search Screen (SCRN1)

Fields: Candidate Reference# (input), Candidate Name (output), Candidate Type +
description (output only). Commands:

- Cmd01: end the program.
- Cmd02: call SXM524 (candidate search) with the reference and name work areas; when a
  reference number is returned, go to TAG02 (detail program); otherwise redisplay.
- Cmd03: set type '0', call SPM512 (payer search); when a number is returned,
  concatenate the name via SST508 and go to TAG02; otherwise redisplay.
- Roll up / Roll down: position SXMCAN to the first / last record (wrapping), load the
  reference number, concatenate the name via SST508 (RTRPAY), redisplay.
- Cmd09 (Add Record): processed only when the add indicator is set (store-150 gate);
  sets the add flag and goes to TAG02 (detail program in add mode).
- Cmd07 (Accept): validate (reference not blank; type checks; record exists via CHAIN
  SXMCAN -- found: concatenate name; not found: "Candidate record not exist, please
  check !"); on success go to TAG02.

### 3.4 Detail Delegation (TAG02)

Calls SXM521 with the user number, candidate reference number, candidate type, add
flag, and a global-member parameter. After SXM521 returns: clear the name when the
reference is zero, clear the add flag, and redisplay SCRN1. SXM521's internals: Unable
to determine from source code (not staged).

### 3.5 Name Retrieval Subroutine (RTRPAY)

Calls SST508 with the candidate record's first / last / other name parts and receives
the concatenated 40-char display name.

---

## 4. Logical Application Structure

```
SXM522CL (CLP)
  +-- SGM580                (auth gate, MINLVL=1)
  +-- SXM522 (RPG)
        +-- SXM524          (candidate search, NOT STAGED)
        +-- SXM521          (candidate detail maintenance, NOT STAGED)
        +-- SPM512          (payer search)
        +-- SST508          (name concatenation)
        +-- TBLF03 / TBLF04 (table value prompt / validation)
        +-- DATE10 / DAT507 (dates)
        Files: SXMCAN (read), TBLFLD, SCHUALL1, MENUCTL
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM522CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SXM522 scans the user's school-access records: store-150 access enables the Add
   Record key.
3. SCRN1 is the search screen: type a Candidate Reference# and press Cmd07 to open the
   detail program, or use Cmd02/Cmd03/roll keys to find a record, or Cmd09 (head-office
   users) to add one.
4. All actual record maintenance happens inside SXM521 (not staged); this program
   returns to its search screen afterwards.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Master Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM522}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Scan user school access list for store 150, set add capability]
    D --> E[SXM522 called, SCRN1 opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit module]
    F -- Cmd02 candidate search --> H[SXM524 pick or cancel]
    H -- reference returned --> I[Call SXM521 detail program with reference]
    H -- nothing returned --> E
    F -- Cmd03 payer search --> J[SPM512 pick, SST508 name build]
    J -- number returned --> I
    J -- nothing returned --> E
    F -- Roll up or down --> K[Step to first or last candidate record, show name] --> E
    F -- Cmd09 Add, store 150 users only --> L[Set add flag, call SXM521 in add mode] --> E
    F -- Cmd07 Accept with reference --> M{Reference not blank and candidate record exists?}
    M -- no --> N[Show error message, stay on SCRN1] --> E
    M -- yes --> I
    I --> O[Detail program returns, clear add flag] --> E
```

---

## 6. Decision Logic

| Decision Point | Condition | Outcome |
|---|---|---|
| Entry | SGM580 CANCOD = 'OK' | Continue; else silent end |
| Startup scan | SCHUALL1 has a record with store 150 for the user | Add indicator + allow flag set; else Add key inactive |
| Cmd02 result | reference returned <> 0 | TAG02 (detail); else redisplay |
| Cmd03 result | number returned <> 0 | Name concatenated, TAG02; else redisplay |
| Cmd09 | add indicator set | Add flag set, TAG02; else ignored |
| Cmd07 | reference = 0 | ERR,1 |
| Cmd07 | type blank or invalid | ERR,2 (no message text) |
| Cmd07 | SXMCAN chain found | Name built, TAG02; not found -> ERR,3 |

---

## 7. State Transitions

| State | Event | Next State |
|---|---|---|
| SCRN1 displayed | Cmd07 valid / Cmd02 pick / Cmd03 pick | SXM521 detail (change or add mode) |
| SCRN1 displayed | Cmd09 with store-150 access | SXM521 detail (add mode) |
| SXM521 detail | returns | SCRN1 (add flag cleared) |
| Any | Cmd01 on SCRN1 | Program end |

The candidate record itself has no status transitions in this program -- this module
never writes candidate records.

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM522' and minimum level 1. If the check fails, the program ends
silently. When it passes, SXM522 is called with the resolved user number, which is
passed on to the detail program and used as the acting user.

Source: SXM522CL.CLP lines 13, 20-29 (RTVUSRPRF, CALL SGM580 'SCH' MINLVL=1,
PRGNM='SXM522', IF &CANCOD *NE 'OK' GOTO END, CALL SXM522 PARM(&INNBR)).

### BR-002: Add Capability Is Gated by Head-Office (Store 150) Access

**Rule:** At startup the program scans the signed-on user's school-access records
(file SCHUALL1, keyed by user number). If any of the user's authorised store numbers
equals 150, the add capability is enabled (an internal flag and indicator are set); the
Add Record function key is only active under that indicator, and the program re-checks
the indicator when Cmd09 is pressed. Users without store-150 access cannot start a new
candidate record from this module.

Source: SXM522.RPG lines 64-80 (SETLL/READE SCHUALL1 by INNUMB; STRNUM = 150 ->
SETON 14, ALLOWA='Y'), lines 176-182 (Cmd09 processed only when ALLOWA='Y' and
indicator 14: ADDFLG='A'); SXM522FM.DSPF line 18 (CF09 declared under indicator 14),
lines 63-65 (Add Record prompt). Header note lines 13-15 (09 Feb 2011 change: "Allow
user with Authorisation of store=150 to create candidate record").

### BR-003: Candidate Search (Cmd02)

**Rule:** Cmd02 opens the candidate search screen (SXM524), which returns a candidate
reference number plus surname / first / other name parts. When a reference number is
returned, the candidate maintenance detail program (SXM521) is called with it; when
nothing is returned, the search screen is simply re-displayed. (The existence check of
the returned record happens inside SXM521, whose source is not staged.)

Source: SXM522.RPG lines 109-122 (CALL SXM524 par STUDN/SURNAM/FIRSTN/OTHERN;
STUDN <> 0 -> GOTO TAG02; else GOTO START).

### BR-004: Payer Search (Cmd03)

**Rule:** Cmd03 sets the candidate type to its initial value '0' and opens the payer
search (SPM512), which returns a person/student number and name parts. When a number is
returned, the shared name utility (SST508) concatenates the name parts into the 40-char
display name and the detail program is called; when nothing is returned, the search
screen is re-displayed.

Source: SXM522.RPG lines 126-144 (TYPE='0'; CALL SPM512; STUDN=0 -> GOTO START; else
CALL SST508 concatenation -> SNAME; GOTO TAG02).

### BR-005: Global Member Search Removed

**Rule:** The former Cmd04 "Search Global Member" function (which called the membership
search ECM611) was commented out of the source by the September 2009 change "Remove
Search Members". The key is no longer processed; no member number is passed to the
detail program from this path.

Source: SXM522.RPG lines 147-171 (commented-out KD block, marker "06099C"); header
lines 22-23 ("060919 TAYLH Remove Search Mmembers").

### BR-006: Roll-Key Browsing of Candidate Records

**Rule:** The Roll up / Roll down keys step through the candidate file in record order:
Roll up loads the first record (wrapping to the first when at the start), Roll down
loads the last record (wrapping to the last when at the end). The candidate reference
number is shown and the display name is concatenated from the record's name parts by
SST508.

Source: SXM522.RPG lines 186-196 (Roll up: Z-ADD0 STUDN, SETLL + READ SXMCAN), lines
198-207 (Roll down: READP with *HIVAL + SETGT), lines 309-316 (RTRPAY: SST508 with
SXCFNA/SXCLNA/SXCONA); SXM522FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)).

### BR-007: Entry Validation on the Search Screen

**Rule:** On Cmd07 (Accept) the program validates: the Candidate Reference# must not be
blank ("Candidate Reference# cannot be blank !"); the candidate type must not be blank
(an internal error is raised -- the message table entry for this error has no text);
the candidate type is checked against the field-description table under table name
'STTYPE' (typing '?' would prompt for the first valid value via TBLF03 and validate via
TBLF04, but the type field is display-only on this screen); and the candidate record
must exist -- if it does not, "Candidate record not exist, please check !" is shown.

Source: SXM522.RPG lines 209-214 (STUDN=0 -> ERR,1), lines 216-221 (TYPE blank ->
ERR,2), lines 238-258 (TYPE='?' -> TBLF03/TBLF04 'STTYPE', TBLYN <> 'Y' -> ERR,2),
lines 260-275 (TYPCDE CHAIN TBLFLD -> TDESC), lines 277-285 (STUDN CHAIN SXMCAN: found
-> RTRPAY; not found -> ERR,3); error text lines 321-323.

### BR-008: Candidate Type Description Resolution

**Rule:** The Candidate Type description shown beside the type field is resolved by
chaining the Field Description table (TBLFLD) with table name 'STTYPE' and the type
value; when no description exists, the field is shown blank.

Source: SXM522.RPG lines 53-62 (TYPCDE KLIST 'STTYPE'+TYPE; CHAIN TBLFLD -> TDESC),
lines 260-268 (same lookup after validation).

### BR-009: Candidate Type Field Is Display-Only

**Rule:** On this screen the Candidate Type field is defined output-only: the program
sets it (initial value '0'; the payer search keeps it '0') and the user cannot key it.
The type is therefore fixed for records entered through this module unless the detail
program (SXM521) allows a change -- Unable to determine from source code (SXM521 is not
staged).

Source: SXM522FM.DSPF line 58 (TYPE 1A O 9 32 -- output only); SXM522.RPG lines 46,
127 (TYPE initialised / set to '0').

### BR-010: Detail Maintenance Delegated to SXM521

**Rule:** Cmd07 (Accept) does not itself read or write any candidate record. It calls
the candidate maintenance detail program SXM521 with the user number, candidate
reference number, candidate type, add flag, and a global-member parameter; SXM521 then
performs the actual record display/maintenance. SXM521's source is not staged, so its
internal behaviour is Unable to determine from source code. After the detail program
returns, the add flag is cleared and the search screen is re-displayed.

Source: SXM522.RPG lines 289-302 (TAG02: CALL SXM521 par INNUMB/STUDN/TYPE/ADDFLG/
XMEM#; STUDN=0 -> clear SNAME; ADDFLG cleared; GOTO START).

### BR-011: Name Concatenation

**Rule:** Display names are always built by the shared utility SST508 from the record's
name parts (first / last / other), never stored as a single name field by this program.

Source: SXM522.RPG lines 309-316 (RTRPAY: CALL SST508 par SXCFNA/SXCLNA/SXCONA ->
SNAME), lines 138-143 (payer-search path).

### BR-012: Screen Date and Time Display

**Rule:** The system date shown at the top of the screen (with century) is retrieved at
startup by DATE10; a DAT507 conversion also computes an internal current-date value
(YYYYMMDD) used by the program.

Source: SXM522.RPG lines 85-97 (CALL DATE10 par SCDATE; TIME TTIME; CALL DAT507
DMY->YMD -> CURYMD); SXM522FM.DSPF lines 33-41 (Date/Time display fields).

---

## 9. User Stories

### US-001 | Secure Access to Exam Candidate Master Maintenance

**As a** Examination Administration user,
**I want to** have my School User registration verified before the maintenance screen
opens,
**so that** only authorised users can reach candidate data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM522CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM522' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM522 is called with my user number
  and the search screen (SCRN1) opens.
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given my school-access list: at startup the program scans it for a store number 150;
  only when found is the Add Record key activated for me.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Locate a Candidate Record

**As a** Examination Administration user,
**I want to** find the candidate record I want to work on using several helpers,
**so that** I can reach it without knowing exact file keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a Candidate Reference# on the search screen and press Cmd07 (Accept):
  the program requires the reference not to be blank ("Candidate Reference# cannot be
  blank !") and the candidate record to exist ("Candidate record not exist, please
  check !"); on success the detail program (SXM521) is called with the reference and
  the candidate name is displayed.
- Given I press Cmd02: the Candidate search screen (SXM524) opens; picking a row returns
  a candidate reference number and name parts and the detail program is called;
  cancelling returns me to the search screen.
- Given I press Cmd03: the Payer search (SPM512) opens; picking a person returns a
  number, the name is concatenated (SST508), and the detail program is called;
  cancelling returns me to the search screen.
- Given I press the Roll up or Roll down key: the search screen steps to the first /
  last candidate record in file order, wrapping at the ends, and shows that record's
  concatenated name.
- Given the Candidate Type field: it is display-only; the program sets it (initial value
  '0') and shows its description from the field-description table.

**Business Rules Covered:** BR-003, BR-004, BR-006, BR-007, BR-008, BR-009, BR-011

### US-003 | Add a New Candidate Record (Head-Office Users)

**As a** Head-office examination user (store-150 access),
**I want to** start a new non-student candidate record,
**so that** external candidates can be registered for exams.

**Priority:** P0 -- Must Have | **Confidence:** Medium (detail program not staged)

#### Acceptance Criteria

- Given my school-access list contains store 150: the Add Record key (Cmd09) is active;
  pressing it sets the add flag and calls the detail program (SXM521) in add mode.
- Given my school-access list does not contain store 150: the Add Record key is
  inactive and the program ignores Cmd09; no new record can be started.
- Given the detail program returns: the add flag is cleared and the search screen is
  re-displayed.
- Given the internal maintenance rules inside SXM521: Unable to determine from source
  code (SXM521 is not staged).

**Business Rules Covered:** BR-002, BR-010

### US-004 | Open a Candidate for Maintenance via the Detail Program

**As a** Examination Administration user,
**I want to** hand a located candidate to the detail maintenance program,
**so that** the candidate's record can be viewed and changed.

**Priority:** P0 -- Must Have | **Confidence:** Medium (detail program not staged)

#### Acceptance Criteria

- Given a candidate reference number is on the screen and the record exists: pressing
  Cmd07 calls SXM521 with my user number, the reference number, the candidate type, and
  the add flag.
- Given SXM521 returns: this program clears the add flag and re-displays the search
  screen; no file changes are made by SXM522 itself.
- Given the field-level rules inside SXM521 (what can be changed, validation, audit
  stamping): Unable to determine from source code (SXM521 is not staged).
- Given the former global-member search (Cmd04): it was removed from the source in
  September 2009 and is no longer available.

**Business Rules Covered:** BR-005, BR-010

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Candidate Master Maintenance (SXM522CL / SXM522)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMCAN, TBLFLD, SCHUALL1, MENUCTL, SCHUAL (commented out)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Four active database files are accessed by the SXM522 module. The central entity is the
**Exam Candidate** record (SXMCAN); this program only reads it (existence check and
roll-key browsing) -- all writes happen in the detail program SXM521, which is not
staged. The other files support type-description lookup, the add-authority gate, and
screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Candidate | SXMCAN | Unable to determine from source code (not staged) | Candidate Reference# (inferred from chained usage) | Central entity; read for existence check and roll-key browsing; maintained by SXM521 (not staged) |
| Field Description | TBLFLD | Not staged | Table Name + Value (inferred) | Resolves the candidate type description under table 'STTYPE'; validates type values via TBLF03/TBLF04 |
| School Access List | SCHUALL1 | Not staged | User Number (+ store number in record) | Scanned at startup for a store-150 record to enable the Add capability |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CANDIDATE {
        numeric CandidateReference PK
        string FirstName
        string LastName
        string OtherName
    }
    FIELD_DESCRIPTION {
        string TableName PK
        string TableValue PK
        string TableDescription
        string ValidFlag
    }
    SCHOOL_ACCESS_LIST {
        numeric UserNumber PK
        numeric StoreNumber PK
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_CANDIDATE }o--|| FIELD_DESCRIPTION : "typed per STTYPE table"
    SCHOOL_ACCESS_LIST ||--o{ EXAM_CANDIDATE : "store 150 enables add of"
    SYSTEM_CONTROL ||--o{ EXAM_CANDIDATE : "screen header for"
```

### 9A.3 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM522 are listed.

### 9A.3.1 Exam Candidate (SXMCAN)

**Purpose:** Register of non-student exam candidates. This program reads it only:
chained by Candidate Reference# for the existence check, and read sequentially for
roll-key browsing. All record maintenance happens in SXM521 (not staged).

> **Gap:** the SXMCAN physical file source is not staged. The fields below are those
> provable from SXM522.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Candidate Reference# | SXNUMB | Numeric 8,0 (inferred) | PK (inferred) | The on-screen key; chained and set-positioned by it |
| First Name | SXCFNA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Last Name | SXCLNA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Other Name | SXCONA | Character (inferred) | -- | Name part; concatenated by SST508 |

### 9A.3.2 Field Description (TBLFLD)

**Purpose:** Generic lookup of table descriptions by table name + value. Read-only.
Used with table name 'STTYPE' to resolve the candidate type description, and with the
TBLF03/TBLF04 utilities for the '?' value prompt and validation.

> **Gap:** the TBLFLD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | Key part 1 (inferred) | 'STTYPE' for candidate types |
| Table Value | TBLVAL | Character 6 | Key part 2 (inferred) | The type code |
| Table Description | TBLDSC | Character 35 | -- | Shown beside the type field |
| Valid Flag | TBLYN | Character 1 | -- | 'Y' = valid value (used by TBLF04) |

### 9A.3.3 School Access List (SCHUALL1)

**Purpose:** List of schools each user may access. Read-only; scanned at startup with
the signed-on user number. When any record shows store number 150, the Add capability is
enabled for the session.

> **Gap:** the SCHUALL1 file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | Unable to determine from source code | Numeric 5,0 (inferred) | Key part 1 (inferred) | Set-positioned and read with the signed-on user number |
| Store Number | STRNUM | Numeric 3,0 (inferred) | Key part 2 (inferred) | Compared against 150 for the add gate |

### 9A.3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Candidate | Field Description | SXMCAN -> TBLFLD | Many-to-one, read-only | Confirmed | The candidate type value is resolved to a description under table 'STTYPE'. |
| R-002 | School Access List | Exam Candidate | SCHUALL1 -> SXMCAN | One-to-many (authority source) | Confirmed | A user's store-150 access record enables adding candidate records; the link is behavioural, not a key. |
| R-003 | Exam Candidate | System Control | SXMCAN -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Router program | SXM522 performs no candidate writes; it validates keys and delegates maintenance to SXM521 (not staged). |
| Add gate | Store-150 access (scanned at startup) activates the Add Record key; the key is also indicator-gated in the DSPF. |
| Type fixed at '0' | The Candidate Type field is output-only; the program initialises it to '0' and the payer search keeps it '0'. |
| Name is derived | No stored full name; SST508 concatenates first/last/other parts for display. |
| Roll wrap-around | Roll up/down use SETLL+READ and SETGT+READP with *HIVAL/*ZERO sentinels. |
| Member search removed | The ECM611 global-member search path was commented out in 09/2009. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM522' | Program ends silently, no screen shown |
| V-002 | Startup | School access list | User has a record with store number 150 | Add Record key inactive (no message) |
| V-003 | SCRN1 | Candidate Reference# | Not blank on Cmd07 | "Candidate Reference# cannot be blank !" |
| V-004 | SCRN1 | Candidate type | Not blank; valid value of table 'STTYPE' (field is display-only) | Internal error raised (message text empty in table) |
| V-005 | SCRN1 | Candidate record | Must exist in SXMCAN on Cmd07 | "Candidate record not exist, please check !" |
| V-006 | SCRN1 Cmd09 | Add authority | ALLOWA flag and indicator 14 both set | Key not processed (key inactive on the screen) |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Candidate Reference# | Data key | Identifies the exam candidate record |
| Add flag (ADDFLG) | Control | Marks Add mode for the detail program call |
| Allow flag (ALLOWA) + indicator 14 | Control | Store-150 add gate |
| Error message array (ERR) | Control | Compile-time messages; ERR,2 has no text |
| Candidate type key list (TYPCDE) | Control | 'STTYPE' + type chain key for TBLFLD |

---

## 12. Database Analysis

### 12.1 SXMCAN -- Exam Candidate (primary, read-only here)

Keyed access file. Operations used: CHAIN (existence check on Cmd07), SETLL + READ
(roll up), READP + SETGT (roll down). No write operations in this program. Full layout:
Unable to determine from source code (file source not staged).

> **Figure 4 -- ERD** (full diagram in section 9A.2)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 TBLFLD -- Field Description (read-only)

Chained by table name + value ('STTYPE' + type); supplies the type description
(TBLDSC) and, via TBLF04, the validity flag (TBLYN). Not staged.

### 12.3 SCHUALL1 -- School Access List (read-only)

Set-positioned and read sequentially by user number at startup; records' store numbers
are compared against 150. Not staged.

### 12.4 MENUCTL -- System Control (read-only)

Screen header/footer text. CTLSRC; staged in _SUBPROGRAMS.

---

## 13. Data Flow

1. Menu -> SXM522CL: user profile -> SGM580 -> user number.
2. SXM522 -> SCHUALL1: user number in; store numbers scanned for 150.
3. SXM522 -> SXM524 / SPM512: name work areas in; reference/person number out.
4. SXM522 <-> SXMCAN: reference number in; name parts out (display + existence).
5. SXM522 <-> TBLFLD: 'STTYPE' + type in; description out.
6. SXM522 -> SXM521: user number, reference, type, add flag, member parameter.
7. SXM522 -> SST508: name parts in; concatenated name out.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ("SXM522", "Non-Student Exam Candidate Maintenance")

| Field | Business Name | Input/Output | Notes |
|---|---|---|---|
| STUDN | Candidate Reference# | Input | Numeric 8; error indicator 21 |
| SNAME | Candidate Name | Output | 40 chars, concatenated by SST508 |
| TYPE | Candidate Type | Output only | 1 char; set by program ('0'); error indicator 22 |
| TDESC | Candidate Type description | Output | 35 chars, from TBLFLD |
| ERROR | Error line | Output | 60 chars, red |
| SCDATE / TIME | System date / time | Output | DATE10 + system time |

Command prompts: Cmd01 Return, Cmd02 Search Candidates, Cmd03 SrchPayer(wPayment),
Cmd07 Accept, Cmd09 Add Record (active only under indicator 14 -- store-150 gate).
Roll up (88) / Roll down (89).

---

## 15. Reports

No reports are produced by this module. (No print files are declared in the staged
source.)

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SXM522CL | SGM580 | 'SCH', user profile, MINLVL=1, user number, user level, 'SXM522', cancel code, store number, special level | School User authentication gate | Available (SCSRC) |
| SXM522CL | SXM522 | user number | Launch main program | Available (staged) |
| SXM522 | SXM524 | candidate reference, surname, first name, other name | Candidate search screen (Cmd02) | Not found (not staged) |
| SXM522 | SPM512 | student number, surname, first name, other name | Payer search (Cmd03) | Available (SPM_Cash_Refund_Enquiry) |
| SXM522 | SST508 | first name, last name, other name, output name | Name concatenation | Available (_SUBPROGRAMS) |
| SXM522 | SXM521 | user number, candidate reference, type, add flag, member number | Candidate detail maintenance | Not found (not staged) |
| SXM522 | ECM611 | (call commented out since 09/2009) | Global member search (removed) | Available (_SUBPROGRAMS) -- not called |
| SXM522 | TBLF03 | table name, value | '?' prompt for table values | Available (MMSRC) |
| SXM522 | TBLF04 | table name, value, description, valid flag | Table value validation | Available (MMSRC) |
| SXM522 | DATE10 | date field | Current screen date with century | Available (CTLSRC) |
| SXM522 | DAT507 | date in, format, format out, date out | DMY->YMD conversion | Available (CTLSRC) |

### 16.2 Display Files

| File | Records | Used By |
|---|---|---|
| SXM522FM | SCRN1 | SXM522 (workstation file SXM522FMCF) |

---

## 17. Error Handling

Errors are shown on the screen error line (60-char red field, positioned by indicators
21/22) from the compile-time ERR array. No job log or spill-file handling is visible in
the staged source. Note: ERR,2's message table entry is blank, so a type-validation
failure produces an empty error line (latent defect). Because this program performs no
file writes, no partial-update recovery is needed here; write-side error handling lives
in SXM521 (Unable to determine from source code).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='SXM522' (silent end on failure) |
| Add gate | Store-150 access scan at startup; Add key indicator-gated in the DSPF and re-checked on Cmd09 |
| Write authority | None in this program; SXMCAN opened keyed-read only. Writes occur in SXM521 (not staged) |
| Audit trail | Stamping happens inside SXM521 -- Unable to determine from source code |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination Menu] --> SXM522CL[SXM522CL controller]
    SXM522CL --> SGM580[SGM580 auth gate]
    SXM522CL --> SXM522[SXM522 main program]
    SXM522 --> SXM524[SXM524 candidate search - NOT STAGED]
    SXM522 --> SXM521[SXM521 candidate detail - NOT STAGED]
    SXM522 --> SPM512[SPM512 payer search]
    SXM522 --> SST508[SST508 name concatenation]
    SXM522 --> TBLF03[TBLF03 table prompt]
    SXM522 --> TBLF04[TBLF04 table validation]
    SXM522 --> DATE10[DATE10 screen date]
    SXM522 --> DAT507[DAT507 date conversion]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM522CL | Controller: auth + parameters |
| 1 | SXM522 | Main program (router / search) |
| 2 | SXM524, SXM521, SPM512, SST508, TBLF03, TBLF04, DATE10, DAT507 | Search, detail, utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM522CL.CLP] --> RPG[SXM522.RPG]
    RPG --> DSPF[SXM522FM.DSPF]
    RPG --> F1[(SXMCAN)]
    RPG --> F2[(TBLFLD)]
    RPG --> F3[(SCHUALL1)]
    RPG --> F4[(MENUCTL)]
    RPG --> P1[SXM524]
    RPG --> P2[SXM521]
    RPG --> P3[SPM512]
    RPG --> P4[SST508]
    RPG --> P5[TBLF03 / TBLF04]
    RPG --> P6[DATE10 / DAT507]
    CLP --> P7[SGM580]
```

---

## 21. Logical Architecture

- **Presentation:** SXM522FM single-record green-screen (search / router).
- **Control:** SXM522CL (auth) + SXM522 command-key loop with a startup authority scan.
- **Domain logic:** key validation, type-description lookup, existence check, add gate.
- **Data:** SXMCAN read-only; all writes delegated to SXM521.

---

## 22. Diagram Index

| Figure | Title | Location | File |
|---|---|---|---|
| 1 | Process Flow | Section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | Section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | Section 9A.2, 12.1 | diagrams/fig4_erd.jpg |

---

## 23. Technical Observations

### 23.1 Code Complexity

- Small 323-line RPG III program; most complexity is in the duplicated type-validation
  logic and the startup authority scan.

### 23.2 Notable Patterns

- Router pattern: validation + delegation to a detail program (SXM521).
- Authority-scan-at-startup pattern: store-150 check enables a function key.
- Derived display name via SST508 (no stored full name).
- Roll-key wrap-around browsing (SETLL/READ and SETGT/READP with *HIVAL/*ZERO
  sentinels).

### 23.3 Missing Documentation

- SXM521 and SXM524 sources (not staged) -- all write-side and search behaviour.
- SXMCAN, TBLFLD, SCHUALL1 file layouts (not staged).
- Menu option number (not in source).

### 23.4 Commented-out / removed code

- The Cmd04 global-member search block (ECM611 call) was commented out by the 09/2009
  change "Remove Search Members" (marker "06099C", lines 149-171).
- The SCHUAL file declaration and SETLL/READE operations were commented out by the
  03/2007 change (markers "07032F"/"07032C", lines 29, 65-69), replaced by SCHUALL1.
- The SCHDFS/education-user check ("Education User / STRNUM ANDEQ150") was simplified
  to a plain store-150 test in the same era (commented lines 71-73).
- ERR,2 is referenced in the program but its message table entry (index 02) contains no
  text -- latent defect, not commented-out code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SXMCAN | Exam Candidate records (read) | Not found (not staged) |
| TBLFLD | Field Description table (read) | Not found (not staged) |
| SCHUALL1 | School Access List (read at startup) | Not found (not staged) |
| MENUCTL | System Control (read) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SCHUAL | School User Access (declared, commented out) | Not used by staged body |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SXM522CL | Controller | Available (staged) |
| SXM522 | Main program | Available (staged) |
| SGM580 | Auth gate | Available (SCSRC) |
| SXM524 | Candidate search | Not found |
| SXM521 | Candidate detail maintenance | Not found |
| SPM512 | Payer search | Available (SPM_Cash_Refund_Enquiry) |
| SST508 | Name concatenation | Available (_SUBPROGRAMS) |
| ECM611 | Global member search (call removed) | Available (_SUBPROGRAMS) |
| TBLF03 | Table value prompt | Available (MMSRC) |
| TBLF04 | Table value validation | Available (MMSRC) |
| DATE10 | Screen date | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Records | Availability |
|---|---|---|
| SXM522FM | SCRN1 | Available (staged) |

### A.4 Printer Files

None declared by this module.

### A.5 Summary

5 database files referenced (4 active + 1 commented out), 12 programs (2 staged primary,
10 callees of which 8 available and 2 not found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM522CL.CLP | 31 | 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ |
| SXM522.RPG | 323 | 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ |
| SXM522FM.DSPF | 67 | 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ |

Full text of each source file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial documentation set for S469 (SXM522) from staged source |

---

## Appendix D: Program Call Matrix

### SXM522CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School User auth gate (MINLVL=1, 'SXM522') | SGM534_Opening_Hours_Administration\SGM580.rpg |
| SXM522 | Main program (user number) | SXM522CL_Exam_Candidate_Master_Maintenance\SXM522.RPG |

### SXM522.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SXM524 | Candidate search (Cmd02) | Not found |
| SPM512 | Payer search (Cmd03) | SPM_Cash_Refund_Enquiry\SPM512.rpg |
| SST508 | Name concatenation | _SUBPROGRAMS\SST508.rpg |
| SXM521 | Candidate detail maintenance (TAG02) | Not found |
| ECM611 | Global member search (commented out) | _SUBPROGRAMS\ECM611.rpg (not called) |
| TBLF03 | Table value prompt ('?') | SGM537_Course_Base_Administration\TBLF03.rpg |
| TBLF04 | Table value validation | SGM537_Course_Base_Administration\TBLF04.rpg |
| DATE10 | Screen date with century | _SUBPROGRAMS\DATE10.rpg |
| DAT507 | Date conversion | _SUBPROGRAMS\DAT507.rpg |

---

*End of SXM522 Complete Functional Specification (Business View v2.0)*
*Traced to local staged source: SXM522CL.CLP, SXM522.RPG, SXM522FM.DSPF*
*Document standard: Business View v2 | December 2026*
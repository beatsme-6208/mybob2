# SXM523 -- Exam Candidate Application Entry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

---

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

---

## 1. Executive Summary

The Exam Candidate Application Entry module (S470) gives authorised School Users
the request screen for examination applications. The controller (SXM523CL)
performs a School User (SGM580) authentication check with minimum access level 1
and launches the programme with the internal user number. The screen accepts an
Examination Application#: on Enter the programme validates the application, loads
the applicant -- routing to the Student Master for applicant type '1' or to the
Non-Student Exam Candidate Master otherwise -- resolves the applicant name via
SST508, describes the type via business table STTYPE, and protects Crestar-
sourced candidates (candidate type 'C') from maintenance. Cmd02 searches
applications (SXM536); Cmd09 adds a new application; every maintenance path hands
off to the called programme SXM525, which performs the actual entry. Cmd03 is a
"View Subjects Taken" enquiry that gathers the grade name, applicant identity,
sub-category, and Crestar flag and delegates the display to SXM537. SXM523 itself
opens all files input-only.

SXM525, SXM536, SXM537, and the SXMEAP / SGMGRD file definitions are not staged;
their internal behaviour is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM523CL.CLP | 01_SOURCE_FILE\SXM523CL_Exam_Candidate_Application_Entry\ | Controller (auth + launch, passes INNUMB) |
| SXM523.RPG | same folder | Main program (364 lines) |
| SXM523FM.DSPF | same folder | Display file (single screen SCRN1) |

### 1.2 Scope

In scope: authentication gate, application lookup/search, applicant type routing
(student vs non-student), Crestar protection, View Subjects Taken enquiry
assembly, roll keys, handoff to SXM525, name resolution, STTYPE description
handling. Out of scope: SXM525/SXM536/SXM537 internals (not staged), SXMEAP /
SGMGRD full layouts (not staged).

---

## 2. Program Overview

### 2.1 SXM523CL (Controller, CLP)

Retrieves the user profile (RTVUSRPRF), calls SGM580 with 'SCH', the user profile,
MINLVL=1, the internal user number, the user level, PRGNM='SXM523', the cancel
code, school number, and special level. If the returned cancel code is not 'OK',
the program ends. Otherwise SXM523 is called with one parameter: the internal user
number (INNUMB).

### 2.2 SXM523 (RPG)

Program header: created 25 July 2003 TEECH ("Examination Application Entry Request
Screen"); modified 27/9/2004 ("To initialise applicant type when retrieve new
record"); modified 09 Apr 2007 ("To compile due to add new fields to file
SXMCAN"); modified 14 Feb 2011 ("Standardised address input. Change address fields
in SXMCAN from 30chars to 40chars. RECOMPILE PROGRAM."). OPM RPG with a
workstation file (SXM523FM), a 15-element error-message array (3 assigned), two
subroutines (RTRNAM, RTRPAY), and one key list (TYPCDE: 'STTYPE' + value). Opens
MENUCTL, SSTMST, SXMCAN, SXMEAP, SGMGRD, TBLFLD -- all input.

### 2.3 SXM523FM (Display File)

One record format: SCRN1 ("SXM523", "Examination Application Entry"): Exam
Application# (enterable numeric 8), Candidate Name (output 40), Candidate Number
(output 8), Candidate Type (output 1) + description (output 40). Keys: Cmd01
Return, Cmd02 Srch Application, Cmd03 View Subject Taken, Cmd07 Accept, Cmd09 Add
Record. ROLLUP(88)/ROLLDOWN(89). Error line row 20 (RED); indicator 21 highlights
the application-number field.

---

## 3. Functional Specification

### 3.1 Authentication Gate

SXM523CL retrieves the IBM i user profile and calls SGM580 (School User authority
check) with program name 'SXM523' and minimum level 1. A non-'OK' result ends the
program silently.

### 3.2 Startup

Clears the application number and candidate number to 0; clears name, type,
candidate type, and Add flag. Chains MENUCTL for the header; calls DATE10 for the
screen date with century; captures the system time; converts the screen date to a
numeric YYYYMMDD work date via DAT507. Opens SCRN1.

### 3.3 Screen (SCRN1)

- **Enter:** validates the application number (zero -> ERR,1; not in SXMEAP ->
  ERR,2), loads the applicant per type routing (type '1' -> Student Master;
  otherwise -> Non-Student Candidate Master, carrying its candidate type),
  resolves the name via SST508, and resolves the type description from STTYPE.
  If the candidate type is 'C' (Crestar), shows ERR,3 "Candidate is from Crestar,
  not allowed to maintain record!". Then reaches the "NKG GOTO START" guard
  (line 291): plain Enter only validates and redisplays.
- **Cmd02 (Srch Application):** calls SXM536; a picked application that chains in
  SXMEAP loads the applicant and proceeds to the maintenance handoff (TAG02); a
  pick that does not chain shows ERR,2; no pick redisplays.
- **Cmd03 (View Subject Taken):** requires a loaded application (ERR,1 / ERR,2);
  assembles FLAG ('C' when the exam status is 'C'), applicant number/type, grade
  name (SGMGRD), applicant name, sub-category, and type description; calls SXM537
  with all of them; redisplays SCRN1.
- **Cmd09 (Add Record):** sets the Add flag and proceeds to TAG02 (blank
  application number; SXM525 creates the application).
- **Cmd07 (Accept):** screen prompt "Cmd 07 = Accept"; the NKG guard identifies
  Cmd07 as the accepting key; the exact indicator assignment mechanism is Unable
  to determine from source code.
- **Roll up / Roll down:** step to the previous/next application record, wrapping
  at file boundaries; each record's applicant loaded with name resolution.
- **Cmd01:** end the program.

### 3.4 Maintenance Handoff (TAG02)

Every path reaching TAG02 calls SXM525 with INNUMB, APP#, STUDN, TYPE, and
ADDFLG. After return: STUDN zero clears name/type/description; TYPE '1' refreshes
the name from the Student Master; TYPE 'O' refreshes it from the Candidate
Master; the type description refreshes from STTYPE; the Add flag and candidate
type clear; SCRN1 redisplays. SXM525 internals: Unable to determine from source
code (not staged).

### 3.5 Name Resolution Subroutines

RTRNAM: SST508 with the Student Master name fields (SSFNAM, SSLNAM, SSONAM).
RTRPAY: SST508 with the Candidate Master name fields (SXCFNA, SXCLNA, SXCONA).
Both return the assembled display name (SNAME).

---

## 4. Logical Application Structure

Single-program module with one screen, two subroutines, and delegated maintenance
/ enquiry programmes:

- Mainline: startup defaults, command dispatch on SCRN1 (Enter validation with
  Crestar protection, Cmd01/02/03/07/09, roll keys 88/89), handoff TAG02.
- RTRNAM / RTRPAY: name resolution via SST508.
- External calls: SXM536 (application search), SXM537 (subjects-taken enquiry),
  SXM525 (application maintenance), SST508 (name resolution), DATE10/DAT507
  (dates).

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM523CL performs the SGM580 School User check (minimum level 1); on failure
   the program ends silently.
2. SCRN1 accepts an Examination Application#; Enter validates and loads the
   applicant with Crestar protection.
3. Cmd02/Cmd09 hand off to SXM525 for maintenance; Cmd03 delegates the subjects
   enquiry to SXM537; returns redisplay SCRN1.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Application Entry] --> B{SGM580 School User check, minimum level 1, program SXM523}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM523 called with user number]
    D --> E[Startup: clear fields, MENUCTL header, DATE10 and DAT507 date]
    E --> F[SCRN1 opens, Exam Application number enterable]
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd02 Search Application --> I[SXM536 pick returns application number] --> J{Pick made and application exists?}
    J -- no pick --> F
    J -- not found --> K[ERR,2 application not exist] --> F
    J -- yes --> L[Load applicant, handoff TAG02: call SXM525] --> M[Return, refresh name and type, clear add flag] --> F
    G -- Cmd03 View Subjects Taken --> N{Application loaded?}
    N -- no --> O[ERR,1 or ERR,2] --> F
    N -- yes --> P[Assemble grade name and Crestar flag, call SXM537 enquiry] --> F
    G -- Cmd09 Add --> Q[Add flag set, handoff TAG02: SXM525 creates application] --> M
    G -- Enter --> R[Validate application number, load applicant, Crestar check ERR,3] --> F
    G -- Roll up or down --> S[Step to adjacent SXMEAP record, load applicant] --> F
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth gate | SGM580 cancel code = 'OK' | Launch SXM523 with INNUMB, else end silently |
| Enter on SCRN1 | Application number zero / application missing | ERR,1 / ERR,2; redisplay |
| Applicant routing | Application type = '1' | Student Master chain + RTRNAM name |
| Applicant routing | Application type not '1' | Candidate Master chain + RTRPAY name; candidate type carried |
| Crestar protection | Candidate type = 'C' | ERR,3; redisplay (no maintenance) |
| Cmd03 prerequisite | Application loaded | ERR,1/ERR,2 when not; otherwise enquiry assembled |
| Crestar flag | Exam status = 'C' | FLAG 'C' passed to SXM537 |
| Roll wrap | End of file (roll up) / start of file (roll down) | Restart from first / last application |

---

## 7. State Transitions

Application records are managed through SXM525 (not staged); from SXM523's
viewpoint:

- **Non-existent** -> [Cmd09 + SXM525] -> created.
- **Existing** -> [Cmd02 pick + SXM525] -> viewed/changed.
- **Existing, Crestar candidate** -> [Enter] -> ERR,3; maintained records are not
  offered on this screen's Enter path.

Screen state: single screen SCRN1 with the Add flag carried into the SXM525
handoff and cleared on return.

---

## 8. Business Rules

### BR-001: School User Authentication Required (Minimum Level 1)

Only registered School Users with access level 1 or higher can open this module.
The controller retrieves the IBM i user profile and calls SGM580 with the program
name 'SXM523' and minimum level 1. If the check fails, the program ends silently.

Source: SXM523CL.CLP lines 6, 13, 20-23.

### BR-002: Startup Defaults

Application number and candidate number cleared to 0; name, type, candidate type,
and Add flag blank. MENUCTL supplies the header; DATE10 the screen date with
century; the system time captured; DAT507 the numeric work date.

Source: SXM523.RPG lines 43-64.

### BR-003: Application Number Validation (Enter Path)

Application number zero -> "Examination Application# cannot be blank !" (ERR,1)
with indicator 21. Otherwise the application must exist in SXMEAP; otherwise
"Examination Application# not exist, please check !" (ERR,2).

Source: SXM523.RPG lines 237-244, 276-281.

### BR-004: Applicant Type Routing (Student vs Non-Student)

TYPE = '1': student -- chain SSTMST, resolve name via RTRNAM/SST508. TYPE not
'1': non-student -- chain SXMCAN, resolve name via RTRPAY/SST508, carry the
record's candidate type (SXNTYP) to CTYPE. The type description resolves from
table STTYPE (blank when the lookup fails).

Source: SXM523.RPG lines 245-274, 179-197, 211-229, 307-326.

### BR-005: Crestar Candidates Cannot Be Maintained

CTYPE = 'C' -> ERR,3 "Candidate is from Crestar, not allowed to maintain record!"
on the Enter path; the screen redisplays.

Source: SXM523.RPG lines 283-289.

### BR-006: Enter Validation and the Cmd07 Guard

The Enter path validates, loads, and applies the Crestar restriction, then
reaches "NKG GOTO START" (line 291): plain Enter only validates and redisplays.
Indicator KG is never set explicitly in the visible source; the mechanism is
Unable to determine from source code (the prompt "Cmd 07 = Accept" identifies
Cmd07 as the accepting key).

Source: SXM523.RPG lines 234-291; SXM523FM.DSPF line 53.

### BR-007: Cmd02 Search Application

Cmd02 clears the application number and Add flag, calls SXM536. No pick
redisplays. A picked application chains SXMEAP: not found -> ERR,2; found -> load
applicant and proceed to TAG02.

Source: SXM523.RPG lines 76-100.

### BR-008: Cmd03 View Subjects Taken

Cmd03 assembles the enquiry: FLAG 'C' when SXESTS = 'C'; applicant number/type;
grade name via SGMGRD (blank when the chain fails); applicant name per BR-004;
sub-category (SXSCAT); type description from STTYPE. Calls SXM537 with INNUMB,
APP#, GRADE, STUDN, SNAME, SXSCAT, TDESC, FLAG; redisplays SCRN1. SXM537
internals: Unable to determine from source code (not staged).

Source: SXM523.RPG lines 105-161.

### BR-009: Cmd09 Add Record

Cmd09 sets the Add flag and proceeds to TAG02 with no application number; SXM525
performs the actual application entry/creation.

Source: SXM523.RPG lines 165-168.

### BR-010: Maintenance Handoff to SXM525 (TAG02)

Every path reaching TAG02 calls SXM525 with INNUMB, APP#, STUDN, TYPE, ADDFLG.
After return: STUDN zero clears name/type/description; TYPE '1' refreshes the name
from the Student Master; TYPE 'O' refreshes from the Candidate Master; the type
description refreshes from STTYPE; Add flag and candidate type clear; SCRN1
redisplays. SXM525 internals: Unable to determine from source code (not staged).

Source: SXM523.RPG lines 293-330.

### BR-011: Roll Keys Step Through Application Records

Roll up / Roll down read the previous / next SXMEAP record by application number,
wrapping at the file boundaries; each stepped record's applicant loads with name
resolution and type description.

Source: SXM523.RPG lines 170-232.

### BR-012: Name Resolution Subroutines

RTRNAM (SSTMST name parts SSFNAM/SSLNAM/SSONAM) and RTRPAY (SXMCAN name parts
SXCFNA/SXCLNA/SXCONA) both call SST508 to assemble the display name. The local
SST508 source is a placeholder stub; SST508 is available in BIBASSRC/SCSRC.

Source: SXM523.RPG lines 337-357.

---

## 9. User Stories

### US-001 | Secure Access to Application Entry

**As a** Examination Administration user, **I want to** have my School User
registration verified before the application entry screen opens, **so that** only
authorised users can work on examination applications.

Acceptance criteria:
- Given I select the menu option, when the system runs SXM523CL, then the
  controller retrieves my user profile and calls SGM580 with program name 'SXM523'
  and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM523 is called with my
  internal user number and SCRN1 opens.
- Given my registration fails, then the program ends silently with no screen shown.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Look Up an Examination Application

**As a** Examination Administration user, **I want to** find an application by
number or by search, **so that** I can view or maintain it.

Acceptance criteria:
- Given I type an Exam Application# and press Enter, then the application must
  exist; the applicant name and type are resolved and shown.
- Given the application number is zero, then ERR,1 is shown.
- Given the number does not exist, then ERR,2 is shown.
- Given Cmd02, then the application search (SXM536) opens; a picked application
  loads the applicant and proceeds to the maintenance handoff.
- Given Roll up / Roll down, then the screen steps to the adjacent application
  record, wrapping at the file boundaries.

**Business Rules Covered:** BR-003, BR-006, BR-007, BR-011

### US-003 | Correct Applicant Identification (Student vs Non-Student)

**As a** Examination Administration user, **I want** the system to recognise
whether the applicant is a school student or an external candidate, **so that**
the right master file supplies the name and type.

Acceptance criteria:
- Given the applicant type is '1', then the Student Master supplies the name.
- Given the applicant type is anything else, then the Non-Student Candidate Master
  supplies the name and the candidate type.
- Given any type, then its STTYPE description is shown.

**Business Rules Covered:** BR-004, BR-012

### US-004 | Maintain an Application via the Delegated Program

**As a** Examination Administration user, **I want** the application entry screens
to open once I have picked an application or chosen Add, **so that** I can create
or change the application details.

Acceptance criteria:
- Given a picked application or an Add, then SXM525 is called with my user number,
  the application number, the applicant number, the applicant type, and the Add
  flag.
- Given SXM525 returns, then the name and description refresh and the Add flag
  clears before the screen redisplays.
- Given the internal behaviour of SXM525: Unable to determine from source code.

**Business Rules Covered:** BR-009, BR-010

### US-005 | Crestar Candidates Are Protected

**As a** Examination Administration user, **I want** applications whose candidate
comes from Crestar to be protected from maintenance here, **so that**
Crestar-sourced records are not altered through this screen.

Acceptance criteria:
- Given a loaded non-student applicant with candidate type 'C', then ERR,3 is
  shown and the screen redisplays.
- Given any other candidate type, then maintenance proceeds normally.

**Business Rules Covered:** BR-005

### US-006 | View Subjects Taken

**As a** Examination Administration user, **I want** to inspect the subjects
attached to an application, **so that** I can review what the applicant has taken
without leaving the module.

Acceptance criteria:
- Given a loaded application and Cmd03, then the programme assembles grade name,
  applicant name, sub-category, type description, and the Crestar flag ('C' when
  the exam status is 'C').
- Given the enquiry data, then SXM537 is called and SCRN1 redisplays.
- Given the internal behaviour of SXM537: Unable to determine from source code.

**Business Rules Covered:** BR-008

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Candidate Application Entry (SXM523CL / SXM523)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMEAP, SSTMST, SXMCAN, SGMGRD, TBLFLD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Six database files are accessed by the SXM523 module. The central entity is the
**Examination Application** record (SXMEAP), which SXM523 reads (lookup, roll
keys, applicant load); the actual record maintenance is delegated to the called
programme SXM525 (not staged). The applicant identity resolves to either the
Student Master or the Non-Student Candidate Master depending on the application's
applicant type.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Application | SXMEAP | Not found (not staged; usage confirms existence) | Application Number (SXEAP#) | Record lookup, existence check, roll keys; supplies applicant number, type, exam status, grade number |
| Student Master | SSTMST | Staged in _SUBPROGRAMS (.pf) | Student Number (SSNUMB, 8,0) | Applicant name resolution when type = '1' |
| Non-Student Candidate Master | SXMCAN | Staged in _SUBPROGRAMS (.pf) | Candidate Number (SXNUMB, 8,0) | Applicant name resolution and candidate type when type is not '1' |
| Exam Grade Master | SGMGRD | Not found (not staged; usage confirms existence) | Grade Number (inferred) | Grade name lookup for the View Subjects Taken enquiry |
| Table Fields (business tables) | TBLFLD | Staged in _SUBPROGRAMS (.pf) | Field Name + Field Value | STTYPE applicant-type description resolution |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Attribute names are business terms.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION {
        numeric ApplicationNumber PK
        numeric ApplicantNumber
        string ApplicantType
        string ExamStatus
        numeric GradeNumber
        string SubCategory
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string NamePartSurname
        string NamePartMiddleLast
        string NamePartLastMaiden
    }
    NON_STUDENT_CANDIDATE_MASTER {
        numeric CandidateNumber PK
        string CandidateType
        string NamePartSurname
        string NamePartMiddleLast
        string NamePartLastMaiden
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
    }
    TABLE_FIELDS {
        string FieldName PK
        string FieldValue PK
        string Description
        string DefaultFlag
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_APPLICATION }o--|| STUDENT_MASTER : "applicant when type is 1"
    EXAM_APPLICATION }o--|| NON_STUDENT_CANDIDATE_MASTER : "applicant otherwise"
    EXAM_APPLICATION }o--|| EXAM_GRADE_MASTER : "grade for enquiry"
    EXAM_APPLICATION }o--|| TABLE_FIELDS : "type described by"
    SYSTEM_CONTROL ||--o{ EXAM_APPLICATION : "screen header for"
```

### 9A.3 Entity Definitions

Only fields actually used by SXM523 are listed. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

#### 9A.3.1 Examination Application (SXMEAP)

**Purpose:** Register of examination applications. Read by SXM523 (lookup,
existence check, roll keys, applicant load); maintained via SXM525. Source not
staged -- fields provable from SXM523.RPG usage only. Full record layout: Unable
to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SXEAP# | Numeric 8,0 (inferred) | PK | On-screen "Exam Application#" |
| Applicant Number | SXNUMB | Numeric 8,0 (inferred) | -- | Student or candidate number |
| Applicant Type | SXTYPE | Character 1 (inferred) | -- | '1' = student; 'O' = other; drives master routing |
| Exam Status | SXESTS | Character 1 (inferred) | -- | 'C' sets the Crestar-related enquiry flag in Cmd03 |
| Exam Grade Number | SXGRDN | Numeric (inferred) | -- | Resolved to a grade name via the Exam Grade master |
| Sub-Category | SXSCAT | (Unable to determine from source code) | -- | Passed to the SXM537 enquiry |

**Key design facts:**
- Addressed by the single key Application Number; roll up/down read adjacent
  records wrapping at file boundaries.
- SXM523 opens SXMEAP input-only; writes happen in SXM525 (Unable to determine
  from source code -- not staged).

#### 9A.3.2 Student Master (SSTMST)

**Purpose:** Register of school students. Read-only here. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SSTMST.pf` (record format RSSTMST, text 'Student
Master File', UNIQUE, key Student Number).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | SSNUMB | Numeric 8,0 | PK | Chained from the applicant number |
| First Name (Surname) | SSFNAM | Character 12 | -- | SST508 name resolution input |
| Middle or Last Name | SSLNAM | Character 16 | -- | SST508 name resolution input |
| Last or Maiden Name | SSONAM | Character 16 | -- | SST508 name resolution input |
| (all other fields) | -- | -- | -- | Not used by this module |

#### 9A.3.3 Non-Student Exam Candidate Master (SXMCAN)

**Purpose:** Register of external candidates. Read-only here. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SXMCAN.pf` (record format RSXMCAN, text 'Non-Student
Exam Candidate Master File', UNIQUE, key Candidate Number).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Candidate Number | SXNUMB | Numeric 8,0 | PK | Chained from the applicant number |
| Non-student Candidate Type | SXNTYP | Character 1 | -- | 'C' = Crestar (not maintainable here) |
| Name Part (Surname) | SXCFNA | Character 12 | -- | SST508 name resolution input |
| Name Part (Middle or Last) | SXCLNA | Character 16 | -- | SST508 name resolution input |
| Name Part (Last or Maiden) | SXCONA | Character 16 | -- | SST508 name resolution input |
| (all other fields) | -- | -- | -- | Not used by this module |

#### 9A.3.4 Exam Grade Master (SGMGRD)

**Purpose:** Grade name lookup for the View Subjects Taken enquiry. Source not
staged -- fields provable from SXM523.RPG usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | Unable to determine from source code | Numeric (inferred) | PK (inferred) | Chained from the application's grade number |
| Grade Name | SXMGNM | Character 8+ (inferred) | -- | Blank when the chain fails |

#### 9A.3.5 Table Fields (TBLFLD)

**Purpose:** Generic business-table store; table STTYPE holds applicant types.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Name | TBLNAM | Character 6 | PK part 1 | 'STTYPE' |
| Field Value | TBLVAL | Character 6 | PK part 2 | Type code |
| Description | TBLDSC | Character 35 | -- | Applicant type description |
| Default Flag | TBLDEF | Character 1 | -- | 'Y' if default |

#### 9A.3.6 System Control (MENUCTL)

**Purpose:** Centred system name and screen footer title. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**. No database-level
constraints are provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Application | Student Master | SXMEAP -> SSTMST | Many-to-one, read-only | Confirmed | Applicant type '1': applicant number is a student number. |
| R-002 | Examination Application | Non-Student Candidate Master | SXMEAP -> SXMCAN | Many-to-one, read-only | Confirmed | Applicant type not '1': candidate number; candidate type carried (Crestar protection). |
| R-003 | Examination Application | Exam Grade Master | SXMEAP -> SGMGRD | Many-to-one, read-only | Confirmed | Grade number resolved to grade name for the enquiry. |
| R-004 | Examination Application | Table Fields | SXMEAP -> TBLFLD | Many-to-one (type code), read-only | Confirmed | Applicant type described via table STTYPE. |
| R-005 | Examination Application | System Control | SXMEAP -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Gatekeeper pattern | SXM523 validates and picks; SXM525 (not staged) performs the actual maintenance. |
| Dual applicant routing | One number field points to either master depending on the application's type. |
| Crestar protection | Candidate type 'C' blocks maintenance with ERR,3. |
| Enquiry split | Cmd03 assembles enquiry data and delegates the display to SXM537. |
| Single-field key | Application Number (SXEAP#). |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM523' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Exam Application# | Not zero; exists in SXMEAP | "Examination Application# cannot be blank !" / "Examination Application# not exist, please check !" |
| V-003 | SCRN1 | Candidate type (Enter path) | Not 'C' (Crestar) | "Candidate is from Crestar, not allowed to maintain record!" |
| V-004 | SCRN1 (Cmd03) | Loaded application | Application number non-zero; exists in SXMEAP | ERR,1 / ERR,2 |

---

## 11. Business Objects

| Object | Kind | Responsibility |
|---|---|---|
| SXM523CL | CL controller | Auth gate + launch with INNUMB |
| SXM523 | RPG program | Validation, applicant routing, Crestar protection, handoff |
| RTRNAM (subroutine) | Internal | Student name resolution via SST508 |
| RTRPAY (subroutine) | Internal | Candidate name resolution via SST508 |
| TYPCDE (key list) | Internal | 'STTYPE' + value chain for TBLFLD |
| ERR (array, 15x60) | Internal | Error message table (3 assigned) |

---

## 12. Database Analysis

### 12.1 SXMEAP -- Examination Application (primary data)

Keyed physical file: Application Number (SXEAP#, inferred from usage). Opened
input-only by SXM523; maintained via SXM525. Source not staged; full layout:
Unable to determine from source code.

> **Figure 4 -- ERD** (see Section 9A.2)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 SSTMST -- Student Master (read-only)

Keyed by Student Number; supplies applicant names for type '1'. Staged .pf in
_SUBPROGRAMS.

### 12.3 SXMCAN -- Non-Student Candidate Master (read-only)

Keyed by Candidate Number; supplies applicant names and candidate types. Staged
.pf in _SUBPROGRAMS.

### 12.4 SGMGRD -- Exam Grade Master (read-only)

Keyed by grade number (inferred); supplies grade names for the enquiry. Source
not staged.

### 12.5 TBLFLD -- Table Fields (read-only)

Keyed by Field Name + Field Value; supplies STTYPE descriptions. Staged .pf.

### 12.6 MENUCTL -- System Control (read-only)

Key 1; supplies CTLCTR (header) and CTLSCR (footer). Staged in _SUBPROGRAMS.

---

## 13. Data Flow

1. Menu -> SXM523CL -> SGM580 (auth) -> SXM523 (param: INNUMB).
2. SXM523 -> MENUCTL (header), DATE10/DAT507 (date).
3. Enter -> SXMEAP (application existence) -> SSTMST or SXMCAN (applicant) ->
   SST508 (name) -> TBLFLD (type description) -> Crestar check.
4. Cmd02 -> SXM536 (application pick) -> SXMEAP (existence) -> TAG02.
5. Cmd03 -> SXMEAP -> SSTMST/SXMCAN (name) -> SGMGRD (grade name) -> TBLFLD ->
   SXM537 (enquiry).
6. Cmd09 -> TAG02 -> SXM525 (maintenance with INNUMB, APP#, STUDN, TYPE,
   ADDFLG).
7. Roll keys -> SXMEAP (READ/READP) -> applicant load.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Application Entry Screen ("SXM523", "Examination Application Entry")

| Field | Business meaning | Behaviour |
|---|---|---|
| Exam Application# | Application number | Enterable (numeric 8, zero-suppressed); only enterable field |
| Candidate Name | Resolved display name | Output (40, pink) |
| Candidate Number | Applicant number | Output (8, zero-suppressed) |
| Candidate Type | Applicant type code | Output only (1, turquoise) |
| (type description) | STTYPE description | Output only (40, blue) |
| Error line | Error message | Red output at row 20; indicator 21 highlights the application-number field |

Keys: Cmd01 Return, Cmd02 Srch Application, Cmd03 View Subject Taken, Cmd07
Accept, Cmd09 Add Record. ROLLUP(88)/ROLLDOWN(89).

---

## 15. Reports

None. This module produces no printed output.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SXM536 | SXM523 (Cmd02) | Application search | Not found (not staged) |
| SXM537 | SXM523 (Cmd03) | View Subjects Taken enquiry | Not found (not staged) |
| SXM525 | SXM523 (TAG02) | Application entry/maintenance | Not found (not staged) |
| SGM580 | SXM523CL | School User authentication (MINLVL=1, PRGNM='SXM523') | Available (SCSRC, staged copies) |
| SST508 | SXM523 (RTRNAM, RTRPAY) | Name resolution from name parts | Available (SCSRC; local copy is a placeholder stub) |
| DATE10 | SXM523 | Screen date with century | Available (CTLSRC; _SUBPROGRAMS staged) |
| DAT507 | SXM523 | Date format conversion | Available (CTLSRC; _SUBPROGRAMS staged) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SXM523FM | SCRN1 | Workstation file; ROLLUP(88)/ROLLDOWN(89) |

---

## 17. Error Handling

Validation failures write a message from the ERR array into the on-screen error
line (row 20, RED) and redisplay SCRN1 with indicator 21 highlighting the
application-number field. No job log messages are issued by the RPG.
Authentication failure ends the controller silently. Three messages are assigned
(see Section 8 / BR wiki section 4); ERR,4 through ERR,15 are never assigned.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='SXM523' (SXM523CL) |
| Access level | Hardcoded in the controller; source change required to modify |
| Write authority | SXM523 opens all files input-only; all writes happen in SXM525 |
| Data protection | Crestar candidates (type 'C') rejected on the Enter path (ERR,3) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination Menu] --> CLP[SXM523CL controller]
    CLP --> AUTH[SGM580 School User auth check]
    CLP --> PGM[SXM523 main program]
    PGM --> S536[SXM536 application search]
    PGM --> S537[SXM537 subjects taken enquiry]
    PGM --> S525[SXM525 application maintenance]
    PGM --> SST[SST508 name resolution]
    PGM --> D10[DATE10 screen date]
    PGM --> D507[DAT507 date conversion]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM523CL | Auth gate and launch |
| 1 | SXM523 | Main program (request screen / gatekeeper) |
| 2 | SXM536, SXM537, SXM525, SST508, DATE10, DAT507 | Callee utilities / searches / maintenance |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM523CL] --> PGM[SXM523]
    PGM --> DSPF[SXM523FM display file]
    PGM --> EAP[(SXMEAP exam application)]
    PGM --> STM[(SSTMST student master)]
    PGM --> CAN[(SXMCAN candidate master)]
    PGM --> GRD[(SGMGRD exam grade master)]
    PGM --> TBLD[(TBLFLD table fields)]
    PGM --> CTRL[(MENUCTL system control)]
    PGM --> UTILS[DATE10, DAT507, SST508]
    PGM --> SEARCHES[SXM536, SXM537]
    PGM --> MAINT[SXM525 maintenance]
    CLP --> AUTH[SGM580]
```

---

## 21. Logical Architecture

Presentation (SXM523FM, 1 screen) + single RPG program layer (request screen:
validation, applicant routing, Crestar protection, dispatch) + delegated
maintenance/enquiry programmes (SXM525, SXM537) + shared utility layer (dates,
name resolution) + data layer (SXMEAP primary, read-only here). No batch
processing, no spooled output.

---

## 22. Diagram Index

| Figure | File | Location |
|---|---|---|
| fig1_process_flow.jpg | diagrams/ | Section 5.2 (also BR wiki section 5) |
| fig2_component_graph.jpg | diagrams/ | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/ | Section 19 |
| fig4_erd.jpg | diagrams/ | Sections 12.1 and 9A.2 (also ERD doc) |

---

## 23. Technical Observations

### 23.1 Code Complexity

- The applicant-load logic (type routing + name resolution + STTYPE description)
  is repeated in four places (Enter path, roll up, roll down, post-maintenance
  refresh in TAG02); each copy differs slightly (e.g. TAG02 tests TYPE 'O'
  explicitly for the candidate refresh, the Enter path tests "not '1'").
- One NKG guard (line 291) gates the proceed path; indicator KG is never set
  explicitly in the visible source -- Unable to determine from source code.

### 23.2 Notable Patterns

- Dual master routing on a single applicant number field (student vs candidate).
- Enquiry assembly then delegate: Cmd03 gathers parameters and calls SXM537.
- Crestar protection implemented purely on the Enter path (CMD 02 / Cmd09 do not
  re-test the candidate type before handing off -- SXM525's internal checks are
  Unable to determine from source code).

### 23.3 Missing Documentation

- SXMEAP and SGMGRD file definitions are not staged; layouts inferred from usage.
- SXM536, SXM537, SXM525 are not staged; their behaviour is Unable to determine
  from source code.
- The local SST508.rpg is a placeholder stub (read live from BIBASSRC/SCSRC).

### 23.4 Commented-out / removed code / anomalies

- Line 143: the SGMGRD chain uses indicator operand "85" with a following test on
  indicator 85 (consistent), while nearby chains use 96/97/98/99 -- the mix of
  test indicators is documented as-is.
- The Cmd03 chain of SSTMST (line 130) uses indicator 96 while the equivalent
  chain in the roll-key blocks uses 98; the difference has no behavioural effect
  visible in the source.
- Startup does not clear the error line explicitly before the first EXFMT; it is
  cleared immediately after (line 69).
- Header history records a 2004 change ("initialise applicant type when retrieve
  new record") whose visible effect is the TYPE/CTYPE clearing on startup and
  after maintenance; the exact original change location is not marked in source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Description | Availability |
|---|---|---|
| SXMEAP | Examination Application file | Not found (not staged; usage confirms existence) |
| SSTMST | Student Master | Available (_SUBPROGRAMS staged .pf) |
| SXMCAN | Non-Student Exam Candidate Master | Available (_SUBPROGRAMS staged .pf) |
| SGMGRD | Exam Grade master | Not found (not staged; usage confirms existence) |
| TBLFLD | Table Fields File (STTYPE) | Available (_SUBPROGRAMS staged .pf) |
| MENUCTL | System Control | Available (CTLSRC; _SUBPROGRAMS staged .pf) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM523CL | Controller | Available (staged) |
| SXM523 | Main program | Available (staged) |
| SXM536 | Application search | Not found (not staged) |
| SXM537 | Subjects-taken enquiry | Not found (not staged) |
| SXM525 | Application maintenance | Not found (not staged) |
| SGM580 | School User auth | Available (SCSRC, staged copies) |
| SST508 | Name resolution | Available (SCSRC; local copy placeholder) |
| DATE10 | Screen date | Available (CTLSRC; _SUBPROGRAMS staged) |
| DAT507 | Date conversion | Available (CTLSRC; _SUBPROGRAMS staged) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM523FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

9 programs, 6 database files, 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM523CL.CLP | 31 | 01_SOURCE_FILE\SXM523CL_Exam_Candidate_Application_Entry\ |
| SXM523.RPG | 364 | same folder |
| SXM523FM.DSPF | 67 | same folder |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 rebuild from staged source (batch S466-S470 instructions) |

---

## Appendix D: Program Call Matrix

### SXM523CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='SXM523') | BIBASSRC/SCSRC (Available) |
| SXM523 | Launch main program (PARM INNUMB) | This folder (Available) |

### SXM523.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM536 | Application search (Cmd02) | Not staged (Not found) |
| SXM537 | Subjects-taken enquiry (Cmd03) | Not staged (Not found) |
| SXM525 | Application maintenance (TAG02) | Not staged (Not found) |
| SST508 | Name resolution (RTRNAM, RTRPAY) | BIBASSRC/SCSRC (local placeholder) |
| DATE10 | Screen date with century | _SUBPROGRAMS / BIBASSRC/CTLSRC (Available) |
| DAT507 | Date conversion | _SUBPROGRAMS / BIBASSRC/CTLSRC (Available) |

---

*End of SXM523 Complete Functional Specification (Business View v2.0)*
*Business rules traced to local staged source: SXM523CL.CLP, SXM523.RPG, SXM523FM.DSPF*
*Document standard: Business View v2 | December 2026*
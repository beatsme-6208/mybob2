# SXM625 -- Exam Candidate Application Enquiry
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

The Exam Candidate Application Enquiry module (S449) is the entry point for looking up
a candidate's examination application. The controller (SXM625CL) performs a School User
(SGM580) authentication check with minimum access level 1. The programme (SXM625) shows
a single lookup screen ("Exam Candidate Application Enquiry") where the user identifies
a candidate by Candidate Type ('1' = Student, other = Non-Student/Payee) and Candidate
Ref# (Student Number or Payee/Candidate Number), with the candidate's name resolved and
displayed. The candidate can be positioned by direct entry (with validation), by
Roll-key browsing of the master files, or by the student search (Cmd02, SST501) or the
payee search (Cmd03, SXM524). Cmd07 (Accept) -- or a search pick -- hands the Candidate
Ref# and Type to the application enquiry program SXM624.

SXM624 and SXM524 are NOT staged; the application enquiry screens and the payee search
are Unable to determine from source code. The module itself is read-only.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM625CL.CLP | 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\ | Controller (auth + launch) |
| SXM625.RPG | same folder | Main program (340 lines) |
| SXM625FM.DSPF | same folder | Display file (SCRN1 only) |

### 1.2 Scope

In scope: authentication gate, candidate lookup screen, validation, roll browsing,
searches, and the handoff to SXM624. Out of scope: SXM624's application enquiry, SXM524's
payee search (not staged).

---

## 2. Program Overview

### 2.1 SXM625CL (Controller, CLP)

Declares the authentication variables plus &FLAG, &INCNTR, &NAME, and &CMD (the last
four are declared but never used in the active program body). Retrieves the user profile
(RTVUSRPRF), calls SGM580 with 'SCH', the user profile, MINLVL=1, the internal user
number, the user level, PRGNM='SXM625', the cancel code, school number, and special
level. If the returned cancel code is not 'OK', the program ends. Otherwise SXM625 is
called with the internal user number (&INNBR).

### 2.2 SXM625 (RPG)

Program header: "Enquiry of examination candidate Application on non-student#/student#",
written 15 Dec 2009 by TeeCH; modified 14 Feb 2011 (standardised address input; SXMCAN
address fields changed from 30 to 40 characters; recompile); screen header renamed
08/12/15 by TAYLH. OPM RPG with a workstation file (SXM625FM), a 15-element error-message
array, and subroutines RTRNAM / RTRPAY. Opens MENUCTL, SSTMST, SXMCAN, TBLFLD -- all
input (read-only). PLIST: one parameter, INNUMB (the school user internal number); note
that no active code reads INNUMB (it was used only by the commented-out SXM582 call).

### 2.3 SXM625FM (Display File)

One record format: SCRN1. Title block 'SXM625' + "Exam Candidate Application Enquiry";
system name from MENUCTL (CTLCTR), footer from CTLSCR; date/time display; fields:
Candidate Ref# (STUDN, with note "(Candidate Ref# = Student# or Payee#)"), candidate
name (SNAME, output), Candidate Type (TYPE, input with '?' hint) and type description
(TDESC, output); error line at row 19 (ERROR). Command keys: CF01 Return, CF02 Srch
Student, CF03 Srch Payee, CF07 Accept. Roll-up (88) / Roll-down (89) keys defined.

---

## 3. Functional Specification

### 3.1 Authentication Gate

SXM625CL retrieves the IBM i user profile and calls SGM580 (School User authority check)
with program name 'SXM625' and minimum level 1. A non-'OK' result ends the program.

### 3.2 Startup

The program zeroes the Candidate Ref# (STUDN), blanks the name, defaults Candidate Type
to '1' (Student), and resolves the default type description from business table STTYPE
(chain TBLFLD on 'STTYPE' + type). MENUCTL supplies the header. DATE10 provides the
screen date (SCDATE) and DAT507 computes a YYYYMMDD copy (CURYMD) that no active code
uses. The lookup screen (SCRN1) is displayed.

### 3.3 Candidate Identification

Three ways to position the candidate:

1. **Direct entry:** type the Candidate Ref# and Type, press Enter. Validation runs
   (section 3.4); on success the name is resolved (SST508 from the master's three name
   parts) and shown.
2. **Roll keys:** Roll-up moves the Candidate Ref# to the next record of the current
   master (SSTMST for type '1', otherwise SXMCAN); Roll-down moves to the previous
   record, wrapping to the highest key value when before the first record. The name is
   re-resolved and the screen redisplayed.
3. **Searches:** Cmd02 sets type '1', clears the ref number, and calls SST501; a picked
   student number chains SSTMST, resolves the name, and goes straight to the handoff
   (section 3.6). Cmd03 sets type '0' and calls SXM524 (payee search, not staged), which
   returns the candidate number and three name parts; SST508 assembles the name and the
   handoff follows. Cancelling either search (zero number) redisplays the screen.

### 3.4 Enter-Time Validation

Order of checks (each failure blanks the relevant display fields, sets the error
message and indicator, and redisplays):

1. Candidate Ref# zero/blank -> ERR,1 "Applicant Ref# cannot be blank !" (indicator 21).
2. Candidate Type blank -> ERR,2 "Applicant Type must not be blank !" (indicator 22).
3. Type '?': TBLF03 prompt on STTYPE; the picked value is validated with TBLF04; an
   invalid value -> ERR,2 (indicator 22). The type description is loaded from STTYPE.
4. Type non-blank: TBLFLD chain resolves the description (miss -> blank description).
5. Candidate record existence: chain SSTMST (type '1') or SXMCAN (other types) on the
   ref number; miss -> ERR,3 "Applicant record not exist, please check !" (indicator
   21). Hit -> resolve the name.

### 3.5 Name Resolution

RTRNAM: SST508 assembles SNAME from SSFNAM/SSLNAM/SSONAM (student path). RTRPAY: SST508
assembles SNAME from SXCFNA/SXCLNA/SXCONA (non-student path).

### 3.6 Handoff (Cmd07 Accept or Search Pick)

With Cmd07 pressed (or after a search pick), the program reaches the handoff point: the
command-key work field is blanked, and SXM624 is called with the Candidate Ref# and
Type. Three additional parameters (add-flag, application type, command key) and an
entire follow-up block calling SXM582 are commented out in the source. After SXM624
returns, the (now unreachable) CMDKEY 'KA'/'KG' checks fall through to redisplay: if the
ref number is zero the name is blanked, the add-flag is blanked, and the screen
redisplays. SXM624's screens and behaviour: Unable to determine from source code.

---

## 4. Logical Application Structure

```
SXM625CL
  -> RTVUSRPRF -> SGM580 (auth gate, MINLVL=1, PRGNM='SXM625')
  -> SXM625        (internal user number)
       startup     : defaults (type '1'), STTYPE description, MENUCTL, DATE10/DAT507
       SCRN1 loop  : Cmd01 end ; Cmd02 student search (SST501) ; Cmd03 payee search
                     (SXM524) ; Cmd07 accept ; roll keys browse SSTMST/SXMCAN
       validation  : ref#, type, type table, record existence ; SST508 name assembly
       handoff     : blank CMDKEY -> CALL SXM624 (Candidate Ref#, Type)
       (commented out: extra SXM624 PARMs, SXM582 call block, CKEY logic)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM625CL checks the School User registration (SGM580, MINLVL=1); on failure the
   program ends.
2. The lookup screen opens with Candidate Type defaulting to '1' (Student).
3. The user identifies the candidate by direct entry, Roll-key browsing, or a search
   (Cmd02 students / Cmd03 payees). Enter validates the reference number, the type, and
   the existence of the master record, then shows the candidate name.
4. Cmd07 (Accept) -- or a search pick -- calls SXM624 with the Candidate Ref# and Type;
   the screen then redisplays. SXM624's screens are Unable to determine from source code.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Application Enquiry] --> B{SGM580 School User check, minimum level 1, program SXM625}
    B -- not authorised --> C[Program ends, return to menu]
    B -- authorised --> D[SXM625 opens lookup screen, type defaults to 1 Student]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 Srch Student --> G[Student search SST501]
    G --> H{Student picked?}
    H -- no --> D
    H -- yes --> K[Fill ref number, resolve name, hand off to SXM624]
    E -- Cmd03 Srch Payee --> I[Payee search SXM524, not staged]
    I --> J{Payee picked?}
    J -- no --> D
    J -- yes --> K
    E -- Roll keys --> L[Browse Student or Non-Student master record by record] --> D
    E -- Enter --> M{Ref#, type, record exist?}
    M -- ref blank --> N[Error: Applicant Ref# cannot be blank] --> D
    M -- type blank --> O[Error: Applicant Type must not be blank] --> D
    M -- record missing --> P[Error: Applicant record not exist, please check] --> D
    M -- valid --> Q[Show candidate name, redisplay] --> D
    E -- Cmd07 Accept --> R{Candidate validated?}
    R -- no --> D
    R -- yes --> K[Call SXM624 with ref number and type, behaviour not determinable]
    K --> D
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Controller auth | SGM580 returns CANCOD <> 'OK' | Program ends |
| Startup default | Always | Type = '1', ref number 0, name blank |
| Cmd02 | F02 pressed | Type '1', ref 0, SST501 opens; zero returned -> redisplay |
| Cmd03 | F03 pressed | Type '0', SXM524 opens; zero returned -> redisplay |
| Roll key 88/89 | Type '1' | Browse SSTMST forward/backward (*HIVAL wrap on backward) |
| Roll key 88/89 | Other type | Browse SXMCAN forward/backward (*HIVAL wrap on backward) |
| Validation 1 | Ref# = 0 | ERR,1, indicator 21, redisplay |
| Validation 2 | Type blank | ERR,2, indicator 22, redisplay |
| Validation 3 | Type = '?' | TBLF03 prompt; TBLF04 check; invalid -> ERR,2 |
| Validation 4 | Chain miss (SSTMST/SXMCAN) | ERR,3, indicator 21, name blank, redisplay |
| Cmd07 | KG indicator on after validation | Handoff: blank CMDKEY, CALL SXM624 |
| Post-handoff | CMDKEY checks | Unreachable (CMDKEY blanked at handoff; SXM624 receives no CMDKEY parameter) |

---

## 7. State Transitions

None. The module is a read-only lookup; it does not change any business record state.
(The commented-out SXM582 block would have been a write path; it is inactive.)

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM625' and minimum level 1. If the check fails, the program ends.

Source: SXM625CL.CLP lines 20-23.

### BR-002: Candidate Type Selects the Master File

**Rule:** Candidate Type '1' means Student: the Candidate Ref# is a Student Number
resolved against the Student Master (SSTMST). Any other (non-blank) type means
Non-Student / Payee: resolved against the Non-Student master (SXMCAN). The type
description comes from business table STTYPE (TBLFLD); an unknown type code shows a
blank description.

Source: SXM625.RPG lines 40-49, 116, 236-257.

### BR-003: Candidate Type Supports the Prompt Key

**Rule:** '?' in the Candidate Type field opens the STTYPE value prompt (TBLF03); the
picked value becomes the type and is validated with TBLF04. An invalid value shows
"Applicant Type must not be blank !".

Source: SXM625.RPG lines 197-217.

### BR-004: Enter-Time Validation Sequence

**Rule:** (1) Candidate Ref# must not be zero/blank ("Applicant Ref# cannot be blank !",
indicator 21); (2) Candidate Type must not be blank ("Applicant Type must not be blank
!", indicator 22); (3) the candidate record must exist in the type's master file
("Applicant record not exist, please check !", indicator 21). On success the name is
resolved and shown.

Source: SXM625.RPG lines 168-173, 175-180, 229-234, 236-257.

### BR-005: Candidate Names Are Assembled by the Shared Name Utility

**Rule:** SST508 assembles the display name from three name parts -- SSFNAM/SSLNAM/SSONAM
for students, SXCFNA/SXCLNA/SXCONA for non-students.

Source: SXM625.RPG lines 313-333.

### BR-006: Roll Keys Browse the Master Files Record by Record

**Rule:** Roll-up moves the Candidate Ref# to the next record in the current master;
Roll-down moves to the previous record, wrapping to the highest key value when before
the first record. Each move re-resolves the name.

Source: SXM625.RPG lines 116-166.

### BR-007: Cmd02 Searches Students, Cmd03 Searches Payees

**Rule:** Cmd02 sets type '1' and calls SST501; a picked student fills the ref number
and goes straight to the handoff. Cmd03 sets type '0' and calls SXM524, which returns
the candidate number and three name parts; SST508 assembles the name and the handoff
follows. Cancelling (zero) redisplays the screen. SXM524 internals: Unable to determine
from source code (not staged).

Source: SXM625.RPG lines 77-112.

### BR-008: Accept (Cmd07) or a Search Pick Hands the Candidate to SXM624

**Rule:** Cmd07 after a validated candidate -- or either search pick -- blanks the
command-key work field and calls SXM624 with the Candidate Ref# and Type. SXM624's
behaviour: Unable to determine from source code (not staged).

Source: SXM625.RPG lines 259-269.

### BR-009: The Handoff Carries Only Two Values; Extra Parameters Are Disabled

**Rule:** The SXM624 call passes only Candidate Ref# and Type. Three additional
parameters (add-flag, application type, command key) and the entire SXM582 follow-up
call block are commented out. The post-handoff CMDKEY 'KA'/'KG' checks are unreachable
because CMDKEY is blanked at the handoff point and SXM624 receives no parameter through
which to set it.

Source: SXM625.RPG lines 264, 270-272, 274-306.

---

## 9. User Stories

### US-001 | Secure Access to the Candidate Lookup

**As a** Examination Administration user,
**I want to** have my School User registration verified before the lookup opens,
**so that** only authorised users can reach candidate data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM625CL, then the controller
  retrieves my user profile and calls SGM580 with program name 'SXM625' and minimum
  access level 1.
- Given my registration passes, then SXM625 is called with my internal user number and
  the lookup screen opens with Candidate Type defaulting to '1' (Student).
- Given my registration fails, then the program ends and I return to the menu.

### US-002 | Identify a Candidate by Reference Number and Type

**As a** Examination Administration user,
**I want to** enter a Candidate Ref# and Candidate Type and have the candidate's name
shown,
**so that** I can confirm I have the right person before opening the application.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen: fields are "Candidate Ref#" (note "Candidate Ref# = Student# or
  Payee#"), the resolved name, and "Candidate Type" with '?' hint and description.
- Given Type '1' and a Student Number on Enter: the Student Master is chained and the
  name shown on success.
- Given another non-blank Type and a Candidate Number on Enter: the Non-Student master
  is chained and the name shown on success.
- Given ref# blank/zero: "Applicant Ref# cannot be blank !".
- Given type blank: "Applicant Type must not be blank !".
- Given no master record: "Applicant record not exist, please check !".
- Given type '?': the STTYPE prompt opens; an invalid picked value shows the type
  error message.

### US-003 | Browse Candidates with the Roll Keys

**As a** Examination Administration user,
**I want to** step through candidate records one by one with the Roll keys,
**so that** I can inspect consecutive candidates without re-typing numbers.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Type '1': Roll-up moves to the next Student Master record; Roll-down to the
  previous, wrapping to the highest number when before the first.
- Given another type: the Roll keys browse the Non-Student master the same way.
- Given each move: the name is re-resolved and displayed.

### US-004 | Search for a Student or a Payee

**As a** Examination Administration user,
**I want to** search for a candidate by name instead of knowing the number,
**so that** I can find the reference number from the search result.

**Priority:** P1 -- Should Have | **Confidence:** High (student); Unable to determine
from source code (payee search layout)

#### Acceptance Criteria

- Given Cmd02: type set to '1', ref cleared, SST501 opens; a picked student fills the
  ref number and hands off; cancel redisplays.
- Given Cmd03: type set to '0', SXM524 opens; a picked payee fills the ref number and
  name and hands off; cancel redisplays.
- Given the payee search layout: Unable to determine from source code (SXM524 not
  staged).

### US-005 | Accept the Candidate and Open the Application Enquiry

**As a** Examination Administration user,
**I want to** accept the identified candidate so the application enquiry opens for
that candidate,
**so that** I can review the candidate's examination application.

**Priority:** P0 -- Must Have | **Confidence:** Low (SXM624 not staged)

#### Acceptance Criteria

- Given a validated candidate and Cmd07 (Accept): SXM624 is called with the Candidate
  Ref# and Type.
- Given a search pick: the same handoff occurs immediately.
- Given SXM624's screens, files, and behaviour: Unable to determine from source code.
- Given the intended "add" follow-up logic (SXM582 with extra parameters): commented
  out and inactive.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Candidate Application Enquiry (SXM625CL / SXM625)
> **Physical Files:** SSTMST, SXMCAN, TBLFLD, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Student Master | SSTMST | _SUBPROGRAMS | Student Number | Candidate records for Type '1'; chain + roll browse; read-only |
| Non-Student / Candidate Master | SXMCAN | _SUBPROGRAMS | Candidate Number | Candidate records for other types; chain + roll browse; read-only |
| Business Table Field | TBLFLD | _SUBPROGRAMS | Table Name + Value | Table 'STTYPE': type codes, descriptions, active flags |
| System Control | MENUCTL | CTLSRC (_SUBPROGRAMS) | Key 1 | Screen header text |
| Examination Application Data | Unknown (via SXM624) | Not staged | Unknown | Application records queried after the handoff |

### 9A.2 Entity Definitions

#### 9A.2.1 Student Master (SSTMST)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SSTMST.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | SSNUMB | Numeric | PK | Candidate Ref# for Type '1'; roll-browse key |
| Name Part 1 (Surname) | SSFNAM | Character (inferred) | -- | SST508 input |
| Name Part 2 | SSLNAM | Character (inferred) | -- | SST508 input |
| Name Part 3 | SSONAM | Character (inferred) | -- | SST508 input |

#### 9A.2.2 Non-Student / Candidate Master (SXMCAN)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SXMCAN.pf`. 2011 change: address fields 30 -> 40
characters (recompile noted in the program header).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Candidate Number | SXNUMB | Numeric | PK | Candidate Ref# for non-student types; roll-browse key |
| Name Part 1 | SXCFNA | Character (inferred) | -- | SST508 input |
| Name Part 2 | SXCLNA | Character (inferred) | -- | SST508 input |
| Name Part 3 | SXCONA | Character (inferred) | -- | SST508 input |

#### 9A.2.3 Business Table Field (TBLFLD) -- Table STTYPE

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | Key 1 | 'STTYPE' |
| Table Value | TBLVAL | Character 6 | Key 2 | Candidate type code |
| Table Description | TBLDSC | Character 35 | -- | Type description on screen |
| Active Flag | TBLYN | Character 1 | -- | 'Y' = valid (TBLF04) |

#### 9A.2.4 System Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1 header |
| Screen Title | CTLSCR | Character 78 | SCRN1 footer |

#### 9A.2.5 Examination Application Data (via SXM624) -- NOT STAGED

> **Gap:** SXM624 is not staged. Its files, keys, and screens: Unable to determine from
> source code.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only; no database-level constraints are
provable from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Candidate lookup | Student Master | SCRN1 -> SSTMST | Many-to-one lookup | Confirmed | Type '1': chain + roll browse |
| R-002 | Candidate lookup | Non-Student / Candidate Master | SCRN1 -> SXMCAN | Many-to-one lookup | Confirmed | Other types: chain + roll browse |
| R-003 | Candidate Type | Business Table Field | SCRN1 -> TBLFLD | Many-to-one lookup | Confirmed | STTYPE descriptions and prompt |
| R-004 | Candidate | Examination Application Data | (via SXM624) | Many-to-one (inferred) | Not determinable | SXM624 receives Ref# + Type |
| R-005 | Candidate lookup | System Control | SCRN1 -> MENUCTL | n/a (screen header) | Confirmed | Header text |

### 9A.4 Key Design Notes

- Type-selective resolution: one Ref# field serves two masters.
- Validation only on the Enter path; the student search path does not branch on a chain
  miss.
- Roll browsing with *HIVAL wrap-around.
- SST508 name assembly shared by both masters.
- Minimal handoff (Ref# + Type only); extra parameters and SXM582 call commented out.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STUDENT_MASTER {
        numeric StudentNumber PK
        string NamePart1
        string NamePart2
        string NamePart3
    }
    NON_STUDENT_CANDIDATE_MASTER {
        numeric CandidateNumber PK
        string NamePart1
        string NamePart2
        string NamePart3
    }
    CANDIDATE_TYPE_TABLE {
        string TableValue
        string TypeDescription
        string ActiveFlag
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_APPLICATION_DATA {
        string UnknownLayout "via SXM624, not staged"
    }
    STUDENT_MASTER ||--o{ EXAM_APPLICATION_DATA : "applications of student candidates"
    NON_STUDENT_CANDIDATE_MASTER ||--o{ EXAM_APPLICATION_DATA : "applications of non-student candidates"
    CANDIDATE_TYPE_TABLE ||--o{ STUDENT_MASTER : "type 1 describes"
    CANDIDATE_TYPE_TABLE ||--o{ NON_STUDENT_CANDIDATE_MASTER : "other types describe"
    SYSTEM_CONTROL ||--o{ STUDENT_MASTER : "screen header for"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM625' | Program ends, no screen shown |
| V-002 | SCRN1 | Candidate Ref# (Enter) | Must not be zero/blank | "Applicant Ref# cannot be blank !" (indicator 21) |
| V-003 | SCRN1 | Candidate Type (Enter) | Must not be blank | "Applicant Type must not be blank !" (indicator 22) |
| V-004 | SCRN1 | Candidate Type (Enter) | '?' prompts STTYPE via TBLF03; picked value validated via TBLF04 | Invalid value: "Applicant Type must not be blank !" (indicator 22) |
| V-005 | SCRN1 | Candidate record (Enter) | Chain SSTMST (type '1') or SXMCAN (other) on the ref number | "Applicant record not exist, please check !" (indicator 21) |

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Candidate identity | Screen state | Candidate Ref# + Candidate Type + resolved name |
| Candidate Type | Business code | STTYPE table; '1' = Student, other = Non-Student/Payee |
| Handoff payload | Return values | Candidate Ref# + Type passed to SXM624 |

---

## 12. Database Analysis

### 12.1 SSTMST / SXMCAN -- Candidate Masters (central)

Read-only. Both are keyed by their number fields (SSNUMB / SXNUMB) and support chain
lookups and full sequential browsing via the Roll keys (SETLL/READ forward, SETGT/READPS
backward with *HIVAL wrap). Three name parts per master feed SST508. Staged definitions
in _SUBPROGRAMS.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STUDENT_MASTER {
        numeric StudentNumber PK
        string NamePart1
        string NamePart2
        string NamePart3
    }
    NON_STUDENT_CANDIDATE_MASTER {
        numeric CandidateNumber PK
        string NamePart1
        string NamePart2
        string NamePart3
    }
    CANDIDATE_TYPE_TABLE {
        string TableValue
        string TypeDescription
        string ActiveFlag
    }
    EXAM_APPLICATION_DATA {
        string UnknownLayout "via SXM624, not staged"
    }
    STUDENT_MASTER ||--o{ EXAM_APPLICATION_DATA : "applications of student candidates"
    NON_STUDENT_CANDIDATE_MASTER ||--o{ EXAM_APPLICATION_DATA : "applications of non-student candidates"
    CANDIDATE_TYPE_TABLE ||--o{ STUDENT_MASTER : "type 1 describes"
    CANDIDATE_TYPE_TABLE ||--o{ NON_STUDENT_CANDIDATE_MASTER : "other types describe"
```

### 12.2 TBLFLD / MENUCTL

Read-only reference files (see Entity Definitions in section 9A). Both staged in
_SUBPROGRAMS.

---

## 13. Data Flow

1. Controller passes the internal user number (INNUMB) to SXM625; no active code reads
   it (used only by the commented-out SXM582 call).
2. Program reads MENUCTL (header), resolves the default type description (TBLFLD/STTYPE),
   and gets the screen date (DATE10; DAT507 output CURYMD unused).
3. Enter validation chains SSTMST or SXMCAN; SST508 assembles the name.
4. Cmd07 / search pick: SXM624 is called with the Candidate Ref# and Type.
5. No database writes occur anywhere in the active code.

---

## 14. User Interface Analysis

### SCRN1 -- Candidate Lookup (only format)

Title: 'SXM625' + "Exam Candidate Application Enquiry". Header: system name (MENUCTL).
Date/time display. Fields: "Candidate Ref#.." (input, suppress-zero edit) with note
"(Candidate Ref# = Student# or Payee#)", candidate name (output), "Candidate Type.."
(input, 1 char, with '?' hint) and type description (output, 35 chars). Error line at
row 19 (60 chars, red). Command hints: "Cmd 01 = Return", "Cmd 02 = Srch Student",
"Cmd 03 = Srch Payee", "Cmd 07 = Accept". Roll-up/Roll-down keys defined (88/89).
Message location: row 24.

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (called by SXM625CL) | Available (SCSRC) |
| SST501 | Student search popup (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SXM524 | Payee search popup (Cmd03) | Not found (not staged) |
| SST508 | Assemble display name from three name parts | Available (staged in _SUBPROGRAMS) |
| SXM624 | Application enquiry handoff (Cmd07 / search pick) | Not found (not staged) |
| TBLF03 | STTYPE value prompt ('?') | Available (MMSRC) |
| TBLF04 | STTYPE value validation | Available (MMSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (output unused) | Available (CTLSRC) |
| SXM582 | (Commented-out follow-up call; inactive) | Not found (not staged; reference is commented out) |

### 16.2 Display Files

SXM625FM (SCRN1) -- staged.

---

## 17. Error Handling

Three application messages: ERR,1 (ref# blank), ERR,2 (type blank or invalid prompted
type), ERR,3 (record not exist). ERR,4-ERR,15 are declared but never assigned. No
MONMSG; IBM i system messages surface directly.

---

## 18. Security

School User (SGM580) check with MINLVL=1 and PRGNM='SXM625' in the controller; failure
ends the program. The module is read-only. Contrast with sibling controllers SXM589CL
and SXM546CL, which perform no check.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM625CL]
    CLP --> AUTH[SGM580 - School User check]
    CLP --> RPG[SXM625]
    RPG --> SST501[SST501 - student search]
    RPG --> SXM524[SXM524 - payee search, not staged]
    RPG --> SST508[SST508 - name assembly]
    RPG --> SXM624[SXM624 - application enquiry, not staged]
    RPG --> TBLUTIL[TBLF03 / TBLF04 - type table]
    RPG --> DATEUTIL[DATE10 / DAT507 - dates]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SXM625CL | Controller with auth gate |
| 1 | SXM625 | Main program |
| 2 | SGM580, SST501, SXM524, SST508, SXM624, TBLF03, TBLF04, DATE10, DAT507 | Utilities, searches, handoff |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SXM625CL] --> RPG[SXM625]
    CLP --> AUTH[SGM580]
    RPG --> DSPF[SXM625FM display]
    RPG --> SSTM[(SSTMST)]
    RPG --> SXMCAN[(SXMCAN)]
    RPG --> TBLFLD[(TBLFLD STTYPE)]
    RPG --> CTL[(MENUCTL)]
    RPG --> SEARCHES[SST501 / SXM524 / SXM624]
    RPG --> UTIL[SST508 / TBLF03 / TBLF04 / DATE10 / DAT507]
```

---

## 21. Logical Architecture

Presentation: SXM625FM SCRN1 (single lookup screen). Control: SXM625 (lookup,
validation, roll browsing, handoff) behind an SXM625CL authentication gate. Data:
read-only access to the candidate masters, type table, and control file. Handoff:
SXM624 (unknown). Utilities: shared name, table, and date programs. No persistence
layer beyond the IBM i files.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: one EXFMT loop with indicator-driven handlers (KA end, KB/KC searches, KG
accept, 88/89 roll browse), a linear validation sequence, and two name-assembly
subroutines. No writes.

### 23.2 Notable Patterns

- Controller-level SGM580 auth gate pattern (compare SXM546CL/SXM589CL which lack it).
- Type-selective single-field lookup against two masters.
- Roll-key record browsing with *HIVAL wrap-around.
- Commented-out integration block (SXM582) leaving the add-flag mechanism dead.

### 23.3 Missing Documentation

- SXM624 (handoff / application enquiry) and SXM524 (payee search) are not staged.
- The CMDKEY and ADDFLG work fields are referenced by the program but their definitions
  are not visible in the staged source; CMDKEY is blanked at the handoff point, which
  makes the post-handoff CMDKEY 'KA'/'KG' checks unreachable. Behaviour is documented
  as traced; field provenance: Unable to determine from source code.

### 23.4 Commented-out / removed code

- Lines 270-272: the ADDFLG / APTYPE / CMDKEY parameters on the SXM624 call.
- Lines 278-299: the SXM582 call block (PARMs INNUMB, APP#, STUDN, TYPE, APTYPE,
  ADDFLG, CKEY) and the CKEY 'KA'/'KG' re-dispatch logic.
- The controller declares &FLAG, &INCNTR, &NAME, and &CMD but never uses them.
- The program computes CURYMD (via DATE10 + DAT507) but no active code reads it.
- Header history: 14 Feb 2011 recompile for the SXMCAN address-field standardisation;
  08/12/15 screen header rename.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SSTMST | Physical | Read (chain + roll browse) | Available (staged in _SUBPROGRAMS) |
| SXMCAN | Physical | Read (chain + roll browse) | Available (staged in _SUBPROGRAMS) |
| TBLFLD | Physical | Read (chain STTYPE) | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Physical | Read | Available (CTLSRC; staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (SCSRC) |
| SST501 | Available (staged in _SUBPROGRAMS) |
| SST508 | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Available (MMSRC) |
| TBLF04 | Available (MMSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SXM524 | Not found |
| SXM624 | Not found |
| SXM582 | Not found (referenced only in commented-out code) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM625FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 CLP + 1 RPG + 1 DSPF staged. 10 callee programs referenced (7 Available, 3 Not found,
of which 1 is only in commented-out code). 4 database files (all Available).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM625CL.CLP | 31 | 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\ |
| SXM625.RPG | 340 | 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\ |
| SXM625FM.DSPF | 67 | 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SXM625CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth check (MINLVL=1, PRGNM='SXM625') | BIBASSRC/SCSRC (Available) |
| SXM625 | Main programme (PARM &INNBR) | 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\ |

### SXM625.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen date with century | BIBASSRC/CTLSRC (Available) |
| DAT507 | Date conversion (output CURYMD unused) | BIBASSRC/CTLSRC (Available) |
| SST501 | Student search (Cmd02) | 01_SOURCE_FILE\_SUBPROGRAMS\SST501.rpg |
| SXM524 | Payee search (Cmd03) | Not staged |
| SST508 | Name assembly from three name parts | 01_SOURCE_FILE\_SUBPROGRAMS\SST508.rpg |
| TBLF03 | STTYPE value prompt | Available (MMSRC) |
| TBLF04 | STTYPE validation and description | Available (MMSRC) |
| SXM624 | Application enquiry handoff | Not staged |
| SXM582 | (Commented out; inactive) | Not staged |

---

*End of SXM625 Functional Specification -- Business View v2.0*
*Built from staged sources: SXM625CL.CLP, SXM625.RPG, SXM625FM.DSPF. All SXM624/SXM524-dependent behaviour is marked "Unable to determine from source code."*

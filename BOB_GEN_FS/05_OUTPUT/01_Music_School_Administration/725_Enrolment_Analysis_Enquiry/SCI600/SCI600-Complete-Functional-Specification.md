# Enrolment Analysis Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Module: S725 | Menu Name: Enrolment Analysis Enquiry | Program: SCI600 (controller SCI600CL -- staged as stub only)
Version 2.0 | December 2026

---

## Diagram Files

Markdown-only build (batch 13): no image files are generated; the mermaid source for every
figure is embedded in this document.

| Figure | Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| Figure 1 -- Process Flow | fig1_process_flow | embedded as mermaid source | Section 5.2 |
| Figure 2 -- Component Dependency Diagram | fig2_component_graph | embedded as mermaid source | Section 20 |
| Figure 3 -- Program Call Hierarchy | fig3_call_hierarchy | embedded as mermaid source | Section 19 |
| Figure 4 -- Entity Relationship Diagram | fig4_erd | embedded as mermaid source | Section 9A and Section 12.2 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full Business Rules Wiki embedded)
9. User Stories (full User Stories document embedded)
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

## 1. Executive Summary

The module **Enrolment Analysis Enquiry** (menu S725) is the access-validation gate in
front of the enrolment analysis enquiry of the Music School Administration System. The
staged main program SCI600 -- titled "Enrollment Inquiry Access Validation" in its own
header, written 12/12/2001 by LIM SWEE ANN -- receives the signed-on user's AS/400 profile
name from its caller, looks the profile up in the menu profile file (MENUPRF), takes the
school user number recorded there, and decides whether the user may proceed:

- not a registered school user (no profile record, or a zero user number): rejection screen
  "Sorry, You are not a registered school user.";
- single-profile user not registered for the enquiry (no record in the enrolment analysis
  control file SCICTL): rejection screen "Sorry, You are not a registered user.";
- multi-profile users (a second menu profile record found): flagged, registration check
  skipped;
- everyone else: validation passes silently and the school user number, multi-profile flag
  and cancel code are returned to the caller.

The entry controller SCI600CL ("Enrollment Inquiry User Identification and Starting
Level", 166 lines in BIBASSRC/SCSRC) is staged as a placeholder stub only: CLP entry
behaviour: Unable to determine from source code. The display file SCI600FM is also a stub:
screen layout: Unable to determine from source code. This document therefore specifies the
validation gate completely and marks the controller and screen details as gaps.

### 1.1 Source Files Analyzed

| File | Staged Path | State |
|---|---|---|
| SCI600.rpg | 01_SOURCE_FILE\SCI600_Enrolment_Analysis_Enquiry\ | REAL SOURCE -- 62 lines, 2,922 bytes; 7 column-7 comment lines (lines 1, 2, 9, 14, 16, 28, 58), 0 commented-out lines |
| SCI600CL.clp | same folder | STUB ONLY (5 lines, 289 bytes; claims 166 lines in BIBASSRC/SCSRC) |
| SCI600FM.dspf | same folder | STUB ONLY (5 lines, 243 bytes; claims 32 lines in BIBASSRC/SCSRC) |
| MENUPRF.pf | 01_SOURCE_FILE\_SUBPROGRAMS\ | Staged shared-file extract -- used for the menu profile field dictionary |
| MENUCTL.pf | 01_SOURCE_FILE\_SUBPROGRAMS\ | Staged shared-file extract -- used for the menu control field dictionary |
| DATE10.rpg | 01_SOURCE_FILE\_SUBPROGRAMS\ | Staged utility extract -- system date with century |
| SCI504.RPG | 01_SOURCE_FILE\SCI504_Course_Analysis_Selection_Control\ | Sibling module -- pattern reference only (indicator semantics, TTL table, DATE10 call); not part of S725 |

### 1.2 Scope

In scope: the complete behaviour of SCI600 as staged (validation logic, rejection screen
path, returned result), the shared-file definitions that are staged, and the dependencies
they imply. Out of scope (stubs / not staged): the controller SCI600CL's user identification
and start level, the display file layout, the SCICTL file structure, and whatever enquiry
program runs after validation passes. No batch jobs exist in the staged source.

## 2. Program Overview

### 2.1 SCI600CL (CLP, controller, STUB)

Not staged. The stub records the description "Enrollment Inquiry User Identification and
Starting Level" and claims 166 lines in BIBASSRC/SCSRC. How the controller identifies the
user, how it supplies the AS/400 profile parameter to SCI600, how it consumes the returned
school user number / multi-profile flag / cancel code, whether it performs any further
authorisation, and whether it starts the actual enrolment enquiry: Unable to determine from
source code.

### 2.2 SCI600 (RPG, main program, 62-line staged listing)

Fixed-format OPM RPG, program header notes "Enrollment Inquiry Access Validation"
(LIM SWEE ANN, 12/12/2001). Four parameters: the AS/400 profile name (10 characters,
input), a school user number field (50 characters, output), a multi-profile flag (1
character, output) and a cancel code (1 character, output). Processing: blank the three
outputs, retrieve the system date with century (DATE10), chain MENUPRF on the profile key,
test the found record's user number for zero, read ahead for a second profile record
(multi-profile flag; registration check skipped when found), otherwise chain SCICTL on the
school user number, then either show the rejection screen in an Exit-key loop (cancel code
'1') or end silently returning the result. A built-in 3-entry text table supplies the
screen title and the two rejection messages.

### 2.3 SCI600FM (DSPF, display file, STUB)

Not staged. The RPG file specification names the display file SCI600FMCF and uses record
format SCRN1 (the same family naming pattern as sibling SCI504: SCI504FMCF in the file
specification vs SCI504FM.DSPF staged). The rejection screen's layout, labels, field
positions and colours: Unable to determine from source code. Fields the program logic
touches: a screen title text, an error message text and a date field (all presumed
display-file record fields; not declared in the staged listing): Unable to determine from
source code.

## 3. Functional Specification

### 3.1 Controller (SCI600CL)

Stub -- see section 2.1. The controller is assumed to start SCI600 with the signed-on
user's AS/400 profile as the input parameter and to receive the three output fields; the
assumption is consistent with SCI600's parameter list but cannot be confirmed from the
staged sources.

### 3.2 Initialization (SCI600)

Blank the school user number, the multi-profile flag and the cancel code. Call DATE10 and
pass a date field: the current system date with century is returned in screen format. The
trailing text on the parameter line ("With Century") is an inline annotation -- the
identical call in sibling SCI504 carries the comment "Get the screen system date with the
century inclusive", and the staged DATE10 source reads "Program to return system date with
the century included". The date field is not referenced again in the program; its use on
the rejection screen: Unable to determine from source code (display file is a stub).

### 3.3 Menu Profile Lookup

Chain MENUPRF on the caller's AS/400 profile name (the file key, 'USER PROFILE'). If no
record is found, the not-registered-school-user condition is raised. If a record is found,
the school user number is taken from the record's USER NUMBER field (5-digit numeric). If
that user number is zero, the not-registered-school-user condition is raised.

### 3.4 Multi-Profile Read-Ahead

After a successful lookup the program reads ahead in MENUPRF for a second record with the
same profile key. If one exists, the multi-profile flag is set to 'Y' and the SCICTL
registration check is skipped entirely. Observation: the staged MENUPRF definition declares
the profile key UNIQUE, so a second record with the same key contradicts that uniqueness
declaration; whether such a record can occur at runtime: Unable to determine from source
code.

### 3.5 Registration Check

Only when no second record exists: chain SCICTL on the school user number. A miss raises
the not-registered-user condition. The SCICTL definition is not staged; the sibling SCI504
reads a same-named file sequentially as a selection-code usage file, so the key structure
this chain relies on: Unable to determine from source code.

### 3.6 Rejection Screen Path

When either rejection condition is set: read menu control record key 1 (open / chain /
close; the result is never tested and no field is moved from the record afterwards -- the
purpose of this access: Unable to determine from source code); set the screen title to the
built-in text "Enrollment Inquiry Access Validation"; set the error message to "Sorry, You
are not a registered school user." (not-registered-school-user condition) or "Sorry, You
are not a registered user." (not-registered-user condition); display the rejection screen
(record format SCRN1) and redisplay it until the Exit key (KA). The cancel code is then
set to '1'. The two conditions are mutually exclusive in the branch structure.

### 3.7 Success Path

When neither rejection condition is set -- registered school user found in SCICTL, or the
multi-profile flag raised -- the program shows no screen: it ends and returns to the caller
with the school user number, the multi-profile flag and a blank cancel code. What the
caller does next: Unable to determine from source code (controller is a stub).

## 4. Logical Application Structure

```
Menu option Enrolment Analysis Enquiry (module S725)
  |
  +-- SCI600CL  (CLP controller)  -- STUB: entry behaviour unknown
        |
        +-- SCI600  (RPG, Enrollment Inquiry Access Validation)
              |
              +-- DATE10  (utility) ............. system date with century
              +-- MENUPRF (physical file) ....... menu profile lookup, user number, read-ahead
              +-- MENUCTL (physical file) ....... record key 1 on the rejection path
              +-- SCICTL  (physical file) ....... enrolment-analysis registration check
              +-- SCI600FMCF (display file) ..... rejection screen, record format SCRN1
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the menu option "Enrolment Analysis Enquiry"; the menu calls the
   controller SCI600CL (stub -- its identification steps cannot be documented).
2. The validation program is started with the user's AS/400 profile and blank output fields
   (school user number, multi-profile flag, cancel code).
3. The program blanks the three output fields and retrieves the current system date with
   century (DATE10).
4. The program looks up the caller's profile in the menu profile file: no record, or a zero
   user number, raises the not-registered-school-user condition.
5. A found profile supplies the school user number; a read-ahead for a second profile record
   raises the multi-profile flag and skips the registration check.
6. With no second record, the school user number is chained in the enrolment analysis
   control file: a miss raises the not-registered-user condition.
7. Either rejection condition reads menu control record key 1, sets the title "Enrollment
   Inquiry Access Validation" and the matching rejection message, and displays the rejection
   screen; the screen redisplays until the Exit key, then the cancel code is set to '1'.
8. With no rejection condition, the program ends silently and returns the school user
   number, the multi-profile flag and a blank cancel code to its caller.
9. What the caller does with the result: Unable to determine from source code (controller is
   a stub).

### 5.2 Process Flow Diagram (Figure 1)

```mermaid
flowchart TD
    A[Menu option Enrolment Analysis Enquiry selected] --> B[Controller SCI600CL starts validation -- stub, entry behaviour unknown]
    B --> C[Blank school user number, multi-profile flag and cancel code]
    C --> D[Call DATE10 for system date with century]
    D --> E{Menu profile record found for the user profile}
    E -->|no| F[Not-registered-school-user condition active]
    E -->|yes| G[School user number takes the profile USER NUMBER]
    G --> H{School user number equals zero}
    H -->|yes| F
    H -->|no| I{Second profile record exists for the same profile}
    I -->|yes| J[Multi-profile flag set to Y -- registration check skipped]
    I -->|no| K{School user number found in enrolment analysis control SCICTL}
    K -->|no| L[Not-registered-user condition active]
    K -->|yes| M[Validation passed]
    F --> N[Read menu control record key 1 on the rejection path]
    L --> N
    N --> O[Set title and the rejection message matching the failed check]
    O --> Q[Display rejection screen until Exit key]
    Q --> R[Cancel code set to 1]
    R --> T[End and return result to caller]
    M --> S[End silently -- no screen shown]
    J --> S
    S --> T
```

## 6. Decision Logic

| ID | Decision | Test performed | Outcome if yes | Outcome if no |
|---|---|---|---|---|
| D1 | Menu profile record exists | Chain MENUPRF on the caller's AS/400 profile | Take the school user number from the record | Not-registered-school-user condition |
| D2 | School user number is zero | Compare the record's USER NUMBER with zero | Not-registered-school-user condition | Continue to the read-ahead |
| D3 | Second profile record exists | Read ahead in MENUPRF with the same profile key | Multi-profile flag 'Y'; registration check skipped | Chain SCICTL on the school user number |
| D4 | Enrolment-analysis registration exists | Chain SCICTL on the school user number | Validation passed | Not-registered-user condition |
| D5 | A rejection condition is set | Test the two rejection conditions (mutually exclusive) | Rejection screen path | Silent success, return to caller |
| D6 | Exit key pressed | Key entry on the rejection screen (loop) | Cancel code '1'; end | Redisplay the rejection screen |

## 7. State Transitions

| Current state | Trigger | Next state |
|---|---|---|
| Start | Program entered with the AS/400 profile parameter | Outputs blanked; system date retrieved |
| Menu profile lookup | Chain result | Lookup success (continue) or not-registered-school-user condition |
| User-number check | Zero test | Continue to read-ahead or not-registered-school-user condition |
| Read-ahead | Second-record test | Multi-profile flag raised (skip to success) or registration check |
| Registration check | Chain result | Validation passed (success) or not-registered-user condition |
| Rejection condition active | Rejection path | Menu control key 1 read; title/message set; rejection screen displayed |
| Rejection screen | Exit key | Cancel code '1'; end and return |
| Success | End | Return to caller silently with school user number, multi-profile flag, blank cancel code |

## 8. Business Rules

# Enrolment Analysis Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Module: S725 | Menu Name: Enrolment Analysis Enquiry | Program: SCI600 (controller SCI600CL -- staged as stub only)
Version 2.0 | December 2026 | Standard: Business View v2
---
## About This Document

This Business Rules Wiki (Business View) documents the module **Enrolment Analysis Enquiry**
(module S725, called program SCI600CL / main program SCI600) of the Yamaha Music (Asia)
Music School Administration System running on the AS/400 (IBM i). It is written in plain
business language for business owners and functional analysts.

The module is an access-validation gate for the enrolment analysis enquiry. The staged main
program (SCI600, 62 lines, written 12/12/2001 by LIM SWEE ANN, header note "Enrollment
Inquiry Access Validation") receives the user's AS/400 profile from its caller, looks the
profile up in the menu profile file (MENUPRF), takes the school user number recorded there,
and decides whether the user may access the enrolment inquiry. When the user is not a
registered school user, or is not registered for the enrolment analysis enquiry, the program
shows a rejection screen and ends with a cancel code; when validation passes, the program
returns the school user number and a multi-profile flag to its caller without showing any
screen.

The entry controller SCI600CL is staged as a placeholder stub only ("Enrollment Inquiry User
Identification and Starting Level", 166 lines in BIBASSRC/SCSRC): CLP entry behaviour:
Unable to determine from source code. The screen file SCI600FM is also a stub: screen
layout: Unable to determine from source code.

Document standard: Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md).
Source of truth: staged source folder 01_SOURCE_FILE/SCI600_Enrolment_Analysis_Enquiry
(SCI600.rpg 62 lines real source -- 7 column-7 comment lines, 0 commented-out lines;
SCI600CL.clp STUB ONLY; SCI600FM.dspf STUB ONLY) plus the staged shared-file extracts
MENUPRF.pf, MENUCTL.pf and DATE10.rpg in 01_SOURCE_FILE/_SUBPROGRAMS.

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

Purpose: validate, before any enrolment analysis enquiry is shown, that the signed-on user
is a registered school user and is registered for the enrolment analysis enquiry; return the
user's school user number to the calling program, or block the user with a clear rejection
message.

| Program / File | Type | Purpose |
|---|---|---|
| SCI600CL | CLP (controller) | Menu entry point. "Enrollment Inquiry User Identification and Starting Level". NOT STAGED (placeholder stub) -- CLP entry behaviour: Unable to determine from source code. |
| SCI600 | RPG (main program) | Enrolment Inquiry Access Validation: menu-profile lookup of the user's AS/400 profile, retrieval of the school user number, multi-profile read-ahead, enrolment-analysis registration check, rejection screen on failure |
| SCI600FMCF / SCI600FM | Display file (DDS) | The rejection screen (record format SCRN1). NOT STAGED (placeholder stub) -- screen layout: Unable to determine from source code. |
| MENUPRF | Physical file | Menu profile: per AS/400 user profile -- default menu, default job description, override output queue, user's override job queue, default G/L company, USER NUMBER (school user number). Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUCTL | Physical file | Menu control master; the rejection path reads record key 1 before showing the rejection screen. Available (CTLSRC; staged extract in _SUBPROGRAMS, key field not in extract) |
| SCICTL | Physical file | Enrolment analysis control file; chained on the school user number to test registration. Not found (file definition not staged) -- key and field structure: Unable to determine from source code. |
| DATE10 | RPG (utility) | Returns the current system date with century (Available, CTLSRC; staged extract in _SUBPROGRAMS) |

## 2. How to Access This Module

The user selects the menu option "Enrolment Analysis Enquiry" (module S725) from the calling
menu. The menu number is not recoverable from the staged sources (the local CSV mirror for
this batch carries no menu-number column; it records the called program as SCI600CL at line
725); the module identity used throughout these documents is the menu name "Enrolment
Analysis Enquiry".

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Enrolment Analysis Enquiry | SCI600CL |

Access: the menu entry calls SCI600CL, whose source is a stub. No SGM580 or GETUSR
authority call exists anywhere in the staged source. The only authorisation logic visible in
the staged source is the validation performed inside SCI600 itself (see section 9). Beyond
that, access is enforced by the calling menu and by IBM i object authority.

## 3. User Stories

See the companion document SCI600-User-Stories.md.

| Story | Title |
|---|---|
| US-001 | Be recognised as a registered school user |
| US-002 | Be blocked when my AS/400 user profile has no menu profile |
| US-003 | Be checked for enrolment-analysis registration |
| US-004 | Be blocked when I am not registered for the enrolment analysis enquiry |
| US-005 | Receive my school user number and multi-profile flag when validation passes |
| US-006 | Leave the rejection screen with the Exit key |
| US-007 | Be flagged when my AS/400 profile holds more than one menu profile record |

## 4. Business Rules

### BR-001: The module is an access-validation gate for the enrolment analysis enquiry
The staged program exists to validate enrolment-inquiry access: it gets the school user's
number from the menu profile file based on the user's AS/400 ID, and validates whether the
user is allowed to access the enrolment inquiry. It shows no enquiry data itself.
Source: SCI600.rpg lines 2-8 (program header notes), lines 29-57 (validation logic).

### BR-002: The caller passes the user's AS/400 profile; the program blanks its three output fields
The program is entered with four parameters: the user's AS/400 profile name (10 characters,
input), a school user number field (50 characters, output), a multi-profile flag (1
character, output) and a cancel code (1 character, output). The program blanks the three
output fields at start.
Source: SCI600.rpg lines 17-24; MENUPRF.pf line 3 (key field MENPRF, 'USER PROFILE').

### BR-003: The current system date is retrieved for the screen
The program calls the date utility DATE10 and passes a date field, receiving the current
system date with century in screen format. The trailing text on the parameter line ("With
Century") is an inline annotation -- the identical call in the sibling module SCI504 carries
the comment "Get the screen system date with the century inclusive", and the staged DATE10
source reads "Program to return system date with the century included". The date field is
not referenced again in the program; its use on the rejection screen: Unable to determine
from source code (display file not staged).
Source: SCI600.rpg lines 26-27; DATE10.rpg lines 5-6, 9-31 (staged extract); SCI504.RPG
lines 21-23 (sibling, pattern reference).

### BR-004: The user profile must exist in the menu profile file
The program looks up the caller's AS/400 profile in the menu profile file (MENUPRF) by the
profile name (the file key, 'USER PROFILE'). If no profile record exists, the user is
treated as not a registered school user and the rejection path runs (BR-008).
Source: SCI600.rpg line 29 (chain on the profile key; the result feeds the
not-registered-school-user condition), lines 43, 49.

### BR-005: The school user number comes from the found menu profile record -- a zero user number is rejected
When the profile record is found, the program takes the school user number recorded in the
record ('USER NUMBER', a 5-digit numeric field) into its output user-number field. If that
user number is zero, the user is treated as not a registered school user and the rejection
path runs.
Source: SCI600.rpg lines 31-33; MENUPRF.pf line 10 (MENUSR, 'USER NUMBER', 5 0).

### BR-006: A second menu profile record for the same AS/400 profile raises the multi-profile flag and skips the registration check
After the first lookup succeeds, the program reads ahead for a second menu profile record
with the same profile key. If one exists, it sets the multi-profile flag to 'Y' and skips
the enrolment-analysis registration check entirely. Note: the staged MENUPRF definition
declares the profile key UNIQUE, so a second record with the same key would contradict that
uniqueness declaration; whether such a record can occur at runtime: Unable to determine
from source code.
Source: SCI600.rpg lines 35-38; MENUPRF.pf lines 1, 11 (UNIQUE, key MENPRF).

### BR-007: Single-profile users must be registered in the enrolment analysis control file
Only when no second profile record exists does the program check registration: it chains the
enrolment analysis control file (SCICTL) on the school user number. A miss means the user is
not registered for the enrolment analysis enquiry and the rejection path runs. The SCICTL
file definition is not staged; the sibling module SCI504 reads the same file sequentially as
a selection-code usage file (usage slots), so the key structure this chain relies on:
Unable to determine from source code.
Source: SCI600.rpg lines 38-39; SCICTL not staged.

### BR-008: Rejection shows a fixed error screen and loops until the Exit key
When the user is treated as not registered (either condition), the program: reads menu
control record key 1 (open/chain/close; the result is not tested and no field is moved from
the record afterwards -- the purpose of this access: Unable to determine from source code);
sets the screen title to the built-in text "Enrollment Inquiry Access Validation"; sets the
error message to "Sorry, You are not a registered school user." (not-registered-school-user
condition) or "Sorry, You are not a registered user." (not-registered-user condition); then
displays the rejection screen and redisplays it until the user presses the Exit key. The
program then sets the cancel code to '1'.
Source: SCI600.rpg lines 43-54 (not-registered-school-user condition 99, not-registered-user
condition 98), lines 15, 59-62 (built-in title/message table).

### BR-009: Validation success returns silently to the caller
When validation passes (registered school user with a non-zero user number found in the
enrolment analysis control file, or the multi-profile flag raised), the program shows no
screen: it ends and returns to the caller with the school user number, the multi-profile
flag and a blank cancel code. What the caller does next (for example starting the actual
enrolment enquiry): Unable to determine from source code -- the controller SCI600CL is a
stub.
Source: SCI600.rpg lines 43-44, 56-57 (fall-through to end/return when neither rejection
condition is set).

### BR-010: The entry controller is a stub -- its behaviour cannot be documented
SCI600CL.clp is not staged (placeholder stub; the stub claims 166 lines in
BIBASSRC/SCSRC and the description "Enrollment Inquiry User Identification and Starting
Level"). How the controller identifies the user, how it supplies the AS/400 profile
parameter, how it starts the validation program, how it consumes the returned school user
number / multi-profile flag / cancel code, and whether it performs any further
authorisation or starts any enquiry program: Unable to determine from source code.
Source: SCI600CL.clp (stub, 5 lines, 289 bytes).

### BR-011: No batch jobs and no standard authority utility calls in the staged source
The staged source contains no batch job submission (no SBMPGM, no SBMJOB, no job-queue
references) and no SGM580 or GETUSR authority call. The only program called is the date
utility DATE10. Whether the stub controller submits jobs or calls authority utilities:
Unable to determine from source code.
Source: SCI600.rpg (complete 62-line listing -- single CALL to DATE10 at line 26).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

Numbered walkthrough:

1. The user selects the menu option "Enrolment Analysis Enquiry"; the menu calls the
   controller SCI600CL (stub -- its identification steps cannot be documented).
2. The validation program is started with the user's AS/400 profile and blank output fields
   (school user number, multi-profile flag, cancel code).
3. The program blanks the three output fields and retrieves the current system date with
   century (DATE10).
4. The program looks up the caller's profile in the menu profile file: no record, or a zero
   user number, raises the not-registered-school-user condition.
5. A found profile supplies the school user number; a read-ahead for a second profile record
   raises the multi-profile flag and skips the registration check.
6. With no second record, the school user number is chained in the enrolment analysis
   control file: a miss raises the not-registered-user condition.
7. Either rejection condition reads menu control record key 1, sets the title "Enrollment
   Inquiry Access Validation" and the matching rejection message, and displays the rejection
   screen; the screen redisplays until the Exit key, then the cancel code is set to '1'.
8. With no rejection condition, the program ends silently and returns the school user
   number, the multi-profile flag and a blank cancel code to its caller.
9. What the caller does with the result: Unable to determine from source code (controller is
   a stub).

```mermaid
flowchart TD
    A[Menu option Enrolment Analysis Enquiry selected] --> B[Controller SCI600CL starts validation -- stub, entry behaviour unknown]
    B --> C[Blank school user number, multi-profile flag and cancel code]
    C --> D[Call DATE10 for system date with century]
    D --> E{Menu profile record found for the user profile}
    E -->|no| F[Not-registered-school-user condition active]
    E -->|yes| G[School user number takes the profile USER NUMBER]
    G --> H{School user number equals zero}
    H -->|yes| F
    H -->|no| I{Second profile record exists for the same profile}
    I -->|yes| J[Multi-profile flag set to Y -- registration check skipped]
    I -->|no| K{School user number found in enrolment analysis control SCICTL}
    K -->|no| L[Not-registered-user condition active]
    K -->|yes| M[Validation passed]
    F --> N[Read menu control record key 1 on the rejection path]
    L --> N
    N --> O[Set title and the rejection message matching the failed check]
    O --> Q[Display rejection screen until Exit key]
    Q --> R[Cancel code set to 1]
    R --> T[End and return result to caller]
    M --> S[End silently -- no screen shown]
    J --> S
    S --> T
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Menu profile exists | The caller's AS/400 profile must have a record in MENUPRF (key: USER PROFILE) | Not-registered-school-user condition; rejection screen with "Sorry, You are not a registered school user." |
| School user number non-zero | The profile's USER NUMBER must not be zero | Same rejection as above |
| Second profile record (multi-profile) | Read-ahead for a second record with the same profile key | Not a failure: a hit raises the multi-profile flag and skips the registration check. The staged MENUPRF definition declares the key UNIQUE, so a hit contradicts the uniqueness declaration -- runtime possibility: Unable to determine from source code. |
| Enrolment-analysis registration | Single-profile users: the school user number must be found in SCICTL | Not-registered-user condition; rejection screen with "Sorry, You are not a registered user." |

## 7. Data Entities

Business names are used; the physical file name is shown in parentheses.

| Business Entity | Physical File | Role in This Module |
|---|---|---|
| User Menu Profile (per AS/400 profile: default menu, default job description, override outq, user override jobq, default G/L company, USER NUMBER) | MENUPRF | Registration lookup: profile existence, school user number, multi-profile read-ahead. Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| Menu Control (system name, short name, screen name, fast-path users) | MENUCTL | Record key 1 read on the rejection path (result not tested). Available (CTLSRC; staged extract in _SUBPROGRAMS, key field not in extract) |
| Enrolment Analysis Control (registration of school user numbers for the enrolment analysis enquiry) | SCICTL | Registration check for single-profile users. Not found (definition not staged) |
| Validation Screen (title, error message, date fields; record format SCRN1) | SCI600FMCF (display file; staged member SCI600FM.dspf) | The rejection screen shown when validation fails. NOT STAGED (placeholder stub) -- layout: Unable to determine from source code. |
| Validation Request/Result (AS/400 profile in; school user number, multi-profile flag, cancel code out) | (parameter handoff to the caller) | The data exchanged with the stub controller. Downstream use: Unable to determine from source code. |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |

No other program is called by the staged RPG. The stub controller SCI600CL may call other
programs (including any authority utility or the actual enquiry program): Unable to determine
from source code.

### Database Files Used

| File | Accessed By | Availability |
|---|---|---|
| MENUPRF (menu profile) | SCI600 (chain on profile key; read-ahead for a second profile record) | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUCTL (menu control) | SCI600 (open/chain/close, record key 1, rejection path only) | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCICTL (enrolment analysis control) | SCI600 (chain on school user number) | Not found (file definition not staged) |
| SCI600FMCF / SCI600FM (display file) | SCI600 (screen I/O, record format SCRN1) | Not found (staged member is a placeholder stub) |

## 9. Security and Authorization

The staged source contains no SGM580 or GETUSR call and no password handling. Access
control visible in the staged source is entirely the in-program validation performed by
SCI600:

| Gate | Where | Check | Failure Effect |
|---|---|---|---|
| Registered school user | SCI600 (menu profile lookup) | The caller's AS/400 profile must have a MENUPRF record whose USER NUMBER is not zero | Rejection screen: "Sorry, You are not a registered school user." |
| Enrolment-analysis registration | SCI600 (control-file lookup) | Single-profile users: the school user number must be found in SCICTL | Rejection screen: "Sorry, You are not a registered user." |
| Menu + object authority | Outside the staged source | The calling menu and IBM i object authority govern entry to SCI600CL | Unable to determine from source code (controller is a stub) |

Risk notes: (1) multi-profile users (a second profile record found) skip the
enrolment-analysis registration check in the branch structure; (2) the entry controller is a
stub, so any authority check it performs is invisible here; (3) the MENUCTL read on the
rejection path has no failure handling (the result is never tested).

## 10. Error Messages

Quoted verbatim from the built-in text table of SCI600.rpg (lines 15, 59-62):

| Text | When Shown |
|---|---|
| Enrollment Inquiry Access Validation | Screen title set on the rejection path (always). Note: the source text uses the US spelling "Enrollment". |
| Sorry, You are not a registered school user. | The caller's AS/400 profile has no menu profile record, or the profile's school user number is zero. |
| Sorry, You are not a registered user. | The school user number was not found in the enrolment analysis control file (single-profile users). |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Controller behaviour unknown | SCI600CL.clp not staged (stub) -- CLP entry behaviour: Unable to determine from source code. How the AS/400 profile is obtained, how validation is started, and what happens after validation (including starting the actual enrolment enquiry) cannot be documented. | US-001 through US-007 (entry and outcome) |
| Screen layout unknown | SCI600FM.dspf not staged (stub) -- screen layout: Unable to determine from source code. Field positions, labels, colours and the green-screen title cannot be documented; only the fields the program logic touches are known. | US-002, US-004, US-006 |
| Registration file structure unknown | SCICTL file definition not staged -- key and field structure: Unable to determine from source code. The sibling SCI504 uses the file as a selection-code usage file. | US-003, US-004 |
| Multi-profile branch vs UNIQUE key | The read-ahead for a second profile record contradicts the staged UNIQUE key declaration of MENUPRF; whether the multi-profile flag can ever be raised: Unable to determine from source code. | US-007 |
| Downstream enquiry program not staged | The actual enrolment analysis enquiry (what runs after validation passes) is not in the staged sources. | US-005 |
| Source anomalies | Header description lines 3-8 carry their comment marker in column 6 (column 7 blank); the separator at line 25 is a 6-character line whose marker also misses column 7. Both are recorded as source anomalies; the strict column-7 comment count for the module is 7 (lines 1, 2, 9, 14, 16, 28, 58). | -- |
| Undeclared fields | The fields receiving the date, the screen title and the error message are not declared in the staged RPG listing; they are presumed display-file record fields -- Unable to determine from source code (display file is a stub). | US-002, US-004 |

## 12. Considerations for Modernisation

1. The validation logic is a linear cascade of key lookups with GOTO/indicator control flow;
   a rewrite should express the three outcomes (pass / not-a-school-user / not-registered)
   explicitly.
2. The multi-profile read-ahead appears unreachable against the staged UNIQUE key definition
   of MENUPRF; confirm the intended behaviour before preserving it.
3. The rejection messages and title are hard-coded in the program's text table; externalising
   them would allow translation without code changes.
4. The rejection path reads the menu control record but never tests or uses the result;
   remove or document the intent in any rewrite.
5. Source the controller SCI600CL and the enrolment-analysis enquiry program before treating
   this module package as complete; the current package documents the validation gate only.
6. Reconcile the display-file naming (file-specification name SCI600FMCF vs staged member
   SCI600FM.dspf) when the real display source is obtained.

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 13, module S725, SCI600) |

## 9. User Stories

# Enrolment Analysis Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S725 | Menu Name: Enrolment Analysis Enquiry | Program: SCI600 (controller SCI600CL -- staged as stub only)
Version 2.0 | December 2026 | Standard: Business View v2

---

## About This Document

User stories for the module **Enrolment Analysis Enquiry** (module S725, program SCI600),
derived strictly from the staged source SCI600.rpg (62 lines) and the staged shared-file
extracts (MENUPRF.pf, MENUCTL.pf, DATE10.rpg). The entry controller SCI600CL.clp and the
display file SCI600FM.dspf are staged as placeholder stubs only; where a story depends on
either, the affected detail is marked "Unable to determine from source code."

Actor: the signed-on user of the Music School Administration System who selects the menu
option "Enrolment Analysis Enquiry". (The controller's user-identification steps: Unable to
determine from source code -- controller is a stub.)

## Story Map

| ID | Story | Priority |
|---|---|---|
| US-001 | Be recognised as a registered school user | High |
| US-002 | Be blocked when my AS/400 user profile has no menu profile | High |
| US-003 | Be checked for enrolment-analysis registration | High |
| US-004 | Be blocked when I am not registered for the enrolment analysis enquiry | High |
| US-005 | Receive my school user number and multi-profile flag when validation passes | High |
| US-006 | Leave the rejection screen with the Exit key | Medium |
| US-007 | Be flagged when my AS/400 profile holds more than one menu profile record | Low |

## Stories

### US-001: Be recognised as a registered school user

**As a** school staff member signed on to the AS/400,
**I want** my user profile to be recognised against the menu profile records,
**so that** the enrolment analysis enquiry can proceed if I am a registered school user.

**Acceptance criteria:**

1. When I open the module, the validation program receives my AS/400 profile name (10
   characters) as its input parameter.
2. The program looks my profile up in the menu profile file (MENUPRF, key: USER PROFILE).
3. If a profile record is found and its USER NUMBER (school user number, 5-digit numeric)
   is not zero, I am treated as a registered school user.
4. Before the lookup the program blanks its three output fields (school user number,
   multi-profile flag, cancel code) and retrieves the current system date with century
   (DATE10).

**Source:** SCI600.rpg lines 17-24, 26-27, 29-33; MENUPRF.pf lines 3, 10.

**Notes / gaps:** how the controller obtains and passes my AS/400 profile: Unable to
determine from source code (SCI600CL.clp is a stub).

### US-002: Be blocked when my AS/400 user profile has no menu profile

**As a** user whose profile is not set up in the menu profile file,
**I want** a clear rejection message,
**so that** I know I am not a registered school user.

**Acceptance criteria:**

1. If the menu profile lookup finds no record for my AS/400 profile, the not-registered-
   school-user condition is raised.
2. If a record is found but its school user number is zero, the same condition is raised.
3. The program reads menu control record key 1 (the result is never tested -- the purpose
   of this read: Unable to determine from source code).
4. The rejection screen is shown with the title "Enrollment Inquiry Access Validation" and
   the message "Sorry, You are not a registered school user."
5. The program sets the cancel code to '1' when I leave the rejection screen.

**Source:** SCI600.rpg lines 29, 32-33, 43, 45-49, 54, 59-62; MENUPRF.pf line 10.

**Notes / gaps:** the rejection screen layout (field positions, labels, colours): Unable to
determine from source code (SCI600FM.dspf is a stub).

### US-003: Be checked for enrolment-analysis registration

**As a** registered school user with a single menu profile record,
**I want** the system to verify that I am registered for the enrolment analysis enquiry,
**so that** only authorised users reach the enquiry.

**Acceptance criteria:**

1. After a successful profile lookup and a zero-check, the program reads ahead for a second
   menu profile record with the same profile key.
2. If no second record exists, the program chains the enrolment analysis control file
   (SCICTL) on my school user number.
3. If the control file lookup finds my user number, the registration check passes.

**Source:** SCI600.rpg lines 35-39.

**Notes / gaps:** the SCICTL file definition is not staged; the key and field structure it
relies on: Unable to determine from source code. (The sibling module SCI504 reads the same
file sequentially as a selection-code usage file.)

### US-004: Be blocked when I am not registered for the enrolment analysis enquiry

**As a** user who is not registered for the enrolment analysis enquiry,
**I want** a clear rejection message,
**so that** I do not reach the enquiry.

**Acceptance criteria:**

1. If the SCICTL lookup on my school user number finds no record, the not-registered-user
   condition is raised.
2. The program reads menu control record key 1 (result not tested), then shows the
   rejection screen with the title "Enrollment Inquiry Access Validation" and the message
   "Sorry, You are not a registered user."
3. The program sets the cancel code to '1' when I leave the rejection screen.

**Source:** SCI600.rpg lines 38-39, 43-44, 45-50, 54, 59-62.

**Notes / gaps:** the rejection screen layout: Unable to determine from source code
(SCI600FM.dspf is a stub). The two rejection conditions (US-002 / US-004) are mutually
exclusive in the branch structure.

### US-005: Receive my school user number and multi-profile flag when validation passes

**As a** caller program of the validation routine (the stub controller),
**I want** the validation program to return my school user number, a multi-profile flag and
a cancel code,
**so that** the caller can continue the enrolment enquiry or stop on cancellation.

**Acceptance criteria:**

1. When validation passes, the program ends silently: no screen is shown.
2. The returned school user number is the USER NUMBER taken from the found menu profile
   record.
3. The returned multi-profile flag is blank unless the second-profile-record read-ahead
   found a record (US-007).
4. The returned cancel code is blank unless the rejection screen path was taken.
5. What the caller does with the returned values (for example starting the actual enrolment
   enquiry program): Unable to determine from source code (SCI600CL.clp is a stub).

**Source:** SCI600.rpg lines 22-24, 31, 36, 43-44, 54, 56-57.

### US-006: Leave the rejection screen with the Exit key

**As a** user who has been rejected,
**I want** the rejection screen to wait for my Exit key press,
**so that** I control when the rejection ends.

**Acceptance criteria:**

1. The rejection screen (record format SCRN1 of the display file) is displayed.
2. The program redisplays the screen until the Exit key (KA) is pressed.
3. After the Exit key, the cancel code is set to '1' and the program ends.

**Source:** SCI600.rpg lines 51-54, 56-57.

**Notes / gaps:** the Exit key's exact on-screen label and the screen's field layout:
Unable to determine from source code (SCI600FM.dspf is a stub). The key value KA is the
standard IBM key constant; the label is a display-file property.

### US-007: Be flagged when my AS/400 profile holds more than one menu profile record

**As an** administrator diagnosing profile problems,
**I want** the validation program to raise a multi-profile flag when a second menu profile
record exists for the same AS/400 profile,
**so that** the anomaly is visible to the caller.

**Acceptance criteria:**

1. After a successful first profile lookup, the program reads ahead in the menu profile
   file for another record with the same profile key.
2. If a second record is found, the multi-profile flag is set to 'Y'.
3. In that case the enrolment-analysis registration check (SCICTL chain) is skipped
   entirely and the program ends silently with the flag set.
4. Observation to record for administrators: the staged MENUPRF definition declares the
   profile key UNIQUE, so a second record with the same key contradicts the uniqueness
   declaration; whether such a record can occur at runtime: Unable to determine from
   source code.

**Source:** SCI600.rpg lines 35-38; MENUPRF.pf lines 1, 11.

## Dependencies and External Programs

| Program / File | Type | Role | Availability |
|---|---|---|---|
| SCI600CL | CLP (controller) | Menu entry point; user identification and start level | Not staged (stub) -- entry behaviour: Unable to determine from source code. |
| DATE10 | RPG (utility) | Current system date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUPRF | Physical file | Menu profile lookup, user number, multi-profile read-ahead | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUCTL | Physical file | Menu control master; record key 1 read on the rejection path | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCICTL | Physical file | Enrolment-analysis registration check | Not found (definition not staged) |
| SCI600FMCF / SCI600FM | Display file | Rejection screen (SCRN1) | Not staged (stub) -- layout: Unable to determine from source code. |

No batch jobs are submitted by the staged source, and no SGM580 or GETUSR authority call
exists in the staged source.

## Known Gaps

- SCI600CL.clp not staged (stub) -- CLP entry behaviour: Unable to determine from source code.
- SCI600FM.dspf not staged (stub) -- screen layout: Unable to determine from source code.
- SCICTL file definition not staged -- key/field structure: Unable to determine from source code.
- The date field retrieved by DATE10 is not referenced again in the staged RPG; its use on
  the rejection screen: Unable to determine from source code (display file is a stub).
- The fields receiving the screen title and error message are not declared in the staged
  RPG listing; presumed display-file record fields: Unable to determine from source code.

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 13, module S725, SCI600) |

## 9A. Embedded ERD (Business View)

# Enrolment Analysis Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S725 | Menu Name: Enrolment Analysis Enquiry | Program: SCI600 (controller SCI600CL -- staged as stub only)
Version 2.0 | December 2026 | Standard: Business View v2

> **Module:** Enrolment Analysis Enquiry (SCI600; entry controller SCI600CL -- staged as stub only)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** MENUPRF, MENUCTL, SCICTL, SCI600FMCF (display file)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| User Menu Profile | MENUPRF | USER_PROFILE (the AS/400 user profile name; declared UNIQUE) | Registration lookup: profile existence, school user number, multi-profile read-ahead. Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| Menu Control | MENUCTL | record key value 1 (key field name not in the staged extract) | Read on the rejection path before the rejection screen is shown; the result is never tested. Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| Enrolment Analysis Control | SCICTL | unknown -- chained on the school user number | Registration check for single-profile users. Not found (definition not staged) |
| Rejection Screen | SCI600FMCF (display file; staged member SCI600FM.dspf) | record format SCRN1 | The only screen the module can show; layout unknown. NOT STAGED (placeholder stub) -- layout: Unable to determine from source code. |
| Validation Result | (parameter handoff to the caller) | n/a | What the validation returns: school user number, multi-profile flag, cancel code. Downstream use: Unable to determine from source code (controller is a stub). |

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    USER_MENU_PROFILE {
        string USER_PROFILE PK "AS-400 profile name, key, declared UNIQUE"
        int DEFAULT_MENU "default menu"
        string DEFAULT_JOB_DESCRIPTION "default job description"
        string OVERRIDE_OUTQ "override output queue"
        string USERS_OVERRIDE_JOBQ "user override job queue"
        int DEFAULT_GL_COMPANY "default G/L company"
        int USER_NUMBER "school user number, 5-digit numeric"
    }
    MENU_CONTROL {
        string SYSTEM_NAME "system name"
        string SYSTEM_NAME_CENTERED "system name centred"
        string SHORT_NAME "short name"
        string SCREEN_NAME "screen name"
        string FASTPATH_USER_01 "fast path user 01"
        string FASTPATH_USER_02 "fast path user 02"
        string FASTPATH_USER_03 "fast path user 03"
        string FASTPATH_USER_04 "fast path user 04"
        string FASTPATH_USER_05 "fast path user 05"
    }
    ENROLMENT_ANALYSIS_CONTROL {
        string USER_NUMBER "chained on the school user number, definition not staged"
    }
    REJECTION_SCREEN {
        string TITLE "screen title text set by the program"
        string ERROR_MESSAGE "rejection message text set by the program"
        string DATE "date field filled by the date utility, layout unknown"
    }
    VALIDATION_RESULT {
        string SCHOOL_USER_NUMBER "returned to the caller"
        string MULTI_PROFILE_FLAG "Y when a second profile record was found"
        string CANCEL_CODE "1 when the rejection screen path was taken"
    }
    USER_MENU_PROFILE ||--o| ENROLMENT_ANALYSIS_CONTROL : "registration check chains school user number"
    USER_MENU_PROFILE ||--o| USER_MENU_PROFILE : "second profile record read-ahead raises multi-profile flag"
    USER_MENU_PROFILE ||--|| VALIDATION_RESULT : "school user number comes from the profile record"
    MENU_CONTROL ||--o| REJECTION_SCREEN : "record key 1 read before the rejection screen"
    REJECTION_SCREEN ||--|| VALIDATION_RESULT : "rejection screen path sets the cancel code"
```

Relationships drawn from the staged logic only:

| Relationship | Evidence | Cardinality note |
|---|---|---|
| User Menu Profile -> Enrolment Analysis Control | Chain on the school user number (single-profile users only) | Zero or one registration record; a miss rejects the user. SCICTL structure: Unable to determine from source code. |
| User Menu Profile -> itself (read-ahead) | Read-ahead for a second record with the same profile key raises the multi-profile flag and skips the registration check | Contradicts the staged UNIQUE key declaration of MENUPRF; runtime possibility: Unable to determine from source code. |
| User Menu Profile -> Validation Result | The school user number returned to the caller is the USER NUMBER of the found profile record | One profile record feeds the result. |
| Menu Control -> Rejection Screen | Record key 1 is read (open/chain/close) before the rejection screen; the result is never tested and no field is moved from the record afterwards -- the purpose: Unable to determine from source code | Zero or one record read per rejection. |
| Rejection Screen -> Validation Result | The rejection path ends with the cancel code set to 1 | The success path shows no screen and returns a blank cancel code. |

## 3. Field Dictionary

### 3.1 User Menu Profile (MENUPRF) -- staged extract available

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| USER_PROFILE | MENPRF | 10-character key | 'USER PROFILE'; declared UNIQUE; the chain key for the lookup |
| DEFAULT_MENU | MENDEF | 6 | Not used by this module |
| DEFAULT_JOB_DESCRIPTION | MENJBD | 10 | Not used by this module |
| OVERRIDE_OUTQ | MENPRQ | 10 | Not used by this module |
| USERS_OVERRIDE_JOBQ | MENUJQ | 10 | Not used by this module |
| DEFAULT_GL_COMPANY | MENCMP | 3S 0 | Not used by this module |
| USER_NUMBER | MENUSR | 5 0 | 'USER NUMBER'; zero means "not a registered school user" |

Source: MENUPRF.pf (staged extract, _SUBPROGRAMS).

### 3.2 Menu Control (MENUCTL) -- staged extract available

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| SYSTEM_NAME | CTLNAM | 40 | Not referenced by the program logic |
| SYSTEM_NAME_CENTERED | CTLCTR | 40 | Not referenced by the program logic |
| SHORT_NAME | CTLSHT | 10 | Not referenced by the program logic |
| SCREEN_NAME | CTLSCR | 78 | Not referenced by the program logic |
| FASTPATH_USER_01..05 | CTLUS1..CTLUS5 | 10 each | Not referenced by the program logic |

Source: MENUCTL.pf (staged extract, _SUBPROGRAMS). The record read on the rejection path
uses key value 1; the key field name is not present in the staged extract: Unable to
determine from source code. No field of the found record is used by the program logic.

### 3.3 Enrolment Analysis Control (SCICTL) -- definition not staged

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| USER_NUMBER | unknown | unknown | The chain on this file is performed with the school user number; the key field name, other keys and all other fields: Unable to determine from source code. |

The sibling module SCI504 reads the same-named file sequentially as a selection-code usage
file (usage slots); that access pattern does not establish the key structure SCI600 relies
on.

### 3.4 Rejection Screen (SCI600FMCF / SCI600FM, record format SCRN1) -- stub only

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| TITLE | unknown | unknown | The program sets a title text on the rejection path; the field name and position: Unable to determine from source code (display file is a stub). |
| ERROR_MESSAGE | unknown | unknown | The program sets one of two rejection messages; field name and position: Unable to determine from source code. |
| DATE | unknown | unknown | The program retrieves the system date with century at start-up; whether the date is displayed on this screen: Unable to determine from source code. |

Naming note: the RPG file specification names the display file SCI600FMCF while the staged
display member is SCI600FM.dspf -- the same naming pattern the sibling module SCI504 shows
(SCI504FMCF in the file specification vs SCI504FM.DSPF staged). Reconciliation when the
real display source is obtained: record as an observation, not a confirmed defect.

### 3.5 Validation Result (parameter handoff to the caller)

| Business term | Direction | Size | Notes |
|---|---|---|---|
| AS/400 profile name | input | 10 | The lookup key for the menu profile file |
| School user number | output | 50 | The profile's USER NUMBER when validation reaches this point; otherwise blank |
| Multi-profile flag | output | 1 | 'Y' when a second profile record was found; otherwise blank |
| Cancel code | output | 1 | '1' after the rejection screen path; otherwise blank |

How the caller consumes these values: Unable to determine from source code (SCI600CL.clp
is a stub).

## 4. Known Gaps

| Area | Gap | Effect on this ERD |
|---|---|---|
| Controller | SCI600CL.clp not staged (stub) -- CLP entry behaviour: Unable to determine from source code. | The downstream consumer of the Validation Result entity cannot be modelled. |
| Display file | SCI600FM.dspf not staged (stub) -- screen layout: Unable to determine from source code. | The Rejection Screen entity has no field positions, labels or colours; field names are unknown. |
| SCICTL | File definition not staged. | The Enrolment Analysis Control entity has no key/field structure. |
| MENUPRF UNIQUE vs read-ahead | The second-profile-record read-ahead contradicts the staged UNIQUE key declaration. | Whether the self-relationship can occur at runtime: Unable to determine from source code. |
| Undeclared fields | The date, title and error-message fields are not declared in the staged RPG listing. | Presumed display-file record fields: Unable to determine from source code. |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 13, module S725, SCI600) |

## 10. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Menu profile exists | The caller's AS/400 profile must have a record in MENUPRF (key: USER PROFILE) | Not-registered-school-user condition; rejection screen with "Sorry, You are not a registered school user." |
| School user number non-zero | The profile's USER NUMBER must not be zero | Same rejection as above |
| Second profile record (multi-profile) | Read-ahead for a second record with the same profile key | Not a failure: a hit raises the multi-profile flag and skips the registration check. The staged MENUPRF definition declares the key UNIQUE, so a hit contradicts the uniqueness declaration -- runtime possibility: Unable to determine from source code. |
| Enrolment-analysis registration | Single-profile users: the school user number must be found in SCICTL | Not-registered-user condition; rejection screen with "Sorry, You are not a registered user." |

## 11. Business Objects

| Business Object | Physical Object | Role |
|---|---|---|
| User Menu Profile | MENUPRF | Registration lookup source: profile existence, school user number, multi-profile read-ahead |
| Menu Control | MENUCTL | Record key 1 read on the rejection path (result not tested) |
| Enrolment Analysis Control | SCICTL | Registration check for single-profile users |
| Rejection Screen | SCI600FMCF (display file) | The only screen the module can show |
| Validation Result | Parameter handoff | School user number, multi-profile flag, cancel code returned to the caller |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Access | Keys / Fields Used | Availability |
|---|---|---|---|
| MENUPRF | Chain on the profile key; read-ahead for a second record with the same key | USER_PROFILE (key, UNIQUE), USER_NUMBER | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUCTL | Open / chain / close with key value 1, rejection path only; no field used | Key value 1; key field name not in the staged extract | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCICTL | Chain on the school user number | Chained field presumed to be the user number; full structure: Unable to determine from source code | Not found (definition not staged) |
| SCI600FMCF | Screen I/O, record format SCRN1 | Title text, error message text, date field (presumed display fields) | Not found (staged member SCI600FM.dspf is a stub) |

### 12.2 ERD Diagram (Figure 4)

See section 9A for the full embedded ERD document. The diagram itself:

```mermaid
erDiagram
    USER_MENU_PROFILE {
        string USER_PROFILE PK "AS-400 profile name, key, declared UNIQUE"
        int DEFAULT_MENU "default menu"
        string DEFAULT_JOB_DESCRIPTION "default job description"
        string OVERRIDE_OUTQ "override output queue"
        string USERS_OVERRIDE_JOBQ "user override job queue"
        int DEFAULT_GL_COMPANY "default G/L company"
        int USER_NUMBER "school user number, 5-digit numeric"
    }
    MENU_CONTROL {
        string SYSTEM_NAME "system name"
        string SYSTEM_NAME_CENTERED "system name centred"
        string SHORT_NAME "short name"
        string SCREEN_NAME "screen name"
        string FASTPATH_USER_01 "fast path user 01"
        string FASTPATH_USER_02 "fast path user 02"
        string FASTPATH_USER_03 "fast path user 03"
        string FASTPATH_USER_04 "fast path user 04"
        string FASTPATH_USER_05 "fast path user 05"
    }
    ENROLMENT_ANALYSIS_CONTROL {
        string USER_NUMBER "chained on the school user number, definition not staged"
    }
    REJECTION_SCREEN {
        string TITLE "screen title text set by the program"
        string ERROR_MESSAGE "rejection message text set by the program"
        string DATE "date field filled by the date utility, layout unknown"
    }
    VALIDATION_RESULT {
        string SCHOOL_USER_NUMBER "returned to the caller"
        string MULTI_PROFILE_FLAG "Y when a second profile record was found"
        string CANCEL_CODE "1 when the rejection screen path was taken"
    }
    USER_MENU_PROFILE ||--o| ENROLMENT_ANALYSIS_CONTROL : "registration check chains school user number"
    USER_MENU_PROFILE ||--o| USER_MENU_PROFILE : "second profile record read-ahead raises multi-profile flag"
    USER_MENU_PROFILE ||--|| VALIDATION_RESULT : "school user number comes from the profile record"
    MENU_CONTROL ||--o| REJECTION_SCREEN : "record key 1 read before the rejection screen"
    REJECTION_SCREEN ||--|| VALIDATION_RESULT : "rejection screen path sets the cancel code"
```

## 13. Data Flow

The module exchanges data only through its four parameters and the shared files:

- In: the caller's AS/400 profile name (10 characters) -- the lookup key.
- Through: the date utility returns the system date with century; MENUPRF supplies the
  school user number; SCICTL supplies the registration verdict; MENUCTL record key 1 is
  read but unused on the rejection path.
- Out: school user number (50-character output field), multi-profile flag ('Y' or blank),
  cancel code ('1' or blank).

Downstream consumption of the result: Unable to determine from source code (controller is a
stub).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Rejection screen (display file SCI600FMCF, staged member SCI600FM.dspf)

The only screen the module can show. Layout: Unable to determine from source code (stub).
What the program logic establishes:

| Element | Content | Source |
|---|---|---|
| Screen title | "Enrollment Inquiry Access Validation" | Built-in text table entry 1 |
| Error message | "Sorry, You are not a registered school user." or "Sorry, You are not a registered user." | Built-in text table entries 2 and 3, chosen by the failed check |
| Date field | Current system date with century | DATE10 at start-up; whether displayed: Unable to determine from source code |
| Exit key | Ends the rejection loop (key value KA) and sets the cancel code to '1' | Standard IBM key constant; on-screen label: Unable to determine from source code |

## 15. Reports

None. The staged source contains no print file references, no SBMPGM submission and no
batch job of any kind.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Direction | Purpose | Availability |
|---|---|---|---|
| DATE10 | Called by SCI600 | Current system date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCI600CL | Calls SCI600 (assumed) | Controller entry point | Not staged (stub) -- entry behaviour: Unable to determine from source code. |

No SGM580 or GETUSR authority call exists anywhere in the staged source.

### 16.2 Display Files

| Display File | Record Format | Availability |
|---|---|---|
| SCI600FMCF (staged member SCI600FM.dspf) | SCRN1 | Not staged (stub) -- layout: Unable to determine from source code. |

## 17. Error Handling

| Failure | Handling |
|---|---|
| No menu profile record / zero user number | Not-registered-school-user condition; rejection screen "Sorry, You are not a registered school user." |
| SCICTL miss (single-profile users) | Not-registered-user condition; rejection screen "Sorry, You are not a registered user." |
| MENUCTL chain on the rejection path | Result indicator exists but is never tested; no failure handling -- the screen is shown regardless |
| Exit key on the rejection screen | Cancel code '1'; program ends |

No message queue, no escape-message handling and no file-error routine appear in the staged
source.

## 18. Security

| Gate | Where | Check | Failure Effect |
|---|---|---|---|
| Registered school user | SCI600 (menu profile lookup) | The caller's AS/400 profile must have a MENUPRF record whose USER NUMBER is not zero | Rejection screen: "Sorry, You are not a registered school user." |
| Enrolment-analysis registration | SCI600 (control-file lookup) | Single-profile users: the school user number must be found in SCICTL | Rejection screen: "Sorry, You are not a registered user." |
| Menu + object authority | Outside the staged source | The calling menu and IBM i object authority govern entry to SCI600CL | Unable to determine from source code (controller is a stub) |

Risk notes: (1) multi-profile users skip the enrolment-analysis registration check in the
branch structure; (2) the entry controller is a stub, so any authority check it performs is
invisible here; (3) the MENUCTL read on the rejection path has no failure handling.

## 19. Program Call Hierarchy (Figure 3)

```mermaid
flowchart TD
    A[Calling menu -- module S725] --> B[SCI600CL controller -- STUB, entry behaviour unknown]
    B -->|assumed| C[SCI600 Enrollment Inquiry Access Validation]
    C --> D[DATE10 -- system date with century]
    C -.-> E[MENUPRF -- menu profile lookup and read-ahead]
    C -.-> F[MENUCTL -- record key 1 on rejection path]
    C -.-> G[SCICTL -- registration check]
    C -.-> H[SCI600FMCF -- rejection screen SCRN1]
```

Solid arrows are program calls confirmed in the staged source (only the DATE10 call is
visible; the controller-to-SCI600 call is assumed from the parameter contract). Dashed
arrows are file/screen accesses, not calls. What runs after validation passes: Unable to
determine from source code.

## 20. Component Dependency Diagram (Figure 2)

```mermaid
flowchart TD
    A[SCI600 main program] --> B[DATE10 utility]
    A --> C[MENUPRF menu profile file]
    A --> D[MENUCTL menu control file]
    A --> E[SCICTL enrolment analysis control file]
    A --> F[SCI600FMCF display file]
    G[SCI600CL controller] -.->|stub -- behaviour unknown| A
```

## 21. Logical Architecture

| Layer | Component | Responsibility |
|---|---|---|
| Menu entry | Calling menu (module S725) | Presents "Enrolment Analysis Enquiry"; calls SCI600CL |
| Controller | SCI600CL (stub) | User identification and starting level: Unable to determine from source code. |
| Validation | SCI600 | Access validation gate: profile lookup, user number, multi-profile read-ahead, registration check, rejection screen |
| Shared services | DATE10 | System date with century |
| Shared masters | MENUPRF, MENUCTL, SCICTL | Registration data |
| Presentation | SCI600FMCF (SCRN1) | Rejection screen only; no enquiry screen exists in the staged source |

## 22. Diagram Index

| Figure | Name | Location |
|---|---|---|
| Figure 1 | Process Flow | Section 5.2 |
| Figure 2 | Component Dependency Diagram | Section 20 |
| Figure 3 | Program Call Hierarchy | Section 19 |
| Figure 4 | Entity Relationship Diagram | Section 9A (full document) and Section 12.2 (diagram) |

## 23. Technical Observations

### 23.1 Code Complexity

- 62-line fixed-format OPM RPG; a single linear cascade with GOTO/indicator control flow;
  no subroutines, no loops except the EXFMT redisplay loop on the rejection screen.
- Three decision points (profile lookup, zero check, read-ahead) plus the registration
  chain; two rejection conditions that are mutually exclusive in the branch structure.
- A built-in 3-entry by 60-character text table supplies the screen title and the two
  rejection messages (values at lines 60-62; title set at line 48, messages at lines 49-50).

### 23.2 Notable Patterns

- Menu control record key '1' supplies standard screen texts across the system; here it is
  read on the rejection path but its content is never used -- a degenerate use of the
  family pattern.
- The TTL text table and the DATE10 call match the sibling module SCI504 exactly in form;
  the indicator conventions documented for SCI504 (chain result indicator on = not found;
  read indicator on = no match) apply here unchanged.
- Multi-profile handling: the read-ahead + skip-registration combination is unique to this
  module within the staged family set and contradicts the staged UNIQUE key declaration of
  MENUPRF.

### 23.3 Missing Documentation

- SCI600CL.clp not staged (stub) -- CLP entry behaviour: Unable to determine from source code.
- SCI600FM.dspf not staged (stub) -- screen layout: Unable to determine from source code.
- SCICTL file definition not staged -- key and field structure: Unable to determine from source code.
- The date, title and error-message fields are not declared in the staged RPG listing
  (no D-specs at all); presumed display-file record fields: Unable to determine from source code.
- The downstream enquiry program that would run after validation passes is not staged.

### 23.4 Commented-out / Removed Code

- Zero commented-out lines: no line carries '-' in column 7. The strict column-7 comment
  count is 7 (lines 1, 2, 9, 14, 16, 28, 58).
- Source anomalies recorded, not treated as code behaviour: header description lines 3-8
  carry their comment marker in column 6 with column 7 blank (under the strict rule they
  are not col-7 comments; the header text itself is documentation, not executable code);
  the separator at line 25 is a 6-character line whose marker also misses column 7; line 59
  starts '**' in the sequence-number area, which is not a comment marker. The trailing text
  "With Century" on the DATE10 parameter line is an inline annotation.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Mark |
|---|---|---|
| MENUPRF | Menu profile lookup, user number, multi-profile read-ahead | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUCTL | Menu control; record key 1 on the rejection path | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCICTL | Enrolment-analysis registration check | Not found (definition not staged) |

### A.2 Programs

| Program | Role | Mark |
|---|---|---|
| DATE10 | System date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCI600CL | Entry controller | Not staged (stub) -- entry behaviour: Unable to determine from source code. |
| SCI600 | This module's main program | Staged (62 lines, real source) |

### A.3 Display Files

| File | Role | Mark |
|---|---|---|
| SCI600FMCF / SCI600FM | Rejection screen, record format SCRN1 | Not staged (stub) -- layout: Unable to determine from source code. |

### A.4 Printer Files

None.

### A.5 Summary

3 database files (2 available with staged extracts, 1 not found), 1 called utility program
(available), 1 controller (stub), 1 display file (stub), 0 printer files, 0 batch jobs.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Path | Bytes | State |
|---|---|---|---|
| SCI600.rpg | 01_SOURCE_FILE\SCI600_Enrolment_Analysis_Enquiry\SCI600.rpg | 2,922 | Real source, 62 lines -- sole basis for all logic in this document |
| SCI600CL.clp | 01_SOURCE_FILE\SCI600_Enrolment_Analysis_Enquiry\SCI600CL.clp | 289 | Stub only |
| SCI600FM.dspf | 01_SOURCE_FILE\SCI600_Enrolment_Analysis_Enquiry\SCI600FM.dspf | 243 | Stub only |
| MENUPRF.pf | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf | 655 | Shared-file extract |
| MENUCTL.pf | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf | 664 | Shared-file extract |
| DATE10.rpg | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg | 1,656 | Utility extract |

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md), batch 13, module S725 |

## Appendix D: Program Call Matrix

### D.1 SCI600CL (controller)

Unable to determine from source code -- staged as a stub. Assumed contract only: starts
SCI600 with the AS/400 profile parameter and consumes the three returned fields.

### D.2 SCI600 (main program)

| Target | Type | Line(s) | Purpose |
|---|---|---|---|
| DATE10 | Program call | 26-27 | System date with century |
| MENUPRF | File (chain) | 29 | Profile lookup |
| MENUPRF | File (read-ahead) | 35 | Second profile record test |
| SCICTL | File (chain) | 38 | Registration check |
| MENUCTL | File (open/chain/close) | 45-47 | Record key 1, rejection path (result not tested) |
| SCI600FMCF | Display file (EXFMT) | 51-53 | Rejection screen loop |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 13, module S725, SCI600); sections 8, 9 and 9A embed the standalone BR/US/ERD documents verbatim |
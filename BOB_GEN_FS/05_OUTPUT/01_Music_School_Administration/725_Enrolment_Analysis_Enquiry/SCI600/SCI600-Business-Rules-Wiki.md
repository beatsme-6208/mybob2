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
# SFC802 -- Lic/Sat Exam Application Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency Diagram | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Program Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 12.1 and section 9A |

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

## 1. Executive Summary

The "Lic/Sat Exam Application Listing" module (menu S692) lets an authorised
user select a licensee/satellite exam centre, an examination period
(year/month) and an examination code, validates the selection against the
exam centre master, the school authorisation list, the exam code master and
the exam application register, chooses one of three sorting orders, and then
submits a batch report job (program SFC803) that lists the candidate exam
applications for that combination. The report runs on a job queue whose name
is resolved from system option 8228 through the shared options utility
MENU16; the user is shown the job status via the shared job status utility
MSGJOBQ.

The CL controller performs no access-check call (no SGM580, no GETUSR); the
controller's program-name variable is declared with the value 'SFC802' but is
never referenced. In-program gating is limited to the school authorisation
check against the licensee user access list.

A significant defect pattern exists in the staged screen program: the found
and not-found handler branches of every master-file check are swapped
relative to the intent shown by the message text (section 23.2, observation
O1). The intended behaviour is documented throughout; the effective live
behaviour is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC802CL.CLP | 53 | CL controller: calls the screen, on accept resolves the report job queue, submits the report job, reports the job status |
| SFC802.RPG | 282 | Selection screen program (OPM RPG, fixed format) |
| SFC802FM.DSPF | 89 | Selection screen display file, single record SCRN1 |

### 1.2 Scope

In scope: the CL controller, the selection screen program and its display
file, all programs they call, and the database files they open. Out of scope:
the batch report program SFC803 and any printer file it uses (not staged),
the Franchise School Search program SFC667 (staged and documented elsewhere),
and the exam code search program SXM505 (not staged).

## 2. Program Overview

### 2.1 SFC802CL.CLP (53 lines) -- controller

Declares the selection parameters (centre number, exam number, period,
sorting code, return key), their character conversions, the job-queue lookup
variables and the auth scaffolding variables (program name, user, level,
cancel code -- all declared, none used for an access check). Sequence:

1. CALL SFC802 with the five selection parameters.
2. If the returned key is 'KA' (user pressed Cmd 01/F1), end the program
   without submitting anything.
3. Otherwise look up system option 8228 via CALL MENU16 (returns the job
   queue name among other option fields).
4. Convert the numeric selections to character form.
5. SBMJOB: submit "CALL PGM(SFC803) PARM(centre period code sort)" to the
   resolved job queue.
6. CALL MSGJOBQ with job name 'SFC803JQ' to display the job status.
7. End the program.

### 2.2 SFC802.RPG (282 lines) -- selection screen

Opens seven files: the display file SFC802FM (workstation) and six physical
files (MENUCTL, MENUPRF, SXMEAPL2, SGMEXML1, SFCMST, SFRUAL; the five keyed
ones opened for sequential/keyed read). Defines a 60-character on-screen
error message area and the temporary date structure used for the period
check. Entry parameters: centre number, period, exam number, sorting code,
return key. Two key lists: centre + period (for the application register)
and internal user number + centre (for the access list).

Start-up: chains the system control record (key 1) for the screen header,
chains the menu profile by the signed-in user profile to resolve the
internal user number, gets the date with century (DATE10) and the time of
day.

Main loop (GOTO/TAG structure around the screen display):

- Cmd 01 (F1): set the return key to 'KA' and end.
- Cmd 02 (F2): zero the centre, call the Franchise School Search (SFC667) to
  pick a centre and location; on abort clear the description and re-display;
  otherwise check the centre in the centre master and re-display.
- Cmd 03 (F3): call the exam code search (SXM505); on abort clear the
  description and re-display; otherwise look the code up in the exam code
  master and re-display.
- Accept path: validate centre (present, exists), school authorisation,
  period (present, valid year/month), application existence, exam code
  (present, exists), and exactly-one sorting order; map the chosen option to
  sorting code 1/2/3, set the return key to 'KG', and end.
- Accept requires the accept key (Cmd 07/Enter); any other key re-displays.

### 2.3 SFC802FM.DSPF (89 lines) -- selection screen

Display file for a 24-line by 80-column screen (record SCRN1) with the
control keywords for default input, message line at row 24, a print control
option, and rollup/rolldown keys. Function keys F1-F3 (plus F7 accept) are
enabled. Layout: program id and screen title at the top; date and time at
the top right; exam centre (3-digit numeric, zero-decimal edited) with its
description; examination period (6-digit numeric, zero-decimal edited) with a
( YYYYMM ) hint; examination code (8-character) with its description; a
single-choice "Report Sorting Order" group with three options (By Teaching
Teacher#, By Examination Grade, By Exam Application#); and the command key
legend (Cmd 01 = Return, Cmd 02 = Srch Exam Centre, Cmd 03 = Srch Exam
Code, Cmd 07 = Accept). The screen title literal is stored split across two
DDS lines as 'Lic/Sat Exam Application Candidate-' + 's List'.

## 3. Functional Specification

### 3.1 Selection screen

The screen collects one report request: which school's candidate exam
applications to list, for which examination period, for which examination,
and in which order. All entries are re-validated on every accept attempt;
entries survive a failed validation (the screen re-displays with the values
intact and the failed field locked).

Fields (business view):

| Field | Kind | Notes |
|---|---|---|
| Exam Centre | 3-digit numeric, entered or searched | Searched via Cmd 02 (Franchise School Search); must exist in the centre master |
| Exam Centre Description | display text | Filled from the centre master |
| Examination Period | 6-digit year/month | Validated as the first day of the month |
| Examination Code | 8-character, entered or searched | Searched via Cmd 03 (exam code search); must exist in the exam code master |
| Examination Description | display text | Filled from the exam code master |
| Report Sorting Order | single choice of three | By Teaching Teacher# / By Examination Grade / By Exam Application# |
| Date / Time | display | Current date with century and time of day |
| Error line | display, row 24 | 60-character message area |

### 3.2 Command keys

| Key | Label on screen | Effect |
|---|---|---|
| Cmd 01 (F1) | Return | End without submitting |
| Cmd 02 (F2) | Srch Exam Centre | Open the Franchise School Search to pick the centre |
| Cmd 03 (F3) | Srch Exam Code | Open the exam code search to pick the examination |
| Cmd 07 (F7) / Enter | Accept | Run the validations; on success end and let the controller submit the job |

### 3.3 Controller behaviour after the screen returns

On 'KA' the controller ends silently. Otherwise it resolves the report job
queue (system option 8228 via MENU16), converts the selections to character
form, submits the batch job "CALL SFC803" with the four values, and displays
the job status for job name SFC803JQ via MSGJOBQ.

## 4. Logical Application Structure

| Component | Responsibility | Inputs | Outputs |
|---|---|---|---|
| SFC802CL controller | Orchestrate: screen, job queue lookup, job submission, status message | Menu entry | Submitted batch job; status message |
| SFC802 screen program | Collect and validate one report request | Selections, key presses | Validated selections + return key |
| SFC802FM display file | Present the selection screen | Program fields | User entries and keys |
| MENU16 options utility | Resolve option 8228 to a job queue name | Option number | Job queue name and option fields |
| MSGJOBQ job status utility | Report the status of a submitted job | Job name | On-screen status message |
| SFC667 school search | Let the user pick a licensee/satellite school | Centre number, location (in/out) | Chosen centre |
| SXM505 exam code search | Let the user pick an examination | Exam code (in/out) | Chosen code |
| DATE10 / DAT507 / SGM525 date utilities | Current date; date format conversion; valid-date check | Date values | Validity flag |
| SFC803 report program (batch) | Build the listing for the selection | Centre, period, exam code, sort code | Printed listing (not staged) |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu opens the controller, which starts the screen program. The screen
loads the header, date and time, resolves the user's internal number, and
displays the selection screen. The user may at any time press Cmd 01 to
cancel (the controller then ends without a job), or Cmd 02 / Cmd 03 to run
the centre or exam code search helpers and bring the result back to the
screen. When the user presses the accept key, the screen validates in order:
centre present, centre exists in the centre master, school authorisation,
period present, period a valid year/month, applications exist for the
centre/period, exam code present, exam code exists in the exam code master,
and exactly one sorting order marked. Any failure shows the message, locks
the relevant field and re-displays. When all pass, the screen returns with
the sorting code and the 'KG' key; the controller resolves the report job
queue from option 8228, submits the SFC803 batch job with the four values,
and displays the job status.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S692 opens controller SFC802CL] --> B[CALL SFC802 with centre, period, code, sort, key]
    B --> C{Cmd 01 pressed}
    C -->|yes| D[Return to menu, no job submitted]
    C -->|no| E[Load screen header, date, time, resolve internal user number]
    E --> F[Display selection screen]
    F --> G{Command key}
    G -->|Cmd 01 F1| D
    G -->|Cmd 02 F2| H[Franchise School Search SFC667]
    H --> I{Centre returned}
    I -->|none| F
    I -->|yes| J[Centre checked in centre master SFCMST]
    J --> F
    G -->|Cmd 03 F3| K[Exam code search SXM505]
    K --> L{Code returned}
    L -->|none| F
    L -->|yes| M[Code checked in exam code master SGMEXML1]
    M --> F
    G -->|Cmd 07 F7 accept| N{Centre entered}
    N -->|no| F
    N -->|yes| O{Centre exists in SFCMST}
    O -->|no| F
    O -->|yes| P{User authorised for school via SFRUAL}
    P -->|no| F
    P -->|yes| Q{Period entered}
    Q -->|no| F
    Q -->|yes| R{Period a valid year/month}
    R -->|no| F
    R -->|yes| S{Applications exist for centre and period in SXMEAPL2}
    S -->|no| F
    S -->|yes| T{Exam code entered and found in SGMEXML1}
    T -->|no| F
    T -->|yes| U{Exactly one sort order selected}
    U -->|no| F
    U -->|yes| V[Set sort code 1, 2 or 3, return key KG]
    V --> W[Controller resumes, resolve job queue from option 8228 via MENU16]
    W --> X[SBMJOB CALL SFC803 with centre, period, code, sort]
    X --> Y[MSGJOBQ reports job status for SFC803JQ]
    Y --> Z[End of run]
```

## 6. Decision Logic

| Decision | Condition | Outcomes |
|---|---|---|
| Return key from screen | 'KA' | Controller ends, no job | 'KG' | Controller submits the job |
| Centre search result | centre number returned | Centre used and checked | none | Description cleared, re-display |
| Centre master check | centre present in SFCMST | Description filled, continue | absent | "Exam centre does not exist, please check." (staged branches inverted, O1) |
| School authorisation | row in SFRUAL for user number + centre | Continue | no row | "You are not authorised to access this school." (staged branches inverted, O1) |
| Period validity | first-of-month date valid per SGM525 | Continue | invalid | "Invalid date keyed in." |
| Application existence | at least one SXMEAPL2 record at centre/period | Continue | none | "No candidate found for this period." (staged branches inverted, O1) |
| Exam code check | code present in SGMEXML1 | Exam number loaded, continue | absent | "Examination Code not found, please check." (staged branches inverted, O1) |
| Sorting selection | exactly one of three options marked | Sort code 1, 2 or 3 | otherwise | "Please select one Report Sorting Order only." |
| Accept gate | accept key pressed | Validation runs | other key | Re-display |

## 7. State Transitions

| State | Event | Next State |
|---|---|---|
| Screen start | Header, date, user number loaded | Selection entry |
| Selection entry | Cmd 02 search completed | Selection entry (centre set) |
| Selection entry | Cmd 03 search completed | Selection entry (code set) |
| Selection entry | Cmd 01 | Ended (no job) |
| Selection entry | Accept with a failed validation | Selection entry (field locked, message shown) |
| Selection entry | Accept with all validations passed | Ended (job submitted, status shown) |

No persisted state changes: the module writes no data file; the only side
effect is the submitted batch job.

## 8. Business Rules


# Lic/Sat Exam Application Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This wiki documents the business rules of the "Lic/Sat Exam Application Listing"
module (menu S692). The module lets an authorised user select a licensee/satellite
exam centre, an examination period and an examination code, validates the
selection against the master files, and then submits a batch report job that
lists the exam candidate applications for that combination, in a user-chosen
sorting order.

Program under documentation: SFC802 (selection screen), driven by the CL
controller SFC802CL. The batch report program SFC803 is named by the controller
but its source is not staged (see Known Gaps).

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

The module sits in the licensee/satellite examination area of the Music School
Administration System. Licensee and satellite centres run examinations for
candidates; candidate applications are kept in an exam application register.
This module produces a listing of those applications for one centre, one
examination period (year/month) and one examination code.

The interactive part is a single selection screen. The user may search the
exam centre through the Franchise School Search helper and search the exam
code through the exam code search helper. After all selections pass
validation, the CL controller submits a batch job that runs the report
program SFC803 on a system-configured job queue, and displays the job status
message for that job.

Important note on the staged source: in the staged copy of SFC802.RPG the
found / not-found handler pairs of every master-file lookup are swapped
relative to the intent shown by the message text (see BR-004, BR-009, BR-010,
BR-013, BR-014 and Known Gaps). The business rules below state the intended
rule first, then the literal staged behaviour where they differ.

## 2. How to Access This Module

- Entry: menu "Lic/Sat Exam Application Listing" (S692), which calls the CL
  controller SFC802CL.
- The controller calls the selection program SFC802 with the centre number,
  examination period, examination code, sorting code and return key.
- There is no access-check call in the controller (no SGM580, no GETUSR).
  Access is enforced by the calling menu and by IBM i object authority, plus
  the in-program school authorisation check of BR-010. This is a deviation
  from the usual family pattern (several sibling CLPs in this area call the
  shared access check).
- Cmd 01 (F1) = Return, Cmd 02 (F2) = Srch Exam Centre, Cmd 03 (F3) = Srch
  Exam Code, Cmd 07 (F7) = Accept, as labelled on the screen.

## 3. User Stories

See the separate document SFC802-User-Stories.md:

1. US-001 -- See the selection screen with date and user header
2. US-002 -- Pick the exam centre by search
3. US-003 -- Pick the examination code by search
4. US-004 -- Enter the examination period
5. US-005 -- Be stopped when a selection is missing or invalid
6. US-006 -- Be stopped when the school is not mine to report on
7. US-007 -- Be told when no candidate applications exist
8. US-008 -- Choose the report sorting order
9. US-009 -- Submit the listing as a background report job
10. US-010 -- Cancel without submitting
11. US-011 -- See the status of the submitted report job

## 4. Business Rules

### BR-001: The controller performs no program-level access check

The controller declares the program name variable with the value 'SFC802' and
auth-related variables, but never calls an access-check program (no SGM580, no
GETUSR). Whichever user profile opens the module can use the screen; the only
in-program gate is the school authorisation check of BR-010.

Source: SFC802CL.CLP lines 4-15, 29-52 -- &PRGNM declared VALUE('SFC802'),
no SGM580/GETUSR call anywhere in the CLP.

### BR-002: The selection screen receives its starting values from the controller

The screen program starts with the centre number, examination period,
examination code, sorting code and return key passed in from the controller
(all initially blank/zero on a fresh menu entry), and passes them back when it
ends. A return key of 'KA' means the user pressed Cmd 01 (F1) and no report
job is to be submitted.

Source: SFC802CL.CLP lines 29-32; SFC802.RPG *ENTRY PLIST (lines 29-34).

### BR-003: Screen header, date and time come from the system control record

At start the program chains the system control file (MENUCTL) with key 1 to
load the screen header lines, gets the full current date with century from the
shared date utility DATE10, and the time of day from the system clock. Both
are shown at the top right of the screen.

Source: SFC802.RPG lines 44, 53-55; SFC802FM.DSPF control-field definitions.

### BR-004: The internal user number is resolved from the menu profile file

The program chains the menu profile file (MENUPRF) with the signed-in user
profile to obtain the internal user number. Intended behaviour: a user present
in the menu profile gets their internal user number; a user not present gets
user number 0 (which then fails the school authorisation check of BR-010
unless the access file happens to contain rows under user number 0).

Literal staged behaviour (defect, see Known Gaps): in the staged source the
zeroing is on the found branch and the copy from the user number field is on
the not-found branch, i.e. exactly reversed.

Source: SFC802.RPG lines 47-49 -- CHAIN MENUPRF by QUSER, indicator 97;
N97 sets user number from the MENUSR field, 97 zeroes the user number.

### BR-005: Cmd 01 (F1) returns without submitting anything

When the user presses Cmd 01, the screen returns to the controller with the
return key 'KA'; the controller ends immediately and submits no job.

Source: SFC802.RPG lines 64-67; SFC802CL.CLP line 32.

### BR-006: Cmd 02 (F2) opens the Franchise School Search to pick the exam centre

When the user presses Cmd 02, the centre field is zeroed and the Franchise
School Search helper (SFC667) is called; it returns the chosen centre number
and its location description. If the search is aborted (no centre returned),
the centre description is cleared and the screen re-displays. Otherwise the
chosen centre is checked against the exam centre master (BR-009) before the
screen re-displays.

Source: SFC802.RPG lines 70-93 -- CALL SFC667 with centre number and location
description; CHAIN SFCMST.

### BR-007: Cmd 03 (F3) opens the exam code search to pick the examination

When the user presses Cmd 03, the exam code search helper (SXM505) is called
and returns the chosen examination code. If the search is aborted (blank code),
the examination description is cleared and the screen re-displays. Otherwise
the code is looked up in the exam code master (SGMEXML1) to fill the exam
number and description shown on the screen.

Literal staged behaviour (defect, see Known Gaps): in the staged source the
fill of the exam number and description sits inside the not-found branch of
the lookup, and the found branch has no action at all; the search helper
source is not staged either.

Source: SFC802.RPG lines 96-111 -- CALL SXM505; CHAIN SGMEXML1 indicator 95,
fill instructions under N95 only.

### BR-008: The exam centre is mandatory

An attempt to proceed with no exam centre is rejected with the message
"Exam centre must not be blank." and the centre field is locked on the
re-displayed screen.

Source: SFC802.RPG lines 115-120 (message 01, lock indicator 21); message
table line 274.

### BR-009: The exam centre must exist in the exam centre master

A centre number not present in the exam centre master (SFCMST) is rejected
with "Exam centre does not exist, please check." and the centre field is
locked. A centre that exists refreshes the description shown next to the
field.

Literal staged behaviour (defect, see Known Gaps): the staged branches are
reversed -- the found branch raises the "does not exist" message and the
not-found branch silently carries over whatever content the master file area
happens to hold.

Source: SFC802.RPG lines 122-132 -- CHAIN SFCMST indicator 99; 99 branch
carries message 02, N99 branch copies SFFRDS.

### BR-010: The user must be authorised for the chosen school

The program checks the licensee user access list (SFRUAL) for a row pairing
the user's internal user number with the chosen centre. Intended behaviour:
no such row means the user is not authorised for that school and the attempt
is rejected with "You are not authorised to access this school."; a matching
row allows processing to continue.

Literal staged behaviour (defect, see Known Gaps): in the staged source the
rejection message sits on the found branch and the not-found branch lets
processing continue -- the reverse of the intended gate.

Source: SFC802.RPG lines 134-140 -- CHAIN SFRUAL by key list (internal user
number, centre) indicator 96; 96 branch carries message 03.

### BR-011: The examination period is mandatory

An attempt to proceed with no examination period is rejected with the message
"Exan period must not be blank." (sic -- the message text as written in
source) and the period field is locked.

Source: SFC802.RPG lines 142-145 (message 04, lock indicator 22); message
table line 277.

### BR-012: The examination period must be a valid year/month

The period is entered as a 6-digit year/month. The program builds the first
day of that month as a date, converts the format with the shared date utility
DAT507, and then validates the date with the shared date check program SGM525.
An invalid month (for example 13) is rejected with "Invalid date keyed in."
and the period field is locked.

Source: SFC802.RPG lines 146-171 -- first-of-month date build, CALL DAT507,
CALL SGM525, ERRFDT check, message 06.

### BR-013: Candidate applications must exist for the chosen centre and period

The program positions to the exam application register (SXMEAPL2) at the
centre/period key and reads: if at least one application exists for that
centre in that period, the selection is accepted; if none exists, the attempt
is rejected with "No candidate found for this period." and the period field
is locked.

Literal staged behaviour (defect, see Known Gaps): the staged read loop sets
the "found" flag on the end-of-file branch and leaves it blank when records
do exist, so as staged the message appears exactly when data exists and the
batch job is submitted exactly when it does not.

Source: SFC802.RPG lines 173-188 -- SETLL/READE SXMEAPL2 by centre/period key
list, indicator 98, FOUND flag, message 05.

### BR-014: The examination code is mandatory and must exist in the exam code master

An attempt to proceed with no examination code is rejected with
"Examination Code must not be blank." (code field locked). A non-blank code
not present in the exam code master (SGMEXML1) is rejected with
"Examination Code not found, please check." (code field locked). A code that
exists loads the exam number used for the batch job.

Literal staged behaviour (defect, see Known Gaps): as staged, the found branch
of the lookup blanks the exam number/description and raises the "not found"
message, while the not-found branch copies over the leftover file content and
lets processing continue.

Source: SFC802.RPG lines 192-211 -- message 07; CHAIN SGMEXML1 indicator 95,
message 08 in the 95 branch.

### BR-015: Exactly one report sorting order must be selected

The screen offers three sorting options, marked as a single-choice radio
group: By Teaching Teacher#, By Examination Grade, By Exam Application#. The
user must pick exactly one; picking none, two, or all three is rejected with
"Please select one Report Sorting Order only." and the offending option line(s)
are highlighted. The chosen option is passed to the batch job as sorting code
1, 2 or 3.

Source: SFC802.RPG lines 215-264 -- five combination checks (message 09,
highlight indicators 24/25/26), SEL set to '1'/'2'/'3'; SFC802FM.DSPF lines
75-89 radio group.

### BR-016: Accept requires the accept key; the report job queue is system-configured

The selection is only submitted when the accept key (Cmd 07 / Enter) is
pressed. The controller then looks up system option 8228 through the shared
menu/options utility MENU16 to obtain the report job queue name, converts the
numeric selections to their character form, and submits the batch job
"CALL SFC803" with the centre, period, examination code and sorting code as
parameters, on that job queue.

Source: SFC802.RPG lines 252-266 (accept gate, sorting code, return key
'KG'); SFC802CL.CLP lines 36-48 -- CHGVAR 8228, CALL MENU16, SBMJOB.

### BR-017: The user is told the report job status

Immediately after submission the controller calls the shared job status
message utility MSGJOBQ with the job name 'SFC803JQ', which reports whether
the batch job was accepted and where it is running.

Source: SFC802CL.CLP line 50 -- CALL MSGJOBQ PARM('SFC803JQ').

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S692 opens controller SFC802CL] --> B[CALL SFC802 with centre, period, code, sort, key]
    B --> C{Cmd 01 pressed}
    C -->|yes| D[Return to menu, no job submitted]
    C -->|no| E[Load screen header, date, time, resolve internal user number]
    E --> F[Display selection screen]
    F --> G{Command key}
    G -->|Cmd 01 F1| D
    G -->|Cmd 02 F2| H[Franchise School Search SFC667]
    H --> I{Centre returned}
    I -->|none| F
    I -->|yes| J[Centre checked in centre master SFCMST]
    J --> F
    G -->|Cmd 03 F3| K[Exam code search SXM505]
    K --> L{Code returned}
    L -->|none| F
    L -->|yes| M[Code checked in exam code master SGMEXML1]
    M --> F
    G -->|Cmd 07 F7 accept| N{Centre entered}
    N -->|no| F
    N -->|yes| O{Centre exists in SFCMST}
    O -->|no| F
    O -->|yes| P{User authorised for school via SFRUAL}
    P -->|no| F
    P -->|yes| Q{Period entered}
    Q -->|no| F
    Q -->|yes| R{Period a valid year/month}
    R -->|no| F
    R -->|yes| S{Applications exist for centre and period in SXMEAPL2}
    S -->|no| F
    S -->|yes| T{Exam code entered and found in SGMEXML1}
    T -->|no| F
    T -->|yes| U{Exactly one sort order selected}
    U -->|no| F
    U -->|yes| V[Set sort code 1, 2 or 3, return key KG]
    V --> W[Controller resumes, resolve job queue from option 8228 via MENU16]
    W --> X[SBMJOB CALL SFC803 with centre, period, code, sort]
    X --> Y[MSGJOBQ reports job status for SFC803JQ]
    Y --> Z[End of run]
```

## 6. Validation Rules

All validations run in the screen program on every accept attempt; a failure
loads the message into the on-screen error line, locks the affected field and
re-displays the screen.

| # | Rule | Failure message (verbatim from source) | Field locked |
|---|---|---|---|
| V1 | Exam centre entered | Exam centre must not be blank. | Exam centre |
| V2 | Exam centre exists in the centre master | Exam centre does not exist, please check. | Exam centre |
| V3 | User authorised for the school | You are not authorised to access this school. | Exam centre |
| V4 | Examination period entered | Exan period must not be blank. | Examination period |
| V5 | Examination period a valid year/month | Invalid date keyed in. | Examination period |
| V6 | Candidate applications exist for centre and period | No candidate found for this period. | Examination period |
| V7 | Examination code entered | Examination Code must not be blank. | Examination code |
| V8 | Examination code exists in the exam code master | Examination Code not found, please check. | Examination code |
| V9 | Exactly one sorting order selected | Please select one Report Sorting Order only. | Sorting order lines highlighted |

## 7. Data Entities

Business names first; the physical file name is in parentheses.

- Exam Centre Master (SFCMST) -- one row per licensee/satellite centre: the
  centre number (key) and the franchisee description used on the screen.
- Exam Code Master (SGMEXML1) -- one row per examination code: the code
  (key), the internal exam number and the examination name/description.
- Exam Application Register (SXMEAPL2) -- the candidate exam applications;
  keyed here by centre number and examination period, which is how the
  existence check and the batch report scope are formed.
- Licensee User Access List (SFRUAL) -- rows pairing an internal user number
  with a centre number the user may work with; used as the school
  authorisation gate.
- Menu Profile (MENUPRF) -- one row per user profile: the internal user
  number and the user's default menu/job settings.
- System Control (MENUCTL) -- the screen header control record (system name
  centred, screen name).
- System Options (OPTIONS) -- system configuration rows; option 8228 holds
  the report job queue name (read indirectly through MENU16).

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SFC802 | SFC802CL | Selection screen (this module) | Available (staged, this module) |
| MENU16 | SFC802CL | Resolve report job queue name from system option 8228 | Available (CTLSRC) |
| SFC803 | SFC802CL (SBMJOB) | Batch listing report for the selection | Not found |
| MSGJOBQ | SFC802CL | Report the status of submitted job SFC803JQ | Available (CTLSRC) |
| DATE10 | SFC802 | Current date with century for the screen | Available (CTLSRC) |
| SFC667 | SFC802 (Cmd 02) | Franchise School Search helper (centre number, location) | Available (staged, SCSRC) |
| SXM505 | SFC802 (Cmd 03) | Exam code search helper (code in/out) | Not found |
| DAT507 | SFC802 | Date format conversion for the period check | Available (CTLSRC) |
| SGM525 | SFC802 | Valid-date check for the period | Available (staged, _SUBPROGRAMS) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC802FM | SFC802 | Selection screen display file | Available (staged, this module) |
| MENUCTL | SFC802 | Screen header (chained with key 1) | Available (CTLSRC); file definition staged |
| MENUPRF | SFC802 | User profile to internal user number | Available (CTLSRC); file definition staged |
| SXMEAPL2 | SFC803 (keyed read in SFC802) | Exam application register (centre/period key) | Not found (DDS not staged) |
| SGMEXML1 | SFC802 | Exam code master | Not found (DDS not staged) |
| SFCMST | SFC802 | Exam centre master | Not found (DDS not staged) |
| SFRUAL | SFC802 | Licensee user access list | Not found (DDS not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | None in program | No SGM580/GETUSR call in SFC802CL; enforced by the calling menu and IBM i object authority (family deviation, BR-001) |
| Report on a school | A row in the licensee user access list (SFRUAL) for the user's internal number and the centre | Staged code is inverted (BR-010); data content of SFRUAL not staged -- effective behaviour Unable to determine from source code. |
| Read the exam application register | IBM i file authority | The register is read only by the selection check and (via the batch job) the report program |

## 10. Error Messages

On-screen messages held in the screen program's message table (item number in
brackets). Text is verbatim from the source, including the "Exan" typo.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Exam centre must not be blank. | Accept with no exam centre |
| 02 | Exam centre does not exist, please check. | Exam centre missing from the centre master |
| 03 | You are not authorised to access this school. | School authorisation check fails |
| 04 | Exan period must not be blank. | Accept with no examination period |
| 05 | No candidate found for this period. | No applications for the centre/period |
| 06 | Invalid date keyed in. | Examination period not a valid year/month |
| 07 | Examination Code must not be blank. | Accept with no examination code |
| 08 | Examination Code not found, please check. | Code missing from the exam code master |
| 09 | Please select one Report Sorting Order only. | No, two, or all three sorting options marked |

## 11. Known Gaps and Business Risks

1. **Swapped found/not-found handlers in the staged source.** Every
   master-file check in the staged SFC802.RPG (centre master twice, exam code
   master twice, school access list, application register read, menu profile
   lookup) has its found and not-found actions exchanged relative to the
   intent shown by the message text and by sibling modules in this family. As
   staged, the screen would reject valid input and accept invalid input.
   Whether this reflects the live program or is a staging artefact: Unable to
   determine from source code.
2. **No controller-level access check.** SFC802CL declares &PRGNM 'SFC802'
   and auth variables but calls no access-check program (matches the batch-9
   finding for sibling enquiry CLPs in this area). Reliance is on the menu,
   object authority and the in-program school check.
3. **Report program SFC803 not staged.** The actual listing layout, contents
   and sorting implementation are Unable to determine from source code.
4. **Search helpers not fully staged.** SXM505 (exam code search) is not
   staged; the F3 fill logic in SFC802 is additionally defective as staged
   (BR-007).
5. **Master file definitions not staged.** SFCMST, SGMEXML1, SXMEAPL2 and
   SFRUAL have no staged DDS; field-level detail beyond what the code
   references is Unable to determine from source code.
6. **Message 04 typo.** "Exan period must not be blank." (sic).
7. **Non-ASCII bytes in the source.** 18 non-ASCII bytes sit in the sequence
   area (columns 2/5) of the staged SFC802.RPG; they carry no logic but make
   the file not pure ASCII.
8. **No commented-out code.** Column 7 contains no '-' lines; there is no
   commented-out code to note.

## 12. Considerations for Modernisation

- Fix or confirm the found/not-found handler inversion before any
  re-implementation; this is the single biggest risk in the staged source.
- Add the standard controller-level access check (SGM580) to SFC802CL so
  authorization is not left to the in-program school check alone.
- Replace the GOTO/TAG screen loop with a structured loop and move the
  validation into one routine; the five sort-order combination checks collapse
  to a single "count of marked options equals 1" test.
- Standardise the report submission (job queue option lookup, SBMJOB, status
  message) on a shared batch-print utility so the queue option number is not
  hard-coded per module.
- Correct the "Exan" message text and normalise the source file to pure
  ASCII.

## 9. User Stories

# Lic/Sat Exam Application Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

User stories for the "Lic/Sat Exam Application Listing" module (menu S692),
program SFC802 with controller SFC802CL. Every story is traceable to the
staged source listed in the metadata below.

## Metadata

| Item | Value |
|---|---|
| Module | S692 -- Lic/Sat Exam Application Listing |
| Primary Program | SFC802 (selection screen, RPG) |
| Controller | SFC802CL (CL) |
| Menu | Lic/Sat Exam Application Listing |
| Access Level | No in-program access check (no SGM580/GETUSR call in the controller); menu and IBM i object authority plus the in-program school authorisation check |
| Source Files | SFC802CL.CLP (53 lines), SFC802.RPG (282 lines), SFC802FM.DSPF (89 lines) |
| Batch report program | SFC803 (named by SBMJOB; source not staged) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Opening the selection screen | US-001 |
| Epic 2: Choosing the selection criteria | US-002, US-003, US-004 |
| Epic 3: Validation and authorisation | US-005, US-006, US-007 |
| Epic 4: Sorting order and accepting | US-008, US-009, US-010 |
| Epic 5: Report job feedback | US-011 |

## How to Access This Module

Select "Lic/Sat Exam Application Listing" from the menu. The controller
calls the selection screen. The screen shows the exam centre, examination
period (YYYYMM) and examination code fields, the description fields filled
by the search helpers, and a single-choice sorting order group. Cmd 01 =
Return, Cmd 02 = Srch Exam Centre, Cmd 03 = Srch Exam Code, Cmd 07 = Accept.

## Epic 1: Opening the selection screen

### US-001 | See the selection screen with date and user header

As a user preparing a licensee/satellite exam application listing, I want to
see the selection screen with the current date and time and the standard
system screen header, so that I know where I am and can start entering
criteria.

Acceptance criteria:
- The screen opens with the title lines from the system control record and
  the screen name, and the current date with century and time of day at the
  top right. (SFC802.RPG: CHAIN MENUCTL key 1; CALL DATE10; TIME.)
- The exam centre, examination period and examination code fields start
  empty, and the sorting order group shows no option marked. (SFC802FM.DSPF
  record SCRN1.)
- The command key legend shows Cmd 01 = Return, Cmd 02 = Srch Exam Centre,
  Cmd 03 = Srch Exam Code, Cmd 07 = Accept. (SFC802FM.DSPF literals.)
- The program resolves my internal user number from the menu profile file at
  start. (SFC802.RPG: CHAIN MENUPRF by user profile.)

## Epic 2: Choosing the selection criteria

### US-002 | Pick the exam centre by search

As a user, I want to pick the exam centre through the Franchise School
Search, so that I do not have to remember centre numbers.

Acceptance criteria:
- Pressing Cmd 02 opens the Franchise School Search; choosing a school puts
  its centre number in the exam centre field. (SFC802.RPG: CALL SFC667.)
- Aborting the search leaves the screen with a blank centre description and
  no error. (SFC802.RPG: zero-centre branch.)
- A centre the search returns is verified against the exam centre master
  before the screen re-displays; an unknown centre is stopped with
  "Exam centre does not exist, please check." (SFC802.RPG: CHAIN SFCMST;
  note the staged branch inversion, see Known Gaps.)

### US-003 | Pick the examination code by search

As a user, I want to pick the examination code through the exam code search,
so that I can see the examination description next to the code.

Acceptance criteria:
- Pressing Cmd 03 opens the exam code search; choosing an exam code puts the
  code in the examination code field. (SFC802.RPG: CALL SXM505.)
- Aborting the search clears the examination description and re-displays the
  screen without error. (SFC802.RPG: blank-code branch.)
- A chosen code is looked up in the exam code master and its internal exam
  number and description are used for the listing. (SFC802.RPG: CHAIN
  SGMEXML1; note the staged branch inversion, see Known Gaps.)

### US-004 | Enter the examination period

As a user, I want to enter the examination period as a year/month, so that
the listing is scoped to one exam cycle.

Acceptance criteria:
- The period field accepts a 6-digit year/month and shows a ( YYYYMM ) hint
  beside it. (SFC802FM.DSPF: period field, literal.)
- A valid period builds the first day of the month, which is date-checked
  before accept is allowed to pass. (SFC802.RPG: first-of-month build,
  CALL DAT507, CALL SGM525.)

## Epic 3: Validation and authorisation

### US-005 | Be stopped when a selection is missing or invalid

As a user, I want a clear on-screen message when something I need is missing
or wrong, so that I do not submit a bad listing request.

Acceptance criteria:
- No exam centre: "Exam centre must not be blank." and the centre field is
  locked. (message 01, indicator 21)
- No examination period: "Exan period must not be blank." (sic) and the
  period field is locked. (message 04, indicator 22)
- Not a valid year/month: "Invalid date keyed in." and the period field is
  locked. (message 06, indicator 22)
- No examination code: "Examination Code must not be blank." and the code
  field is locked. (message 07, indicator 23)
- Code not in the exam code master: "Examination Code not found, please
  check." and the code field is locked. (message 08, indicator 23)
- Each failure re-displays the screen with my other entries still there.
  (GOTO START pattern)

### US-006 | Be stopped when the school is not mine to report on

As a user, I want to be able to list applications only for schools I am
authorised for, so that I do not pull other schools' candidate data.

Acceptance criteria:
- The program checks the licensee user access list for a row pairing my
  internal user number with the chosen centre. (SFC802.RPG: CHAIN SFRUAL by
  key list user number + centre.)
- When the check fails I get "You are not authorised to access this school."
  and the centre field is locked. (message 03, indicator 21)
- Note: in the staged source this gate's branches are inverted (see Known
  Gaps); the effective live behaviour is Unable to determine from source
  code.

### US-007 | Be told when no candidate applications exist

As a user, I want to know when the chosen centre and period have no exam
applications, so that I do not submit a listing that will print nothing.

Acceptance criteria:
- The program checks the exam application register for at least one
  application under the centre/period key. (SFC802.RPG: SETLL/READE
  SXMEAPL2 by centre/period key list.)
- With none present I get "No candidate found for this period." and the
  period field is locked. (message 05, indicator 22)
- Note: in the staged source this check's found/not-found handling is
  inverted (see Known Gaps); the effective live behaviour is Unable to
  determine from source code.

## Epic 4: Sorting order and accepting

### US-008 | Choose the report sorting order

As a user, I want to choose how the listing is sorted, so that I can find
candidates the way I need them.

Acceptance criteria:
- Exactly one of the three options can be active: By Teaching Teacher#, By
  Examination Grade, By Exam Application#. (SFC802FM.DSPF radio group,
  indicators 24/25/26.)
- Marking none, two, or all three gives "Please select one Report Sorting
  Order only." with the offending option line(s) highlighted. (message 09.)
- The chosen option is carried to the report job as sort code 1 (teacher
  number), 2 (examination grade) or 3 (application number). (SFC802.RPG:
  SEL set to '1'/'2'/'3'.)

### US-009 | Submit the listing as a background report job

As a user, I want the listing to run as a background job after I confirm, so
that the screen is not tied up while the report is built.

Acceptance criteria:
- Submission happens only when all validations pass and the accept key
  (Cmd 07 / Enter) is pressed. (SFC802.RPG accept gate.)
- The controller resolves the report job queue from system option 8228
  through the shared options utility and submits "CALL SFC803" with the
  centre, period, examination code and sorting code. (SFC802CL.CLP: CALL
  MENU16, SBMJOB.)
- The selection values are converted to character form before submission.
  (SFC802CL.CLP CHGVAR conversions.)

### US-010 | Cancel without submitting

As a user, I want to leave the screen without submitting a report, so that I
can abandon a request that is no longer needed.

Acceptance criteria:
- Pressing Cmd 01 (F1) at any time returns to the menu; no job is submitted
  and no message is raised. (SFC802.RPG: return key 'KA'; SFC802CL.CLP:
  KEY1 'KA' end branch.)

## Epic 5: Report job feedback

### US-011 | See the status of the submitted report job

As a user, I want confirmation of what happened to my report job, so that I
know it was accepted and where to find the output.

Acceptance criteria:
- Immediately after submission the controller displays the job status message
  for job name SFC803JQ via the shared job status utility. (SFC802CL.CLP:
  CALL MSGJOBQ PARM('SFC803JQ').)

## Known Gaps and Business Risks

- The staged SFC802.RPG has its found/not-found handlers swapped in every
  master-file check (centre master, exam code master, school access list,
  application register, menu profile). The intended rules are documented
  above; whether the live program behaves as staged or as intended: Unable
  to determine from source code.
- The report program SFC803, the exam code search SXM505 and the DDS for
  SFCMST / SGMEXML1 / SXMEAPL2 / SFRUAL are not staged; anything depending
  on them (report layout, search behaviour, field-level master detail) is
  Unable to determine from source code.
- No in-program access check in the controller (family deviation); see the
  Business Rules Wiki section 9.

## Considerations for Modernisation

- One-screen selection with a single "validate and submit" action instead of
  the GOTO/TAG loop; structured validation returning all failures at once.
- Standard access check in the controller and a shared batch submission
  utility (queue option, SBMJOB, status message) instead of per-module
  hard-coding.
- Online status for the report job instead of a one-shot message.

## 9A. Embedded ERD (Business View)

# Lic/Sat Exam Application Listing
## Entity Relationship Diagram (Business View)
> **Module:** Lic/Sat Exam Application Listing (SFC802CL / SFC802)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SFC802FM, MENUCTL, MENUPRF, SXMEAPL2, SGMEXML1, SFCMST, SFRUAL, OPTIONS
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026
---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Centre Master | SFCMST | Centre number | Validates the chosen exam centre; supplies the franchisee description |
| Exam Code Master | SGMEXML1 | Examination code | Validates the examination code; supplies exam number and description |
| Exam Application Register | SXMEAPL2 | Centre number + examination period | Source of the listing; existence check before submission |
| Licensee User Access List | SFRUAL | Internal user number + centre number | School authorisation gate for the signed-in user |
| Menu Profile | MENUPRF | User profile name | Resolves the signed-in user to the internal user number |
| System Control | MENUCTL | Control key (1) | Screen header (system name centred, screen name) |
| System Options | OPTIONS | Option number | Option 8228 holds the report job queue name (via MENU16) |

The selection screen display file (SFC802FM) is a user interface object, not
a data entity; it is covered in the Functional Specification.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CENTRE_MASTER ||--o{ EXAM_APPLICATION : "hosts applications per period"
    EXAM_CODE_MASTER ||--o{ EXAM_APPLICATION : "grouped by in report"
    MENU_PROFILE ||--o{ LICENSEE_USER_ACCESS : "internal user number"
    EXAM_CENTRE_MASTER ||--o{ LICENSEE_USER_ACCESS : "centre entitlement"

    EXAM_CENTRE_MASTER {
        numeric CentreNumber PK
        string FranchiseeDescription
    }
    EXAM_CODE_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExaminationName
    }
    EXAM_APPLICATION {
        numeric CentreNumber FK
        numeric ExamPeriod FK
    }
    LICENSEE_USER_ACCESS {
        numeric InternalUserNumber FK
        numeric CentreNumber FK
    }
    MENU_PROFILE {
        string UserProfile PK
        numeric InternalUserNumber
        string DefaultMenu
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenName
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        string JobQueueName
    }
```

## 3. Entity Definitions

### 3.1 Exam Centre Master (SFCMST)

The licensee/satellite centre master. The DDS is not staged; only the fields
referenced by this module are known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Centre number | 3-digit numeric (key, as used by the screen) | Identifies a licensee/satellite exam centre |
| SFFRDS | Character text | Franchisee description shown next to the centre field |
| other fields | Unable to determine from source code. | DDS not staged |

### 3.2 Exam Code Master (SGMEXML1)

The examination code master. The DDS is not staged; only the fields
referenced by this module are known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Examination code | 8-character (key, as used by the screen) | Identifies an examination |
| SXMNUM | 6-digit numeric (as passed to the report job) | Internal examination number |
| SXMNAM | Character text (40-character display) | Examination name/description shown on the screen |
| other fields | Unable to determine from source code. | DDS not staged |

### 3.3 Exam Application Register (SXMEAPL2)

The candidate exam applications for licensee/satellite centres. The DDS is
not staged; only the key structure referenced by this module is known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Centre number | numeric (key part 1) | The exam centre the application belongs to |
| Examination period | 6-digit year/month (key part 2) | The exam cycle the application belongs to |
| other fields | Unable to determine from source code. | DDS not staged; contents are consumed by the report program SFC803 (not staged) |

### 3.4 Licensee User Access List (SFRUAL)

Rows pairing an internal user number with a centre number. The DDS is not
staged; only the key structure referenced by this module is known.

| Field | Type (as used) | Business meaning |
|---|---|---|
| Internal user number | numeric (key part 1) | The user the entitlement belongs to |
| Centre number | numeric (key part 2) | The centre the user is entitled to work with |
| other fields | Unable to determine from source code. | DDS not staged |

### 3.5 Menu Profile (MENUPRF)

One row per user profile; maps the signed-in user to the internal user
number. File definition staged (MENUPRF.pf).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10A, key, UNIQUE | User profile name |
| MENDEF | 6A | Default menu |
| MENJBD | 10A | Default job description |
| MENPRQ | 10A | Override output queue |
| MENUJQ | 10A | User override job queue |
| MENCMP | 3S 0 | Default G/L company |
| MENUSR | 5 0 | Internal user number (used by this module) |

### 3.6 System Control (MENUCTL)

Screen header control record. File definition staged (MENUCTL.pf).

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40A | System name |
| CTLCTR | 40A | System name centred (shown on the screen) |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name (shown on the screen) |
| CTLUS1 - CTLUS5 | 10A each | Fastpath users 01-05 (not used by this module) |

### 3.7 System Options (OPTIONS)

System configuration rows. The DDS is not staged; the structure below is as
seen through the shared options utility MENU16, which chains the file by
option number.

| Field | Type (as used by MENU16) | Business meaning |
|---|---|---|
| Option number | 4-digit numeric (key, as used) | Identifies the system option (8228 for this module) |
| Description | 60A | Option description |
| Type | 1A | Option type flag |
| Value | 10 3 numeric | Option value |
| Edited flag | 1A | Whether the value is edit-processed |
| Job queue name | 10A | The job queue name returned to the caller (used for the report job) |

## 4. Relationship Descriptions

- Exam Centre Master to Exam Application Register: applications are held per
  centre and per examination period; the module positions to the register at
  the centre/period key to check that at least one application exists before
  submitting the report. (SFC802.RPG key list on centre number + period.)
- Exam Code Master to Exam Application Register: the module selects an
  examination code and passes it to the report job, which lists applications
  for that examination. The register's own examination-code field is not
  provable from staged source (DDS not staged); the relationship is shown
  from the module's selection logic.
- Menu Profile to Licensee User Access List: the user's internal user number
  (from the menu profile row) is the first key part of the access list row,
  linking the signed-in user to the centres they may work with.
- Exam Centre Master to Licensee User Access List: the centre number in an
  access row must be a real centre; the access row grants the user the right
  to report on that centre.

## 5. Key Design Notes

- The selection screen only reads these files; no entity is written by this
  module. The batch report (SFC803) reads the application register on the
  job queue resolved from system option 8228.
- The authorisation chain is two steps: user profile to internal user number
  (Menu Profile), then user number + centre to entitlement (Licensee User
  Access List). A user with no menu profile row gets user number 0, which
  normally has no entitlement rows.
- The existence check on the application register is a scoping guard, not a
  data-quality check: it stops the user submitting a report that would have
  no rows.

## 6. Known Gaps and Migration Notes

- SFCMST, SGMEXML1, SXMEAPL2, SFRUAL and OPTIONS have no staged DDS; field
  lists above are limited to what the staged programs reference.
- The report program SFC803 is not staged; how it consumes the application
  register and the exam code is Unable to determine from source code.
- The staged SFC802.RPG has found/not-found handlers swapped in its master
  checks (see the Business Rules Wiki, Known Gaps); the ERD reflects the
  intended design, not the literal staged control flow.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in this document, section 2) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 documentation for module S692 |

## 10. Validation Rules

All validations run in the screen program on every accept attempt; a failure
loads the message into the error line, locks the affected field and
re-displays the screen. Message text is verbatim from the source (including
the "Exan" typo in message 04).

| # | Rule | Failure message (verbatim) | Field locked |
|---|---|---|---|
| V1 | Exam centre entered | Exam centre must not be blank. | Exam centre |
| V2 | Exam centre exists in the centre master | Exam centre does not exist, please check. | Exam centre |
| V3 | User authorised for the school | You are not authorised to access this school. | Exam centre |
| V4 | Examination period entered | Exan period must not be blank. | Examination period |
| V5 | Examination period a valid year/month | Invalid date keyed in. | Examination period |
| V6 | Candidate applications exist for centre and period | No candidate found for this period. | Examination period |
| V7 | Examination code entered | Examination Code must not be blank. | Examination code |
| V8 | Examination code exists in the exam code master | Examination Code not found, please check. | Examination code |
| V9 | Exactly one sorting order selected | Please select one Report Sorting Order only. | Sorting order lines highlighted |

Note: in the staged source the branches of V2, V3, V6 and V8 are inverted
relative to this table (observation O1); the table states the intended
behaviour.

## 11. Business Objects

| Business Object | Realisation in this module |
|---|---|
| Report request | The validated set of centre number, examination period, examination code and sorting code passed to the batch job |
| Exam centre | Row of the centre master (SFCMST) |
| Examination | Row of the exam code master (SGMEXML1) |
| Candidate exam application | Row of the exam application register (SXMEAPL2); listed by the batch report |
| School entitlement | Row of the licensee user access list (SFRUAL) for user number + centre |
| Report job queue | Value of system option 8228 via MENU16 |

## 12. Database Analysis

### 12.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CENTRE_MASTER ||--o{ EXAM_APPLICATION : "hosts applications per period"
    EXAM_CODE_MASTER ||--o{ EXAM_APPLICATION : "grouped by in report"
    MENU_PROFILE ||--o{ LICENSEE_USER_ACCESS : "internal user number"
    EXAM_CENTRE_MASTER ||--o{ LICENSEE_USER_ACCESS : "centre entitlement"

    EXAM_CENTRE_MASTER {
        numeric CentreNumber PK
        string FranchiseeDescription
    }
    EXAM_CODE_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExaminationName
    }
    EXAM_APPLICATION {
        numeric CentreNumber FK
        numeric ExamPeriod FK
    }
    LICENSEE_USER_ACCESS {
        numeric InternalUserNumber FK
        numeric CentreNumber FK
    }
    MENU_PROFILE {
        string UserProfile PK
        numeric InternalUserNumber
        string DefaultMenu
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenName
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        string JobQueueName
    }
```

### 12.2 File-by-file analysis

| File | Access in this module | Notes |
|---|---|---|
| SFC802FM | Workstation display | Record SCRN1, 24 x 80 |
| MENUCTL | CHAIN, key 1, once at start | Screen header fields |
| MENUPRF | CHAIN by signed-in user profile, once at start | Internal user number (file definition staged) |
| SXMEAPL2 | SETLL/READE by centre + period key list | Existence check; also the report's data source in the batch job |
| SGMEXML1 | CHAIN by exam code (twice: Cmd 03 and accept) | Exam number and description |
| SFCMST | CHAIN by centre (twice: Cmd 02 and accept) | Franchisee description |
| SFRUAL | CHAIN by key list (user number + centre), once per accept | School authorisation |
| OPTIONS | CHAIN by option number inside MENU16 | Option 8228 = report job queue name |

Full entity field detail: see section 9A (Embedded ERD).

## 13. Data Flow

| Step | Data | From | To |
|---|---|---|---|
| 1 | Centre, period, code, sort, key (initially blank) | Menu/controller | SFC802 |
| 2 | Screen header | MENUCTL (key 1) | Screen |
| 3 | Internal user number | MENUPRF | In-program check |
| 4 | Current date, time | DATE10 / system clock | Screen |
| 5 | Chosen centre + location | SFC667 search | Screen fields |
| 6 | Chosen exam code | SXM505 search | Screen fields |
| 7 | Centre description | SFCMST | Screen field |
| 8 | Exam number + description | SGMEXML1 | Screen fields |
| 9 | Authorisation result | SFRUAL | Pass/fail |
| 10 | Application-exists result | SXMEAPL2 | Pass/fail |
| 11 | Validated selections + key 'KG' | SFC802 | Controller |
| 12 | Job queue name | OPTIONS (option 8228) via MENU16 | SBMJOB |
| 13 | Centre, period, code, sort (character) | Controller | SFC803 (batch) |
| 14 | Job status message | MSGJOBQ | User screen |

## 14. User Interface Analysis

Screen SCRN1 (24 lines x 80 columns, message area row 24):

| Row | Element | Field / content | Edit/display |
|---|---|---|---|
| 1 | Program id | 'SFC802' (literal) | display |
| 1 | System name centred | Screen header, left part | display (MENUCTL) |
| 1 | Screen title | 'Lic/Sat Exam Application Candidates- s List' (literal, split across two DDS lines) | display |
| 2 | Screen header right | Screen name | display (MENUCTL) |
| 2 | Date | Current date with century (format with month/day/year blanks) | display |
| 2 | Time | Time of day | display |
| 6 | Exam Centre.......: | 3-digit numeric centre (zero-decimal edited); locked on failure | input (indicator 21) |
| 6 | Centre description | Franchisee description | display |
| 8 | Examination Period: | 6-digit year/month (zero-decimal edited); ( YYYYMM ) hint at col 34; locked on failure | input (indicator 22) |
| 10 | Examination Code..: | 8-character code; locked on failure | input (indicator 23) |
| 10 | Examination description | Examination name | display |
| 13 | Report Sorting Order (heading) | underlined group label | display |
| 14 | By Teaching Teacher# | option 1 (highlighted when flagged, indicator 24) | single choice |
| 15 | By Examination Grade | option 2 (highlighted when flagged, indicator 25) | single choice |
| 16 | By Exam Application# | option 3 (highlighted when flagged, indicator 26) | single choice |
| 19 | Error line | 60-character message | display |
| 22-23 | Command legend | Cmd 01 = Return; Cmd 02 = Srch Exam Centre; Cmd 03 = Srch Exam Code; Cmd 07 = Accept | display |

Control keys: F1-F3 (return / centre search / code search), F7 accept,
Enter accept; the display file also defines rollup (88) and rolldown (89)
keys that the program does not act on (indicator 89 is reused as a chain
result indicator, observation O6). A print control keyword is present on the
record.

## 15. Reports

The module's output report is produced by the batch program SFC803, which is
not staged. From the controller call, the report receives: exam centre
(3-character), examination period (6-character), examination code (6-character)
and sorting code (1-character: 1 = by teaching teacher number, 2 = by
examination grade, 3 = by exam application number). The report runs on the
job queue resolved from system option 8228, under the job name pattern used
by the status check 'SFC803JQ'. The report layout, selected fields and
printer file are Unable to determine from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Interface | Purpose | Availability |
|---|---|---|---|---|
| SFC802CL | SFC802 | PARM(centre 3 0, period 6 0, exam number 6 0, sort 1, key 2) -- in/out | Selection screen | Available (this module) |
| SFC802CL | MENU16 | PARM(option number 4 0, desc 60, type 1, value 10 3, edited 1, job queue 10) -- out | Resolve option 8228 to job queue name | Available (CTLSRC) |
| SFC802CL | SFC803 (SBMJOB) | PARM(centre char 3, period char 6, code char 6, sort char 1) | Batch listing report | Not found |
| SFC802CL | MSGJOBQ | PARM(job name 'SFC803JQ') | Job status message | Available (CTLSRC) |
| SFC802 | DATE10 | PARM(date with century 8) -- out | Current date | Available (CTLSRC) |
| SFC802 | SFC667 | PARM(centre 3, location 30) -- in/out | Franchise School Search | Available (staged, SCSRC) |
| SFC802 | SXM505 | PARM(exam code 8) -- in/out | Exam code search | Not found |
| SFC802 | DAT507 | PARM(in date, in format, out format, out date) | Date format conversion | Available (CTLSRC) |
| SFC802 | SGM525 | PARM(date, error flag 1) -- out | Valid-date check | Available (staged, _SUBPROGRAMS) |

### 16.2 Display Files

| Display File | Record | Used By |
|---|---|---|
| SFC802FM | SCRN1 | SFC802 |

## 17. Error Handling

- On-screen errors: a 60-character message area at row 15/24 of the screen.
  Each failed validation loads one of the nine message-table strings, locks
  the relevant input field (centre / period / code) or highlights the
  sorting options, and re-displays the screen with prior entries intact.
- Program errors: the screen program uses the standard error message control
  area; unhandled errors surface as the IBM i message. The controller has no
  explicit error handling for the submission; a failed SBMJOB would surface
  as a job message.
- The batch job itself has no error path visible from staged source (SFC803
  not staged).

## 18. Security

| Aspect | Finding |
|---|---|
| Controller access check | None. No SGM580/GETUSR call; &PRGNM declared 'SFC802' but never used; &ASUSR, &USRLVL, &CANCOD declared but unused. Family deviation; access relies on the calling menu and IBM i object authority. |
| In-program gate | School authorisation: the licensee user access list row for the user's internal number + centre (staged branches inverted, O1; effective behaviour Unable to determine from source code.) |
| User number resolution | Menu profile row for the signed-in user profile; users without a row get user number 0 (staged branches inverted, O1). |
| File authority | IBM i object/file authority governs read access to the six physical files. |
| Batch job | Submitted to a system-configured queue (option 8228); no job-level checks visible in staged source. |

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu entry S692 Lic/Sat Exam Application Listing] --> CLP[SFC802CL]
    CLP --> RPG[SFC802 selection screen]
    CLP --> MENU16[MENU16 options utility]
    CLP -.SBMJOB.-> B803[SFC803 batch report - Not found]
    CLP --> MSGJOBQ[MSGJOBQ job status utility]
    RPG --> S667[SFC667 Franchise School Search]
    RPG --> S505[SXM505 exam code search - Not found]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S525[SGM525]
```

| Level | Program | Called By |
|---|---|---|
| 1 | SFC802CL | Menu S692 |
| 2 | SFC802, MENU16, MSGJOBQ, SFC803 (batch) | SFC802CL |
| 3 | SFC667, SXM505, DATE10, DAT507, SGM525 | SFC802 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SFC802CL controller] --> RPG[SFC802 selection screen]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job status message]
    CLP -.SBMJOB.-> B803[SFC803 batch report - Not found]
    RPG --> DSPF[SFC802FM display file]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S525[SGM525 date check]
    RPG --> S667[SFC667 school search]
    RPG --> S505[SXM505 exam code search - Not found]
    RPG --> MF1[MENUCTL]
    RPG --> MF2[MENUPRF]
    RPG --> MF3[SXMEAPL2]
    RPG --> MF4[SGMEXML1]
    RPG --> MF5[SFCMST]
    RPG --> MF6[SFRUAL]
    MENU16 --> MF7[OPTIONS]
```

## 21. Logical Architecture

Interactive layer: one screen (SFC802/SFC802FM) driven by the controller
(SFC802CL). Master data layer: centre master, exam code master, application
register, access list, menu profile, system control. Configuration layer:
system options (report job queue). Batch layer: the SFC803 report job on the
configured queue. The module is read-only against all data files; its only
side effect is the submitted job.

## 22. Diagram Index

| Figure | Title | Section | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency Diagram | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Program Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.1 / 9A | diagrams/fig4_erd.jpg |

All figures are provided as mermaid source in this document; image rendering
is to be done separately.

## 23. Technical Observations

### 23.1 Code Complexity

The screen program is a single 282-line GOTO/TAG loop around one screen
record. Indicators in use: 21-23 (field locks), 24-26 (sorting option
highlights, multi-indicator SETON lists such as '242526'), 89/95/96/97/98/99
(chain/read result indicators), and the command keys (KA, KB, KC, KG). The
nine sort/blank combinations for the sorting group are handled by five
explicit IF blocks instead of a count test. The period check builds an
intermediate first-of-month date through a character overlay (TEMDD over
TEMDAT) and two format conversions before calling the date check.

### 23.2 Notable Patterns

- O1 (headline defect, staged source): the found/not-found handler branches
  are swapped in every master-file check -- SFCMST (both occurrences),
  SGMEXML1 (both occurrences), SFRUAL, the SXMEAPL2 existence read, and the
  MENUPRF user-number resolution. As staged, valid input raises the
  "not found / must not be blank / not authorised" messages and invalid
  input silently proceeds (carrying whatever the file area happens to hold).
  The message texts, the lock indicators and the sibling modules' consistent
  use of the same files show the intended direction; whether the live
  program matches the staged text: Unable to determine from source code.
- O2: the Cmd 03 (exam code search) handler updates the exam number and
  description only inside the not-found branch; the found branch has no
  action, so as staged a successful search would not fill the display
  fields.
- O3: the controller declares the program name 'SFC802' and the auth
  variables but performs no access check; sibling CLPs in this family
  typically call the shared access check.
- O4: the second SETLL/read of the application register (the read after the
  first read in the existence check) is never gated: its result indicator is
  not tested, so it is a dead continuation.
- O5: the CHAIN of the system control file uses the literal key '1' (family
  pattern shared by many staged screens).
- O6: the display file defines rollup (88) and rolldown (89) keys, but the
  program never acts on indicator 88 and reuses indicator 89 as a chain
  result indicator; the rollup/rolldown keys therefore have no effect.
- O7: the batch submission uses the family pattern option-8228 job queue via
  MENU16, SBMJOB, then MSGJOBQ with the job name 'SFC803JQ'.

### 23.3 Missing Documentation

- SFC803 (report program) and its printer file are not staged; report
  layout, contents and sort implementation are undocumented here.
- SXM505 (exam code search) is not staged.
- No staged DDS for SFCMST, SGMEXML1, SXMEAPL2, SFRUAL or OPTIONS.
- The CLP carries no header comments beyond the standard banner block.

### 23.4 Commented-out / removed code

Column 7 contains no '-' lines: there is no commented-out code in
SFC802.RPG. The 57 column-7 '*' lines are comment lines only. Separately,
the staged file contains 18 non-ASCII bytes in the sequence area (column 5
on 16 lines, column 2 on 2 lines); they carry no logic, but the file is not
pure ASCII.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability | Role |
|---|---|---|---|
| MENUCTL | PF | Available (CTLSRC); file definition staged | Screen header (chain key 1) |
| MENUPRF | PF | Available (CTLSRC); file definition staged | User profile to internal user number |
| SXMEAPL2 | PF | Not found (DDS not staged) | Exam application register (centre/period key) |
| SGMEXML1 | PF | Not found (DDS not staged) | Exam code master |
| SFCMST | PF | Not found (DDS not staged) | Exam centre master |
| SFRUAL | PF | Not found (DDS not staged) | Licensee user access list |
| OPTIONS | PF | Not found (DDS not staged; accessed via MENU16) | System option 8228 = report job queue name |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SFC802CL | Available (staged, this module) | Controller |
| SFC802 | Available (staged, this module) | Selection screen |
| SFC803 | Not found | Batch listing report (SBMJOB target) |
| MENU16 | Available (CTLSRC) | Option 8228 job queue lookup |
| MSGJOBQ | Available (CTLSRC) | Job status message for SFC803JQ |
| DATE10 | Available (CTLSRC) | Current date with century |
| DAT507 | Available (CTLSRC) | Date format conversion |
| SGM525 | Available (staged, _SUBPROGRAMS) | Valid-date check |
| SFC667 | Available (staged, SCSRC) | Franchise School Search (Cmd 02) |
| SXM505 | Not found | Exam code search (Cmd 03) |

### A.3 Display Files

| File | Availability | Role |
|---|---|---|
| SFC802FM | Available (staged, this module) | Selection screen |

### A.4 Printer Files

None staged with this module. The printer file used by the report program
SFC803 is Unable to determine from source code (SFC803 not staged).

### A.5 Summary

| Category | Total | Available | Not found |
|---|---|---|---|
| Database files | 7 | 2 | 5 |
| Programs | 10 | 8 | 2 |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SFC802CL.CLP | 53 | 01_SOURCE_FILE\SFC802CL_LicSat_Exam_Application_Listing\SFC802CL.CLP |
| SFC802.RPG | 282 | 01_SOURCE_FILE\SFC802CL_LicSat_Exam_Application_Listing\SFC802.RPG |
| SFC802FM.DSPF | 89 | 01_SOURCE_FILE\SFC802CL_LicSat_Exam_Application_Listing\SFC802FM.DSPF |

Full text of each file is in the staged source folder listed above.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) |

## Appendix D: Program Call Matrix

| Calling File | Call Target | Purpose | Staged? |
|---|---|---|---|
| SFC802CL.CLP | SFC802 | Selection screen | Yes (this module) |
| SFC802CL.CLP | MENU16 | Resolve report job queue (option 8228) | Yes (CTLSRC) |
| SFC802CL.CLP | SFC803 (via SBMJOB) | Batch listing report | No |
| SFC802CL.CLP | MSGJOBQ | Job status message | Yes (CTLSRC) |
| SFC802.RPG | DATE10 | Current date | Yes (CTLSRC) |
| SFC802.RPG | SFC667 | Franchise School Search | Yes (SCSRC) |
| SFC802.RPG | SXM505 | Exam code search | No |
| SFC802.RPG | DAT507 | Date format conversion | Yes (CTLSRC) |
| SFC802.RPG | SGM525 | Valid-date check | Yes (_SUBPROGRAMS) |

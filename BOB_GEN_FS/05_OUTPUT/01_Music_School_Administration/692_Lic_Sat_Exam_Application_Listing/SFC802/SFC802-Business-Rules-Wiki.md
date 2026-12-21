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

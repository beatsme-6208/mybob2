# Studio Charge Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This Business Rules Wiki (Business View) documents the module **Studio Charge Listing**
(module S720, called program SRM511CL / main program SRM511) of the Yamaha Music (Asia)
Music School Administration System running on the AS/400 (IBM i). It is written in plain
business language for business owners and functional analysts.

The module is a print-request procedure with two halves. The interactive half is a
selection screen: the user picks a school (or leaves the school number blank for "All
Schools"), optionally sets a status flag, and the program validates the selection (school
exists in the store table; the user is authorised for that school; status flag is blank or
'A'). The controller half submits the actual listing as a batch job: once the user confirms,
the controller resolves a job queue, submits program SRM512 as job SRM512 with the
selection parameters, and notifies the job queue. The batch engine SRM512 is NOT staged, so
what the printed listing contains is: Unable to determine from source code.

Document standard: Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md).
Source of truth: staged source folder 01_SOURCE_FILE/SRM511_Studio_Charge_Listing
(SRM511CL.CLP 75 lines, SRM511.RPG 101 lines, SRM511FM.DSPF -- STUB ONLY, see Known Gaps).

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

Purpose: allow an authorised school user to request a studio charge listing for a chosen
school (or for all schools) and to have the listing produced as a batch job, so that the
charge report can be printed without tying up the user's session.

| Program | Type | Purpose |
|---|---|---|
| SRM511CL | CLP (controller) | Derives the invoking user, runs the school-user authority check (SGM580), shows the selection screen (SRM511), and on confirmation resolves the job queue and submits batch job SRM512 |
| SRM511 | RPG (main program) | Selection screen: school number entry/search, store-table validation, per-school authority check, status flag validation; returns the confirm key to the controller |
| SRM511FM | Display file (DDS) | The selection screen layout. NOT STAGED (staged file is a placeholder stub) -- screen layout: Unable to determine from source code. |
| SGM580 | RPG (utility) | School user authority level check (Available, staged in _SUBPROGRAMS) |
| SGM526 | RPG (called) | Authorised school number search, invoked by Cmd 02. NOT STAGED (placeholder stub) -- behaviour: Unable to determine from source code. |
| SGM527 | RPG (utility) | Per-school access authority check (Available, staged in _SUBPROGRAMS) |
| GETQJ | CLP (utility) | Resolves the job description and job queue for the batch submission (Available, CTLSRC) |
| MENU16 | CLP (utility) | Returns menu option value 8228, which supplies the job queue name override (Available, CTLSRC) |
| MSGJOBQ | CLP (utility) | Sends a notification message to the job queue about job SRM512 (Available, CTLSRC) |
| DATGET | CLP (utility) | Retrieves the system date in DMY system format (Available (CTLSRC) per the shared standard; the staged local extract is a placeholder stub -- internals: Unable to determine from source code.) |
| DATE10 | RPG (utility) | Returns the current system date with century (Available, CTLSRC) |
| SRM512 | RPG (batch engine) | The actual studio charge listing batch program. NOT STAGED -- listing content, print behaviour and file usage: Unable to determine from source code. |

## 2. How to Access This Module

The user selects the menu option "Studio Charge Listing" from the calling menu. The menu
number is not recoverable from the staged sources (the local CSV mirror for this batch
carries no menu-number column); the module identity used throughout these documents is the
menu name "Studio Charge Listing" (module S720).

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Studio Charge Listing | SRM511CL |

Access requires a school user profile that passes the SGM580 authority check at minimum
level 1 for program name 'SRM511' (see section 9). After that gate, a second, per-school
authority check (SGM527) applies to the school the user selects.

## 3. User Stories

See the companion document SRM511-User-Stories.md.

| Story | Title |
|---|---|
| US-001 | Be authorised as a school user before the module runs |
| US-002 | See the selection screen with the school name, date and error area |
| US-003 | Enter a school number and have it validated |
| US-004 | Search for a school via the authorised school search |
| US-005 | Leave the school number blank to list charges for all schools |
| US-006 | Be blocked when the entered school number is not valid |
| US-007 | Be blocked when I am not authorised for the selected school |
| US-008 | Be restricted to blank or 'A' for the status flag |
| US-009 | Submit the studio charge listing as a batch job |
| US-010 | Receive a job queue notification for the submitted job |
| US-011 | Leave the module without producing anything |

## 4. Business Rules

### BR-001: School user authorisation is required before the module runs
The controller derives the invoking user profile, then calls the school-user authority
program (SGM580) with the school environment ('SCH'), the invoking user, a minimum level of
1, and the program name 'SRM511' (the controller's own name -- no name-mismatch quirk). If
the authority check does not return a cancel code of 'OK', the controller ends and the
selection screen is never displayed.
Source: SRM511CL.CLP lines 18, 45-48.

### BR-002: The authority check returns the user's JDA user ID, which flows through the whole module
The fourth parameter of the SGM580 call is an output "JDA user ID" (50 characters in the
SGM580 interface); the controller stores it and passes it to the main program as the fourth
selection-screen parameter. The main program copies it into its user-number field and later
passes it, together with the selected school number, to the per-school authority check
(SGM527). The controller also passes the same user number to the batch job (as its second
submission parameter).
Source: SGM580.rpg line 36 (interface); SRM511CL.CLP lines 13, 46-55, 59; SRM511.RPG lines 19, 21, 70.

### BR-003: The screen header record is fetched at start with no failure handling
At start the program opens, chains, and closes the menu control master (MENUCTL) with the
constant key value 1 (the screen header record for this module). A not-found condition is
raised as an indicator, but the staged program contains no error handling routine for it, so
the runtime behaviour when the record is absent is: Unable to determine from source code.
The staged menu control extract does not include the key field definition.
Source: SRM511.RPG lines 22-24; MENUCTL.PF staged extract (10 lines, key field not in extract).

### BR-004: The current system date is retrieved for the screen
The program retrieves the current system date twice before the screen loop: once through the
date utility DATGET (system date in DMY system format) and once through the date utility
DATE10 (system date with century). Both values feed the screen's date display. Because the
display file is not staged, the exact on-screen position of these values is: Unable to
determine from source code.
Source: SRM511.RPG lines 26-33.

### BR-005: Cmd 01 (Return) ends the module without producing anything
When the user presses the return key (Cmd 01), the program sets the command-key flag to the
return code and ends; the controller sees the return code and ends without submitting any
batch job. No listing is produced and no data is written.
Source: SRM511.RPG lines 40-44; SRM511CL.CLP line 57.

### BR-006: Cmd 02 opens the authorised school search
When the user presses the search key (Cmd 02), the program calls the authorised school
number search (SGM526), passing the user's JDA user ID and receiving a school code. If a
school code is returned (not zero), it is copied into the school number field and the
temporary field is cleared, and the screen is redisplayed for further validation. SGM526 is
not staged (placeholder stub): the internals of the search screen are: Unable to determine
from source code.
Source: SRM511.RPG lines 46-56.

### BR-007: The entered school number must exist in the store table (TBLSTR)
When a school number is entered, it is looked up in the store table (TBLSTR, keyed on store
number). If the record is NOT found, the message "school number is not valid." is shown and
the user is returned to the screen. If the record IS found, the store name from the record is
moved to the school name display field. (In this system family the "school" selection is
keyed against the MMS Store Table; the displayed name is the store name.)
Source: SRM511.RPG lines 58-66; TBLSTR.PF (Store Number key, Store Name field); message 01 (SRM511.RPG line 97).

### BR-008: The user must hold per-school access authority for the selected school
After the store-table lookup succeeds, the program checks the user's authority for that
school: it clears the authority flag and calls the school access authority program (SGM527)
with the user's JDA user ID and the school number. SGM527 returns 'Y' when either (a) a
User Access Level Control record (SCHUAL) exists for the user number and store number, or
(b) a chain-type ('C') record in the sales team/staff file (MKTSLP) for that user leads to a
school status table (TBLSTX) record flagged as authorised for the selected school. If the
result is not 'Y', the message "You are not authorised to access this school." is shown and
the user is returned to the screen. The region/district/store authority variants inside
SGM527 are commented out in the source (added 01/06/2018, removed 18/09/2018 per that
program's header notes).
Source: SRM511.RPG lines 67-77; message 02 (SRM511.RPG line 98); SGM527.rpg lines 44-59 (SCHUAL chain), lines 61-78 (MKTSLP/TBLSTX chain-authority scan).

### BR-009: A blank school number means "All Schools"
If the school number is left blank (zero), no store-table lookup and no per-school authority
check are performed; the text "All Schools" is displayed in the school name field instead.
The batch job is then submitted with the zero/blank school number. What the batch engine
does with a blank school number is: Unable to determine from source code.
Source: SRM511.RPG lines 59, 78-80, 100-101 (text table record 01).

### BR-010: The status flag must be blank or 'A'
The status flag may only be blank or 'A'. Any other value raises the message "Status code
must be Blank or 'A'." and the user is returned to the screen. The business meaning of the
'A' value is not documented in the staged source: Unable to determine from source code.
Source: SRM511.RPG lines 82-88; message 03 (SRM511.RPG line 99).

### BR-011: Validation runs on every key press other than Cmd 01 and Cmd 02 -- including the confirm key
The school validation (BR-007/BR-008) and status validation (BR-010) are performed whenever
the user presses any key other than the return and search keys. The confirm key is no
exception: a selection that fails validation is rejected with an error message and is NOT
submitted. Any other (non-confirm) key redisplays the screen.
Source: SRM511.RPG lines 41-56 (KA/KB blocks), 58-90 (validation fall-through), line 90 (redispatch for non-confirm keys).

### BR-012: The confirm key submits the listing as batch job SRM512
When the confirm key is pressed and validation passes, the program returns the confirm code
to the controller. The controller then: (1) resolves the job description and job queue for
program SRM511 via GETQJ; (2) calls menu option 8228 via MENU16 and replaces the job queue
name with the returned value (the option value overrides the GETQJ job queue); and (3)
submits batch job SRM512 -- command: call program SRM512 with the school number, the user's
JDA user ID and the status flag; job name: SRM512; job description and job queue as resolved
above. It then notifies the job queue via MSGJOBQ with program name 'SRM512'.
Source: SRM511.RPG lines 90-94; SRM511CL.CLP lines 58-73.

### BR-013: The batch listing engine (SRM512) is not staged
The submitted job runs program SRM512, which is not present in the staged sources. What the
studio charge listing contains (data sources, sort order, print layout, output device) is:
Unable to determine from source code. Only the submission path -- parameters, job name, job
queue resolution and the MSGJOBQ notification -- is provable from the controller.
Source: SRM511CL.CLP lines 70-73 (submission only).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

Numbered walkthrough:

1. The controller derives the invoking user profile and calls SGM580 (environment 'SCH',
   minimum level 1, program name 'SRM511'). Anything other than cancel code 'OK' ends the
   controller immediately.
2. The controller calls the selection screen (SRM511) with a blank command key, the school
   number, the status flag and the user's JDA user ID.
3. The screen program loads the screen header record (menu control, key 1), retrieves the
   system date, and displays the selection screen.
4. Cmd 01 (Return): the program ends with the return code; the controller ends without
   submitting anything.
5. Cmd 02 (Search School): SGM526 is called with the user's JDA user ID; a returned school
   code is copied into the school number field; the screen redisplays.
6. Any other key press (including the confirm key): the entered school number is validated
   against the store table (TBLSTR); on success the store name is displayed and the
   per-school authority check (SGM527) runs; a blank school number displays "All Schools"
   and skips both checks; the status flag is validated (blank or 'A').
7. Any validation failure shows its message, raises the error indicator, and redisplays the
   screen; the user may correct the selection.
8. On the confirm key with all validations passed, the program ends with the confirm code.
9. The controller resolves the job queue (GETQJ, then menu option 8228 via MENU16 overrides
   the job queue name), submits batch job SRM512 with the school number, user ID and status
   flag, and calls MSGJOBQ to notify the job queue.

```mermaid
flowchart TD
    A[Controller derives user profile] --> B{SGM580 cancel code OK}
    B -->|no| Z[End -- nothing submitted]
    B -->|yes| C[Selection screen SRM511 displayed]
    C --> D{Key pressed}
    D -->|Cmd 01 Return| E[Set return code KA] --> Z
    D -->|Cmd 02 Search| F[Call SGM526 school search]
    F --> G{School code returned non-zero}
    G -->|yes| H[Copy code to school number field] --> C
    G -->|no| C
    D -->|other key| I{School number entered}
    I -->|yes| J{Store table TBLSTR found}
    J -->|no| K[Error school number is not valid] --> C
    J -->|yes| L{SGM527 authority returns Y}
    L -->|no| M[Error not authorised to access this school] --> C
    L -->|yes| N{Status flag blank or A}
    I -->|no| O[Display All Schools] --> N
    N -->|no| P[Error status code must be Blank or A] --> C
    N -->|yes| Q{Confirm key KG}
    Q -->|no| C
    Q -->|yes| R[GETQJ then MENU16 option 8228 job queue override]
    R --> S[SBMJOB SRM512 with school number user ID status flag]
    S --> T[MSGJOBQ notification for SRM512] --> U[End -- job submitted]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School user authority (controller gate) | SGM580 cancel code must be 'OK' (environment 'SCH', minimum level 1, program name 'SRM511') | Controller ends; the selection screen never starts |
| Screen header record | Menu control record for key 1 must exist | Failure indicator raised; no handling routine in staged source -- runtime behaviour: Unable to determine from source code. |
| School number | Must exist in the store table (TBLSTR) | Message "school number is not valid." shown; error indicator raised; user returned to the screen |
| School authority | SGM527 must return 'Y' for the user/school combination | Message "You are not authorised to access this school." shown; error indicator raised; user returned to the screen |
| Status flag | Must be blank or 'A' | Message "Status code must be Blank or 'A'." shown; error indicator raised; user returned to the screen |

## 7. Data Entities

Business names are used; the physical file name is shown in parentheses.

| Business Entity | Physical File | Role in This Module |
|---|---|---|
| Store Table (school/store master: store number, store name, address and retail fields) | TBLSTR | School number validation and school name display. Available (MMSRC; staged extract in _SUBPROGRAMS) |
| Menu Control (system name, centered name, short name, screen name, fast-path users) | MENUCTL | Screen header record fetched at start (key 1). Available (CTLSRC; staged extract in _SUBPROGRAMS, key field not in extract) |
| User Access Level Control (user number, store number, access level, default flag) | SCHUAL | First authority source consulted by SGM527 for the per-school check. Available (staged in _SUBPROGRAMS) |
| Sales Team/Staff File (user, marketing type, membership) | MKTSLP | Second authority source consulted by SGM527 (chain-type 'C' scan). Not found |
| School Status Table (school key, authority flag) | TBLSTX | Authority flag checked by SGM527 during the chain-authority scan. Not found |
| Selection Screen (school number, school name, status flag, error message, date fields) | SRM511FM (display file) | The single screen of the module. NOT STAGED (placeholder stub) -- layout: Unable to determine from source code. |
| Batch Submission Parameters (school number, JDA user ID, status flag) | (parameter handoff to SRM512) | The data the batch job receives. SRM512 not staged -- downstream use: Unable to determine from source code. |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority level check (called by the controller) | Available (staged in _SUBPROGRAMS; SCSRC) |
| SRM511 | Selection screen (main program, called by the controller) | Available (staged in this module folder) |
| DATGET | System date in DMY system format | Available (CTLSRC) per shared standard; staged local extract is a placeholder stub -- internals: Unable to determine from source code. |
| DATE10 | System date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SGM526 | Authorised school number search (Cmd 02) | Not found (staged entry is a placeholder stub) -- behaviour: Unable to determine from source code. |
| SGM527 | Per-school access authority check | Available (staged in _SUBPROGRAMS) |
| GETQJ | Job description / job queue resolution for the batch job | Available (CTLSRC) |
| MENU16 | Menu option 8228 -- job queue name override | Available (CTLSRC) |
| MSGJOBQ | Job queue notification for job SRM512 | Available (CTLSRC) |
| SBMJOB | IBM i command submitting batch job SRM512 | Operating system command |
| SRM512 | Studio charge listing batch engine | Not found -- internals: Unable to determine from source code. |

### Database Files Used

| File | Accessed By | Availability |
|---|---|---|
| MENUCTL (menu control) | SRM511 (open/chain/close at start) | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| TBLSTR (store table) | SRM511 (chain on school number) | Available (MMSRC; staged extract in _SUBPROGRAMS) |
| SRM511FM (display file) | SRM511 (screen I/O) | Not found (staged file is a placeholder stub) |
| SCHUAL (user access level control) | SGM527 (chain, via SRM511's authority check) | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 / SCHUALL2 (SCHUAL logical views) | SGM527 family | Available (staged in _SUBPROGRAMS) |
| MKTSLP (sales team/staff file) | SGM527 (sequential scan) | Not found |
| TBLSTX (school status table) | SGM527 (chain) | Not found |
| SCHUSR (school user master) | SGM580 internals | Not verified for this module (SGM580 internals not re-traced here) |

## 9. Security and Authorization

Two distinct authorisation gates apply:

| Gate | Program | Check | Failure Effect |
|---|---|---|---|
| Module entry | SGM580 (from SRM511CL) | Environment 'SCH', invoking user profile, minimum level 1, program name 'SRM511'; cancel code must be 'OK' | Controller ends; screen never displayed |
| Per-school selection | SGM527 (from SRM511) | User Access Level Control record for the user number and store number, or chain-type sales-team authority via TBLSTX | "You are not authorised to access this school." shown; selection rejected |

Risk notes: the batch job SRM512 runs under job name SRM512 with the job description and
job queue resolved by GETQJ/MENU16 option 8228 -- the batch job itself does not repeat the
authority checks in the staged submission path. The module contains no password handling.

## 10. Error Messages

Quoted verbatim from the staged source (message table of SRM511.RPG, lines 96-101):

| Message | When Shown |
|---|---|
| school number is not valid. | Entered school number not found in the store table (TBLSTR). Note: the source text begins with a lower-case "school". |
| You are not authorised to access this school. | SGM527 did not return 'Y' for the user/school combination. |
| Status code must be Blank or 'A'. | Status flag is neither blank nor 'A'. |
| All Schools | Not an error: display text placed in the school name field when the school number is left blank. |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Selection screen layout unknown | SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Field positions, labels, colours and the green-screen title cannot be documented; only the fields the program logic touches are known. | US-002, US-003, US-004, US-005, US-006, US-007, US-008 |
| Batch listing content unknown | SRM512 not staged -- the studio charge listing itself (data, layout, print behaviour) is: Unable to determine from source code. | US-009, US-010 |
| School search internals unknown | SGM526 not staged (placeholder stub) -- what the Cmd 02 search shows and how the school code is chosen is: Unable to determine from source code. | US-004 |
| Status flag semantics | Only the allowed values (blank or 'A') are provable; the business meaning of 'A' is: Unable to determine from source code. | US-008 |
| Screen header failure unhandled | Missing menu control record (key 1) raises an indicator with no handling routine; runtime behaviour: Unable to determine from source code. | US-002 |
| Batch authority gap | The submitted batch job does not repeat the SGM527 per-school check in the staged submission path; the batch job runs under the job profile resolved by GETQJ/MENU16. | US-009 |
| Job queue hidden configuration | The job queue name is overridden by menu option 8228 at submission time; the queue actually used is configuration data outside the source. | US-009, US-010 |

## 12. Considerations for Modernisation

1. Replace the GOTO-based screen loop (START/END tags, indicator-driven error display) with
   an explicit screen-flow model; the error-clearing behaviour (indicator area reset after
   each display cycle) is easy to break in a rewrite.
2. The error and text tables are hard-coded in the program (message records 01-03, text
   record 01); externalising them would allow translation without code changes.
3. The job queue override via menu option 8228 is implicit configuration buried in the
   controller; document or externalise it before migrating the submission path.
4. The batch engine SRM512 must be sourced and documented before this module can be
   considered complete; the current package documents the submission path only.
5. The per-school authority logic lives in SGM527 (a shared utility with its own change
   history, including commented-out region/district/store variants); any authority
   re-engineering should start at SGM527, not at this module.
6. Remove unused controller variables (declared but never referenced) during any rewrite.
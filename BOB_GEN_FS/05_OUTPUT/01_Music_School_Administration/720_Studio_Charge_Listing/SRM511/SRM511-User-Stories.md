# Studio Charge Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This document captures the user stories for the module **Studio Charge Listing**
(module S720, called program SRM511CL / main program SRM511) in plain business language.
Each story is traceable to the staged source (SRM511CL.CLP, SRM511.RPG). Where the staged
source does not prove a behaviour (notably the batch engine SRM512, the school search
program SGM526, and the selection screen layout SRM511FM), the story says so explicitly
instead of guessing.

## Metadata

| Item | Value |
|---|---|
| Module | S720 -- Studio Charge Listing |
| Primary Program | SRM511 (RPG) |
| Controller | SRM511CL (CLP) |
| Menu | Studio Charge Listing (menu number: Unable to determine from source code.) |
| Access Level | School user, SGM580 minimum level 1, program name 'SRM511'; plus per-school authority via SGM527 |
| Source Files | SRM511CL.CLP (75 lines), SRM511.RPG (101 lines), SRM511FM.DSPF (STUB ONLY) |
| Display File | SRM511FM (NOT STAGED -- placeholder stub), record SCRN1; layout: Unable to determine from source code. |
| Called Programs | SGM580, SGM527, DATE10 (Available), DATGET (Available (CTLSRC); local extract is a placeholder stub), SGM526 (Not found), GETQJ, MENU16, MSGJOBQ (Available), SRM512 (Not found) |
| Batch Jobs | SRM512 -- submitted on confirm with school number, JDA user ID and status flag; job queue resolved via GETQJ then MENU16 option 8228; engine NOT STAGED |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry to the module |
| Epic 2: The Selection Screen | US-002, US-003, US-004, US-005 | Choosing a school (or all schools) and the status flag |
| Epic 3: Validation and Authority | US-006, US-007, US-008 | Being blocked when the selection is invalid or unauthorised |
| Epic 4: Submitting the Listing | US-009, US-010 | Confirming and receiving the batch listing |
| Epic 5: Leaving the Module | US-011 | Ending the session without producing anything |

## How to Access This Module

The user selects the menu option "Studio Charge Listing" from the calling menu. The menu
number is not recoverable from the staged sources (the local CSV mirror for this batch
carries no menu-number column). The module then runs the school-user authority check and
displays the selection screen.

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Studio Charge Listing | SRM511CL |

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a school administration user, I want the system to verify my authority before the module
starts, so that only authorised users can request studio charge listings.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am logged on, when I select the menu option, the controller derives my user
  profile and calls the school-user authority check with environment 'SCH', minimum level 1
  and program name 'SRM511'.
- Given the authority check returns anything other than 'OK', when the controller continues,
  then the selection screen is never displayed and the session ends.
- Given the authority check returns 'OK', when the controller continues, then it starts the
  selection screen and passes my JDA user ID to it.

Business Rules Covered: BR-001, BR-002.

## Epic 2: The Selection Screen

### US-002 | See the selection screen with the school name, date and error area
As a school administration user, I want the selection screen to show the module's screen
header, the current system date and an error message area, so that I know which function I
am in and what date the work applies to.

Priority: P1 | Confidence: Low

Acceptance Criteria:
- Given the menu control record for the screen header exists, when the screen displays, then
  the header information from the menu control master is available to the screen.
- When the screen displays, the current system date (retrieved via the date utilities, one
  in DMY system format and one with century) is available for display.
- Given a validation failure occurs, when the screen redisplays, then the corresponding error
  message is shown in the error area and the error indicator is raised.
- Note: the staged display file (SRM511FM) is a placeholder stub, so the exact field
  positions, labels, colours and green-screen title are: Unable to determine from source
  code. (green-screen title: Unable to determine from source code.)

Business Rules Covered: BR-003, BR-004.

Notes for Business Owners: the screen header record is fetched with no failure handling; if
the menu control record (key 1) is absent, the runtime behaviour is: Unable to determine
from source code.

### US-003 | Enter a school number and have it validated
As a school administration user, I want to type a school number and have it validated
against the store table, so that I can only list charges for a school the system recognises.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given I enter a school number and press a validation key, when the program looks the number
  up in the store table, then a recognised school displays its store name in the school name
  field.
- Given I enter an unrecognised school number, when the program validates, then the message
  "school number is not valid." is shown and I stay on the screen.
- Note: because the display file is not staged, the exact input field and its position are:
  Unable to determine from source code.

Business Rules Covered: BR-007, BR-011.

### US-004 | Search for a school via the authorised school search
As a school administration user, I want to search for a school rather than type its number,
so that I can select from the schools I am authorised to see.

Priority: P1 | Confidence: Low

Acceptance Criteria:
- Given I press the search key (Cmd 02), when the program acts, then it calls the authorised
  school number search (SGM526) with my JDA user ID.
- Given the search returns a school code (not zero), when the program continues, then the
  code is copied into the school number field and the screen redisplays for validation.
- Note: SGM526 is not staged (placeholder stub), so the internals of the search screen are:
  Unable to determine from source code.

Business Rules Covered: BR-006.

### US-005 | Leave the school number blank to list charges for all schools
As a school administration user, I want to leave the school number blank so that I can
request the listing for all schools at once.

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I leave the school number blank (zero), when the program validates, then no
  store-table lookup and no per-school authority check are performed.
- When the school number is blank, the text "All Schools" is displayed in the school name
  field.
- Given I confirm with a blank school number, when the controller submits, then the batch
  job receives the zero/blank school number.

Business Rules Covered: BR-009.

## Epic 3: Validation and Authority

### US-006 | Be blocked when the entered school number is not valid
As a school administration user, I want to be stopped when I enter a school number that does
not exist, so that I cannot request a listing for an invalid school.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I enter an invalid school number and press a validation or confirm key, when the
  program validates, then the message "school number is not valid." is shown and the selection
  is rejected.
- Given the message is shown, when I press a key, then I remain on the selection screen to
  correct the entry.

Business Rules Covered: BR-007, BR-011.

### US-007 | Be blocked when I am not authorised for the selected school
As a school administration user, I want to be stopped when I select a school I am not
authorised to access, so that I cannot view another school's charges.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I enter a valid school number, when the program checks my per-school authority
  (SGM527), then access is granted only if a User Access Level Control record exists for my
  user number and the store number, or a chain-type sales-team authority applies.
- Given the authority check does not return 'Y', when the program continues, then the message
  "You are not authorised to access this school." is shown and the selection is rejected.

Business Rules Covered: BR-008, BR-011.

### US-008 | Be restricted to blank or 'A' for the status flag
As a school administration user, I want the status flag to accept only blank or 'A', so that
the listing is produced only with a recognised status selection.

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I enter a status flag other than blank or 'A', when the program validates, then the
  message "Status code must be Blank or 'A'." is shown and I remain on the screen.
- Note: the business meaning of the 'A' value is not documented in the staged source:
  Unable to determine from source code.

Business Rules Covered: BR-010.

## Epic 4: Submitting the Listing

### US-009 | Submit the studio charge listing as a batch job
As a school administration user, I want my confirmed selection to be submitted as a batch job,
so that the studio charge listing is produced without tying up my session.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given I press the confirm key and all validations pass, when the program returns the confirm
  code, then the controller submits batch job SRM512.
- When the controller submits, it resolves the job description and job queue via GETQJ, then
  replaces the job queue name with the value returned by menu option 8228 (MENU16).
- The batch job is submitted with job name SRM512 and the command to call program SRM512 with
  my school number, my JDA user ID and the status flag.
- Note: SRM512 is not staged, so what the listing contains is: Unable to determine from
  source code.

Business Rules Covered: BR-011, BR-012, BR-013.

Notes for Business Owners: the submitted batch job does not repeat the per-school authority
check in the staged submission path; it runs under the job profile resolved by GETQJ/MENU16.

### US-010 | Receive a job queue notification for the submitted job
As a school administration user, I want the job queue to be notified about my submitted job,
so that the output can be tracked and printed.

Priority: P2 | Confidence: Medium

Acceptance Criteria:
- Given the batch job SRM512 has been submitted, when the controller continues, then it calls
  MSGJOBQ with program name 'SRM512' to notify the job queue.
- Note: the notification content and the printer that receives the output are governed by
  SRM512 and the job queue configuration, which are not staged: Unable to determine from
  source code.

Business Rules Covered: BR-012.

## Epic 5: Leaving the Module

### US-011 | Leave the module without producing anything
As a school administration user, I want to leave the module without submitting a listing, so
that I can abandon a selection I no longer need.

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given I press the return key (Cmd 01), when the program acts, then it ends with the return
  code and the controller ends without submitting any batch job.
- Given the controller ends, no listing is produced and no data is written.

Business Rules Covered: BR-005.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Selection screen layout unknown | SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Field positions, labels, colours and green-screen title cannot be documented. | US-002, US-003, US-004, US-005 |
| Batch listing content unknown | SRM512 not staged -- the listing itself is: Unable to determine from source code. | US-009, US-010 |
| School search internals unknown | SGM526 not staged (placeholder stub) -- the Cmd 02 search behaviour is: Unable to determine from source code. | US-004 |
| Status flag semantics | Only the allowed values (blank or 'A') are provable; the meaning of 'A' is: Unable to determine from source code. | US-008 |
| Batch authority gap | The submitted batch job does not repeat the per-school authority check in the staged submission path. | US-009 |
| Job queue hidden configuration | The job queue name is overridden by menu option 8228 at submission time; the queue used is configuration data outside the source. | US-009, US-010 |

## Considerations for Modernisation

1. Replace the GOTO-based screen loop and indicator-driven error display with an explicit
   navigation and validation model.
2. Externalise the hard-coded error and text tables (messages 01-03, text record 01) to allow
   translation without code changes.
3. Document or externalise the menu option 8228 job queue override before migrating the
   submission path.
4. Source and document the batch engine SRM512 before treating this module as complete.
5. Centralise the per-school authority logic in SGM527 rather than duplicating it.
6. Remove unused controller variables during any rewrite.
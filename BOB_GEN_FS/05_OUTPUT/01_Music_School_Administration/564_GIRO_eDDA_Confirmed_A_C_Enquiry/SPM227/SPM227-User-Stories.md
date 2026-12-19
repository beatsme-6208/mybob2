# GIRO eDDA Confirmed A/C Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document contains the business user stories for the **GIRO eDDA Confirmed
A/C Enquiry** module (S564). The module is a subfile enquiry (SPM227, called
via SPM227CL) into the confirmed GIRO eDDA account records: student number,
student name, batch number, bank details, payee name, record status and eDDA
creation date, with an "S" action that opens the student class enquiry and an
"X" selection that returns the line to a caller program.

## Metadata

| Item | Value |
|---|---|
| Module | S564 -- GIRO eDDA Confirmed A/C Enquiry |
| Primary Program | SPM227 |
| Controller (CLP) | SPM227CL |
| Menu | GIRO eDDA Confirmed A/C Enquiry (S564) |
| Access Level | No SGM580/GETUSR in CLP; menu + IBM i object authority; default search scoped to the signed-on user's school |
| Source Files | SPM227.RPG, SPM227CL.clp, SPM227FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: View confirmed eDDA accounts | US-001, US-002, US-003, US-004 |
| Epic 2: Line actions | US-005, US-006 |
| Epic 3: Data quality feedback | US-007 |

## How to Access This Module

Select **GIRO eDDA Confirmed A/C Enquiry** (S564) from the menu. The CLP
SPM227CL passes the "no specific student" sentinel (99999999), type 1 and
batch 0. No SGM580/GETUSR authority check is performed by the CLP; the program
scopes the default search to the signed-on user's own school.

## Epic 1: View confirmed eDDA accounts

### US-001 | View confirmed eDDA accounts for my school
As a **school administration user**, I want to see the list of confirmed GIRO
eDDA account records belonging to my school, so that I can check which
students have eDDA setups and their bank details.

Acceptance Criteria:
- Given I open the module from the menu, when the first screen appears, then it
  shows the system name, the system date and time, the "Now Searching on.."
  key description, and a subfile with columns for student number/name, batch
  number, bank branch/bank code/account, payee name, eDDA creation date and
  record status.
- Given my user profile includes a school, when the list loads, then it is
  scoped to my school's waiting-list classes (lines from other schools are not
  shown).
- Given I have no school in my profile, when the list loads, then the school
  scoping check is bypassed (start school 0).

### US-002 | Search by student number
As a **school administration user**, I want to enter a student number and run
the student-number search, so that I can find one student's eDDA records
quickly.

Acceptance Criteria:
- Given the student-number search is active, when I enter a valid student
  number and confirm the search, then the list starts at that student's
  eDDA records and the student's name is shown next to the search field.
- Given the student-number search is active, when I enter a student number
  that does not exist, when I confirm the search, then the message "Student
  number does not exist." is shown and the list is not loaded.
- Note: in the staged source the command that switches to this key mode is
  commented out; see Known Gaps.

### US-003 | Search by GIRO account number
As a **school administration user**, I want to enter a GIRO account number and
run the account-number search, so that I can trace which student a bank
account belongs to.

Acceptance Criteria:
- Given the account-number search is active, when I enter an account number
  and confirm the search, then the list starts at that account's eDDA record.
- Note: in the staged source the command that switches to this key mode is
  commented out; see Known Gaps.

### US-004 | Filter the list by record status
As a **school administration user**, I want to filter the displayed eDDA
records by record status (default "E"), so that I can focus on records in a
particular state; I also want to be able to clear the filter to see all
records.

Acceptance Criteria:
- Given the default status "E" is shown with its description, when the list
  loads, then only records with status E are displayed.
- Given I clear the status field to blank, when I re-run the search, then all
  record statuses are displayed.
- Given I enter a character that is not a valid record status, when I confirm
  the search, then the message "Please enter valid record status or blank." is
  shown and the list is not loaded.

## Epic 2: Line actions

### US-005 | Open the student class enquiry from a line
As a **school administration user**, I want to mark an eDDA line with "S" and
confirm, so that the Student Class Enquiry for that student opens and I can
see the student's classes without re-keying the student number.

Acceptance Criteria:
- Given I mark a line with "S" and confirm, when the action runs, then the
  Student Class Enquiry program (SST604) is called with that line's student
  number.
- Given the enquiry for the student opens, when it finishes, then control
  returns to the eDDA list with the line's selection cleared.

### US-006 | Select a line for the caller program
As a **calling program** (for example a payment or eDDA maintenance screen), I
want to position the enquiry at a specific student and have the user mark a
line with "X", so that the chosen student number, type and batch number are
returned to me.

Acceptance Criteria:
- Given I call the program with a specific student number (not the 99999999
  sentinel), when the user marks a line with "X" and confirms, then the
  program returns that line's student number, the key type and the batch
  number, and ends.
- Given the module was opened from the menu, when the user marks a line with
  "X" and confirms, then the selection is ignored (the mark is cleared) because
  return mode is off.

## Epic 3: Data quality feedback

### US-007 | See clear error messages for invalid entries
As a **school administration user**, I want a specific on-screen message for
each kind of invalid entry, so that I can correct my input without guessing.

Acceptance Criteria:
- Given an unknown student number (student-number search), when I confirm the
  search, then the message "Student number does not exist." is shown in the
  message line.
- Given an unknown school number (school search), when I confirm the search,
  then the message "Please enter valid school code." is shown.
- Given an invalid record status, when I confirm the search, then the message
  "Please enter valid record status or blank." is shown.
- Given an error is shown, when I correct the field and re-run the search,
  then the message is cleared and the list loads.

## Known Gaps and Business Risks

- The key-mode switch (Cmd 05 Toggle) and the search-key list screen (Cmd 04)
  are commented out in the staged source, as is the roll-key paging handler;
  the advertised commands may have no effect in the current build. See the
  Business Rules Wiki (BR-010, BR-011) and the Functional Specification
  Technical Observations.
- The command line still advertises the old "I- Waiting A/C Dtl" action, whose
  program (SPM775) is commented out and not staged; the live action is "S -
  Student Class Enq".
- No CLP authority check: scoping to the user's own school is a default, not a
  hard control; a user could potentially enter another school's number in key
  mode 3 (the authorisation check that would prevent this is commented out).

## Considerations for Modernisation

- Rebuild the search area as a single search box with server-side filtering
  (student, account, school, status), removing the three physical key modes.
- Make the user-school scoping an explicit security rule (server-side
  filtering by authorised school) instead of a commented-out check.
- Remove the stale "I" prompt and the SPM775 remnants.
- Replace the sentinel 99999999 / indicator-based return mode with an explicit
  caller contract.
- Convert numeric date fields to native dates and move the record status to a
  lookup table joined in the UI.

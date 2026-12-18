# Void Exam Schedule (SPECIAL)
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Void Exam Schedule (SPECIAL)** module
(SXM603CL / SXM603 / SXM603FM), module S476. It is written for business users, auditors and
analysts. All statements are traceable to the staged source files listed in section 8.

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

Void Exam Schedule (SPECIAL) lets an authorised examination administration user void a whole
examination schedule batch. It is the "SPECIAL" variant of the standard void function: the
program header states it (1) allows access to users with special authority (for example EDU
users) and (2) allows a schedule to be voided even when candidate records have already been
updated to completed. The user enters (or searches with Cmd 02) an Examination Schedule
Batch#, reviews the batch detail screen, and confirms with Cmd 07. The program then marks
every non-voided schedule detail row as voided, marks the candidate applications as absent
(with a fundamental-exam cross-batch protection), clears the related exam session rows, and
finally marks the schedule batch header itself as voided -- every update carrying the current
date, time and the signed-on user number.

Source: SXM603.RPG header (created 14 Sep 2006 by TEECH; amendments through 09 Mar 2012 by
Janice Tay).

## 2. How to Access This Module

- From the examination menu via SXM603CL, which authenticates through SGM580 (school-user
  check, minimum level 1, program name 'SXM603') and then starts SXM603 with the signed-on
  user number.
- Screen 1 (SXM603FM) shows the Examination Schedule Batch# as the only input field and the
  full batch detail (centre, date, studio, examination code/description, start/end and break
  times, batch status, three examiner lines, creation/update audit block) as display-only
  fields. Help lines: "Cmd 01 = Return", "Cmd 02 = Srch Schedule Batch", "Cmd 03 = View
  Detail", "Cmd 07 = Confirm Void".

Source: SXM603CL.CLP lines 20-29; SXM603FM.DSPF SCRN1 lines 20-53, 134-135.

## 3. User Stories

- US-001: Void a whole examination schedule batch with one confirmation
- US-002: Void a schedule even when candidate records are already completed
- US-003: Be protected from breaking fundamental exams shared across batches
- US-004: Search, scroll and view a batch before voiding it
- US-005: Be limited by school access authority

See `SXM603-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM603CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM603', and ends unless the cancel code is 'OK'.
Source: SXM603CL.CLP lines 20-23.

### BR-002: Every action re-checks school access for the signed-on user
Before both the View Detail command and the Void command the program calls SGM527 with the
signed-on user number and the entered school number; unless SGM527 returns 'Y', error 05
"You are not authorised to access this school." is raised. The 09 Mar 2012 amendment note
records that this check covers the sales team/staff file for user access stores.
Source: SXM603.RPG lines 107-118 (View), 216-233 (Void); ERR line 604.

### BR-003: A schedule batch number is mandatory and must resolve
The batch number cannot be blank (error 01). When the batch cannot be read from the schedule
header file the display fields are cleared and error 02 "Examination Schedule Batch# not
exist, please check!" is raised.
Source: SXM603.RPG lines 175-179, 543-593; ERR lines 600-601.

### BR-004: An already-voided batch cannot be voided again
If the schedule batch header status is 'V' (voided), error 04 "Schedule had been Voided, Void
not allowed!" is raised. The source comment states void is only allowed for Uncompleted /
Completed schedules -- unlike the standard void program this SPECIAL variant does not restrict
voiding to uncompleted ('S') batches only.
Source: SXM603.RPG lines 235-241; ERR line 603.

### BR-005: Completed candidate records do not block the void (the SPECIAL rule)
The program scans the batch's detail rows for a completed ('C') status and sets a found flag,
but the rejection block that would raise error 03 "Schedule had been updated, Void is not
allowed !" is commented out (09 Mar 2009 change markers in source). This is the core
difference from the standard void: candidate records already updated to completed do not
prevent the void. Error 03 therefore exists in the message table but is unreachable.
Source: SXM603.RPG lines 194-214 (commented block); ERR line 602.

### BR-006: Cmd 07 is required to void; Enter alone only redisplays
After the access and status checks the program tests the Cmd 07 indicator ("Confirm Void");
if Cmd 07 was not pressed it returns to the main screen without changing any record.
Source: SXM603.RPG line 243 (named indicator KG = Cmd 07, same pattern as sibling void
program SXM563 whose source labels the following block "Cmd 07 - Accept Records");
SXM603FM.DSPF line 52.

### BR-007: All non-voided detail rows are voided with an audit stamp
For every schedule detail row of the batch whose status is not already 'V', the program sets
the status to 'V' and stamps the void date, time and user number, then updates the row.
Source: SXM603.RPG lines 245-256.

### BR-008: Fundamental-exam cross-batch protection
For each voided detail row the program checks whether the same candidate application number
appears in another schedule batch still in scheduled status ('S'). If so, that application's
status and its session rows are left untouched (the candidate is still booked elsewhere), and
the program moves to the next detail row.
Source: SXM603.RPG lines 257-277 (comment: "If is Fundamental exam, check whether
appliction# appeared in other batch, if YES, don't update status in SXMEAP/SXMESJ").

### BR-009: Unshared applications are marked absent
When the application is not scheduled in any other batch, the exam application record is
updated to status 'A' (absent) with the current date, time and user number, provided it is
not already 'A'.
Source: SXM603.RPG lines 279-287.

### BR-010: Related exam session rows are cleared
For each affected application, every exam session row is updated: session start time, session
start date and session end date are zeroed, the session/batch tie numbers are zeroed when
they match the batch being voided, and the row is stamped with the void date, time and user.
Source: SXM603.RPG lines 288-310.

### BR-011: The batch header is voided last, with an audit stamp
After all detail rows are processed, the schedule header itself is set to status 'V' with the
current date, time and user number and updated.
Source: SXM603.RPG lines 320-327.

### BR-012: Batch search and view-only detail display
Cmd 02 resets the batch number and calls SXM558 (Exam Schedule Batch Enquiry) to pick a
batch. Cmd 03 performs the school access check and, when the batch header is not found, calls
SXM542 in display-only mode (option '2') to show the schedule detail; when the header is
found the program shows error 02. The branch/message pairing looks inverted and is flagged in
the Functional Specification technical observations. The 08 Oct 2008 amendment added the
call parameter indicating 'P' = Practical, 'W' = Written, blank = same as Practical.
Source: SXM603.RPG lines 93-149; SXM542 call parameters lines 131-139.

### BR-013: First/last batch scrolling
The roll-up and roll-down keys jump the batch number to the first (indicator 88) or last
(indicator 89) record of the schedule header file.
Source: SXM603.RPG lines 151-171; SXM603FM.DSPF lines 9-10.

### BR-014: The detail screen is resolved from master files
The display is built from the batch header: centre name from the store table, exam name and
description from the examination master, status description from the field table, and up to
three examiner lines -- examiner type '0' resolves against the examiner master, any other
type against the teacher master, with names joined by SST508; creator/updater names resolve
against the school-user file. All dates are converted for display (year-month-day to
day-month-year).
Source: SXM603.RPG subroutine GETREC lines 334-541.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM603CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Show batch detail screen]
    C --> D{Command key}
    D -- Cmd01 --> Z
    D -- Cmd02 --> E[Search batch via SXM558]
    E --> C
    D -- Cmd03 --> F{SGM527 school access OK}
    F -- no --> C
    F -- yes --> G{Batch header found}
    G -- no --> H[Display-only view via SXM542]
    G -- yes --> I[Error 02 batch not exist]
    H --> C
    I --> C
    D -- Enter without Cmd07 --> J{Access and status checks}
    J -- already voided --> K[Error 04]
    K --> C
    J -- ok, no Cmd07 --> C
    D -- Cmd07 Confirm Void --> L{Access OK and status not V}
    L -- no --> C
    L -- yes --> M[Void each non-voided detail row with audit stamp]
    M --> N{Application also scheduled in another batch}
    N -- yes --> O[Leave application and sessions untouched]
    N -- no --> P[Mark application absent, clear session rows]
    O --> Q[Next detail row]
    P --> Q
    Q --> R[Void batch header with audit stamp]
    R --> C
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| User + school | SGM527 must return 'Y' before view or void | 05 |
| Examination Schedule Batch# | Mandatory | 01 |
| Schedule header | Must resolve for the display build | 02 |
| Batch header status | Must not be 'V' (already voided) | 04 |
| Candidate record completion | NOT a blocker in this SPECIAL variant (check commented out) | 03 unreachable |
| Cmd 07 | Required to confirm the void | n/a (silent redisplay) |

## 7. Data Entities

- **Exam Schedule Batch** (SXMSDH) -- one per schedule batch; header status set to 'V' at the
  end of the void.
- **Exam Schedule Detail** (SXMSDD, plus renamed access path SDDLOG) -- one row per candidate
  per batch; each non-voided row is set to 'V' with an audit stamp; SDDLOG is used for the
  cross-batch application scan.
- **Exam Application** (SXMEAP) -- candidate application status set to 'A' (absent).
- **Exam Session** (SXMESJ) -- session times zeroed and audit-stamped for affected
  applications.
- **Examination Master** (GMEXM) -- exam code, name, description.
- **Exam Category** (SXMECA) -- "take all subjects" flag read during the checks.
- **Examiner Assignment** (SXMENR) + **Examiner Master** (SXMTCH) / **Teacher Master**
  (STCMST) -- the three examiner display lines.
- **School User** (SCHUSR) -- creator/updater names.
- **Store Table** (TBLSTR), **Field Table** (TBLFLD), **Menu Control** (MENUCTL) -- centre
  name, status description, menu control.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DATE10 / DAT507 | System date, date conversion | Available (CTLSRC) |
| SXM558 | Search schedule batch (Cmd 02) | Available (staged in 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry) |
| SXM542 | Display-only schedule detail view (Cmd 03) | Not found |
| SGM527 | School access authority check | Available (_SUBPROGRAMS) |
| SST508 | Examiner/teacher name join | Available (_SUBPROGRAMS) |

### Database Files Used

| File | Access |
|---|---|
| SXMSDH | Read + UPDATE (header void) |
| SXMSDD (and renamed SDDLOG) | Read + UPDATE (detail voids, cross-batch scan) |
| SXMEAP | Read + UPDATE (application absent) |
| SXMESJ | Read + UPDATE (session clear) |
| GMEXM, SXMECA, SXMENR, SXMTCH, STCMST, SCHUSR, TBLSTR, TBLFLD, MENUCTL | Read |
| SXMSDDL1 | Declared in the file table only -- no logic reference found in the staged source |

## 9. Security and Authorization

- CLP: SGM580 'SCH' check, MINLVL 1, PRGNM 'SXM603'; exit unless CANCOD = 'OK'. The program
  header describes the module as allowing access to users with special authority (for example
  EDU users).
- Runtime: SGM527 user-plus-school access check before both the View Detail command and the
  Void command (error 05 otherwise); amendment 09 Mar 2012 added the sales team/staff file
  check for user access stores.
- The module voids records with a far weaker status restriction than the standard void
  program (completed candidate records do not block), so the authority gate is the primary
  control -- flagged as a business risk in section 11.

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Examination Schedule Batch# cannot be blank ! |
| 02 | Examination Schedule Batch# not exist, please check! |
| 03 | Schedule had been updated, Void is not allowed ! |
| 04 | Schedule had been Voided, Void not allowed! |
| 05 | You are not authorised to access this school. |

Message 03 is defined in the ERR table but unreachable: the block that would raise it is
commented out (this is the SPECIAL behaviour -- see BR-005).

## 11. Known Gaps and Business Risks

- **SXM542 is not staged** (no folder, no README entry). The Cmd 03 display-only view is
  undocumented beyond its call parameters: "Unable to determine from source code."
- **Cmd 03 branch looks inverted**: when the batch header IS found the program raises error
  02 "not exist", and when it is NOT found it opens the display-only view. Documented
  verbatim; flagged for review.
- **Error 03 is unreachable** (commented-out rejection block, 09 Mar 2009 markers).
- The SCHUAL chain in the access checks is commented out (09 Mar 2009 markers) and replaced
  by the SGM527 call.
- SXMSDDL1 is declared but never referenced in the staged logic.
- Physical definitions of the SX*/GM* files are not staged; field meanings are inferred from
  usage.
- Because completed candidate records no longer block the void, voiding a batch also erases
  completed results at application level (status 'A') and session level -- a significant
  business consequence reserved to specially authorised users.

## 12. Considerations for Modernisation

- Decide explicitly whether error 03 / the completed-record rejection should be reinstated or
  removed; today the code carries dead logic.
- Reconcile the Cmd 03 header-found / header-not-found branches with the message texts.
- The cross-batch fundamental-exam scan re-reads detail rows per voided row; an indexed
  lookup would be cheaper.
- Parameterise the authority program name and the special-authority profile list instead of
  relying on header comments.
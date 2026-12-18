# Merge Teacher Relief Payment Adjustment
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Merge
Teacher Relief Payment Adjustment module (STC725CL/STC725) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

**Staged source references:** STC725CL.CLP, STC725.RPG, STC725FM.DSPF (record formats
SCRN1, SCRN2) -- confirmed from local read of
01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\. Callee sources STC543
and STC544 confirmed from 01_SOURCE_FILE\_SUBPROGRAMS\.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Merge Teacher Relief Payment Adjustment module prepares a teacher relief adjustment
batch for a payroll month and merges it into a teacher payroll payment batch. The screen
shows the payroll year/month that the system has computed automatically (the current
month, or the next month once the payroll processing day for the current month has
arrived) and a payroll batch number. The user can search for an existing adjustment
batch (Cmd03 -- the selection is validated but NOT merged) or create a new one (Cmd09).
The merge is initiated only through the Cmd09 flow: the shared batch-creation program
creates a Class Relief batch, a pop-up window then displays the created batch number,
and pressing Cmd07 on that window validates the batch and merges it. Before merging,
the module verifies that the batch exists, is a "NEW Adjustment Batch" (status N),
belongs to the current payroll period, is of the Class Relief type, and that the user
has authority for the batch's school. The actual merge is delegated to the merge
program (STC726). STC725 itself writes no data. (The "Cmd 07 = Accept" label on the
main screen has no dedicated handler in the source and behaves as Enter -- see BR-008
and BR-012.)

> **Naming note:** the RPG header comment calls the program "Branch Head Approval of
> Teacher Class Relief Payment by Payroll Yr/Mth." -- the menu name
> "Merge Teacher Relief Payment Adjustment" is used throughout this documentation.

| Property | Value |
|---|---|
| Module Name | Merge Teacher Relief Payment Adjustment |
| Primary Program | STC725 |
| Controller | STC725CL |
| Screen File | STC725FM |
| DDS Record Formats | SCRN1 (main screen), SCRN2 (created-batch confirmation window) |
| Primary Database File | STCPRH (teacher payroll transaction header) -- read-only in this module |
| Reference Files | SGMTRD (teacher payroll processing dates), SCHUAL (user access level control), MENUCTL |
| Business Area | Music School Administration -- Teacher Leave / Class Relief / Payroll |

---

## 2. How to Access This Module

This module is accessed from the teacher leave / class relief (payroll adjustment) menu
area (the exact menu option number is Unable to determine from source code). Access
requires a registered school user with access level 1 or higher; the check runs silently
before the screen opens. The authenticated user number is passed to the program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the payroll adjustment menu area |
| 3 | Select the Merge Teacher Relief Payment Adjustment option |
| 4 | The system silently checks the school user registration and access level (minimum 1) |
| 5 | If authorised, the screen opens showing the computed payroll year/month and a batch number field |
| 6 | If not authorised, the program ends silently and the user returns to the menu |

---

## 3. User Stories

Full stories with acceptance criteria are in `STC725-User-Stories.md`.

1. US-001 -- Secure access to the module
2. US-002 -- See the payroll period that is currently payable
3. US-003 -- Find an existing adjustment batch
4. US-004 -- Create a new class relief adjustment batch
5. US-005 -- Merge a validated batch into payroll
6. US-006 -- Be protected from merging the wrong batch

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered school user account can open this module. The CL
controller calls the school-user authority check before showing any screen; on failure
the program ends silently with no message. The authenticated user number is passed to
the main program.

Source: STC725CL.CLP lines 20-29 -- RTVUSRPRF; CALL SGM580 with 'SCH', MINLVL=1, program name 'STC725'; silent exit unless the returned code is 'OK'; CALL STC725 with the user number.

### BR-002: The Payroll Month Is Computed, Not Entered

**Rule:** The "Teacher Payrol Yr/Mth" field is display-only. It is computed at start-up
as the current year/month; if today is on or after the payroll processing day for the
current month (from the teacher payroll processing dates file), the payroll month rolls
forward to the next month, including the December-to-January year rollover. The user
cannot change the value on screen.

Source: STC725.RPG lines 50-72 -- the day and the current YYYYMM are extracted from the system date; CHAIN SGMTRD for the current month; if day >= payroll processing day, add 1 to the month and (when the month part exceeds 12) add 88 for the year rollover; STC725FM.DSPF shows the field as output-only (no B indicator).

### BR-003: The Current Month's Payroll Date Record Is Mandatory at Start-Up

**Rule:** The teacher payroll processing dates file must contain a record for the current
year/month; otherwise the screen opens with the error "Payroll payment date for current
month not found." and the batch field highlighted -- the module cannot compute the
payroll month without it. The check is repeated at the top of every screen refresh, so
if the record is removed while the screen is open the error reappears on every refresh
and the user can only leave with Cmd01.

Source: STC725.RPG lines 54-60 -- CHAIN SGMTRD by the current YYYYMM; not found raises ERR,11 with the field highlight. The same check is repeated at the top of every screen-refresh loop (lines 84-89, added 250121): if the record is removed while the screen is open, the user is met with the error on every refresh and can only leave with Cmd01.

### BR-004: Cmd03 Searches Existing Adjustment Batches

**Rule:** Cmd03 (Search Batch#) opens the shared teacher adjustment batch search. The
search is restricted to batches of the current calendar year/month with status N (new)
only, and shows each batch's type description. Note the search uses the current
calendar month, while the merge validation (BR-007) requires the computed payroll
month: once the payroll processing day has passed (so the payroll month is already the
next month), batches found by the search will fail the "not for current Payroll period"
check at merge time. In the search, the user marks a row with "X" and presses Enter;
the batch number is returned and filled into the Payroll Batch Number field, then
immediately validated (see BR-007) and the screen re-displays. Note the Cmd03 selection
validates only -- it does NOT start a merge (the merge path is BR-008).
Cancelling the search (Cmd01 in the search) returns the value that was passed in: on a
fresh screen that is zero, which then produces "Payroll Batch# must not be BLANK."; if
a number was already on screen it is restored and re-validated.

Source: STC725.RPG lines 94-105 -- CALL STC544 with the batch number (in/out), the current calendar YYYYMM, and the user number; on a non-zero return EXSR CHKACC then GOTO START (no merge call). STC544 source (01_SOURCE_FILE\_SUBPROGRAMS) -- status N filter, STPMTH filtered against the passed month, "X" row + Enter returns the batch number, Cmd01 restores the passed-in value.

### BR-005: Cmd09 Creates a New Class Relief Adjustment Batch

**Rule:** Cmd09 (CrtNewBatch#) hands over to the shared batch-creation program (STC543),
whose screen lets the user choose one of the authorised schools (Cmd02 in that screen
opens the authorised-store search). Pressing Cmd07 there creates a new teacher
adjustment batch of type 1 (Class Relief) in status N (new) for the computed payroll
month, with the next available batch number. Control then returns and a pop-up window
displays "You have created Teacher Adjustment Batch# : <number>" and waits for Cmd07
(to Continue); pressing Cmd07 on the window validates the batch (BR-007) and the merge
(BR-008) proceeds. Cancelling the creation (Cmd01 in the creation screen) simply
returns to the main screen with no batch number and nothing created.

Source: STC725.RPG lines 109-137 -- CALL STC543 with user number, school number, batch number, payroll month, status, new flag 'A', command key, and adjustment type '1'; when the returned key is 'KG' (created), EXFMT SCRN2 shows the created batch number in a window until Cmd07, then GOTO NEXTS; STC543 source confirms creation of the STCPRH record (next batch number, type 1, status N, payroll month, chosen school) and the default-school routine.

### BR-006: The On-Screen Warnings Advise the User Before Merging

**Rule:** The screen displays a reverse-image reminder to "Please Check your leave
application and relief payment details before you merge relief payment into payment
batch" and a pink blinking warning that "VOID/CHANGE OF PAYMENT ADJUSTMENT - IS NOT
ALLOW AFTER MERGE". These communicate, in screen text, that merging is a one-way action
for the adjustment.

Source: STC725FM.DSPF lines 62-71 -- the two warning blocks on SCRN1 (reverse image at rows 14-15; pink blinking at row 17).

### BR-007: Six-Part Batch Validation (CHKACC)

**Rule:** Before any merge, the batch number must pass six checks: (1) it must not be
blank; (2) the batch must exist in the teacher payroll transaction header file; (3) its
status must be N ("NEW Adjustment Batch"); (4) its payroll month must equal the computed
current payroll period; (5) the user must have an access-level record for the batch's
school; and (6) the batch type must be 1 (Class Relief) -- batches of any other type
cannot be merged from this module. Each failure shows its specific error and returns to
the screen. This validation also runs when a batch is selected through the Cmd03
search -- in that case it validates only; it does not start a merge.

Source: STC725.RPG CHKACC subroutine, lines 162-206 -- PBTH# = 0 (ERR,3); CHAIN STCPRH (ERR,6); STPSTS <> 'N' (ERR,7); STPMTH <> computed payroll month (ERR,9); CHAIN SCHUAL by user number + school (ERR,8); STPTYP <> '1' (ERR,10). CHKACC is entered from two places: the Cmd03 selection path (lines 101-104) and the merge path (line 148).

### BR-008: The Merge Is Delegated to STC726 and Is Initiated Only by the Create Flow

**Rule:** The merge is reached only through the Cmd09 flow: after STC543 creates the
batch, the confirmation window (SCRN2) is shown, and Cmd07 pressed on that window leads
to the validation (BR-007) and then to the merge call. STC726 is called with the user
number, the computed payroll month, and the batch number; the relief payment records
are merged into the payroll batch inside that program. STC725 performs no merge of its
own and re-displays the main screen afterwards.

Source: STC725.RPG lines 126-132 (CMDKEY = 'KG' after creation -> EXFMT SCRN2 -> on window Cmd07 GOTO NEXTS) and lines 147-155 -- NEXTS: EXSR CHKACC; CALL STC726 with user number, payroll month, batch number; GOTO START.

### BR-012: The Main-Screen "Cmd 07 = Accept" Has No Dedicated Handler

**Rule:** The main screen shows the label "Cmd 07 = Accept", but the RPG contains no
Cmd07 action for the main screen: pressing Cmd07 behaves exactly like Enter. With a
blank batch number this yields "Payroll Batch# must not be BLANK."; otherwise the
screen simply re-displays. One exception: because the "batch created" flag set by a
successful Cmd09 creation is never reset during the program run, an Enter or Cmd07
pressed after a merge can fall through to the merge path again, re-running the
validation and re-calling STC726 for the batch still shown on screen (the re-call is
then blocked only if STC726 has already moved the batch out of status N -- Unable to
determine from source code, STC726 not staged).

Source: STC725.RPG mainline -- no C07 statement in the mainline (CF07 is declared in the DSPF only); lines 139-145 -- PBTH# = 0 check (ERR,3), then `NKG GOTO START` where KG is the create-confirmation flag that stays 'KG' after a successful STC543 return.

### BR-009: This Module Writes No Data Itself

**Rule:** STC725 opens its database files read-only. Batch creation happens inside
STC543 and the merge inside STC726.

Source: STC725.RPG F-specs -- SGMTRD, STCPRH, SCHUAL, MENUCTL opened without update; no write operations in the source.

### BR-010: Four Error Messages Are Defined but Never Used

**Rule:** The error table contains four messages that no active code references:
"Payroll Year/Mth must not be blank." (ERR,1 -- the payroll month is computed, never
blank), "Leave Application# is not exist, please check." (ERR,2 -- no leave application
is handled here), and two student-module leftovers ("Student General Payment record not
exist, please check." ERR,4 and "Pls check who is accessing student before pressing
Cmd 05." ERR,5).

Source: STC725.RPG O-specs lines 211-215 (ERR items 01, 02, 04, 05) -- no C-spec references these items.

### BR-011: The Payroll Month Computation Handles the Year Roll-Over

**Rule:** When the payroll month rolls from December to January, the code adds 88 to the
year/month value (for example 202512 becomes 202601) rather than incrementing the year
separately. This is an implementation detail of the 6-digit YYYYMM representation.

Source: STC725.RPG lines 64-70 -- when the month part exceeds 12 after the +1, PYYMM is increased by 88.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - select module from menu] --> B{School user authority check SGM580, minimum level 1}
    B -->|Fail| C[Exit silently to menu]
    B -->|Pass| D{Payroll processing date exists for current month in SGMTRD}
    D -->|No| E[Show error - payroll payment date for current month not found]
    E --> F{User action on error}
    F -->|Cmd01| G[Exit to menu]
    F -->|Enter| E
    D -->|Yes| H[Compute payroll month - current month, or next month if on or after payroll processing day]
    H --> I[Display screen with computed payroll month and blank batch number]
    I --> J{User action}
    J -->|Cmd01 Return| G
    J -->|Cmd03 Search Batch| K[Open adjustment batch search - current calendar month, status new only]
    K -->|X row selected| L[Validate batch - exists, status new, current period, authorised school, class relief type]
    K -->|Cancelled| M[Value on screen before the search is restored - blank gives the must-not-be-blank error, otherwise re-validated]
    M --> L
    L -->|Invalid| N[Show specific error and redisplay screen]
    N --> I
    L -->|Valid - search path validates only, no merge| I
    J -->|Cmd09 Create New Batch| O[Creation screen - choose authorised school, Cmd07 creates type Class Relief, status new, computed payroll month]
    O -->|Cancelled| I
    O -->|Created| P[Pop-up window with the created batch number - Cmd07 to Continue]
    P --> L
    J -->|Enter or Cmd07 - no dedicated handler on main screen| I
    L -->|Valid - after creation| Q[Call merge program STC726 with user number, payroll month, batch number]
    Q --> I
```

**Figure 1:** STC725 Merge Teacher Relief Payment Adjustment -- main process flow. Note:
the only path into the merge program is the Cmd09 create flow (O -> P -> L -> Q). The
"Cmd 07 = Accept" label on the main screen has no dedicated action in the source; see
BR-012 for the latent re-merge path.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | start-up and every screen refresh | Payroll processing dates (current month) | A record for the current YYYYMM must exist | "Payroll payment date for current month not found." |
| V-002 | SCRN1 | Payroll Batch Number | Must not be blank when the screen falls through to validation (Enter / Cmd07, or a search that returned nothing) | "Payroll Batch# must not be BLANK." |
| V-003 | SCRN1 | Payroll Batch Number | Batch must exist in the payroll transaction header | "Payroll Batch# is not EXIST, please check." |
| V-004 | SCRN1 | Batch status | Must be N (NEW Adjustment Batch) | "Batch# is not 'NEW Adjustment Batch', access not allowed." |
| V-005 | SCRN1 | Batch payroll month | Must equal the computed current payroll period | "Payroll Batch selected is not for current Payroll period." |
| V-006 | SCRN1 | User authority | An access record for the user and the batch's school must exist | "You have no authority to access the Payroll Batch." |
| V-007 | SCRN1 | Batch type | Must be 1 (Class Relief) | "Payroll Batch is NOT for Class Relief, Merge not allowed." |

---

## 7. Data Entities

### Teacher Payroll Transaction Header (STCPRH)

**Purpose:** One record per teacher payroll adjustment/payment batch. Read-only in this
module: the batch number is validated against it, and batches are created here by the
called program STC543.

| Business Field Name | Description |
|---|---|
| Payroll Batch Number | Unique batch number (8-digit); key of the file |
| Payroll Month | The batch's payroll year/month (6-digit YYYYMM form); must match the computed current period |
| Transaction Type | Batch type; 1 = Class Relief (only type 1 can be merged from this module; other types 2-7 exist in the wider system) |
| Transaction Status | Batch status; N = NEW Adjustment Batch (the mergeable state) |
| Store Number | The school the batch belongs to; the user must have authority for it |
| Batch Amount | Cumulative batch amount (zero at creation) |
| Created / Approved / Processed audit | Date, time, and user for each stage of the batch |

Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf`.

### Teacher Payroll Processing Dates (SGMTRD)

**Purpose:** One record per processing year/month holding the payroll and royalty
processing days. This module reads the current month's record to obtain the payroll
processing day, which drives the payroll month computation.

| Business Field Name | Description |
|---|---|
| Processing Yr/Mth | Key of the file (6-digit YYYYMM) |
| Payroll Processing Day | The day of the month when payroll processing occurs; the roll-forward threshold |
| Royalty Processing Day | Not used by this module |

Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf`.

### User Access Level Control (SCHUAL)

**Purpose:** Registers which user numbers may work with which schools, at which access
level. This module chains it with the user number and the batch's school to gate the
merge.

| Business Field Name | Description |
|---|---|
| User Number | Part of the key (together with school) |
| Store Number | Part of the key |
| User Access Level | Numeric access level (used by other programs in this family; this module only checks existence) |
| Default Flag | Marks the user's default school (used by the batch-creation program) |

Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (MINLVL=1) -- called by STC725CL | Available |
| STC544 | Teacher adjustment batch search (batch# in/out, current calendar YYYYMM, user#; returns the selected batch# on an "X" row + Enter, or the passed-in value on cancel) | Available |
| STC543 | Teacher adjustment batch creation (user#, school#, batch#, payroll month, status, new flag, command key, adjustment type 1) | Available |
| STC726 | Merge of the adjustment batch into payroll (user#, payroll month, batch#) | Not found |
| DAT508 | Retrieve the current screen date with century | Available |
| DAT507 | Date format conversion (day-month-year to year-month-day) | Available (CTLSRC) |

Programs called by STC543/STC544 (documented for completeness): SGM526 (authorised
store search -- Not found), SGM527 (school authority check -- Available), TBLF03 / TBLF04
(code/description lookups -- Available (MMSRC)), DATE10 (screen date -- Available
(CTLSRC)), STC739 (batch detail view, on "I" in the search -- Not found).

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMTRD | Read (chain current YYYYMM, at start-up and every screen refresh) | Payroll processing day |
| STCPRH | Read (chain by batch#) | Batch validation (creation happens in STC543) |
| SCHUAL | Read (chain user# + school#) | Merge authority check |
| MENUCTL | Read (chain 1) | Screen header/footer text |
| STC725FM | Read/Write (display) | SCRN1 + SCRN2 window |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC725CL with 'SCH' user type and MINLVL=1; silent exit on failure |
| Merge-level authority | CHAIN SCHUAL by user number + batch school -- the user must have an access record for the batch's school (existence check only; the level value is not compared in this module) |
| Period scoping | Only batches of the computed current payroll period can be merged |
| Type scoping | Only Class Relief (type 1) batches can be merged from this module |
| Record locking | None in this module; all files are opened read-only |
| Audit trail | None written by STC725; batch creation writes the "created by" audit inside STC543; merge-side audit (if any) happens inside STC726 (Unable to determine from source code -- STC726 not staged) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each); eleven are defined, four of which are never displayed.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Payroll Year/Mth must not be blank." | Defined, but the payroll month is computed (never blank) -- not reachable in normal operation | SCRN1 row 20 |
| ERR,2 | "Leave Application# is not exist, please check." | Defined but never referenced in the active code | -- |
| ERR,3 | "Payroll Batch# must not be BLANK." | Batch number blank when the screen falls through to validation (Enter / Cmd07, or a search that returned nothing) | SCRN1 row 20; field highlighted |
| ERR,4 | "Student General Payment record not exist, please check." | Defined but never referenced -- student-module leftover | -- |
| ERR,5 | "Pls check who is accessing student before pressing Cmd 05." | Defined but never referenced -- student-module leftover (no Cmd05 on this screen) | -- |
| ERR,6 | "Payroll Batch# is not EXIST, please check." | Batch number not in the payroll transaction header | SCRN1 row 20; field highlighted |
| ERR,7 | "Batch# is not 'NEW Adjustment Batch', access not allowed." | Batch status is not N | SCRN1 row 20; field highlighted |
| ERR,8 | "You have no authority to access the Payroll Batch." | No access record for the user and the batch's school | SCRN1 row 20; field highlighted |
| ERR,9 | "Payroll Batch selected is not for current Payroll period." | Batch payroll month differs from the computed period | SCRN1 row 20; field highlighted |
| ERR,10 | "Payroll Batch is NOT for Class Relief, Merge not allowed." | Batch type is not 1 (Class Relief) | SCRN1 row 20; field highlighted |
| ERR,11 | "Payroll payment date for current month not found." | No SGMTRD record for the current month -- at start-up and on every later screen refresh | SCRN1 row 20; field highlighted |

> **Note:** ERR,6 uses the wording "is not EXIST". This is preserved verbatim as it
> appears in the source code and in the running system.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Merge program STC726 source not available | The actual merge (what is combined into the payroll batch, validations, audit, downstream effects) happens inside STC726, whose source was not found in the staged BIBASSRC sources. The business effect of a successful merge (Cmd07 on the creation confirmation window) cannot be documented until STC726 is reviewed. | BR-008 |
| One-way merge warning is screen text only | "VOID/CHANGE OF PAYMENT ADJUSTMENT - IS NOT ALLOW AFTER MERGE" is displayed as a warning; the source of this module contains no enforcement of that rule -- enforcement (if any) would live in STC726 or downstream. | BR-006 |
| No main-screen Cmd07 handler; latent re-merge | The main screen's "Cmd 07 = Accept" label has no dedicated action; pressing it behaves as Enter. The "batch created" flag lingers for the life of the program run, so after a create + merge, a plain Enter or Cmd07 re-runs the validation and re-calls STC726 for the batch still on screen -- whether that is harmful depends on whether STC726 moves the batch out of status N (source not staged). | BR-012 |
| Search cancellation is a restore, not a no-op | Cancelling the Cmd03 search restores the value that was on the screen before the search: on a fresh screen this produces the "must not be BLANK" error; if a number was on screen it is restored and re-validated. Minor usability defect. | BR-004 |
| Unused and template error messages | ERR,1, ERR,2, ERR,4, ERR,5 are defined but cannot be displayed (student-module leftovers / unreachable). | BR-010 |
| Payroll-date check repeated on every refresh | The SGMTRD check re-runs at the top of each screen refresh (added 250121): if the record is removed while the screen is open, the user is held on the error screen and can only leave with Cmd01. | BR-003 |
| Merge authority is an existence check only | The SCHUAL check verifies that an access record exists for the user and the batch's school; the access-level value is not compared in this module. | BR-007 |
| Header comment disagrees with the menu name | The RPG header describes the program as "Branch Head Approval of Teacher Class Relief Payment by Payroll Yr/Mth."; the running menu name is "Merge Teacher Relief Payment Adjustment". | -- |

---

## 12. Considerations for Modernisation

1. **Recover or re-specify STC726.** The merge program's source is missing from the
   source library; the merge behaviour (including whether "no void/change after merge"
   is enforced) cannot be migrated without it.

2. **Make search cancellation a clean no-op.** Cancelling the Cmd03 search restores the
   previous screen value, which on a fresh screen triggers the "must not be BLANK"
   error; cancel should leave the screen state unchanged without an error.

3. **Compare the access level, not just existence.** The merge gate should evaluate the
   user's access level for the batch's school against a required level, rather than
   only checking that an access record exists.

4. **Implement (or relabel) the main-screen Cmd07.** The "Cmd 07 = Accept" label has no
   dedicated action; either give it a defined behaviour or relabel it, and reset the
   "batch created" flag after the merge so a later Enter/Cmd07 cannot re-invoke the
   merge program (BR-012).

5. **Clean up the error table and dead code.** Remove the four unused messages
   (ERR,1, ERR,2, ERR,4, ERR,5).

6. **Align the header documentation with the menu name.** Update the program header
   comment to the current module name.

7. **Replace shared date utilities with built-in date handling.** The payroll month
   arithmetic (including the +88 year rollover) would be clearer with native date
   built-ins.

8. **Surface the batch details on the main screen.** After a search or creation, the
   screen shows only the batch number; adding type, school, status, and amount would let
   the user verify the batch before merging.

---

*End of STC725 Business Rules Wiki (Business View v2.0)*
*Source files: STC725CL.CLP (31 lines), STC725.RPG (221 lines), STC725FM.DSPF (87 lines) -- 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\*
*Callee sources: 01_SOURCE_FILE\_SUBPROGRAMS\STC543.rpg, STC544.rpg*
*Document standard: Business View v2 | December 2026*

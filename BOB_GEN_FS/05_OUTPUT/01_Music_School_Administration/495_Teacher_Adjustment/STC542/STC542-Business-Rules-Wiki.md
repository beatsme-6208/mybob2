# Teacher Adjustment
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Adjustment module (STC542, controller STC542CL) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The Teacher Adjustment module is the control screen for Teacher Payroll Adjustment batches.
A batch groups individual teacher adjustment lines (class relief, adjustments, examiner
fees, teacher incentives, token payments, student leave relief, and teacher exam grade
incentives). This module works on batch HEADERS: it lets an authorised user search a batch,
add a new batch, view the batch header with its totals, maintain the batch detail, approve
the batch, and view the batch detail read-only. The actual detail maintenance work is
delegated to separate programs (STC543, STC545, STC861, STC739).

**DDS screen references:** SCRN1 (batch number entry / search) and SCRN2 (batch header
view with approve / maintain / view commands) -- confirmed from local read of
01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf.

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

The Teacher Adjustment module lets authorised users control Teacher Payroll Adjustment
batches. Each batch is a header record (batch number, store/school, payment year/month,
transaction type, status, audit trail) with detail records underneath (one line per teacher
adjustment, carrying an adjustment code and an amount).

Two screens:

- **SCRN1 (entry):** enter an Adjustment Batch number. Cmd03 opens the batch search (by
  store); Cmd09 starts a new batch; Cmd05 submits the print listing; Cmd01 returns.
- **SCRN2 (batch header view):** shows batch number, payment year/month, store/school,
  status with its description, adjustment type, batch total amount and number of
  adjustments, plus the created / approved / processed audit trail (user names resolved
  from the School User master). Commands: Cmd02 Maintain Batch Detail, Cmd03 Approve
  Batch, Cmd04 View Batch Detail, Cmd01 return.

Approval is gated by a two-level authority model: the user must pass a school-access check
(shared program SGM527), and the School User's access level to the batch's school is
compared against the Program Access Level Control record for program STC542 -- the user
gets approval rights only at or above the "special access level". Amendment of batch
detail is restricted to ordinary Adjustment-type batches (type 2) that are still in status
"N" and still in the current payment month.

| Property | Value |
|---|---|
| Module Name | Teacher Adjustment |
| Primary Program | STC542 |
| Controller | STC542CL |
| Screen File | STC542FM |
| DDS Record Formats | SCRN1 (batch entry), SCRN2 (batch header view) |
| Primary Database File | STCPRH -- Teacher Payroll Transaction Header |
| Related Files | STCPRD (Teacher Payroll Transaction Detail), SGMTRD (Payroll/Royalty Processing Dates), SCHUSR (School User Master), SCHUALL1 (User-School Access), SCHPAL (Program Access Level Control), TBLSTR (School Master), TBLFLD (Table Fields), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher Payroll |

---

## 2. How to Access This Module

This module is accessed from the Teacher Payroll area of the Music School Administration
menu. The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Adjustment |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program name STC542) |
| 5 | If authorised, SCRN1 (batch entry) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC542-User-Stories.md.

- **US-001:** Secure access to Teacher Adjustment
- **US-002:** Search and load an adjustment batch (Cmd03)
- **US-003:** Add a new adjustment batch (Cmd09)
- **US-004:** Maintain batch detail (Cmd02 on the batch header screen)
- **US-005:** Approve a batch (Cmd03 on the batch header screen)
- **US-006:** View batch detail (Cmd04 on the batch header screen)
- **US-007:** Print the adjustment batch listing (Cmd05)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC542CL) retrieves the IBM i user profile and calls SGM580
(school-user check, program name 'STC542', minimum access level 1) before launching STC542.
If the check fails, the program ends silently with no message.

Source: STC542CL.clp lines 20-29 (RTVUSRPRF, CALL SGM580 with MINLVL=1 and PRGNM='STC542', IF &CANCOD *NE 'OK' GOTO END, CALL STC542 PARM &INNBR).

---

### BR-002: Teacher Payroll Processing Day Must Be Set Up for the Current Month

**Rule:** At program start the system reads the Teacher Payroll/Royalty Processing Dates
file for the current year/month. If no processing date record exists for the current month,
the module refuses to continue.

**Business Impact:**
- Fail: "Teacher Payroll Processing Day not being set up !" is shown and the user stays on
  the entry screen.

Source: STC542.rpg lines 108-114 (CHAIN SGMTRD on CURYM; not found -> ERR,10, GOTO START).

---

### BR-003: The Approval Month Rolls Over After the Payroll Processing Day

**Rule:** The month against which approvals are validated ("payment month") is the current
system month, UNLESS today's day-of-month has reached or passed the payroll processing day
for the current month -- in that case the payment month becomes the NEXT month (with
year-end carry). This implements the business rule "approval is only allowed for the
current month's adjustments" up to the processing day, after which the window rolls to the
next month.

Source: STC542.rpg lines 116-126 (PYYMM = current YYMM; if DAY >= PDAY then PYYMM + 1, with
MTH > 12 corrected by adding 88 to roll the year; WYYMM keeps the true current month).

---

### BR-004: The Batch Must Exist

**Rule:** Whenever a batch number is carried forward (from the search, from the entry
screen, or from the add flow), the batch header is looked up in the Teacher Payroll
Transaction Header file. If it does not exist, the operation is rejected.

**Business Impact:**
- Fail: "Batch record not exist, please check !" is shown and the user returns to the
  entry screen.

Source: STC542.rpg subroutine CHKACC lines 513-518 (CHAIN STCPRH on batch; not found -> ERR,3, GOTO START).

---

### BR-005: The User Must Have Access to the Batch's School

**Rule:** Before a batch can be viewed or actioned, the shared school-access program SGM527
is called with the user's internal number and the batch's school number. If the user is not
authorised for that school, the operation is rejected.

**Business Impact:**
- Fail: "Batch is not accessible, please check your access school !" is shown.

Source: STC542.rpg subroutine CHKACC lines 522-540 (KLIST user + school; CALL SGM527; returned code not 'Y' -> ERR,7).

---

### BR-006: A Program Access Level Control Record Must Exist for STC542

**Rule:** The module requires a Program Access Level Control record keyed on program name
'STC542'. If this control record has not been set up, approval capability cannot be
determined and the user is rejected.

**Business Impact:**
- Fail: "Program Access Level Control record not being set up !" is shown.

Source: STC542.rpg subroutine APPSTS lines 552-572 (CHAIN SCHPAL on PRGNAM='STC542'; not found -> ERR,9).

---

### BR-007: User School Access Level Must Meet the Program Access Level

**Rule:** The user's access level for the batch's school (from the User-School Access
file, filtered to records flagged for this kind of access) is compared with the Program
Access Level Control record: if the user's level is below the required program access
level, the user may not access the school's adjustment records at all.

**Business Impact:**
- Fail: "You are not allow to access the school Adjustment records !" is shown.

Source: STC542.rpg subroutine CHKACC lines 526-544 (KLIST user + school with access flag 'Y', CHAIN SCHUALL1) and subroutine APPSTS lines 556-559 (SCHALN < SCHPCL -> ERR,8).

---

### BR-008: Approval Requires the Special Access Level

**Rule:** Only users whose school access level is at or above the "special access level"
recorded in the Program Access Level Control record for STC542 are given the approval
flag. When such a user presses Cmd03 (Approve Batch) on the batch header screen, the
module calls the batch action program to action the batch. Users without the flag are
refused.

**Business Impact:**
- Fail: "Sorry, you are not authorised to Approve the batch !" is shown.

Source: STC542.rpg subroutine APPSTS lines 561-564 (SCHALN >= SCHPSL -> APPFLG='A') and lines 289-334 (KC handler: APPFLG not blank -> action program; else ERR,11).

---

### BR-009: Batch Detail Maintenance Is Restricted to Status "N" Batches in the Current Payment Month

**Rule:** Cmd02 (Maintain Batch Detail) on the batch header screen is only accepted when
the batch status is "N" (the module's internal "approval not yet given" condition) AND the
batch payment month equals the current system month. Past-month batches may not be
maintained.

**Business Impact:**
- Status not "N": the maintain path is not entered (the approval flag check fails and the
  screen simply redisplays).
- Past month: "Sorry, you are not allowed to MAINTAIN records !" is shown.

Source: STC542.rpg lines 225-239 (APPOK blank required; PYYMM <> WYYMM -> ERR,12) and subroutine RTRBTH lines 463-466 (APPOK='A' whenever batch status <> 'N').

---

### BR-010: Only Ordinary Adjustment Batches May Be Amended

**Rule:** The batch header carries a Payroll Transaction Type. Only type 2 (Adjustment)
batches may have their detail maintained. Batches of type 1 (Class Relief), 3 (Examiner
Fee), 4 (Teacher Incentive), 5 (Token Payment), 6 (Student Leave Relief) and 7 (Teacher
Exam Grade Incentive) are read-only for amendment because their amounts are computed by
their own source processes.

**Business Impact:**
- Fail: "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." is shown.

Source: STC542.rpg subroutine RTRBTH lines 424-433 (ALLOWA='N' for types 1,3,4,5,6,7) and lines 228-232 (ALLOWA='N' -> ERR,13).

---

### BR-011: Batches Past the Approval Period Show an Error (but Processing Continues)

**Rule:** When Cmd03 (Approve Batch) is pressed on a batch whose payment month is earlier
than the current system month, the message "Batch past approval period.Not allow to
approve." is displayed. HOWEVER, in the current staged source the follow-on statements that
would return to the screen (set error indicator and GOTO) are COMMENTED OUT (modification
dated 18 Sep 2025 in the source header area), so processing FALLS THROUGH into the approve
action after the message is shown. This is flagged as a business risk (see Known Gaps).

Source: STC542.rpg lines 283-287 (STPMTH < WYYMM -> MOVEL ERR,15; the SETON and GOTO TAG02 lines carry comment markers).

---

### BR-012: Add Batch (Cmd09) Delegates to the Add-Record Program

**Rule:** Cmd09 (Add Batch) on the entry screen zeroes the batch number, sets a new-record
flag and the adjustment-type parameter to "2" (Adjustment), and calls the add-record
program STC543, passing the user number, batch number, payment month, store/school, status,
new-record flag, command key and adjustment type. When STC543 returns the "Cmd07 pressed"
command code, the module proceeds to the batch action point; any other return code goes
back to the entry screen.

Source: STC542.rpg lines 166-198 (KI handler: CALL STC543 with ten parameters including ADJUST='2'; CMDKEY='KG' -> ADDREC).

---

### BR-013: Batch Action Processing Is Delegated, and Routed by School for Education

**Rule:** The module itself never writes batch detail. At the batch action point it calls
STC545 (batch detail maintenance / action) -- or STC861 instead when the batch's school is
150 (the Education school), because that variant also handles project codes -- passing the
batch number, payment month, school, status, totals, flags, user number, approval flag and
amendment-allowance flag. After the call the batch header is re-read and the header screen
redisplays.

Source: STC542.rpg lines 241-275 (ADDREC tag: SNUM=150 -> CALL STC861, else CALL STC545; both with eleven parameters; then EXSR RTRBTH; GOTO TAG02).

---

### BR-014: View Batch Detail (Cmd04) Delegates to the Detail View Program

**Rule:** Cmd04 on the batch header screen calls the batch detail viewer STC739 with the
batch number and the user number, then returns to the header screen. A type restriction
that used to limit viewing to Teacher Medical Relief batches was commented out in 2011
("Allow all types of adj to view details"), so all batch types can be viewed.

Source: STC542.rpg lines 339-356 (KD handler: commented-out STPTYP check lines 340-344; CALL STC739 PARM BATCH, INNUMB; GOTO TAG02).

---

### BR-015: Search (Cmd03) Uses the Batch Search Program and Loads the Picked Batch

**Rule:** Cmd03 on the entry screen calls the batch search program STC544, passing the
batch number field, the current year/month, and the user number. If the user picks a batch
(batch number returned non-zero), the module runs its access checks and moves to the batch
header screen. A zero return (cancel) leaves the user on the entry screen.

Source: STC542.rpg lines 142-153 (KC handler on SCRN1: CALL STC544; BATCH <> 0 -> EXSR CHKACC, GOTO TAG01).

---

### BR-016: Print (Cmd05) Calls the Print Listing Controller

**Rule:** Cmd05 on the entry screen calls the print controller STC546CL, then returns to
the entry screen. The listing contents and layout are defined inside that program.

Source: STC542.rpg lines 157-161 (KE handler: CALL STC546CL; GOTO START).

---

### BR-017: Batch Totals Are Computed from the Detail Records

**Rule:** Every time the batch header screen is (re)built, the module totals the batch: it
reads all detail records of the batch in sequence, accumulates the transaction amounts into
the batch total, and takes the total number of adjustments from the last detail sequence
number read.

Source: STC542.rpg subroutine RTRBTH lines 491-506 (SETLL/READ STCPRD loop; WRKAMT + STPAMT; TOTNUM = STPSEQ of last record; TOTAMT = WRKAMT).

---

### BR-018: Status and User Names Are Resolved from Reference Files

**Rule:** The batch status code is translated to a description through the Table Fields
file (key: field name 'STPSTS' + status value); the created / approved / processed user
numbers are translated to names through the School User master. Missing reference records
leave the description / name blank -- no error is raised on the header screen.

Source: STC542.rpg subroutine RTRBTH lines 435-487 (RTRSTS KLIST -> CHAIN TBLFLD, found -> SDSC=TBLDSC else blank; three CHAINs on SCHUSR for CRENAM / APRNAM / PRONAM).

---

### BR-019: Dates Are Stored as Year-Month-Day and Displayed as Day/Month/Year

**Rule:** The batch header stores created, approved and processed dates as 8-digit
year-month-day numerics; the header screen shows them as day/month/year via the shared
date conversion utility (DAT507). (Note: the processed-date conversion in the source runs
in the opposite direction from the other two -- see Technical Observations in the
Functional Specification.)

Source: STC542.rpg subroutine RTRBTH lines 445-475 (three DAT507 calls).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Adjustment] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Read payroll processing day from SGMTRD for current month]
    D --> E{Processing day set up?}
    E -- no --> F[Error: Teacher Payroll Processing Day not being set up] --> G[SCRN1: batch entry screen]
    E -- yes --> H{Today at or past processing day?}
    H -- yes --> I[Payment month rolls to next month] --> G
    H -- no --> J[Payment month stays current month] --> G
    G --> K{User action on SCRN1}
    K -- Cmd01 Return --> L[Exit module]
    K -- Cmd03 Srch Adjustm Batch --> M[Open batch search STC544] --> N{Batch picked?}
    N -- no --> G
    N -- yes --> O[Access checks: batch exists, school access, program access level]
    K -- Cmd05 Print --> P[Call print controller STC546CL] --> G
    K -- Cmd09 Add Batch --> Q[Call add-record program STC543, type 2 Adjustment] --> R{Cmd07 returned?}
    R -- no --> G
    R -- yes --> S[Batch action point]
    K -- Enter with batch number --> T[Batch number must not be zero, else error] --> G
    O -- pass --> U[SCRN2: batch header screen with totals and audit trail]
    U --> V{User action on SCRN2}
    V -- Cmd01 Return --> G
    V -- Cmd02 Maint Batch Detail --> W{Status N and current month and type 2?}
    W -- no --> X[Error: not allowed to maintain] --> U
    W -- yes --> S
    V -- Cmd03 Approve Batch --> Y{Payment month before current month?}
    Y -- yes --> Z[Show error: batch past approval period, then processing continues] --> AA{Approval flag set for user?}
    Y -- no --> AA
    AA -- no --> AB[Error: not authorised to Approve the batch] --> U
    AA -- yes --> S
    V -- Cmd04 View Batch Detail --> AC[Call detail viewer STC739] --> U
    S --> AD{School is 150 Education?}
    AD -- yes --> AE[Call STC861 with project-code handling] --> AF[Re-read header, redisplay SCRN2]
    AD -- no --> AG[Call STC545] --> AF
```

Narrative:

1. The user selects the module from the menu. STC542CL performs the SGM580 School User
   check (minimum level 1). On failure the program ends silently.
2. STC542 reads the payroll processing day for the current month from SGMTRD (missing ->
   error) and computes the approval payment month (rolls to next month once the processing
   day is reached).
3. SCRN1 opens. The user searches a batch (Cmd03 -> STC544), adds a batch (Cmd09 ->
   STC543), prints (Cmd05 -> STC546CL), or exits (Cmd01).
4. Once a batch is loaded, SCRN2 shows the header with totals and audit trail. From there
   the user maintains detail (Cmd02, restricted), approves (Cmd03, authority-checked), or
   views detail (Cmd04 -> STC739).
5. All write actions funnel to STC545 (or STC861 for school 150); this module only reads
   and validates.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (startup) | SGMTRD record for current month | Payroll processing day must be set up | "Teacher Payroll Processing Day not being set up !" |
| V-002 | SCRN1 | Adjustment Batch# | Must not be zero when carried forward | "Adjustment Batch Number cannot be zero !" |
| V-003 | SCRN1/2 | Batch header | Batch must exist in STCPRH | "Batch record not exist, please check !" |
| V-004 | SCRN1/2 | User + batch school | SGM527 school-access check returns OK | "Batch is not accessible, please check your access school !" |
| V-005 | SCRN1/2 | SCHPAL record 'STC542' | Program access level control must exist | "Program Access Level Control record not being set up !" |
| V-006 | SCRN1/2 | User access level vs SCHPCL | User level must meet program access level | "You are not allow to access the school Adjustment records !" |
| V-007 | SCRN2 | Cmd02 maintain | Batch status must be "N" | Path not entered (screen redisplays) |
| V-008 | SCRN2 | Cmd02 maintain | Batch type must be 2 (Adjustment) | "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." |
| V-009 | SCRN2 | Cmd02 maintain | Payment month must equal current month | "Sorry, you are not allowed to MAINTAIN records !" |
| V-010 | SCRN2 | Cmd03 approve | User must hold the special access level (approval flag) | "Sorry, you are not authorised to Approve the batch !" |
| V-011 | SCRN2 | Cmd03 approve | Batch month vs current month | "Batch past approval period.Not allow to approve." (shown, but see BR-011 -- processing continues) |

---

## 7. Data Entities

### Teacher Payroll Transaction Header (STCPRH)

**Purpose:** The central entity. One record per adjustment batch: batch number (key),
store number, payment year/month, batch amount, payroll transaction type (1=Class Relief,
2=Adjustment, 3=Examiner Fee, 4=Teacher Incentive, 5=Token Payment, 6=Student Leave
Relief, 7=Teacher Exam Grade Incentive), transaction status, and created / approved /
processed audit stamps. Read by this module; all writes happen in the delegated programs.

### Teacher Payroll Transaction Detail (STCPRD)

**Purpose:** Detail lines of a batch, keyed batch number + sequence: teacher number,
adjustment base, adjustment code, transaction amount, record status, process flag. Read by
this module for totals.

### Teacher Payroll/Royalty Processing Dates (SGMTRD)

**Purpose:** Per year/month, the payroll processing day (and royalty processing day). Used
to decide when the approval month rolls over.

### School User Master (SCHUSR)

**Purpose:** Internal user register; supplies user names for the audit trail.

### User-School Access (SCHUALL1 logical over SCHUAL)

**Purpose:** Per user + school, the access flag and access level used by the approval
authority checks.

### Program Access Level Control (SCHPAL)

**Purpose:** Per program name, the required program access level and the special access
level. Record for program 'STC542' drives approval authority.

### School Master (TBLSTR)

**Purpose:** Store/school register; supplies the school short name shown on the header
screen.

### Table Fields (TBLFLD)

**Purpose:** Generic code-value description table; translates the batch status code into
its description.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC542'), called by STC542CL | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC544 | Batch search by store (Cmd03) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC546CL | Print listing controller (Cmd05) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC543 | Add individual adjustment record (Cmd09) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC545 | Batch detail maintenance / action program | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC861 | Batch action variant for school 150 (Education, with project codes) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC739 | Batch detail viewer (Cmd04) | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM527 | User-school access check | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| SBMPGM | Batch job submission (not called directly by STC542; used inside delegated programs) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCPRH | Read (keyed chain) | Batch headers; writes delegated to STC545/STC861 |
| STCPRD | Read (sequential within batch) | Detail totals |
| SGMTRD | Read (keyed chain) | Payroll processing day |
| SCHUSR | Read (keyed chain) | User name resolution |
| SCHUALL1 | Read (keyed chain) | User-school access level |
| SCHPAL | Read (keyed chain) | Program access level for STC542 |
| TBLSTR | Read (keyed chain) | School short name |
| TBLFLD | Read (keyed chain) | Status description |
| MENUCTL | Read | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC542CL with MINLVL=1 and PRGNM='STC542' |
| Batch access | SGM527 user+school check on every batch load |
| Approval authority | Two levels from SCHPAL: program access level (access at all) and special access level (approval flag). Only users at or above the special level may approve |
| Amendment authority | Restricted by batch status ("N" only), batch type (2 only) and payment month (current only) -- independent of user level |
| Write authority | No direct writes in this module; STC545/STC861/STC543 perform all file updates |
| Delete | No delete function in this module |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Adjustment Batch Number cannot be zero !" | Batch number zero carried forward from the entry screen |
| ERR,3 | "Batch record not exist, please check !" | Batch header not found in STCPRH |
| ERR,7 | "Batch is not accessible, please check your access school !" | SGM527 school-access check failed |
| ERR,8 | "You are not allow to access the school Adjustment records !" | User level below the program access level |
| ERR,9 | "Program Access Level Control record not being set up !" | No SCHPAL record for program STC542 |
| ERR,10 | "Teacher Payroll Processing Day not being set up !" | No SGMTRD record for the current month at startup |
| ERR,11 | "Sorry, you are not authorised to Approve the batch !" | Cmd03 approve without the approval flag |
| ERR,12 | "Sorry, you are not allowed to MAINTAIN records !" | Cmd02 maintain on a past-month batch |
| ERR,13 | "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." | Cmd02 maintain on a non-type-2 batch |
| ERR,15 | "Batch past approval period.Not allow to approve." | Cmd03 approve on a past-month batch (message only -- see BR-011) |

> **Note:** ERR,2 ("Please specify adjustment YYYYMM !"), ERR,4 ("Adjustment Code not
> found, please check !"), ERR,5 ("Adjustment Status is not valid, please check !") and
> ERR,6 ("Adjustment Status cannot be blank !") are declared in the array but never
> assigned in the staged source. ERR,14 ("Sorry,This is not Teacher Medical Relief Batch
> cannotView!") belongs to the commented-out view-type check and is also never shown.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Past-period approve guard is disabled | The error message for approving a past-month batch is shown, but the code that would stop processing is commented out (18 Sep 2025 change area). The approve action therefore CONTINUES after the message. This is a live business risk -- past-period batches may still be actioned. | BR-011 |
| Approval flag value quirk | In the approve path the program sets a flag to 'A' and immediately overwrites it with 'V' before calling the action program. The value actually passed to STC545/STC861 on the approve path is 'V'. Whether the downstream program treats 'V' as approve cannot be confirmed without tracing STC545's interpretation. | BR-008 |
| Delegated programs hold the real logic | Batch add (STC543), maintain/action (STC545), Education variant (STC861) and viewer (STC739) are separate programs. Their staged sources exist but their internal rules are documented in their own module sets, not here. | BR-012, BR-013, BR-014 |
| Type-code typo in display text | Type 4 is displayed as "Inctive" (missing a 'n') in the source. Cosmetic only. | BR-010 |
| Processed-date conversion direction | Created and approved dates are converted year-month-day to day-month-year for display, but the processed date is converted day-month-year to year-month-day -- the opposite direction. On the screen the processed date may therefore display inconsistently. | BR-019 |
| Commented-out file and blocks | A file declaration (PTIONS) and an old add-record block (2007/08 era) are commented out in the source; the old Cmd09 flow was replaced in July 2008. | -- |
| Minimum access level hardcoded | MINLVL=1 is fixed in STC542CL; changing it requires a source change and recompile. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Restore or replace the past-period approve guard.** Decide whether approving a
   past-month batch should be blocked (as the message implies) or allowed (as the current
   code does), and make the behaviour match the decision explicitly.

2. **Clarify the approve flag ('A' vs 'V').** The overwrite of the approval flag with 'V'
   in the approve path looks like leftover edit residue. A modernised design should pass
   one unambiguous action code to the action program.

3. **Separate the three write paths.** Add (STC543), maintain (STC545) and approve (also
   STC545/STC861 with different flags) are hard to follow. A single batch-processing
   service with an explicit action parameter would be simpler to test.

4. **Move the school-150 special case into configuration.** The hard-coded test
   "school = 150 means Education variant" should become a per-school setting.

5. **Fix the processed-date conversion** and the "Inctive" display typo.

6. **Make access levels configurable.** MINLVL and the SCHPAL levels are the only knobs;
   a configuration table would remove recompile-dependent changes.

---

*End of STC542 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf*
*Business rules traced to local staged source: STC542CL.clp, STC542.rpg, plus staged references STCPRH.pf, STCPRD.pf, SGMTRD.pf, SCHUSR.pf, SCHUALL1.lf, SCHPAL.pf, TBLSTR.pf, TBLFLD.pf, MENUCTL.pf*
*Document standard: Business View v2 | December 2026**Provenance: copy+adapt of the S401 Teacher Adjustment (401_Teacher_Adjustment\STC542) document set for module S495 (495_Teacher_Adjustment\STC542); S-No metadata updated; spot-checked against staged STC542 sources December 2026.*

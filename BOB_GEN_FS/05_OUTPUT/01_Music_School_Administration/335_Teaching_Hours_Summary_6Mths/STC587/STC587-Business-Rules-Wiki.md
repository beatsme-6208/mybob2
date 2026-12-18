# Teachers Six Months Teaching Hours
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teachers
Six Months Teaching Hours summary module (STC587, controller STC587CL) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module is an **interactive job-submission screen**. The user chooses the scope of a
Teachers Six Months Teaching Hours summary run -- school base, course base, and the report
"month as at" -- picks which of three report variants to include, and optionally schedules
the run for a future date and time. On Accept, the selections are written to a private
work-file member and the controller submits batch job **TCH_SUM** (program STC588JQ) to run
the report generation. On Return (cancel), the private work-file members are deleted and
nothing is submitted.

The batch job program itself (STC588JQ) was NOT staged, so the report content produced by
the batch run is **Unable to determine from source code**.

**Authorisation:** Neither STC587CL nor STC587 calls SGM580 -- there is no SGM580 auth gate
in this module. Entry is controlled by the calling menu and IBM i object authority. Inside
the module, school-base authorisation IS enforced: the shared SGM527 check (user number +
school code) gates both the single-school entry and the "blank = all schools" expansion.

**DDS screen references:** SCRN1 (single selection panel) -- confirmed from local read of
01_SOURCE_FILE\STC587_Teaching_Hours_Summary_6Mths\STC587FM.dspf.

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

The Teachers Six Months Teaching Hours module lets an authorised user submit a batch job
that produces the six-month teaching hours summary for teachers, filtered by school base,
course base, and a "month as at", in one or more report variants.

**What the user selects on the screen:**

| # | Selection | Meaning |
|---|---|---|
| 1 | School Base | One specific school base number, OR blank = all schools the user is authorised for, OR multi-selected via F3 (Multi School) |
| 2 | Course Base | One specific course base number, OR blank = all course bases, OR multi-selected via F4 (Multi Course Base) |
| 3 | Report Month As At | The YYYYMM the summary is generated "as at"; defaults to the current system month; must not be in the future |
| 4 | Report(s) Include | Any combination of: 1. By Teacher # / 2. By School Base, Course Base / 3. By Course Base, School Base (mark with "X"; at least one required) |
| 5 | Run at Date / Run at Time | Optional scheduling: both blank = run immediately; both entered = the job is scheduled for that date/time (must not be in the past) |

**What happens behind the scenes:** the controller STC587CL creates a private member in
each of the two selection work files (School Base Selection work file, Course Base
Selection work file), calls the interactive program STC587, and -- only when the user
accepts -- submits batch job TCH_SUM (program STC588JQ) passing the month as at, the three
report flags, and the private member name. The batch job reads the selections from that
member. If the user cancels, both private members are deleted (ZAPMBR) and no job is
submitted.

| Property | Value |
|---|---|
| Module Name | Teachers Six Months Teaching Hours |
| Primary Program | STC587 (RPG) |
| Controller | STC587CL (CLP) -- work-file member setup, batch submission, cancel cleanup |
| Screen File | STC587FM (SCRN1) |
| Batch Job | TCH_SUM -- program STC588JQ (NOT staged) |
| Job Queue | Resolved at run time via MENU16 system option 9322 |
| Data Files | WRKDLC and WRKDPT (selection work files, private members), TBLSTR (School Base), SGMBSE (Course Base), MENUCTL, MENUPRF, SCHUAL (defined but only referenced by commented-out code) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number was not confirmed from source code (no menu source is staged for this module).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the report/scheduling menu area |
| 3 | Select the Teachers Six Months Teaching Hours option |
| 4 | The selection screen opens, defaulted to the current month as at, school/course base fields showing the "(Blank = ...)" hints |

---

## 3. User Stories

- **US-001: Submit the Six-Month Teaching Hours Summary** -- choose scope and reports and
  submit the batch job.
- **US-002: Restrict the Run to Schools I Am Authorised For** -- blank school base covers
  all my authorised schools; an unauthorised specific school is rejected.
- **US-003: Restrict the Run to a Course Base** -- single course base or all.
- **US-004: Pick the Report Variants** -- choose any of the three sort/summary variants.
- **US-005: Set the Month As At** -- generate the summary as at a chosen (past or current)
  month.
- **US-006: Schedule the Run** -- optionally run the job later at a specific date/time.
- **US-007: Multi-Select Schools / Course Bases** -- use the shared multi-select programs
  instead of typing a single code.
- **US-008: Cancel Without Submitting** -- leave via Return and nothing is submitted; the
  private selection members are deleted.

Full stories, acceptance criteria, and user-interface notes are in the
`STC587-User-Stories.md` document.

---

## 4. Business Rules

### BR-001: Private Work-File Members Isolate Each User's Selection

**Rule:** When the module starts, the controller obtains a unique member name (MBRGET),
adds that member to both selection work files (ADDMBR), and overrides both work files to
the new member (OVRDBF). Every selection written during the session -- whether by the
interactive program or by the multi-select programs -- lands in the user's private member.
The member name is passed to the batch job so it reads exactly this user's selections.

Source: STC587CL -- CALL MBRGET; CALL ADDMBR ('WRKDPT', 'WRKDLC'); OVRDBF FILE(WRKDPT/
WRKDLC) MBR(&MBR1); SBMJOB ... PARM(&ASYMC &REP1 &REP2 &REP3 &MBR1).

### BR-002: No SGM580 Auth Gate in the Controller

**Rule:** STC587CL does not call SGM580 (or any other auth program). Access to the module
is enforced by the calling menu and IBM i object authority. School-level authorisation is
enforced separately inside the module (BR-003, BR-009).

Source: STC587CL -- no CALL to SGM580; STC587.RPG -- no SGM580 call.

### BR-003: School Base -- Single Entry Must Exist and the User Must Be Authorised

**Rule:** If a specific school base number is entered, it must exist in the School Base
table, and the shared SGM527 authority check (internal user number + school code) must
return "Y". Otherwise the run is rejected with an error and the screen redisplays.

**Business Impact:**
- Fail (unknown school): "School selected does not exist."
- Fail (not authorised): "You are not authorised to access this school."

Source: STC587 -- CHKSTR: CHAIN TBLSTR (ERR,1); CALL SGM527 PARM INUSR# / PARM STRNUM /
PARM OUTCDA; if OUTCDA NE 'Y': MOVE ERR,10, SETON 21, GOTO START.

### BR-004: School Base Blank Means "All Authorised Schools"

**Rule:** If the school base field is left blank, the module treats the scope as "all
schools the user is authorised for": it scans the whole School Base table and, for each
school, runs the SGM527 authority check, writing only the authorised schools into the
private School Base Selection work file (selection marker "A"). Unauthorised schools are
skipped silently.

Source: STC587 -- WRTDTA: WTRNUM = 0 branch: SETLL/READ TBLSTR loop; CALL SGM527 per
store; if 'Y' and not already in WRKDLC: write with MTRNUM='A'.

### BR-005: Course Base -- Single Entry Must Exist; Blank Means All

**Rule:** If a specific course base number is entered, it must exist in the Course Base
table, otherwise "Course Base selected does not exist." is shown. If the field is blank,
every course base is written into the private Course Base Selection work file (marker
'Y'). No authority check applies to course bases.

Source: STC587 -- CHKBSE: CHAIN SGMBSE (ERR,9); WRTDTA: WGBNUM <> 0 writes the single
base; WGBNUM = 0 loops SGMBSE and writes every base.

### BR-006: Report Month As At Is Required, Valid, and Not in the Future

**Rule:** The "Report Month As At" (YYYYMM) defaults to the current system month. It must
not be blank, must be a valid YYYYMM calendar month (with year-range validation by the
shared date utility), and must not be later than the current system month.

**Business Impact:**
- Fail: "Month as at must not be blank !", "Month as at must be in YYYYMM format.", the
  date utility's year-range message, or "Month as at must be <= system month."

Source: STC587 -- WASYM IFEQ 0 (ERR,6); SGM525 (ERR,7); DAT506; WASYM IFGT WSYSYM
(ERR,8); INIT: WASYM = system date DIV 100.

### BR-007: At Least One Report Variant Must Be Selected

**Rule:** The user must mark at least one of the three report variants with "X":
1. By Teacher #, 2. By School Base, Course Base, 3. By Course Base, School Base. If none
is marked, the run is rejected.

**Business Impact:**
- Fail: "At least one report must be selected." (the three report fields are highlighted)

Source: STC587 -- WREP1/WREP2/WREP3 all NE 'X' -> SETON 28/29/30, MOVE ERR,11, GOTO
START.

### BR-008: Run At Date/Time -- Both Blank (Immediate) or Both Entered (Scheduled)

**Rule:** The run date and run time must both be blank (job runs immediately after accept)
or both be entered (job is scheduled). A date without a time, or a time without a date,
is rejected.

**Business Impact:**
- Fail (date blank, time entered, or invalid date): "Invalid Run at Date entered."
- Fail (time 0 with a date entered): "Run at Time can only be 0 if the Run at Date is blank."

Source: STC587 -- both zero -> SKIP; WWRUND=0 -> ERR,2; IDATE validation -> ERR,2;
WRUNTM=0 -> ERR,4.

### BR-009: Scheduling Is Validated Against the Current Date and Time

**Rule:** A scheduled run date must not be before the current date. A scheduled run time
must be between 00:00:01 and 23:59:59 with minutes and seconds each 59 or less; and if
the run is scheduled for today, the time must not be earlier than the current system
time.

**Business Impact:**
- Fail (date in the past): "Run at Date cannot be before Current Date."
- Fail (bad time or past time today): "Invalid Run at Time entered."

Source: STC587 -- DAT505/IDATE/DAT506/DATCHG; SCHCEN/SCHDAT vs XCENT/XDATE (ERR,3);
WRUNTM range, XMINUT/XSECND <= 59, and SCHCEN=XCENT AND SCHDAT=XDATE AND WRUNTM <
QTIME (ERR,5).

### BR-010: Multi-Select Schools and Course Bases

**Rule:** F3 (Multi School) opens the shared multi-select school program (SST632), which
clears and repopulates the private School Base Selection work file with the chosen
schools; F4 (Multi Course Base) opens the shared multi-select course base program
(SST681, not staged) for the course bases. When a multi-selection returns "selected", the
corresponding screen field shows "Multi-selected" and is write-protected, and the
interactive program does NOT write its own school/course-base selections on Accept -- the
work-file member already contains what the multi-select program wrote.

Source: STC587 -- *INKC: CALL SST632, MTRNUM='Y' -> SETON 22, WTRNAM='Multi-selected';
*INKD: CALL SST681, MCRBSE='Y' -> SETON 24, WGBBSD='Multi-selected'; UNLCK WRKDPT.
WRTDTA skips each block while indicator 22/24 is on. SST632 source header: writes "the
WRKDLC file. (Multi-Member)"; clears WRKDLC before writing.

### BR-011: Accept Submits the Batch Job; Return Cancels and Cleans Up

**Rule:** On F7 (Accept Selections), after all validations pass, the selections are
written to the private work-file members and the program returns "ACCEPT". The controller
then submits batch job TCH_SUM (program STC588JQ) with the month as at, the three report
flags, and the member name -- immediately, or scheduled if a run date/time was given --
to the job queue resolved from system option 9322 (MENU16), and calls MSGJOBQ for job
'TCH_SUM'. On F1 (Return), the program returns "CANCEL", the controller skips submission
and deletes both private members (ZAPMBR).

Source: STC587 -- KG: EXSR WRTDTA; CANCOD='ACCEPT  '; *INKA: CANCOD='CANCEL  '.
STC587CL -- IF &CANCOD='CANCEL  ' -> ZAPMBR both members; else MENU16(9322) -> &RUNQ;
SBMJOB CMD(CALL PGM(STC588JQ) PARM(&ASYMC &REP1 &REP2 &REP3 &MBR1)) JOB(TCH_SUM)
JOBQ(&RUNQ) [SCDDATE/SCDTIME]; CALL MSGJOBQ 'TCH_SUM'.

### BR-012: The Selection Work Files Are Shared Physical Files

**Rule:** The School Base Selection work file (WRKDLC, "Delivery Charge Work File" per its
DDS text) and the Course Base Selection work file (WRKDPT, "Vendor/Dept/Sub Dept as Key")
are general-purpose work files reused for this purpose. The School Base Selection record
carries the store number plus a selection-mode marker ('Y' = individually selected, 'A' =
added by the blank-all expansion); the Course Base Selection record carries the course
base number with department/class fields zeroed.

Source: WRKDLC.pf / WRKDPT.pf (staged _SUBPROGRAMS); STC587 WRTDTA writes.

### BR-013: The Batch Job Program Was Not Staged

**Rule:** STC588JQ (batch program for job TCH_SUM) is not in the staged source. What the
batch job does with the month as at, the report flags, and the selection member -- i.e.
the actual report content and output -- is **Unable to determine from source code.**

Source: no STC588JQ member found in 01_SOURCE_FILE.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC587CL start] --> B[MBRGET unique member name]
    B --> C[ADDMBR to WRKDPT and WRKDLC; OVRDBF both]
    C --> D[CALL STC587 interactive selection]
    D --> E[INIT: month as at defaults to current month]
    E --> F[Display SCRN1]
    F --> G{Cmd 01 Return?}
    G -- Yes --> H[CANCOD = CANCEL; ZAPMBR both members; exit]
    G -- No --> I{Cmd 03 Multi School?}
    I -- Yes --> J[CALL SST632; writes WRKDLC member]
    J --> F
    I -- No --> K{Cmd 04 Multi Course Base?}
    K -- Yes --> L[CALL SST681; writes WRKDPT member]
    L --> F
    K -- No --> M{Cmd 07 Accept?}
    M -- No --> F
    M -- Yes --> N[Validate school base: exists and SGM527 authorised]
    N --> O[Validate course base: exists]
    O --> P[Validate month as at: valid and not future]
    P --> Q[Validate at least one report X]
    Q --> R[Validate run at date and time]
    R --> S[Write selections to private members]
    S --> T[CANCOD = ACCEPT]
    T --> U[MENU16 option 9322 resolves job queue]
    U --> V{Run at date entered?}
    V -- No --> W[SBMJOB STC588JQ immediate job TCH_SUM]
    V -- Yes --> X[SBMJOB STC588JQ scheduled SCDDATE SCDTIME]
    W --> Y[CALL MSGJOBQ TCH_SUM]
    X --> Y
    Y --> Z[ENDPGM]
```

1. **STC587CL** creates the private work-file members and calls **STC587**.
2. **STC587** defaults the month as at to the current system month and displays SCRN1.
3. **F3/F4** open the shared multi-select programs (SST632/SST681), which write directly
   into the private members; the screen shows "Multi-selected".
4. **F7 (Accept):** school base (exists + SGM527 authorised), course base (exists), month
   as at (valid, not future), report selection (at least one X), and run-at date/time are
   validated in turn; then the selections are written to the private members and
   "ACCEPT" is returned.
5. **STC587CL** resolves the job queue (MENU16 option 9322) and submits **STC588JQ** as
   job TCH_SUM -- immediately or scheduled -- then calls MSGJOBQ.
6. **F1 (Return):** "CANCEL" is returned; the controller deletes both private members and
   exits without submitting anything.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School Base (non-zero) | Exists in School Base table (TBLSTR) | "School selected does not exist." |
| V-002 | SCRN1 | School Base (non-zero) | SGM527: user authorised for the school | "You are not authorised to access this school." |
| V-003 | SCRN1 | Course Base (non-zero) | Exists in Course Base table (SGMBSE) | "Course Base selected does not exist." |
| V-004 | SCRN1 | Report Month As At | Not blank | "Month as at must not be blank !" |
| V-005 | SCRN1 | Report Month As At | Valid YYYYMM (SGM525) | "Month as at must be in YYYYMM format." |
| V-006 | SCRN1 | Report Month As At | Year within accepted range (DAT506) | Message supplied by the date utility |
| V-007 | SCRN1 | Report Month As At | Not later than system month | "Month as at must be <= system month." |
| V-008 | SCRN1 | Report(s) | At least one of the three variants marked "X" | "At least one report must be selected." |
| V-009 | SCRN1 | Run at Date | Date blank + time entered, or invalid date | "Invalid Run at Date entered." |
| V-010 | SCRN1 | Run at Date | Year within accepted range (DAT506) | Message supplied by the date utility |
| V-011 | SCRN1 | Run at Date | Not before current date | "Run at Date cannot be before Current Date." |
| V-012 | SCRN1 | Run at Time | Time entered whenever a date is entered | "Run at Time can only be 0 if the Run at Date is blank." |
| V-013 | SCRN1 | Run at Time | Between 00:00:01 and 23:59:59; minutes/seconds <= 59 | "Invalid Run at Time entered." |
| V-014 | SCRN1 | Run at Time | If scheduled today, not earlier than current time | "Invalid Run at Time entered." |

Validation runs in the order V-001/V-002 (school), V-003 (course), V-004 to V-007 (month),
V-008 (reports), V-009 to V-014 (schedule). The first failure stops validation and
redisplays the screen with its message.

---

## 7. Data Entities

### School Base Selection (WRKDLC private member)

**Purpose:** One record per school base included in the run. Written by this module (single
or blank-all expansion) or by the multi-select program SST632. Read only by batch job
STC588JQ (not staged).

| Business Field Name | Description |
|---|---|
| Store Number | The school base number (3 digits) |
| Selection Mode Marker | 'Y' = individually selected, 'A' = added by the blank-all authorised-schools expansion, 'N' = not selected |
| (other fields) | Billing dept and charge-amount fields exist in the file definition but are not used by this module |

### Course Base Selection (WRKDPT private member)

**Purpose:** One record per course base included in the run. Written by this module (single
or all-bases expansion) or by the multi-select program SST681 (not staged).

| Business Field Name | Description |
|---|---|
| Course Base Number | The course base number written from SGMBSE (6 digits per WRKDPT/INVMST reference; screen input is 3 digits) |
| Dept / Sub-Dept / Class / Sub-Class | Zeroed by this module |
| Selection Mode Marker | 'Y' set by this module when writing |

### School Base (TBLSTR)

**Purpose:** Register of school bases. Read-only. Chained/scanned to validate a specific
entry and to expand "blank = all authorised schools".

| Business Field Name | Description |
|---|---|
| School Base Number | Key -- 3-digit base number |
| School Base Name | Shown back to the user next to the entered number |

### Course Base (SGMBSE)

**Purpose:** Register of course bases. Read-only. Chained/scanned to validate a specific
entry and to expand "blank = all course bases".

| Business Field Name | Description |
|---|---|
| Course Base Number | Key -- base number |
| Course Base Description | Shown back to the user next to the entered number |

### User Profile (MENUPRF)

**Purpose:** Resolves the logged-in IBM i user id to the internal user number passed to
SGM527. Read-only.

| Business Field Name | Description |
|---|---|
| Internal User Number | Zero if the user is not in MENUPRF |

### System Control (MENUCTL)

**Purpose:** Supplies the centred system name and footer title. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SST632 | STC587 (F3) | Multi-select schools; clears and writes the private School Base Selection member | Available (staged) |
| SST681 | STC587 (F4) | Multi-select course bases | Not found (not staged) |
| SGM527 | STC587 (CHKSTR, WRTDTA) | School-base authority check (user + school -> Y/N) | Available (staged) |
| SGM525 | STC587 | Validate a DD/MM/YYYY date (month as at) | Available (staged) |
| DAT505 / DAT506 / DAT507 / DAT508 | STC587 | Century join, year-range validation, date conversion, screen date | Available (staged / CTLSRC) |
| IDATE | STC587 | Validate the run-at date | Available (staged) |
| DATCHG / DATE10 / DATGET | STC587 | Date format conversion, system date retrieval | Available (staged / CTLSRC) |
| MBRGET | STC587CL | Generate a unique work-file member name | Available (staged; library unconfirmed) |
| ADDMBR | STC587CL | Add the private member to WRKDPT / WRKDLC | Available (staged; library unconfirmed) |
| ZAPMBR | STC587CL (cancel path) | Delete the private members | Available (staged; library unconfirmed) |
| MENU16 | STC587CL | Resolve the batch job queue (option 9322) | Available (CTLSRC) |
| MSGJOBQ | STC587CL | Message about submitted job TCH_SUM | Available (CTLSRC) |
| STC588JQ | STC587CL (SBMJOB) | Batch job TCH_SUM -- generate the six-month teaching hours summary | Not found (not staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| WRKDLC | Update/add (private member) | School base selections; cleared and rewritten by SST632 in multi-select mode |
| WRKDPT | Update/add (private member) | Course base selections |
| TBLSTR | Read (chain + full scan) | School base validation and blank-all expansion |
| SGMBSE | Read (chain + full scan) | Course base validation and blank-all expansion |
| MENUPRF | Read (chain) | Internal user number for SGM527 |
| MENUCTL | Read | Screen header/footer |
| SCHUAL | Defined but unused | Only referenced by commented-out code (modification 01032) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in code -- no SGM580 call in STC587CL or STC587; access is enforced by the calling menu and IBM i object authority |
| School-level authorisation | SGM527 check for every school base: single entry (error if not authorised) and blank-all expansion (unauthorised schools are silently skipped) |
| Course base | No authority check |
| Work-file isolation | Private member per session (MBRGET/ADDMBR/OVRDBF); members deleted on cancel (ZAPMBR) |
| Batch submission | Job TCH_SUM runs under the submitted-job authority on the resolved job queue |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 11 elements, 47 characters
each) and shown in the ERROR field at row 21 of SCRN1.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "School selected does not exist." | Entered school base not in TBLSTR |
| ERR,2 | "Invalid Run at Date entered." | Run-at date blank but time entered, or date fails IDATE |
| ERR,3 | "Run at Date cannot be before Current Date." | Scheduled date in the past |
| ERR,4 | "Run at Time can only be 0 if the Run at Date is blank." | Run-at date entered but time left 0 |
| ERR,5 | "Invalid Run at Time entered." | Time out of range, bad minutes/seconds, or earlier than now when scheduling for today |
| ERR,6 | "Month as at must not be blank !" | Report Month As At left blank |
| ERR,7 | "Month as at must be in YYYYMM format." | Month as at fails the SGM525 check |
| ERR,8 | "Month as at must be <= system month." | Month as at in the future |
| ERR,9 | "Course Base selected does not exist." | Entered course base not in SGMBSE |
| ERR,10 | "You are not authorised to access this school." | SGM527 rejects the entered school base |
| ERR,11 | "At least one report must be selected." | None of the three report variants marked "X" |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Batch program not staged | STC588JQ (job TCH_SUM) was not staged; the report content, spool output, and any further processing are Unable to determine from source code. | BR-013 |
| Multi-select course base program not staged | SST681 was not staged; its exact behaviour is inferred only from how STC587 calls it. | BR-010 |
| Selection marker fields not defined in staged source | The marker fields used by the program (MTRNUM, MCRBSE) and the SGM527 result field (OUTCDA) have no D-spec definitions in the staged RPG listing and are not fields of the staged WRKDLC/WRKDPT file definitions -- Unable to determine from source code where they are defined. | BR-012 |
| Write-protect indicator asymmetry | The write-protect on the School Base field (after multi-select) is cleared each time the screen redisplays, while the Course Base write-protect is not; a multi-selected school field can be re-typed, which may change the effective scope on Accept. | BR-010 |
| No SGM580 entry gate | Anyone with menu access and object authority can submit the job; school-level data is still protected by SGM527. | BR-002 |
| SCHUAL defined but unused | The School User Authority file is declared in the F-spec but only touched by commented-out code (modification 01032); it plays no active role. | -- |

---

## 12. Considerations for Modernisation

1. **Stage STC588JQ.** The batch job is the half of this module that actually produces the
   report; without it the functional picture is incomplete.
2. **Stage SST681.** The multi-select course base program should be added to the
   sub-program inventory.
3. **Resolve the marker-field definitions.** Locate the D-spec (or file) definitions of
   MTRNUM/MCRBSE/OUTCDA so the work-file record layout can be documented definitively.
4. **Fix the write-protect asymmetry.** Keep the School Base write-protect consistent with
   the Course Base one after a multi-select, or re-validate scope on Accept.
5. **Add an SGM580 (or equivalent) entry gate** if the menu path is ever broadened.
6. **Replace the work-file member pattern** with a selection table keyed by submission id
   for easier audit and concurrency handling.

---

*End of STC587 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC587_Teaching_Hours_Summary_6Mths\STC587FM.dspf*
*Business rules traced to local source: STC587.RPG and STC587CL.CLP*
*STC588JQ and SST681 were NOT staged -- noted as Not found / Unable to determine from source code.*
*Document standard: Business View v2 | December 2026*
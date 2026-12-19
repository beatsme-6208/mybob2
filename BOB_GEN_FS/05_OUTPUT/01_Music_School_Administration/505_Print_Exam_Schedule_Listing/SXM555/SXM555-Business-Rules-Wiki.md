# Print_Exam_Schedule_Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Print_Exam_Schedule_Listing module (SXM555CL/SXM555 selection screen, batch report
SXM556 with printer file SXM556RP, plus the legacy wrapper SXM556CL) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module lets an authorised user look up an examination schedule batch (by number or
by search), inspect the full schedule on screen (centre, date, studio, times, breaks,
examiners, status), open a detailed candidate-by-candidate view, and print the
examination schedule listing for the selected batch as a background report job.

**Screen reference:** SCRN1 (single batch selection/detail screen, screen title "Print
Examination Schedule Listing") -- confirmed from local read of
01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM555FM.DSPF.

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

The Print_Exam_Schedule_Listing module displays and prints the schedule for one
examination schedule batch at a time. An examination schedule batch is a complete
sitting: one centre (school), one date, one studio, one examination, a start/end time,
optional tea and lunch breaks, a status, up to three examiners, and an ordered list of
candidates each with a grade and a start/end time.

On the selection screen (SCRN1) the user enters or searches the Examination Batch
number. When a valid batch is loaded, the screen shows the schedule header information
and the three examiner slots. Cmd03 opens the shared detailed schedule enquiry screen
in display-only mode so the user can see every candidate line. Cmd07 ("Confirm Print")
submits the batch to a background print job that produces the examination schedule
listing report (one page header, then one line per candidate, with break lines between
sittings).

| Property | Value |
|---|---|
| Module Name | Print_Exam_Schedule_Listing |
| Primary Program | SXM555 |
| Controller | SXM555CL |
| Report Program | SXM556 (batch, printer file SXM556RP) |
| Legacy Wrapper | SXM556CL (CL, "TO BE DELETED AWAY" -- alternate manual entry with per-program printer override) |
| Screen File | SXM555FM |
| DDS Record Formats | SCRN1 (single selection/detail screen) |
| Primary Database Files | SXMSDH (Exam Schedule header by batch number), SXMSDD (Exam Schedule detail lines by batch number) |
| Reference Files | SGMEXM (Examination), SXMENR (Examiner enrolment), STCMST (Teacher Master), SXMTCH (Teaching Teacher Master), SXMEAP (Exam Application), SSTMST (Student Master), SXMCAN (Candidate Master), SGMGRD (Grade Master), TBLFLD (Code Table), TBLSTR (School/Store Master), SCHUSR (School User), SCHUAL (User School Access, commented-out path), MENUCTL (System Control) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Print_Exam_Schedule_Listing |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program SXM555) |
| 5 | If authorised, the selection screen (SCRN1) opens with the date and time at the top right |
| 6 | The user enters, searches, or rolls to an Examination Batch number and inspects the schedule |
| 7 | Cmd07 submits the print job; job status is displayed via the shared job message program |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM555-User-Stories.md.

- **US-001:** Secure access to Print_Exam_Schedule_Listing
- **US-002:** Find and browse examination schedule batches
- **US-003:** View the detailed schedule before printing
- **US-004:** Print the examination schedule listing as a background job
- **US-005:** Clear error guidance when a batch cannot be loaded

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM555CL) retrieves the IBM i user profile and calls the
shared school user access check (SGM580) with school type 'SCH', minimum access level 1,
and program name 'SXM555'. If the check fails, the program ends silently with no
message.

Source: SXM555CL.CLP lines 28-31 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM 'SXM555' &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END; &MINLVL VALUE(1)).

---

### BR-002: Examination Batch Number Is Required

**Rule:** The Examination Batch number field must not be zero before the schedule can be
loaded, viewed, or printed. A zero (or a search that returned zero) is rejected with the
message "Examination Schedule Batch# cannot be blank !".

**Business Impact:**
- After a Cmd02 search that returned zero, the screen shows the "cannot be blank"
  message immediately (the search itself clears the field first, so an aborted search
  leaves the field zero).
- On Cmd03 (View Detail) and Cmd07 (Confirm Print), a zero batch number is rejected with
  the same message and the field row is highlighted.

Source: SXM555.RPG lines 81-83 (KB: Z-ADD *ZERO ES#, CALL SXM558), lines 107-110 (KC block: ES# IFEQ 0 -> ERR,1, SETON 21), lines 162-166 (before Cmd07: ES# IFEQ 0 -> ERR,1, SETON 21); O table line 465 (ERR,1 text).

---

### BR-003: The Batch Must Exist in the Examination Schedule Master

**Rule:** The Examination Batch number must exist in the examination schedule master
(SXMSDH). If it does not, the message "Examination Schedule Batch# not exist, please
check!" is shown, the batch row is highlighted, and all schedule detail fields on the
screen are cleared.

**Business Impact:**
- Applies to Cmd03 (View Detail), Cmd07 (Confirm Print), and Cmd02 (search result)
  flows, because after a search the program runs the same load routine.
- If the report job is ever run with a batch number that no longer exists (for example,
  the batch was voided after submission was accepted), the report program (SXM556)
  prints only the footer line "**** END OF REPORT ****" with no header or detail lines.
  The screen normally prevents this; the batch program has no error message of its own.

Source: SXM555.RPG lines 113-133 (KC: SETOF 91; ES# CHAIN SXMSDH; not found -> ERR,2, SETON 21), lines 168, 198-201 and 408-458 (GETREC: CHAIN SXMSDH; not found -> all fields cleared, ERR,2, SETON 21); SXM556.RPG lines 102-332 (CHAIN SXMSDH 90; if not found the entire print routine is skipped, only the footer is written at line 62); O table line 466 (ERR,2 text).

---

### BR-004: Batch Search Opens the Shared Schedule Batch Enquiry

**Rule:** Cmd02 ("Srch Schedule Batch") first clears the Examination Batch field, then
opens the shared examination schedule batch enquiry (SXM558) which returns a batch
number. The returned number is then validated: a zero is rejected with the "cannot be
blank" message; a nonzero number must exist in the schedule master (BR-003) and must
pass the authority check (BR-008) before the screen is re-displayed.

**Business Impact:**
- The search always starts from a cleared field; the user cannot search "from" the
  current value.
- A search that finds nothing leaves the field zero and the "cannot be blank" message
  is shown.

Source: SXM555.RPG lines 80-85 (KB block: Z-ADD *ZERO ES#, CALL SXM558 PARM ES#), followed by the common validation path at lines 162-189. The SXM558 program source is staged separately in 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\.

---

### BR-005: Forward and Backward Navigation of Batches (Rollup / Rolldown)

**Rule:** The Examination Batch field has rollup and rolldown keys. The rollup key
moves the batch number forward to the first schedule batch at or above the current
number, or clears the field (zero) if no such batch exists. The rolldown key moves
backward to the last schedule batch below the current number, or sets the field to its
maximum value if the current number is already at or below the first batch. After either
movement the schedule for the new batch number is loaded automatically.

**Business Impact:** the user can walk through every scheduled batch in sequence without
typing or searching.

Source: SXM555FM.DSPF lines 9-10 (ROLLUP(88), ROLLDOWN(89)); SXM555.RPG lines 138-147 (ind 88: SETOF 55; READ SXMSDH 55; if 55 -> Z-ADD 0 ES#; else SETLL SXMSDH ES#, READ SXMSDH 55, ES# = SXSBCH) and lines 149-158 (ind 89: READP SXMSDH 55; if 55 -> MOVEL *HIVAL ES#; else SETGT SXMSDH ES#, READP SXMSDH 55, ES# = SXSBCH), both followed by the common load path.

---

### BR-006: The Screen Displays the Full Schedule Header for the Loaded Batch

**Rule:** When a batch exists, the screen displays: the centre (school number and short
name from the School/Store Master; blank name if the school lookup fails), the exam date
(conversion to day/month/year for display), the studio number, the examination code and
examination name (from the Examination register by internal exam number; both blank if
the lookup fails), the schedule start and end times, tea break 1 start/end, lunch break
start/end, tea break 2 start/end, the batch status code with its description (from the
shared code table TBLFLD keyed on field 'SXSSTS'; blank description if the code is not
maintained), the three examiner slots (each: schedule examiner reference, resolved
examiner number and type from the Examiner Enrolment register; name blank if that
lookup fails; examiner name resolved by type -- type '0' looks up the Teaching Teacher
Master, any other type looks up the Teacher Master; the three name parts are
concatenated by the shared name utility SST508), and the created/updated audit
information (created by user number and name, created date and time; updated by user
number and name, updated date and time; names from the School User register, blank if
the lookup fails).

**Business Impact:** the user sees everything needed to confirm the schedule is correct
before printing. The business meaning of the status code values: Unable to determine
from source code (TBLFLD content is data, not source).

Source: SXM555.RPG GETREC subroutine lines 198-406 (CHAIN SXMSDH; TBLSTR chain lines 205-208; date conversion lines 210-215; SGMEXM chain lines 220-229; break/time copies lines 231-239; TBLFLD chain lines 242-255; examiner 1-3 resolution lines 257-377 using SXMENR chains and SST508; audit copies and SCHUSR chains lines 379-405); SXM555FM.DSPF field layout lines 20-135.

---

### BR-007: Copy-Paste Defect in Examiner 2 Name Resolution (Type '0')

**Rule (defect):** In the screen program, the examiner 2 name resolution for teacher
type '0' (Teaching Teacher Master) writes the resolved name -- and the blank on a
failed lookup -- into the examiner 1 name field instead of the examiner 2 field. The
effect: when examiner 2 has type '0', examiner 1's name is replaced by examiner 2's
name (or cleared), and examiner 2's own name field is left with whatever value it held
before (blank on a fresh load of a new batch, stale value when re-loading after
navigation or search). Examiner 1 and examiner 3 are unaffected.

**Business Impact:** on screen only; the printed report (SXM556) resolves all three
examiner names into the correct fields. The defect is visible to the user only when
examiner 2's type is '0'.

Source: SXM555.RPG lines 309-322 (EXMNT2 IFEQ '0' -> CHAIN SXMTCH -> CALL SST508 -> MOVEL SNAME EXNER1 at line 319, and not-found branch MOVEL *BLANK EXNER1 at line 322 -- both should target EXNER2). Compare the correct pattern at lines 268-295 (examiner 1) and lines 350-377 (examiner 3), and the report program SXM556.RPG lines 156-185 (correct EXNER2 usage).

---

### BR-008: Access Authority Check Per Loaded Schedule

**Rule:** Before the schedule is loaded (after a search) and before the print can be
confirmed (Cmd07), the program checks whether the user is authorised for the school of
the schedule. The original implementation (still visible in the source, commented out
with a 07/03/2012 stamp) chained the User School Access file (SCHUAL) on user number
plus school number and called the shared school access check (SGM527). In the staged
source the SCHUAL chain and the SGM527 call are commented out, but the test on the
resulting flag (OUTCDA) remains active; a failed test shows "You are not authorised to
access this school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1 with the
  batch row highlighted.
- The authority check on the Cmd07 path uses the school number of the loaded batch
  record (the key list is built from the user number and the record's school after the
  load routine runs), not the user's own school.
- On the Cmd03 path the check runs before the batch is validated.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check:
  Unable to determine from source code. The live member may differ.

Source: SXM555.RPG lines 92-105 (KC block: SETOF 96; commented KEYSTR CHAIN SCHUAL / DO / MOVEL *BLANK OUTCDA / CALL SGM527 / ENDDO; active: OUTCDA IFNE 'Y' -> ERR,3, SETON 21, GOTO START) and lines 168-187 (Cmd07 path: after GETREC; KFLD INNUMB + KFLD STRNO; same commented block; active test); O table line 467 (ERR,3 text); header lines 18-21 (07/03/2012 Janice Tay "Include check for sales team/staff file for user access stores").

---

### BR-009: Cmd03 Opens the Detailed Schedule in Display-Only Mode

**Rule:** Cmd03 ("View Detail") opens the shared examination schedule detail program
(SXM542) restricted to display: the internal option flag is set to '2' (display only,
no input) before the call. The call passes the batch number, and the 08/10/2008
modification added an examination type indicator parameter ('P' practical, 'W' written,
blank for no indication / same as practical). In the staged source no value is assigned
to that parameter before the call, so it is passed blank.

**Business Impact:** the user can page through every candidate line of the batch on the
shared detail screen without being able to change anything. The SXM542 program source is
not staged, so its exact screen layout: Unable to determine from source code.

Source: SXM555.RPG lines 115-127 (N91: MOVEL '2' OPT; CALL SXM542 PARM ES#, RTIME(20), FRDTE(80), TODTE(80), BASE#(30), OPT(1), ETYPE(1); GOTO START); header lines 7-16 (30 Oct 2007 "allow Select or View function"; 08 Oct 2008 "Add additional paramter ... 'P'=Practical,'W'=Written exam, ' '=blank ... same as Practical").

---

### BR-010: Cmd07 ("Confirm Print") Submits the Report as a Background Job

**Rule:** Only when Cmd07 is pressed and the batch number is present, the batch exists
and is loaded, and the authority check passes, does the screen program return the
"confirmed" marker to the controller. The CL controller then looks up the print job
queue name from the system options (option value 8228 via MENU16), submits the report
program SXM556 as a background job (job name SXM556) passing the batch number, and shows
job status via the shared job message program (MSGJOBQ). If the user pressed Cmd01
(Return) instead, the controller ends without submitting anything.

**Business Impact:**
- The user is not blocked by the print run; job status can be seen via MSGJOBQ.
- The print job queue name is a system-wide option; if option 8228 is not maintained,
  the job queue used: Unable to determine from source code (MENU16 option table not
  staged).

Source: SXM555.RPG line 189 (NKG GOTO START -- only Cmd07 active reaches the next line), line 191 (MOVEL 'KG' KEY1), line 194 (SETON LR); SXM555CL.CLP lines 37-55 (CALL SXM555 PARM(&INNBR &ES# &KEY1); IF &KEY1 *EQ 'KA' GOTO END; CHGVAR &CTLQS 8228; CALL MENU16; CHGVAR &JOBQ &CTLQAL; CHGVAR &ES#C &ES#; SBMJOB CMD(CALL PGM(SXM556) PARM(&ES#C)) JOB(SXM556) JOBQ(&JOBQ); CALL MSGJOBQ PARM('SXM556')).

---

### BR-011: Report Content -- Examination Schedule Listing (SXM556)

**Rule:** The report prints, for the selected batch:

- A page header on the first page and after 25 printed lines: program label, system
  name (from the System Control file), signed-on user ID, system date and time,
  "Examination Schedule - " followed by the batch number, the examination code and
  examination name (from the Examination register; blank if the lookup fails), the page
  number, the school number and short name (from the School/Store Master; blank short
  name if the lookup fails), the exam date, the studio number, the three examiner slots
  (reference number plus resolved name -- type '1' from the Teacher Master, any other
  type from the Teaching Teacher Master, names concatenated by SST508, blank on lookup
  failure), the batch status printed in highlight as "**" followed by the code table
  description (blank if the code is not maintained), and the column heading lines
  (S/n, Candidate Name, Exam Grade, Start Time, End Time, Instrument Model,
  Improvisation/Remarks).
- One detail line per schedule line in the batch, in file order: sequence number,
  candidate name, exam grade name, start time, end time, instrument model, and an
  underscore line for Improvisation/Remarks.
- The candidate name is resolved through the Exam Application record of the schedule
  line: if the application's type is '1' the name comes from the Student Master,
  otherwise from the Candidate Master (names concatenated by SST508, 40 characters);
  if the application lookup fails the name is left blank. The business meaning of the
  application type codes: Unable to determine from source code (only '1' versus other
  is distinguished by the source).
- The exam grade name comes from the Grade Master (blank if the grade is not
  maintained).

Source: SXM556.RPG lines 100-334 (PRTDTA: CHAIN SXMSDH 90; TBLSTR lines 105-107; date lines 109-114; SGMEXM lines 116-121; examiners lines 125-216; TBLFLD status lines 218-237 including the double-asterisk prefix at lines 234-235; WRITEHEADER line 239; SETLL SXMSDD line 241; detail loop lines 243-329: candidate lookup lines 249-280, grade lookup lines 282-288, detail write lines 325-327); SXM556RP.PRTF HEADER record lines 6-110, DETAIL record lines 126-143.

---

### BR-012: Voided Schedule Lines Are Not Printed

**Rule:** Schedule lines whose status is 'V' (voided) are skipped by the report program;
they occupy no line on the report and are not counted for pagination. This behaviour
was added on 16 March 2002 (TAYLH, "Skip print voided rec").

**Business Impact:** candidates whose individual schedule line has been voided (for
example by the Void_Exam_Schedule function) do not appear on the printed listing, while
the rest of the batch prints normally.

Source: SXM556.RPG lines 245-247 (020316 stamp: SXDSTS IFEQ 'V' -> GOTO AGAIN), header lines 23-24.

---

### BR-013: Break Lines Are Printed Before the Sitting That Starts After the Break

**Rule:** If the batch header defines a break (tea break 1, lunch break, or tea break 2
with a nonzero start time) and the break's end time equals the start time of a schedule
line, the report prints a break line ("----  Tea Break  ----" or "---- Lunch Break ----"
with the break start and end times) immediately before that schedule line. Tea break 1
and tea break 2 use the tea break label; the lunch break uses the lunch label. Each
break line consumes two lines for pagination purposes.

**Business Impact:** the printed schedule shows the rest periods exactly where they fall
in the day. Breaks defined on the header but not matched by any schedule line's start
time are not printed.

Source: SXM556.RPG lines 292-323 (SXEB1S IFNE 0 AND SXEB1E IFEQ SXDSTI -> TEXT1 = ERR,01 '----  Tea Break  ----', OVRFLW, WRITEBREAK, LINENO + 2; same pattern for SXELCS/SXELCE with ERR,02 '---- Lunch Break ----' and for SXEB2S/SXEB2E with the tea break label); O table lines 339-340; SXM556RP.PRTF BREAK record lines 148-163.

---

### BR-014: Report Page Control

**Rule:** The report uses a 132-column page (printer device type *SCS, library
BIDEVPGM). A new page header is printed whenever the line counter exceeds 25 (detail
lines count 1, break lines count 2). The report ends with the footer line "**** END OF
REPORT ****". If the batch header does not exist, only the footer is printed (see
BR-003).

**Business Impact:** the report is designed for a 132-line printer or a 132-column page
emulation; the page break threshold in the code (25) does not match its comment ("Max 15
line"), so the printed layout depends on the 25-line threshold.

Source: SXM556.RPG lines 89-96 (OVRFLW: LINENO IFGT 25 -> WRITEHEADER, LINENO 0; stale comment "Max 15 line" at line 91), lines 58-62 (mainline: PRTDTA, OVRFLW, WRITEFOOTER); SXM556RP.PRTF line 185 (PAGESIZE(*N 132)), lines 170-177 (FOOTER record).

---

### BR-015: The Module Is Read-Only Against Master Data

**Rule:** No master file is updated, inserted, or deleted by any program in this module.
SXM555 performs only read/chain access. SXM556 reads its input files and writes only to
the printer file SXM556RP. The legacy wrapper SXM556CL only overrides the printer
device/output queue (OVRPRTF) for the duration of the job it starts.

Source: SXM555.RPG file declarations (all disk files input-only), SXM556.RPG (sole output is the PRINTER file SXM556RP, line 39), SXM556CL.CLP line 13 (OVRPRTF FILE(SXM556RP) DEV(&PRT02) OUTQ(&PRT02)).

---

### BR-016: Legacy CL Wrapper for Manual Printing (SXM556CL)

**Rule:** A separate CL program (SXM556CL, first line "/* TO BE DELETED AWAY */") is an
alternate, non-menu entry point: it receives a batch number, calls the shared printer
option program (SPM739) to resolve a per-program printer (passing program name
'SPM589'), and if a printer is returned it overrides the SXM556RP output device and
output queue to it before calling SXM556. The normal, menu-driven route is SXM555CL's
SBMJOB submission; no staged program calls SXM556CL.

**Business Impact:**
- Whether SXM556CL is still reachable in production: Unable to determine from source
  code (no caller staged; the "TO BE DELETED AWAY" comment indicates it is intended for
  removal).
- The program name passed to SPM739 ('SPM589') does not match the module (SXM556),
  which is either intentional reuse of another program's printer option or a copy
  artefact: Unable to determine from source code.

Source: SXM556CL.CLP lines 1-18 (PGM PARM(&BATCHC); DCL &PRGNAM VALUE('SPM589'); CALL SPM739 PARM(&PRT01 &PRT02 &PRGNAM); IF &PRT02 *NE ' ' -> OVRPRTF FILE(SXM556RP) DEV(&PRT02) OUTQ(&PRT02); CALL SXM556 PARM(&BATCHC)).

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SXM555CL** retrieves the user profile and calls SGM580 (minimum level 1). On
   failure it exits silently.
2. It calls **SXM555** with the user number, the batch number (initially zero), and a
   key code -- all by reference.
3. **SXM555** chains the System Control file, gets the date with century (DATE10) and
   the time, converts the date for display, and displays SCRN1.
4. **Key routing** (each return clears the batch-row highlight and the error row):
   Cmd01 sets the key code to 'KA' and returns (nothing printed).
5. **Cmd02** clears the batch field, opens the SXM558 batch search, then runs the
   common validation: batch not zero (ERR,1), schedule record loaded (ERR,2 if missing),
   authority check (ERR,3).
6. **Cmd03** runs the authority check first, then validates the batch number (ERR,1),
   chains the schedule master: found -> opens SXM542 in display-only mode; not found ->
   ERR,2.
7. **Rollup/rolldown** on the batch field move to the next/previous batch in file order
   and load it through the common validation.
8. **Cmd07** runs the common validation (ERR,1/ERR,2/ERR,3); on full success it sets the
   key code to 'KG' and returns.
9. **SXM555CL** resolves the print job queue (MENU16 option 8228), submits SXM556 as
   background job SXM556 with the batch number, and calls MSGJOBQ for the job status.
10. **SXM556** initialises (System Control, DATE10), prints the header and all non-
    voided detail lines with break lines (PRTDTA), checks page overflow, and writes the
    footer.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Print_Exam_Schedule_Listing] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> Z[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1 selection screen opens with date and time]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> G[Exit without printing]
    E -- Cmd02 Srch Schedule Batch --> H[Clear batch field, open SXM558 batch search, return batch number] --> V
    E -- Cmd03 View Detail --> P1{Authority check passes}
    P1 -- no --> M1[Error: not authorised to access this school] --> E
    P1 -- yes --> P2{Batch number not zero}
    P2 -- no --> M2[Error: batch number cannot be blank] --> E
    P2 -- yes --> P3{Batch exists in schedule master}
    P3 -- no --> M3[Error: batch number not exist] --> E
    P3 -- yes --> V1[Open SXM542 detail screen in display-only mode] --> E
    E -- Rollup or Rolldown key --> R[Move batch number forward or backward in schedule file, load it] --> V
    E -- Cmd07 Confirm Print --> V
    V --> V2{Batch number not zero}
    V2 -- no --> M2
    V2 -- yes --> V3{Load schedule record and resolve all screen fields}
    V3 -- not found --> M3
    V3 -- loaded --> V4{Authority check passes for the schedule school}
    V4 -- no --> M1
    V4 -- yes, Cmd02 or rollup --> E
    V4 -- yes, Cmd07 active --> W[Return confirmed to controller]
    W --> X[Get print job queue name via MENU16 option 8228]
    X --> Y[SBMJOB: run SXM556 as background job SXM556]
    Y --> Y1[Print header, non-voided candidate lines, and break lines]
    Y1 --> Y2[Footer: END OF REPORT]
    Y --> Y3[Show job status via MSGJOBQ] --> G
```

---

## 6. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Batch number not zero (after Cmd02 search) | ES# = 0 | ERR,1 "Examination Schedule Batch# cannot be blank !" (ind 21) |
| V-002 | Authority check (Cmd03 path, before batch validation) | OUTCDA *NE 'Y' | ERR,3 "You are not authorised to access this school." (ind 21) |
| V-003 | Batch number not zero (Cmd03 path) | ES# = 0 | ERR,1 (ind 21) |
| V-004 | Batch exists (Cmd03 path, CHAIN SXMSDH) | not found | ERR,2 "Examination Schedule Batch# not exist, please check!" (ind 21) |
| V-005 | Batch number not zero (Cmd07 path) | ES# = 0 | ERR,1 (ind 21) |
| V-006 | Batch exists (Cmd07 path, GETREC CHAIN SXMSDH) | not found | ERR,2, all schedule fields cleared (ind 21) |
| V-007 | Authority check (Cmd07 path, school from the loaded record) | OUTCDA *NE 'Y' | ERR,3 (ind 21) |

Note: the authority check (V-002/V-007) tests a flag that is never assigned in the
staged source -- see BR-008 and Known Gaps.

---

## 7. Data Entities

### Exam Schedule Header (SXMSDH)

The central entity of the module. One record per examination schedule batch.

> **Gap:** file definition not staged; fields below are provable from program usage.

| Field | Business meaning | Notes |
|---|---|---|
| BatchNumber (SXSBCH) | Examination schedule batch number (8 digits) | Key; entered, searched, or rolled on SCRN1 |
| SchoolNumber (SXSSTR) | Centre / school number | Resolved to short name via TBLSTR |
| ExamDate (SXSDTE) | Exam date (YMD) | Converted to DMY for display |
| StudioNumber (SXSSTD) | Studio number | -- |
| ExamNumber (SXEXMN) | Internal exam number | Resolved via SGMEXM |
| Start / End times (SXSSTI / SXSETI) | Schedule start and end time | -- |
| Break 1 / Lunch / Break 2 times (SXEB1S/E, SXELCS/CE, SXEB2S/E) | Tea break 1, lunch break, tea break 2 start and end | Drives report break lines |
| Status (SXSSTS) | Schedule batch status code | Description via TBLFLD; printed highlighted |
| Examiner slots (SXEEM1 / SXEEM2 / SXEEM3) | Examiner enrolment references | Resolved via SXMENR to number + type + name |
| Audit (SXHCID, SXHCTI, SXHCDT, SXHUID, SXHUTI, SXHUDT) | Created by / date / time, updated by / date / time | Names via SCHUSR |

### Exam Schedule Detail (SXMSDD)

One record per candidate slot within a batch.

> **Gap:** file definition not staged; fields below are provable from program usage.

| Field | Business meaning | Notes |
|---|---|---|
| (batch key) | Batch number | SETLL/READE ordered by batch |
| Sequence (SXDSEQ) | S/n printed on the report | -- |
| ApplicationNumber (SXDAP#) | Exam application reference | Key into SXMEAP |
| CandidateNumber (SXNUMB) | Candidate / student number | Key into SSTMST or SXMCAN per application type |
| CandidateType (SXTYPE) | Application type flag | '1' -> Student Master, other -> Candidate Master |
| GradeNumber (SXDGRD) | Exam grade number | Resolved via SGMGRD |
| Start / End times (SXDSTI / SXDETI) | Candidate slot start and end time | Start time compared with break end times |
| Model (SXDMDL) | Instrument model (15 characters) | Printed on the report |
| Status (SXDSTS) | Schedule line status | 'V' (voided) lines are not printed |

### Examiner Enrolment (SXMENR)

Resolves a schedule examiner slot reference to an examiner number and type.

> **Gap:** file definition not staged. Provable fields: slot reference (SXEEMn lookup),
> examiner number (SXRTNU), examiner type (SXETTY). Type '0' resolves through the
> Teaching Teacher Master; any other type through the Teacher Master. Business meaning
> of the type codes: Unable to determine from source code.

### Exam Application (SXMEAP)

Resolves a schedule line's application number to the candidate's type and number.

> **Gap:** file definition not staged. Provable fields: application number (SXDAP#
> lookup), candidate type (SXTYPE), candidate number (SXNUMB).

### Examination (SGMEXM)

Internal exam number register; resolves to exam code (SXMSNM) and exam name (SXMNAM).
Not staged.

### Grade Master (SGMGRD)

Grade number register; resolves to grade name (SXMGNM). Not staged.

### School/Store Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged; MMSRC).

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key |
| ShortName (STSHRT) | Character 8 | Centre short name on screen and report |

### Student Master (SSTMST) / Candidate Master (SXMCAN)

Registers of student and candidate names (three name components each, concatenated by
SST508 into a 40-character display name). SXMCAN address fields were widened from 30 to
40 characters on 14 Feb 2011 (SXM556 header). Neither file definition is staged.

### Teacher Master (STCMST) / Teaching Teacher Master (SXMTCH)

Registers of teacher names (three name components each). STCMST is staged in another
module folder (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf); SXMTCH is
not staged (its address fields were widened from 30 to 40 characters on 18 Feb 2011 per
the SXM556 header).

### School User (SCHUSR)

User number register; resolves to user name (SCHNAM). Not staged.

### User School Access (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` (staged). Used by the original
(07/03/2012) per-school authority check; the chain and the SGM527 call are commented out
in the staged source.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

### Code Table (TBLFLD)

Shared code table (MMSRC, staged). Two-part key: field name + code value. Used here with
field name 'SXSSTS' to describe the schedule batch status (TBLDSC). The report prints
the description with a double-asterisk prefix ("**" + description).

### System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name in screen and report headers |
| ScreenTitle (CTLSCR) | Character 78 | Screen footer title |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Status |
|---|---|---|---|
| SGM580 | SXM555CL | School User authentication (MINLVL=1, PRGNM='SXM555') | Available (SCSRC) |
| SXM555 | SXM555CL | Selection/detail screen | Available (companion) |
| MENU16 | SXM555CL | System option lookup (print job queue, option 8228) | Available (CTLSRC) |
| MSGJOBQ | SXM555CL | Job status message for SXM556 | Available (CTLSRC) |
| SXM556 | SXM555CL (SBMJOB) / SXM556CL | Report program | Available (companion) |
| SXM558 | SXM555 (Cmd02) | Exam schedule batch search | Available (staged in SXM558 module folder) |
| SXM542 | SXM555 (Cmd03) | Exam schedule detail display (display-only mode) | Not found (not staged) |
| SPM739 | SXM556CL | Per-program printer option lookup | Not found (not staged) |
| DATE10 | SXM555, SXM556 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM555, SXM556 | Date format conversion (YMD to DMY) | Available (CTLSRC) |
| SST508 | SXM555, SXM556 | Name assembly (examiners, candidates) | Available (staged in _SUBPROGRAMS) |
| SGM527 | SXM555 (authority) | School access check | Available (staged in _SUBPROGRAMS); call commented out in staged source |

### Database Files Used

| File | Role | Status |
|---|---|---|
| SXMSDH | Exam Schedule header (primary) | Not found (not staged) |
| SXMSDD | Exam Schedule detail (primary) | Not found (not staged) |
| SXMENR | Examiner enrolment | Not found (not staged) |
| SXMEAP | Exam application | Not found (not staged) |
| SGMEXM | Examination register | Not found (not staged) |
| SGMGRD | Grade Master | Not found (not staged) |
| SSTMST | Student Master | Not found (not staged) |
| SXMCAN | Candidate Master | Not found (not staged) |
| STCMST | Teacher Master | Available (staged in SST930 folder) |
| SXMTCH | Teaching Teacher Master | Not found (not staged) |
| TBLSTR | School/Store Master | Available (MMSRC) |
| TBLFLD | Code Table | Available (MMSRC) |
| SCHUSR | School User | Not found (not staged) |
| SCHUAL | User School Access (commented-out path) | Available (staged) |
| MENUCTL | System Control | Available (CTLSRC) |
| SXM555FM | Display file (SCRN1) | Available |
| SXM556RP | Printer file (report) | Available |

---

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth in SXM555CL (MINLVL=1, PRGNM='SXM555') | Silent exit on failure |
| Per-school authority | Flag test OUTCDA = 'Y'; original SCHUAL chain + SGM527 call commented out (07/03/2012) | Effective behaviour as staged: Unable to determine from source code |
| Detail view | SXM542 opened with display-only option ('2') | No input possible from this module |
| Write authority | None against master files; SXM556 writes only to the printer file | -- |
| Batch submission | SBMJOB to a system-option-driven job queue (option 8228) | Queue name not confirmable from staging |

---

## 10. Error Messages

| ID | Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Examination Schedule Batch# cannot be blank !" | Batch number zero after Cmd02, Cmd03, or before Cmd07 | SCRN1 row 20, ind 21 |
| ERR,2 | "Examination Schedule Batch# not exist, please check!" | CHAIN SXMSDH not found (Cmd03 path, or GETREC on Cmd02/Cmd07/roll paths; all schedule fields cleared) | SCRN1 row 20, ind 21 |
| ERR,3 | "You are not authorised to access this school." | OUTCDA *NE 'Y' (flag never assigned in staged source) | SCRN1 row 20, ind 21 |

SXM556 declares two O-table entries, but they are not error messages -- they are the
break-line labels printed on the report: ERR,01 "----  Tea Break  ----" and ERR,02
"---- Lunch Break ----". The report program has no user-facing error messages; a
missing batch prints only the footer.

---

## 11. Known Gaps and Business Risks

| # | Item | Impact |
|---|---|---|
| 1 | SXM542 (detail display) is not staged | The display-only detail screen the user sees on Cmd03 cannot be fully documented |
| 2 | SPM739 (printer option program) is not staged | The legacy wrapper's printer resolution cannot be fully documented |
| 3 | SXMSDH / SXMSDD / SXMENR / SXMEAP / SGMEXM / SGMGRD / SSTMST / SXMCAN / SCHUSR / SXMTCH file definitions not staged | Field layouts, key sequences, and the detail scan selectivity (SETLL by batch, read to end of file with no per-record batch re-check) cannot be confirmed |
| 4 | OUTCDA is never assigned in SXM555 and is not declared in the staged DS spec | The effective outcome of the authority check as staged: Unable to determine from source code; the live member may differ |
| 5 | Examiner 2 name copy-paste defect (type '0' writes into the examiner 1 field) | Screen shows wrong/cleared examiner 1 name when examiner 2 type is '0' (BR-007) |
| 6 | Report batch scan: SETLL SXMSDD by batch, then READE to end of file with no per-record batch re-check | Later batches' lines would be included if present after the selected batch in file order; impact depends on the SXMSDD key layout (not staged): Unable to determine from source code |
| 7 | SXM556CL is marked "TO BE DELETED AWAY" but is still staged, and passes program name 'SPM589' to SPM739 | Unknown whether it is still reachable; printer option looked up under a foreign program name |
| 8 | Indicator 88/89 are used both as ROLLUP/ROLLDOWN keys and as CHAIN SXUSR not-found indicators inside the load routine | A failed creator/updater name lookup momentarily sets the rollup-key indicator; no functional effect visible in the staged source, but the reuse is fragile |
| 9 | OVRFLW threshold comment says "Max 15 line" but the code tests LINENO > 25 | Printed page length is governed by the 25-line threshold; the comment is stale |
| 10 | The batch report has no "batch not found" error -- it prints only the footer | If a batch is voided between Cmd07 and job execution, the user receives a nearly empty report with no explanation |
| 11 | Copy artefacts: SXM556CL declares an unused &PRT01 variable; SXM556 declares an unused NUM field; SXM555 declares an unused ADDFLG field; SXM556RP TEXT reads "Exam Scehdule - Report" (typo of "Schedule") | Documentation/maintenance noise only |
| 12 | ETYPE parameter (exam type P/W/blank) is passed to SXM542 but never assigned in SXM555 | The detail view always receives the blank (practical-equivalent) indicator from this module |

---

## 12. Considerations for Modernisation

- **Single-source batch keying:** SXMSDD is scanned by SETLL on the batch with a read to
  end of file; in a modern design the detail lines should be keyed (or filtered) on the
  batch number so the report cannot run past the selected batch.
- **Authority check:** the commented-out SCHUAL/SGM527 path with an active test on an
  unassigned flag should be completed or removed; the intended access model (per-school
  access for the schedule school) should be documented and implemented consistently.
- **Examiner name defect:** the examiner 2 resolution in SXM555 (type '0' branch writing
  to the examiner 1 field) should be fixed; the report program already has the correct
  pattern.
- **Report feedback:** SXM556 should raise a clear message (or job log entry) when the
  batch is missing, instead of printing only the footer.
- **Legacy wrapper:** decide and document whether SXM556CL remains a supported entry
  point; if not, remove it (its header already says "TO BE DELETED AWAY"). If it stays,
  the SPM739 program-name parameter should reference the correct program.
- **Indicator hygiene:** stop reusing indicators 88/89 for both rollup keys and file
  status inside the load routine.
- **Stale comments:** align the OVRFLW comment ("Max 15 line") with the actual 25-line
  threshold; fix the "Exam Scehdule" typo in the printer file text.

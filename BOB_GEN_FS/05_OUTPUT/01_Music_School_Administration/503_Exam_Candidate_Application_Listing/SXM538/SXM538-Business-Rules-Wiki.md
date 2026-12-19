# Exam Candidate Application Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Candidate Application Listing module (SXM538CL/SXM538, with batch report SXM539) in plain
business language. It is intended for business stakeholders, system analysts, testers,
and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module selects an exam centre (school/store), an exam period (YYYYMM), an
examination code, and exactly one report sorting order. It validates the selection and
then submits the candidate listing report (SXM539) to run as a background batch job.

**Screen reference:** SCRN1 (exam centre, exam period, exam code, sorting order; screen
title "Print Exam Application Candidates List") -- confirmed from local read of
01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM538FM.DSPF.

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

The Exam Candidate Application Listing module produces a printed listing of exam
candidate applications for one exam centre (school/store), one exam period
(YYYYMM), and one examination code, sorted by a single user-chosen order. The listing
covers candidates from the exam application records; for each candidate the report shows
the application number, candidate name, receipt number, instrument, grade, course
category, exam centre, model, teaching teacher, course unit, and taken status.

Three sorting orders are offered (exactly one must be chosen):

1. **By Teaching Teacher#**
2. **By Examination Grade**
3. **By Exam Application#**

The selection screen never writes to any file. When the selection is accepted (Cmd07),
the CL controller submits the report program SXM539 to a background print job queue and
shows the job status via the shared job message program.

| Property | Value |
|---|---|
| Module Name | Exam Candidate Application Listing |
| Primary Program | SXM538 |
| Controller | SXM538CL |
| Batch Report | SXM539 (printer file SXM539RP) |
| Screen File | SXM538FM |
| DDS Record Formats | SCRN1 (single selection screen) |
| Primary Database Files | SXMEAPL2 (exam application by centre + period, selection gate), SXMEAPL5/SXMEAPL4/SXMEAPL6 (exam application orderings used by the report) |
| Reference Files | SGMEXML1 (Examination Master), TBLSTR (School/Store Master), SGMGRD (Grade Master), SGMBSE (Base/Instrument), SGMCCU (Course Unit), STCMST (Teacher Master), SXMCAN (Exam Candidate), SXMTCH, SSTCMST (candidate name sources) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Candidate Application Listing |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program SXM538) |
| 5 | If authorised, the selection screen (SCRN1) opens with the user's own school number pre-filled when one was returned by the access check |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM538-User-Stories.md.

- **US-001:** Secure access to Exam Candidate Application Listing
- **US-002:** Select the exam centre, period, exam code, and sorting order
- **US-003:** Submit the candidate listing as a background job
- **US-004:** Clear error guidance when the selection cannot be processed

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM538CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'SXM538') before launching SXM538.
If the check fails, the program ends silently with no message.

Source: SXM538CL.CLP lines 20-39 (&PRGNM VALUE('SXM538'), &MINLVL VALUE(1), CALL SGM580, IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: The User's Own School Is Pre-filled at Startup

**Rule:** When the access check (SGM580) returns a school number, that number is loaded
into the Exam Centre field before the screen first opens. The school's full name
(30-character name field) is looked up in the School/Store Master and shown next to the
number. Since the August 2019 modification (stamp 050819), the school label uses the full
name instead of the short name and the label was changed from "School" to "Exam Centre".

Source: SXM538.RPG lines 42, 64-68 (PARM STRNO; STRNO CHAIN TBLSTR, found -> MOVEL STRNAM STRDSC); SXM538FM.DSPF row 6 ('Exam Centre.......:'); 050819 stamps at lines 66, 96, 145.

---

### BR-003: Exam Centre (School/Store) Number Is Required and Must Exist

**Rule:** The Exam Centre number must not be zero and must exist in the School/Store
Master.

**Business Impact:**
- Fail (zero): "Store / School must not be blank !"
- Fail (not found): "Store / School not exist, please check !"

Source: SXM538.RPG lines 135-153 (STRNO IFEQ *ZERO -> ERR,1; STRNO CHAIN TBLSTR, N99 -> ERR,2).

---

### BR-004: Access Authority Check Per Selected School

**Rule:** Before the listing can be submitted, the program checks whether the user is
authorised for the selected school. The original implementation (still visible,
commented out with a 07032 stamp) chained the User-School Access view (SCHUAL) on user
number plus school number and called the shared school access check (SGM527). In the
staged source the SCHUAL chain and the SGM527 call are commented out, but the test on
the resulting flag (OUTCDA) remains active; a failed test shows "You are not authorised
to access this school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check: Unable
  to determine from source code.

Source: SXM538.RPG lines 155-168 (SETOF 96; commented KEYSTR CHAIN SCHUAL and CALL SGM527 PARM INNUMB, QNUSR#, STRNO, QTRNUM, OUTCDA; active: OUTCDA IFNE 'Y' -> ERR,3, SETON 21).

---

### BR-005: Exam Period Is Required and Must Be a Valid Month

**Rule:** The Exam Period (YYYYMM) must not be zero and must represent a real calendar
month. The month is expanded to its first day and validated as a calendar date.

**Business Impact:**
- Fail (zero): "Exam Period must not be blank !"
- Fail (invalid month): "Invalid date keyed in !"

Source: SXM538.RPG lines 170-199 (PERIOD IFEQ *ZERO -> ERR,4; build TEMMM=PERIOD, TEMDD=01, DAT507 YMD->DMY, SGM525 calendar check -> ERR,6).

---

### BR-006: Candidates Must Exist for the Selected Centre and Period

**Rule:** At least one exam application record must exist for the combination of Exam
Centre number and Exam Period before the listing can proceed. The check scans the exam
application records keyed by centre and period.

**Business Impact:**
- Fail: "No candidate found for this PERIOD !"

Source: SXM538.RPG lines 201-216 (RTRREC = STRNO + PERIOD; SETLL/READE SXMEAPL2; record found -> FOUND='Y' GOTO OUT; none found -> ERR,5).

---

### BR-007: Examination Code Is Required and Must Exist

**Rule:** The Examination Code (8-character alpha code) must not be blank and must exist
in the Examination Master. When found, the internal exam number and the exam name are
loaded for display.

**Business Impact:**
- Fail (blank): "Examination Code must not be blank !"
- Fail (not found): "Examination Code not found, please check !"

Source: SXM538.RPG lines 220-239 (EXAM IFEQ *BLANKS -> ERR,7; EXAM CHAIN SGMEXML1, found -> EXMNUM=SXMNUM, EXMDSC=SXMNAM; N95 -> ERR,8).

---

### BR-008: Exactly One Report Sorting Order Must Be Selected

**Rule:** The three sorting order options (By Teaching Teacher#, By Examination Grade,
By Exam Application#) are mutually exclusive. Exactly one must be ticked; zero or more
than one is rejected.

**Business Impact:**
- Fail: "Please select one Report Sorting Order only !" with the offending option
  fields highlighted (each pair or all three highlighted as appropriate).

Source: SXM538.RPG lines 243-278 (all three blank -> ERR,9; all three ticked -> ERR,9; any pair ticked -> ERR,9; indicators 24/25/26 highlight the ticked options).

---

### BR-009: The Report Runs as a Background Batch Job

**Rule:** Only when Cmd07 (Accept) is pressed and every validation has passed does the
program end with a "continue" return code. The CL controller then submits the report
program SXM539 as a background job (job name SXM539) to a print job queue whose name is
obtained from the system options (option value 8228 via MENU16), passing the centre,
period, exam number, and sort order. After submission the shared job status program
(MSGJOBQ) is called for job SXM539. If the user pressed Cmd01 instead, the controller
ends without submitting anything.

**Business Impact:**
- The user is not blocked by the print run; job status can be seen via MSGJOBQ.
- The print job queue name is a system-wide option; if option 8228 is not maintained,
  the job queue used: Unable to determine from source code (MENU16 option table not
  staged).

Source: SXM538.RPG lines 280-297 (NKG GOTO START; SEL set to '1'/'2'/'3'; KEY1='KG'); SXM538CL.CLP lines 45-66 (CALL SXM538; IF &KEY1 *EQ 'KA' GOTO END; MENU16 PARM 8228 -> &JOBQ; SBMJOB CALL SXM539 PARM(&STRC &PERC &EXMC &SEL) JOB(SXM539) JOBQ(&JOBQ); CALL MSGJOBQ PARM('SXM539')).

---

### BR-010: Report Content and Sorting

**Rule:** The report (SXM539) reads the exam application records in the order matching
the selected sorting option (three physical orderings of the application data are used:
one per sort option) and prints, for each candidate application whose exam number matches
the selected examination code: application number, candidate name, candidate receipt
number, grade name, course category, exam centre, instrument type, model, teaching
teacher number/type/name, course unit name, and taken status. Candidates for a different
examination code are skipped. A page header is reprinted after every 48 detail lines.

**Business Impact:**
- One printed line per candidate application record for the selected centre, period, and
  exam code.
- The report footer prints "**** END OF REPORT ****".

Source: SXM539.RPG lines 148-268 (PRTDTA: SETLL/READE APPT5/APPT4/APPT6 by SEL; SXMNUM IFEQ EXMNUM else skip; SXMGRD/SXMCAN/SSTCMST/SGMBSE/SXMTCH/STCMST/SGMCCU lookups; OVRFLW at LINENO > 48); SXM539RP.PRTF HEADER/DETAIL/FOOTER record formats, 132-column page.

---

### BR-011: Candidate and Teacher Names Are Assembled by a Shared Utility

**Rule:** Candidate names are looked up in the exam candidate register (or the student
master for student-type candidates) and teacher names in the teacher master (or the
external teacher file); in every case the three name components (surname, given, other)
are concatenated into a single display name by the shared name-assembly utility (SST508).
If the lookup fails, the name is left blank.

Source: SXM539.RPG lines 192-255 (SXTYPE '1' -> CHAIN SSTCMST else CHAIN SXMCAN; SST508; SXETTY '0' -> CHAIN SXMTCH else CHAIN STCMST; SST508).

---

### BR-012: The Selection Screen Is Read-Only

**Rule:** SXM538 performs no writes to any file. All file access is read (chain/read).
The printing happens in the submitted SXM539 batch job.

Source: SXM538.RPG file declaration lines 19-24 (all files opened input-only) and absence of any WRITE/UPDAT/DELT operation in the program body.

---

### BR-013: Exam Centre Search (Cmd02) and Exam Code Search (Cmd03)

**Rule:** Cmd02 opens the shared store search (SGM526) which fills the Exam Centre
number; a non-zero result is re-validated against the School/Store Master. Cmd03 opens
the shared exam code search (SXM505) which fills the Examination Code; the code is then
resolved to its internal exam number and name from the Examination Master.

Source: SXM538.RPG lines 84-108 (KB: CALL SGM526; CHAIN TBLSTR -> STRNAM or ERR,1), lines 113-130 (KC: CALL SXM505 PARM EXAM; CHAIN SGMEXML1 -> EXMNUM, EXMDSC).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Application Listing] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Pre-fill exam centre from SGM580 result, look up school name in TBLSTR]
    D --> E[SCRN1 selection screen opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit without submitting]
    F -- Cmd02 Srch Store --> H[SGM526 store search fills centre] --> E
    F -- Cmd03 Srch Exam Code --> I[SXM505 exam search fills code and name] --> E
    F -- Cmd07 Accept --> J{Centre not zero and exists?}
    J -- no --> K[Error: centre blank or not exist] --> E
    J -- yes --> L{User authorised for this school?}
    L -- no --> M[Error: not authorised to access this school] --> E
    L -- yes --> N{Exam period present and valid month?}
    N -- no --> O[Error: period blank or invalid date] --> E
    N -- yes --> P{Candidates exist for centre and period?}
    P -- no --> Q[Error: no candidate found for this period] --> E
    P -- yes --> R{Exam code present and exists?}
    R -- no --> S[Error: exam code blank or not found] --> E
    R -- yes --> T{Exactly one sorting order ticked?}
    T -- no --> U[Error: select one report sorting order only] --> E
    T -- yes --> V[Return to controller]
    V --> W[Get print job queue name via MENU16 option 8228]
    W --> X[SBMJOB: run SXM539 report as background job] --> Y[Show job status via MSGJOBQ] --> G
```

Narrative:

1. The user selects the module. SXM538CL performs the SGM580 check (minimum level 1);
   on failure the program ends silently.
2. SCRN1 opens with the exam centre pre-filled when the access check returned one.
3. The user can: Cmd01 exit; Cmd02 search a store; Cmd03 search an exam code; Cmd07 to
   validate the selection.
4. Validation runs in order: centre present and existing; authority check; period
   present and valid; candidates exist for centre + period; exam code present and
   existing; exactly one sorting order.
5. On success the CL controller looks up the print job queue (option 8228), submits
   SXM539 as a background job, and shows the job status via MSGJOBQ.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Exam Centre (Cmd07) | Must not be zero | "Store / School must not be blank !" |
| V-002 | SCRN1 | Exam Centre (Cmd07) | Must exist in School/Store Master (TBLSTR) | "Store / School not exist, please check !" |
| V-003 | SCRN1 | Exam Centre (Cmd02 result) | Must exist in TBLSTR | "Store / School must not be blank !" (indicator 23 path) |
| V-004 | SCRN1 | Authority | User must be authorised for the selected school (flag test as staged) | "You are not authorised to access this school." |
| V-005 | SCRN1 | Exam Period | Must not be zero | "Exam Period must not be blank !" |
| V-006 | SCRN1 | Exam Period | Valid calendar month (SGM525, day 01) | "Invalid date keyed in !" |
| V-007 | SCRN1 | Centre + Period | At least one exam application record exists (SXMEAPL2) | "No candidate found for this PERIOD !" |
| V-008 | SCRN1 | Examination Code | Must not be blank | "Examination Code must not be blank !" |
| V-009 | SCRN1 | Examination Code | Must exist in Examination Master (SGMEXML1) | "Examination Code not found, please check !" |
| V-010 | SCRN1 | Sorting order | Exactly one of the three options ticked | "Please select one Report Sorting Order only !" |

---

## 7. Data Entities

### Exam Application (SXMEAPL2 / SXMEAPL5 / SXMEAPL4 / SXMEAPL6)

**Purpose:** The exam application records, exposed through four orderings (logical
files): SXMEAPL2 keyed by exam centre + period (used for the "candidates exist" gate),
and SXMEAPL5, SXMEAPL4, SXMEAPL6 used by the report for the three sorting options
(Teaching Teacher#, Examination Grade, Exam Application# respectively -- the physical
ordering behind each option: inferred from the SETLL/READE sequence in SXM539; exact key
layouts not staged). Fields used in the report: exam centre, period, application
number, exam number, candidate number/type, receipt number, instrument, grade number,
course category, model, teacher number/type, course unit, taken status.

### Examination Master (SGMEXML1)

**Purpose:** Register of examination codes. Read-only; resolves the typed/searched code
to the internal exam number and exam name, and provides the grade name through the
Grade Master during reporting.

### Grade Master (SGMGRD)

**Purpose:** Register of grades per exam. Read-only; the report chains it to replace the
grade number with the grade name for the selected exam.

### Base/Instrument (SGMBSE)

**Purpose:** Register of instruments. Read-only; supplies the instrument type name shown
in the report.

### Course Unit (SGMCCU)

**Purpose:** Register of course units. Read-only; supplies the course unit name shown in
the report.

### Teacher Master (STCMST) and External Teacher (SXMTCH)

**Purpose:** Registers of Yamaha staff teachers and external teachers. Read-only; the
report picks the teacher name from the file indicated by the teacher type flag.

### Exam Candidate (SXMCAN) and Student Master (SSTCMST)

**Purpose:** Registers of candidate names. Read-only; the report picks the name from the
register indicated by the candidate type flag.

### School/Store Master (TBLSTR)

**Purpose:** Register of schools and stores. Read-only; validates the exam centre and
supplies the school name for the screen and the short name for the report header.

### User-School Access (SCHUAL)

**Purpose:** Register of which schools each user may access. The original authority
implementation chained this file on user number plus school number (now commented out
with a 07032 stamp). Read-only.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1 and
the report header. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SXM538'), called by SXM538CL | Available (SCSRC) |
| SXM539 | Candidate listing report (submitted to batch by SXM538CL) | Available (companion, staged) |
| SXM539RP | Printer file for the report | Available (companion, staged) |
| MENU16 | System option lookup (print job queue name, option 8228), called by SXM538CL | Available (CTLSRC) |
| MSGJOBQ | Job status message after batch submission, called by SXM538CL | Available (CTLSRC) |
| SGM526 | Store search (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SXM505 | Exam code search (Cmd03) | Not found (not staged) |
| SGM527 | Per-school access authority check (call commented out in staged source; see BR-004) | Available (staged in _SUBPROGRAMS) |
| SST508 | Concatenate the three name parts into a display name (report) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| SGM525 | Calendar date validation (DDMMYYYY in, Y/N flag out) | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMEAPL2 | Read (SETLL/READE) | Exam application by centre + period; "candidates exist" gate in SXM538 |
| SXMEAPL5 | Read (SETLL/READE) | Report ordering for sort option 1 (By Teaching Teacher#) |
| SXMEAPL4 | Read (SETLL/READE) | Report ordering for sort option 2 (By Examination Grade) |
| SXMEAPL6 | Read (SETLL/READE) | Report ordering for sort option 3 (By Exam Application#) |
| SGMEXML1 | Read (CHAIN) | Examination Master |
| TBLSTR | Read (CHAIN) | School/Store Master |
| SGMGRD | Read (CHAIN) | Grade Master (report) |
| SGMBSE | Read (CHAIN) | Instrument/Base (report) |
| SGMCCU | Read (CHAIN) | Course Unit (report) |
| STCMST | Read (CHAIN) | Teacher Master (report) |
| SXMTCH | Read (CHAIN) | External Teacher (report) |
| SXMCAN | Read (CHAIN) | Exam Candidate names (report) |
| SSTCMST | Read (CHAIN) | Student Master (report) |
| SCHUAL | Read (CHAIN) | User-School Access; chain commented out in staged source |
| MENUCTL | Read (CHAIN key 1) | Screen and report header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM538' from SXM538CL; silent exit on failure |
| Per-school authority | Original design: SCHUAL chain + SGM527 call, flag test OUTCDA = 'Y'; in the staged source the chain and call are commented out but the flag test remains active (BR-004) |
| Write authority | No writes in this module; SXM539 writes only to the printer file |
| Delete | No delete function in this module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each) in SXM538. Messages are displayed in the red ERROR field at SCRN1 row 19.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Store / School must not be blank !" | Exam Centre zero on Cmd07, or a Cmd02 search result not in TBLSTR |
| ERR,2 | "Store / School not exist, please check !" | Exam Centre not found in TBLSTR on Cmd07 |
| ERR,3 | "You are not authorised to access this school." | Authority flag test (OUTCDA) not 'Y' |
| ERR,4 | "Exam Period must not be blank !" | Exam Period is zero |
| ERR,5 | "No candidate found for this PERIOD !" | No exam application record for the centre + period |
| ERR,6 | "Invalid date keyed in !" | Exam Period fails calendar validation (SGM525) |
| ERR,7 | "Examination Code must not be blank !" | Examination Code is blank |
| ERR,8 | "Examination Code not found, please check !" | Examination Code not found in SGMEXML1 |
| ERR,9 | "Please select one Report Sorting Order only !" | Zero or more than one sorting option ticked |

> **Note:** messages ERR,10 through ERR,15 are declared in the array but never assigned
> in the staged source.

SXM539 additionally reuses ERR,1-ERR,3 as the report header "Sorting By:" labels
("By Teaching Teacher#", "By Examination Grade", "By Exam Application#").

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Authority check partly commented out | The SCHUAL chain and SGM527 call are commented out (07032 stamp) but the active test on the resulting flag remains. The flag is never assigned and is not declared in the staged source, so the effective behaviour of the "not authorised" check cannot be determined from the staged source. The live member may differ. | BR-004 |
| Report program header mislabel | The SXM539 header comment block reads "Program Name : SXM534" (a copy-paste artefact); the program is in fact SXM539, called as SXM539 from SXM538CL. | BR-009, BR-010 |
| Physical file definitions not staged | SXMEAPL2/4/5/6, SGMEXML1, SGMGRD, SXMTCH, SSTCMST file definitions are not staged; key layouts for the three sort orderings cannot be confirmed (only inferred from the report's SETLL/READE sequence). | BR-006, BR-010 |
| Exam code search not staged | SXM505 (Cmd03 exam code search) is not staged; its search behaviour: Unable to determine from source code. | BR-013 |
| Print job queue from system option | The destination print job queue comes from system option 8228 (MENU16); the option table is not staged. | BR-009 |
| Shared utility dependencies | DATE10, DAT507, SGM525, SGM526, SGM527, SST508, MENU16, MSGJOBQ are shared programs. If they are unavailable in the target environment, validation, searches, and batch submission will not work. | BR-005, BR-009 |

---

## 12. Considerations for Modernisation

1. **Repair or remove the dead authority check.** The commented-out SGM527/SCHUAL logic
   and the orphaned flag test should be reconciled (same issue as in the SXM535 module).

2. **Restore the exam code search source.** SXM505 is not staged; it should be recovered
   for a complete module inventory.

3. **Use a single configurable sort model.** Three physical orderings of the application
   data are maintained for three sort options; a modern database sorts on demand with
   indexes, removing the duplication.

4. **Make the print destination configurable per module** rather than a shared system
   option number.

5. **Replace shared date and search utilities with built-in functions** (DATE10, DAT507,
   SGM525, SGM526).

6. **Fix the copied header comment in SXM539** ("Program Name : SXM534") to avoid
   maintenance confusion.

---

*End of SXM538 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM538FM.DSPF*
*Business rules traced to local staged source: SXM538CL.CLP, SXM538.RPG, SXM539.RPG, SXM539RP.PRTF*
*Document standard: Business View v2 | December 2026*

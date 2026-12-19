# Pre_Exam Preparation Report
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Pre_Exam
Preparation Report module (SXM574CL/SXM574, batch job SXM574JQ running reports SXM575 and
SXM576) in plain business language. It is intended for business stakeholders, system
analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module selects a school/store (or all schools), an exam period (YYYYMM), an
examination code, and one or both summary reports. It validates the selection and then
submits a background batch job that builds per-job work files and prints either the
"By School By Grade" preparation summary (SXM575), the "By Teaching Teacher" preparation
summary (SXM576), or both (SXM575 followed by SXM576).

**Screen reference:** SCRN1 (school/store, exam period, exam code, report selection;
screen title "Print Pre Examination Perparation - Report" -- the screen literal spells
"Preparation" as "Perparation") -- confirmed from local read of
01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM574FM.DSPF.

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

The Pre_Exam Preparation Report module produces printed preparation summaries for an
upcoming examination: for a given exam period (YYYYMM) and examination code, it counts
the candidates that have been applied, and (for the first report) the total examination
duration that must be scheduled. Two summary views are offered:

1. **Summary Report By Examination Candidates** (internal type 1) -- report title "Pre-
   Examination Preparation Report - By School By Grade" (program SXM575, printer file
   SXM575RP). One line per school and examination grade: number of candidates, total
   duration in minutes and hours; a Sub-Total line per school and a Grand-Total line at
   the end.

2. **Summary Report By Teaching Teachers** (internal type 2) -- report title "Pre-
   Examination Preparation Report - By Teaching Teacher" (program SXM576, printer file
   SXM576RP). One line per school, teaching teacher (number, type, name) and examination
   grade: number of candidates. No totals are printed.

The user may tick one report or both; ticking both runs the two reports back to back in
the same background job (internal type 3).

The "By Teaching Teacher" option is not available to every user: it is enabled only for
a head-office user profile (see BR-009).

The selection screen never writes to any file. When the selection is accepted (Cmd07),
the CL controller submits SXM574JQ to a background print job queue; the job creates a
private work-file member, calls SXM575 and/or SXM576, and cleans the work file up. Job
status is shown via the shared job message program (MSGJOBQ).

| Property | Value |
|---|---|
| Module Name | Pre_Exam Preparation Report |
| Primary Program | SXM574 |
| Controller | SXM574CL |
| Batch Job | SXM574JQ (CL) submitting report programs SXM575 and SXM576 |
| Report Programs | SXM575 (By School By Grade, printer file SXM575RP), SXM576 (By Teaching Teacher, printer file SXM576RP) |
| Screen File | SXM574FM |
| DDS Record Formats | SCRN1 (single selection screen) |
| Primary Database Files | SXMEAPL2 (exam application by school + period, selection gate in SXM574), SXMEAPL3 (exam application ordering read by the reports) |
| Reference Files | SGMEXML1 (Examination Master), SGMEXM (examination by internal number), SGMGRD (Grade Master), SGMDUR (Grade Duration), TBLSTR (School/Store Master), STCMST (Teacher Master), SXMTCH (Teaching Teacher Master), SCHUALL1 (User School Access), SCHUAL (User School Access, commented-out path), MENUCTL (System Control) |
| Work Files | WRKEAN (physical), WRKEANL3 (report 1 aggregation), WRKEANL4 (report 2 aggregation) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Pre_Exam Preparation Report |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program SXM574) |
| 5 | The user's school access list is scanned once: a head-office profile (store 150 with a flagged access record) gains the "By Teaching Teacher" option (BR-009) |
| 6 | If authorised, the selection screen (SCRN1) opens with the user's own school number pre-filled when one was returned by the access check |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM574-User-Stories.md.

- **US-001:** Secure access to Pre_Exam Preparation Report
- **US-002:** Select the school, exam period, examination code, and report(s)
- **US-003:** Submit the preparation reports as a background job
- **US-004:** Head-office access to the teacher workload view
- **US-005:** Clear error guidance when the selection cannot be processed

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM574CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'SXM574') before launching
SXM574. If the check fails, the program ends silently with no message.

Source: SXM574CL.CLP lines 37-40 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM 'SXM574' &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END; &MINLVL VALUE(1)).

---

### BR-002: The User's Own School Is Pre-filled at Startup

**Rule:** When the access check (SGM580) returns a school number, that number is loaded
into the School/Store field before the screen first opens. The school's short name is
looked up in the School/Store Master and shown next to the number; if the lookup fails
the description is left blank. The screen shows the hint "(Blanks = All School)" next to
the field.

Source: SXM574.RPG line 36 (PARM STRNO from the controller), lines 77-81 (SETOF 94; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC; not found -> MOVEL *BLANKS STRDSC); SXM574FM.DSPF row 6 ('(Blanks = All School)').

---

### BR-003: A Blank School/Store Means "All School"

**Rule:** The user may leave the School/Store field blank; when the field is zero the
description "ALL SCHOOL" is shown in the description field. In the reports, a blank
selection includes every active school (each printed under its own school number); a
non-blank selection restricts the reports to that school only.

**Business Impact:**
- Cmd02 search returning zero: the description shows "ALL SCHOOL" (informational, not an
  error).
- Cmd07 with a zero school: the description shows "ALL SCHOOL" and validation continues
  (the period, exam code, and report selection are still validated).

Source: SXM574.RPG lines 102-105 (KB: STRNO IFEQ *ZERO -> MOVEL ERR,1 STRDSC, where ERR,1 is the literal "ALL SCHOOL"), lines 149-153 (Cmd07: STRNO IFEQ *ZERO -> MOVEL ERR,1 STRDSC); SXM574.RPG O table line 304 (ERR,1 = 'ALL SCHOOL'); SXM575.RPG lines 199-206 and SXM576.RPG lines 201-208 (report school filter: selection zero -> every record kept, grouped by the record's own school; non-zero -> records for other schools skipped).

---

### BR-004: Selected School Must Exist in the School/Store Master

**Rule:** A non-zero School/Store number must exist in the School/Store Master (TBLSTR).
On Cmd07 the field is validated; the Cmd02 search result is also checked against the
master, but with a weaker outcome (see Business Impact).

**Business Impact:**
- Cmd02 result not found: the school description field is set to the literal "ALL
  SCHOOL" (the ERR,1 message is reused in this branch); no error message is displayed
  and no row is highlighted. The value is only rejected later on Cmd07.
- Cmd07 value not found: "Store / School not exist, please check !" is shown in the
  error row with the school row highlighted.

Source: SXM574.RPG lines 106-121 (KB: SETOF 89; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC; not found -> MOVEL ERR,1 STRDSC, where ERR,1 is the literal 'ALL SCHOOL'), lines 155-165 (Cmd07: SETOF 99; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC; not found -> MOVEL ERR,2 ERROR, SETON 21).

---

### BR-005: Access Authority Check Per Selected School

**Rule:** Before the report can be submitted, the program checks whether the user is
authorised for the selected school. The original implementation (still visible,
commented out with a 07032 stamp) chained the User School Access file (SCHUAL) on user
number plus school number and called the shared school access check (SGM527). In the
staged source the SCHUAL chain and the SGM527 call are commented out, but the test on
the resulting flag (OUTCDA) remains active; a failed test shows "You are not authorised
to access this school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1 with the
  school row highlighted.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check: Unable
  to determine from source code.

Source: SXM574.RPG lines 167-181 (SETOF 96; commented KEYSTR CHAIN SCHUAL and CALL SGM527 PARM INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1); active: OUTCDA IFNE 'Y' -> MOVEL ERR,3 ERROR, SETON 21).

---

### BR-006: Exam Period Is Required and Must Be a Valid Month

**Rule:** The Exam Period (YYYYMM) must not be zero and must represent a real calendar
month. The month is expanded to its first day and validated as a calendar date.

**Business Impact:**
- Fail (zero): "Exam Period must not be blank !"
- Fail (invalid month): "Invalid date keyed in !"

Source: SXM574.RPG lines 183-212 (PERIOD IFEQ *ZERO -> ERR,4, SETON 22; build TEMMM=PERIOD, TEMDD=01, MOVEL to XYYMM (YMD), Z-ADD 0 ZYYMM (DMY), CALL DAT507 YMD->DMY, CALL SGM525 calendar check -> ERRFDT='Y' -> ERR,6, SETON 22).

---

### BR-007: Candidates Must Exist for the Selected Period

**Rule:** Before the report can proceed (specific-school selections only), the program
confirms that exam application data exists for the selected school and period by
positioning to the first exam application record (SXMEAPL2) at or above the key
(school, period) and reading it. If a record is read, the selection passes; if no record
at or above the key exists, the selection is rejected. For an All School selection
(School/Store blank) this check is skipped entirely.

**Business Impact:**
- Fail: "No candidate found for this PERIOD !"

**Note:** the source does not verify that the read record's school/period exactly equals
the selection, so records for a later period (same school) or a later school also
satisfy the gate as staged. A second READE after a failed first READE is unreachable (the
file is already at end of file). See section 11.

Source: SXM574.RPG lines 214-232 (block wrapped in STRNO IFNE 0; RTRREC key = STRNO + PERIOD; SETLL SXMEAPL2; READE SXMEAPL2 98; record read -> MOVEL 'Y' FOUND, GOTO OUT; no record -> second, unreachable READE, then ERR,5, SETON 22).

---

### BR-008: Examination Code Is Required and Must Exist

**Rule:** The Examination Code (8-character alpha code) must not be blank and must exist
in the Examination Master (SGMEXML1). When found, the internal exam number and the exam
name are loaded and used to drive the reports.

**Business Impact:**
- Fail (blank): "Examination Code must not be blank !"
- Fail (not found): "Examination Code not found, please check !" (the internal exam
  number and name are cleared first)

Source: SXM574.RPG lines 236-255 (EXAM IFEQ *BLANKS -> ERR,7, SETON 23; SETOF 95; EXAM CHAIN SGMEXML1; found -> EXMNUM=SXMNUM, EXMDSC=SXMNAM; not found -> EXMNUM=0, MOVEL *BLANKS EXMDSC, ERR,8, SETON 23).

---

### BR-009: The "By Teaching Teacher" Report Is a Head-Office Option

**Rule:** At startup (before the screen first opens) the program scans the User School
Access file (SCHUALL1, keyed by internal user number and school number) for the signed-on
user. If any access record carries the flag SCHDFS = 'Y' and the user's SGM580 school
number is 150 (head-office education store), an internal indicator (14) is set. The
"Summary Report By Teaching Teachers" field on the screen (BYTCH) is declared with a
disabled (ND) display attribute unless that indicator is set, so only such users can
enter 'X' in it. The "Summary Report By Examination Candidates" field (BYPER) is
available to all authorised users. The indicator is set at most once per session and is
never cleared, even if the user later searches for a different school.

**Business Impact:**
- Users without the head-office profile can request report 1 only (or report 1 plus
  nothing else); attempting to tick both is impossible because the BYTCH field is not
  typeable.
- The exact business meaning of the SCHDFS flag: Unable to determine from source code.

Source: SXM574.RPG lines 46-67 (KEYSTR key list INNUMB + STRNO; SETLL SCHUALL1; READ loop; SCHDFS IFEQ 'Y' AND STRNUM ANDEQ 150 -> SETON 14, GOTO OUTR); SXM574FM.DSPF lines 84-85 and 92 (BYTCH: N14 DSPATR(ND), N14 DSPATR(PR)) versus BYPER (lines 93-95, no disabled attribute).

---

### BR-010: Report Selection Uses 'X' Ticks, One or Both Reports

**Rule:** The user selects which report(s) to print by typing 'X' in the option field(s):
only "Summary Report By Examination Candidates", only "Summary Report By Teaching
Teachers", or both. An empty selection, or any value other than 'X' or blank in a ticked
field, is rejected.

**Business Impact:**
- Fail: "Please select by 'X' only !" with the offending option field(s) highlighted
  (both fields highlighted when neither is selected; the specific field when a value is
  invalid).
- Success: the internal report type is set to 1 (candidates only), 2 (teachers only), or
  3 (both) and the controller submits the batch job.

Source: SXM574.RPG lines 257-294 (BYPER blank AND BYTCH blank -> ERR,9, SETON 24 and 25; BYPER not blank and not 'X' -> ERR,9, SETON 24; BYTCH not blank and not 'X' -> ERR,9, SETON 25; NKG GOTO START; both 'X' -> TYPE='3'; BYPER only -> TYPE='1'; BYTCH only -> TYPE='2').

---

### BR-011: The Report Runs as a Background Batch Job

**Rule:** Only when Cmd07 (Accept) is pressed and every validation has passed does the
screen program return without a "return" marker. The CL controller then submits SXM574JQ
as a background job (job name SXM574JQ) to a print job queue whose name is obtained from
the system options (option value 8228 via MENU16), passing the user number, school,
period, exam number, and report type. After submission the shared job status program
(MSGJOBQ) is called for job SXM574JQ. If the user pressed Cmd01 (Return) instead, the
controller ends without submitting anything.

**Business Impact:**
- The user is not blocked by the print run; job status can be seen via MSGJOBQ.
- The print job queue name is a system-wide option; if option 8228 is not maintained,
  the job queue used: Unable to determine from source code (MENU16 option table not
  staged).

Source: SXM574.RPG lines 89-92 (Cmd01: MOVEL 'KA' KEY1, GOTO END), lines 298-299 (END: SETON LR); SXM574CL.CLP lines 46-69 (CALL SXM574; IF &KEY1 *EQ 'KA' GOTO END; MENU16 PARM(8228) -> &JOBQ; SBMJOB CMD(CALL PGM(SXM574JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SXM574JQ) JOBQ(&JOBQ); CALL MSGJOBQ PARM('SXM574JQ')).

---

### BR-012: Each Batch Job Uses a Private Work-File Member

**Rule:** SXM574JQ obtains a next-available member name from the shared work-file member
locator (MBRGET), adds that member to the WRKEAN work file (ADDMBR), and overrides the
work file (and the logical files built on it) to the private member before calling the
report programs. After the reports run, the logical members (WRKEANL3, WRKEANL4) and the
base member are removed (ZAPMBR) and all overrides are deleted (DLTOVR *ALL). Two
concurrent jobs therefore cannot interfere with each other's aggregation data.

Source: SXM574JQ.CLP lines 18-58 (CALL MBRGET PARM(&MBR); CALL ADDMBR PARM('WRKEAN' &MBR); OVRDBF WRKEAN MBR(&MBR); per type: ADDLFMBR WRKEANL3/WRKEANL4 + OVRDBF + CALL SXM575/SXM576 + ZAPMBR; final CALL ZAPMBR PARM('WRKEAN ' &MBR); DLTOVR FILE(*ALL)).

---

### BR-013: Report Type 1 -- By School By Grade (SXM575)

**Rule:** The "By School By Grade" report prints, for the selected exam period and
examination, one line per school and examination grade with the number of candidates and
the total examination duration in minutes and hours. Records are aggregated into the
private work file WRKEANL3 keyed by (school, grade):

- The exam application records (SXMEAPL3) are read from the first record of the selected
  period in file order.
- Records are kept only when: the school matches the selection (blank selection keeps
  all schools, BR-003), the record status is 'A' (active), the grade exists in the Grade
  Master, the record's exam number equals the selected examination, and a duration exists
  for the grade in the Grade Duration file (grades without a duration are excluded from
  this report).
- Candidate counts and durations (in minutes, from the Grade Duration file) are summed
  per school and grade.
- On print: one line per school/grade with the school number and centre short name shown
  on the first line of each school group (repeated school lines show a blank school
  number and name); a "Sub-Total :" line per school group (candidate count, total
  minutes, total hours); a "Grand-Total:" line at the end of the report.
- Hours are computed per line as minutes divided by 60 (rounded to nearest, half-up); the
  Sub-Total/Grand-Total hours columns sum these per-line hour values, which may differ
  from total-minutes divided by 60.
- A page header is reprinted after 50 printed lines.

Source: SXM575.RPG lines 194-248 (RTRDTA: SETLL SXMEAPL3 PERIOD; school filter lines 199-206; SXESTS IFNE 'A' skip line 208-210; SXMGRD chain N95 skip; SXMNUM IFNE EXMNUM skip; SGMDUR chain not found skip; WRKEANL3 chain 67 -> accumulate and update / create), lines 120-184 (PRTDTA: group by WXSSTR, WRITESUBTOT on group change and at end, WXRDIC DIV 60 HR 155H, SCAN#/MSDUR/HSDUR and GCAN#/MGDUR/HGDUR accumulation, OVRFLW LINENO IFGT 50); SXM575RP.PRTF HEADER/DETAIL/SUBTOT/GRDTOT/FOOTER record formats, 132-column page, library BIDEVPGM.

---

### BR-014: Report Type 2 -- By Teaching Teacher (SXM576)

**Rule:** The "By Teaching Teacher" report prints, for the selected exam period and
examination, one line per school, teaching teacher, and examination grade with the
number of candidates. Records are aggregated into the private work file WRKEANL4 keyed
by (school, teacher number, teacher type, grade):

- The same extraction and filters apply as BR-013, except the Grade Duration check is
  not performed (durations are not part of this report).
- On print: the school number and centre short name are shown on the first line of each
  school group; for each line the teacher name is resolved by teacher type: type '1'
  looks up the Teacher Master (STCMST), any other type looks up the Teaching Teacher
  Master (SXMTCH); the three name parts are concatenated by the shared name utility
  (SST508); if the lookup fails the name is left blank. The business meaning of the
  teacher type codes: Unable to determine from source code (only '1' versus other is
  distinguished by the source).
- No sub-total or grand-total lines are printed; the report ends with "**** END OF
  REPORT ****". A page header is reprinted after 50 printed lines.

Source: SXM576.RPG lines 190-241 (RTRDTA: same filters without the SGMDUR check; WRKEANL4 keyed by STRNO1 + SXETCH + SXETTY + SXGRDN), lines 149-177 (PRTDTA: WTRNO group handling; WXETTY IFEQ '1' -> CHAIN STCMST else CHAIN SXMTCH; CALL SST508 PARM (STFNAM/STLNAM/STONAM or SXFNAM/SXLNAM/SXONAM), TNAME; not found -> TNAME blanks); SXM576RP.PRTF HEADER/DETAIL/FOOTER record formats, 132-column page, library BIDEVPGM.

---

### BR-015: Report Headers and Footers

**Rule:** Both reports print a header on the first page and on every overflow page:
program name, the controller/menu title from the System Control file (MENUCTL), the
signed-on user ID, the system date (with century, via DATE10) and time, the title
("Pre-Examination Preparation Report - By School By Grade" or "Pre-Examination
Preparation Report - By Teaching Teacher"), "For Period:" with the selected period, the
exam code and exam name (resolved from the Grade/examination master SGMEXM by internal
number; left blank if the lookup fails), and the page number. Both reports end with the
footer line "**** END OF REPORT ****".

Source: SXM575.RPG / SXM576.RPG (CHAIN SGMEXM 93 -> EXAM=SXMSNM, EXMDSC=SXMNAM else blanks; INIT: OPEN/CHAIN/CLOSE MENUCTL, CALL DATE10 -> SCDATE; OVRFLW: LINENO IFGT 50 -> WRITEHEADER); SXM575RP.PRTF / SXM576RP.PRTF HEADER and FOOTER record formats.

---

### BR-016: The Module Is Read-Only Against Master Data

**Rule:** No master file is updated, inserted, or deleted by any program in this module.
SXM574 performs only read/chain access. SXM575 and SXM576 write only to the private
WRKEAN work-file members (created and removed by SXM574JQ) and to the printer file.

Source: SXM574.RPG file declarations (all disk files input-only), SXM575.RPG / SXM576.RPG (writes limited to WRKEANL3 / WRKEANL4 and the PRINTER file).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Pre_Exam Preparation Report] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> Z[Program ends silently, return to menu]
    B -- authorised --> C[Scan user school access list SCHUALL1: store 150 with flag SCHDFS=Y enables the By Teaching Teacher option]
    C --> D[Pre-fill school from SGM580 result, look up short name in TBLSTR]
    D --> E[SCRN1 selection screen opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit without submitting]
    F -- Cmd02 Srch Store --> H[SGM526 store search; zero shows ALL SCHOOL, otherwise re-validate in TBLSTR] --> E
    F -- Cmd03 Srch Exam Code --> I[SXM505 exam code search; resolve code to exam number and name in SGMEXML1] --> E
    F -- Cmd07 Accept --> J{School zero or exists in TBLSTR}
    J -- not exist --> K[Error: Store / School not exist, please check] --> E
    J -- zero or yes --> L{User authorised for this school}
    L -- no --> M[Error: not authorised to access this school] --> E
    L -- yes --> N{Exam period present and valid month}
    N -- no --> O[Error: period blank or invalid date] --> E
    N -- yes --> P{Specific school and records exist at or above school and period}
    P -- no --> Q[Error: no candidate found for this period] --> E
    P -- yes --> R{Exam code present and exists}
    R -- no --> S[Error: exam code blank or not found] --> E
    R -- yes --> T{One or both options ticked with X}
    T -- no --> U[Error: please select by X only] --> E
    T -- yes --> V[Report type 1, 2, or 3; return to controller]
    V --> W[Get print job queue name via MENU16 option 8228]
    W --> X[SBMJOB: run SXM574JQ as background job]
    X --> Y1[MBRGET + ADDMBR: private WRKEAN member]
    Y1 --> Y2{Report type}
    Y2 -- 1 or 3 --> Y3[Aggregate to WRKEANL3, run SXM575 By School By Grade, ZAPMBR]
    Y2 -- 2 or 3 --> Y4[Aggregate to WRKEANL4, run SXM576 By Teaching Teacher, ZAPMBR]
    Y3 --> Y5[ZAPMBR work member, DLTOVR *ALL]
    Y4 --> Y5
    Y5 --> Y6[Show job status via MSGJOBQ] --> G
```

Narrative:

1. The user selects the module. SXM574CL performs the SGM580 check (minimum level 1);
   on failure the program ends silently.
2. SXM574 scans the user's school access list once for the head-office gate (BR-009),
   pre-fills the school, and opens SCRN1.
3. The user can: Cmd01 exit; Cmd02 search a store; Cmd03 search an exam code; Cmd07 to
   validate the selection.
4. Validation runs in order: school exists (zero allowed = all school); authority check;
   period present and valid; exam application records exist; exam code present and
   existing; report selection ticks.
5. On success the CL controller looks up the print job queue (option 8228), submits
   SXM574JQ as a background job, and shows the job status via MSGJOBQ.
6. In the background job, a private work-file member is created; SXM575 and/or SXM576
   aggregate the application data and print; the work-file members are then removed.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School/Store (Cmd02 result) | Must exist in School/Store Master (TBLSTR) when non-zero | Not found: the "ALL SCHOOL" literal is shown in the description field, with no error flag (defect; see Known Gaps); zero also shows "ALL SCHOOL". The value is rejected later at Cmd07 (V-002) |
| V-002 | SCRN1 | School/Store (Cmd07) | Must exist in TBLSTR when non-zero | "Store / School not exist, please check !" (error row, school row highlighted) |
| V-003 | SCRN1 | Authority | User must be authorised for the selected school (flag test as staged) | "You are not authorised to access this school." |
| V-004 | SCRN1 | Exam Period | Must not be zero | "Exam Period must not be blank !" |
| V-005 | SCRN1 | Exam Period | Valid calendar month (day 01 via DAT507 + SGM525) | "Invalid date keyed in !" |
| V-006 | SCRN1 | School + Period (specific school selection only; skipped for All School) | Exam application record exists at or above (school, period) in SXMEAPL2 | "No candidate found for this PERIOD !" |
| V-007 | SCRN1 | Examination Code | Must not be blank | "Examination Code must not be blank !" |
| V-008 | SCRN1 | Examination Code | Must exist in Examination Master (SGMEXML1) | "Examination Code not found, please check !" |
| V-009 | SCRN1 | Report selection | One or both option fields ticked with exactly 'X' | "Please select by 'X' only !" (fields 24/25 highlighted as appropriate) |

---

## 7. Data Entities

### Exam Application (SXMEAPL2 / SXMEAPL3)

**Purpose:** The exam application records. SXMEAPL2 is keyed by school + period and is
used by the selection program as the "candidates exist" gate. SXMEAPL3 is the ordering
read by both report programs, starting from the first record of the selected period.
Fields provable from usage: school (STRNO), period (PERIOD), report school (SXESTR),
status (SXESTS), grade number (SXGRDN), exam number (SXMNUM), teacher number (SXETCH),
teacher type (SXETTY).

### Examination Master (SGMEXML1) and Examination (SGMEXM)

**Purpose:** Registers of examinations. SGMEXML1 is keyed by exam code and resolves the
code to the internal exam number and name (screen). SGMEXM is keyed by internal exam
number and resolves the number back to the code and name for the report header.

### Grade Master (SGMGRD)

**Purpose:** Register of grades per exam. Read-only; used both to filter records (grade
must exist and must belong to the selected exam) and to print the grade name.

### Grade Duration (SGMDUR)

**Purpose:** Register of examination durations per grade (minutes). Read-only; used only
by report 1 (SXM575) -- records for grades without a duration are excluded from that
report.

### School/Store Master (TBLSTR)

**Purpose:** Register of schools and stores. Read-only; validates the selected school,
supplies the short name for the screen (STSHRT) and the centre name column of the
reports.

### User School Access (SCHUALL1)

**Purpose:** Register of the schools each user may access, keyed by internal user number
and school number; records carry a school number (STRNUM) and a flag (SCHDFS). Scanned
once at startup for the head-office gate (BR-009). Read-only.

### User School Access (SCHUAL)

**Purpose:** Register used by the original (now commented-out) authority check; chained
on user number plus school number in the 07032-stamped code. Read-only (by design).

### Teacher Master (STCMST) and Teaching Teacher Master (SXMTCH)

**Purpose:** Registers of teacher names (three name parts each). Read-only; report 2
picks the register by teacher type (type '1' -> STCMST, other -> SXMTCH) and assembles
the display name with SST508.

### Work File (WRKEAN + WRKEANL3 / WRKEANL4)

**Purpose:** Per-job aggregation store. WRKEANL3 (report 1) holds one record per school
and grade with candidate count and total duration minutes; WRKEANL4 (report 2) holds one
record per school, teacher, type, and grade with candidate count. Created and removed by
SXM574JQ per job.

### System Control (MENUCTL)

**Purpose:** Provides the controller title shown on SCRN1 and the report header.
Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SXM574'), called by SXM574CL | Available (SCSRC) |
| SXM574 | Selection screen program, called by SXM574CL | Available (companion, staged) |
| SXM574JQ | Batch job controller (work file + report calls), submitted by SXM574CL | Available (companion, staged) |
| SXM575 | Report 1: By School By Grade (printer file SXM575RP), called by SXM574JQ | Available (companion, staged) |
| SXM576 | Report 2: By Teaching Teacher (printer file SXM576RP), called by SXM574JQ | Available (companion, staged) |
| MENU16 | System option lookup (print job queue name, option 8228), called by SXM574CL | Available (CTLSRC) |
| MSGJOBQ | Job status message after batch submission, called by SXM574CL | Available (CTLSRC) |
| MBRGET | Next available work-file member name, called by SXM574JQ | Not found (live library unconfirmed; staged in _SUBPROGRAMS) |
| ADDMBR | Add member to WRKEAN, called by SXM574JQ | Not found (live library unconfirmed; staged in _SUBPROGRAMS) |
| ZAPMBR | Remove work-file members, called by SXM574JQ | Not found (live library unconfirmed; staged in _SUBPROGRAMS) |
| SGM526 | Store search (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SXM505 | Exam code search (Cmd03) | Not found (not staged) |
| SGM527 | Per-school access authority check (call commented out in staged source; see BR-005) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century (screen and reports) | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY) for period validation | Available (CTLSRC) |
| SGM525 | Calendar date validation (DDMMYYYY in, Y/N flag out) | Available (staged in _SUBPROGRAMS) |
| SST508 | Concatenate the three name parts into a display name (report 2) | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMEAPL2 | Read (SETLL/READE) | Exam application by school + period; "candidates exist" gate in SXM574 |
| SXMEAPL3 | Read (SETLL/READE) | Exam application ordering read by SXM575 and SXM576 from the selected period |
| SGMEXML1 | Read (CHAIN) | Examination Master (by exam code) |
| SGMEXM | Read (CHAIN) | Examination register (by internal number) for report headers |
| SGMGRD | Read (CHAIN) | Grade Master (filter + grade name in reports) |
| SGMDUR | Read (CHAIN) | Grade Duration in minutes (report 1 only) |
| TBLSTR | Read (CHAIN) | School/Store Master |
| SCHUALL1 | Read (SETLL/READ) | User School Access; startup scan for the head-office gate |
| SCHUAL | Read (CHAIN) | User School Access; chain commented out in staged source |
| STCMST | Read (CHAIN) | Teacher Master (report 2, teacher type '1') |
| SXMTCH | Read (CHAIN) | Teaching Teacher Master (report 2, other teacher types) |
| WRKEAN | Update (work file, private member) | Base work file; members added/removed per job |
| WRKEANL3 | Update (work file, private member) | Logical file for report 1 aggregation |
| WRKEANL4 | Update (work file, private member) | Logical file for report 2 aggregation |
| MENUCTL | Read (CHAIN key 1) | Screen and report header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM574' from SXM574CL; silent exit on failure |
| Per-school authority | Original design: SCHUAL chain + SGM527 call, flag test OUTCDA = 'Y'; in the staged source the chain and call are commented out but the flag test remains active (BR-005) |
| Head-office gate | BYTCH (By Teaching Teacher) option enabled only for SGM580 school 150 with a SCHUALL1 record flagged SCHDFS='Y' (BR-009) |
| Write authority | No master-file writes; the batch job writes only to private WRKEAN members and the printer file |
| Delete | Work-file members created by the job are removed by the job itself (ZAPMBR); no user-facing delete |

---

## 10. Error Messages

All messages are stored in a compile-time array (ERR, 15 elements, 60 characters each) in
SXM574. Error-row messages are displayed in the red ERROR field at SCRN1 row 19; school-
related messages from Cmd02 are displayed in the school description field instead.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "ALL SCHOOL" | School/Store is zero (Cmd02 result or Cmd07) -- informational, shown in the description field |
| ERR,2 | "Store / School not exist, please check !" | School not found in TBLSTR (Cmd02 result or Cmd07) |
| ERR,3 | "You are not authorised to access this school." | Authority flag test (OUTCDA) not 'Y' |
| ERR,4 | "Exam Period must not be blank !" | Exam Period is zero |
| ERR,5 | "No candidate found for this PERIOD !" | No exam application record at or above (school, period) |
| ERR,6 | "Invalid date keyed in !" | Exam Period fails calendar validation (SGM525) |
| ERR,7 | "Examination Code must not be blank !" | Examination Code is blank |
| ERR,8 | "Examination Code not found, please check !" | Examination Code not found in SGMEXML1 |
| ERR,9 | "Please select by 'X' only !" | No option selected, or an option value is not exactly 'X' |

> **Note:** messages ERR,10 through ERR,15 are declared in the array but never assigned
> in the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Authority check partly commented out | The SCHUAL chain and SGM527 call are commented out (07032 stamp) but the active test on the resulting flag remains. The flag is never assigned and is not declared in the staged source, so the effective behaviour of the "not authorised" check cannot be determined from the staged source. The live member may differ. (Same pattern as SXM535/SXM538.) | BR-005 |
| "Candidates exist" gate is positional | The SXMEAPL2 check reads the first record at or above the (school, period) key without verifying the key matches, so a later period or later school satisfies the gate as staged; the second READE after a failed first READE is unreachable. The practical impact depends on SXMEAPL2 key layout, which is not staged: Unable to determine from source code. | BR-007 |
| Head-office gate flag meaning unknown | The business meaning of the SCHDFS flag and the significance of store 150 beyond "head-office education" are not explained anywhere in the staged source. | BR-009 |
| Teacher type codes unknown | Report 2 distinguishes teacher type '1' (STCMST lookup) from other types (SXMTCH lookup); the meaning of the type codes is not documented in the source. | BR-014 |
| Physical file definitions not staged | SXMEAPL2/SXMEAPL3, SGMEXML1, SGMEXM, SGMGRD, SGMDUR, SCHUALL1, STCMST, SXMTCH, WRKEAN file definitions are not staged (STCMST is staged elsewhere under the SST930 module); key layouts and field lists beyond the fields used by the programs cannot be confirmed. | BR-007, BR-013, BR-014 |
| Exam code search not staged | SXM505 (Cmd03 exam code search) is not staged; its search behaviour: Unable to determine from source code. | BR-013 (Cmd03 flow) |
| Print job queue from system option | The destination print job queue comes from system option 8228 (MENU16); the option table is not staged. | BR-011 |
| Work-file utility programs | MBRGET, ADDMBR, ZAPMBR program sources are not staged in a confirmed library (staged copies exist in _SUBPROGRAMS only). | BR-012 |
| Hours rounding in report 1 | The hours columns sum per-line rounded hours (minutes/60, half-up), which can differ from the exact total; if business expects exact hours the report may appear to be off by a few hours. | BR-013 |
| Cmd02 not-found shows "ALL SCHOOL" | When the store search (Cmd02) returns a number that does not exist, the description field is set to the "ALL SCHOOL" literal (ERR,1 reused) with no error flag; the value is only rejected at Cmd07. A user could mistake the selection for "all schools". | BR-004 |
| Report scan has no end-of-period check | SXM575/SXM576 position by period (SETLL) and then read sequentially to the end of the file without re-checking the period per record; records of later periods would be included if such data exists in SXMEAPL3. The practical impact depends on the file contents: Unable to determine from source code. | BR-013, BR-014 |

---

## 12. Considerations for Modernisation

1. **Repair or remove the dead authority check.** The commented-out SGM527/SCHUAL logic
   and the orphaned flag test should be reconciled (same issue as in the SXM535 and
   SXM538 modules).

2. **Make the "candidates exist" gate exact.** Verify the read record actually matches
   the selected school and period instead of relying on file positioning, and remove the
   unreachable second read.

3. **Restore the exam code search source.** SXM505 is not staged; it should be recovered
   for a complete module inventory.

4. **Document the head-office gate.** The store-150 / SCHDFS flag combination and the
   teacher type codes should be captured in a data dictionary; the gate is currently
   discoverable only by reading the RPG.

5. **Use one configurable report set.** The two reports share an almost identical
   extraction routine (RTRDTA); a modern design would extract once and project the two
   aggregations in the query layer.

6. **Make the print destination configurable per module** rather than a shared system
   option number, and move the per-job work-file member management (MBRGET/ADDMBR/
   ZAPMBR) to transactional database objects.

7. **Fix the copied header artefacts.** The screen title misspells "Preparation" as
   "Perparation"; the SXM575/RPG header comment reads "Pre Exmaination Report" in
   SXM574. Cosmetic, but they propagate into printed output and maintenance notes.

---

*End of SXM574 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM574FM.DSPF*
*Business rules traced to local staged source: SXM574CL.CLP, SXM574.RPG, SXM574FM.DSPF, SXM574JQ.CLP, SXM575.RPG, SXM575RP.PRTF, SXM576.RPG, SXM576RP.PRTF*
*Document standard: Business View v2 | December 2026*

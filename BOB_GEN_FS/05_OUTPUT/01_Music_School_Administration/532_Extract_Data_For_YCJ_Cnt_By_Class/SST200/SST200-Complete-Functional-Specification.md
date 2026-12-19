# SST200 -- Extract Data For YCJ Cnt By Class#
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Extract Data For YCJ Cnt By Class# module (S532) is a single-report-month batch
extraction. The controller SST200CL creates per-run work-file members, calls the
interactive program SST200 for the selection screen, and, on acceptance, submits a
single background job (SST201JQ). SST201JQ builds a class list (SST201) for the
selected schools and course codes over one report month, enriches each class with
its class schedule details (class day, start time, class teacher), then hands the
rows to two downstream programs (SST202, SST204 -- not staged) that produce the
final "YCJ count by class" report, which is converted to CSV and delivered by email
(SMLFTPC1).

Unlike the terminated-student extract (S531), this module takes a single report
month (no From/To range) and has no exit-reason selection. The controller performs
no SGM580/GETUSR authentication; access is enforced by the calling menu and IBM i
object authority, with school scope limited to the user's authorised schools.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SST200CL.CLP | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ | Controller CLP (78 lines) |
| SST200.RPG | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ | Selection screen OPM RPG (431 lines) |
| SST200FM.DSPF | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ | Workstation display file (99 lines) |
| SST201.RPG | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ | Batch class-list build (196 lines) |
| SST201JQ.CLP | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ | Background job driver CLP (145 lines) |
| SST632 / SST640 | _SUBPROGRAMS\ (shared) | Multi-select school / course (called by SST200) |

### 1.2 Scope

In scope: the controller call chain, the complete SST200 selection session
(multi-select, month and schedule validation, work-file write), the SST201 batch
class extraction and schedule enrichment, and the SST201JQ output/delivery steps.
Out of scope: the internal behaviour of SST202, SST204 (not staged) and the CSV
/export and email utilities (DEV567, DEV568, DEV584, SMLFTPC1 -- not staged). Their
exact output content is "Unable to determine from source code."

---

## 2. Program Overview

### 2.1 SST200CL (Controller, CLP)

- 78 lines. Declares &CANCOD (8), &MCSE, &MSTR, &MRSN (1 each), &MBR1 (8),
  &XRUNDT/&XRUNTM (6 0), &XSCHDT/&XSCHTM (6), &RPYM (6 0), &RPYMC (6), and the
  MENU16 job-queue variables.
- MBRGET obtains a unique work-file member name; ADDMBR adds a member to WRKDPT
  and WRKDLC; OVRDBF overrides both to that member.
- CALL SST200 PARM(&MSTR &MCSE &RPYM &XRUNDT &XRUNTM &CANCOD). Note &MRSN is
  declared but NOT passed (this module has no exit-reason selection).
- If &CANCOD = 'CANCEL': GOTO END1 (ZAPMBR WRKDLC, WRKDPT).
- Otherwise: MENU16 option 9322 resolves the job queue name (&RUNQ); &RPYMC =
  &RPYM; if &XRUNDT = 0 the job is submitted immediately (SCREEN1), otherwise it
  is scheduled with SCDDATE/SCDTIME. SBMJOB CALL PGM(SST201JQ). MSGJOBQ 'SST201JQ'
  announces completion. END: DLTOVR FILE(*ALL).

### 2.2 SST200 (RPG -- selection screen)

- OPM fixed-format, written 05 Nov 2025 (Janice Tay).
- PLIST: MTRNUM (1, Multi-Sch Y/N), MCRSCD (1, Multi-Crse Y/N), WRPYM (6 0, report
  month YYYYMM), WRUNDT (6 0, run at date), WRUNTM (run at time), CANCOD (8).
- Files: SST200FM (workstation), MENUCTL (UC), MENUPRF (K), TBLSTR (K),
  SGMCCTL1 (K), WRKDPT (A), WRKDLC (A).
- Start-up: MOVEL 'CANCEL' CANCOD; OPEN/CHAIN/CLOSE MENUCTL; CHAIN MENUPRF by
  USERID (SDS 254-263) -> INUSR# (50) or 0; EXSR INIT.
- Main loop (tags START/END): EXFMT SCRN1; blank ERROR; clear indicators 21/23/25
  and 27. Cmd 01 (Return) -> CANCOD 'CANCEL', END. Cmd 02 (Multi School) -> CALL
  SST632 returning MTRNUM. Cmd 04 (Multi Course) -> CALL SST640 returning MCRSCD,
  then UNLCK WRKDPT. Per-return validation: CHKSTR (N22), CHKCSE (N24), report
  month (blank/format/year-range), run-at date/time pairing and range. On
  acceptance: EXSR WRTDTA, CANCOD 'ACCEPT', END.
- Subroutines: WRTDTA (write single selections to work files), CHKSTR (school
  existence + SGM527 authority), CHKCSE (course existence), INIT (defaults).

### 2.3 SST201 (RPG -- batch class-list build)

- PLIST: MTRNUM (1, Sel Sch Y/N), MCRSCD (1, Sel Course Y/N), WRPYM (6 0, report
  YM).
- Report-month window: WRPYMD = WRPYM*100; WFRYMD = WRPYMD+1 (first day);
  WTOYMD = WRPYMD+31 (last day).
- Files: MENUPRF, SGMCLSL1, SGMCLJL1 (record SGMCLJ, key WGMCLJL1), TBLSTR,
  SGMBSE, SGMCCTL3, SGMCCU, WRKDLC (A), WRKDPT (A), WRKDBT (A).
- Start-up: delete all existing WRKDBT rows; EXSR INTDTL; CHAIN MENUPRF -> INUSR#.
- If MTRNUM='N': expand WRKDLC with every TBLSTR school that SGM527 authorises.
- If MCRSCD='N': expand WRKDPT from SGMBSE bases with major flag non-zero, then
  every course code under each base from SGMCCTL3.
- Main loop: for each school in WRKDLC, read its classes from SGMCLSL1; a class is
  included only if its class end date is not before WFRYMD, its class start date is
  not after WTOYMD, its course unit exists (CHAIN SGMCCU), and its course code is
  in WRKDPT (CHAIN). The row is written to WRKDBT (school, class, start/end dates,
  item number, course number) and EXSR GETTCH enriches it.
- GETTCH: SETLL/READ SGMCLJL1 on the class number; the matching detail record is
  the one whose schedule start is on or before WTOYMD, schedule end is on or after
  WFRYMD, and start differs from end. It supplies class day (WSTELH), start time
  (WFYYMM from SCJSTI) and class teacher (WCJTCH). If none matches, the search
  falls back to the first detail record for the class.

### 2.4 SST201JQ (Background job, CLP)

- 145 lines. PARM(&RPYMC &MSTR &MCSE &MBR1).
- MENU16 option 9322 resolves the job queue. ADDMBR WRKDBT, WRKSCN; ADDLFMBR
  WRKSCNL2 (over WRKSCN); ADDMBR WORKF999; OVRDBF all of them plus WRKDLC, WRKDPT
  to SHARE(*YES).
- &RPYM = &RPYMC (MONMSG CPF0818). CLRPFM WRKDBT; CALL SST201(&MSTR &MCSE &RPYM).
  CLRPFM WRKSCN; CALL SST202(&RPYM). CALL SST204(&RPYM &TITLE).
- Output: &FTYP='CSV'; CALL DEV567(&TITLE &FTYP &MBR1); CALL DEV584(&TITLE &FTYP
  &MBR1 &EMAIL &MSGTX1 &MSGTX2); CALL DEV568 (OPT 36, MSG) and (OPT 37, CSV) to
  resolve output paths; CPYTOIMPF from WORKF999 to the message file and the CSV
  attachment; MONMSG CPF2817 -> GOTO END (skip delivery if the path is missing).
- Email: MENU55 option 0200 -> &MSGTAR, option 0214 -> &ATTTAR; CALL SMLFTPC1
  (&MSGFIL &MSGTAR &ATTTYP 'CSV' &ATTFIL &ATTTAR).
- END: DLTOVR FILE(*ALL); ZAPMBR WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, WRKDPT,
  WORKF999.

### 2.5 SST200FM (Display File)

- One record format SCRN1 (24x80, KEEP, BLINK). Title block "SST200", centred
  system name (CTLCTR), date/time, and footer (CTLSCR).
- Fields: WTRNAM (school name), WTRNUM (3, school code), WGCDSC (course
  description), WGCSNM (8, course code input), SCDATE (8, screen date), WRPYM (6,
  report month YYYYMM), WWRUND (8, run at date DD/MM/YYYY), WRUNTM (6, run at time
  HH:MM:SS), ERROR (60, error line).
- Command keys: Cmd 01 = Return, Cmd 02 = Multi School, Cmd 04 = Multi Course
  Code, Cmd 07 = Accept Selections. There is no Cmd 03.

---

## 3. Functional Specification

### 3.1 Start-up (SST200)

1. CANCOD pre-set to 'CANCEL'; the system control file MENUCTL is opened, chained
   and closed to obtain the screen header text.
2. The logged-on user profile is resolved to an internal user number (INUSR#) from
   MENUPRF (or 0 if absent).
3. INIT sets WTRNUM, course, and title defaults and pre-fills WRPYM with the
   current system year-month (SCDATE converted to YYYYMM via DAT507, divided by
   100).
4. SCRN1 is displayed with the report month pre-filled and no run-at date/time.

### 3.2 Multi-selection

- Cmd 02 (Multi School): CALL SST632 returns 'Y' if one or more schools were
  selected (work file WRKDLC written by SST632); the school fields are then
  write-protected. A blank/no selection resets MTRNUM to 'N'.
- Cmd 04 (Multi Course Code): CALL SST640 returns 'Y' if course codes were
  selected (WRKDPT written by SST640); the course fields are then write-protected.
  A blank/no selection resets MCRSCD to 'N'; WRKDPT is unlocked afterwards.

### 3.3 Single-value validation

- CHKSTR: if a single school code is entered it must exist in TBLSTR (else ERR,1);
  it is then checked against the user's authority via SGM527 (else ERR,9). Blank
  means "all authorised schools."
- CHKCSE: if a single course code is entered it must exist in SGMCCTL1 (else
  ERR,2); blank means "all courses."

### 3.4 Report-month and schedule validation

- Report Month (WRPYM) must be non-zero (ERR,3), a valid YYYYMM (ERR,4), and
  within the allowed year range (DAT506 message).
- Run at Date / Run at Time are paired and validated exactly as in S531
  (ERR,5 to ERR,8). Blank/blank means run immediately.

### 3.5 Accept and submit (WRTDTA + SST200CL)

- On Cmd 07 with all validations passed, WRTDTA writes any single school to WRKDLC
  and any single course to WRKDPT (multi selections were already written by the
  multi-select programs), and CANCOD is set to 'ACCEPT'.
- SST200CL resolves the job queue (MENU16 9322) and submits ONE background job
  SST201JQ -- scheduled at the run-at date/time if given, otherwise immediately --
  then sends the MSGJOBQ completion notification.
- On Cmd 01 the controller simply zaps the two work-file members and ends.

---

## 4. Logical Application Structure

```
Menu
  -> SST200CL (controller)
        -> MBRGET / ADDMBR / ZAPMBR    (work-file member management)
        -> SST200                       (selection screen)
             -> SST632                  (multi-select school -> WRKDLC)
             -> SST640                  (multi-select course -> WRKDPT)
             -> SGM527                  (school authority check)
             -> SST632/SST640, TBLSTR, SGMCCTL1, MENUCTL, MENUPRF
             -> SST200FM               (SCRN1)
        -> MENU16 (9322)               (job queue name)
        -> SBMJOB SST201JQ             (background job)
        -> MSGJOBQ                     (completion notification)
  SST201JQ (background)
        -> ADDMBR / ADDLFMBR / OVRDBF / ZAPMBR (work files)
        -> SST201                       (class list -> WRKDBT)
             -> TBLSTR, SGM527, SGMBSE, SGMCCTL3, SGMCCU, SGMCLSL1, SGMCLJL1
        -> SST202 (&RPYM)              (not staged)
        -> SST204 (&RPYM &TITLE)       (not staged)
        -> DEV567 / DEV568 / DEV584    (CSV export -- not staged)
        -> SMLFTPC1                    (email delivery -- not staged)
        -> MENU55 (200 / 214)          (mail / attachment targets)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu runs SST200CL; work-file members are created and SST200 opens SCRN1 with
   the report month pre-filled to the current system month.
2. The user optionally multi-selects schools (Cmd 02) and course codes (Cmd 04),
   and may type a single school or course code, then confirms the report month and
   an optional run-at date/time.
3. On each return the system validates school existence/authority, course
   existence, report month (blank, format, year range), and run-at date/time.
4. Cmd 01 cancels: the controller zaps the work files and ends. Cmd 07 accepts:
   single selections are written to the work files and SST200 returns.
5. SST200CL looks up the job queue (MENU16 9322) and submits ONE job SST201JQ
   (scheduled or immediate), then notifies via MSGJOBQ.
6. SST201JQ creates its own work files, expands the school/course selection to
   "all authorised / all standard" where blank, builds the class list for the
   report month in WRKDBT (SST201), enriches each class with its schedule detail,
   then runs SST202 and SST204 (not staged) to produce the YCJ-count report,
   converts it to CSV, and emails it via SMLFTPC1.
7. On completion (or if the attachment path is missing, CPF2817) the job removes
   all its work-file members and overrides.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Extract Data For YCJ Cnt By Class#] --> B[SST200CL creates work-file members and calls SST200]
    B --> C[SCRN1 opens with report month pre-filled to current month]
    C --> D{User action}
    D -- Cmd 02 Multi School --> E[CALL SST632, write selected schools to WRKDLC]
    D -- Cmd 04 Multi Course --> F[CALL SST640, write selected courses to WRKDPT]
    E --> G[Validate school, course, report month, run at date and time]
    F --> G
    D -- enter fields --> G
    G -- invalid --> C
    G -- Cmd 01 Return --> H[CANCOD CANCEL, controller zaps work files and ends]
    G -- Cmd 07 Accept, valid --> I[WRTDTA writes single selections, CANCOD ACCEPT]
    I --> J[SST200CL resolves job queue via MENU16 option 9322]
    J --> K{Run at Date provided}
    K -- yes --> L[SBMJOB SST201JQ scheduled at entered date and time]
    K -- no --> M[SBMJOB SST201JQ runs immediately]
    L --> N[MSGJOBQ notification SST201JQ]
    M --> N
    N --> O[SST201JQ creates WRKDBT WRKSCN WRKSCNL2 WORKF999 members]
    O --> P[CALL SST201 build class list for report month in WRKDBT]
    P --> Q[CALL SST202, then SST204 to produce YCJ count report]
    Q --> R[CSV export via DEV567 DEV568 DEV584]
    R --> S{Attachment path found}
    S -- no CPF2817 --> T[Skip delivery, go to cleanup]
    S -- yes --> U[Email CSV and message via SMLFTPC1]
    U --> V[Cleanup: ZAPMBR all work files, DLTOVR]
    T --> V
```

---

## 6. Decision Logic

| Decision | Condition (business terms) | Outcome |
|---|---|---|
| Multi school | Cmd 02 and SST632 returns Y | School fields write-protected; WRKDLC holds the list |
| Single school valid | Entered code in TBLSTR and SGM527 authorises | Accept; else ERR,1 / ERR,9 |
| Multi course | Cmd 04 and SST640 returns Y | Course fields write-protected; WRKDPT holds the list |
| Single course valid | Entered code in SGMCCTL1 | Accept; else ERR,2 |
| Report month | Non-zero, valid YYYYMM, in year range | Else ERR,3 / ERR,4 / DAT506 message |
| Run at date/time | Paired, valid date not before today, valid time not already past | Else ERR,5 to ERR,8 |
| Cancel | Cmd 01 | Zap work files, no job |
| Submit | Cmd 07 and all valid | One background job SST201JQ (scheduled or immediate) |
| Class included (batch) | Class end >= month start AND class start <= month end AND course unit exists AND course in selection | Row written to WRKDBT |
| Schedule detail match | Schedule start <= month end AND schedule end >= month start AND start not equal end | Day/time/teacher taken from that record |
| Delivery | Attachment path resolved (no CPF2817) | Email sent; else skip delivery |

---

## 7. State Transitions

No business record is updated. The module is extract-only. Transient state is the
per-run set of multi-member work files (WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL2,
WORKF999), created at start-up and removed at the end of the run (or on cancel).

---

## 8. Business Rules

The full business-rules reference is embedded below (identical to
`SST200-Business-Rules-Wiki.md` sections 3, 4, 5 and 6).

### 8.1 Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If entered, it must exist (ERR,1) and be authorised (ERR,9 pattern). | CHKSTR |
| BR-02 | Course code is optional. If entered, it must exist (ERR,2). | CHKCSE |
| BR-03 | Report Month (WRPYM, YYYYMM) is required. Blank is rejected (ERR,3) and a bad format is rejected (ERR,4). | SST200.RPG |
| BR-04 | The Report Month field is pre-filled with the current system year-month when the screen opens. | INIT |
| BR-05 | Multi-school and multi-course selection are provided by shared multi-select screens; selections are written to the school (WRKDLC) and course (WRKDPT) work files. | SST200.RPG Cmd 02/04 |
| BR-06 | Run at Date / Run at Time are optional. If either is entered both must be entered; date must be valid and not before the current date; time must be a valid HHMMSS and, if the current date, not before the current time (ERR,5 to ERR,8 pattern). Blank submits immediately. | SST200.RPG schedule validation |
| BR-07 | Cmd 07 (Accept Selections) writes the selections to the school and course work files and returns to the CL wrapper. | WRTDTA |
| BR-08 | Cmd 01 (Return) cancels: the CL wrapper removes the temporary work-file members and does not submit a batch job. | SST200CL |

### 8.2 Batch Processing Rules (SST201 / SST201JQ)

| No | Rule | Source basis |
|---|---|---|
| BR-09 | The batch job (SST201JQ) runs on the job queue held in menu option 9322. | SST201JQ |
| BR-10 | The job allocates its own work-file members (WRKDBT, WRKSCN, WRKSCNL2, WORKF999), clears the data file, then calls SST201 to build the class list. | SST201JQ |
| BR-11 | The report month is converted to a day window: From = first day of the month (YM*100 + 1) and To = last day of the month (YM*100 + 31). | SST201 |
| BR-12 | If no school was selected on screen, the batch fills the school list with every school the user is authorised for (SGM527 per school). | SST201 |
| BR-13 | If no course was selected on screen, the batch fills the course list from the user's course bases where the major flag is non-zero, then all course codes under those bases. | SST201 |
| BR-14 | A class is included only if its class end date is not before the first day of the report month, its class start date is not after the last day of the month, its course unit exists, and its course code is in the selected course list. | SST201 |
| BR-15 | For each included class, the class schedule (SGMCLJL1) is searched for a detail record whose schedule start is on or before the month end, schedule end is on or after the month start, and start differs from end. The matched record supplies the class day, start time and class teacher. If none matches, the search falls back to the first schedule record for the class. | SST201 GETTCH |
| BR-16 | The batch then calls SST202 (builds the YCJ count scan data) and SST204 (builds the report body/title). SST202 and SST204 were not found in any searched source library; their internal rules are: Unable to determine from source code. | SST201JQ |
| BR-17 | Output is written to the shared output file as CSV. A message file and a CSV attachment are produced (DEV567/DEV568) and transferred to the email server by the FTP program (SMLFTPC1) using mail/attachment targets from menu options 200 and 214. | SST201JQ |
| BR-18 | If the mail attachment file path is missing (CPF2817) the job skips delivery and goes straight to cleanup. | SST201JQ MONMSG |
| BR-19 | Cleanup removes all temporary work-file members and overrides created for the run (WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, WRKDPT, WORKF999). | SST201JQ END |

### 8.3 Output

- Email with a message file and CSV attachment listing the classes for the report
  month (school, class, class start/end, class teacher, class day, start time),
  with the YCJ count columns produced by SST202/SST204 (source not found --
  Unable to determine from source code).

---

## 9. User Stories

The full user stories are embedded below (identical to `SST200-User-Stories.md`).

### US-001 | Pick Schools and Courses for the Extract

**As a** student administration user,
**I want to** restrict the YCJ-by-class extract to specific schools and specific
course codes (or select many at once),
**so that** the extract only covers the part of the business I am responsible for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school code
  does not exist and the entry is not accepted.
- I can enter a school I am not authorised for; I am told I am not authorised and the
  entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is confirmed
  on the main screen.
- I can enter one course code; if the code does not exist I am told the course code
  does not exist.
- I can pick several course codes in one multi-select screen.
- If I enter nothing, the run later covers all my authorised schools and all standard
  courses.
- Pressing Return (Cmd 01) leaves the screen without submitting a run and removes my
  temporary selection data.

### US-002 | Pick the Report Month

**As a** student administration user,
**I want to** choose the report month for the YCJ-by-class extract,
**so that** the extract lists the classes that were running in the month I am
reviewing.

**Acceptance criteria**
- The report month field is pre-filled with the current year-month when the screen
  opens.
- I must enter the report month in YYYYMM format; a blank month is rejected with an
  error message.
- A badly formatted month is rejected with an error message.
- This extract uses a single report month; there is no From/To range and no exit
  reason selection.

### US-003 | Run the Extract Now or Schedule It

**As a** student administration user,
**I want to** either let the extract run straight away or schedule it for a future
date and time,
**so that** I can time the email delivery to my working day.

**Acceptance criteria**
- If I leave both Run at Date and Run at Time blank, the run is submitted immediately
  and I see a message that the batch job has been submitted.
- I can enter a future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS); the job is
  scheduled for that time on the batch queue and I see a submission confirmation.
- Entering only the date, or only the time, is rejected.
- An invalid date, a date in an unsupported year, or a date before the current date is
  rejected with an error message.
- An invalid time (for example seconds above 59, or an earlier time on the current
  date) is rejected with an error message.
- Accepting the screen (Cmd 07) saves the selections and hands over to the submission
  step.

### US-004 | Receive the YCJ-by-Class Extract by Email

**As a** student administration user,
**I want to** receive the YCJ-by-class result as a CSV attachment by email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The batch run converts the report month to a day window (first day to last day of
  the month).
- The batch builds the list of classes whose class period overlaps that month window.
- Only classes whose course exists and whose course code is within my selection are
  included.
- Each included class is enriched with its class schedule details: class day, start
  time and class teacher from the matching schedule record.
- The YCJ count columns are added by the downstream report programs (SST202/SST204).
- The result is emailed as a CSV file plus a message file to the configured mail
  target.
- If the email attachment cannot be prepared, the run finishes without delivering the
  email (no partial files are left on the shared folder).

---

## 9A. Embedded ERD (Business View)

> **Module:** Extract Data For YCJ Cnt By Class# (SST200CL / SST200 / SST201JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Physical Files:** TBLSTR, SGMBSE, SGMCCTL3, SGMCLSL1, SGMCLJL1, SGMCCU, WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL2, WORKF999, MENUPRF, MENUCTL

### 9A.1 Entity Overview

The interactive SST200 program opens the school master (TBLSTR), the course base
(SGMBSE), the course-by-base reference (SGMCCTL3), the course control (SGMCCTL1),
and the two multi-select work files (WRKDLC = selected schools, WRKDPT = selected
courses). It also opens MENUCTL (screen header) and MENUPRF (user resolution). This
module has no exit-reason file.

The batch program SST201 reuses the school master, course base, course-by-base,
course unit (SGMCCU), class schedule list (SGMCLSL1) and class schedule detail
(SGMCLJL1) references, and writes its output rows into the class extract work file
(WRKDBT) with school number, class number, class start/end dates, item number and
report year-month. The downstream programs SST202 and SST204 read that file and
write the scan (WRKSCN/WRKSCNL2) and output (WORKF999) files; their own reference
files are Unable to determine from source code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; expand to all authorised schools |
| Course Base | SGMBSE | SGBNUM | Source of the user's course bases during "all courses" expansion |
| Course By Base | SGMCCTL3 | SGBNUM | Expand base (major flag non-zero) to its course codes |
| Course Unit Reference | SGMCCU | SGUNUM | Existence check of a class's course unit before include |
| Class Schedule List | SGMCLSL1 | (WSTORE, class) | Source of the classes that overlap the report month |
| Class Schedule Detail | SGMCLJL1 | SCLNUM | Supplies class day, start time and class teacher per class |
| Selected Schools (work) | WRKDLC | WSTORE | Multi-selected / single school list |
| Selected Courses (work) | WRKDPT | ASNUM | Multi-selected / single course list |
| Class Extract (work) | WRKDBT | WTRNUM | Batch-built list of school/class rows for the report month |
| Scan File (work) | WRKSCN / WRKSCNL2 | (member) | Intermediate scan list built by SST202 (source not staged) |
| Output File (work) | WORKF999 | (member) | Final CSV output rows |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

### 9A.2 Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed; read in sequence when no school is selected so the user's
  authorised schools can be expanded (via SGM527).
- **COURSE_BASE** (SGMBSE): One row per course base, with a major flag. When no
  course is selected, only bases with a non-zero major flag are expanded.
- **COURSE_BY_BASE** (SGMCCTL3): Maps a course base to its individual course
  codes used during the "all courses" default.
- **COURSE_UNIT** (SGMCCU): One row per course unit; a class's course unit must
  exist before the row is accepted.
- **CLASS_SCHEDULE** (SGMCLSL1): One row per scheduled class, carrying the school,
  class number, course unit, course code and class start/end dates. The overlap
  test against the report month is performed against these dates.
- **CLASS_SCHEDULE_DETAIL** (SGMCLJL1): One row per class schedule detail,
  carrying schedule start/end, class day, start time and class teacher. The batch
  matches the detail whose window covers the report month (falling back to the
  first detail for the class).
- **SELECTED_SCHOOLS / SELECTED_COURSES** (WRKDLC / WRKDPT): Multi-member work
  files holding the user's current selection (or "blank = all authorised").
- **CLASS_EXTRACT** (WRKDBT): Batch-built list of school/class rows that overlap
  the report month, enriched with schedule detail, written by SST201.
- **YCJ_COUNT_DETAIL**: The final per-class YCJ count rows. Produced by SST202 and
  SST204 which are not staged; field list is Unable to determine from source code.

### 9A.3 Relationship Descriptions

- A school **has** many classes (CLASS_SCHEDULE.school_number references
  SCHOOL_MASTER).
- A course base **expands to** its course codes via COURSE_BY_BASE; only bases
  with a non-zero major flag are expanded during the "all courses" default.
- A course unit is **assigned to** a class; the unit must exist before the row is
  accepted.
- A class **has** schedule detail (CLASS_SCHEDULE_DETAIL) carrying day, start time
  and class teacher.
- The user **selects** schools and courses into the two multi-member work files.
- A class **builds** a CLASS_EXTRACT row when its end date is not before the
  month's first day and its start date is not after the month's last day, and its
  course unit and course code both resolve.
- CLASS_EXTRACT **feeds** the downstream YCJ count report; that step is Unable to
  determine from source code because SST202/SST204 are not staged.

### 9A.4 Key Design Notes

- The module is a selection-and-schedule front end for a single-month batch
  extraction. No permanent master file is written; all intermediates are
  multi-member work files created and zapped within one run.
- "Blank = all" is the default scope: a blank school expands to all authorised
  schools and a blank course expands to all standard course codes (major bases).
- The report month is a single YYYYMM value converted to an inclusive day window
  (day 1 to day 31) for the class overlap test.
- Schedule enrichment prefers the schedule detail record whose own start/end
  window covers the report month; otherwise the first detail record for the class
  is used.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        int school_number PK
        string school_name
        string short_name
    }
    COURSE_BASE {
        int base_number PK
        string base_name
        int major_flag
    }
    COURSE_BY_BASE {
        int base_number FK
        int course_code
    }
    COURSE_UNIT {
        int unit_number PK
        string unit_description
    }
    CLASS_SCHEDULE {
        int school_number FK
        int class_number
        int course_unit FK
        int course_code
        int class_start_date
        int class_end_date
    }
    CLASS_SCHEDULE_DETAIL {
        int class_number FK
        int schedule_start
        int schedule_end
        string class_day
        int start_time
        int class_teacher
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSES {
        int course_code
    }
    CLASS_EXTRACT {
        int school_number
        int class_number
        int class_start_date
        int class_end_date
        int item_number
        int report_ym
    }
    YCJ_COUNT_DETAIL {
        int school_number
        int class_number
        int ycj_count
    }

    SCHOOL_MASTER ||--o{ CLASS_SCHEDULE : "has classes in"
    COURSE_BASE ||--o{ COURSE_BY_BASE : "expands to course codes"
    COURSE_UNIT ||--o{ CLASS_SCHEDULE : "assigned to"
    CLASS_SCHEDULE ||--o{ CLASS_SCHEDULE_DETAIL : "has schedule detail"
    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects"
    COURSE_BY_BASE ||--o{ SELECTED_COURSES : "user selects"
    CLASS_SCHEDULE ||--o| CLASS_EXTRACT : "overlaps month builds"
    CLASS_SCHEDULE_DETAIL ||--o| CLASS_EXTRACT : "enriches day, time, teacher"
    CLASS_EXTRACT ||--o{ YCJ_COUNT_DETAIL : "counted by (not staged)"
```

---

## 10. Validation Rules

| ID | Screen | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School (accept) | Single code must exist in TBLSTR | ERR,1 "School selected does not exist." -- school highlighted |
| V-002 | SCRN1 | School (accept) | Single code must be authorised (SGM527) | ERR,9 "You are not authorised to access this school." -- school highlighted |
| V-003 | SCRN1 | Course (accept) | Single code must exist in SGMCCTL1 | ERR,2 "Course code selected does not exist." -- course highlighted |
| V-004 | SCRN1 | Report Month | Must not be blank (zero) | ERR,3 "Report month must not be blank." -- month highlighted |
| V-005 | SCRN1 | Report Month | Must be a valid YYYYMM month | ERR,4 "Report month must be in YYYYMM format." -- month highlighted |
| V-006 | SCRN1 | Report Month | Must be within the allowed year range (DAT506) | Validator message shown -- month highlighted |
| V-007 | SCRN1 | Run at Date / Time pairing | Time with blank date, or date with zero time | ERR,5 / ERR,7 |
| V-008 | SCRN1 | Run at Date | Must be a valid calendar date (IDATE) and in year range | ERR,5 / validator message -- date highlighted |
| V-009 | SCRN1 | Run at Date | Must not be before the current date | ERR,6 "Run at Date cannot be before Current Date." -- date highlighted |
| V-010 | SCRN1 | Run at Time | 000001-235959, minutes/seconds each 00-59, not already past when today | ERR,8 "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with
highlights until the user cancels (Cmd 01) or presses Cmd 07 with everything valid.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Selection (school / course / month) | Session state | Held in screen fields and written to WRKDLC / WRKDPT |
| Class extract row | Runtime (work file WRKDBT) | One row per included class for the report month |
| Report output | CSV stream file | Produced from WORKF999 via CPYTOIMPF |

---

## 12. Database Analysis

### 12.1 Reference and Work Files

Field-level business descriptions are given in Section 9A. The physical file
definitions for TBLSTR, SGMBSE, SGMCCTL1, SGMCCTL3, SGMCCU, SGMCLSL1, SGMCLJL1,
WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL2, WORKF999, MENUCTL and MENUPRF are not
staged with this module; the descriptions above derive from SST200/SST201 file
specs and usage.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        int school_number PK
        string school_name
    }
    CLASS_SCHEDULE {
        int school_number FK
        int class_number
        int class_start_date
        int class_end_date
    }
    CLASS_SCHEDULE_DETAIL {
        int class_number FK
        string class_day
        int start_time
        int class_teacher
    }
    CLASS_EXTRACT {
        int school_number
        int class_number
        int report_ym
    }
    SCHOOL_MASTER ||--o{ CLASS_SCHEDULE : "has classes in"
    CLASS_SCHEDULE ||--o{ CLASS_SCHEDULE_DETAIL : "has schedule detail"
    CLASS_SCHEDULE ||--o| CLASS_EXTRACT : "overlaps month builds"
```

---

## 13. Data Flow

1. Screen selections (school, course, report month, run-at date/time) flow into
   WRKDLC (school) and WRKDPT (course) and, for multi selections, are written by
   SST632/SST640.
2. SST201JQ passes the report month (&RPYM), the multi flags (&MSTR/&MCSE) and the
   work-file member name (&MBR1) into SST201.
3. SST201 reads WRKDLC/WRKDPT (expanding to all authorised schools / standard
   courses where blank), scans SGMCLSL1 for classes overlapping the month, and
   writes enriched rows to WRKDBT (day/time/teacher from SGMCLJL1).
4. SST202 and SST204 (not staged) consume WRKDBT and write WRKSCN/WRKSCNL2 and
   WORKF999.
5. WORKF999 is copied out as the message file and the CSV attachment, which
   SMLFTPC1 emails to the menu-configured targets.

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Selection (SCRN1)

- Header: program tag "SST200", centred system name (CTLCTR), date (SCDATE) and
  time, footer (CTLSCR).
- School: school code (WTRNUM, 3) and school name (WTRNAM, 40, write-protected when
  multi-selected).
- Course: course code (WGCSNM, 8) and course description (WGCDSC, 40).
- Report Month: WRPYM (6, YYYYMM), pre-filled to the current month.
- Run at Date (WWRUND, 8, DD/MM/YYYY) and Run at Time (WRUNTM, 6, HH:MM:SS), both
  optional.
- Error line (ERROR, 60).
- Command keys: Cmd 01 = Return, Cmd 02 = Multi School, Cmd 04 = Multi Course
  Code, Cmd 07 = Accept Selections. No Cmd 03.

---

## 15. Reports

The module has no in-module print file. Its output is an emailed CSV produced by
the (not staged) downstream report programs SST202/SST204 via DEV567/DEV568 and
SMLFTPC1. The exact report layout and YCJ count columns are Unable to determine
from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| SST200 | SST200CL | Selection screen | Available (staged, this module) |
| SST201 | SST201JQ | Batch class-list build | Available (staged, this module) |
| SST201JQ | SST200CL (SBMJOB) | Background job driver | Available (staged, this module) |
| SST632 | SST200 | Multi-select school -> WRKDLC | Available (_SUBPROGRAMS) |
| SST640 | SST200 | Multi-select course -> WRKDPT | Available (_SUBPROGRAMS) |
| SGM527 | SST200, SST201 | School authority check | Available (_SUBPROGRAMS) |
| SST202 | SST201JQ | YCJ count scan build | Not found |
| SST204 | SST201JQ | Report body / title build | Not found |
| MENU16 | SST200CL, SST201JQ | Job queue name (option 9322) | Available (CTLSRC) |
| MENU55 | SST201JQ | Mail/attachment targets (options 200/214) | Available (_SUBPROGRAMS) |
| MSGJOBQ | SST200CL | Job completion notification | Available (CTLSRC) |
| DEV567 / DEV568 / DEV584 | SST201JQ | CSV export / path resolution | Not found |
| SMLFTPC1 | SST201JQ | FTP/email delivery | Not found |
| MBRGET / ADDMBR / ZAPMBR | SST200CL, SST201JQ | Work-file member management | Not found |
| ADDLFMBR | SST201JQ | Add logical work-file member | Available (CTLSRC) |
| SGM525 / DAT505 / DAT506 / DAT507 / DATCHG / DATGET / DATE10 / IDATE | SST200 | Date/month validation | Available (staged) |

### 16.2 Display Files

| Display File | Used By | Formats |
|---|---|---|
| SST200FM | SST200 | SCRN1 (selection screen) |

---

## 17. Error Handling

- SST200 uses a 10-element ERR array (60 characters each). ERR,1 to ERR,9 are
  referenced by validation; ERR,10 ("You are not authorised to access this course
  code.") is defined but not referenced by any validation in the staged source
  (see Section 23.4).
- File operations use indicators: CHAIN MENUCTL error 99 is not acted on; CHAIN
  TBLSTR miss -> ERR,1; CHAIN SGMCCTL1 miss -> ERR,2.
- SST201JQ uses MONMSG: CPF0818 (numeric-to-character conversion, ignored during
  &RPYM conversion) and CPF2817 (missing file path) -- the latter GOTOs END to skip
  delivery.
- IBM i system messages otherwise surface directly to the user.

---

## 18. Security

No program-level SGM580 or GETUSR authentication exists in SST200CL or SST200.
Access is enforced by the calling menu and IBM i object authority. School scope is
restricted by the SGM527 authority check: a single entered school must be one the
user is authorised for, and a blank school expands only to the user's authorised
schools in the batch.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SST200CL]
    CLP --> PGM[SST200]
    PGM --> M1[SST632 - multi school]
    PGM --> M2[SST640 - multi course]
    PGM --> AUTH[SGM527 - school authority]
    CLP --> JOB[SST201JQ]
    JOB --> B1[SST201 - class list]
    JOB --> B2[SST202 - count scan, not staged]
    JOB --> B3[SST204 - report, not staged]
    JOB --> OUT[DEV567/568/584 + SMLFTPC1]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SST200CL | Controller |
| 1 | SST200 | Selection screen |
| 1 | SST201JQ | Background job |
| 2 | SST632 / SST640 | Multi-select screens |
| 2 | SGM527 | Authority check |
| 2 | SST201 | Class-list build |
| 2 | SST202 / SST204 | Not staged (count / report) |
| 2 | DEV567/568/584, SMLFTPC1 | Not staged (output / email) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SST200CL] --> PGM[SST200]
    PGM --> FM[(SST200FM)]
    PGM --> M1[SST632]
    PGM --> M2[SST640]
    PGM --> A1[SGM527]
    PGM --> F1[(TBLSTR)]
    PGM --> F2[(SGMCCTL1)]
    PGM --> F3[(MENUCTL)]
    PGM --> F4[(MENUPRF)]
    PGM --> W1[(WRKDLC)]
    PGM --> W2[(WRKDPT)]
    CLP --> JOB[SST201JQ]
    JOB --> B1[SST201]
    B1 --> F5[(SGMCLSL1)]
    B1 --> F6[(SGMCLJL1)]
    B1 --> F7[(SGMCCU)]
    B1 --> F8[(SGMBSE)]
    B1 --> F9[(SGMCCTL3)]
    B1 --> W3[(WRKDBT)]
    JOB --> B2[SST202]
    JOB --> B3[SST204]
    JOB --> OUT[SMLFTPC1 + DEV5xx]
```

---

## 21. Logical Architecture

Presentation: SST200FM (single selection screen) plus the shared SST632/SST640
multi-select screens. Control: GOTO-based screen loop inside SST200; a thin CL
controller (SST200CL) that manages work-file members and submits the single
background job. Data: reference files (TBLSTR, SGMCCTL1, SGMBSE, SGMCCTL3,
SGMCCU, SGMCLSL1, SGMCLJL1) plus per-run multi-member work files (WRKDLC, WRKDPT,
WRKDBT, WRKSCN, WRKSCNL2, WORKF999). Output: CSV emailed via a shared FTP utility.
The heavy report logic lives in the not-staged SST202/SST204.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate. SST200 (431 lines) and SST201 (196 lines) are GOTO-driven OPM RPG; the
selection screen reuses the same multi-select / validation / run-at schedule
pattern as S531 (SST100). SST201's class-overlap and schedule-enrichment logic
(GETTCH) is the main domain-specific complexity.

### 23.2 Notable Patterns

- "Blank = all" default scope: a blank school expands to all authorised schools
  (SGM527 per school) and a blank course expands to all standard course codes
  (major bases -> SGMCCTL3).
- Single-report-month design: one YYYYMM value converted to an inclusive day
  window (day 1 to day 31) for the class overlap test, unlike S531's From/To range.
- Schedule enrichment with a preferred match (window covering the report month)
  and a fallback to the first detail record for the class.
- Per-run multi-member work files created with MBRGET/ADDMBR and cleaned with
  ZAPMBR/DLTOVR.

### 23.3 Missing Documentation

- SST202 and SST204 (the actual YCJ count and report build) are not staged; their
  files, keys, and the report's columns/layout are Unable to determine from source
  code.
- DEV567/DEV568/DEV584 and SMLFTPC1 (CSV export and email) are not staged; their
  internals are out of scope.
- Physical file definitions for all reference and work files are not staged with
  this module.

### 23.4 Commented-out / removed code

- The display file carries the DDS-level TEXT "Event performance reporting
  selection screen", which does not match this menu (copy artifact from another
  program).
- The DSPF places the "Cmd 04" label at row 23 column 25 (the Cmd 02 position) and
  has no Cmd 03 label (copy artifact from the selection-screen family).
- Error message ERR,10 ("You are not authorised to access this course code.") is
  defined in the message list but is not referenced by any validation in SST200.RPG
  (copy artifact).
- In SST201JQ the DEV584 call receives email/message-text parameters (&EMAIL,
  &MSGTX1, &MSGTX2) that are declared but never assigned a value in the CLP (blank
  values passed).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| TBLSTR | Physical (school master) | CHAIN, SETLL, READ | Available (CTLSRC, shared) |
| SGMCCTL1 | Physical (course control) | CHAIN | Not found (definition not staged; usage confirmed) |
| SGMBSE | Physical (course base) | SETLL, READ | Not found (definition not staged; usage confirmed) |
| SGMCCTL3 | Physical (course by base) | SETLL, READE | Not found (definition not staged; usage confirmed) |
| SGMCCU | Physical (course unit) | CHAIN | Not found (definition not staged; usage confirmed) |
| SGMCLSL1 | Physical (class schedule list) | SETLL, READE | Not found (definition not staged; usage confirmed) |
| SGMCLJL1 | Physical (class schedule detail) | SETLL, READE | Not found (definition not staged; usage confirmed) |
| WRKDLC | Work file (selected schools) | CHAIN, WRITE | Available (MMSRC, shared) |
| WRKDPT | Work file (selected courses) | CHAIN, WRITE, UNLCK | Available (MMSRC, shared) |
| WRKDBT | Work file (class extract) | DELETE, WRITE | Available (staged in _SUBPROGRAMS) |
| WRKSCN / WRKSCNL2 | Work file (scan) | OVRDBF, ZAPMBR | Not found (definition not staged) |
| WORKF999 | Work file (output) | OVRDBF, CPYTOIMPF, ZAPMBR | Not found (definition not staged) |
| MENUCTL | Physical (menu control) | OPEN, CHAIN, CLOSE | Available (CTLSRC) |
| MENUPRF | Physical (user preference) | CHAIN | Available (CTLSRC) |
| SST200FM | Display file | WORKSTN | Available (staged, this module) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST200 / SST200CL / SST201 / SST201JQ | Available (staged, this module) |
| SST632 / SST640 | Available (_SUBPROGRAMS) |
| SGM527 | Available (_SUBPROGRAMS) |
| SST202 / SST204 | Not found |
| DEV567 / DEV568 / DEV584 | Not found |
| SMLFTPC1 | Not found |
| MENU16 | Available (CTLSRC) |
| MENU55 | Available (_SUBPROGRAMS) |
| MSGJOBQ | Available (CTLSRC) |
| SGM525 / DAT505 / DAT506 / DAT507 / DATCHG / DATGET / DATE10 / IDATE | Available (staged) |
| MBRGET / ADDMBR / ZAPMBR | Not found |
| ADDLFMBR | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST200FM | Available (staged, this module) |

### A.4 Printer Files

None. Output is an emailed CSV, not a printed report.

### A.5 Summary

5 module files staged (CLP, RPG, DSPF, batch RPG, batch CLP). Shared multi-select
and authority programs confirmed in _SUBPROGRAMS. 4 downstream report programs
(SST202, SST204) and 4 output/email utilities (DEV567, DEV568, DEV584, SMLFTPC1)
are Not found.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST200CL.CLP | 78 | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ |
| SST200.RPG | 431 | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ |
| SST200FM.DSPF | 99 | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ |
| SST201.RPG | 196 | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ |
| SST201JQ.CLP | 145 | 01_SOURCE_FILE\SST200_Extract_Data_For_YCJ_Cnt_By_Class\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SST200CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Next work-file member name | Not found |
| ADDMBR | Add member to WRKDPT / WRKDLC | Not found |
| SST200 | Run the selection screen | 01_SOURCE_FILE\SST200_..._By_Class\SST200.RPG |
| MENU16 | Resolve job queue name (option 9322) | Available (CTLSRC) |
| MSGJOBQ | Job completion notification | Available (CTLSRC) |
| ZAPMBR | Remove work-file members on cancel | Not found |
| (SBMJOB) SST201JQ | Submit the background job | 01_SOURCE_FILE\SST200_..._By_Class\SST201JQ.CLP |

### SST200.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-select school (returns MTRNUM) | _SUBPROGRAMS (Available) |
| SST640 | Multi-select course (returns MCRSCD) | _SUBPROGRAMS (Available) |
| SGM527 | School authority check (CHKSTR) | _SUBPROGRAMS (Available) |
| DAT507 / SGM525 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DATE10 | Date/month validation | Available (staged) |

### SST201JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Resolve job queue name (option 9322) | Available (CTLSRC) |
| ADDMBR / ADDLFMBR | Create work-file members (WRKDBT, WRKSCN, WRKSCNL2, WORKF999) | Not found / Available (CTLSRC) |
| SST201 | Build the class list for the report month | 01_SOURCE_FILE\SST200_..._By_Class\SST201.RPG |
| SST202 | YCJ count scan build | Not found |
| SST204 | Report body / title build | Not found |
| DEV567 / DEV568 / DEV584 | CSV export / path resolution | Not found |
| MENU55 | Mail (200) / attachment (214) targets | _SUBPROGRAMS (Available) |
| SMLFTPC1 | FTP/email delivery | Not found |
| ZAPMBR | Remove work-file members on cleanup | Not found |

---

*End of SST200 Functional Specification -- Business View v2.0*
*Built from staged source: SST200CL.CLP, SST200.RPG, SST200FM.DSPF, SST201.RPG, SST201JQ.CLP.*

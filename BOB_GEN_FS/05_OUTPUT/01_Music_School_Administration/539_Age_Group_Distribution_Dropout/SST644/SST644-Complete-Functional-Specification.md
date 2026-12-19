# SST644 -- Age Group Distribution & Dropout
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also in BR wiki section 5) |
| fig2 Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and Section 12.x |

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

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Type | Role |
|---|---|---|
| SST644CL.CLP | CL | Menu entry controller (submits the batch job) -- THIS module |
| SST644.RPG | OPM RPG | Selection screen program (month / run date / run time, validation) |
| SST644FM.DSPF | DDS display file | Selection screen (single record SCRN1) |
| SST642JQ.CLP | CL | Batch job controller (query setup, calls SST642) |
| SST642.RPG | OPM RPG | Batch report program (2 reports; staged file truncated at the O-spec banner) |
| SST642RP.PRTF | DDS printer file | Age Group Distribution & Dropout by Course/Level (by school), 132 columns |
| SST642R2.PRTF | DDS printer file | Age Group Distribution & Dropout by Course Base (by school), 132 columns |

All files staged in `01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\`.

### 1.2 Scope

This document covers the **Age Group Distribution & Dropout** menu entry (S539):
the selection screen (SST644/SST644CL) and the batch report job it submits
(SST642JQ/SST642). Out of scope: the enrolment count refresh (SEN505), which is
not called by this job; the sibling module S538 whose screen/controller pair
(SST643/SST643CL) is the copy this module's pair was made from (documented in
its own package).

## 2. Program Overview

### 2.1 SST644CL.CLP (menu entry controller, 64 lines)
No creation header. Calls SST644 with (&KEY1, &YYMM, &XRUNDT, &XRUNTM); if the
returned key is 'KA' it ends without submitting anything. Otherwise it resolves
the job queue via MENU16 (option value 8228), converts the month and date/time
to character, and submits the batch job: SBMJOB CALL PGM(SST642JQ) PARM(&YYMMC),
JOB(SST642JQ), JOBQ(&JOBQ), with SCDDATE/SCDTIME only when both the run date and
run time are non-zero. Ends with MSGJOBQ('SST642JQ'). No authority call (no
SGM580, no GETUSR). A file comparison against SST643CL confirms the only
differences are the program names (SST644, SST642JQ) and the MSGJOBQ job name.

### 2.2 SST644.RPG (selection screen, 266 lines)
"Print Age Group Distribution & Dropout" (H-spec header). Opens the display file
(SST644FM) and the system control table (MENUCTL, key 1 chained once for the
header). Entry parameters: command key (2), month (6 numeric), run date (8
numeric), run time (6 numeric). Fetches the system date (DATGET/DATCHG/
DATE10/DAT507), defaults the month to the system year-month and zeroes the run
date/time, then loops on EXFMT: Cmd 01 returns 'KA'; Cmd 07 validates (see
section 3.2) and returns 'KG'. A 7-message error table is embedded at the end of
the source (section 17). A file comparison against SST643.RPG confirms the only
differences are the program name/description header lines and the work-station
file name in the F-spec.

### 2.3 SST644FM.DSPF (display file, 64 lines)
24x80 screen, PRINT, CF01/CF07/CF02, single record SCRN1. Header: "SST644"
(line 1), system name (CTLCTR), "Date.:", "Time.:"; title "Age Group
Distribution & Dropo-ut" (lines 18-19, split across two display lines, reverse
video). Body: "Year / Month" (YYMM, 6 numeric), "Run at Date (DD/MM/YYYY)"
(XXRUND, 8 numeric date), "Run at Time (HH:MM:SS)" (XRUNTM, 6 numeric). Command
line: "Cmd 01 = Return", "Cmd 07 = Accept Print". Error line (ERROR) on the
error display line. A file comparison against SST643FM.DSPF confirms the only
differences are the program ID text, the two title lines and the %%TS stamps.

### 2.4 SST642JQ.CLP (batch job controller, 53 lines)
Parameter: &YYMMC, 6-character month. Steps (line references): if the month
parameter is blank or spaces, derive the current system year-month from DAT508
and DAT507 and use it (lines 15-23); OVRDBF SENENR SHARE(*YES) (line 29); build
the selection string: (SFEYMN *EQ month) AND (SFESTS *EQ "TRM" OR "TFS" OR
"CMP" OR "GRD" OR "COV" OR "TFT" OR "ACT") AND (SFEAGC *NE " ") (lines 34-39);
OPNQRYF FILE(SENENR) QRYSLT(&INFO) KEYFLD((SFELID) (SFEBSE) (SFECSN) (SFELVL)
(SFETYP) (SFESTS)) -- NO OPNID, so the result is a temporary file (lines 41-42);
NO OVRPRTF (the report files keep their own 132-column PRTF setting); CALL
PGM(SST642) PARM(&YYMM) (lines 47-48); CLOF OPNID(SENENR) (line 50). No call to
SEN505CL (unlike the S538 job) and no second query.

### 2.5 SST642.RPG (batch report program, 633 lines staged)
"Print Age Group Distribution & Dropout", created 14/03/2003 by TAYLH. Change
log in source: 220212 (22/02/2012) include check for sales team/staff file for
user access stores; 290506 (29/05/2006) lookup base access level before
printing.
F-specs: MENUCTL, SENENR (input), TBLSTR (K), MENUPRF (line 13 -- masked in the
staged capture), SCHUAL (line 14 -- COMMENTED OUT, 22022 stamp), SCHUCT (K),
SCHCPD (line 16 -- masked in the staged capture), SGMBSE (K), SENENRL1
KRENAME XENENRL1 (the query result, input K), plus two printer files SST642RP
(01) and SST642R2 (02). Entry parameter: PYYMM (report month, 6 numeric).
Key lists: KEYS1 = (WFEYMN, WFESTS, XFELID, WFEAGC, XFECSN) with WFEAGC blanked
at entry (used for the previous-month re-searches); KEYS2 = (INUSR#, SFEBSE)
(SCHCPD); KEYS3 = (INUSR#, SFELID) (SCHUAL -- now dead because the file is
commented out).
Main routine: previous-month computation and DAT509 month name (lines 75-90),
INIT (lines 121-159), OVRFLW (161-172), PRTDTA (174-307), GETSTR (311-319),
STRSUM (321-338), GETBSE (340-346), BSESUM (348-356), WRTD01 (358-439), WRTB21
(443-494), WRSSTT (496-528), OVRFL2 (530-540), INDTL (542-571), INBSE
(573-600), INSCH (604-631).
NOTE: the staged file ends at line 633 on the O-spec banner; the O-spec WRITE
statements are not part of the staging capture (section 23.3).

### 2.6 Printer file definitions (staged)
SST642RP: title "Age Group Distribution & Dropout", "For <month name> <year>"
header from the previous month, school header; column heading row (record
HDR3): "COURSE CODE", then per age group CHILDREN / TEENAGER / ADULT each with
PREV / CURR / NO / % columns, then "TOTAL DROP NO %", then the status columns
labelled TRM, CMP, SCH, GRD, COV, TCHR (the PRTF labels for the TFS and TFT
status counts) with an "( A + B )" legend above them. Records: HDR, HDR2, HDR3,
DET01, SCHTOT, FOOTER. CRTPRTF text "Dropout Student Count By Age Group",
PAGESIZE(*N 132). SST642R2: the by-course-base twin (same 289-line structure).

## 3. Functional Specification

### 3.1 Selection screen (SST644)
The menu runs SST644CL, which calls SST644. The screen defaults the month to the
current system year-month and the run date/time to blank. Cmd 01 returns without
action. Cmd 07 validates (3.2), then returns control to SST644CL.

### 3.2 Validation (SST644, on Cmd 07)
1. Month = 0 -> error 01.
2. Build a day-01 date from the month (DDMMYYYY via DAT507 YMD to DMY); SGM525
   format check fails -> error 06.
3. DAT506 year-range check fails -> error text from DAT506.
4. Month > system year-month -> error 07.
5. Run date and time both zero -> skip to accept.
6. Run date = 0 -> error 02. Else century-pad (DAT505), IDATE invalid ->
   error 02; DAT506 year range fails -> its error text.
7. Run date < current date (century/date compare) -> error 03.
8. Run time = 0 -> error 04; run time < 0 or > 235959 -> error 05; minutes or
   seconds > 59 -> error 05; if run date = today and run time < current time
   -> error 05.
9. Accept: return 'KG' and end.

### 3.3 Job submission (SST644CL)
MENU16 resolves the job queue for option 8228 (name returned in &CTLQAL).
SBMJOB submits CALL PGM(SST642JQ) with the month, job name SST642JQ, on the
resolved job queue; SCDDATE/SCDTIME are added only when both run date and run
time are non-zero (otherwise the job runs as soon as the queue processes it).
MSGJOBQ('SST642JQ') displays the job status.

### 3.4 Batch processing (SST642JQ + SST642)
- Month defaulting (blank -> system month); no count refresh.
- OPNQRYF query as in section 2.4; no report file overrides.
- SST642 INIT (lines 121-159): chain MENUCTL (key 1) for the header; chain
  MENUPRF by the running user ID (miss -> user number 0); chain SCHUCT by the
  user number -- if the user has NO store-access record, write the two report
  footers and end (no data). If the user's sub-base-limit marker is 'A' set the
  base-limit indicator (line 149-152).
- SST642 PRTDTA (lines 174-307): sequential READ of the query; per record:
  the school-authority check -- the SCHUAL chain (lines 184-185) is commented
  out (22/02/2012) while the SGM527 call block (lines 186-192) is active and
  runs for every record; skip the record if the result is not 'Y'. If base-
  limited, chain SCHCPD by (user, base) and skip on miss (lines 196-199).
  Group by school (STRSUM, school total on change) -> base (BSESUM) -> course
  (WRTD01 + INDTL). Accumulation per record: dropout per age group C/T/A where
  in/out = 'O' AND status TRM or TFS (lines 230-258, stamps 06058); current per
  age group where status = ACT (lines 260-273); status-mix counts TRM, CMP,
  TFS, GRD, COV, TFT each where in/out = 'O' (lines 275-303).
- WRTD01 (lines 358-439): on course change, re-search the query data by
  (previous month, ACT, school, age C/T/A, course) to obtain CPREV/TPREV/
  APREV and the combined TTPRE; compute dropout percentages (per age group and
  overall, section 15.2); accumulate into the base totals (Bxx fields); check
  page overflow (OVRFLW) and write the DET01 line.
- After the pass: grand totals, footers; the job closes the query file.

## 4. Logical Application Structure

- Menu (S539) -> SST644CL -> SST644 (screen) -> on accept -> SBMJOB SST642JQ.
- SST642JQ -> OPNQRYF (SENENR to a temporary file) -> SST642 (2 reports) ->
  CLOF.
- SST642 reads: MENUCTL, MENUPRF, SCHUCT, SCHCPD, TBLSTR, SGMBSE; calls SGM527
  per record, DAT509 for the month name.
- SST643/SST643CL (S538) is the original of this module's controller/screen
  pair; the batch sides differ (SST641JQ/SST641 vs SST642JQ/SST642).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
1. The user selects Age Group Distribution & Dropout from the menu.
2. SST644CL calls SST644; the screen shows the current month and blank run
   date/time.
3. The user enters month and (optionally) run date/time and presses Cmd 07.
4. SST644 validates (section 3.2); on error it re-displays the message; on
   success it returns to SST644CL.
5. SST644CL resolves the job queue (MENU16, option 8228) and submits SST642JQ
   (scheduled or immediate); the job-status message is shown and the screen
   ends.
6. SST642JQ defaults a blank month, opens the age-group/7-status query on
   SENENR into a temporary file (no refresh, no report overrides).
7. SST642 resolves the running user's access (MENUPRF -> SCHUCT -> optional
   SCHCPD base list); with no store record it prints footers only and ends.
8. SST642 reads the query sequentially, skips records failing the SGM527 school
   check (and the base check when applicable), accumulates per age group and
   per status, and prints course lines, base subtotals, school totals and grand
   totals on the two reports.
9. The job closes the query file and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Age Group Distribution and Dropout S539] --> B[SST644CL controller]
    B --> C[SST644 selection screen: month defaults to system YM, run date/time blank]
    C --> D{User action}
    D -- Cmd 01 Return --> E[End, no job submitted]
    D -- Cmd 07 Accept Print --> F{Validate month and run date/time}
    F -- error message --> C
    F -- valid --> G[Resolve job queue via MENU16 option 8228]
    G --> H[SBMJOB SST642JQ on job queue, with schedule date/time if entered]
    H --> I[Show job status message, screen ends]
    H --> J[Batch SST642JQ: default blank month to system YM, no count refresh]
    J --> K[OPNQRYF on SENENR to a temporary file: month, status TRM/TFS/CMP/GRD/COV/TFT/ACT, age group not blank, ordered by school/base/course/level/type/status]
    K --> L[CALL SST642]
    L --> M[SST642: resolve user store/base access, sequential pass with per-record SGM527 school check]
    M --> N[Per record: accumulate per-age C/T/A prev/curr/dropout, dropout and status mix]
    N --> O[Print 2 reports: per-course detail, base subtotals, school totals, grand totals, footers]
    O --> P[Close query file, job ends]
```

## 6. Decision Logic

| Decision | Where | Outcomes |
|---|---|---|
| Cmd 01 vs Cmd 07 | SST644 main loop | return 'KA' (no job) / validate and return 'KG' |
| Month = 0 | SST644 validation | error 01 |
| Month day-01 date invalid (SGM525) | SST644 validation | error 06 |
| Month year range (DAT506) | SST644 validation | DAT506 error text |
| Month > system year-month | SST644 validation | error 07 |
| Run date/time both zero | SST644 validation | skip schedule validation (immediate run) |
| Run date blank / invalid / past | SST644 validation | errors 02 / 03 |
| Run time zero / out of range / past-today | SST644 validation | errors 04 / 05 |
| Run date and time both non-zero | SST644CL | SBMJOB with SCDDATE/SCDTIME, else without |
| Month parameter blank or spaces | SST642JQ | replace with system year-month |
| User has no SCHUCT record | SST642 INIT | write 2 footers, end (no data) |
| User sub-base limit = 'A' | SST642 INIT | base-limit indicator on (per-record SCHCPD chain) |
| SGM527 returns not 'Y' for a record | SST642 PRTDTA | skip record |
| SCHCPD chain miss (base-limited user) | SST642 PRTDTA | skip record |
| Age group C/T/A and in/out 'O' and status TRM or TFS | SST642 PRTDTA | add to per-age dropout and course dropout count |
| Age group C/T/A and status ACT | SST642 PRTDTA | add to per-age current count |
| Status TRM/CMP/TFS/GRD/COV/TFT and in/out 'O' | SST642 PRTDTA | add to status-mix count |
| School / base / course change | SST642 PRTDTA | write school total / base subtotal / course detail lines |
| Previous-month count not zero | SST642 WRTD01 | compute dropout percentage, else leave zero |
| Page overflow indicator | SST642 OVRFLW/OVRFL2 | re-write header block |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Initialising (system date, defaults) | first EXFMT | Displaying selection |
| Displaying selection | Cmd 01 | Returning cancel |
| Displaying selection | Cmd 07 with validation error | Displaying selection (error shown) |
| Displaying selection | Cmd 07 valid | Submitting job |
| Submitting job | SBMJOB done | Returning accept |
| Batch initialising | month defaulted | Querying data |
| Querying data | query open, user access resolved | Reading records |
| Reading records | access miss in INIT | Printing footers only |
| Reading records | record fails school/base check | Reading records (record skipped) |
| Reading records | course/base/school change | Printing group line |
| Reading records | EOF | Printing totals and footers |
| Printing totals and footers | 2 reports done | Closing query, job ends |

## 8. Business Rules

Full rule text from the Business Rules Wiki (`SST644-Business-Rules-Wiki.md`, section 4):

### BR-001: No program-level authority check in the entry path
The controller (SST644CL), the screen program (SST644) and the batch controller
(SST642JQ) contain no call to an authority program (no SGM580, no GETUSR). Access
to the menu entry is enforced by the calling menu and by IBM i object authority.
Restriction of the printed data is done separately, per record, inside the batch
report program (BR-010, BR-011).
Source: SST644CL.CLP (no CALL to SGM580/GETUSR); SST644.RPG and SST642JQ.CLP likewise.

### BR-002: The selection screen defaults to the current month and immediate run
Before the screen is first displayed, the report month field is defaulted to the
current system year-month and the run-at date and run-at time fields are zeroed
(blank). A blank run date/time means "run now" (the job is submitted immediately,
unscheduled). The screen program is an exact copy of the S538 screen program with
only the title and program name changed.
Source: SST644.RPG lines 58-74 (zeroing of run fields; YYMM = system date / 100 before the EXFMT loop).

### BR-003: "Return" (Cmd 01) submits nothing
Pressing Cmd 01 ends the program with the cancel code set, and the controller ends
without submitting any job. Only Cmd 07 (Accept Print) can start the report.
Source: SST644.RPG lines 84-87; SST644CL.CLP lines 30, 64.

### BR-004: The report month must be a valid, not-future month
The report month is validated as: not blank (message 01); a real calendar month,
checked by building a day-01 date from it and testing the format (message 06);
within the allowed year range (DAT506, error text returned by that utility); and
not greater than the current system year-month (message 07).
Source: SST644.RPG lines 90-133; error table lines 259-265.

### BR-005: Run date and run time are validated as a pair
Both run date and run time blank: the job runs immediately (validation skipped).
If either is entered: the run date must not be blank (02), must be a real calendar
date (02), within the allowed year range (DAT506), and not before the current date
(03); the run time must not be zero (04) -- "Run at Time can only be 0 if the Run
at Date is blank" -- must be within 000000-235959 with minutes and seconds no
greater than 59 (05), and if the run date is today the time must not be in the past
(05).
Source: SST644.RPG lines 140-244; error table lines 259-265.

### BR-006: The job queue is resolved from the menu option, not hard-coded
After a valid Accept, the controller asks the menu-option utility (MENU16) for the
job queue associated with option value 8228 and submits the batch job on that
queue (SBMJOB, job name SST642JQ), adding SCDDATE/SCDTIME only when a run
date/time was entered. A job-status message for the job is then displayed
(MSGJOBQ 'SST642JQ').
Source: SST644CL.CLP lines 34-60.

### BR-007: The batch job defaults a blank month to the current system month
Defensively, if the batch job receives a blank or spaces month parameter it replaces
it with the current system year-month (derived from the system date). In normal
operation the screen already defaults and validates the month, so this is a safety
net.
Source: SST642JQ.CLP lines 15-23.

### BR-008: No enrolment count refresh is run by this job
Unlike the S538 batch job, this job does NOT call the enrolment count refresh
(SEN505CL) for any month; it reports on the summary data as it stands. For the
current month the data therefore reflects the last refresh that ran through another
process.
Source: SST642JQ.CLP (no CALL to SEN505CL anywhere; only SST642 is called, line 48).

### BR-009: The report data scope is age-group enrolments in the seven end-states for the month
The batch job opens its query on the enrolment summary with the selection:
enrolment month equals the report month, AND enrolment status is one of TRM, TFS,
CMP, GRD, COV, TFT or ACT, AND age group is NOT blank; records are ordered by
school, course base, course, level, type and status. The query result is an unnamed
temporary file (no OPNID), so it disappears when the job closes it. Standard
(non age-group) enrolment records are deliberately excluded (the S538 module covers
them).
Source: SST642JQ.CLP lines 29-42; the job's CLOF OPNID(SENENR) (line 50).

### BR-010: The running user's store and base access limits restrict the report
At start the batch report program resolves the running user's user number from the
menu-user preference table; if the user has no store-access record in the
user-store (sales team/staff) file, the job prints only the two report footers
(no data) and ends. If the user's access level is base-level, every record is
additionally tested against the user's list of authorised bases and records for
other bases are skipped.
Source: SST642.RPG INIT subroutine (lines 121-159); PRTDTA base check (lines 196-199).

### BR-011: Every record is tested against the running user's school authorisation
For every data record the batch report program calls the school-authority utility
(SGM527) with the running user and the record's school; records the user is not
authorised for are skipped. The earlier lookup of the user's personal school-access
list (SCHUAL) that gated this check is commented out (change 22/02/2012), so the
utility check now applies to every record for every user; the section comment
"if user has sch access limit" still present in the source is stale.
Source: SST642.RPG lines 183-193 (commented CHAIN on 184-185; live SGM527 block 186-193).

### BR-012: The two reports are built by grouping school, then base, then course
The report program reads the queried data in school/base/course/level/type/status
order and accumulates per course. When the course changes it writes the per-course
detail line; when the base changes it writes the base subtotal line; when the school
changes it writes the school total line (and resets the accumulators). After the
last record the grand-total line and each report's footer are written. Report 1 is
organised by course and level; report 2 is the "by course base" variant. Both
reports share the same accumulation, the difference being the detail-line layout.
Source: SST642.RPG PRTDTA (lines 174-307); STRSUM (321-338), BSESUM (348-356), WRTD01 (358-439), WRTB21 (443-494), WRSSTT (496-528); PRTF record names DET01/SCHTOT and FOOTER.

### BR-013: Dropout is an out-going enrolment in status TRM or TFS, counted per age group
A student count is added to the course's dropout total when the record's in/out
marker is 'O' (out) AND the enrolment status is TRM (terminated) or TFS. The count
is accumulated separately per age group (C, T, A) into the per-age dropout columns
and into the overall course dropout count. The in/out condition was added by the
change stamped 06/05/08 (before that change the status alone drove the count).
Source: SST642.RPG lines 230-258 (per-age blocks, stamps 06058).

### BR-014: Current count and status mix are age-group aware
The current count for each age group is the student count where the age group
matches AND the enrolment status is ACT. In addition, six status-mix counts are
kept per course: TRM, CMP, TFS, GRD, COV and TFT; each of these counts only
records whose in/out marker is 'O' (change stamped 06/05/08). The status mix
columns are the same for all age groups (they are not split per age group).
Source: SST642.RPG lines 260-303.

### BR-015: Previous-month figures and dropout percentages come from re-searches of the query data
When a course line is written the report program re-positions the same queried data
by (previous month, status ACT, school, age group, course) to obtain the
previous-month active count per age group (CPREV, TPREV, APREV) and the combined
previous-month total (TTPRE). The previous month is derived from the report month
(minus one, with year rollover when the month is January). The dropout percentage
per age group is (dropout count / previous-month count) x 100, computed with
integer division then multiplication and truncated; the overall dropout percentage
is (course dropout count / previous-month total) x 100. Note: the query itself is
fixed to the single report month, so the data actually returned by these
previous-month re-searches cannot be confirmed from the staged source -- see Known
Gaps.
Source: SST642.RPG previous-month computation (lines 75-90, DAT509 month name); WRTD01 re-search blocks (lines 358-415); percentage arithmetic (lines 393-415).

### BR-016: Reports keep the 132-column PRTF default width
The batch job does NOT override the report files (no OVRPRTF); each report file
carries its own 132-column, unlimited-page setting in the PRTF definition. The
report program re-writes the report header block whenever a page overflows.
Source: SST642JQ.CLP (no OVRPRTF statements); SST642RP.PRTF and SST642R2.PRTF %%CP text 'Dropout Student Count By Age Group' PAGESIZE(*N 132); SST642.RPG OVRFLW/OVRFL2 subroutines (lines 161-172, 530-540).

## 9. User Stories

Full stories from `SST644-User-Stories.md`:

### US-001 | Run the age group distribution & dropout report for the current month
As a school administration user, I want to accept the defaulted selection screen
(current month, immediate run) so that I can get this month's age-group distribution
and dropout report printed without entering anything.
Acceptance Criteria:
- The screen shows the title "Age Group Distribution & Dropout" with the system
  name, date and time in the header.
- The Year/Month field defaults to the current system month; Run at Date and
  Run at Time default to blank.
- Pressing Cmd 07 with the defaults submits the batch job immediately (no
  schedule) to the job queue assigned to the menu option, and a job-status
  message is displayed.
- The job reports on the summary data as it stands (no count refresh is run by
  this job, unlike the S538 job).

### US-002 | Choose a specific report month
As a school administration user, I want to enter a different report Year/Month
(YYYYMM) so that I can report on a specific historical month.
Acceptance Criteria:
- A blank month is rejected with "Printing Year / Month must not be blank !".
- An impossible month (e.g. month 13) is rejected with "Report Year/Month must
  be in YYYYMM format." or the year-range message.
- A month after the current system month is rejected with "Report Year/Month
  must not greater than system YM.".
- A valid past month is accepted and reported on the existing summary data.

### US-003 | Schedule the report for a later date and time
As a school administration user, I want to enter a Run at Date and Run at Time so
that the report prints at a planned time instead of immediately.
Acceptance Criteria:
- With both fields blank the job runs immediately.
- A date without a time is rejected with "Run at Time can only be 0 if the Run
  at Date is blank." (and a time without a date with "Invalid Run at Date
  entered.").
- An invalid calendar date, a date before today, a time outside 00:00:00-
  23:59:59, or a past time on today's date is rejected with the corresponding
  message (02/03/05).
- A valid future date/time submits the job to the job queue with the schedule
  date/time attached.

### US-004 | See the per-school, per-course age group distribution
As a school administration user or manager, I want to receive two reports (by
course/level and by course base), each organised by school then base then course,
with the previous-month, current-month and dropout figures for each age group
(children, teenager, adult) so that I can compare the age-group mix of my courses
across schools and bases.
Acceptance Criteria:
- Each course line shows, per age group C/T/A: the previous-month active count,
  the current-month active count, the dropout count and the dropout percentage.
- The line then shows the overall course dropout count and percentage, and the
  six status counts TRM, CMP, TFS, GRD, COV, TFT.
- Base subtotal lines, school total lines and a grand total line are printed.
- The report header shows the "For <month name> <year>" label derived from the
  previous month of the report month, the system date/time and the school name
  for each school section.
- Reports are 132 columns wide with repeating headers across pages.

### US-005 | See only the schools, bases and courses I am authorised for
As a user with limited store or base access, I want the batch job to apply my
access limits so that I only receive distribution and dropout figures for the
schools, bases and courses I am authorised for.
Acceptance Criteria:
- If the running user has no store-access record, the job prints only the report
  footers (no data) and ends.
- If the user is base-level, records outside the user's authorised base list are
  skipped.
- Every record is tested against the user's school authorisation; records the
  user is not authorised for are skipped.

### US-006 | See the dropout rate per age group and the status mix
As a course planner, I want each course line to carry the dropout count and
percentage per age group plus the termination/completion status mix so that I can
see which age groups are losing students and how those students left (terminated,
completed, graduated, cover, or other) at a glance.
Acceptance Criteria:
- Dropout counts enrolments marked "out" in status TRM (terminated) or TFS only.
- The dropout percentage per age group is (dropouts / previous-month count) x 100;
  the overall percentage uses the combined previous-month total.
- The status mix counts TRM, CMP, TFS, GRD, COV, TFT for "out" enrolments only.
- Note: the previous-month figures come from re-searches of a query fixed to the
  single report month; their effective population in production is "Unable to
  determine from source code" (see Known Gaps).

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| Enrolment Summary | SENENR | (via query) School, Base, Course, Level, Type, Status | Read-only; monthly counts per combination, filtered to the report month, the seven end-state/active statuses, age group not blank |
| Menu User Preference | MENUPRF | User ID | Read-only; maps running user ID to numeric user number |
| User Store Access | SCHUCT | User number | Read-only; user must exist, otherwise no data is printed; carries the access-level marker |
| User Base Access | SCHCPD | User number + Base | Read-only; per-user authorised base list (applies when base-level) |
| User School Access | SCHUAL | User number + School | NOT consulted in current code (lookup commented out 22/02/2012) |
| School | TBLSTR | School number | Read-only; school names for report headers |
| Course Base | SGMBSE | Base number | Read-only; base descriptions for the base report |
| System Control | MENUCTL | Control Code (key 1) | Read-only; system name for screen/report headers |

### 9A.2 ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ENROLMENT_SUMMARY {
        numeric EnrolmentMonth "YYYYMM, the month the counts apply to"
        string Status "TRM, TFS, CMP, GRD, COV, TFT or ACT for this module"
        string AgeGroup "C children, T teenager, A adult; must not be blank"
        string School "School code, part of the report grouping"
        string Base "Course base code, part of the report grouping"
        string Course "Course number, part of the report grouping"
        numeric Level "Course level"
        string Type "Enrolment type"
        numeric StudentCount "Students for the combination, drives all report figures"
        string InOut "In/out marker, I or O; O drives dropout and status mix"
    }
    SCHOOL {
        string SchoolNumber "Key"
        string SchoolName "Shown in the report school header"
    }
    COURSE_BASE {
        string BaseNumber "Key"
        string BaseDescription "Shown in the by-course-base report"
    }
    MENU_USER_PREFERENCE {
        string UserID "Key, the running user ID"
        numeric UserNumber "Numeric user number used by the access files"
    }
    USER_STORE_ACCESS {
        numeric UserNumber "Key part 1"
        string SubBaseLimit "Access level marker, A means base-level"
    }
    USER_BASE_ACCESS {
        numeric UserNumber "Key part 1"
        string Base "Key part 2, an authorised base"
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber "Key part 1, not consulted in current code"
        string School "Key part 2, not consulted in current code"
    }
    SYSTEM_CONTROL {
        string ControlCode "Key of the control record"
        string ControlText "System name shown in headers"
    }
    ENROLMENT_SUMMARY }o--|| SCHOOL : "school of"
    ENROLMENT_SUMMARY }o--|| COURSE_BASE : "base of"
    MENU_USER_PREFERENCE ||--o| USER_STORE_ACCESS : "user number"
    USER_STORE_ACCESS ||--o{ USER_BASE_ACCESS : "authorised bases"
    USER_SCHOOL_ACCESS }o..|| USER_STORE_ACCESS : "obsolete school list, unused"
```

Note: the access entities are independent of the enrolment data; they restrict
which ENROLMENT_SUMMARY records the report program prints for the running user.
USER_SCHOOL_ACCESS is shown dotted because the lookup that would use it is
commented out in the current source.

### 9A.3 Entity Definitions

#### 9A.3.1 Enrolment Summary (SENENR)

The monthly enrolment summary maintained by the enrolment count refresh
(SEN505, outside this module). One record per (month, status, school, base,
course, level, type, age group) combination with a student count (and a class
count). The physical file definition is NOT staged; the field list below is
derived from the OPNQRYF selection string, the RPG I-spec mapping and the report
fields. This module uses only the student count; the class count is not read.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Enrolment Month (SFEYMN) | 6-numeric YYYYMM | The month the counts apply to |
| Enrolment Status (SFESTS) | 3-char | ACT active, TRM terminated, TFS, CMP completed, GRD graduated, COV cover, TFT; the module selects all seven |
| Age Group (SFEAGC) | 8-char | C children, T teenager, A adult; blank records are excluded by this module |
| School (SFELID) | 3-numeric | School code |
| Base (SFEBSE) | 3-numeric | Course base code |
| Sub-base (SFESBS) | numeric | Sub-base within the base |
| Category (SFECAT) | char | Enrolment category |
| School Category (SFESCT) | char | School category marker |
| Course (SFECSN) | 8-char | Course number |
| Level (SFELVL) | numeric | Course level |
| Type (SFETYP) | char | Enrolment type |
| In/Out (SFESIO) | 1-char | I in, O out; only 'O' records drive dropout and status-mix counts |
| Student Count (SFESCN) | numeric | Students for the combination; the only count used by this module |
| Class Count (SFECCN) | numeric | Classes for the combination; mapped but not used here |
| Registration (SFEREG) | char | Registration marker (mapped, not used) |
| Destination (SFEDST) | char | Destination marker (mapped, not used) |

#### 9A.3.2 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School Number (STRNUM) | 3-numeric | Key; the school code used on enrolment records |
| School Name (STRNAM) | char | Name printed in the school header of each report section |

#### 9A.3.3 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| Base Number (SGBSE) | 3-numeric | Key; the base code used on enrolment records |
| Base Description (SGBBSD) | char | Description printed in the by-course-base report |

#### 9A.3.4 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | 5-numeric (user ID from the job) | Key; identifies the user |
| User Number (MENUSR) | 5-numeric | Numeric user number carried into the store/base access files |

#### 9A.3.5 User Store Access (SCHUCT)

Definition not staged; fields inferred from usage.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| User Number | 5-numeric | Key; the numeric user number |
| Sub-Base Limit (SUSBSL) | 1-char | Access level marker; 'A' means the user is limited to an authorised base list |

#### 9A.3.6 User Base Access (SCHCPD)

Definition not staged; fields inferred from usage.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| User Number | 5-numeric | Key part 1 |
| Base | 3-numeric | Key part 2; one record per authorised base |

#### 9A.3.7 User School Access (SCHUAL) -- unused

Definition staged in another module folder (SST930); in this module the file
spec and the chain that would use it are commented out (22/02/2012). No fields
are read from it by the current code.

#### 9A.3.8 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Code | key (record 1 chained) | Identifies the system control record |
| Control Text (CTLCTR) | character | System name shown in the screen/report header |

### 9A.4 Relationship Descriptions

- ENROLMENT_SUMMARY references SCHOOL by the school code and COURSE_BASE by the
  base code (report header lookups; no physical key relationship is visible in
  the staged source).
- MENU_USER_PREFERENCE is chained once by the running user ID to obtain the
  numeric user number; that number keys USER_STORE_ACCESS and USER_BASE_ACCESS.
- USER_BASE_ACCESS holds one row per authorised base for a base-level user; the
  report program chains it per record (user + record base) when the user is
  base-level.
- USER_SCHOOL_ACCESS was historically the per-user school list; the lookup is
  commented out, so it has no runtime relationship in the current code. School
  authorisation comes from the SGM527 utility instead.
- All relationships are read-only for this module.

### 9A.5 Key Design Notes

- The report data (ENROLMENT_SUMMARY) is fully separated from the access data:
  the job query defines WHAT months/statuses/age groups to report, and the
  access files define WHO may see WHICH records.
- The access chain is user ID -> user number -> store record -> (base list):
  a user without a store record gets a footers-only report rather than an error.
- Because the school check is a per-record utility call (SGM527) rather than a
  data lookup, the effective "authorised schools" of a user is not stored in any
  file this module can show.
- The query result is a temporary file (no OPNID in the CL job); no persistent
  object is created by this module.

## 10. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Report year/month must not be blank | 01 Printing Year / Month must not be blank ! | SST644.RPG lines 90-94 |
| V-2 | Report year/month must be a valid calendar month (day-01 date format check) | 06 Report Year/Month must be in YYYYMM format. | SST644.RPG lines 95-117 (SGM525) |
| V-3 | Report year/month must be within the allowed year range | text returned by DAT506 | SST644.RPG lines 118-127 (DAT506) |
| V-4 | Report year/month must not be greater than the system year/month | 07 Report Year/Month must not greater than system YM. | SST644.RPG lines 128-133 |
| V-5 | Run at Date required when a run date/time pair is started | 02 Invalid Run at Date entered. | SST644.RPG lines 147-150 |
| V-6 | Run at Date must be a real calendar date, within the allowed year range | 02 / DAT506 text | SST644.RPG lines 151-181 (DAT505, IDATE, DAT506) |
| V-7 | Run at Date cannot be before the current date | 03 Run at Date cannot be before Current Date. | SST644.RPG lines 192-205 |
| V-8 | Run at Time required when the run date is entered | 04 Run at Time can only be 0 if the Run at Date is blank. | SST644.RPG lines 209-213 |
| V-9 | Run at Time must be within 000000-235959 with minutes and seconds no greater than 59 | 05 Invalid Run at Time entered. | SST644.RPG lines 215-235 |
| V-10 | If the run date is today, the run time must not be in the past | 05 Invalid Run at Time entered. | SST644.RPG lines 237-244 |

## 11. Business Objects

| Business object | Representation |
|---|---|
| Report request | Report month (YYYYMM) + optional run date (YYYYMMDD) + run time (HHMMSS) |
| Submitted batch job | Job SST642JQ on the option-8228 job queue, optional schedule |
| Queried data set | OPNQRYF temporary result on SENENR (month, 7 statuses, age group not blank) |
| Access profile of the running user | User number (MENUPRF), store record (SCHUCT), base list (SCHCPD when base-level), school authorisation (SGM527) |
| Report group line | Per-course detail (per age group C/T/A: prev/curr/dropout/%; total dropout count/%; status mix TRM/CMP/TFS/GRD/COV/TFT), base subtotal, school total, grand total |

## 12. Database Analysis

### 12.1 SENENR (enrolment summary)
Read-only, always through an OPNQRYF temporary query result (one query per job,
no persistent query name). The physical file definition is Not found in
staging; fields inferred from usage (see 9A.3.1). The module never writes to
SENENR; the refresh (SEN505) does, outside this module.

### 12.2 MENUCTL (system control)
Chained on key 1 once (screen and batch), then closed. Read-only.

### 12.3 MENUPRF (menu user preference)
Chained by the running user ID in the batch program; miss yields user number 0
(which then fails the SCHUCT chain and produces a footers-only report). NOTE:
the F-spec for this file is masked in the staged capture (section 23.4).

### 12.4 SCHUCT (user store access)
Chained by user number in the batch program; determines data eligibility and
the base-limit mode (SUSBSL 'A').

### 12.5 SCHCPD (user base access)
Chained per record by (user number, base) only for base-limited users. NOTE:
the F-spec for this file is masked in the staged capture (section 23.4).

### 12.6 SCHUAL (user school access)
NOT opened in the current code (F-spec commented out 22/02/2012).

### 12.7 TBLSTR (school) / SGMBSE (course base)
Chained by school number / base number for report header names; read-only.

### 12.x ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ENROLMENT_SUMMARY {
        numeric EnrolmentMonth "YYYYMM, the month the counts apply to"
        string Status "TRM, TFS, CMP, GRD, COV, TFT or ACT for this module"
        string AgeGroup "C children, T teenager, A adult; must not be blank"
        string School "School code, part of the report grouping"
        string Base "Course base code, part of the report grouping"
        string Course "Course number, part of the report grouping"
        numeric Level "Course level"
        string Type "Enrolment type"
        numeric StudentCount "Students for the combination, drives all report figures"
        string InOut "In/out marker, I or O; O drives dropout and status mix"
    }
    SCHOOL {
        string SchoolNumber "Key"
        string SchoolName "Shown in the report school header"
    }
    COURSE_BASE {
        string BaseNumber "Key"
        string BaseDescription "Shown in the by-course-base report"
    }
    MENU_USER_PREFERENCE {
        string UserID "Key, the running user ID"
        numeric UserNumber "Numeric user number used by the access files"
    }
    USER_STORE_ACCESS {
        numeric UserNumber "Key part 1"
        string SubBaseLimit "Access level marker, A means base-level"
    }
    USER_BASE_ACCESS {
        numeric UserNumber "Key part 1"
        string Base "Key part 2, an authorised base"
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber "Key part 1, not consulted in current code"
        string School "Key part 2, not consulted in current code"
    }
    SYSTEM_CONTROL {
        string ControlCode "Key of the control record"
        string ControlText "System name shown in headers"
    }
    ENROLMENT_SUMMARY }o--|| SCHOOL : "school of"
    ENROLMENT_SUMMARY }o--|| COURSE_BASE : "base of"
    MENU_USER_PREFERENCE ||--o| USER_STORE_ACCESS : "user number"
    USER_STORE_ACCESS ||--o{ USER_BASE_ACCESS : "authorised bases"
    USER_SCHOOL_ACCESS }o..|| USER_STORE_ACCESS : "obsolete school list, unused"
```

## 13. Data Flow

1. Menu -> SST644CL: entry.
2. SST644CL -> SST644: (key, month, run date, run time) as parameters.
3. MENUCTL -> SST644: system name (header).
4. DATGET/DATCHG/DATE10/DAT507 -> SST644: system date with century (header,
   default month).
5. SST644 -> SST644CL: 'KA' (no action) or 'KG' + validated month/run date/run
   time.
6. MENU16 -> SST644CL: job queue name for option 8228.
7. SST644CL -> job queue: SBMJOB SST642JQ (month), optional SCDDATE/SCDTIME.
8. MSGJOBQ -> user: job status message.
9. DAT508/DAT507 -> SST642JQ: system year-month (defaulting only; no refresh
   decision, no SEN505CL call).
10. SENENR -> SST642JQ: OPNQRYF temporary query (one variant); -> SST642:
    sequential data.
11. MENUPRF/SCHUCT/SCHCPD/TBLSTR/SGMBSE -> SST642: access profile and header
    lookups.
12. SGM527 -> SST642: per-record school authorisation result.
13. DAT509 -> SST642: month name for the report header.
14. SST642 -> printer files SST642RP/SST642R2.

## 14. User Interface Analysis

### SCRN1 (SST644FM, the only record)
- Line 1: "SST644" (left), system name (CTLCTR, reverse video), "Date.:" +
  system date, "Time.:" + time.
- Lines 18-19: title "Age Group Distribution & Dropo-ut" (reverse video, split
  across two display lines).
- Line 7: "Year / Month......." (YYYYMM) -- YYMM, 6 numeric.
- Line 11: "Run at Date........." (DD/MM/YYYY) -- XXRUND, 8 numeric date.
- Line 12: "Run at Time........." (HH:MM:SS) -- XRUNTM, 6 numeric.
- Error message line (ERROR, highlighted).
- Command line: "Cmd 01 = Return" (left), "Cmd 07 = Accept Print" (right).
- Command functions: CF01 (Return), CF07 (Accept Print), CF02.

## 15. Reports

### 15.1 Report inventory (per batch job)

| # | PRTF | Title (PRTF) | Records | Content |
|---|---|---|---|---|
| 1 | SST642RP | Age Group Distribution & Dropout | HDR, HDR2, HDR3, DET01, SCHTOT, FOOTER | Per age group C/T/A: prev, curr, dropout, %; total dropout; status mix; per school, with base/school/grand totals |
| 2 | SST642R2 | Age Group Distribution & Dropout (by Course Base) | twin of report 1 | Same data grouped by course base |

Both keep the PRTF-defined PAGESIZE(*N 132); no OVRPRTF at job level. The
header block (program name, system date/time, "For <month name> <year>" from
the previous month, page counter) is re-written on every page overflow.

### 15.2 Detail line composition (report 1, DET01, positions from the PRTF)
Course code (XFECSN, 8A, position 1), then per age group -- Children (C):
CPREV position 10, CCURR position 16, CDRP position 22, CPCT position 28;
Teenager (T): TPREV position 35, TCURR position 41, TDRP position 47, TPCT
position 53; Adult (A): APREV position 60, ACURR position 66, ADRP position 72,
APCT position 78; then DCNT (total dropouts) position 85, DPCT (total dropout
%) position 91, and the status mix: TRM position 98, CMP position 104, TFS
position 111, GRD position 117, COV position 123, TFT position 129. All count
and percentage fields are packed 4S 0 (percentages 3S 0) printed with
EDTCDE(3). Header labels (record HDR3): COURSE CODE; per age group PREV /
CURR / NO / %; TOTAL DROP NO %; status columns labelled TRM, CMP, SCH, GRD,
COV, TCHR (the PRTF labels for the TFS and TFT counts) with an "( A + B )"
legend. CPREV/TPREV/APREV/TTPRE and the percentages are derived by the
re-search described in BR-015; their effective population from the fixed query
selection is "Unable to determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called | Purpose | Where staged |
|---|---|---|---|
| Menu (S539) | SST644CL | Module entry | Module folder |
| SST644CL | SST644 | Selection screen | Module folder |
| SST644CL | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST644CL | SBMJOB (system) | Submit SST642JQ | -- |
| SST644CL | MSGJOBQ | Job status message | _SUBPROGRAMS |
| SST644 | DATGET / DATCHG / DATE10 / DAT507 | System date and conversions | _SUBPROGRAMS |
| SST644 | SGM525 / DAT506 / DAT505 / IDATE | Month and run date/time validation | _SUBPROGRAMS |
| SST642JQ | DAT508 / DAT507 | System year-month (defaulting) | _SUBPROGRAMS |
| SST642JQ | SST642 | 2 reports | Module folder |
| SST642 | MENUCTL / MENUPRF / SCHUCT / SCHCPD / TBLSTR / SGMBSE | Header and access lookups | MENUCTL CTLSRC; rest per Appendix A |
| SST642 | SGM527 | Per-record school authorisation | _SUBPROGRAMS |
| SST642 | DAT509 | Month name for report header | Not found |

Commented-out (never executed): the SCHUAL F-spec (line 14) and the SCHUAL
chain (lines 184-185) in SST642 (22/02/2012).

### 16.2 Display Files

| Display file | Used by | Record formats |
|---|---|---|
| SST644FM | SST644 | SCRN1 (single screen record) |

## 17. Error Handling

- Screen errors: the 7-message error table in SST644 (section 10 / wiki
  section 10, lines 259-265); the message is displayed on the screen's error
  line and the screen re-displays (GOTO START) until the entry is valid or the
  user presses Cmd 01.
- Batch errors: none defined in the staged batch source. A user without a
  store-access record is handled gracefully (footers only, no data). Record-level
  access failures skip the record silently. Job failures are visible only
  through the MSGJOBQ status message and the job log.
- No commitment control or recoverable write path: the module writes no
  database records.

## 18. Security

- No SGM580/GETUSR or other program-level authority call exists in the staged
  entry path (BR-001). Access is enforced by the calling menu and IBM i object
  authority.
- Data-level restriction in the batch job: store record required (SCHUCT),
  base list when base-level (SCHCPD), per-record school authorisation (SGM527).
- All data files are read-only for this module; the query result is a temporary
  file. No user data is written, so no audit trail is produced by this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S539 Age Group Distribution and Dropout] --> C[SST644CL controller]
    C --> P[SST644 selection screen]
    P --> D507a[DATGET, DATCHG, DATE10, DAT507 date utilities]
    P --> V[SGM525, DAT506, DAT505, IDATE validation utilities]
    C --> M16[MENU16 job queue option 8228]
    C --> MQ[Job queue, SBMJOB]
    MQ --> JQ[SST642JQ batch job]
    JQ --> Q1[OPNQRYF query: age group and 7 statuses, temporary file]
    JQ --> P1[SST642 report program, 2 reports]
    P1 --> A1[MENUCTL, MENUPRF, SCHUCT, SCHCPD, TBLSTR, SGMBSE lookups]
    P1 --> S527[SGM527 per-record school check]
    P1 --> D509[DAT509 month name]
    C3[Menu S538 Enrolment Student/Class Count] --> C2[SST643CL, original of this controller]
    C2 --> P244[SST643, original of this screen]
```

| Level | Component | Role |
|---|---|---|
| 0 | Menu | Entry point |
| 1 | SST644CL | Controller (submit job) |
| 2 | SST644 | Selection screen |
| 3 | Date/validation utilities, MENU16, MSGJOBQ | Screen support |
| 3 | SST642JQ | Batch job controller |
| 4 | SST642 | Report program |
| 5 | Data files, SGM527, DAT509 | Report data and access checks |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C[SST644CL] --> P[SST644]
    P --> DSP[SST644FM display file]
    P --> MENUCTL[(MENUCTL)]
    C --> M16[MENU16]
    C --> MQG[MSGJOBQ]
    C --> JQ[SST642JQ]
    JQ --> SENENR[(SENENR, via OPNQRYF temporary file)]
    JQ --> P1[SST642]
    P1 --> F1[(MENUPRF)]
    P1 --> F2[(SCHUCT)]
    P1 --> F3[(SCHCPD)]
    P1 --> F4[(TBLSTR)]
    P1 --> F5[(SGMBSE)]
    P1 --> S527[SGM527]
    P1 --> D509[DAT509]
    P1 --> RP1[SST642RP]
    P1 --> RP2[SST642R2]
```

## 21. Logical Architecture

- Presentation: 24x80 fixed selection screen (green screen); output is 132-
  column physical reports (2 report files per job).
- Control: CL controller on the interactive side (screen + SBMJOB) and a CL job
  controller on the batch side (query setup and call; no report overrides, no
  refresh).
- Data: one monthly summary table (SENENR) accessed only through an OPNQRYF
  temporary query result; a small set of read-only lookup/access tables for
  headers and user restrictions.
- The design separates WHAT to report (query selection in CL) from HOW to
  present it (RPG report program) and WHO may see it (per-record access checks
  in the RPG), with the job queue resolved from a menu option at run time.

## 22. Diagram Index

| Figure | Name | Section |
|---|---|---|
| fig1 | Process Flow | 5.2 |
| fig2 | Component Dependency | 20 |
| fig3 | Call Hierarchy | 19 |
| fig4 | ERD | 9A.2 / 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
Medium. The screen program is a straightforward validate-and-return loop (and a
copy of the S538 screen); the batch report program performs sequential grouping
over a queried file with per-record access checks, two parallel report streams
(course-level / course-base variants of the same accumulation), per-age-group
counters, integer percentage arithmetic, and re-searches for the comparison
columns.

### 23.2 Notable Patterns
- Controller/CL-job split: the interactive CLP submits a named batch job whose
  own CL controller sets up the query and calls the report program.
- Defensive month defaulting in BOTH the screen and the job (BR-002, BR-007).
- Access gating in three layers: user existence (SCHUCT) -> base list
  (SCHCPD, conditional) -> per-record school check (SGM527).
- Temporary query result (no OPNID): the job leaves no persistent query object.
- One accumulation pass feeding two report writers (course-detail DET01 and the
  base/course-base twin in report 2) plus subtotal and total writers.
- Divergence from the S538 twin: no SEN505CL refresh, no OVRPRTF (132-column
  PRTF defaults instead of 180), no all-school companion query.

### 23.3 Missing Documentation
- The staged SST642.RPG is truncated: it ends at line 633 on the O-spec banner
  line, so the O-spec WRITE statements (record/field positions, edit words) are
  not in the capture. The PRTF definitions are staged and define the layouts.
- SENENR, SCHUCT, SCHCPD physical file definitions are Not found in staging;
  field structures are inferred from usage.
- DAT509 (month name) is Not found; its behaviour is documented only from the
  call site.
- The effective population of the PREV columns and dropout percentages (BR-015)
  is "Unable to determine from source code" because the re-search key list does
  not match the query's key order and the query selection is fixed to the
  report month.

### 23.4 Commented-out / removed code and capture anomalies
- SST642.RPG line 14: the SCHUAL F-spec is commented out (22022 stamp, 22/02/
  2012 "include check for sales team/staff file for user access stores").
- SST642.RPG lines 184-185: the CHAIN SCHUAL and its miss-goto are commented out
  in the same change; the SGM527 call block (lines 186-192) and its paired ENDIF
  (line 193) remain active and now run unconditionally for every record. The
  section comment "If user has sch access limit" (line 183) is stale.
- SST642.RPG lines 13 and 16: the MENUPRF and SCHCPD F-spec lines appear
  masked/corrupted in the staged capture (the spec character is not in column
  6), yet the C-specs chain both files (lines 136 and 197). Whether those files
  are opened by the compiled program is "Unable to determine from source
  code."
- SST642.RPG lines 231, 241, 251, 276, 281, 286, 291, 296, 301: the in/out
  'O' conditions carry the 06058 stamp (06/05/2008); before that change the
  dropout and status-mix counts were driven by status alone.
- Staging note: staged RPG lines may carry a 5-character change-bar/stamp
  prefix in columns 1-5 (e.g. ` | `, `06058`, `22022`); the spec type is still
  in column 6 and the comment flag in column 7 (verified byte-level).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SENENR | Sequential read of OPNQRYF temporary query result | Not found (physical file definition not staged; usage-traced only) |
| MENUCTL | CHAIN (key 1) then CLOSE | Available (CTLSRC) |
| MENUPRF | CHAIN by user ID | Available (staged PF, shared module folders) |
| SCHUCT | CHAIN by user number | Not found |
| SCHCPD | CHAIN by user + base | Not found |
| SCHUAL | NOT opened (commented out) | Available (staged in SST930 module folder) -- not used by this module |
| TBLSTR | CHAIN by school number | Available (staged PF) |
| SGMBSE | CHAIN by base number | Available (staged PF) |

### A.2 Programs

| Program | Availability | Notes |
|---|---|---|
| SST644CL | Available | Staged in module folder (this entry) |
| SST644 | Available | Staged in module folder |
| SST642JQ | Available | Staged in module folder |
| SST642 | Available | Staged in module folder (O-spec truncated, see 23.3) |
| MENU16 | Available (staged, shared utility) | Job queue resolution (option 8228) |
| MSGJOBQ | Available (staged, shared utility) | Job status message |
| DATGET | Available (staged, shared utility) | System date |
| DATCHG | Available (staged, shared utility) | Date conversion SYS to YMD |
| DATE10 | Available (staged, shared utility) | System date with century |
| DAT505 | Available (staged, shared utility) | Century padding |
| DAT506 | Available (staged, shared utility) | Year-range validation |
| DAT507 | Available (staged, shared utility) | YMD/DMY conversion |
| DAT508 | Available (staged, shared utility) | System date with century (batch) |
| DAT509 | Not found | Month name lookup (report header) |
| IDATE | Available (staged, shared utility) | Calendar date validation |
| SGM525 | Available (staged, shared utility) | Date format validation |
| SGM527 | Available (staged, shared utility) | School authorisation (per record) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST644FM | Available (staged in module folder) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST642RP | Available (staged in module folder) |
| SST642R2 | Available (staged in module folder) |

### A.5 Summary

| Category | Count |
|---|---|
| Database files (opened) | 7 (2 Not found in definition) |
| Programs called (live code) | 15 (1 Not found: DAT509) |
| Display files | 1 |
| Printer files | 2 |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST644CL.CLP | 64 | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST644CL.CLP |
| SST644.RPG | 266 | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST644.RPG |
| SST644FM.DSPF | 64 | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST644FM.DSPF |
| SST642JQ.CLP | 53 | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST642JQ.CLP |
| SST642.RPG | 633 (truncated at O-spec banner) | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST642.RPG |
| SST642RP.PRTF | 289 | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST642RP.PRTF |
| SST642R2.PRTF | 289 | 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout\SST642R2.PRTF |

Full text in the staged source folder (not reproduced here). Staged RPG lines
carry change-bar/stamp prefixes in columns 1-5 (see 23.4); spec type is in
column 6, comment flag in column 7.

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2. Module S539 (SST644 family). Generated by takeover subagent for the S536-S540 batch. |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| SST644CL.CLP | SST644 | Selection screen (key, month, run date, run time) | Same folder |
| SST644CL.CLP | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST644CL.CLP | SBMJOB | Submit SST642JQ (system command) | -- |
| SST644CL.CLP | MSGJOBQ | Job status message for SST642JQ | _SUBPROGRAMS |
| SST644.RPG | DATGET | System date (screen) | _SUBPROGRAMS |
| SST644.RPG | DATCHG | SYS to YMD conversion | _SUBPROGRAMS |
| SST644.RPG | DATE10 | System date with century | _SUBPROGRAMS |
| SST644.RPG | DAT507 | DMY to YMD (default month) and YMD to DMY (month check) | _SUBPROGRAMS |
| SST644.RPG | SGM525 | Month format check | _SUBPROGRAMS |
| SST644.RPG | DAT506 | Month year-range check | _SUBPROGRAMS |
| SST644.RPG | DAT505 | Century padding (run date) | _SUBPROGRAMS |
| SST644.RPG | IDATE | Run date calendar check | _SUBPROGRAMS |
| SST642JQ.CLP | DAT508 | System date with century | _SUBPROGRAMS |
| SST642JQ.CLP | DAT507 | DMY to YMD | _SUBPROGRAMS |
| SST642JQ.CLP | SST642 | Age group distribution and dropout reports (2) | Same folder |
| SST642.RPG | DATE10 | Report date with century | _SUBPROGRAMS |
| SST642.RPG | DAT509 | Month name for "For <month> <year>" header | Not found |
| SST642.RPG | SGM527 | Per-record school authorisation | _SUBPROGRAMS |
| SST642.RPG | (CHAIN SCHUAL) | (commented out 22/02/2012 -- not executed) | -- |

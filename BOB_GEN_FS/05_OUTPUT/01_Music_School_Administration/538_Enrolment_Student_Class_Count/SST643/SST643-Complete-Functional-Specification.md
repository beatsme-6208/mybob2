# SST643 -- Enrolment Student/Class Count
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
| SST643CL.CLP | CL | Menu entry controller (submits the batch job) -- THIS module |
| SST643.RPG | OPM RPG | Selection screen program (month / run date / run time, validation) |
| SST643FM.DSPF | DDS display file | Selection screen (single record SCRN1) |
| SST641JQ.CLP | CL | Batch job controller (query setup, report overrides, calls SST641 and SST954) |
| SST641.RPG | OPM RPG | Batch report program (4 reports; staged file truncated at the O-spec banner) |
| SST641RP.PRTF | DDS printer file | Active Student Count By Course/Level (by school) |
| SST641R2.PRTF | DDS printer file | Active Student Count By Course Base (by school) |
| SST641R3.PRTF | DDS printer file | Active Class Count By Course/Level (by school) |
| SST641R4.PRTF | DDS printer file | Active Class Count By Course Base (by school) |

All files staged in `01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\`.

### 1.2 Scope

This document covers the **Enrolment Student/Class Count** menu entry (S538):
the selection screen (SST643/SST643CL) and the batch report job it submits
(SST641JQ/SST641), including the 16/07/2012 all-school companion (SST954).
Out of scope: the enrolment count refresh (SEN505CL), the all-school report
program (SST954) and its PRTFs (SST954RP/SST954R2) -- sources not staged,
documented from the call sites only; the sibling module S539 which reuses a
copy of the selection program (SST644) but has a different batch side (SST642).

## 2. Program Overview

### 2.1 SST643CL.CLP (menu entry controller, 64 lines)
No creation header. Calls SST643 with (&KEY1, &YYMM, &XRUNDT, &XRUNTM); if the
returned key is 'KA' it ends without submitting anything. Otherwise it resolves
the job queue via MENU16 (option value 8228), converts the month and
date/time to character, and submits the batch job: SBMJOB CALL PGM(SST641JQ)
PARM(&YYMMC), JOB(SST641JQ), JOBQ(&JOBQ), with SCDDATE/SCDTIME only when both
the run date and run time are non-zero. Ends with MSGJOBQ('SST641JQ'). No
authority call (no SGM580, no GETUSR).

### 2.2 SST643.RPG (selection screen, 266 lines)
"Print Enrolment Active Student/Class Count", written 17/03/2003 by Janice Tay.
Opens the display file (SST643FM) and the system control table (MENUCTL, key 1
chained once for the header). Entry parameters: command key (2), month (6
numeric), run date (8 numeric), run time (6 numeric). Fetches the system date
(DATGET/DATCHG/DATE10/DAT507), defaults the month to the system year-month and
zeroes the run date/time, then loops on EXFMT: Cmd 01 returns 'KA'; Cmd 07
validates (see section 3.2) and returns 'KG'. A 7-message error table is
embedded at the end of the source (section 17).

### 2.3 SST643FM.DSPF (display file, 64 lines)
24x80 screen, PRINT, CF01/CF07/CF02, single record SCRN1. Header: "SST643"
(line 1), system name (CTLCTR), "Date.:" (DD/MM/YYYY), "Time.:", title "Enrol-
ment Active Student/Class Count" (lines 18-19, reverse video). Body: "To Print
Report For :", "Year / Month.......(YYYYMM)" (YYMM, 6 numeric), "Run at
Date.........(DD/MM/YYYY)" (XXRUND, 8 numeric date), "Run at Time.........
(HH:MM:SS)" (XRUNTM, 6 numeric). Command line: "Cmd 01 = Return", "Cmd 07 =
Accept Print". Error line (ERROR, 60) at line 20.

### 2.4 SST641JQ.CLP (batch job controller, 85 lines)
Header: 160712 TAYLH "Add new program all school by course/level; Chg report
width to 80 char to include course level 10,11,12". Parameter: 6-character
month. Steps: derive system year-month (DAT508/DAT507); default a blank month
to the system year-month; if the month is >= the system year-month call
SEN505CL (enrolment count refresh); OVRDBF SENENR SHARE(*YES); OPNQRYF on
SENENR with selection (SFEYMN = month) AND (SFESTS = 'ACT') AND (SFEAGC =
blank), keyed (SFELID, SFEBSE, SFECSN, SFELVL, SFETYP) ascending, OPNID SEN01;
OVRPRTF SST641RP/R2/R3/R4 PAGESIZE(*N 180) CPI(12); CALL SST641(&YYMM); CLOF
SEN01. Then (16/07/2012 block): second OPNQRYF with the same selection but
keyed WITHOUT SFELID (SFEBSE, SFECSN, SFELVL, SFETYP), OPNID SEN02; OVRPRTF
SST954RP/SST954R2 PAGESIZE(*N 180) CPI(12); CALL SST954(&YYMM); CLOF SEN02.

### 2.5 SST641.RPG (batch report program, 1164 lines staged)
"Print Enrolment Student/Class Count", created 10/03/2003 by TAYLH. Change
log: 290104 prev-month computation fix; 010206 include 'COV' class in New
Class count; 260506 lookup base access level before printing; 111011 rename
'NEW STU' to 'NEW/COV' and 'RJN STU' to 'RJN' on reports 1 and 2; 220212
include sales team/staff file check for user access stores; 17072 add levels
10/11/12 to reports 1-4.
F-specs: MENUCTL, SENENR (input, KRENAME XENENRL1 with 16 mapped fields),
TBLSTR (K), MENUPRF (K), SGMBSE (K), SCHUAL (COMMENTED, 22022), SCHUCT (K),
SCHCPD (K), plus four printer files SST641RP (01), SST641R2 (02), SST641R3
(03), SST641R4 (04). Entry parameter: PYYMM (report month).
Main routine: INIT, INDTL, INBSE, INSCH, PRTDTA (sequential pass), GETBSE,
then WRTD01/WRTB21/WRSSTT (student reports 1-2) and WRTD31/WRTB41/WRSCTT
(class reports 3-4) with OVRFLW page-overflow handling and footer writers.
NOTE: the staged file ends at line 1164 on the O-spec banner; the O-spec
WRITE statements are not part of the staging capture (section 23.3).

### 2.6 Printer file definitions (staged)
SST641RP: title "Active Student Count By Course,Lev-el", "For <month name>
<year>" from the previous month, "School :" header, level columns 00-12 with
STU/% pairs, then PREV MTH / CURR MTH / NEW/COV MTH / RJN NO / TTL columns;
records HDR, HDR2, HDR3, DET01, SCHTOT, FOOTER; CRTPRTF text "Active Student
Count By Course/Level". SST641R2: same but "Active Student Count By Course
Base", records HDR21-23, BSETT2, SCHTT2, FOOTR2. SST641R3/SST641R4: the class
count variants ("Active Class Count By Course,Level" / "By Course Base"),
records HDR31-33/DET31/SCHTT3/FOOTR3 and HDR41-43/BSETT4/SCHTT4/FOOTR4.

## 3. Functional Specification

### 3.1 Selection screen (SST643)
The menu runs SST643CL, which calls SST643. The screen defaults the month to
the current system year-month and the run date/time to blank. Cmd 01 returns
without action. Cmd 07 validates (3.2), then returns control to SST643CL.

### 3.2 Validation (SST643, on Cmd 07)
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

### 3.3 Job submission (SST643CL)
MENU16 resolves the job queue for option 8228 (name returned in &CTLQAL).
SBMJOB submits CALL PGM(SST641JQ) with the month, job name SST641JQ, on the
resolved job queue; SCDDATE/SCDTIME are added only when both run date and run
time are non-zero (otherwise the job runs as soon as the queue processes it).
MSGJOBQ('SST641JQ') displays the job status.

### 3.4 Batch processing (SST641JQ + SST641)
- Month defaulting and optional SEN505CL refresh (month >= system month).
- OPNQRYF query as in section 2.4; OVRPRTF to 180 columns / CPI 12 /
  unlimited pages.
- SST641 INIT: chain MENUCTL (key 1); DATE10 for the report date; chain
  MENUPRF by the running user ID (miss -> user number 0); chain SCHUCT by the
  user number -- if the user has NO store-access record, write the four report
  footers and end (no data). If the user's sub-base-limit marker is 'A' set the
  base-limit indicator.
- SST641 PRTDTA: sequential READ of the query; per record: SGM527 school
  authority check (skip record if not 'Y'); if base-limited, chain SCHCPD by
  (user, base) and skip on miss; group by school -> base -> course; on course
  change write the per-course detail (WRTD01 student / WRTD31 class); on base
  change write the base subtotal (WRTB21/WRTB41); on school change write the
  school total (WRSSTT/WRSCTT) and reset accumulators; per-level accumulators
  00-12 (level 10-12 added 17072) plus running totals; ZPREV/ZNEW/ZRJN/ZNRJ
  derived by re-search (section 15.2).
- After the pass: grand totals, footers, second OPNQRYF + SST954 all-school
  report (16/07/2012).

## 4. Logical Application Structure

- Menu (S538) -> SST643CL -> SST643 (screen) -> on accept -> SBMJOB SST641JQ.
- SST641JQ -> SEN505CL (conditional) -> OPNQRYF (SENENR) -> SST641 (4
  reports) -> OPNQRYF (SENENR, no school key) -> SST954 (2 reports).
- SST641 reads: MENUCTL, MENUPRF, SCHUCT, SCHCPD, TBLSTR, SGMBSE; calls SGM527
  per record, DAT509 for the month name.
- SST644 (S539) is a copy of this module's controller/screen pair with a
  different batch side (SST642JQ/SST642); see the S539 package.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
1. The user selects Enrolment Student/Class Count from the menu.
2. SST643CL calls SST643; the screen shows the current month and blank run
   date/time.
3. The user enters month and (optionally) run date/time and presses Cmd 07.
4. SST643 validates (section 3.2); on error it re-displays the message; on
   success it returns to SST643CL.
5. SST643CL resolves the job queue (MENU16, option 8228) and submits SST641JQ
   (scheduled or immediate); the job-status message is shown and the screen
   ends.
6. SST641JQ defaults a blank month, refreshes counts (SEN505CL) for
   current/future months, opens the month/ACTIVE/blank-age query on SENENR and
   overrides the four report files to 180 columns.
7. SST641 resolves the running user's access (MENUPRF -> SCHUCT -> optional
   SCHCPD base list); with no store record it prints footers only and ends.
8. SST641 reads the query sequentially, skips records failing the SGM527
   school check (and the base check when applicable), accumulates per level,
   and prints course lines, base subtotals, school totals and grand totals on
   the four reports.
9. SST641JQ opens the second query (without the school key) and calls SST954
   for the all-school by course/level reports.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Enrolment Student/Class Count S538] --> B[SST643CL controller]
    B --> C[SST643 selection screen: month defaults to system YM, run date/time blank]
    C --> D{User action}
    D -- Cmd 01 Return --> E[End, no job submitted]
    D -- Cmd 07 Accept Print --> F{Validate month and run date/time}
    F -- error message --> C
    F -- valid --> G[Resolve job queue via MENU16 option 8228]
    G --> H[SBMJOB SST641JQ on job queue, with schedule date/time if entered]
    H --> I[Show job status message, screen ends]
    H --> J[Batch SST641JQ: default blank month to system YM]
    J --> K{Report month is system month or later?}
    K -- yes --> L[CALL SEN505CL enrolment count refresh]
    K -- no --> M[OPNQRYF on SENENR: month, status ACT, age group blank, ordered by school/base/course/level/type]
    L --> M
    M --> N[OVRPRTF 4 reports to 180 columns, CALL SST641]
    N --> O[SST641: resolve user store/base access, sequential pass with per-record SGM527 school check]
    O --> P[Print 4 reports: per-course detail, base subtotals, school totals, grand totals, footers]
    P --> Q[Second OPNQRYF without school key, OVRPRTF 2 more reports, CALL SST954 all-school by course/level]
```

## 6. Decision Logic

| Decision | Where | Outcomes |
|---|---|---|
| Cmd 01 vs Cmd 07 | SST643 main loop | return 'KA' (no job) / validate and return 'KG' |
| Month = 0 | SST643 validation | error 01 |
| Month day-01 date invalid (SGM525) | SST643 validation | error 06 |
| Month year range (DAT506) | SST643 validation | DAT506 error text |
| Month > system year-month | SST643 validation | error 07 |
| Run date/time both zero | SST643 validation | skip schedule validation (immediate run) |
| Run date blank / invalid / past | SST643 validation | errors 02 / 03 |
| Run time zero / out of range / past-today | SST643 validation | errors 04 / 05 |
| Run date and time both non-zero | SST643CL | SBMJOB with SCDDATE/SCDTIME, else without |
| Month >= system year-month | SST641JQ | CALL SEN505CL before reporting |
| User has no SCHUCT record | SST641 INIT | write 4 footers, end (no data) |
| User sub-base limit = 'A' | SST641 INIT | base-limit indicator on (per-record SCHCPD chain) |
| SGM527 returns not 'Y' for a record | SST641 PRTDTA | skip record |
| SCHCPD chain miss (base-limited user) | SST641 PRTDTA | skip record |
| Course / base / school change | SST641 PRTDTA | write detail / base subtotal / school total lines |
| Page overflow indicator | SST641 OVRFLW* | re-write header block |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Initialising (system date, defaults) | first EXFMT | Displaying selection |
| Displaying selection | Cmd 01 | Returning cancel |
| Displaying selection | Cmd 07 with validation error | Displaying selection (error shown) |
| Displaying selection | Cmd 07 valid | Submitting job |
| Submitting job | SBMJOB done | Returning accept |
| Batch initialising | month defaulted, refresh done | Querying data |
| Querying data | query open, user access resolved | Reading records |
| Reading records | access miss in INIT | Printing footers only |
| Reading records | record fails school/base check | Reading records (record skipped) |
| Reading records | course/base/school change | Printing group line |
| Reading records | EOF | Printing totals and footers |
| Printing totals and footers | 4 reports done | All-school report (SST954) |

## 8. Business Rules

Full rule text from the Business Rules Wiki (`SST643-Business-Rules-Wiki.md`, section 4):

### BR-001: No program-level authority check in the entry path
The controller (SST643CL), the screen program (SST643) and the batch controller
(SST641JQ) contain no call to an authority program (no SGM580, no GETUSR). Access
to the menu entry is enforced by the calling menu and by IBM i object authority.
Restriction of the printed data is done separately, per record, inside the batch
report program (BR-010, BR-011).
Source: SST643CL.CLP (no CALL to SGM580/GETUSR); SST643.RPG and SST641JQ.CLP likewise.

### BR-002: The selection screen defaults to the current month and immediate run
Before the screen is first displayed, the report month field is defaulted to the
current system year-month and the run-at date and run-at time fields are zeroed
(blank). A blank run date/time means "run now" (the job is submitted immediately,
unscheduled).
Source: SST643.RPG lines 58-74 (zeroing of run fields; YYMM = system date / 100 before the EXFMT loop).

### BR-003: "Return" (Cmd 01) submits nothing
Pressing Cmd 01 ends the program with the cancel code set, and the controller ends
without submitting any job. Only Cmd 07 (Accept Print) can start the report.
Source: SST643.RPG lines 84-87; SST643CL.CLP lines 30, 64.

### BR-004: The report month must be a valid, not-future month
The report month is validated as: not blank (message 01); a real calendar month,
checked by building a day-01 date from it and testing the format (message 06);
within the allowed year range (DAT506, error text returned by that utility); and
not greater than the current system year-month (message 07).
Source: SST643.RPG lines 90-133; error table lines 259-265.

### BR-005: Run date and run time are validated as a pair
Both run date and run time blank: the job runs immediately (validation skipped).
If either is entered: the run date must not be blank (02), must be a real calendar
date (02), within the allowed year range (DAT506), and not before the current date
(03); the run time must not be zero (04) -- "Run at Time can only be 0 if the Run
at Date is blank" -- must be within 000000-235959 with minutes and seconds no
greater than 59 (05), and if the run date is today the time must not be in the
past (05).
Source: SST643.RPG lines 140-244; error table lines 259-265.

### BR-006: The job queue is resolved from the menu option, not hard-coded
After a valid Accept, the controller asks the menu-option utility (MENU16) for the
job queue associated with option value 8228 and submits the batch job on that
queue (SBMJOB, job name SST641JQ), adding SCDDATE/SCDTIME only when a run
date/time was entered. A job-status message for the job is then displayed
(MSGJOBQ 'SST641JQ').
Source: SST643CL.CLP lines 34-60.

### BR-007: The batch job defaults a blank month to the current system month
Defensively, if the batch job receives a blank month parameter it replaces it with
the current system year-month (derived from the system date). In normal operation
the screen already defaults and validates the month, so this is a safety net.
Source: SST641JQ.CLP lines 21-32.

### BR-008: The enrolment count refresh runs only for current or future months
Before querying the data, the batch job calls the enrolment count refresh program
(SEN505CL) only when the report month is greater than or equal to the current
system year-month. For historical months the existing summary data is used as-is.
Source: SST641JQ.CLP lines 33-36.

### BR-009: The report data scope is active, non-age-group enrolments for the month
The batch job opens its query on the enrolment summary with the selection:
enrolment month equals the report month, AND enrolment status equals ACTIVE, AND
age group is blank; records are ordered by school, course base, course, level and
type. Age-grouped enrolment records are deliberately excluded from this report
(the S539 module covers them).
Source: SST641JQ.CLP lines 46-55.

### BR-010: The running user's store and base access limits restrict the report
At start the batch report program resolves the running user's user number from the
menu-user preference table; if the user has no store-access record in the
user-store (sales team/staff) file, the job prints only the four report footers
(no data) and ends. If the user's access level is base-level, every record is
additionally tested against the user's list of authorised bases and records for
other bases are skipped.
Source: SST641.RPG INIT subroutine (lines 132-172); PRTDTA base check (lines 212-215).

### BR-011: Every record is tested against the running user's school authorisation
For every data record the batch report program calls the school-authority utility
(SGM527) with the running user and the record's school; records the user is not
authorised for are skipped. The earlier lookup of the user's personal school-access
list (SCHUAL) that gated this check is commented out (change 22/02/2012), so the
utility check now applies to every record for every user; the section comment
still refers to "if user has sch access limit", which is stale.
Source: SST641.RPG lines 199-209 (commented CHAIN on 200-201; live SGM527 block 202-209).

### BR-012: The four per-school reports are built by grouping school, then base, then course
The report program reads the queried data in school/base/course/level/type order
and accumulates per-course totals. When the course changes, it writes the
per-course detail line (level counts 00-12 plus the comparison columns); when the
base changes, it writes the base subtotal line; when the school changes, it writes
the school total line (and resets the accumulators). After the last record, the
grand-total line and each report's footer are written. The same accumulation
drives all four reports: reports 1 and 3 use the student count and class count
respectively; reports 2 and 4 are the "by course base" variants. Course levels
10, 11 and 12 were added on 17/07/2012 (levels 00-09 existed before).
Source: SST641.RPG PRTDTA (lines 190-337, level 10-12 blocks stamped 17072); STRSUM/BSESUM subroutines (lines 351-392); PRTF record names DET01/SCHTOT, BSETT2/SCHTT2, DET31/SCHTT3, BSETT4/SCHTT4.

### BR-013: Each course line carries previous-month and intake comparison columns
For each course, the report program re-searches the data to derive: the
previous-month active count (previous month, status ACTIVE); the current-month
new-intake count (status NWI); the current-month cover count included in "new"
only where the in/out marker is 'I' (status COV); and the current-month rejoined
count (status RJN). These feed the PREV, CURR, NEW/COV, RJN and combined-total
columns of the detail line. Note: the batch query itself is fixed to the single
(report month, ACTIVE, blank age group) selection, so the data actually returned
by these re-searches cannot be confirmed from the staged source -- see Known
Gaps.
Source: SST641.RPG WRTD01 re-search blocks (lines 451-506); SST641RP.PRTF DET01 fields ZPREV/ZCURR/ZNEW/ZRJN/ZNRJ and header labels PREV/CURR/NEW-COV/RJN/TTL (lines 99-107, 185-253).

### BR-014: An all-school variant of the report was added on 16/07/2012
After the four per-school reports, the batch job opens a second query with the
same selection but keyed WITHOUT the school field (so the data is ordered
base/course/level/type only) and calls the companion program SST954, which prints
the student/class counts for all schools combined, by course/level, on two more
report files (SST954RP, SST954R2). The same change raised the report page width
from 80 to 180 columns so that course levels 10-12 fit.
Source: SST641JQ.CLP lines 69-83 and header note 160712; PRTF width override lines 60-63.

### BR-015: Reports are 180-column, unlimited-page, with repeating headers
All report files are overridden at job level to page size "none" (unlimited
pages), 180 columns, 12 characters per inch. The report program re-writes the
report header block whenever a page overflows.
Source: SST641JQ.CLP lines 60-63, 78-79; SST641.RPG OVRFLW/OVRFL2/OVRFL3/OVRFL4 subroutines.

## 9. User Stories

Full stories from `SST643-User-Stories.md`:

### US-001 | Run the active student/class count report for the current month
As a school administration user, I want to accept the defaulted selection screen
(current month, immediate run) so that I can get this month's active student and
class counts printed without entering anything.
Acceptance Criteria:
- The screen shows the title "Enrolment Active Student/Class Count" with the
  system name, date and time in the header.
- The Year/Month field defaults to the current system month; Run at Date and
  Run at Time default to blank.
- Pressing Cmd 07 with the defaults submits the batch job immediately (no
  schedule) to the job queue assigned to the menu option, and a job-status
  message is displayed.
- The job refreshes the enrolment count data before reporting because the month
  is the current month.

### US-002 | Choose a specific report month
As a school administration user, I want to enter a different report Year/Month
(YYYYMM) so that I can report on a specific historical month.
Acceptance Criteria:
- A blank month is rejected with "Printing Year / Month must not be blank !".
- An impossible month (e.g. month 13) is rejected with "Report Year/Month must
  be in YYYYMM format." or the year-range message.
- A month after the current system month is rejected with "Report Year/Month
  must not greater than system YM.".
- A valid past month is accepted and reported on the existing summary data
  (no count refresh is run for past months).

### US-003 | Schedule the report for a later date and time
As a school administration user, I want to enter a Run at Date and Run at Time
so that the report prints at a planned time instead of immediately.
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

### US-004 | See the per-school, per-course, per-level breakdown
As a school administration user or manager, I want to receive the four reports
(student by course/level, student by course base, class by course/level, class by
course base), each organised by school then base then course, with the counts for
levels 00-12 and each level's share of the course total so that I can compare
course sizes and level mix across schools and bases.
Acceptance Criteria:
- Each course line shows the count per level 00-12 and the percentage of the
  course total for each level.
- Base subtotal lines, school total lines and a grand total line are printed.
- The report header shows the "For <month name> <year>" label derived from the
  previous month of the report month, the system date/time and the school name
  for each school section.
- Reports are 180 columns wide with repeating headers across pages.

### US-005 | See only the schools, bases and courses I am authorised for
As a user with limited store or base access, I want the batch job to apply my
access limits so that I only receive counts for the schools, bases and courses I
am authorised for.
Acceptance Criteria:
- If the running user has no store-access record, the job prints only the report
  footers (no data) and ends.
- If the user is base-level, records outside the user's authorised base list are
  skipped.
- Every record is tested against the user's school authorisation; records the
  user is not authorised for are skipped.

### US-006 | Compare counts with the previous month and with new/rejoined intake
As a course planner, I want each course line to carry previous-month,
current-month, new/cover, rejoined and combined-total columns so that I can see
growth and churn per course at a glance.
Acceptance Criteria:
- The detail line includes the PREV, CURR, NEW/COV, RJN and total columns after
  the per-level counts.
- The "new" figure combines new-intake (NWI) and in-house cover (COV with in/out
  marker 'I'); the rejoined figure uses status RJN.
- Note: because the batch query is fixed to the single report month with status
  ACTIVE, the actual population of these comparison columns cannot be confirmed
  from the staged source (see Known Gaps).

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| Enrolment Summary | SENENR | (via query) School, Base, Course, Level, Type | Read-only; monthly student/class counts per combination, filtered to the report month, status ACTIVE, blank age group |
| Menu User Preference | MENUPRF | User ID | Read-only; maps running user ID to numeric user number |
| User Store Access | SCHUCT | User number | Read-only; user must exist, otherwise no data is printed; carries the access-level marker |
| User Base Access | SCHCPD | User number + Base | Read-only; per-user authorised base list (applies when base-level) |
| User School Access | SCHUAL | User number + School | NOT consulted in current code (lookup commented out 22/02/2012) |
| School | TBLSTR | School number | Read-only; school names for report headers |
| Course Base | SGMBSE | Base number | Read-only; base descriptions for the base reports |
| System Control | MENUCTL | Control Code (key 1) | Read-only; system name for screen/report headers |

### 9A.2 ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ENROLMENT_SUMMARY {
        numeric EnrolmentMonth "YYYYMM, the month the counts apply to"
        string Status "ACT, TRM, TFS, CMP, GRD, COV, TFT, NWI, RJN"
        string AgeGroup "blank for standard enrolments; C/T/A for age groups"
        string School "School code, part of the report grouping"
        string Base "Course base code, part of the report grouping"
        string Course "Course number, part of the report grouping"
        numeric Level "Course level 00 to 12"
        string Type "Enrolment type"
        numeric StudentCount "Active students for the combination"
        numeric ClassCount "Active classes for the combination"
        string InOut "In/out marker, I or O"
    }
    SCHOOL {
        string SchoolNumber "Key"
        string SchoolName "Shown in the report school header"
    }
    COURSE_BASE {
        string BaseNumber "Key"
        string BaseDescription "Shown in the base reports"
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
(SEN505). One record per (month, status, school, base, course, level, type,
age group) combination with student and class counts. The physical file
definition is NOT staged; the field list below is derived from the OPNQRYF
selection string, the RPG I-spec mapping and the report fields.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Enrolment Month (SFEYMN) | 6-numeric YYYYMM | The month the counts apply to |
| Enrolment Status (SFESTS) | 3-char | ACT active, TRM terminated, TFS, CMP completed, GRD graduated, COV cover, TFT, NWI new intake, RJN rejoined |
| Age Group (SFEAGC) | 8-char | Blank for standard enrolments; C children, T teenager, A adult |
| School (SFELID) | 3-numeric | School code |
| Base (SFEBSE) | 3-numeric | Course base code |
| Sub-base (SFESBS) | numeric | Sub-base within the base |
| Category (SFECAT) | char | Enrolment category |
| School Category (SFESCT) | char | School category marker |
| Course (SFECSN) | 8-char | Course number |
| Level (SFELVL) | numeric | Course level 00-12 |
| Type (SFETYP) | char | Enrolment type |
| In/Out (SFESIO) | 1-char | I in, O out |
| Student Count (SFESCN) | numeric | Students for the combination |
| Class Count (SFECCN) | numeric | Classes for the combination |
| Registration (SFEREG) | char | Registration marker |
| Destination (SFEDST) | char | Destination marker |

#### 9A.3.2 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School Number (STRNUM) | 3-numeric | Key; the school code used on enrolment records |
| School Name (STRNAM) | char | Name printed in the school header of each report section |

#### 9A.3.3 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| Base Number (SGBSE) | 3-numeric | Key; the base code used on enrolment records |
| Base Description (SGBBSD) | char | Description printed in the by-course-base reports |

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
  the job query defines WHAT months/statuses to report, and the access files
  define WHO may see WHICH records.
- The access chain is user ID -> user number -> store record -> (base list):
  a user without a store record gets a footers-only report rather than an error.
- Because the school check is a per-record utility call (SGM527) rather than a
  data lookup, the effective "authorised schools" of a user is not stored in any
  file this module can show.

## 10. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Report year/month must not be blank | 01 Printing Year / Month must not be blank ! | SST643.RPG lines 90-94 |
| V-2 | Report year/month must be a valid calendar month (day-01 date format check) | 06 Report Year/Month must be in YYYYMM format. | SST643.RPG lines 95-117 (SGM525) |
| V-3 | Report year/month must be within the allowed year range | text returned by DAT506 | SST643.RPG lines 118-127 (DAT506) |
| V-4 | Report year/month must not be greater than the system year/month | 07 Report Year/Month must not greater than system YM. | SST643.RPG lines 128-133 |
| V-5 | Run at Date required when a run date/time pair is started | 02 Invalid Run at Date entered. | SST643.RPG lines 147-150 |
| V-6 | Run at Date must be a real calendar date, within the allowed year range | 02 / DAT506 text | SST643.RPG lines 151-181 (DAT505, IDATE, DAT506) |
| V-7 | Run at Date cannot be before the current date | 03 Run at Date cannot be before Current Date. | SST643.RPG lines 192-205 |
| V-8 | Run at Time required when the run date is entered | 04 Run at Time can only be 0 if the Run at Date is blank. | SST643.RPG lines 209-213 |
| V-9 | Run at Time must be within 000000-235959 with minutes and seconds no greater than 59 | 05 Invalid Run at Time entered. | SST643.RPG lines 215-235 |
| V-10 | If the run date is today, the run time must not be in the past | 05 Invalid Run at Time entered. | SST643.RPG lines 237-244 |

## 11. Business Objects

| Business object | Representation |
|---|---|
| Report request | Report month (YYYYMM) + optional run date (YYYYMMDD) + run time (HHMMSS) |
| Submitted batch job | Job SST641JQ on the option-8228 job queue, optional schedule |
| Queried data set | OPNQRYF result on SENENR (month, ACT, blank age group; two variants, with and without school key) |
| Access profile of the running user | User number (MENUPRF), store record (SCHUCT), base list (SCHCPD when base-level), school authorisation (SGM527) |
| Report group line | Per-course detail (level 00-12 counts, percentages, PREV/CURR/NEW/COV/RJN/total), base subtotal, school total, grand total |

## 12. Database Analysis

### 12.1 SENENR (enrolment summary)
Read-only, always through an OPNQRYF query result (two queries per job). The
physical file definition is Not found in staging; fields inferred from usage
(see 9A.3.1). The module never writes to SENENR; the refresh (SEN505CL) does,
outside this module's staged source.

### 12.2 MENUCTL (system control)
Chained on key 1 once (screen and batch), then closed. Read-only.

### 12.3 MENUPRF (menu user preference)
Chained by the running user ID in the batch program; miss yields user number 0
(which then fails the SCHUCT chain and produces a footers-only report).

### 12.4 SCHUCT (user store access)
Chained by user number in the batch program; determines data eligibility and
the base-limit mode (SUSBSL 'A').

### 12.5 SCHCPD (user base access)
Chained per record by (user number, base) only for base-limited users.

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
        string Status "ACT, TRM, TFS, CMP, GRD, COV, TFT, NWI, RJN"
        string AgeGroup "blank for standard enrolments; C/T/A for age groups"
        string School "School code, part of the report grouping"
        string Base "Course base code, part of the report grouping"
        string Course "Course number, part of the report grouping"
        numeric Level "Course level 00 to 12"
        string Type "Enrolment type"
        numeric StudentCount "Active students for the combination"
        numeric ClassCount "Active classes for the combination"
        string InOut "In/out marker, I or O"
    }
    SCHOOL {
        string SchoolNumber "Key"
        string SchoolName "Shown in the report school header"
    }
    COURSE_BASE {
        string BaseNumber "Key"
        string BaseDescription "Shown in the base reports"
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

1. Menu -> SST643CL: entry.
2. SST643CL -> SST643: (key, month, run date, run time) as parameters.
3. MENUCTL -> SST643: system name (header).
4. DATGET/DATCHG/DATE10/DAT507 -> SST643: system date with century (header,
   default month).
5. SST643 -> SST643CL: 'KA' (no action) or 'KG' + validated month/run date/run
   time.
6. MENU16 -> SST643CL: job queue name for option 8228.
7. SST643CL -> job queue: SBMJOB SST641JQ (month), optional SCDDATE/SCDTIME.
8. MSGJOBQ -> user: job status message.
9. DAT508/DAT507 -> SST641JQ: system year-month (defaulting, refresh decision).
10. SEN505CL <- SST641JQ: count refresh (month >= system month only).
11. SENENR -> SST641JQ: OPNQRYF query (two variants); -> SST641/SST954:
    sequential data.
12. MENUPRF/SCHUCT/SCHCPD/TBLSTR/SGMBSE -> SST641: access profile and header
    lookups.
13. SGM527 -> SST641: per-record school authorisation result.
14. DAT509 -> SST641: month name for the report header.
15. SST641 -> printer files SST641RP/R2/R3/R4; SST954 -> SST954RP/R2.

## 14. User Interface Analysis

### SCRN1 (SST643FM, the only record)
- Line 1: "SST643" (left), system name (CTLCTR, reverse video), "Date.:" +
  system date (DD/MM/YYYY), "Time.:" + time.
- Lines 18-19: title "Enrolment Active Student/Class Count" (reverse video,
  split across two display lines).
- Line 5: "To Print Report For :".
- Line 7: "Year / Month.......:" (YYYYMM) -- YYMM, 6 numeric.
- Line 11: "Run at Date.........:" (DD/MM/YYYY) -- XXRUND, 8 numeric date.
- Line 12: "Run at Time.........:" (HH:MM:SS) -- XRUNTM, 6 numeric.
- Line 20: error message line (ERROR, 60 chars, highlighted).
- Line 21: command line text (CTLSCR from the system control table).
- Line 22: "Cmd 01 = Return" (left), "Cmd 07 = Accept Print" (right, red).
- Command functions: CF01 (Return), CF07 (Accept Print), CF02.

## 15. Reports

### 15.1 Report inventory (per batch job)

| # | PRTF | Title (PRTF) | Records | Content |
|---|---|---|---|---|
| 1 | SST641RP | Active Student Count By Course/Level | HDR, HDR2, HDR3, DET01, SCHTOT, FOOTER | Student counts by course and level 00-12 (+% per level), per school, with base/school/grand totals |
| 2 | SST641R2 | Active Student Count By Course Base | HDR21, HDR22, HDR23, BSETT2, SCHTT2, FOOTR2 | Same data grouped by course base |
| 3 | SST641R3 | Active Class Count By Course/Level | HDR31, HDR32, HDR33, DET31, SCHTT3, FOOTR3 | Class counts (same structure as report 1) |
| 4 | SST641R4 | Active Class Count By Course Base | HDR41, HDR42, HDR43, BSETT4, SCHTT4, FOOTR4 | Same data grouped by course base |
| 5-6 | SST954RP / SST954R2 | (definitions Not found) | (Not found) | All-school by course/level student and class counts (16/07/2012; program SST954 not staged) |

All are overridden to PAGESIZE(*N 180) CPI(12) at job level. The header block
(program name, system date/time, "For <month name> <year>" from the previous
month, page counter) is re-written on every page overflow.

### 15.2 Detail line composition (report 1, DET01)
Course code, then per level 00-12: student count (4 digits) and percentage of
the course total (3 digits), then ZPREV (previous month count), ZCURR (current
month count), ZNEW (new/cover intake), ZRJN (rejoined), ZNRJ (combined
new/rejoined total). Header labels: PREV MTH, CURR MTH, NEW/COV MTH, RJN NO,
TTL. ZPREV/ZNEW/ZRJN/ZNRJ are derived by the re-search described in BR-013;
their effective population from the fixed query selection is "Unable to
determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called | Purpose | Where staged |
|---|---|---|---|
| Menu (S538) | SST643CL | Module entry | Module folder |
| SST643CL | SST643 | Selection screen | Module folder |
| SST643CL | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST643CL | SBMJOB (system) | Submit SST641JQ | -- |
| SST643CL | MSGJOBQ | Job status message | _SUBPROGRAMS |
| SST643 | DATGET / DATCHG / DATE10 / DAT507 | System date and conversions | _SUBPROGRAMS |
| SST643 | SGM525 / DAT506 / DAT505 / IDATE | Month and run date/time validation | _SUBPROGRAMS |
| SST641JQ | DAT508 / DAT507 | System year-month | _SUBPROGRAMS |
| SST641JQ | SEN505CL | Enrolment count refresh (conditional) | Not found |
| SST641JQ | SST641 | 4 per-school reports | Module folder |
| SST641JQ | SST954 | 2 all-school reports (16/07/2012) | Not found |
| SST641 | MENUCTL / MENUPRF / SCHUCT / SCHCPD / TBLSTR / SGMBSE | Header and access lookups | MENUCTL CTLSRC; rest per Appendix A |
| SST641 | SGM527 | Per-record school authorisation | _SUBPROGRAMS |
| SST641 | DAT509 | Month name for report header | Not found |

Commented-out (never executed): the SCHUAL chain and its F-spec in SST641 (22/02/2012).

### 16.2 Display Files

| Display file | Used by | Record formats |
|---|---|---|
| SST643FM | SST643 | SCRN1 (single screen record) |

## 17. Error Handling

- Screen errors: the 7-message error table in SST643 (section 10 / wiki
  section 10); the message is displayed on the screen's error line and the
  screen re-displays (GOTO START) until the entry is valid or the user presses
  Cmd 01.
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
- All data files are read-only for this module; no user data is written, so no
  audit trail is produced by this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S538 Enrolment Student/Class Count] --> C[SST643CL controller]
    C --> P[SST643 selection screen]
    P --> D507a[DATGET, DATCHG, DATE10, DAT507 date utilities]
    P --> V[SGM525, DAT506, DAT505, IDATE validation utilities]
    C --> M16[MENU16 job queue option 8228]
    C --> MQ[Job queue, SBMJOB]
    MQ --> JQ[SST641JQ batch job]
    JQ --> R505[SEN505CL enrolment count refresh, conditional]
    JQ --> Q1[OPNQRYF query 1: by school/base/course/level/type]
    JQ --> P1[SST641 report program, 4 reports]
    P1 --> A1[MENUCTL, MENUPRF, SCHUCT, SCHCPD, TBLSTR, SGMBSE lookups]
    P1 --> S527[SGM527 per-record school check]
    P1 --> D509[DAT509 month name]
    JQ --> Q2[OPNQRYF query 2: without school key]
    JQ --> P2[SST954 all-school report, 2 reports]
    M2[Menu S539 Age Group Distribution and Dropout] --> C2[SST644CL, copy of SST643CL]
    C2 --> P244[SST644, copy of SST643]
```

| Level | Component | Role |
|---|---|---|
| 0 | Menu | Entry point |
| 1 | SST643CL | Controller (submit job) |
| 2 | SST643 | Selection screen |
| 3 | Date/validation utilities, MENU16, MSGJOBQ | Screen support |
| 3 | SST641JQ | Batch job controller |
| 4 | SEN505CL, SST641, SST954 | Refresh and report programs |
| 5 | Data files, SGM527, DAT509 | Report data and access checks |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C[SST643CL] --> P[SST643]
    P --> DSP[SST643FM display file]
    P --> MENUCTL[(MENUCTL)]
    C --> M16[MENU16]
    C --> MQG[MSGJOBQ]
    C --> JQ[SST641JQ]
    JQ --> R505[SEN505CL]
    JQ --> SENENR[(SENENR, via OPNQRYF x2)]
    JQ --> P1[SST641]
    JQ --> P2[SST954]
    P1 --> F1[(MENUPRF)]
    P1 --> F2[(SCHUCT)]
    P1 --> F3[(SCHCPD)]
    P1 --> F4[(TBLSTR)]
    P1 --> F5[(SGMBSE)]
    P1 --> S527[SGM527]
    P1 --> D509[DAT509]
    P1 --> RP1[SST641RP]
    P1 --> RP2[SST641R2]
    P1 --> RP3[SST641R3]
    P1 --> RP4[SST641R4]
    P2 --> RP5[SST954RP]
    P2 --> RP6[SST954R2]
```

## 21. Logical Architecture

- Presentation: 24x80 fixed selection screen (green screen); output is 180-
  column physical reports (6 report files per job).
- Control: CL controller on the interactive side (screen + SBMJOB) and a CL job
  controller on the batch side (query setup, overrides, calls).
- Data: one monthly summary table (SENENR) accessed only through OPNQRYF query
  results; a small set of read-only lookup/access tables for headers and user
  restrictions.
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
Medium. The screen program is a straightforward validate-and-return loop; the
batch report program is the complex piece: sequential grouping over a queried
file with per-record access checks, four parallel report streams (student/class
x course-level/course-base), percentage arithmetic, and re-searches for the
comparison columns.

### 23.2 Notable Patterns
- Controller/CL-job split: the interactive CLP submits a named batch job whose
  own CL controller re-resolves nothing (queue already chosen) but does set up
  the queries and report overrides.
- Defensive month defaulting in BOTH the screen and the job (BR-002, BR-007).
- Access gating in three layers: user existence (SCHUCT) -> base list
  (SCHCPD, conditional) -> per-record school check (SGM527).
- One accumulation pass feeding four reports (student/class pairs share the same
  per-level counters with different output writers).
- 16/07/2012 extension pattern: a second query + second report program appended
  to the same job rather than a new menu entry.

### 23.3 Missing Documentation
- The staged SST641.RPG is truncated: it ends at line 1164 on the O-spec banner
  line, so the O-spec WRITE statements (record/field positions, edit words) are
  not in the capture. The PRTF definitions are staged and define the layouts.
- SENENR, SCHUCT, SCHCPD physical file definitions are Not found in staging;
  field structures are inferred from usage.
- SEN505CL, SST954, SST954RP, SST954R2, DAT509 are Not found; their behaviour
  is documented only from the call sites.
- The effective population of the PREV/NEW/COV/RJN comparison columns (BR-013)
  is "Unable to determine from source code" because the re-search keys do not
  obviously match the fixed query selection/key order.

### 23.4 Commented-out / removed code
- SST641.RPG line 21: the SCHUAL F-spec is commented out (22022 stamp, 22/02/
  2012 "include check for sales team/staff file for user access stores").
- SST641.RPG lines 200-201: the CHAIN SCHUAL and its miss-goto are commented out
  in the same change; the SGM527 call block (lines 202-208) and its paired ENDIF
  (line 209) remain active and now run unconditionally for every record. The
  section comment "If user has sch access limit" is stale.
- SST641.RPG lines 303 and 440-448: level 9 handling replaced by explicit level
  9/10/11/12 IFEQ blocks (17072); earlier aggregate IFGE 9 and percentage
  lines for levels 10-12 carry change-bar (` | `) markers on some lines --
  these are capture change-bar artifacts; active-vs-commented was verified by
  column-7 inspection (only the IFGE 9 line and the IFNE 0 guard on line 449
  context are commented).
- SST641JQ.CLP lines 50-51: an earlier single-key OPNQRYF (school only) is
  commented out, replaced by the 5-key version.
- SST643.RPG line 60 area: none; the screen has no commented-out branches in
  the staged capture.
- Staging note: staged RPG lines may carry a 5-character change-bar/stamp
  prefix in columns 1-5 (e.g. ` | `, `22022`, `17072`); the spec type is still
  in column 6 and the comment flag in column 7 (verified byte-level).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SENENR | Sequential read of OPNQRYF query result (x2) | Not found (physical file definition not staged; usage-traced only) |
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
| SST643CL | Available | Staged in module folder (this entry) |
| SST643 | Available | Staged in module folder |
| SST641JQ | Available | Staged in module folder |
| SST641 | Available | Staged in module folder (O-spec truncated, see 23.3) |
| SST954 | Not found | All-school report program (16/07/2012) |
| SEN505CL | Not found | Enrolment count refresh |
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
| SST643FM | Available (staged in module folder) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST641RP | Available (staged in module folder) |
| SST641R2 | Available (staged in module folder) |
| SST641R3 | Available (staged in module folder) |
| SST641R4 | Available (staged in module folder) |
| SST954RP | Not found |
| SST954R2 | Not found |

### A.5 Summary

| Category | Count |
|---|---|
| Database files (opened) | 7 (2 Not found in definition) |
| Programs called (live code) | 15 (4 Not found: SST954, SEN505CL, DAT509, plus SST954 counted once) |
| Display files | 1 |
| Printer files | 6 (2 Not found) |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST643CL.CLP | 64 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST643CL.CLP |
| SST643.RPG | 266 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST643.RPG |
| SST643FM.DSPF | 64 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST643FM.DSPF |
| SST641JQ.CLP | 85 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST641JQ.CLP |
| SST641.RPG | 1164 (truncated at O-spec banner) | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST641.RPG |
| SST641RP.PRTF | 378 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST641RP.PRTF |
| SST641R2.PRTF | 405 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST641R2.PRTF |
| SST641R3.PRTF | 379 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST641R3.PRTF |
| SST641R4.PRTF | 406 | 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count\SST641R4.PRTF |

Full text in the staged source folder (not reproduced here). Staged RPG lines
carry change-bar/stamp prefixes in columns 1-5 (see 23.4); spec type is in
column 6, comment flag in column 7.

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2. Module S538 (SST643 family). Generated by takeover subagent for the S536-S540 batch. |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| SST643CL.CLP | SST643 | Selection screen (key, month, run date, run time) | Same folder |
| SST643CL.CLP | MENU16 | Job queue for option 8228 | _SUBPROGRAMS |
| SST643CL.CLP | SBMJOB | Submit SST641JQ (system command) | -- |
| SST643CL.CLP | MSGJOBQ | Job status message for SST641JQ | _SUBPROGRAMS |
| SST643.RPG | DATGET | System date (screen) | _SUBPROGRAMS |
| SST643.RPG | DATCHG | SYS to YMD conversion | _SUBPROGRAMS |
| SST643.RPG | DATE10 | System date with century | _SUBPROGRAMS |
| SST643.RPG | DAT507 | DMY to YMD (default month) and YMD to DMY (month check) | _SUBPROGRAMS |
| SST643.RPG | SGM525 | Month format check | _SUBPROGRAMS |
| SST643.RPG | DAT506 | Month year-range check | _SUBPROGRAMS |
| SST643.RPG | DAT505 | Century padding (run date) | _SUBPROGRAMS |
| SST643.RPG | IDATE | Run date calendar check | _SUBPROGRAMS |
| SST641JQ.CLP | DAT508 | System date with century | _SUBPROGRAMS |
| SST641JQ.CLP | DAT507 | DMY to YMD | _SUBPROGRAMS |
| SST641JQ.CLP | SEN505CL | Enrolment count refresh (month >= system month) | Not found |
| SST641JQ.CLP | SST641 | Per-school reports (4) | Same folder |
| SST641JQ.CLP | SST954 | All-school reports (2, 16/07/2012) | Not found |
| SST641.RPG | DATE10 | Report date with century | _SUBPROGRAMS |
| SST641.RPG | DAT509 | Month name for "For <month> <year>" header | Not found |
| SST641.RPG | SGM527 | Per-record school authorisation | _SUBPROGRAMS |
| SST641.RPG | (CHAINSCHUAL) | (commented out 22/02/2012 -- not executed) | -- |

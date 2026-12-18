# STC651 -- Active Teacher Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.3 |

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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

---

## 1. Executive Summary

The Active Teacher Listing module (STC651) lets an authorised School User request a
printed listing of active teachers for a chosen year/month. The controller
authenticates the user with SGM580 (user group 'SCH', minimum level 1, program name
'STC651') before the screen opens. The screen collects: Printing Yr/Mth (mandatory;
real YYYYMM; in the permitted year range; FUTURE MONTHS ACCEPTED -- no check exists),
Report Title (mandatory, 60 chars), Remark 1 / Remark 2 (optional, 20 chars each), and
an optional Run At Date/Time ("Schedule Report").

**Critical caveat:** the staged controller contains a large commented-out job
submission block (scheduled path, immediate-with-job-queue path, confirmation
message, direct call) plus ONE active line:
`SBMJOB CMD(CALL PGM(STC652JQ) PARM(&INNBRC &YYMMC &R1 &R2 &TLC &X1))` -- no run
date/time, no job queue, no job name, no confirmation. On the staged source the report
therefore ALWAYS runs immediately on the default job queue, and the "Schedule Report"
fields are a validated-but-dead feature (BR-009). Live behaviour in those respects:
"Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC651CL.CLP | 97 | Controller: auth check, option lookup, job submission |
| STC651.RPG | 271 | Selection screen, validation (month, title, schedule) |
| STC651FM.DSPF | 80 | Display file, 1 record format (SCRN1) |

### 1.2 Scope

In scope: everything executed by STC651CL, STC651 and STC651FM. Out of scope: the
batch report program STC652JQ (not staged) and the declared-but-unused GMBSE file (not
staged).

---

## 2. Program Overview

### 2.1 STC651CL.CLP (Controller)

OPM CL program. Sequence:

1. Declare variables: &MINLVL(1), &INNBR(5N, 0), &INNBRC(5C), &PRGNM('STC651'),
   &CANCOD(2), &KEY1(2), &JOBQ(10), &TL/&TLC(60), &X1(20, never assigned), &R1/&R2(20),
   &YYMM(6N)/&YYMMC(6C), six MENU16 result variables, &XRUNDT/&XRUNTM(6N),
   &XSCHDT/&XSCHTM(6C) (lines 4-33).
2. RTVUSRPRF RTNUSRPRF(&ASUSR) (line 39); CALL SGM580 PARM('SCH' &ASUSR &MINLVL
   &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) (lines 40-41); IF &CANCOD *NE 'OK'
   GOTO END (line 42).
3. CALL STC651 PARM(&INNBR &YYMM &TL &R1 &R2 &XRUNDT &XRUNTM &KEY1) (lines 48-49).
4. IF &KEY1 = 'KA' GOTO END (line 51).
5. CHGVAR &CTLQS 8228; CALL MENU16 (lines 55-58); &JOBQ = &CTLQAL (line 60) --
   RESOLVED BUT NEVER USED by the active submission line.
6. Stage character copies: &TLC, &INNBRC, &YYMMC, &XSCHDT, &XSCHTM (lines 62-66).
7. Commented-out block (lines 73-87): scheduled SBMJOB (SCDDATE/SCDTIME, JOB(STC652JQ)
   JOBQ(&JOBQ)), immediate SBMJOB variant, MSGJOBQ 'STC652JQ' confirmation, and a
   direct CALL PGM(STC652JQ).
8. ACTIVE submission (lines 89-90): SBMJOB CMD(CALL PGM(STC652JQ)
   PARM(&INNBRC &YYMMC &R1 &R2 &TLC &X1)) -- no JOBQ, no JOB(), no SCDDATE/SCDTIME.
9. ENDPGM (line 97). No DLTOVR anywhere.

### 2.2 STC651.RPG (Selection Screen)

OPM RPG. F-specs: STC651FM (workstation, CF), `*GMBSE` (IF E K -- declared, never
used), MENUCTL (IF E, UC). PLIST: INNUMB (5N), YYMM (6N), TL (60A), R1 (20A), R2 (20A),
XRUNDT (6N), XRUNTM (6N), XCMDKY (2) (lines 29-37).

Start-up: OPEN MENUCTL; CHAIN 1 (99 miss); CLOSE (lines 39-41). CALL DATE10 -> SCDATE
(44-45); CALL DATGET -> QDATE (47-48); DATCHG SYS->YMD for century/date (53-58);
CALL DATE10 -> SYSDAT (62-63); zero the three run fields (65-67); TIME -> TTIME (69);
CALL DAT507 (SYSDAT DMY->YMD) -> CURDTE (71-76); MOVEL CURYM (80, computed but never
used -- BR-005).

Screen loop (lines 82-259): EXFMT SCRN1; MOVEA '000000' *IN,21; clear ERROR (60).

- Cmd01 (KA): XCMDKY 'KA'; GOTO END (90-93).
- Month (97-135): YYMM = 0 -> ERR,1, ind 21. Else build YMD candidate (day 01),
  convert via DAT507, CALL SGM525 -> ERR,6 ("Year/Month must be in YYYYMM format.");
  CALL DAT506 -> utility message in ERROR.
- Title (137-141): TL blank -> ERR,7, SETON 22.
- Schedule (145-250): both blank -> SKIP. Date missing (time entered) -> ERR,2, ind
  25. Date: DAT505 (century), IDATE -> ERR,2; DAT506 -> utility message; DATCHG to
  YMD+century; before current date -> ERR,3. Time: zero -> ERR,4; outside 000000-235959
  or bad minutes/seconds -> ERR,5; if today, earlier than QTIME -> ERR,5 (ind 26).
- Cmd07 (NKG): XCMDKY 'KG' (253-255); SETON LR; RETRN (258-259).

ERR table: 15 positions x 60 chars; 1-7 used (lines 264-270).

### 2.3 STC651FM.DSPF (Display File)

1 record format: SCRN1 (DSPSIZ 24x80, CHGINPDFT CS, PRINT keyword -- legacy, see
23.4). Fields: 'STC651' (1,2); CTLCTR (1,18 reverse); 'Date.:' + SCDATE 8Y0
(1,63/1,70); title "Teacher Listing Printing -" (rows 2-3, 18, reverse); 'Time.:' +
TIME (2,63/2,70); 'Printing Yr/Mth:' (5,15); YYMM 6Y0 (5,32, Z edit; indicator 21
reverse+write-protect); 'Report Title' (7,15) + 'Text' (10,15) green; TL 60A (8,15;
indicator 22 reverse+write-protect); 'Remark 1.......:' (11,15) + R1 20A (11,32;
indicator 23); 'Remark 2.......:' (13,15) + R2 20A (13,32; indicator 24);
'Schedule Report:' (15,15); 'Run At Date....:' / 'Run At Time....:' (16/17,15 blue);
XXRUND 8Y0 (16,32, '  /  /    '; indicator 25); XRUNTM 6Y0 (17,32, '  :  :  ';
indicator 26); format hints '( dd/mm/yyyy )' / '( hh:mm:ss )'; ERROR 60A (20,11,
highlighted on indicator 21); CTLSCR (21,2). Keys: CF01 Return (22,2), CF02 "Search
Base" (22,30 -- dead, no RPG handler), CF07 Accept Print (22,59).

---

## 3. Functional Specification

### 3.1 Opening the module (with authentication)

The controller retrieves the user profile and calls SGM580 ('SCH', minimum level 1,
'STC651'). Non-'OK' ends the controller silently. On success the screen opens with
blank month, title, remarks and schedule fields, the system date (century-inclusive),
time, centre title and footer.

### 3.2 Setting the printing month

Mandatory; a real YYYYMM (SGM525); inside the permitted year range (DAT506, utility
message). Future months are accepted -- the current month is computed (CURYM) but never
compared (BR-005).

### 3.3 Setting the title and remarks

Report Title (60 chars, labelled "Report Title / Text") is mandatory (ERR,7). Remark 1
and Remark 2 (20 chars each) are optional, content unchecked. The DSPF declares
reverse/write-protect indicators for the remarks (23/24) that the RPG never sets --
the fields are always editable (BR-007).

### 3.4 Scheduling the run (validated but unused)

Both blank = valid. Otherwise: date must be present, a valid calendar date (IDATE), in
the permitted year range (DAT506), not before today (ERR,3); time must be entered
(ERR,4), 000000-235959 with valid minutes/seconds (ERR,5), and later than now when the
date is today. CAVEAT: the active submission line passes NONE of these values
(BR-009) -- the job always runs immediately.

### 3.5 Submitting (Cmd07 Accept Print)

With all validations passing, XCMDKY = 'KG'; the CLP resolves option 8228 (unused),
stages the character parameters, and submits STC652JQ with PARM(&INNBRC &YYMMC &R1
&R2 &TLC &X1): user number, month, remark 1, remark 2, title, and a blank 20-char
parameter. No job queue, no job name, no confirmation.

### 3.6 Returning (Cmd01)

XCMDKY = 'KA'; the CLP ends without submitting. No work files exist to clean up.

---

## 4. Logical Application Structure

```
STC651CL (controller, OPM CL)
 |-- RTVUSRPRF + CALL SGM580   (auth gate: SCH min level 1)
 |-- CALL STC651 (selection screen)
 |    |-- MENUCTL (OPEN/CHAIN 1/CLOSE at start)
 |    |-- GMBSE (F-spec only - never accessed)
 |    +-- CALL DATE10 x2 / DATGET / DATCHG x2 / DAT505 / IDATE / DAT506 x2 /
 |         SGM525 / DAT507 x2   (date validation and formatting)
 |-- MENU16 (option 8228 -> &JOBQ, UNUSED by active line)
 |-- (commented: scheduled SBMJOB / immediate SBMJOB / MSGJOBQ / direct CALL)
 +-- SBMJOB  CALL PGM(STC652JQ) PARM(&INNBRC &YYMMC &R1 &R2 &TLC &X1)  (active)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option runs STC651CL; SGM580 authenticates ('SCH', min level 1).
2. Auth failure -> controller ends. Auth OK -> STC651 opens SCRN1.
3. On every screen return the month, title and schedule are re-validated.
4. Cmd07 with clean validation: CLP resolves option 8228 (result unused), submits
   STC652JQ immediately (no schedule, no job queue, no job name), no confirmation;
   ends.
5. Cmd01: CLP ends without submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Active Teacher Listing] --> B[Controller: SGM580 auth check SCH min level 1]
    B --> C{Auth OK?}
    C -->|No| D[End - screen never opens]
    C -->|Yes| E[Open selection screen SCRN1]
    E --> F{Which key?}
    F -->|Cmd01 Return| G[End - nothing submitted]
    F -->|Cmd07 Accept Print| H{Month, title, schedule valid?}
    H -->|Month blank| I[Error: Printing Year/Month must not be blank]
    H -->|Month not YYYYMM| J[Error: Year/Month must be in YYYYMM format]
    H -->|Year out of range| K[Error from date range utility]
    H -->|Title blank| L[Error: Report Title must not be blank]
    H -->|Schedule invalid| M[Error on run at date/time]
    I --> E
    J --> E
    K --> E
    L --> E
    M --> E
    H -->|Yes| N[Submit STC652JQ background job immediately]
    N --> O[No confirmation shown; no job queue named]
    O --> P[End; user session continues]
```

Note: the "Schedule Report" fields affect validation only; the job is always
submitted immediately (BR-009).

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Continue vs abort (entry) | SGM580 &CANCOD | 'OK' -> open screen; otherwise -> ENDPGM |
| Submit vs return | &KEY1 after STC651 | 'KA' -> ENDPGM; 'KG' -> submit job |
| Month blank | YYMM = 0 | ERR,1, ind 21 (reverse + write-protect month), stay |
| Month valid | SGM525 | Invalid -> ERR,6; DAT506 failure -> utility message, stay |
| Title blank | TL = blanks | ERR,7, ind 22 (reverse + write-protect title), stay |
| Schedule both blank | XXRUND = 0 AND XRUNTM = 0 | SKIP (valid -- immediate run) |
| Schedule date rules | IDATE / DAT506 / compare with today | ERR,2 / utility message / ERR,3, ind 25 |
| Schedule time rules | range, minutes, seconds, vs now (today) | ERR,4 / ERR,5, ind 26 |
| Job queue | MENU16 option 8228 -> &JOBQ | Resolved but UNUSED by the active SBMJOB (default queue) |
| Immediate vs scheduled | (commented-out IF on &XRUNDT/&XRUNTM) | Not active -- always immediate on staged source |

---

## 7. State Transitions

| State | Entered By | Exit To |
|---|---|---|
| Auth | Controller start | Screen (OK) / Ended (not OK) |
| Selecting | Screen open | Validating (any return) |
| Validating | EXFMT return | Selecting (error) / Ended (Cmd01) / Submitted (Cmd07 clean) |
| Submitted | Cmd07 accepted | Ended (job queued, no confirmation) |

No persisted state machine; no per-session data.

---

## 8. Business Rules

Full list embedded from the Business Rules Wiki (STC651-Business-Rules-Wiki.md):

- **BR-001 Entry is gated by a School User authentication check.** RTVUSRPRF + SGM580
  ('SCH', min level 1, 'STC651'); CANCOD not 'OK' ends the controller before the
  screen opens; the user number is later passed to the report. (STC651CL.CLP lines
  39-42)
- **BR-002 The printing Year/Month is mandatory.** Zero -> "Printing Year / Month must
  not be blank !". (STC651.RPG lines 97-101)
- **BR-003 The printing Year/Month must be a real YYYYMM value.** Candidate date
  (day 01) tested by SGM525; invalid -> "Year/Month must be in YYYYMM format." (lines
  101-124)
- **BR-004 The printing Year/Month must be inside the permitted year range.** DAT506;
  failure shows the utility message. (lines 126-134)
- **BR-005 Future printing months are accepted (no "not in future" check exists).**
  CURYM computed (line 80) but never compared. (lines 78-80)
- **BR-006 The Report Title is mandatory.** Blank -> "Report Title must not be blank
  !" (ind 22). (lines 137-141)
- **BR-007 Remarks 1 and 2 are optional free text.** 20 chars each, no content check,
  passed to the job; DSPF indicators 23/24 never set in the RPG. (DSPF lines 57-62;
  CLP lines 89-90)
- **BR-008 The optional Run At Date/Time must be complete, valid and not in the
  past.** Both blank or both set; date valid (IDATE), in range (DAT506), not before
  today (ERR,3); time 000000-235959 with valid minutes/seconds, later than now when
  today (ERR,4/ERR,5). (lines 145-250)
- **BR-009 DEFECT/quirk -- the accepted schedule and job queue are never used.**
  Active line SBMJOB CALL PGM(STC652JQ) PARM(&INNBRC &YYMMC &R1 &R2 &TLC &X1): no
  run date/time (scheduled path commented, lines 73-77), no JOBQ (option 8228 resolved
  at 55-60, unused), no JOB() name, no confirmation (MSGJOBQ commented, line 84),
  plus a sixth always-blank parameter (&X1, line 17). The "Schedule Report" feature is
  dead; the job runs immediately on the default queue. Live behaviour in these
  respects "Unable to determine from source code." (CLP lines 17, 55-60, 73-87, 89-90)
- **BR-010 The listing runs as a background batch job produced by STC652JQ.**
  Parameters in order: user number (5C), month (6C), Remark 1 (20), Remark 2 (20),
  Report Title (60), blank 20C. STC652JQ not staged. (CLP lines 89-90)
- **BR-011 Returning does not submit anything.** Cmd01 -> 'KA' -> ENDPGM; no work
  files to clean up. (RPG lines 90-93; CLP line 51)
- **BR-012 Cmd02 "Search Base" is a dead key.** DSPF defines CF02 and the label
  (template leftover); the RPG has no Cmd02 handler and the screen has no base field.
  (DSPF lines 11, 37)
- **BR-013 File GMBSE is declared but never used.** F-spec `*GMBSE` (keyed) with no
  chain/read anywhere; no staged definition. Purpose "Unable to determine from source
  code." (RPG line 8)

---

## 9. User Stories

Full list embedded from STC651-User-Stories.md:

**Epic 1: Entry and Selection**

- **US-001 Be authenticated as a School User before the screen opens.** As a School
  User, I want my authority checked on entry. Acceptance: RTVUSRPRF + SGM580 ('SCH',
  min level 1, 'STC651'); non-'OK' ends silently; user number passed to the report
  job.
- **US-002 Open the Active Teacher Listing selection screen.** As a School User, I
  want to open the screen. Acceptance: title "Teacher Listing Printing"; header date
  and time; fields Printing Yr/Mth, Report Title, Remark 1, Remark 2, Run At
  Date/Time under "Schedule Report" with format hints; error line; Cmd01/Cmd02/Cmd07
  labelled (Cmd02 does nothing -- Known Gaps).
- **US-003 Set the printing month, report title, remarks and an optional schedule.**
  As a School User, I want to define the month, header text and optional schedule.
  Acceptance: month mandatory/real/in-range; FUTURE MONTHS ACCEPTED (no check); title
  mandatory; remarks optional; schedule consistency rules; CAVEAT: schedule not
  passed to the job (staged source).

**Epic 2: Submit and Return**

- **US-004 Submit the active teacher listing as a background batch job.** As a School
  User, I want Accept Print to submit a background job. Acceptance: STC652JQ receives
  user number, month, R1, R2, title, blank 6th parameter; immediate (no SCDDATE, no
  JOBQ, no JOB name); no confirmation on the staged active path.
- **US-005 Return without submitting.** As a School User, I want Return to abandon the
  request. Acceptance: no job submitted; nothing to clean up.

---

## 10. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | User (entry) | Registered School User, group 'SCH', min level 1 | Controller ends silently; screen never opens |
| V-002 | Printing Yr/Mth (Cmd07) | Not blank | "Printing Year / Month must not be blank !" |
| V-003 | Printing Yr/Mth (Cmd07) | Real calendar month | "Year/Month must be in YYYYMM format." |
| V-004 | Printing Yr/Mth (Cmd07) | Permitted year range | Message from date range utility |
| V-005 | Printing Yr/Mth (Cmd07) | Future months allowed (no check exists) | -- (no error; BR-005) |
| V-006 | Report Title (Cmd07) | Not blank | "Report Title must not be blank !" |
| V-007 | Run at date (Cmd07, time entered) | Date present | "Invalid Run at Date entered." |
| V-008 | Run at date (Cmd07, entered) | Valid calendar date; permitted year range | "Invalid Run at Date entered." / utility message |
| V-009 | Run at date (Cmd07, entered) | Not before current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at time (Cmd07, date entered) | Entered; 000000-235959; valid minutes/seconds; if today, later than now | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Representation | Purpose |
|---|---|---|
| Printing month | 6N PLIST field (out as 6A) | Report period |
| Report Title | 60A PLIST field | Printed header text of the listing |
| Remarks 1/2 | 20A PLIST fields | Optional printed header text |
| Requesting user | &INNBR / &INNBRC | Identity parameter for the report |
| Schedule request | XXRUND/XRUNTM (validated, unused) | Intended run time (dead on staged source) |
| Job queue reference | MENU16 option 8228 (&CTLQAL) | Resolved but unused (BR-009) |
| Batch job | STC652JQ (unnamed on staged source) | The actual listing (not staged) |

---

## 12. Database Analysis

### 12.1 MENUCTL (System Control)

OPEN, CHAIN 1, CLOSE at start (RPG lines 39-41). Header title (CTLCTR) and footer
(CTLSCR). Not updated. Available (CTLSRC).

### 12.2 GMBSE (Base Reference -- declared, unused)

F-spec `*GMBSE` (IF E K, line 8). Never chained or read by any C-spec. No staged file
definition; contents and purpose "Unable to determine from source code."

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"
    USER_SESSION ||--o{ TEACHER_RECORD : "the month scope of the background listing (produced by STC652JQ, not staged)"
    BASE_REFERENCE ||--o{ TEACHER_RECORD : "declared restriction - never used by this module (purpose undetermined)"

    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        n user_number
        n access_level
        n printing_year_month
        a report_title
        a remark_1
        a remark_2
    }
    TEACHER_RECORD {
        n teacher_number PK
        a teacher_name
    }
    BASE_REFERENCE {
        a purpose_undetermined
    }
```

---

## 13. Data Flow

1. RTVUSRPRF -> SGM580 -> entry gate decision; user number kept for the job.
2. MENUCTL (chain 1) -> screen header.
3. DATE10/DATGET/DATCHG/DAT507 -> header date, century, current month (CURYM unused).
4. User input (YYMM, TL, R1, R2, XXRUND, XRUNTM) -> SGM525/DAT506/IDATE/DAT505/
   DATCHG/QTIME -> validation.
5. &INNBRC, &YYMMC, &R1, &R2, &TLC, &X1 -> SBMJOB -> STC652JQ (background job).
6. MENU16 option 8228 -> &JOBQ (UNUSED by the active submission line).

---

## 14. User Interface Analysis

Screen SCRN1 (Teacher Listing Printing):

| Area | Content | Business Meaning |
|---|---|---|
| Header | 'STC651', centre title, Date (dd/mm/yyyy century-inclusive), Time, footer | Standard system header |
| Title rows 2-3 | "Teacher Listing Printing -" | Screen identity |
| Printing Yr/Mth field | 6-digit YYYYMM (Z display), row 5 | Mandatory report period; write-protected while an error is shown |
| Report Title / Text field | 60 chars, row 8 | Mandatory printed header |
| Remark 1 / Remark 2 fields | 20 chars each, rows 11/13 | Optional printed header text |
| Schedule Report section | Run At Date (dd/mm/yyyy) + Run At Time (hh:mm:ss), rows 16/17 | Optional schedule -- validated but not passed to the job (BR-009) |
| Error line | 60-char, highlighted on indicator 21 | Validation feedback |
| Cmd01 | Return | End without submitting |
| Cmd02 | Search Base | DEAD KEY -- no handler, no base field (BR-012) |
| Cmd07 | Accept Print | Validate, submit STC652JQ background job |

---

## 15. Reports

The report produced by this request (Active Teacher Listing, program STC652JQ) is not
staged. Its layout, the files it reads, the meaning of its 6th parameter, and its
printer destination (the default job queue on the staged source) are "Unable to
determine from source code." This module itself produces no output at all (the
confirmation message is commented out).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC651CL | School User authority check ('SCH', min level 1) | Available |
| MENU16 | STC651CL | Option 8228 -> &JOBQ (unused by active line) | Available (CTLSRC) |
| STC652JQ | STC651CL (batch) | The report program | Not found |
| MSGJOBQ | STC651CL | Confirmation (COMMENTED OUT -- not called on active path) | Available (CTLSRC) |
| DATE10 | STC651 | System date with century (x2) | Available (CTLSRC) |
| DATGET | STC651 | System date (6-digit) | Available (CTLSRC) |
| DATCHG | STC651 | SYS->YMD conversion with century (x2) | Available (CTLSRC) |
| DAT505 | STC651 | Run-date century handling | Available (CTLSRC) |
| IDATE | STC651 | Calendar date validity test | Available (CTLSRC) |
| DAT506 | STC651 | Year range check (month and run date) | Available (CTLSRC) |
| SGM525 | STC651 | Date validity test (printing month) | Available |
| DAT507 | STC651 | DMY/YMD conversion (x2) | Available (CTLSRC) |

### 16.2 Display Files

| File | Used By | Note |
|---|---|---|
| STC651FM | STC651 | The only display file; 1 record format (SCRN1) |

---

## 17. Error Handling

- Seven messages in a compile-time ERR table (15 positions, 60 chars; 8 unused).
  Messages go to the on-screen ERROR field (highlighted by indicator 21); indicators
  21/22/25/26 additionally reverse-display and write-protect the offending field so it
  must be corrected before re-accepting. DAT506 failures display the utility's own
  message text instead of an ERR-table entry. No message file or escape handler.
- Auth failure is silent (controller ends; user returns to the menu).
- No user feedback at all on the active job submission path (no MSGJOBQ).

| ID | Message | Trigger |
|---|---|---|
| ERR,1 | Printing Year / Month must not be blank ! | Zero month on return |
| ERR,2 | Invalid Run at Date entered. | Time without date; date fails IDATE |
| ERR,3 | Run at Date cannot be before Current Date. | Run date earlier than today |
| ERR,4 | Run at Time can only be 0 if the Run at Date is blank. | Date entered, time zero |
| ERR,5 | Invalid Run at Time entered. | Time out of range / invalid / too early today |
| ERR,6 | Year/Month must be in YYYYMM format. | Month not a real calendar month |
| ERR,7 | Report Title must not be blank ! | Blank title on return |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called by STC651CL: user group 'SCH', minimum level 1, program name 'STC651'. CANCOD not 'OK' -> ENDPGM before the screen opens |
| Access level | 1 (declared as &MINLVL VALUE(1) in the CLP) |
| User identity in report | Authenticated user number (&INNBR) passed as first job parameter |
| Data isolation | Not applicable -- no per-user work files |
| Sensitive data | The listing is produced by STC652JQ; its own security "Unable to determine from source code" |
| Job placement risk | Active SBMJOB names no job queue (BR-009); report runs on the submitting job's default queue |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Teacher reporting menu] --> CLP[STC651CL]
    CLP --> SGM580[SGM580 auth check]
    CLP --> STC651[STC651]
    STC651 --> DATE10[DATE10]
    STC651 --> DATGET[DATGET]
    STC651 --> DATCHG[DATCHG]
    STC651 --> DAT505[DAT505]
    STC651 --> IDATE[IDATE]
    STC651 --> DAT506[DAT506]
    STC651 --> SGM525[SGM525]
    STC651 --> DAT507[DAT507]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB]
    SBM --> STC652JQ[STC652JQ]
```

MSGJOBQ appears only in commented-out code and is not part of the active hierarchy.

| Caller | Callee | Purpose |
|---|---|---|
| STC651CL | SGM580 | Auth gate |
| STC651CL | STC651 | Selection screen |
| STC651CL | MENU16 | Option 8228 (unused) |
| STC651CL | SBMJOB -> STC652JQ | Background listing |
| STC651 | DATE10, DATGET, DATCHG, DAT505, IDATE, DAT506, SGM525, DAT507 | Date validation/formatting |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC651CL[STC651CL] --> STC651[STC651]
    STC651 --> STC651FM[STC651FM]
    STC651 --> MENUCTL[MENUCTL]
    STC651 -. GMBSE never used .-> GMBSE[GMBSE]
    STC651CL --> SGM580[SGM580]
    STC651CL --> MENU16[MENU16]
    STC651CL --> STC652JQ[STC652JQ]
```

---

## 21. Logical Architecture

- **Presentation:** one green-screen display file (STC651FM) driven by one RPG
  program; no sub-screens (the Cmd02 key is dead).
- **Processing layer:** OPM CL controller (auth + submission) + OPM RPG screen program
  (271 lines, month/title/schedule validation).
- **Data layer:** one reference file (MENUCTL, read once); one declared-but-unused
  file (GMBSE); no work files.
- **Batch layer:** STC652JQ receives six parameters; job queue and name uncontrolled
  on the staged source.

---

## 22. Diagram Index

| Figure | Name | Section | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.3 | diagrams/fig4_erd.jpg |

All figures: to be rendered separately from the mermaid blocks in this document.

---

## 23. Technical Observations

### 23.1 Code Complexity

Low-to-moderate. Single screen loop; the schedule validation block (lines 145-250) is
the longest. Complexity risk is not in the screen but in the half-dead submission
block in the CLP (section 23.4).

### 23.2 Notable Patterns

- SGM580 auth gate in the CLP (shared with STC597; absent in STC591/STC626/STC595).
- Job queue option 8228 (shared with STC597; siblings use 9322) -- resolved but
  unused on the active path here.
- Parameter-only selection (no work files) -- cleanest submission pattern in the
  family.
- MENUCTL opened/chained/closed in the start-up section.
- Per-field error indicators (21 month, 22 title, 25 date, 26 time) coupling the
  error line with reverse display + write-protect.
- The request carries the requesting user number as a report parameter (unlike the
  other modules in the batch).

### 23.3 Missing Documentation

- STC652JQ (the report) has no staged source -- layout, files read, printer, and the
  meaning of the 6th parameter cannot be documented.
- GMBSE has no staged definition; key and fields unknown.
- The menu path/option number leading to STC651CL is not confirmed from staged source.

### 23.4 Commented-out / removed code

- **CLP lines 73-87 -- the critical block:**
  - Lines 73-77: scheduled SBMJOB (IF &XRUNDT *NE 0 *AND &XRUNTM *NE 0 ...
    JOB(STC652JQ) JOBQ(&JOBQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)) commented out.
  - Lines 80-82: immediate SBMJOB variant (JOB(STC652JQ) JOBQ(&JOBQ)) commented out.
  - Line 84: MSGJOBQ 'STC652JQ' confirmation commented out.
  - Lines 86-87: direct CALL PGM(STC652JQ) commented out.
  - Active line 89-90 instead: SBMJOB with PARM(&INNBRC &YYMMC &R1 &R2 &TLC &X1) --
    note the DIFFERENT parameter order from the commented variants (title 5th, not
    3rd) and the extra 6th parameter.
- **&X1** (line 17, 20C) declared and appended but never assigned -- always blank.
- **CURYM** (RPG line 80) computed, never used -- the future-month check simply does
  not exist.
- **DSPF indicators 23/24** (remark fields) declared with reverse/write-protect but
  never set in the RPG.
- **Cmd02 / CF02** (DSPF lines 11, 37) has no RPG handler -- template leftover from
  the STC597 family.
- **GMBSE F-spec** (RPG line 8) never used.
- **DSPF PRINT keyword** (line 5) with no printer O-spec in the RPG (legacy).
- DSPF change-stamp comment (20040826 TEECH) from the original build.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read (chain 1) | Available (CTLSRC) |
| GMBSE | Declared, never accessed | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) -- call commented out, not used on active path |
| STC652JQ | Not found |
| DATE10 | Available (CTLSRC) |
| DATGET | Available (CTLSRC) |
| DATCHG | Available (CTLSRC) |
| DAT505 | Available (CTLSRC) |
| IDATE | Available (CTLSRC) |
| DAT506 | Available (CTLSRC) |
| SGM525 | Available |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC651FM | Available |

### A.4 Printer Files

None used by this module (report printing is inside STC652JQ -- Not found).

### A.5 Summary

| Category | Total | Available | Not found |
|---|---|---|---|
| Database files | 2 | 1 | 1 (GMBSE) |
| Programs | 12 | 11 | 1 (STC652JQ) |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC651CL.CLP | 97 | 01_SOURCE_FILE\STC651_Active_Teacher_Listing\STC651CL.CLP |
| STC651.RPG | 271 | 01_SOURCE_FILE\STC651_Active_Teacher_Listing\STC651.RPG |
| STC651FM.DSPF | 80 | 01_SOURCE_FILE\STC651_Active_Teacher_Listing\STC651FM.DSPF |

Full text is in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| v2 (Business View) | December 2026 | Built per S301_S350_DOC_BUILD_INSTRUCTIONS.md batch standard |

---

## Appendix D: Program Call Matrix

### STC651CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | Available |
| STC651 | Selection screen | 01_SOURCE_FILE\STC651_Active_Teacher_Listing\ |
| MENU16 | Option 8228 (unused) | CTLSRC |
| MSGJOBQ | Confirmation (COMMENTED OUT) | CTLSRC |
| (SBMJOB) STC652JQ | Background listing | Not found |

### STC651.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | System date w/ century (x2) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10 |
| DATGET | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DATCHG | Format conversion (x2) | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg |
| DAT505 | Century handling | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Calendar test | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DAT506 | Year range (x2) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| SGM525 | Date validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT507 | Date conversion (x2) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507 |

---

*End of STC651 Complete Functional Specification (Business View v2.0)*
*Traced to local source: STC651.RPG, STC651CL.CLP, STC651FM.DSPF (staged folder STC651_Active_Teacher_Listing)*
*Document standard: Business View v2 | December 2026*

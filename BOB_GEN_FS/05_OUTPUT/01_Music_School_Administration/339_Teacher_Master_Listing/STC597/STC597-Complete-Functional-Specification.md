# STC597 -- Teacher Master Listing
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

The Teacher Master Listing module (STC597) lets an authorised School User request a
printed master listing of the teachers attached to a chosen course base. The module is
the minimal report selector in the S336-S340 batch: ONE screen, ONE input (Teachers
Base, 3 digits, mandatory), no month, no schedule. The controller authenticates the
user with SGM580 (user group 'SCH', minimum level 1, program name 'STC597') BEFORE the
screen opens; on failure it simply ends. On accept the base is validated (not blank;
exists in the course base master SGMBSE), then the controller resolves the job queue
from system option 8228 (not the 9322 used by the sibling report modules) and submits
the report program STC502 as an immediate background job named STC502, followed by a
MSGJOBQ confirmation. The user's session continues immediately.

No work files are created by this module -- the selection travels as a single job
parameter.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC597CL.CLP | 57 | Controller: auth check, option lookup, job submission |
| STC597.RPG | 110 | Selection screen, validation, base search |
| STC597FM.DSPF | 45 | Display file, 1 record format (SCRN1) |

### 1.2 Scope

In scope: everything executed by STC597CL, STC597 and STC597FM. Out of scope: the
batch report program STC502 (not staged) and the course base search program SGM539
(staged, called).

---

## 2. Program Overview

### 2.1 STC597CL.CLP (Controller)

OPM CL program. Sequence:

1. Declare variables: &MINLVL(1), &INNBR(0), &PRGNM('STC597'), &CANCOD(2), &KEY1(2),
   &BASEN(3N), &JOBQ(10), &BASEC(3), plus six MENU16 result variables.
2. RTVUSRPRF RTNUSRPRF(&ASUSR) (line 28).
3. CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM
   &SPELVL) (lines 29-30). If &CANCOD *NE 'OK' -> GOTO END (line 31).
4. CALL STC597 PARM(&BASEN &KEY1) (line 37).
5. If &KEY1 = 'KA' (user returned) -> GOTO END (line 39).
6. CHGVAR &CTLQS 8228; CALL MENU16 (lines 43-46); &JOBQ = &CTLQAL (line 48).
7. &BASEC = &BASEN (line 50); SBMJOB CALL PGM(STC502) PARM(&BASEC) JOB(STC502)
   JOBQ(&JOBQ) (lines 52-53) -- immediate, no SCDDATE/SCDTIME.
8. CALL MSGJOBQ PARM('STC502') (line 55); ENDPGM (line 57).

No DLTOVR anywhere (no files are overridden).

### 2.2 STC597.RPG (Selection Screen)

OPM RPG. F-specs: STC597FM (workstation, CF), SGMBSE (IF E K), MENUCTL (IF E, UC).
PLIST: BASE# (3N, in/out), XCMDKY (2, out).

Start-up: OPEN MENUCTL; CHAIN 1 (99 on miss); CLOSE (lines 28-30). CALL DAT508 for
the century-inclusive date and time (lines 34-36); CALL DAT507 to convert DMY to YMD
(CURDTE); MOVEL current YYYYMM into CURYM (lines 38-48 -- CURYM is computed but never
used, see 23.4).

Screen loop (TAG START, lines 49-102): EXFMT SCRN1; MOVEA '000000' *IN,21 (clears
indicators 21-26); clear the 60-char ERROR field.

- Cmd01 (KA): XCMDKY 'KA'; GOTO END (lines 57-60).
- Cmd02 (KB): clear PASSIN; zero SBSNUM/CATNUM/SCTNUM; CALL SGM539 PARM(BASE# SBSNUM
  CATNUM SCTNUM PASSIN); MOVEL PASSIN SGBSNM (8-char echo); CHAIN SGMBSE by BASE#
  (97 miss); GOTO START (lines 62-77).
- Blank check: BASE# IFEQ 0 -> ERR,1; SETON 21; GOTO START (lines 81-85).
- Existence: CHAIN SGMBSE by BASE# (98 miss) -> blank SGBSNM, ERR,2, SETON 21, GOTO
  START (lines 87-93).
- Cmd07 (NKG): XCMDKY 'KG' (lines 96-98); SETON LR; RETRN (lines 100-102).

ERR table: 15 positions x 60 chars; positions 1-2 used (lines 104-109).

### 2.3 STC597FM.DSPF (Display File)

1 record format: SCRN1 (DSPSIZ 24x80, CHGINPDFT CS, PRINT keyword -- legacy, see
23.4). Fields: program ID 'STC597' (1,2); CTLCTR (1,18 reverse); 'Date.:' + SCDATE
8Y0 dd/mm/yyyy (1,63/1,70); title "Teacher Master Listing Printing" (rows 2-3, 18,
reverse); 'Time.:' + TIME (2,63/2,70); 'Teachers Base.....:' (9,21); BASE# 3Y0 input
(9,41, Z edit; indicator 21 -> reverse + write-protect); SGBSNM 8A echo (9,45 pink);
ERROR 60A (20,11, highlighted when indicator 21); CTLSCR (21,2). Command keys:
CF01/Cmd01 Return (22,2), CF02 Search Base (22,30), CF07 Accept Print (22,59).
Indicator 21 drives the error line, the base field reverse and its write-protect.

---

## 3. Functional Specification

### 3.1 Opening the module (with authentication)

The controller retrieves the user profile and calls SGM580 (user group 'SCH', minimum
level 1, program name 'STC597'). If the check does not return 'OK' the controller
ends silently -- the screen never opens. On success the screen displays with a blank
Teachers Base field, the short-name echo area, the system date (century-inclusive),
time, centre title and footer.

### 3.2 Choosing the Teachers Base

- Direct entry: type a 3-digit base number.
- Cmd02 (Search Base): opens the course base search SGM539 (sub-base/category/
  sub-category parameters zeroed before the call); the returned base number fills the
  field and the 8-character short name is echoed in pink beside it.
- Validation (on every screen return): zero -> "Teachers Base must not be blank !";
  not found in SGMBSE -> "Teachers Base not exist, please check !" and the echo is
  cleared.
- Only the 3-digit base number leaves the module; search sub-levels are display-only.

### 3.3 Submitting (Cmd07 Accept Print)

With a valid base, XCMDKY = 'KG'; the CLP resolves the job queue from option 8228
(via MENU16), converts the base to a 3-character value, submits STC502 as job STC502
immediately (no scheduling exists), shows the MSGJOBQ confirmation (key 'STC502'),
and ends.

### 3.4 Returning (Cmd01)

XCMDKY = 'KA'; the CLP ends without submitting. No work files exist to clean up.

---

## 4. Logical Application Structure

```
STC597CL (controller, OPM CL)
 |-- RTVUSRPRF + CALL SGM580   (auth gate: SCH min level 1)
 |-- CALL STC597 (selection screen)
 |    |-- SGMBSE (chain: base validation + search echo)
 |    |-- MENUCTL (OPEN/CHAIN 1/CLOSE at start)
 |    |-- CALL SGM539 (Cmd02 course base search)
 |    +-- CALL DAT508 / DAT507  (header date/time)
 |-- MENU16 (option 8228 -> job queue)
 |-- SBMJOB  CALL PGM(STC502) PARM(&BASEC) JOB(STC502)
 +-- MSGJOBQ 'STC502'
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option runs STC597CL; SGM580 authenticates ('SCH', min level 1).
2. Auth failure -> controller ends. Auth OK -> STC597 opens SCRN1.
3. Cmd02 opens the course base search; the returned base is echoed and re-validated.
4. On every screen return the base is validated (not blank; exists in SGMBSE).
5. Cmd07 with a valid base: CLP resolves the job queue (option 8228 via MENU16),
   submits STC502 immediately as job STC502, shows the confirmation, ends.
6. Cmd01: CLP ends without submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Teacher Master Listing] --> B[Controller: SGM580 auth check SCH min level 1]
    B --> C{Auth OK?}
    C -->|No| D[End - screen never opens]
    C -->|Yes| E[Open selection screen SCRN1]
    E --> F{Which key?}
    F -->|Cmd01 Return| G[End - nothing submitted]
    F -->|Cmd02 Search Base| H[Course base search SGM539]
    H --> I[Base number and short name echoed]
    I --> E
    F -->|Cmd07 Accept Print| J{Base valid?}
    J -->|Blank| K[Error: Teachers Base must not be blank]
    J -->|Not in course base master| L[Error: Teachers Base not exist]
    K --> E
    L --> E
    J -->|Yes| M[Resolve job queue from option 8228 via MENU16]
    M --> N[Submit STC502 job STC502 immediately]
    N --> O[Show job queue confirmation message]
    O --> P[End; user session continues]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Continue vs abort (entry) | SGM580 &CANCOD | 'OK' -> open screen; otherwise -> ENDPGM |
| Submit vs return | &KEY1 after STC597 | 'KA' -> ENDPGM; 'KG' -> submit job |
| Base blank | BASE# = 0 on screen return | ERR,1, indicator 21 (reverse + write-protect), stay |
| Base exists | CHAIN SGMBSE | Hit -> proceed; miss -> ERR,2, echo cleared, stay |
| Job queue | MENU16 option 8228 | &CTLQAL -> &JOBQ for SBMJOB |
| Search echo | SGM539 returns PASSIN | MOVEL PASSIN -> SGBSNM (display only) |

---

## 7. State Transitions

| State | Entered By | Exit To |
|---|---|---|
| Auth | Controller start | Screen (OK) / Ended (not OK) |
| Selecting | Screen open | Validating (any return) |
| Validating | EXFMT return | Selecting (error) / Ended (Cmd01) / Submitted (Cmd07 clean) |
| Submitted | Cmd07 accepted | Ended (job queued, confirmation shown) |

No persisted state machine; no per-session data.

---

## 8. Business Rules

Full list embedded from the Business Rules Wiki (STC597-Business-Rules-Wiki.md):

- **BR-001 Entry is gated by a School User authentication check.** STC597CL runs
  RTVUSRPRF and calls SGM580 with user group 'SCH', minimum level 1, program name
  'STC597'; CANCOD not 'OK' ends the controller before the screen opens. (STC597CL.CLP
  lines 28-31)
- **BR-002 The Teachers Base is mandatory.** Zero on accept -> "Teachers Base must not
  be blank !". (STC597.RPG lines 81-85)
- **BR-003 The Teachers Base must exist in the course base master.** CHAIN SGMBSE;
  miss -> "Teachers Base not exist, please check !" and the echo is cleared.
  (STC597.RPG lines 87-93)
- **BR-004 Cmd02 opens the course base search.** SGM539 called with zeroed sub-base /
  category / sub-category; base number and 8-char short name echoed; base re-validated
  afterwards. Only the base number is passed to the report. (STC597.RPG lines 62-77)
- **BR-005 The listing runs as a background batch job produced by STC502.** MENU16
  option 8228 -> job queue; SBMJOB CALL PGM(STC502) PARM(&BASEC) JOB(STC502); MSGJOBQ
  'STC502'. No scheduling (always immediate). (STC597CL.CLP lines 43-55)
- **BR-006 Returning does not submit anything.** Cmd01 -> 'KA' -> ENDPGM; no work
  files exist to clean up. (STC597.RPG lines 57-60; STC597CL.CLP line 39)

---

## 9. User Stories

Full list embedded from STC597-User-Stories.md:

**Epic 1: Entry and Selection**

- **US-001 Be authenticated as a School User before the screen opens.** As a School
  User, I want my authority checked on entry, so that only people with the required
  access level can request teacher listings. Acceptance: RTVUSRPRF + SGM580 ('SCH',
  min level 1, PRGNM 'STC597'); non-'OK' ends the controller silently; screen opens
  only on 'OK'.
- **US-002 Open the Teacher Master Listing selection screen.** As a School User, I
  want to open the screen, so that I can choose the base. Acceptance: title "Teacher
  Master Listing Printing"; program ID, century-inclusive date, time, centre title,
  footer; one input (Teachers Base, 3 digits); 8-char short-name echo; 60-char error
  line; Cmd01/Cmd02/Cmd07 as labelled.
- **US-003 Choose the Teachers Base, by typing or by search.** As a School User, I
  want to enter or search the base, so that I can list any base's teachers. Acceptance:
  direct entry; Cmd02 SGM539 echo; unknown base -> "Teachers Base not exist, please
  check !"; only the base number carries forward.

**Epic 2: Submit and Return**

- **US-004 Submit the teacher master listing as a background batch job.** As a School
  User, I want Accept Print to submit a background job, so that I am not kept waiting.
  Acceptance: blank -> ERR,1; unknown -> ERR,2; job queue from option 8228; STC502
  submitted immediately as job STC502 with the 3-char base; confirmation via MSGJOBQ
  'STC502'; session continues.
- **US-005 Return without submitting.** As a School User, I want Return to abandon the
  request. Acceptance: no job submitted; nothing to clean up.

---

## 10. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | User (entry) | Registered School User, group 'SCH', min level 1 | Controller ends silently; screen never opens |
| V-002 | Teachers Base (Cmd07) | Not blank (zero) | "Teachers Base must not be blank !" |
| V-003 | Teachers Base (Cmd07) | Exists in course base master | "Teachers Base not exist, please check !" |

---

## 11. Business Objects

| Business Object | Representation | Purpose |
|---|---|---|
| Teachers Base | 3N PLIST field (out as 3A) | The report scope |
| Auth result | SGM580 CANCOD (2A) | Entry gate decision |
| Key code | XCMDKY / &KEY1 ('KA'/'KG') | Return vs accept handshake |
| Job queue reference | MENU16 option 8228 (&CTLQAL) | Destination of the report job |
| Batch job | STC502, job name STC502 | The actual listing (not staged) |
| Confirmation message | MSGJOBQ key 'STC502' | User feedback |

---

## 12. Database Analysis

### 12.1 SGMBSE (Course Base Master)

Read (chain by SGBNUM for validation and after the search). Staged (SGMBSE.pf). Fields
used: SGBNUM (key), SGBSNM (echo), SBSNUM/CATNUM/SCTNUM (zeroed search parameters). Not
updated.

### 12.2 MENUCTL (System Control)

OPEN, CHAIN 1, CLOSE at start (lines 28-30). Header title (CTLCTR) and footer (CTLSCR).
Not updated.

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_BASE_MASTER ||--|| USER_SESSION : "the selected base is passed to the report job"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"
    USER_SESSION ||--o{ TEACHER_RECORD : "the base scope of the background listing (produced by STC502, not staged)"

    COURSE_BASE_MASTER {
        n course_base_number PK
        n sub_base_number
        n category_number
        n sub_category_number
        a course_base_short_name
        a course_base_description
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        n user_number
        n access_level
        n selected_base_number
    }
    TEACHER_RECORD {
        n teacher_number PK
        a teacher_name
        n course_base_number FK
    }
```

---

## 13. Data Flow

1. RTVUSRPRF -> SGM580 -> entry gate decision.
2. MENUCTL (chain 1) -> screen header.
3. DAT508/DAT507 -> header date and time.
4. User input (BASE#) -> SGMBSE chain -> validation/echo.
5. SGM539 (Cmd02) -> BASE# + SGBSNM echo.
6. BASE# (as 3A) -> SBMJOB -> STC502 (background job).
7. MENU16 option 8228 -> job queue -> SBMJOB JOBQ; MSGJOBQ 'STC502' -> confirmation.

---

## 14. User Interface Analysis

Screen SCRN1 (Teacher Master Listing Printing):

| Area | Content | Business Meaning |
|---|---|---|
| Header | 'STC597', centre title, Date (dd/mm/yyyy century-inclusive), Time, footer | Standard system header |
| Title rows 2-3 | "Teacher Master Listing Printing" | Screen identity |
| Teachers Base field | 3-digit number (Z display), row 9 | The report scope; write-protected while an error is shown |
| Short-name echo | 8-char pink text beside the field | Result of a Cmd02 search |
| Error line | 60-char, highlighted on indicator 21 | Validation feedback |
| Cmd01 | Return | End without submitting |
| Cmd02 | Search Base | SGM539 course base search |
| Cmd07 | Accept Print | Validate, submit STC502 background job |

---

## 15. Reports

The report produced by this request (Teacher Master Listing by Base, job STC502) is
generated by STC502, which is not staged. Its layout, the files it reads and its
printer destination (the job queue resolved from option 8228) are "Unable to determine
from source code." This module itself produces no output other than the confirmation
message.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC597CL | School User authority check ('SCH', min level 1) | Available |
| STC597 | STC597CL | Selection screen | Available (staged, this module) |
| MENU16 | STC597CL | Option 8228 -> job queue | Available (CTLSRC) |
| MSGJOBQ | STC597CL | Confirmation message | Available (CTLSRC) |
| STC502 | STC597CL (batch) | The report program | Not found |
| DAT508 | STC597 | Screen date with century | Available (CTLSRC) |
| DAT507 | STC597 | DMY -> YMD conversion | Available (CTLSRC) |
| SGM539 | STC597 (Cmd02) | Course base search | Available |

### 16.2 Display Files

| File | Used By | Note |
|---|---|---|
| STC597FM | STC597 | The only display file; 1 record format (SCRN1) |

---

## 17. Error Handling

- Two messages in a compile-time ERR table (15 positions, 60 chars; 13 unused).
  Messages go to the on-screen ERROR field (highlighted) and indicator 21 also
  reverse-displays and write-protects the base field so the user must correct it before
  re-accepting. No message file or escape handler.
- Auth failure is silent (controller ends; user returns to the menu).
- Job submission errors handled by standard SBMJOB completion; no explicit CL error
  handling.

| ID | Message | Trigger |
|---|---|---|
| ERR,1 | Teachers Base must not be blank ! | Zero base on return |
| ERR,2 | Teachers Base not exist, please check ! | Base not in SGMBSE |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called by STC597CL: user group 'SCH', minimum level 1, program name 'STC597'. CANCOD not 'OK' -> ENDPGM before the screen opens |
| Access level | 1 (declared as &MINLVL VALUE(1) in the CLP) |
| Data isolation | Not applicable -- no per-user work files |
| Sensitive data | The listing is produced by STC502; its own security "Unable to determine from source code" |
| PRGNM passed | 'STC597' (the CLP's own name -- no mismatch) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Teacher reporting menu] --> CLP[STC597CL]
    CLP --> SGM580[SGM580 auth check]
    CLP --> STC597[STC597]
    STC597 --> SGM539[SGM539 course base search]
    STC597 --> DAT508[DAT508]
    STC597 --> DAT507[DAT507]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB]
    SBM --> STC502[STC502 job STC502]
    CLP --> MSJ[MSGJOBQ]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC597CL | SGM580 | Auth gate |
| STC597CL | STC597 | Selection screen |
| STC597CL | MENU16 | Option 8228 job queue |
| STC597CL | SBMJOB -> STC502 | Background listing |
| STC597CL | MSGJOBQ | Confirmation |
| STC597 | SGM539 | Base search |
| STC597 | DAT508, DAT507 | Header date/time |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC597CL[STC597CL] --> STC597[STC597]
    STC597 --> STC597FM[STC597FM]
    STC597 --> SGMBSE[SGMBSE]
    STC597 --> MENUCTL[MENUCTL]
    STC597 --> SGM539[SGM539]
    STC597CL --> SGM580[SGM580]
    STC597CL --> MENU16[MENU16]
    STC597CL --> MSGJOBQ[MSGJOBQ]
    STC597CL --> STC502[STC502]
```

---

## 21. Logical Architecture

- **Presentation:** one green-screen display file (STC597FM) driven by one small RPG
  program; the base search sub-screen comes from SGM539.
- **Processing layer:** OPM CL controller (auth + submission) + OPM RPG screen program
  (110 lines, two validations).
- **Data layer:** two read-only reference files; no work files anywhere.
- **Batch layer:** STC502 receives one parameter (base number) on a job queue resolved
  at run time from option 8228.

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

Very low -- the smallest module in the batch (RPG 110 lines, CLP 57 lines). Single
screen loop, two validations, one search call. The only structural complexity is the
CLP auth block.

### 23.2 Notable Patterns

- SGM580 auth gate in the CLP (present here and in STC651; absent in STC591/STC626/
  STC595 of the same batch).
- Different job queue option: 8228 (this module and STC651) vs 9322 (STC591/STC626/
  STC595) -- two option numbers govern where teacher reports go.
- Parameter-only selection (no work files) -- the cleanest submission pattern in the
  family.
- MENUCTL opened/chained/closed in the start-up section rather than left open.
- Indicator 21 couples the error line with reverse display + write-protect on the
  input field.

### 23.3 Missing Documentation

- STC502 (the report) has no staged source -- layout, files read and printer cannot be
  documented.
- The menu path/option number leading to STC597CL is not confirmed from staged source.
- The SGM539 search program is staged (SGM539_Course_Base_Search); its screen rules
  were not analysed for this batch.

### 23.4 Commented-out / residual code

- RPG line 79: comment "Check valid PYYMM" -- a leftover from a template; this module
  has no month field.
- CURYM (current YYYYMM) computed at lines 47-48 but never used.
- CLP: &CTLQDS (60-char option description) returned by MENU16 but unused.
- DSPF line 5 carries the PRINT keyword although no printer O-spec exists in the RPG
  (legacy; printing happens in the background job, not the screen).
- DSPF change-stamp comment (20030314 TEECH) from the original build.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SGMBSE | Read (chain) | Available |
| MENUCTL | Read (chain 1) | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| STC502 | Not found |
| SGM539 | Available |
| DAT508 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC597FM | Available |

### A.4 Printer Files

None used by this module (report printing is inside STC502 -- Not found).

### A.5 Summary

| Category | Total | Available | Not found |
|---|---|---|---|
| Database files | 2 | 2 | 0 |
| Programs | 7 | 6 | 1 (STC502) |
| Display files | 1 | 1 | 0 |
| Printer files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC597CL.CLP | 57 | 01_SOURCE_FILE\STC597_Teacher_Master_Listing\STC597CL.CLP |
| STC597.RPG | 110 | 01_SOURCE_FILE\STC597_Teacher_Master_Listing\STC597.RPG |
| STC597FM.DSPF | 45 | 01_SOURCE_FILE\STC597_Teacher_Master_Listing\STC597FM.DSPF |

Full text is in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| v2 (Business View) | December 2026 | Built per S301_S350_DOC_BUILD_INSTRUCTIONS.md batch standard |

---

## Appendix D: Program Call Matrix

### STC597CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | Available |
| STC597 | Selection screen | 01_SOURCE_FILE\STC597_Teacher_Master_Listing\ |
| MENU16 | Option 8228 job queue | CTLSRC |
| MSGJOBQ | Confirmation | CTLSRC |
| (SBMJOB) STC502 | Background listing | Not found |

### STC597.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date w/ century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507 |
| SGM539 | Course base search | 01_SOURCE_FILE\SGM539_Course_Base_Search\ |

---

*End of STC597 Complete Functional Specification (Business View v2.0)*
*Traced to local source: STC597.RPG, STC597CL.CLP, STC597FM.DSPF (staged folder STC597_Teacher_Master_Listing)*
*Document standard: Business View v2 | December 2026*

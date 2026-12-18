# STC681 -- Teacher General Comments Entry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 Process Flow Diagram | Main process flow | to be rendered separately (mermaid source in this doc) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 Component Dependency Diagram | Component dependencies | to be rendered separately (mermaid source in this doc) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 Program Call Hierarchy | Call hierarchy | to be rendered separately (mermaid source in this doc) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 ERD Diagram | Entity relationship diagram | to be rendered separately (mermaid source in this doc and in STC681-ERD.md) |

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

STC681CL/STC681 is the Teacher General Comments Entry module -- the landing screen of
the Teacher General Comments family -- for the Yamaha Music (Asia) AS/400 School
Administration System. After authentication it lists every general comment held against
one teacher from the shared comment file SGMCOM (comment class 'STCMST', comment type
'1'), showing school, creation date, creator name, and comment text per row. The module
itself is read-only: it drives the shared teacher search (STC501), the comment entry /
amend program (STC682), the comment detail program (STC683), and the print listing
program (STC684CL). It resolves the acting user's default school from SCHUALL1 and
passes that context to the child programs.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC681CL.CLP | CLP | 37 | BIBASSRC/SCSRC | Controller -- SGM580 auth, then CALL STC681 (user number, teacher number 0) |
| STC681.RPG | OPM RPG | 317 | BIBASSRC/SCSRC | Main list/controller program ("SSR from EDU"); staged capture truncated (see 23.4) |
| STC681FM.DSPF | DDS DSPF | 95 | BIBASSRC/SCSRC | Display file (SCRN1 control, SCRN2 subfile row, SCRN3 footer) |

### 1.2 Scope

This document covers all staged source members of the STC681 family and describes the
interfaces of every program it calls. Programs STC682, STC683, STC684CL, DAT508 were
not found in local staging and are marked "Not found" per the batch availability rules;
their internal behaviour is not documented.

---

## 2. Program Overview

### 2.1 STC681CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC681CL |
| Program Type | CL (Control Language) |
| Purpose | Retrieves the IBM i user profile, calls SGM580 ('SCH', MINLVL=1, PRGNM='STC681'), then calls STC681 with the user number and teacher number 0 |
| Auth Check | SGM580; if CANCOD not 'OK', jumps to END (silent exit) |
| Notes | Teacher number parameter is declared VALUE(0) and never assigned -- the module always opens with no teacher selected |

### 2.2 STC681 -- Main RPG Program

| Attribute | Value |
|---|---|
| Program Name | STC681 |
| Program Type | OPM RPG (fixed-format RPG/400) |
| Purpose | List teacher general comments; dispatch to search / entry / detail / print |
| Entry Parameters | INNUMB (user number, 50), TCHNO (teacher number, 80) |
| Subroutines | NEWOPT (reset + reload list), LDSFLE (load subfile rows), RTRNAM (name assembly) |
| Files Accessed | SGMCOM (K, read), MENUCTL, SCHUALL1 (K), STCMST (K), TBLSTR (K), MENUPRL2 (K) |
| External Calls | DAT508, DAT507, STC501, STC684CL, STC682, STC683, SST508 |
| Header Notes | "Teacher General Comment Entry", created Tee Chong Hong 16/06/2008, "SSR from EDU" |

### 2.3 STC681FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC681FM |
| Record Formats | SCRN1 (subfile control, SFLSIZ 14 / SFLPAG 13, screen ID 'STC681'), SCRN2 (subfile row, KEEP), SCRN3 (error + command footer overlay) |
| Screen Title | 'Teacher General Comments Entry' |
| Last Modified | 2008-06-17 by TEECH (TS comment) |

---

## 3. Functional Specification

### 3.1 STC681CL -- Authentication and Launch

RTVUSRPRF; CALL SGM580 ('SCH', profile, MINLVL=1, program 'STC681'); silent exit unless
'OK'; CALL STC681 PARM(user number, teacher number 0).

### 3.2 STC681 -- Startup

Sets the "no teacher" indicator (14) and the search flag (blank) because the incoming
teacher number is zero; builds the comment key parts (class 'STCMST', type '1'); chains
SCHUALL1 for the user's default school; attempts to load the teacher name from STCMST /
SST508; runs NEWOPT (clears the subfile, positions SGMCOM at the key, loads rows);
displays SCRN1/SCRN3.

### 3.3 List Loading (NEWOPT / LDSFLE)

NEWOPT resets the record counters, clears the subfile (indicator 50), sets the SGMCOM
position at class + teacher + type, and calls LDSFLE. LDSFLE reads SGMCOM records in
key order until end-of-records (indicator 55) or 99 iterations; per row it chains TBLSTR
for the school short name (blank if unknown), converts the stored YMD creation date to
DMY via DAT507, copies the comment text, chains MENUPRL2 for the creator name (blank if
unmapped), and writes the SCRN2 row. Indicator 51 marks "no records".

### 3.4 Command Handling (START loop)

| Key | Behaviour |
|---|---|
| Cmd 01 | Exit (set LR, return) |
| Cmd 02 | Re-run NEWOPT (reload list) |
| Cmd 03 | Only with teacher entered: CALL STC501 (teacher search), reload name from STCMST, reload list |
| Cmd 05 | Only with teacher entered: CALL STC684CL (print listing), reload list |
| Cmd 09 | Only with teacher entered: teacher must be non-zero (ERR,1) and exist (ERR,2); CALL STC682 with teacher number, type, default school, user number; reload name and list |
| Enter | Validate teacher (ERR,1/ERR,2); Change flag -> reload; Roll-up -> load next rows; else scan subfile for selections |
| Sel 'I' | CALL STC683 with teacher number, type, default school, user number, raw YMD creation date, search flag; clear selection; update row; redisplay |
| Sel 'X' | Clear selection silently |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Dependencies |
|---|---|---|
| Authentication (STC681CL) | Verify School User; gate entry | SGM580 |
| Context Resolver | Default school; teacher name; search flag | SCHUALL1, STCMST, SST508 |
| List Loader (NEWOPT/LDSFLE) | Key-scoped comment listing | SGMCOM, TBLSTR, MENUPRL2, DAT507 |
| Dispatcher | Route to search / entry / detail / print | STC501, STC682, STC683, STC684CL |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC681CL authenticates via SGM580 (silent exit on failure) and calls STC681.
2. STC681 resolves default school and (empty) teacher context; loads the comment list.
3. The user searches a teacher (Cmd 03); the list reloads for that teacher.
4. The user views a comment detail ('I' -> STC683), adds/amends via Cmd 09 (-> STC682),
   or prints via Cmd 05 (-> STC684CL); the list always reloads afterwards.
5. Cmd 01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option selected] --> B{School user auth min level 1}
    B -- fail --> Z[Silent exit]
    B -- pass --> C[Resolve default school and list context]
    C --> D[List screen, no teacher selected]
    D --> E{User action}
    E -- Cmd 03 --> F[Teacher search via STC501]
    F --> G{Teacher exists}
    G -- no --> H[Show error and redisplay]
    G -- yes --> I[Reload comment list]
    I --> D
    E -- Cmd 05 --> J[Print listing via STC684CL]
    J --> D
    E -- Cmd 09 --> K{Teacher entered and exists}
    K -- no --> H
    K -- yes --> L[Comment entry amend via STC682]
    L --> D
    E -- Select I --> M[Comment detail via STC683]
    M --> D
    E -- Cmd 01 --> Z
```

---

## 6. Decision Logic

### 6.1 Teacher Guard

| Condition | Action |
|---|---|
| Teacher number = 0 on Enter or Cmd 09 | ERR,1 "Teacher Number must not be blank !"; redisplay |
| Teacher number not in STCMST | ERR,2 "Teacher not exist, please check !"; redisplay |
| Cmd 03 / 05 / 09 pressed with indicator 14 on | Key suppressed in footer; guarded in code (no message) |

### 6.2 Row Display Fallbacks

| Condition | Action |
|---|---|
| TBLSTR chain fails for row school | School short name shown blank |
| MENUPRL2 chain fails for creator ID | Creator name shown blank |
| Creation date | Stored YMD converted to DMY for display; raw YMD passed to detail |

### 6.3 Subfile State Indicators

| Indicator | Meaning |
|---|---|
| 50 | Subfile cleared (display suppressed) |
| 51 | No comment records for the key |
| 55 | End of comment records reached while loading |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| List, no teacher | Program start | Waiting for teacher search or commands |
| List, teacher set | Cmd 03 returns | Comments listed; detail/entry/print available |
| Detail popup | Select 'I' | Returns to list (selection cleared) |
| Entry/amend popup | Cmd 09 | Returns to list (reloaded) |
| Print | Cmd 05 | Returns to list (reloaded) |
| Exit | Cmd 01 | Program ends |

---

## 8. Business Rules

(Embedded from STC681-Business-Rules-Wiki.md)

- **BR-001:** School User authentication required (SGM580, area 'SCH', MINLVL=1, silent exit). Source: STC681CL.CLP lines 26-29.
- **BR-002:** Controller always passes teacher number 0; module opens unselected. Source: STC681CL.CLP lines 8, 35.
- **BR-003:** Acting user's default school from SCHUALL1 (user number + 'Y'); zero if not found. Source: STC681.RPG lines 72-74.
- **BR-004:** List strictly scoped to comment class 'STCMST' + teacher + type '1'. Source: STC681.RPG lines 42-56.
- **BR-005:** Row shows school short name (TBLSTR), creation date (YMD->DMY via DAT507), creator name (MENUPRL2), comment text. Source: STC681.RPG lines 270-293.
- **BR-006:** Search flag blank when no teacher, 'Y' otherwise; passed to STC683. Source: STC681.RPG lines 34-40, 211-219.
- **BR-007:** Select 'I' opens STC683 detail with full context; selection cleared on return. Source: STC681.RPG lines 211-223.
- **BR-008:** Select 'X' silently cleared, no action. Source: STC681.RPG lines 225-229.
- **BR-009:** Errors shown on the overlay line do not abort; screen redisplays. Source: STC681.RPG lines 85-86, 133-135.
- **BR-010:** Indicators 50/51/55 control subfile clear/empty/end states. Source: STC681.RPG lines 245-296.

---

## 9. User Stories

(Embedded from STC681-User-Stories.md)

- **US-001 | Secure Access to Teacher General Comments** -- SGM580 gate at level 1; silent exit; default school resolved automatically. Covers BR-001..BR-003.
- **US-002 | See All General Comments for One Teacher** -- strictly scoped list; school/date/creator/text per row; opens unselected; teacher-must-exist errors. Covers BR-004, BR-005, BR-009.
- **US-003 | Read the Full Detail of a Comment** -- 'I' opens STC683 with full context; 'X' is a no-op. Covers BR-006..BR-008.
- **US-004 | Add or Amend a Teacher's General Comment** -- Cmd 09 with teacher guard; STC682 called with school/user context; list reloads. Covers BR-009.
- **US-005 | Print the Teacher's Comment Listing** -- Cmd 05 with teacher guard; STC684CL called; listing content defined inside it (not found). 

---

## 10. Validation Rules

| ID | Rule | Message |
|---|---|---|
| V-001 | Teacher number must not be blank (Enter, Cmd09) | ERR,1 |
| V-002 | Teacher must exist in STCMST | ERR,2 |
| V-003 | Cmd 03/05/09 require teacher entered (indicator 14) | Key suppressed |
| V-004 | SGM580 must return OK at entry | Silent exit |

ERR table has 15 slots; only messages 01-02 appear in the staged capture. Unable to
determine from source code whether further messages exist in the live source.

---

## 11. Business Objects

| Entity | Description | Related File | Related Processing |
|---|---|---|---|
| General Comment | Shared comment record for a teacher | SGMCOM | List, detail dispatch |
| Teacher Master | Teacher register | STCMST | Existence, name |
| School Master | School directory | TBLSTR | Row display |
| School User Level | Acting user context | SCHUALL1 | Default school |
| Comment Creator Mapping | Creator ID to name | MENUPRL2 | Row display |
| System Control | Header text | MENUCTL | Screen header |

---

## 12. Database Analysis

### 12.1 SGMCOM -- Shared Comment File (keyed, read)

Key parts as used: Comment Class ('STCMST'), Teacher Number, Comment Type ('1'). Data
fields used: School Number, Created Date (YMD), Creator ID, Comment Text. Full record
layout not staged; other classes/types are owned by other modules.

### 12.2 STCMST -- Teacher Master

Read for existence and name parts (first/last/other -> SST508 assembly).

### 12.3 TBLSTR / MENUPRL2 / SCHUALL1 / MENUCTL

TBLSTR: school short name per row. MENUPRL2: creator name per row (keyed on creator
ID). SCHUALL1: default school for the acting user. MENUCTL: header text (UC flag).

### 12.4 ERD Diagram

> **Figure 4 -- ERD Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GENERAL_COMMENT {
        char CommentClass
        num TeacherNumber FK
        char CommentType
        num SchoolNumber FK
        num CreatedDate
        char CreatorId FK
        char CommentText
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        char FirstName
        char LastName
        char OtherName
    }
    SCHOOL_MASTER {
        num SchoolNumber PK
        char SchoolShortName
    }
    COMMENT_CREATOR_MAPPING {
        char CreatorId PK
        char CreatorName
    }
    GENERAL_COMMENT }o--|| TEACHER_MASTER : "about"
    GENERAL_COMMENT }o--o| SCHOOL_MASTER : "raised at"
    GENERAL_COMMENT }o--o| COMMENT_CREATOR_MAPPING : "created by"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | User number, teacher 0 | SGM580 (CLP); SCHUALL1 default school; key setup | Context fields |
| List load | Key (class, teacher, type) | SETLL/READE SGMCOM; TBLSTR; DAT507; MENUPRL2 | Subfile rows |
| Search | Teacher number | STC501; STCMST/SST508 name | New list context |
| Detail | Row context incl. raw YMD date | STC683 call | Detail popup |
| Entry/amend | Teacher, type, school, user | STC682 call | Comment written (inside STC682) |
| Print | (none shown) | STC684CL call | Printed listing |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- List / Control (screen ID 'STC681')

Header: system name and title from MENUCTL references, date/time. Teacher Number field
(8Y 0B, edit code Z) with the teacher name shown at the right (40A, blue). Subfile
headers: "School / Name / Date / By / Comment" (rows 6-7). Error line row 21 (red).

### 14.2 SCRN2 -- Subfile Row (KEEP)

Select checkbox ('I'/'X'), school short name (8A, red), creation date (8Y 0, '  /  /  '
edit), creator name (10A, pink), comment text (45A, blue), hidden raw creation date.

### 14.3 SCRN3 -- Footer Overlay

'Cmd 01 = Return', 'I=View Detail', 'Cmd 03 = Teacher Srch', 'Cmd 05 = Print Listing',
'Cmd 09 = Add/Amend Comments'. The 03/05/09 prompts are non-display when indicator 14
is on (no teacher yet). Error message field (60A, red) on row 21.

---

## 15. Reports

No report is produced by STC681 itself. Cmd 05 delegates printing entirely to STC684CL
(not found in staging); its listing content cannot be documented. Unable to determine
from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | STC681CL | School User auth (MINLVL=1) | Available |
| DAT508 | STC681 (startup) | Current date retrieval | Not found |
| DAT507 | STC681 (row load) | YMD -> DMY conversion | Available (CTLSRC) |
| STC501 | STC681 (Cmd03) | Teacher search popup | Available |
| SST508 | STC681 (RTRNAM) | Name assembly | Available |
| STC682 | STC681 (Cmd09) | Comment entry / amend | Not found |
| STC683 | STC681 (Sel I) | Comment detail | Not found |
| STC684CL | STC681 (Cmd05) | Print listing controller | Not found |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC681FM | STC681 | SCRN1/SCRN2/SCRN3 |

---

## 17. Error Handling

Compile-time ERR array: 15 slots x 60 chars. Messages visible in the staged capture:
01 "Teacher Number must not be blank !", 02 "Teacher not exist, please check !". The
staged capture ends inside the table; remaining messages are not visible. Errors are
display-only (error line, indicator 21) and never abort the program.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, area 'SCH', MINLVL=1, PRGNM='STC681'; silent exit on failure |
| Teacher guard | Search/print/add commands suppressed until a teacher number is entered |
| Data scope | Read-only access to SGMCOM scoped to one class/type/teacher |
| No per-row authority check | All comments for the selected teacher are visible to any authorised user |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> STC681CL[STC681CL controller]
    STC681CL --> SGM580[SGM580 auth gate]
    STC681CL --> STC681[STC681 main program]
    STC681 --> DAT508[DAT508 current date]
    STC681 --> DAT507[DAT507 date format]
    STC681 --> STC501[STC501 teacher search]
    STC681 --> SST508[SST508 name assembly]
    STC681 --> STC682[STC682 comment entry amend]
    STC681 --> STC683[STC683 comment detail]
    STC681 --> STC684CL[STC684CL print listing]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC681CL | SGM580 | Authentication | Entry |
| STC681CL | STC681 | Main program | After auth |
| STC681 | DAT508 | Current date | Startup |
| STC681 | DAT507 | Date conversion | Row load |
| STC681 | STC501 | Teacher search | Cmd 03 |
| STC681 | SST508 | Name assembly | RTRNAM |
| STC681 | STC682 | Comment entry/amend | Cmd 09 |
| STC681 | STC683 | Comment detail | Sel I |
| STC681 | STC684CL | Print listing | Cmd 05 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC681CL[STC681CL CLP] --> STC681[STC681 RPG]
    STC681 --> STC681FM[STC681FM DSPF]
    STC681 --> SGMCOM[SGMCOM PF read]
    STC681 --> STCMST[STCMST PF]
    STC681 --> TBLSTR[TBLSTR PF]
    STC681 --> SCHUALL1[SCHUALL1 PF]
    STC681 --> MENUPRL2[MENUPRL2 PF]
    STC681 --> MENUCTL[MENUCTL PF]
    STC681 --> UTILS[SGM580, DAT508, DAT507, STC501, SST508, STC682, STC683, STC684CL]
```

---

## 21. Logical Architecture

Two-tier pattern: STC681CL is a thin controller (auth + call). STC681 is a small OPM RPG
list/dispatcher with three subroutines; it performs no writes. All comment maintenance
lives in STC682; detail in STC683; printing in STC684CL (none staged). Shared utilities
are called dynamically as OPM programs.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| RPG source lines | 317 (staged capture; appears truncated) |
| Subroutines | 3 (NEWOPT, LDSFLE, RTRNAM) |
| External program calls | 8 distinct programs |
| Files accessed | 6 |
| Error messages | 15 slots defined, 2 visible in capture |
| Screen formats | 3 (SCRN1, SCRN2, SCRN3) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Pure dispatcher | STC681 reads and lists only; every mutation is delegated to STC682. |
| Class/type scoping | Comment file reuse across the system via hard-coded class 'STCMST' / type '1'. |
| Indicator 14 as "no teacher" guard | One indicator gates the three action commands and the footer prompts. |
| Raw + display dates | Row stores the hidden YMD value and displays the DMY conversion; both go to the detail program. |
| UC file flag | MENUCTL is opened uninitialized (UC) -- header text optional at runtime. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC682, STC683, STC684CL | Not found in staging or the shared sub-program inventory; marked "Not found". Comment write validation, audit fields, and detail/print behaviour undocumented. |
| DAT508 | Not found; marked "Not found". |
| SGMCOM/STCMST/TBLSTR/SCHUALL1/MENUPRL2 DDS | Not staged locally; field meanings derived from program usage only. |

### 23.4 Commented-out / Removed Code

| Location | Content | Note |
|---|---|---|
| STC681.RPG line 262 | 'C* 1 DO SCRNSZ' | Original page-size loop constant; replaced by a hard-coded 99-iteration bound -- multiple pages can load |
| STC681.RPG line 314 | Comment marker line ('*O*' block start) | Legacy artifact |
| Staged capture end (line 317) | File ends inside the ERR table after message 02; no D-spec section present | Capture truncation; live member should be re-read for the full error table and work-field definitions |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Status |
|---|---|---|
| SGMCOM | Shared comment file (primary, read) | Not staged locally (referenced by source) |
| STCMST | Teacher Master | Not staged locally |
| TBLSTR | School Master | Not staged locally |
| SCHUALL1 | School User Level | Not staged locally |
| MENUPRL2 | Comment Creator Mapping | Not staged locally |
| MENUCTL | System Control | Available (CTLSRC) |

### A.2 Programs

| Program | Role | Status |
|---|---|---|
| STC681CL | Controller | Available |
| STC681 | Main program | Available |
| SGM580 | Auth gate | Available |
| DAT507 | Date format | Available (CTLSRC) |
| STC501 | Teacher search | Available |
| SST508 | Name assembly | Available |
| DAT508 | Current date | Not found |
| STC682 | Comment entry/amend | Not found |
| STC683 | Comment detail | Not found |
| STC684CL | Print listing | Not found |

### A.3 Display Files

| File | Program | Status |
|---|---|---|
| STC681FM | STC681 | Available |

### A.4 Printer Files

None (printing delegated to STC684CL, not staged).

### A.5 Summary

| Category | Available | Not found / not staged | Total |
|---|---|---|---|
| Database Files | 1 | 5 | 6 |
| Programs | 6 | 4 | 10 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC681CL.CLP | CLP | 37 | 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\ |
| STC681.RPG | RPG OPM | 317 (truncated capture) | 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\ |
| STC681FM.DSPF | DDS DSPF | 95 | 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\ |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial generation from local staged sources (Business View v2, md only, diagrams as mermaid placeholders) |

---

## Appendix D: Program Call Matrix

### D.1 STC681CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'STC681', &CANCOD, &STRNUM, &SPELVL | School User authentication |
| 2 | STC681 | &INNBR, &TCHNO(0) | Main program |

### D.2 STC681 (8 distinct callees)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Startup | DAT508 | SCDATE | Current date |
| Row load | DAT507 | SGMCDT, 'YMD', 'DMY', OTDATE | Date conversion |
| Cmd 03 | STC501 | TCHNOX | Teacher search |
| RTRNAM | SST508 | STFNAM, STLNAM, STONAM, TNAME | Name assembly |
| Cmd 09 | STC682 | TCHNO, STYPE, DFSTR, INNUMB | Comment entry/amend |
| Sel I | STC683 | TCHNO, STYPE, DFSTR, INNUMB, CREDTX, ACCFLG | Comment detail |
| Cmd 05 | STC684CL | (none shown) | Print listing |

---

*End of STC681 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\*
*Document standard: Business View v2 | December 2026*

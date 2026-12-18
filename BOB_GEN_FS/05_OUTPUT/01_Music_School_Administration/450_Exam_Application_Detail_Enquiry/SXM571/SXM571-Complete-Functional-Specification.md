# SXM571 -- Exam Application Detail Enquiry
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

The Exam Application Detail Enquiry module (S450) lists examination applications for a
school, exam period, and examination code, narrowed by either an Examiner Id or a
Teacher number. The programme (SXM571) has NO controller CLP -- the menu calls it
directly and there is no module-level authentication check of its own. The search screen
("Exam Application Details Enquiry") offers two key modes cycled by Cmd05: mode 1
"Sch/Period/ExamCde/ExaminerId" and mode 2 "Sch/Period/ExamCde/Teacher #". Search
popups fill each key field (school via SGM526, exam code via SXM505, examiner via
SXM543CL, teacher via STC501 / STC621). On Enter the keys are validated (school
existence and per-school authorisation via SGM527, exam-period format, exam code, and
the mode's examiner/teacher), then the enquiry loads a 10-row subfile of applications.
Selecting a row ('I') opens the detail popup SXM572. The module is strictly read-only.

SXM505, SXM543CL, STC621, and SXM572 are NOT staged; their screens and behaviour are
Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM571.RPG | 01_SOURCE_FILE\SXM571_Exam_Application_Detail_Enquiry\ | Main program (~746 lines) |
| SXM571FM.DSPF | same folder | Display file (SCRN1, SCRN2, SCRN3, SCRN4) |

### 1.2 Scope

In scope: startup defaults, two-mode key search, validation, subfile result loading, and
the SXM572 handoff. Out of scope: SXM572's detail popup and the not-staged search
popups (SXM505, SXM543CL, STC621).

---

## 2. Program Overview

### 2.1 No Controller

There is no SXM571CL. The menu calls SXM571 directly. The program has no *ENTRY PLIST
and performs no SGM580-style check. The internal user number (INUSR#) is resolved from
the job user profile via MENUPRF (zero if not found); this drives the default school and
the per-school authorisation check.

### 2.2 SXM571 (RPG)

Program header: "Exam Application Details Enquiry", written 28/8/2003 by Janice Tay;
modified 09 Apr 2007 by TeeCH (recompile for new SXMCAN fields); further changes noted
2008-02-27 (default key mode) and 2008-03-02 (SGM527 school-authority replacement). OPM
RPG with workstation file SXM571FM, a 20-element ERR message array, a 2-element KEY
array (search-mode labels), and subroutines for name resolution (RTRNAM / RTRPAY), the
enquiry routine (NEWOPT), and the search loader (LDSFLE). Opens MENUCTL, MENUPRF,
SCHUALL1, TBLSTR, SGMEXML1, SXMENR, STCMST, SXMTCH, SXMSDH(L2), SXMSDD(L1), SXMEAP(L2),
SSTMST, SXMCAN, TBLFLD -- all input (read-only).

### 2.3 SXM571FM (Display File)

Four record formats: SCRN1 (search screen + subfile control, SFLSIZ 11 / SFLPAG 10),
SCRN2 (subfile row, 10 visible columns plus hidden carry fields), SCRN3 (overlay footer
with command hints and the red error line), and SCRN4 (Cmd04 popup "Display Available
Searches" with two 'X'-selectable key modes). See Section 14.

---

## 3. Functional Specification

### 3.1 Startup

The program chains MENUCTL (header), resolves the user profile to INUSR# via MENUPRF,
gets the system date via DAT508 (YMD) and the current year-month via DAT507 (WSYSYM,
YYYYMM), chains SCHUALL1 on INUSR# for the user's first school (default WTRNUM), and
defaults the exam period WXYYMM to the current year-month. The search-key mode TOG is
set to 1 (*IN42 on) -- a 2008-02-27 change replacing an earlier zero default. SCRN3 is
written and SCRN1 displayed.

### 3.2 Search Screen and Key Modes

SCRN1 shows the key line "School/Exam Period/Exam Code" (school number WTRNUM, exam
period WXYYMM, exam code WXMSNM) and "Examiner Id/Teaching Teacher#" (Examiner Id WXRNUM,
teacher number XXETCH, teacher type XXETTY with '?' hint). Only the active mode's fields
are unprotected: Examiner Id in mode 1 (*IN41), teacher fields in mode 2 (*IN42). Cmd04
opens SCRN4 ("Display Available Searches") where the two key modes are 'X'-selected;
Cmd05 toggles between them. The "Now Searching on.." line shows the active key label
from the KEY array.

### 3.3 Search Popups

Cmd02 school (SGM526); Cmd03 exam code (SXM505, not staged -- the picked code is
validated against SGMEXML1); Cmd06 examiner id (SXM543CL, not staged; mode 1 only);
Cmd07 teacher (STC501 with type '1'; mode 2 only); Cmd08 non-teacher (STC621, not
staged; sets type '0'; mode 2 only). Each successful pick sets indicator 02 and returns
to the screen loop. Cancelling (zero) redisplays.

### 3.4 Enter-Time Validation (Enquiry Routine NEWOPT)

In order: (1) school number (WTRNUM) zero -> ERR,1; chain TBLSTR miss -> ERR,2;
SGM527(INUSR#, WTRNUM, OUTCDA) with OUTCDA <> 'Y' -> ERR,3 "You are not authorised to
access this school." (2) exam period: WXYYMM = 0 -> ERR,6; non-YYYYMM (DAT507 + SGM525
check) -> ERR,7; year-range check via DAT506 -> error text on the ERROR line; the
"must be <= system month" check (ERR,8) is commented out. (3) exam code: blank -> ERR,4;
chain SGMEXML1 miss -> ERR,5; on success the internal exam number is set. (4) Mode 1:
Examiner Id (if entered) chain SXMENR miss -> ERR,9. (5) Mode 2: teacher type '?' ->
TBLF03 prompt on STCTTY + TBLF04 check (invalid -> ERR,11); type set with teacher number
zero -> ERR,12; teacher number with blank type -> ERR,10; chain STCMST ('1') / SXMTCH
('0') miss -> ERR,13. Each failure sets the matching field-highlight indicator (21
school, 22 period, 23 exam code, 24 examiner, 25 teacher #, 26 teacher type), moves the
message to the ERROR line, and redisplays SCRN1.

### 3.5 Result Loading (Subroutine LDSFLE)

Mode 1 (*IN41): SETLL/READE over the schedule-detail logical (SXMSDHL2) positioned on
internal exam number + school number + period-start date WXSTRD (= period YYYYMM01),
skipping schedule dates after WXENDD (start + 30 days); optional examiner filter on the
schedule examiner fields vs WXRNUM; per header, READE over the detail logical (SXMSDDL1)
on schedule branch, skipping voided details (SXDSTS='V'); grade name via SGMGRD;
application data chained from SXMEAP (status, attendance, result, candidate number,
application type, teacher number/type); candidate name via SSTMST ('1') or SXMCAN
(other) assembled by SST508.

Mode 2 (*IN42): SETLL/READE over the application logical (SXMEAPL2) positioned on school
number + exam period, skipping voided applications (SXESTS='V'), filtered by teacher
number/type and internal exam number; the grade must chain SGMGRD; the schedule header
is found through the detail list (SXMSDDL1 -> SXMSDH) on the application's exam branch.

Rows are written to subfile SCRN2 (10 rows) with the school number, application number,
candidate name, teacher/examiner number, type, examiner id, grade, status, and
attendance/result flags. No records -> indicator 51, empty subfile.

### 3.6 Row Selection (Detail Popup)

With a subfile row selected (SEL='I'), the program calls SXM572 with the row's schedule
branch (YXSBCH), detail sequence (YXDSEQ), application number (YXEAP#), and a blank
status. SXM572's behaviour: Unable to determine from source code (not staged). After the
call the selection flag clears, the subfile updates, and a returned status of 'KA'
follows the exit path (indicator LR).

### 3.7 Exit

Cmd01 (Return) ends the program. No writes occur anywhere.

---

## 4. Logical Application Structure

```
Menu -> SXM571                (no CLP; direct call)
        startup   : MENUCTL, MENUPRF (user), DAT508/DAT507 (dates),
                    SCHUALL1 (default school), WXYYMM default, TOG=1
        SCRN1 loop: Cmd01 end ; Cmd02 school SGM526 ; Cmd03 exam code SXM505 ;
                    Cmd04 key-fields SCRN4 ; Cmd05 toggle ; Cmd06 examiner SXM543CL ;
                    Cmd07 teacher STC501 ; Cmd08 non-teacher STC621
        NEWOPT    : validate school (TBLSTR + SGM527), period (DAT507/SGM525/DAT506),
                    exam code (SGMEXML1), examiner (SXMENR) or teacher (TBLF03/04,
                    STCMST/SXMTCH) ; then LDSFLE
        LDSFLE    : mode 1 walks SXMSDHL2/SXMSDDL1 + SXMEAP ; mode 2 walks SXMEAPL2
                    + SXMSDDL1/SXMSDH ; names via SSTMST/SXMCAN + SST508 ; grades via SGMGRD
        SCRN2     : 10-row subfile ; SEL 'I' -> CALL SXM572 (not staged)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SXM571 directly (no controller, no module-level auth check).
2. Startup seeds the user number, default school, current exam period, and key mode 1.
3. The user fills the school / period / exam code keys and, in the active mode, the
   examiner or teacher key -- by typing or via the Cmd02-Cmd08 popups.
4. Enter runs the enquiry routine: validation (errors 1-13), then the search loader
   produces up to 10 subfile rows per screen.
5. Selecting a row ('I') opens the SXM572 detail popup; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Application Detail Enquiry] --> B[SXM571 starts directly, no CLP and no module auth check]
    B --> C[Startup: user number, default school, current exam period, key mode 1]
    C --> D[Search screen SCRN1, key mode Examiner Id or Teacher #]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 to Cmd08 popups --> G[Fill school, exam code, examiner, or teacher key] --> D
    E -- Cmd05 or Cmd04 --> H[Switch search key mode] --> D
    E -- Enter --> I{School valid and authorised?}
    I -- no --> J[Error: school messages 1 to 3] --> D
    I -- yes --> K{Exam period valid YYYYMM?}
    K -- no --> L[Error: period messages 6 and 7] --> D
    K -- yes --> M{Exam code valid?}
    M -- no --> N[Error: exam code messages 4 and 5] --> D
    M -- yes --> O{Examiner or teacher valid per mode?}
    O -- no --> P[Error: examiner or teacher messages 9 to 13] --> D
    O -- yes --> Q{Search key mode}
    Q -- mode 1 examiner --> R[Walk schedule headers in period window, filter examiner, read details, attach applications]
    Q -- mode 2 teacher --> S[Walk applications for teacher, type, and exam, skip voided]
    R --> T[Subfile SCRN2, 10 rows, names and grades resolved]
    S --> T
    T --> U{Row selected with I?}
    U -- no --> D
    U -- yes --> V[Call SXM572 detail popup, behaviour not determinable] --> D
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Startup mode | Always | TOG=1, *IN42 on (Examiner Id key default), WXYYMM = current YYYYMM |
| Cmd05 / Cmd04 | Key-mode switch | Cycle *IN41/*IN42; KEY array label drives "Now Searching on.." |
| Cmd06 | *IN41 only | Examiner popup; other modes ignore |
| Cmd07/Cmd08 | *IN42 only | Teacher popups; STC501 sets type '1', STC621 sets type '0' |
| Validation 1 | WTRNUM = 0 | ERR,1, indicator 21 |
| Validation 2 | TBLSTR chain miss | ERR,2, indicator 21 |
| Validation 3 | SGM527 OUTCDA <> 'Y' | ERR,3, indicator 21 |
| Validation 4 | WXYYMM = 0 / bad format / bad year | ERR,6 / ERR,7 / year error, indicator 22 |
| Validation 5 | Exam code blank / SGMEXML1 miss | ERR,4 / ERR,5, indicator 23 |
| Validation 6 | Mode 1: SXMENR miss | ERR,9, indicator 24 |
| Validation 7 | Mode 2: type invalid / # missing / type missing / master miss | ERR,11 / ERR,12 / ERR,10 / ERR,13 |
| Search driver | *IN41 | SXMSDHL2 walk (exam + school + period window, examiner filter) |
| Search driver | *IN42 | SXMEAPL2 walk (school + period + teacher + exam) |
| Row loop | SEL = 'I' | CALL SXM572; 'KA' return -> exit path |
| No rows | Indicator 51 | Empty subfile, "no detail records" |

---

## 7. State Transitions

None. The module is read-only; every file access is chain / SETLL / READE / READ. No
business record is created, changed, or deleted.

---

## 8. Business Rules

### BR-001: Module Starts Without a Controller or Authentication Gate

**Rule:** There is no CLP for this module. The menu calls SXM571 directly. The program
has no parameter list and performs no SGM580-style check; it relies on the menu-level
registration only. The internal user number (INUSR#) is resolved from the user profile via
the user-menu profile file (MENUPRF chain on USERID); if not found, INUSR# is zero.

Source: SXM571.RPG startup section (MENUCTL/MENUPRF chains).

### BR-002: Default School and Exam Period Are Seeded at Startup

**Rule:** On startup the program: (1) chains MENUCTL for the screen header; (2) calls
DAT508/DAT507 to get the system date (SYSDAT, YMD) and the current year-month
(WSYSYM, YYYYMM); (3) chains the user school-authorisation list (SCHUALL1) on INUSR# to
derive the default school number STRNUM -> WTRNUM; (4) defaults the exam period WXYYMM to
the current system year-month; (5) sets the search-key mode TOG=1 (*IN42 on) -- a 2008-02-27
change that replaced an earlier Z-ADD0 default.

Source: SXM571.RPG startup section; header change note 2008-02-27.

### BR-003: Two Search-Key Modes, Cycled by Cmd05

**Rule:** The enquiry supports two key modes, shown as indicators *IN41 and *IN42:
mode 1 (*IN41 on) = "Sch/Period/ExamCde/ExaminerId"; mode 2 (*IN42 on) =
"Sch/Period/ExamCde/Teacher #". The message array KEY (elements 1-2) carries these labels.
Cmd05 (TOGGLE) cycles the mode between the two. Only the active mode's validation and
search path run.

Source: SXM571.RPG TOGGLE handling; KEY array lines 744-746.

### BR-004: Search Values Are Obtained Through Popups

**Rule:** Cmd02 opens the school search (SGM526, returning user number / school number);
Cmd03 opens the exam-code search (SXM505 -- NOT staged; fills WXMSNM and chains SGMEXML1);
Cmd04 opens an in-program key-fields screen (SCRN4, KEYS subroutine, EXFMTSCRN4, X-select
toggles); Cmd06 opens the examiner-id search (SXM543CL -- NOT staged; only active in mode
1); Cmd07 opens the teacher search (STC501 with XXETTY='1'; only active in mode 2);
Cmd08 opens the non-teacher search (STC621 -- NOT staged; sets XXETTY='0'; only active in
mode 2). SXM505, SXM543CL, STC621 internals: Unable to determine from source code.

Source: SXM571.RPG command handlers (~lines 100-230).

### BR-005: School Validation (Errors 1-3)

**Rule:** On Enter, in order: (1) WTRNUM = 0 -> ERR,1 "Please enter school number.";
(2) chain TBLSTR (school master) fails -> ERR,2 "Please eneter a valid school number."
(spelling as in source); (3) SGM527 is called with (INUSR#, WTRNUM, OUTCDA); OUTCDA <> 'Y'
-> ERR,3 "You are not authorised to access this school." The SGM527 check replaced a
commented-out KEYSTR/CHAINSCHUAL block on 2008-03-02.

Source: SXM571.RPG lines 234, 240, 252; error text lines 731-733.

### BR-006: Exam Period Validation (Errors 6-8)

**Rule:** (1) WXYYMM = 0 -> ERR,6 "Exam period must not be blank !"; (2) the period is
converted (WXYYMM x 100 + 1) and validated via DAT507/SGM525; ERRFDT='Y' -> ERR,7 "Exam
period must be YYYYMM format."; (3) DAT506 checks the year range; an out-of-range year
moves an error text into the ERROR field. A commented-out check "Exam period must be <=
system month" (ERR,8) is NOT active -- future periods are accepted.

Source: SXM571.RPG lines 261-299 (ERR,8 line commented at 299); error text lines
736-738.

### BR-007: Exam Code Validation (Errors 4-5)

**Rule:** (1) exam code blank -> ERR,4 "Please enter examination code."; (2) chain
SGMEXML1 (exam master) fails -> ERR,5 "Please eneter a valid examination code." (spelling
as in source); on success the internal exam number SXMNUM is set from WXMSNM.

Source: SXM571.RPG lines 309-320; error text lines 734-735.

### BR-008: Examiner Mode Validation (Error 9)

**Rule:** In mode 1 (*IN41), if an Examiner Id (WXRNUM) is entered, it is chained against
SXMENR (examiner master); a miss -> ERR,9 "Examiner Id is not valid." A blank examiner id
is allowed (no filter).

Source: SXM571.RPG lines 322-331; error text line 739.

### BR-009: Teacher Mode Validation (Errors 10-13)

**Rule:** In mode 2 (*IN42): (1) a '?' in the teacher-type field opens the STCTTY prompt
(TBLF03); the picked value is validated with TBLF04; invalid -> ERR,11 "Teacher type is not
valid."; (2) teacher type set but teacher # (XXETCH) = 0 -> ERR,12 "Teacher # must be
entered."; (3) teacher # entered but type blank -> ERR,10 "Teacher type must be entered.";
(4) chain STCMST (type '1') or SXMTCH (type '0') fails -> ERR,13 "Teacher # is not valid."

Source: SXM571.RPG lines 334-390; error text lines 740-743.

### BR-010: Examiner-Key Search Path (Mode 1)

**Rule:** The program reads the exam schedule detail header (SXMSDH, via logical SXMSDHL2)
positioned on internal exam number + school number, then exam period start date WXSTRD
(= period YYYYMM01), skipping records with schedule date SXSDTE > WXENDD (start + 30 days).
An optional examiner filter compares the schedule examiner fields (SXEEM1/2/3) with
WXRNUM. For each header it reads the detail records (SXMSDD via SXMSDDL1 on SXSBCH),
skipping voided details (SXDSTS='V'), resolves the grade name via SGMGRD, and chains the
application data (SXMEAP) on status/attendance/result flags, candidate number, application
type, and teacher type/number. Candidate names come from SSTMST (type '1') or SXMCAN
(other), assembled by SST508.

Source: SXM571.RPG LDSFLE subroutine (mode *IN41 branch).

### BR-011: Teacher-Key Search Path (Mode 2)

**Rule:** The program reads the application list (SXMEAP, via logical SXMEAPL2) positioned
on school number + exam period, skipping voided applications (SXESTS='V'), filtered by
teacher number/type (XXETCH/XXETTY) and internal exam number (SXMNUM). The grade must
chain SGMGRD. The schedule header is found through the detail list (SXMSDDL1 -> SXMSDH) on
the application's exam branch (SXEEM1).

Source: SXM571.RPG LDSFLE subroutine (mode *IN42 branch).

### BR-012: Result Subfile (SCRN2)

**Rule:** Results are shown in a 10-row subfile with columns: school number, application
number (App#), candidate name, teacher/examiner number, teacher/examiner type, examiner id,
grade name, application status, and attendance/result flags. Row data is formatted with
name resolution per row (BR-010/BR-011 paths).

Source: SXM571FM.DSPF SCRN2 record format; SXM571.RPG subfile write logic.

### BR-013: Row Selection Opens the Detail Popup SXM572

**Rule:** When a subfile row is selected (SEL = 'I'), the program calls SXM572 with the
selected row's schedule branch (YXSBCH), detail sequence (YXDSEQ), application number
(YXEAP#), and a blank status. After SXM572 returns, the selection flag is cleared and the
subfile is updated; a returned status of 'KA' triggers the return path. SXM572 internals:
Unable to determine from source code (not staged).

Source: SXM571.RPG selection handling (~lines 402-470; CALL SXM572 at line 413). Note:
these lines carry margin markers but are ACTIVE code.

### BR-014: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/read/READE. The
module enquires on examination applications without modifying them.

Source: SXM571.RPG (no WRITE/UPDATE/DELE operations in the file specifications).

### BR-015: Error Message Inventory

**Rule:** The ERR array holds 20 messages; 13 are used (see BR-005 through BR-009). The
KEY array holds 2 search-mode labels. Messages are displayed on the SCRN1 error line;
indicators 21-26 gate the field highlighting and error display. Source text misspellings
("eneter") are reproduced verbatim.

Source: SXM571.RPG lines 730-746.

---

## 9. User Stories

### US-001 | Search Applications by School, Period, and Exam Code

**As a** Examination Administration user,
**I want to** search examination applications using a school, an exam period, and an
examination code,
**so that** I can see all applications registered for that examination.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the search screen ("Exam Application Details Enquiry"): the school number, exam
  period (YYYYMM), and exam code fields are visible, with the search key line showing
  "Now Searching on.." and the active key-mode label.
- Given I enter a school number: on Enter the school is validated against the school
  master; a missing school shows "Please enter school number."; an unknown school shows
  "Please eneter a valid school number."
- Given I enter an exam period: blank shows "Exam period must not be blank !"; a
  non-YYYYMM value shows "Exam period must be YYYYMM format."; an out-of-range year is
  rejected. Future periods are accepted (the "must be <= system month" check is
  commented out).
- Given I enter an exam code: blank shows "Please enter examination code."; an unknown
  code shows "Please eneter a valid examination code."
- Given valid keys: the application list for that school / period / exam is produced.

### US-002 | Choose Between Examiner and Teacher Search Keys

**As a** Examination Administration user,
**I want to** choose whether to narrow the search by Examiner Id or by Teacher number,
**so that** I can answer either "which exams does this examiner invigilate" or "what
applications does this teacher have".

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen: Cmd04 ("Search Key Fields") opens a popup ("Display Available
  Searches") listing the two key modes with 'X' selection; Cmd05 toggles between them.
- Given mode 1 (Examiner Id key, default): the Examiner Id field is active; the
  Teacher fields are protected.
- Given mode 2 (Teacher # key): the Teaching Teacher # and Teacher Type fields are
  active; the Examiner Id field is protected.
- Given each mode: the "Now Searching on.." label shows the matching key description
  ("Sch/Period/ExamCde/ExaminerId" or "Sch/Period/ExamCde/Teacher #").

### US-003 | Per-School Authorisation

**As a** School administrator,
**I want** the system to confirm I am authorised for the school I am searching,
**so that** I cannot view another school's application data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a school number and press Enter: the system calls the school-authority
  check (SGM527) with my internal user number and the entered school.
- Given I am not authorised: "You are not authorised to access this school." is shown
  and the search does not run.
- Given I am authorised: the search proceeds.

### US-004 | Search-Popups for Every Key Field

**As a** Examination Administration user,
**I want** search popups for school, exam code, examiner, and teacher,
**so that** I do not need to memorise numbers.

**Priority:** P1 -- Should Have | **Confidence:** High for school/teacher search; Unable
to determine from source code for the exam-code, examiner, and non-teacher popups (those
programs are not staged)

#### Acceptance Criteria

- Given Cmd02: the school search (SGM526) opens and fills the school number.
- Given Cmd03: the exam-code search opens (program not staged; the picked code is
  validated against the exam master and fills the internal exam number).
- Given Cmd06 (mode 1 only): the examiner search opens (program not staged; the picked
  id is validated against the examiner master).
- Given Cmd07 (mode 2 only): the teacher search (STC501, type '1') opens; cancelling
  clears the selection; a picked number sets teacher number and type '1'.
- Given Cmd08 (mode 2 only): the non-teacher search opens (program not staged; sets
  teacher type '0').
- Given the teacher type field: '?' opens the STCTTY prompt; an invalid type shows
  "Teacher type is not valid."

### US-005 | Validate Teacher Entries in Teacher Mode

**As a** Examination Administration user,
**I want** teacher-mode entries validated before the search runs,
**so that** I get a clear message instead of an empty or wrong result list.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given teacher type set but no teacher number: "Teacher # must be entered."
- Given teacher number but no type: "Teacher type must be entered."
- Given a teacher number that does not exist in the matching master (type '1' ->
  student-teacher master, type '0' -> non-student-teacher master): "Teacher # is not
  valid."
- Given an invalid teacher type from the prompt: "Teacher type is not valid."

### US-006 | View the Application List

**As a** Examination Administration user,
**I want** the results shown in a scrollable subfile with application, candidate,
teacher/examiner, grade, status, and attendance/result information,
**so that** I can review the applications at a glance.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a successful search: a subfile of up to 10 rows per screen shows school number,
  application number (App#), candidate name, teacher/examiner number, type, examiner id,
  grade name, status, and attendance/result flags.
- Given candidate names: they are resolved from the student master (type '1') or the
  non-student master (other types) by the shared name utility.
- Given grade names: resolved from the grade table for each row.
- Given mode 1 (examiner key): only schedule records within the period window (period
  start through start + 30 days) and matching the optional examiner filter appear;
  voided details are skipped.
- Given mode 2 (teacher key): only non-voided applications for that teacher, type, and
  exam appear.

### US-007 | Open an Application's Detail Popup

**As a** Examination Administration user,
**I want to** select a subfile row to open its application detail,
**so that** I can review the full application record.

**Priority:** P0 -- Must Have | **Confidence:** Low (detail program not staged)

#### Acceptance Criteria

- Given a subfile row with 'I' in the selection column: the detail program (SXM572) is
  called with the row's schedule branch, detail sequence, and application number.
- Given SXM572's screens and behaviour: Unable to determine from source code (not
  staged).
- Given the popup returns: the selection flag clears and the subfile redisplays; a
  'KA' return signals exit.

### US-008 | Return Without Changing Anything

**As a** Examination Administration user,
**I want to** leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (Return) on any screen: the module exits.
- Given the whole module: no database writes occur anywhere; it is read-only.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Application Detail Enquiry (SXM571, no CLP)
> **Physical Files:** MENUCTL, MENUPRF, SCHUALL1, TBLSTR, SGMEXML1, SXMENR, STCMST,
> SXMTCH, SXMSDH(L2), SXMSDD(L1), SXMEAP(L2), SSTMST, SXMCAN, TBLFLD

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School Number | Validates the entered school number |
| User School Authority | SCHUALL1 / MENUPRF | User Number + School | Default school for the user; authorisation source |
| Exam Master | SGMEXML1 | Exam Code (internal name) | Validates the exam code; yields internal exam number |
| Examiner Master | SXMENR | Examiner Id | Validates Examiner Id in mode 1 |
| Teacher Master (Student) | STCMST | Teacher # (type '1') | Validates teacher number in mode 2 |
| Teacher Master (Non-Student) | SXMTCH | Teacher # (type '0') | Validates teacher number in mode 2 |
| Exam Schedule Detail Header | SXMSDH (via SXMSDHL2) | Exam + School + Period Start | Mode 1 search driver (period window) |
| Exam Schedule Detail | SXMSDD (via SXMSDDL1) | Schedule Branch + Seq | Mode 1 detail rows; void filter |
| Exam Application | SXMEAP (via SXMEAPL2) | Application # | Mode 2 search driver; application data for both modes |
| Student Master | SSTMST | Student Number | Candidate name for type '1' |
| Non-Student / Candidate Master | SXMCAN | Candidate Number | Candidate name for other types |
| Grade | SGMGRD (via chain) | Grade Name | Grade name per application row |
| Teacher Type Table | TBLFLD (STCTTY) | Table + Value | '?' prompt for teacher type |
| System Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READE / READ).

### 9A.2 Entity Definitions

#### 9A.2.1 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`. Chain target for the school-number
validation; miss -> "Please eneter a valid school number."

#### 9A.2.2 User School Authority (MENUPRF / SCHUALL1)

Sources: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`, `SCHUALL1.lf`. MENUPRF chains on the
job user profile to yield the internal user number (zero if absent); SCHUALL1 yields the
user's first school as the default search school. The per-school authorisation itself is
performed by SGM527.

#### 9A.2.3 Exam Master (SGMEXML1)

Not staged. Chain target for the exam-code validation; on success the internal exam
number is set from the entered code. Layout: Unable to determine from source code.

#### 9A.2.4 Examiner Master (SXMENR)

Not staged. Chain target for the Examiner Id validation in mode 1; miss -> "Examiner Id
is not valid." Layout: Unable to determine from source code.

#### 9A.2.5 Teacher Masters (STCMST / SXMTCH)

STCMST staged at `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`; SXMTCH
not staged. Chain on the teacher number; STCMST for type '1', SXMTCH for type '0'; miss
-> "Teacher # is not valid."

#### 9A.2.6 Exam Schedule Detail Header (SXMSDH, via SXMSDHL2)

Not staged. Mode 1 driver, positioned on internal exam number + school number + period
start date (period YYYYMM01); records with a schedule date beyond start + 30 days are
skipped; optional examiner filter on the schedule examiner fields. Layout: Unable to
determine from source code.

#### 9A.2.7 Exam Schedule Detail (SXMSDD, via SXMSDDL1)

Not staged. Read on schedule branch; voided details (status 'V') are skipped; carries the
detail sequence used by the detail popup call.

#### 9A.2.8 Exam Application (SXMEAP, via SXMEAPL2)

Not staged. Mode 2 driver: positioned on school number + exam period, skipping voided
applications (status 'V'), filtered by teacher number/type and internal exam number. Also
chained directly in mode 1 to attach application data (status, attendance, result flags,
candidate number, application type, teacher number/type) to each schedule detail.

#### 9A.2.9 Candidate Masters (SSTMST / SXMCAN)

Both staged in `_SUBPROGRAMS`. Chain on the candidate number by application type: '1' ->
Student Master, other -> Non-Student / Candidate Master; three name parts feed SST508.

#### 9A.2.10 Teacher Type Table (TBLFLD, STCTTY)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf`. '?' prompt (TBLF03) + validation
(TBLF04); invalid -> "Teacher type is not valid."

### 9A.3 Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | User | School | MENUPRF -> SCHUALL1 -> TBLSTR | Many-to-one lookup | Confirmed | User's schools validated; first school is the default |
| R-002 | User + School | Authorisation | SGM527 | Many-to-one check | Confirmed | Per-school access gate before search |
| R-003 | Exam | Exam Applications | SGMEXML1 -> SXMEAP | One-to-many | Confirmed | Internal exam number filters applications |
| R-004 | Exam Schedule Header | Exam Schedule Detail | SXMSDH -> SXMSDD | One-to-many | Confirmed | Mode 1: details read on schedule branch |
| R-005 | Exam Schedule Detail | Exam Application | SXMSDD -> SXMEAP | Many-to-one (inferred) | Confirmed | Mode 1 attaches application data per detail |
| R-006 | Teacher | Exam Applications | STCMST/SXMTCH -> SXMEAP | One-to-many | Confirmed | Mode 2: applications filtered by teacher #/type |
| R-007 | Application | Candidate | SXMEAP -> SSTMST / SXMCAN | Many-to-one | Confirmed | Name resolution by application type |
| R-008 | Application | Grade | SXMEAP -> SGMGRD | Many-to-one | Confirmed | Grade name per row; must chain in mode 2 |
| R-009 | Examiner | Schedule Header | SXMENR -> SXMSDH | One-to-many (filter) | Confirmed | Optional mode 1 examiner filter |
| R-010 | Application | Detail Popup | SXMEAP -> SXM572 | n/a (handoff) | Not determinable | SXM572 not staged |

### 9A.4 Key Design Notes

- Two search drivers over the same data: mode 1 walks the schedule headers (exam-first,
  period-windowed); mode 2 walks the applications (teacher-first).
- Period window is computed as period-start + 30 days.
- Void filtering exists at both detail level and application level.
- Candidate names resolved per row through the shared name utility (SST508).
- Read-only module: no writes anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER {
        string UserProfile
        numeric UserNumber
    }
    SCHOOL {
        numeric SchoolNumber
    }
    EXAM {
        string ExamCode
        numeric InternalExamNumber
    }
    EXAMINER {
        numeric ExaminerId
    }
    TEACHER {
        numeric TeacherNumber
        string TeacherType
    }
    EXAM_SCHEDULE_DETAIL_HEADER {
        numeric ExamNumber
        numeric SchoolNumber
        date ScheduleDate
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBranch
        numeric DetailSeq
        string DetailStatus
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber
        numeric SchoolNumber
        numeric ExamPeriod
        numeric CandidateNumber
        string ApplicationType
        numeric TeacherNumber
        string TeacherType
        string Status
        string AttendedFlag
        string ResultFlag
    }
    CANDIDATE_STUDENT {
        numeric StudentNumber
    }
    CANDIDATE_NON_STUDENT {
        numeric CandidateNumber
    }
    GRADE {
        string GradeName
    }
    USER ||--o{ SCHOOL : "authorised for"
    SCHOOL ||--o{ EXAM_APPLICATION : "hosts"
    EXAM ||--o{ EXAM_APPLICATION : "covers"
    EXAM ||--o{ EXAM_SCHEDULE_DETAIL_HEADER : "scheduled as"
    EXAMINER ||--o{ EXAM_SCHEDULE_DETAIL_HEADER : "invigilates filter"
    EXAM_SCHEDULE_DETAIL_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "branch"
    EXAM_SCHEDULE_DETAIL ||--o| EXAM_APPLICATION : "attaches application data"
    TEACHER ||--o{ EXAM_APPLICATION : "teaches filter"
    EXAM_APPLICATION }o--|| CANDIDATE_STUDENT : "type 1 candidate"
    EXAM_APPLICATION }o--|| CANDIDATE_NON_STUDENT : "other type candidate"
    EXAM_APPLICATION }o--|| GRADE : "graded by"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School number (Enter) | Not zero | "Please enter school number." (indicator 21) |
| V-002 | SCRN1 | School number (Enter) | Chain TBLSTR | "Please eneter a valid school number." (indicator 21) |
| V-003 | SCRN1 | User + school (Enter) | SGM527 returns 'Y' | "You are not authorised to access this school." (indicator 21) |
| V-004 | SCRN1 | Exam period (Enter) | Not blank | "Exam period must not be blank !" (indicator 22) |
| V-005 | SCRN1 | Exam period (Enter) | YYYYMM format (DAT507 + SGM525) | "Exam period must be YYYYMM format." (indicator 22) |
| V-006 | SCRN1 | Exam period year (Enter) | DAT506 year-range check | Error text on the ERROR line (indicator 22) |
| V-007 | SCRN1 | Exam code (Enter) | Not blank | "Please enter examination code." (indicator 23) |
| V-008 | SCRN1 | Exam code (Enter) | Chain SGMEXML1 | "Please eneter a valid examination code." (indicator 23) |
| V-009 | SCRN1 | Examiner Id, mode 1 (Enter) | Chain SXMENR when entered | "Examiner Id is not valid." (indicator 24) |
| V-010 | SCRN1 | Teacher type, mode 2 (Enter) | '?' prompt via TBLF03/TBLF04 (STCTTY) | "Teacher type is not valid." (indicator 26) |
| V-011 | SCRN1 | Teacher #, mode 2 (Enter) | Required when type set | "Teacher # must be entered." (indicator 25) |
| V-012 | SCRN1 | Teacher type, mode 2 (Enter) | Required when # entered | "Teacher type must be entered." (indicator 26) |
| V-013 | SCRN1 | Teacher #, mode 2 (Enter) | Chain STCMST ('1') / SXMTCH ('0') | "Teacher # is not valid." (indicator 25) |

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Search key | Screen state | School + period + exam code + (examiner id | teacher #/type) |
| Search-key mode | Screen state | Mode 1 Examiner Id key / mode 2 Teacher # key (TOG, *IN41/*IN42) |
| Period window | Derived value | WXSTRD = period YYYYMM01; WXENDD = start + 30 days |
| Application row | Subfile record | App#, candidate, teacher/examiner, grade, status, flags |
| Detail handoff payload | Return values | Schedule branch + detail sequence + application number -> SXM572 |

---

## 12. Database Analysis

### 12.1 Enquiry Files (central)

Read-only. Mode 1 walks the schedule headers/details with a period window and optional
examiner filter; mode 2 walks applications filtered by teacher and exam. Both modes
resolve candidate names (SSTMST/SXMCAN + SST508) and grade names (SGMGRD). Void records
are skipped at both detail and application level. Staged definitions: TBLSTR, SCHUALL1,
MENUPRF, SSTMST, SXMCAN, STCMST, TBLFLD in `_SUBPROGRAMS`; the exam/schedule/application
files are not staged (layouts: Unable to determine from source code).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER {
        string UserProfile
        numeric UserNumber
    }
    SCHOOL {
        numeric SchoolNumber
    }
    EXAM {
        string ExamCode
        numeric InternalExamNumber
    }
    EXAMINER {
        numeric ExaminerId
    }
    TEACHER {
        numeric TeacherNumber
        string TeacherType
    }
    EXAM_SCHEDULE_DETAIL_HEADER {
        numeric ExamNumber
        numeric SchoolNumber
        date ScheduleDate
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBranch
        numeric DetailSeq
        string DetailStatus
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber
        numeric SchoolNumber
        numeric ExamPeriod
        numeric CandidateNumber
        string ApplicationType
        numeric TeacherNumber
        string TeacherType
        string Status
        string AttendedFlag
        string ResultFlag
    }
    CANDIDATE_STUDENT {
        numeric StudentNumber
    }
    CANDIDATE_NON_STUDENT {
        numeric CandidateNumber
    }
    GRADE {
        string GradeName
    }
    USER ||--o{ SCHOOL : "authorised for"
    SCHOOL ||--o{ EXAM_APPLICATION : "hosts"
    EXAM ||--o{ EXAM_APPLICATION : "covers"
    EXAM ||--o{ EXAM_SCHEDULE_DETAIL_HEADER : "scheduled as"
    EXAMINER ||--o{ EXAM_SCHEDULE_DETAIL_HEADER : "invigilates filter"
    EXAM_SCHEDULE_DETAIL_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "branch"
    EXAM_SCHEDULE_DETAIL ||--o| EXAM_APPLICATION : "attaches application data"
    TEACHER ||--o{ EXAM_APPLICATION : "teaches filter"
    EXAM_APPLICATION }o--|| CANDIDATE_STUDENT : "type 1 candidate"
    EXAM_APPLICATION }o--|| CANDIDATE_NON_STUDENT : "other type candidate"
    EXAM_APPLICATION }o--|| GRADE : "graded by"
```

### 12.2 Reference Files

MENUCTL (header), MENUPRF (user number), TBLFLD/STCTTY (teacher-type prompt), TBLSTR
(school validation) -- all staged in `_SUBPROGRAMS`.

---

## 13. Data Flow

1. Startup: MENUPRF resolves the user profile to the internal user number; SCHUALL1
   yields the default school; DAT508/DAT507 yield the system date and current YYYYMM
   (default exam period).
2. Popups fill the key fields; each pick sets the change indicator.
3. Enter: validation chains TBLSTR, SGM527, SGMEXML1, SXMENR, and/or STCMST/SXMTCH.
4. Search loader reads SXMSDHL2/SXMSDDL1/SXMEAP (mode 1) or SXMEAPL2/SXMSDDL1/SXMSDH
   (mode 2), resolving names (SSTMST/SXMCAN + SST508) and grades (SGMGRD) per row.
5. Rows are written to subfile SCRN2; a selected row hands schedule branch + detail
   sequence + application number to SXM572.
6. No database writes occur anywhere in the active code.

---

## 14. User Interface Analysis

### SCRN1 -- Search Screen (subfile control for SCRN2)

Header: 'SXM571-1' + system name (MENUCTL CTLCTR) + "Exam Application Details Enquiry";
Date/Time display. Line 3: "Now Searching on.." + search description (30 chars, output).
Line 5: "School/Exam Period/Exam Code.:" -- school number (3-digit, zero-suppressed),
exam period (6-digit YYYYMM, zero-suppressed), exam code (8 chars). Line 6:
"Examiner Id/Teaching Teacher#:" -- examiner id (8-digit), teacher number (5-digit),
teacher type (1 char) with '?' hint. Field protection follows the key mode: examiner id
protected unless mode 1; teacher fields protected unless mode 2; colours distinguish the
active mode's fields. Column headers at lines 8-9 describe the subfile columns. Command
keys: CF01-CF05, CF06 (mode 1), CF07/CF08 (mode 2), CHANGE(02). Subfile: SFLSIZ 11 /
SFLPAG 10, record number field, display controlled by indicators 50/51.

### SCRN2 -- Result Subfile Row (10 visible columns)

Selection flag (underlined 'I'), school number, application number (yellow), candidate
name (blue, 30 chars), teacher/examiner number, type, examiner id (white), grade name
(green), status (red), attendance flag (yellow), result flag (pink). Hidden carry fields:
candidate number, grade name code, application type, schedule branch, detail sequence.

### SCRN3 -- Overlay Footer (written before every SCRN1 display)

System footer (MENUCTL CTLSCR); error line at row 20 (60 chars, red). Command hints:
"Cmd 01 = Return", "Cmd 02 = School", "Cmd 03 = Exam Code", "Cmd 04 = Search Key
Fields", "Cmd 05 = Toggle Search", "'I' = Application Details", "Cmd 06 = ExaminerID"
(mode 1), "Cmd 07 = Teacher #" and "Cmd 08 = Non-Teacher#" (mode 2).

### SCRN4 -- Key-Fields Popup ("Display Available Searches")

Header 'SXM571-2'; two check-box rows ('X' selection, CHECK(ER)) labelled with the two
key-mode texts (KEY01 "Sch/Period/ExamCde/ExaminerId", KEY02 "Sch/Period/ExamCde/
Teacher #"); hints "Cmd 01 = Return", "'X' to Select". Selecting a row switches the
search-key mode.

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| DAT508 | System date (YMD) | Available (CTLSRC) |
| DAT507 | Date conversion / YYYYMM derivation | Available (CTLSRC) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date-format validation | Available (staged in _SUBPROGRAMS) |
| SGM526 | School search popup (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SGM527 | Per-school authorisation check | Available (staged in _SUBPROGRAMS) |
| SXM505 | Exam-code search popup (Cmd03) | Not found (not staged) |
| SXM543CL | Examiner search popup (Cmd06) | Not found (not staged) |
| STC501 | Teacher search popup (Cmd07, type '1') | Available (staged in _SUBPROGRAMS) |
| STC621 | Non-teacher search popup (Cmd08, type '0') | Not found (not staged) |
| TBLF03 | STCTTY value prompt ('?') | Available (MMSRC) |
| TBLF04 | STCTTY value validation | Available (MMSRC) |
| SST508 | Assemble display name from three name parts | Available (staged in _SUBPROGRAMS) |
| SXM572 | Application detail popup (row selection) | Not found (not staged) |

### 16.2 Display Files

SXM571FM (SCRN1, SCRN2, SCRN3, SCRN4) -- staged.

---

## 17. Error Handling

The ERR array holds 20 messages; 13 are assigned (ERR,1-ERR,7 and ERR,9-ERR,13; ERR,8 is
commented out and unused). Field-highlight indicators: 21 school, 22 exam period, 23 exam
code, 24 examiner id, 25 teacher #, 26 teacher type. Indicator 51 marks "no detail
records" (empty subfile). No MONMSG; IBM i system messages surface directly. Source text
misspellings ("eneter") are reproduced verbatim in the messages.

---

## 18. Security

No controller CLP and no module-level SGM580 check -- access control is menu-level only.
Within the module, the MENUPRF-derived user number plus the SGM527 per-school
authorisation check gate the search ("You are not authorised to access this school.").
The module is read-only. This is weaker than sibling controllers (e.g., SXM625CL); the
reliance on menu-level control is a documented observation, not a source defect claim.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> RPG[SXM571 direct call, no CLP]
    RPG --> DATEUTIL[DAT508 / DAT507 / DAT506 / SGM525 - dates]
    RPG --> SCHOOLUTIL[SGM526 / SGM527 - school search and authority]
    RPG --> SEARCHES[SXM505 / SXM543CL / STC501 / STC621 - key popups]
    RPG --> TABLEUTIL[TBLF03 / TBLF04 - teacher type table]
    RPG --> NAMEUTIL[SST508 - name assembly]
    RPG --> DETAIL[SXM572 - detail popup, not staged]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SXM571 | Main program; called directly by the menu (no CLP) |
| 1 | Date, school, search, table, and name utilities | See Section 16.1 |
| 2 | SXM572 | Detail popup handoff |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    RPG[SXM571] --> DSPF[SXM571FM display]
    RPG --> CTL[(MENUCTL / MENUPRF)]
    RPG --> AUTH[(SCHUALL1 / SGM527)]
    RPG --> KEYFILES[(TBLSTR / SGMEXML1 / SXMENR / STCMST / SXMTCH)]
    RPG --> DATA[(SXMSDH / SXMSDD / SXMEAP)]
    RPG --> CAND[(SSTMST / SXMCAN)]
    RPG --> UTIL[DAT / SGM525 / SST508 / TBLF03 / TBLF04 / STC501]
    RPG --> POPUPS[SXM505 / SXM543CL / STC621 / SXM572]
```

---

## 21. Logical Architecture

Presentation: SXM571FM (SCRN1 search + SCRN2 subfile, SCRN3 overlay footer, SCRN4 key-mode
popup). Control: SXM571 (two-mode key search, linear validation, dual search loaders).
Data: read-only access to school, exam, schedule, application, candidate, and grade
files. Handoff: SXM572 (unknown). Utilities: shared date, school-authority, table, name,
and search programs. No persistence layer beyond the IBM i files; no writes.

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

High: two full search paths (schedule-walk vs application-walk) over six-plus files, a
13-message validation sequence with two mode-specific branches, a 10-row subfile with
per-row name/grade resolution, and a key-mode state machine (TOG, *IN41/*IN42). All
read-only.

### 23.2 Notable Patterns

- No-CLP module: menu-level access control only (contrast SXM625CL's SGM580 gate).
- Two search drivers sharing one subfile and one row-resolution path.
- Period window as start + 30 days; void filtering at two levels.
- 'X'-select key-mode popup (SCRN4) as an alternative to the Cmd05 toggle.

### 23.3 Missing Documentation

- SXM505 (exam-code search), SXM543CL (examiner search), STC621 (non-teacher search),
  SXM572 (detail popup) are not staged: Unable to determine from source code.
- SXMSDH(L2), SXMSDD(L1), SXMEAP(L2), SGMEXML1, SXMENR, SXMTCH file layouts are not
  staged: field-level detail beyond what the program references is Unable to determine
  from source code.

### 23.4 Commented-out / removed code

- ERR,8 "Exam period must be <= system month" check is commented out (line 299) --
  future exam periods are accepted.
- The pre-2008-03-02 KEYSTR/CHAINSCHUAL authorisation block was replaced by the SGM527
  call.
- The pre-2008-02-27 startup zero-default for the key mode was replaced by TOG=1.
- Header history: 09 Apr 2007 recompile for new SXMCAN fields.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| MENUCTL | Physical | Read | Available (CTLSRC; staged in _SUBPROGRAMS) |
| MENUPRF | Physical | Read | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 | Logical | Read | Available (staged in _SUBPROGRAMS) |
| TBLSTR | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| TBLFLD | Physical | Read (STCTTY) | Available (staged in _SUBPROGRAMS) |
| SSTMST | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| SXMCAN | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| STCMST | Physical | Read (chain) | Available (staged in SST930 folder) |
| SXMTCH | Physical | Read (chain) | Not found (not staged) |
| SXMENR | Physical | Read (chain) | Not found (not staged) |
| SGMEXML1 | Physical | Read (chain) | Not found (not staged) |
| SXMSDH / SXMSDHL2 | Physical / Logical | Read (SETLL/READE) | Not found (not staged) |
| SXMSDD / SXMSDDL1 | Physical / Logical | Read (READE) | Not found (not staged) |
| SXMEAP / SXMEAPL2 | Physical / Logical | Read (SETLL/READE, chain) | Not found (not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| DAT508 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| SGM526 | Available (staged in _SUBPROGRAMS) |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| SST508 | Available (staged in _SUBPROGRAMS) |
| STC501 | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Available (MMSRC) |
| TBLF04 | Available (MMSRC) |
| SXM505 | Not found |
| SXM543CL | Not found |
| STC621 | Not found |
| SXM572 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM571FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 RPG + 1 DSPF staged; no CLP. 14 callee programs referenced (10 Available, 4 Not found).
14 database files/logicals referenced (8 Available, 6 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM571.RPG | ~746 | 01_SOURCE_FILE\SXM571_Exam_Application_Detail_Enquiry\ |
| SXM571FM.DSPF | 202 | 01_SOURCE_FILE\SXM571_Exam_Application_Detail_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SXM571.RPG (no CLP exists for this module)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date (YMD) | BIBASSRC/CTLSRC (Available) |
| DAT507 | Date conversion / YYYYMM | BIBASSRC/CTLSRC (Available) |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| SGM525 | Date-format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| SGM526 | School search (Cmd02) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM526.rpg |
| SGM527 | School authorisation check | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg |
| SXM505 | Exam-code search (Cmd03) | Not staged |
| SXM543CL | Examiner search (Cmd06) | Not staged |
| STC501 | Teacher search (Cmd07, type '1') | 01_SOURCE_FILE\_SUBPROGRAMS\STC501.rpg |
| STC621 | Non-teacher search (Cmd08, type '0') | Not staged |
| TBLF03 | STCTTY value prompt | Available (MMSRC) |
| TBLF04 | STCTTY validation | Available (MMSRC) |
| SST508 | Name assembly from three name parts | 01_SOURCE_FILE\_SUBPROGRAMS\SST508.rpg |
| SXM572 | Application detail popup (row select) | Not staged |

---

*End of SXM571 Functional Specification -- Business View v2.0*
*Built from staged sources: SXM571.RPG, SXM571FM.DSPF. No CLP exists for this module.
All SXM505/SXM543CL/STC621/SXM572-dependent behaviour is marked "Unable to determine
from source code."*
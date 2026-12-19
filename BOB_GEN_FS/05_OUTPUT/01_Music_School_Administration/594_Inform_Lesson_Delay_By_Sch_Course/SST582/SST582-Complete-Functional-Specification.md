# SST582 -- To Inform Lesson Delay By Sch/Course
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | section 9A / 12.x |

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

SST582 ("To Inform Lesson Delay By Sch/Course") lets a school user stage an
SMS lesson-delay message for all eligible students of one course at one
school. The message is fully fixed: template #43 text plus the school
contact block (no user-entered text in this variant). Candidate classes come
from the course -> school+course class chain (status 'A'); students are
filtered by finished-course rules; phones resolve via the student-own /
household cascade. On accept, selected students and per-student message rows
are written to per-run work files; the controller (SST582CL) hands them to
SST895 for transmission.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST582CL.CLP | 51 | Controller: auth, work-file setup, send hand-off, cleanup |
| SST582.RPG | 738 | Main program: selection, list, staging |
| SST582FM.DSPF | 180 | Display file: SCRN1..SCRN4 (no SCRN0) |

### 1.2 Scope

In scope: all behaviour of the three staged files. Out of scope: internal
behaviour of called programs (SST895, SST862, SGM526, SGM507, SST604,
SGM601, CHKMBL), template #43 text content (data), the menu definition, and
the functional difference between SST895 and SST951.

## 2. Program Overview

### 2.1 SST582CL.CLP -- Controller

RTVUSRPRF; SGM580 with PRGNM='SST582', source 'SCH', MINLVL 1 (exit if not
'OK'); MBRGET + ADDMBR (WRKLBL, WRKFIL) + ADDLFMBR (WRKLBLL1); OVRDBF x3;
CALL SST582 with 9 parameters (INNBR, STRNUM, MSGSRC, MSGTYP, REFSRC, SCH,
MSGTX1, MSGTX2, CANCOD); if 'OK' CALL SST895 with (MSGSRC, MSGTYP, SCH,
REFSRC, MSGTX1, MSGTX2); END: DLTOVR *ALL + ZAPMBR x3.

### 2.2 SST582.RPG -- Main Program (738 lines)

Initialisation: CANCOD blank, WMHSRC='1 ', WMHTYP='SCH', WMDSRC='C';
MENUCTL chain; OPTIONE 0183 -> WBALN; DATE10 + DAT507 -> system date WSYSD;
delete leftover WRKLBLL1/WRKFIL records; WMTNUM=43. Subroutines: LDSFLE
(class chain + list), GETNSL (per-class students), GETMST (student phone),
GETPHN (school SMS contact), GETHHY (household phone), GETTYP (household
type to source code), INTDTL. Screens: SCR01 (selection + message display),
SCR02/SCR03 (student list), SCRN4 (footer).

### 2.3 SST582FM.DSPF -- Display File

SCRN1: "To Inform Lesson Delay By sch/Course"; school (YTRNUM), course code
(YGCSNM + description), school contact# (WTEPHN), Name Appeared in SMS
(TSNAM), message text display (WMHTXT 240A); command keys 02 school search,
03 school contact, 05 course search; banner "all SMS sent will be logged".
SCRN3 subfile: SEL, student number, name, start date, end date, mobile
phone, source type. SCRN2: subfile control. SCRN4: "Cmd 01 = Return", "Sel:
I=Class Details S=Student Class", "Cmd 07 = Accept".

## 3. Functional Specification

### 3.1 Start-up
Work-file leftovers deleted; template #43 loaded from MKTSMT (must exist --
missing surfaces as ERR,1 text; must be active 'A' -- ERR,9).

### 3.2 Selection screen (SCR01)
School (TBLSTR ERR,2; SGM527 authority ERR,1 when non-default), course
(SGMCCTL1 ERR,3), contact via GETPHN (MKTSTE 'S' one row auto; else SST862;
ERR,6 / ERR,7). Message assembled from template parts + contact block and
displayed.

### 3.3 Student list (LDSFLE / GETNSL / GETMST)
SGMCCTJ1 by course -> SGMCLSL1 (school+course, status 'A') -> SSTMTML2 per
class; skip finished (start = end) and expired (end <= system date,
non-zero). GETMST: own phone '+65' + CHKMBL (source 01), else GETHHY
household scan (source 02/03/04); no valid phone = not selectable.

### 3.4 Selection and staging (SCR02/SCR03, Cmd 07)
Balance check (ERR,5), empty list (ERR,4), 'S' -> SST604, 'I' -> SGM601,
'X' selects, other marks ERR,8. On accept: WRKLBL row + WRKFIL row (WFDAF1 =
assembled text, WFDAF2 blank) per selected student; final no-selection
check surfaces as ERR,9 text (source quirk); CANCOD = 'OK'.

### 3.5 Exit
Cmd 01 / return sets CANCOD = 'NK'; controller cleans up either way.

## 4. Logical Application Structure

- Presentation: SST582FM + popups (SGM526, SST862, SGM507, SST604, SGM601).
- Control: SST582CL.
- Processing: SST582.
- Data: reference files (read), per-run work files WRKLBL/WRKLBLL1/WRKFIL
  (write).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
Controller authenticates and sets up work files. Main program clears
leftover work records, loads template #43, validates school/course, resolves
the school contact, assembles and displays the message, walks the class
chain, loads eligible students with resolved phones, checks balance, and
presents the list. On accept it stages WRKLBL + WRKFIL and returns 'OK';
the controller calls SST895, then zaps the work-file members.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Menu] --> B[SGM580 auth check]
    B -->|not authorised| Z1[Exit]
    B -->|OK| C[Create and override work files]
    C --> D[Load template 43 and clear leftover work records]
    D --> E[Screen 1: enter school and course]
    E --> F{School and course valid, authorised}
    F -->|no| E
    F -->|yes| G[Resolve school contact phone]
    G --> H{Contact phone and name found}
    H -->|no| E
    H -->|yes| I[Assemble message with contact block]
    I --> J[Load active classes of course at school]
    J --> K[Load eligible students per class]
    K --> L{Balance covers count}
    L -->|no| E
    L -->|yes| M[Screen 2: student list, mark X, I, S]
    M --> N{Cmd 07 accept}
    N -->|no| M
    N -->|yes| O[Write WRKLBL and WRKFIL rows]
    O --> P[Return OK to controller]
    P --> Q[Controller calls SST895 to send SMS]
    Q --> R[Cleanup work files and exit]
```

## 6. Decision Logic

| Decision | True path | False path |
|---|---|---|
| SGM580 CANCOD = 'OK' | work-file setup | END |
| School = default school | skip SGM527 | SGM527 check (ERR,1) |
| MKTSTE 'S' count = 1 | auto-fill contact | SST862 popup |
| SMTSTS = 'A' | proceed | ERR,9 (missing: ERR,1 text) |
| Class status 'A' | include | skip |
| Student finished or expired | skip | include |
| Own phone '+65' + CHKMBL OK | source 01 | household fallback |
| Household phone valid | source 02/03/04 | row not selectable |
| WCNT <= WBALN | release list | ERR,5 |
| SEL = 'S' / 'I' / 'X' | enquiry / details / count | ERR,8 |
| CANCOD = 'OK' | controller calls SST895 | skip send |

## 7. State Transitions

INIT (work-file clear, template load) -> SCR01 (selection + message display)
-> LIST (subfile) -> STAGED (work files written) -> EXIT. No persistent
state changes; only per-run work files are written and zapped.

## 8. Business Rules

(Complete business rules, same as the Business Rules Wiki section 4.)

### BR-001: Single Fixed Message Template (#43)
Message always built from template #43 (hard-coded); missing template
surfaces as ERR,1 text; inactive template (SMTSTS <> 'A') gives ERR,9.
Text parts + contact block written per selected student. Source:
SST582.RPG (WMTNUM = 43; CHAIN MKTSMT).

### BR-002: Selection Is By School + Course
School (ERR,2) and course (ERR,3) both required and validated; no teacher
or date-range element. Source: SST582.RPG SCR01.

### BR-003: School Authority Check
SGM527 when the school differs from the default school; failure ERR,1.
Source: SST582.RPG SCR01.

### BR-004: School Contact Phone Resolution
MKTSTE type 'S': one row auto-fills; else SST862 popup; blank phone ERR,6;
blank name ERR,7. Source: SST582.RPG GETPHN.

### BR-005: Message Text Assembly
Complete message = template parts + contact block (phone + name embedded in
the second message part); displayed before listing. Source: SST582.RPG
SCR01 assembly (MSGTX1/MSGTX2, MSGTEL, TSCHM; SETON 81).

### BR-006: Class Selection Chain (Course -> Classes)
SGMCCTJ1 by course -> SGMCLSL1 (school+course, status 'A' only).
Source: SST582.RPG LDSFLE.

### BR-007: Student Eligibility -- Finished Students Excluded
Skip when start = end or (end <= system date and end <> 0).
Source: SST582.RPG GETNSL.

### BR-008: Student Phone Must Be a Valid Singapore Mobile
'+65' prefix (after '+' filter, stripped before validation) + CHKMBL.
Source: SST582.RPG GETMST.

### BR-009: Household Phone Fallback
SSTHHYL1 scan; first valid '+65' number; source 02/03/04 by F/M/G (GETTYP);
own = 01; no valid number = not selectable (15122; *STHHD commented out).
Source: SST582.RPG GETHHY/GETTYP.

### BR-010: Row Selection Supports Inspection Marks
'S' -> SST604; 'I' -> SGM601; 'X' selects; other marks ERR,8; blanks
cleared. Source: SST582.RPG SCR02 loop.

### BR-011: SMS Balance Must Cover the Selection
WCNT vs WBALN (ERR,5); empty list (ERR,4); no selection blocked (ERR,4
pre-check; final check reuses ERR,9 text). Source: SST582.RPG.

### BR-012: Staging, Not Sending, Happens in This Program
Cmd 07 writes WRKLBL + WRKFIL (WFDAF2 blank) rows; CANCOD = 'OK';
controller calls SST895. Message source '1 ', type 'SCH', recipient source
'C'. Source: SST582.RPG Cmd 07; SST582CL.

### BR-013: Work Files Are Per-Run and Cleaned Up
MBRGET/ADDMBR/ADDLFMBR + OVRDBF; DLTOVR + ZAPMBR on exit; startup delete of
leftovers. Source: SST582CL; SST582.RPG.

## 9. User Stories

(Complete user stories with acceptance criteria, same as
SST582-User-Stories.md.)

### US-001 | As a school user, I select the school and course for the
lesson delay message
So that all students of that course at that school are covered.
Acceptance criteria:
1. School number required and valid (ERR,2).
2. Course code required and valid (ERR,3).
3. Search helpers: school (Cmd 02), school contact (Cmd 03), course
   (Cmd 05).
Trace: SST582.RPG SCR01.

### US-002 | As a school user, I see the school contact that will appear in
the SMS
So that recipients see the correct sender contact.
Acceptance criteria:
1. Contact phone and "Name Appeared in SMS" shown.
2. One MKTSTE 'S' row fills them automatically; else SST862 popup.
3. Missing phone (ERR,6) or blank name (ERR,7) blocks.
4. The complete message (template #43 + contact block) is displayed before
   listing.
Trace: SST582.RPG GETPHN/SST862; message assembly; WMHTXT display.

### US-003 | As a school user, I see the eligible students of the course at
the school
So that I can choose who is notified of the delay.
Acceptance criteria:
1. Only active (status 'A') classes of the school+course considered.
2. Finished (start = end) or expired (end on/before system date) students
   not listed.
3. Rows show student number, name, course dates, phone, source type.
4. Empty result blocked (ERR,4 text).
Trace: SST582.RPG LDSFLE/GETNSL.

### US-004 | As a school user, the system resolves a valid Singapore mobile
number for each student
So that every listed row is actually deliverable.
Acceptance criteria:
1. Own phone used only if '+65' + CHKMBL valid.
2. Fallback scans household phones for the first valid number.
3. Source recorded as Student 01 / Father 02 / Mother 03 / Guardian 04.
4. No valid number means the row cannot be selected.
Trace: SST582.RPG GETMST/GETHHY/GETTYP.

### US-005 | As a school user, I can inspect class or student details
before sending
So that I select rows with confidence.
Acceptance criteria:
1. 'S' opens student-class enquiry (SST604).
2. 'I' opens class details (SGM601).
3. Inspection marks do not select the row; cleared afterwards.
Trace: SST582.RPG SCR02 loop; SCRN4 legend.

### US-006 | As a school user, I mark the students to message and confirm
the SMS balance
So that only the rows I marked receive the SMS within my balance.
Acceptance criteria:
1. Balance check vs OPTIONE 0183 (ERR,5).
2. 'X' selection only; other marks ERR,8.
3. No selection on accept is blocked.
Trace: SST582.RPG SCR02.

### US-007 | As a school user, I stage the selected students for sending
So that the staged message is transmitted by the send program.
Acceptance criteria:
1. One WRKLBL row + one WRKFIL row per selected student on accept.
2. Program returns OK; controller hands data to SST895.
3. Per-run work-file members removed afterwards.
Trace: SST582.RPG Cmd 07; SST582CL.

### US-008 | As a school user, I am restricted to schools I am authorised
for
So that I cannot send delay messages for schools I do not cover.
Acceptance criteria:
1. SGM580 'SCH' level 1 gate in the controller; failure exits.
2. Non-default school triggers SGM527; failure shows "You are not authorised
   to send sms for this store."
Trace: SST582CL; SST582.RPG SCR01 (ERR,1).

## 9A. Embedded ERD (Business View)

(Full ERD content, same as SST582-ERD.md.)

### Entity Overview

| Business Entity | Physical File | Key | Role |
|---|---|---|---|
| School | TBLSTR | store number | School validity/name |
| Course | SGMCCTL1 / SGMCCT / SGMCCTJ1 | course code | Course filter |
| School Course Class List | SGMCLSL1 | school + course | Active classes |
| Student Class Enrolment | SSTMTML2 | class, student | Eligible students |
| Student | SSTMST / SSTMSX | student number | Name, own mobile |
| Household Phone | SSTHHYL1 | household number | Fallback F/M/G |
| Store SMS Contact | MKTSTE | store, phone | Contact quoted |
| SMS Message Template | MKTSMT | template number | Template #43 |
| SMS Balance | OPTIONE | user, 0183 | Balance gate |
| Staged Student List | WRKLBL (L1) | run member | Selected students (write) |
| Staged Message | WRKFIL | run member, student | Per-student message (write) |

### Entity Relationships Diagram

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_COURSE_CLASS : "hosts"
    COURSE ||--o{ SCHOOL_COURSE_CLASS : "scheduled in"
    SCHOOL_COURSE_CLASS ||--o{ STUDENT_CLASS_ENROLMENT : "has enrolments"
    STUDENT ||--o{ STUDENT_CLASS_ENROLMENT : "enrolled in"
    STUDENT ||--o{ HOUSEHOLD_PHONE : "member of household"
    SCHOOL ||--o{ STORE_SMS_CONTACT : "contacted by"
    STORE_SMS_CONTACT ||--o{ STAGED_MESSAGE : "quoted in"
    SMS_MESSAGE_TEMPLATE ||--o{ STAGED_MESSAGE : "provides fixed text"
    STUDENT_CLASS_ENROLMENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    STAGED_STUDENT_LIST ||--|| STAGED_MESSAGE : "one message each"
```

### Relationship Descriptions
- School hosts / Course scheduled in School Course Class List: status 'A'
  classes of the entered pair are candidates (SGMCCTJ1 -> SGMCLSL1 chain).
- Class list has enrolments: SSTMTML2 rows with finished-course filters.
- Student enrolled / member of household: phone cascade as in S591.
- Contact, template, staging relationships as in the ERD document; note the
  contact block is embedded in the first text part and WFDAF2 is blank in
  this variant.

### Key Design Notes
- School+course variant of S591: different template (#43), no user text,
  different send program (SST895), WRKFIL second part blank.
- Message text is fully determined by template + contact block.

### Known Gaps
- Business file and work-file definitions not staged.
- SST895, SST862, SGM526, SGM507, CHKMBL not staged.
- SST895 vs SST951 functional difference: "Unable to determine from source
  code."

## 10. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | SGM580 level 1 (controller) | exit |
| V2 | Template #43 exists | ERR,1 text (reuse) |
| V3 | Template active | ERR,9 |
| V4 | School entered and exists | ERR,2 |
| V5 | School authority (SGM527) | ERR,1 |
| V6 | Course entered and exists | ERR,3 |
| V7 | Contact phone resolvable | ERR,6 |
| V8 | Contact name not blank | ERR,7 |
| V9 | Phone '+65' + CHKMBL, else household | row not selectable |
| V10 | List not empty | ERR,4 |
| V11 | Balance >= count | ERR,5 |
| V12 | Selection 'X' | ERR,8 |
| V13 | At least one selected on accept | ERR,4 / ERR,9 text (reuse) |

## 11. Business Objects

| Object | Carried by | Notes |
|---|---|---|
| Lesson-delay message | MSGTX1 + MSGTX2 | template #43 + contact block |
| Contact block | MSGTX2 (phone + name) | embedded in text |
| Eligible student row | SCRN3 subfile | SEL, student, name, dates, phone, source |
| Staged student / message | WRKLBL / WRKFIL | per run member |
| SMS balance | WBALN (OPTIONE 0183) | gate |

## 12. Database Analysis

| File | Access | Key used | Purpose |
|---|---|---|---|
| SST582FM | CF | - | Screens SCRN1-SCRN4 |
| MENUCTL | IF | 1 | Command key labels |
| OPTIONE | IF | 0183 | SMS balance |
| TBLSTR | IF | store | School name/validity |
| SGMCCTL1 | IF | course code | Course validity |
| SGMCCT / SGMCCTJ1 | IF | course | Course-to-class chain |
| SGMCLSL1 | IF | school+course | Active classes |
| SSTMSX / SSTMST | IF | student | Name, phone |
| SSTHHYL1 | IF | household | Household phones |
| SSTMTML2 | IF | class | Student-class list |
| MKTSMT | IF | template #43 | Fixed text |
| MKTSTE | IF | store | SMS contact |
| WRKLBLL1 / WRKFIL | UF | run member | Staging (write) |

### 12.1 ERD Diagram
See section 9A (embedded ERD) and SST582-ERD.md.

## 13. Data Flow

Menu -> SST582CL (SGM580; MBRGET/ADDMBR/ADDLFMBR; OVRDBF) -> SST582 (work
clear; template #43; SCR01 selection + contact + message display; LDSFLE
list; Cmd 07 WRKLBL/WRKFIL) -> CANCOD 'OK' -> SST582CL calls SST895 ->
DLTOVR + ZAPMBR -> menu.

## 14. User Interface Analysis

### SCRN1 -- Selection Screen
"To Inform Lesson Delay By sch/Course" header; school (YTRNUM), course code
(YGCSNM) + description, school contact# (WTEPHN), Name Appeared in SMS
(TSNAM), message display (WMHTXT); command keys 02/03/05; SMS-logging
banner.

### SCRN2 / SCRN3 -- Student List
Subfile: SEL, student number, name, course start, course end, mobile phone,
source type. Cmd 01 return, Cmd 07 accept (when list loaded).

### SCRN4 -- Footer
"Cmd 01 = Return", "Sel: I=Class Details S=Student Class", "Cmd 07 =
Accept".

## 15. Reports

None. No printed output; deliverable is the staged SMS work files.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose |
|---|---|---|
| SGM580 | SST582CL | Auth gate |
| MBRGET / ADDMBR / ADDLFMBR | SST582CL | Work-file members |
| SST582 | SST582CL | Main program |
| SST895 | SST582CL | SMS send hand-off |
| SGM526 | SST582 | School search (Cmd 02) |
| SGM527 | SST582 | School authority |
| SST862 | SST582 | Contact popup (Cmd 03) |
| SGM507 | SST582 | Course search (Cmd 05) |
| SST604 | SST582 | Student-class enquiry ('S') |
| SGM601 | SST582 | Class details ('I') |
| CHKMBL | SST582 | Mobile validity |
| DATE10 / DAT507 | SST582 | Date utilities |
| ZAPMBR | SST582CL | Cleanup |

### 16.2 Display Files

SST582FM (SCRN1, SCRN2, SCRN3, SCRN4).

## 17. Error Handling

| # | Message (as in source) | Trigger |
|---|---|---|
| 01 | You are not authorised to send sms for this store. | SGM527 fail; also displayed when template #43 is missing (index reuse) |
| 02 | Please enter a valid school code. | School blank/invalid |
| 03 | Pls enter valid course code. | Course blank/invalid |
| 04 | There is no record selected for SMS to be sent. | Empty list / no selection (pre-check) |
| 05 | SMS bal qty is not sufficient for this class to send message. | WCNT > WBALN |
| 06 | Contact phone number not found.Pls check SMS school contact file. | No contact after popup |
| 07 | School name is blank, check School Contac# ! | Blank contact name |
| 08 | Pls use 'X' to select student. | Wrong selection mark |
| 09 | Template Message is not active, not allow to send. | SMTSTS <> 'A'; also displayed by the final no-selection check on accept (index reuse) |

## 18. Security

- SGM580 gate in controller ('SCH', minimum level 1).
- SGM527 school authority for non-default schools.
- Balance control via OPTIONE.
- Banner: all SMS are logged; user responsible for contents.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    M[Menu] --> CLP[SST582CL]
    CLP --> SGM580[SGM580]
    CLP --> MBR[MBRGET / ADDMBR / ADDLFMBR]
    CLP --> MAIN[SST582]
    MAIN --> SGM526[SGM526]
    MAIN --> SGM527[SGM527]
    MAIN --> SST862[SST862]
    MAIN --> SGM507[SGM507]
    MAIN --> SST604[SST604]
    MAIN --> SGM601[SGM601]
    MAIN --> CHKMBL[CHKMBL]
    MAIN --> DATE10[DATE10 / DAT507]
    CLP --> SST895[SST895]
    CLP --> ZAP[ZAPMBR]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    SST582CL --> SST582
    SST582 --> SST582FM
    SST582CL --> SGM580
    SST582CL --> SST895
    SST582 --> MKTSMT
    SST582 --> MKTSTE
    SST582 --> SGMCCTJ1
    SST582 --> SGMCLSL1
    SST582 --> SSTMTML2
    SST582 --> SSTMST
    SST582 --> SSTHHYL1
    SST582 --> WRKLBL
    SST582 --> WRKFIL
    SST582 --> TBLSTR
    SST582 --> OPTIONE
```

## 21. Logical Architecture

CL controller (auth + work-file lifecycle + send) / RPG processor
(selection validation, class chain, phone resolution, staging) / file layer
(reference read, per-run write). Structurally the school+course variant of
S591 with a fixed message (no text entry screen).

## 22. Diagram Index

| Figure | Topic | Mermaid source |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependencies | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD (business view) | section 9A |

## 23. Technical Observations

### 23.1 Code Complexity
738 lines, single selection screen, one listing path; simpler than S591
(no text entry, no on-demand branch).

### 23.2 Notable Patterns
Per-run work-file members; two-level phone cascade; hard-coded template
#43; contact block embedded in the first message part (WFDAF2 blank).

### 23.3 Missing Documentation
SST895, SST862, SGM526, SGM507, CHKMBL not staged; menu path absent; SST895
vs SST951 difference undocumented.

### 23.4 Commented-out / removed code and index reuse
- 15122: *STHHD file spec and related GETHHY lines commented out (household
  read moved to SSTHHYL1).
- Missing template #43 raises ERR,1 ("not authorised...") text -- index
  reuse, misleading message.
- Final no-selection check on accept raises ERR,9 ("template not active...")
  text -- index reuse, misleading message.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| OPTIONE | Not found |
| TBLSTR | Not found |
| SGMCCTL1 / SGMCCT / SGMCCTJ1 | Not found |
| SGMCLSL1 | Not found |
| SSTMSX / SSTMST / SSTHHYL1 | Not found |
| SSTMTML2 | Not found |
| MKTSMT / MKTSTE | Not found |
| WRKLBL / WRKLBLL1 / WRKFIL | Not found (definitions) |

### A.2 Programs

| Program | Mark |
|---|---|
| SST582 / SST582CL | Available (staged in this folder) |
| SGM580 | Available (CTLSRC / _SUBPROGRAMS) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Not found (staged copies in _SUBPROGRAMS; source library unconfirmed) |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| SST604 | Available (staged in _SUBPROGRAMS) |
| SGM601 | Available (staged in _SUBPROGRAMS) |
| SST862 / SST895 / SGM526 / SGM507 / CHKMBL | **Not found** |
| DATE10 / DAT507 | Available (CTLSRC / _SUBPROGRAMS) |

### A.3 Display Files

| File | Mark |
|---|---|
| SST582FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary
3 staged files in module folder. Not found: SST862, SST895, SGM526, SGM507,
CHKMBL (called programs) and all business file definitions except staged
sub-program references.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST582CL.CLP | 51 | 01_SOURCE_FILE\SST582CL_Inform_Lesson_Delay_By_SchCourse\ |
| SST582.RPG | 738 | same folder |
| SST582FM.DSPF | 180 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S594 (SST582) from staged source, per S501-S600 build instructions |

## Appendix D: Program Call Matrix

### SST582CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Auth gate | _SUBPROGRAMS (CTLSRC) |
| MBRGET / ADDMBR / ADDLFMBR | Work-file members | _SUBPROGRAMS (library unconfirmed) |
| SST582 | Main program | this folder |
| SST895 | SMS send | Not found |
| ZAPMBR | Cleanup | _SUBPROGRAMS (library unconfirmed) |

### SST582.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM526 | School search | Not found |
| SGM527 | School authority | _SUBPROGRAMS |
| SST862 | Contact popup | Not found |
| SGM507 | Course search | Not found |
| SST604 | Student-class enquiry | _SUBPROGRAMS |
| SGM601 | Class details | _SUBPROGRAMS |
| CHKMBL | Mobile validity | Not found |
| DATE10 / DAT507 | Dates | _SUBPROGRAMS (CTLSRC) |

---

*End of SST582 Functional Specification (Business View v2.0) -- Module S594*

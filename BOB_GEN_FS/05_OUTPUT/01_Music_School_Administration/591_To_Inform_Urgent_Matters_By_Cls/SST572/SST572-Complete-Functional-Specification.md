# SST572 -- To Inform Urgent Matters - By Cls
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

SST572 ("To Inform Urgent Matters - By Cls") lets a school user compose an
urgent-matter SMS and stage it for sending to the eligible students of one
class. The message is always built from fixed SMS template #33 plus user
entered text. Student eligibility is derived from the student-class list;
phone numbers resolve via a two-level cascade (student own, then household)
with a Singapore mobile rule. On accept, selected students and per-student
message rows are written to per-run work files; the controller program then
hands them to the SMS send program (SST951).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST572CL.CLP | 54 | Controller: auth, work-file setup, send hand-off, cleanup |
| SST572.RPG | 846 | Main program: screens, validation, list, staging |
| SST572FM.DSPF | 246 | Display file: SCRN0..SCRN4 |

### 1.2 Scope

In scope: all behaviour of the three staged files above. Out of scope: the
internal behaviour of called programs (SST951, SST862, SGM601, SGM602, CHKMBL,
SST509), the template #33 text content (data), and the menu definition that
launches this module.

## 2. Program Overview

### 2.1 SST572CL.CLP -- Controller

1. RTVUSRPRF retrieves the current user.
2. Calls SGM580 with ('SCH', user, MINLVL=1, INNBR, USRLVL, PRGNM='SST572',
   CANCOD, STRNUM, SPELVL); if CANCOD is not 'OK' the program ends.
3. MBRGET allocates a work-file member name; ADDMBR adds it to WRKLBL and
   WRKFIL, ADDLFMBR adds it to WRKLBLL1; OVRDBF overrides all three files.
4. Calls SST572 with 10 parameters (user number, store number, message source,
   message type, reference, school, text 1, text 2, cancel code).
5. If SST572 returned 'OK', calls SST951 with (MSGSRC, MSGTYP, SCH, REFSRC,
   MSGTX1, MSGTX2) to send the SMS batch.
6. END label: DLTOVR *ALL and ZAPMBR of the three work-file members.

### 2.2 SST572.RPG -- Main Program (846 lines)

Subroutines: LDSFLE (load student list), GETNSL (per-class student rows),
GETMST (student phone resolution), GETPHN (school SMS contact), GETHHY
(household phone), GETTYP (household type to source code), INTDTL (row
initialisation). Screens: SCR00 (message text), SCR01 (class selection),
SCR02/SCR03 (student list control + subfile), SCRN4 (footer).

### 2.3 SST572FM.DSPF -- Display File

SCRN0: message text entry (YTXT2H required). SCRN1: class screen with
command keys (02 class search SGM602, 03 school contact SST862, 05 class view
SGM601). SCRN2/SCRN3: student list (SEL, student number, name, course
start/end, mobile phone, source type). SCRN4: footer with Cmd 01 / Cmd 07.

## 3. Functional Specification

### 3.1 Message text entry (SCR00)
Template #33 is loaded from MKTSMT at start and its text split into MSG01,
MSG02, MSG03. The user must enter message text (YTXT2H); blank is rejected
(ERR,12). The entered text becomes part of the complete SMS text.

### 3.2 Class selection (SCR01)
User enters a class number. Validation: not blank (ERR,2), exists in SGMCLS
(ERR,3), school authority via SGM527 when the class school differs from the
default school (ERR,1). The school SMS contact is resolved by GETPHN; if not
uniquely resolved the SST862 popup is offered (ERR,7 / ERR,10).

### 3.3 Student list build (LDSFLE / GETNSL / GETMST)
Students of the class are read from SSTMTML2. Finished (start = end) and
expired (end on/before system date) rows are skipped; future-start rows are
included (amendment 180420). For each student, GETMST resolves the phone:
own phone must be '+65' prefix and CHKMBL valid (source 01); otherwise
GETHHY/GETHHY scans household phones (SSTHHYL1) and uses the first valid
'+65' number with source 02/03/04 per household type F/M/G. Rows without a
valid phone cannot be selected.

### 3.4 Selection and staging (SCR02/SCR03, Cmd 07)
Balance check WCNT vs WBALN (ERR,5); empty list (ERR,4); no selection
(ERR,6); selection must be 'X' (ERR,8). On accept, one WRKLBL row and one
WRKFIL row (WFDAF1 = full text, WFDAF2 = contact block) are written per
selected student and CANCOD = 'OK'.

### 3.5 Exit
Cmd 01 or return sets CANCOD = 'NK'; the controller cleans up work files
either way.

## 4. Logical Application Structure

- Presentation: SST572FM (SCRN0-SCRN4), command-key popups (SGM602, SST862,
  SGM601).
- Control: SST572CL (auth + work-file lifecycle + send hand-off).
- Processing: SST572 (validation, eligibility, phone resolution, staging).
- Data: MKTSMT, MKTSTE, TBLSTR, SGMCLS/SGMCLJ/SGMCCU, SSTMTML2, SSTMST,
  SSTHHYL1, OPTIONS/OPTIONE, WRKLBL/WRKLBLL1/WRKFIL.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
Controller authenticates (SGM580), sets up per-run work files, calls the main
program. The main program loads template #33, takes the message text, takes
the class, validates school authority and contact phone, builds the eligible
student list with resolved phones, checks balance, and lets the user mark
rows 'X'. On accept it stages WRKLBL + WRKFIL and returns 'OK'; the controller
calls SST951 to transmit, then zaps the work-file members.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Menu] --> B[SGM580 auth check]
    B -->|not authorised| Z1[Exit]
    B -->|OK| C[Create and override work files]
    C --> D[Screen 0: enter message text]
    D --> E[Screen 1: enter class number]
    E --> F{Class valid and authorised}
    F -->|no| E
    F -->|yes| G[Resolve school contact phone]
    G --> H{Contact phone found}
    H -->|no| E
    H -->|yes| I[Load eligible students for class]
    I --> J{Balance covers count}
    J -->|no| E
    J -->|yes| K[Screen 2: student list, mark X]
    K --> L{Cmd 07 accept}
    L -->|no| K
    L -->|yes| M[Write WRKLBL and WRKFIL rows]
    M --> N[Return OK to controller]
    N --> O[Controller calls SST951 to send SMS]
    O --> P[Cleanup work files and exit]
```

## 6. Decision Logic

| Decision | True path | False path |
|---|---|---|
| SGM580 CANCOD = 'OK' | proceed to work-file setup | END (exit) |
| Class school = default school | no authority call | SGM527 check (ERR,1) |
| MKTSTE 'S' count = 1 | auto-fill contact phone/name | SST862 popup |
| SMTSTS = 'A' | template usable | ERR,9 |
| Student course finished or expired | skip row | include row |
| Student phone '+65' and CHKMBL OK | source 01, selectable | household fallback |
| Household phone valid | source 02/03/04, selectable | row not selectable |
| WCNT <= WBALN | release list screen | ERR,5 |
| SEL = 'X' | count for send | ERR,8 (other marks) / clear (blank) |
| SST572 CANCOD = 'OK' | controller calls SST951 | skip send |

## 7. State Transitions

Screen flow states: INIT (template load) -> SCR00 (text) -> SCR01 (class) ->
LIST (subfile) -> STAGED (work files written) -> EXIT. There are no persistent
state changes: the module writes only to per-run work files which are zapped
after the run.

## 8. Business Rules

(Complete business rules, same as the Business Rules Wiki section 4.)

### BR-001: Single Fixed Message Template (#33)
The message is always built from SMS message template #33, hard-coded. The
template text is split into MSG01/MSG02/MSG03; parts 1 and 2 form the text
written to each student's message record. The template must exist (ERR,11) and
be active, SMTSTS = 'A' (ERR,9).
Source: SST572.RPG (WMTNUM = 33; CHAIN MKTSMT).

### BR-002: Message Text Must Be Entered
The user must type message text (YTXT2H) before proceeding; blank is
rejected. Source: SST572.RPG SCR00 (ERR,12).

### BR-003: One Class per Message Run
One class number per run; blank (ERR,2) or non-existent (ERR,3) classes are
rejected against SGMCLS. Source: SST572.RPG SCR01.

### BR-004: School Authority Check When Class Is Outside Default School
If the class school differs from the user's default school, SGM527 verifies
authority; failure blocks with ERR,1. Source: SST572.RPG SCR01.

### BR-005: School Contact Phone Is Resolved Automatically, With Fallback
GETPHN reads MKTSTE type 'S' for the class school: exactly one row fills the
contact phone and "name appeared in SMS"; otherwise the SST862 popup is used.
No phone (ERR,7) or blank name (ERR,10) blocks sending.
Source: SST572.RPG GETPHN + SST862 calls.

### BR-006: Student Eligibility -- Completed and Expired Students Excluded
Students whose start = end or whose end date is on/before the system date are
skipped. Source: SST572.RPG LDSFLE/GETNSL.

### BR-007: Future-Start Students Are Included (Amendment 180420)
The earlier future-start skip (250815) is commented out (18040C); future-start
students are now listed. Source: SST572.RPG LDSFLE.

### BR-008: Student Phone Must Be a Valid Singapore Mobile
Own phone usable only if '+65' prefix (after '+' filter) and CHKMBL-valid.
Source: SST572.RPG GETMST.

### BR-009: Household Phone Fallback
When the own phone is unusable, household phones (SSTHHYL1) are scanned; the
first '+65' + CHKMBL-valid number is used; source code is Father 02, Mother
03, Guardian 04 by SHYTYP (GETTYP); student own = 01. No valid number means
the row cannot be selected. Source: SST572.RPG GETHHY/GETTYP (15122).

### BR-010: Age Limit Check Code Is Disabled
The OPTIONS 8220 age-limit filter (via SST509) exists only as commented-out
code (16074C); age does not filter the list in current behaviour.
Source: SST572.RPG 16074C block.

### BR-011: SMS Balance Must Cover the Selection
Selectable count (WCNT) must not exceed the user SMS balance (WBALN, OPTIONE
0183); otherwise ERR,5. On accept, at least one row must be selected (ERR,6).
Source: SST572.RPG.

### BR-012: Selection Mark Must Be 'X'
Only 'X' rows are accepted; other non-blank marks give ERR,8; blank marks are
cleared. Source: SST572.RPG SCR03 loop.

### BR-013: Staging, Not Sending, Happens in This Program
On accept: WRKLBL row (student, phone, class, teacher, times) + WRKFIL row
(WFDAF1 = text, WFDAF2 = contact block) per selected student; CANCOD = 'OK';
controller then calls SST951. Message source '1 ', type 'SCH', recipient
source 'C'. Source: SST572.RPG Cmd 07; SST572CL.

### BR-014: Work Files Are Per-Run and Cleaned Up
MBRGET/ADDMBR/ADDLFMBR allocate a unique member; OVRDBF overrides; after the
run DLTOVR + ZAPMBR x3. The program also deletes leftover work-file records at
start. Source: SST572CL; SST572.RPG startup.

## 9. User Stories

(Complete user stories with acceptance criteria, same as
SST572-User-Stories.md.)

### US-001 | As a school user, I enter the urgent-matter message text
So that students of a class are informed of the same message.
Acceptance criteria:
1. The first screen shows the fixed template text (template #33) and a
   required message text entry field.
2. Leaving the text blank and pressing Enter shows "Please enter message
   text." and keeps me on the screen.
3. The text I enter is appended to the fixed template parts to form the
   complete SMS text written for each selected student.
Trace: SST572.RPG SCR00 (YTXT2H required, ERR,12).

### US-002 | As a school user, I select one class for the message
So that the message reaches exactly the students of that class.
Acceptance criteria:
1. The class number entry is required; blank is rejected ("Please enter a
   valid class code.").
2. A class number not in the class master is rejected ("Class does not
   exist.").
3. Only one class can be processed per run.
Trace: SST572.RPG SCR01 (ERR,2 / ERR,3).

### US-003 | As a school user, I see the list of students of the class who
can receive the message
So that I can choose who is notified.
Acceptance criteria:
1. Finished (start = end) or expired (end on/before system date) students are
   not listed.
2. Students with a future course start date are listed (amendment 180420).
3. Each row shows student number, name, course dates, the mobile phone that
   will be used, and the phone source type.
4. An empty or fully ineligible class shows "There is no record in the list."
   and sending cannot proceed.
Trace: SST572.RPG LDSFLE/GETNSL; 18040C; ERR,4.

### US-004 | As a school user, the system resolves a valid Singapore mobile
number for each student
So that every listed row is actually deliverable.
Acceptance criteria:
1. A student's own phone is used only if it starts with '+65' (after the '+'
   filter) and passes the CHKMBL check.
2. If the own phone is blank or invalid, household phones are checked in
   order; the first valid '+65' number is used.
3. The phone source is Student 01, Father 02, Mother 03 or Guardian 04.
4. A student with no valid own or household number cannot be selected.
Trace: SST572.RPG GETMST/GETHHY/GETTYP (15122, SSTHHYL1).

### US-005 | As a school user, I confirm the SMS balance is sufficient
So that I do not commit to sending more messages than my balance allows.
Acceptance criteria:
1. The selectable count is compared with my SMS balance (OPTIONE 0183) before
   the list is released.
2. If the balance is lower, "SMS bal qty is not sufficient..." is shown and I
   return to the selection screen.
Trace: SST572.RPG (WCNT vs WBALN, ERR,5).

### US-006 | As a school user, I mark the students to message and stage them
for sending
So that only the rows I marked receive the SMS.
Acceptance criteria:
1. Rows are marked 'X'; any other mark is rejected ("Pls use 'X' to select
   student.").
2. Accepting with no row marked shows "There is no record selected for SMS to
   be sent."
3. On accept, one WRKLBL row and one WRKFIL row (text + contact block) are
   written per selected student.
4. The program returns OK; the controller hands the staged data to SST951 and
   removes the work-file members afterwards.
Trace: SST572.RPG Cmd 07 (ERR,6 / ERR,8); SST572CL.

### US-007 | As a school user, I am restricted to classes I am authorised for
So that I cannot message students at schools I do not cover.
Acceptance criteria:
1. The controller checks user authority (SGM580 'SCH' level 1) before any
   screen; failure exits the program.
2. A class in a non-default school triggers the SGM527 check; failure shows
   "You are not authorised to send sms for this store."
Trace: SST572CL; SST572.RPG SCR01 (ERR,1).

### US-008 | As a school user, I can inspect the class or the school contact
before sending
So that the message shows the correct contact to recipients.
Acceptance criteria:
1. The contact phone and "name appeared in SMS" are shown; one SMS contact in
   MKTSTE fills them automatically, otherwise the SST862 popup is offered.
2. Missing phone (ERR,7) or blank name (ERR,10) blocks sending.
3. Class helpers (SGM601 view, SGM602 search, SST862 contact) are available
   from the class screen command keys.
Trace: SST572.RPG GETPHN/SST862 calls; SCRN1 command keys.

## 9A. Embedded ERD (Business View)

(Full ERD content, same as SST572-ERD.md.)

### Entity Overview

| Business Entity | Physical File | Key | Role |
|---|---|---|---|
| School | TBLSTR | store number | Class school validity/name |
| Class | SGMCLS (+SGMCLJ, SGMCCU) | class number | Target class |
| Student Class Enrolment | SSTMTML2 | class, student | Eligible-student source |
| Student | SSTMST / SSTMSX | student number | Name, own mobile |
| Household Phone | SSTHHYL1 | household number | Fallback mobile F/M/G |
| Store SMS Contact | MKTSTE | store, phone | Contact shown in SMS |
| SMS Message Template | MKTSMT | template number | Fixed template #33 |
| SMS Balance | OPTIONE | user, 0183 | Balance gate |
| Staged Student List | WRKLBL (L1) | run member | Selected students (write) |
| Staged Message File | WRKFIL | run member, student | Per-student message (write) |

### Entity Relationships Diagram

```mermaid
erDiagram
    SCHOOL ||--o{ CLASS : "hosts"
    CLASS ||--o{ STUDENT_CLASS_ENROLMENT : "has enrolments"
    STUDENT ||--o{ STUDENT_CLASS_ENROLMENT : "enrolled in"
    STUDENT ||--o{ HOUSEHOLD_PHONE : "member of household"
    SCHOOL ||--o{ STORE_SMS_CONTACT : "contacted by"
    STORE_SMS_CONTACT ||--o{ STAGED_MESSAGE : "quoted in"
    SMS_MESSAGE_TEMPLATE ||--o{ STAGED_MESSAGE : "provides fixed text"
    STUDENT_CLASS_ENROLMENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    STAGED_STUDENT_LIST ||--|| STAGED_MESSAGE : "one message each"
```

### Relationship Descriptions
- School hosts Class: the run targets one class; its school drives authority
  and contact resolution.
- Class has enrolments: SSTMTML2 rows under the class are the candidate set
  with date filters.
- Student enrolled in Class: enrolment rows reference the student master for
  name, phone, household.
- Student member of Household: household phones are the fallback with
  F/M/G-derived source code.
- School contacted by Store SMS Contact: MKTSTE type 'S'; exactly one row
  required for auto-resolution.
- Template provides fixed text: #33 text prepended to user text per message
  row.
- Enrolment selected into Staged Student List: 'X' rows copied to WRKLBL.
- One message each: every staged student has one WRKFIL row.

### Key Design Notes
- Write side is ephemeral (per-run members, zapped after send).
- Two-level phone cascade with '+65' + CHKMBL rule.
- Household reading per 15122 (SSTHHYL1); *STHHD commented out.
- Age-limit filter only as commented code (16074C).

### Known Gaps
- SST951, SST862, SGM601, SGM602, CHKMBL, SST509 not staged: "Unable to
  determine from source code."
- WRKLBL/WRKLBLL1/WRKFIL definitions not staged; layout inferred from writes.
- Template #33 content is runtime data.

## 10. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | SGM580 level 1 (controller) | exit |
| V2 | Message text entered | ERR,12 |
| V3 | Class number entered | ERR,2 |
| V4 | Class exists | ERR,3 |
| V5 | School authority (SGM527) for non-default school | ERR,1 |
| V6 | Template #33 exists | ERR,11 |
| V7 | Template active | ERR,9 |
| V8 | Contact phone resolvable | ERR,7 |
| V9 | Contact name not blank | ERR,10 |
| V10 | Phone '+65' + CHKMBL, else household fallback | row not selectable |
| V11 | Balance >= selectable count | ERR,5 |
| V12 | List not empty | ERR,4 / ERR,6 |
| V13 | Selection 'X' | ERR,8 |

## 11. Business Objects

| Object | Carried by | Notes |
|---|---|---|
| Urgent-matter message | WMHTX1/WMHTX2 + MSGTX1/MSGTX2 | template #33 + user text |
| Contact block | MSGTX2 (phone + name) | appended to each message |
| Eligible student row | SCRN3 subfile | SEL, student, name, dates, phone, source |
| Staged student | WRKLBL row | per run member |
| Staged message | WRKFIL row | per selected student |
| SMS balance | WBALN (OPTIONE 0183) | gate before send |

## 12. Database Analysis

| File | Access | Key used | Purpose |
|---|---|---|---|
| SST572FM | CF | - | Screens SCRN0-SCRN4 |
| MENUCTL | IF | 1 | Command key labels |
| OPTIONS | IF | 8220 | Age limit (legacy, disabled) |
| OPTIONE | IF | 0183 | SMS balance |
| TBLSTR | IF | store | School name/validity |
| SGMCLS | IF | class | Class master check |
| SGMCLJ / SGMCLJL1 | IF | class | Schedule: teacher, times |
| SGMCCU | IF | class-unit | Class-unit details |
| SSTMSX | IF | student | Student cross reference |
| SSTMST | IF | student | Name, phone |
| SSTHHYL1 | IF | household | Household phones |
| SSTMTML2 | IF | class | Student-class list |
| MKTSMT | IF | template #33 | Fixed message text |
| MKTSTE | IF | store | SMS contact (type 'S') |
| WRKLBLL1 | UF | run member | Staged student list (write) |
| WRKFIL | UF | run member | Staged messages (write) |

### 12.1 ERD Diagram
See section 9A (embedded ERD) and SST572-ERD.md.

## 13. Data Flow

Menu -> SST572CL (SGM580 auth; MBRGET/ADDMBR/ADDLFMBR; OVRDBF) -> SST572
(SCR00 text; SCR01 class + contact; LDSFLE list; Cmd 07 WRKLBL/WRKFIL writes)
-> CANCOD 'OK' -> SST572CL calls SST951 (MSGSRC, MSGTYP, SCH, REFSRC,
MSGTX1, MSGTX2) -> DLTOVR + ZAPMBR -> menu.

## 14. User Interface Analysis

### SCRN0 -- Message Text Entry
Displays template text and YTXT2H (required). Blank blocks progression.

### SCRN1 -- Class Selection
Class number entry; school number/name (read-only); command keys: 02 class
search (SGM602), 03 school contact (SST862), 05 class view (SGM601); contact
phone and "name appeared in SMS" display.

### SCRN2 / SCRN3 -- Student List
Subfile rows: SEL (X/I flags), student number, name, course start, course end,
mobile phone, source type. Cmd 01 return, Cmd 07 accept (enabled when list
loaded).

### SCRN4 -- Footer
Command key legend and message area.

## 15. Reports

None. The module produces no printed output; the deliverable is the staged
SMS work files.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose |
|---|---|---|
| SGM580 | SST572CL | Auth gate |
| MBRGET / ADDMBR / ADDLFMBR | SST572CL | Work-file members |
| SST572 | SST572CL | Main program |
| SST951 | SST572CL | SMS send hand-off |
| SGM527 | SST572 | School authority |
| SST862 | SST572 | Contact popup |
| SGM601 | SST572 | Class view |
| SGM602 | SST572 | Class search |
| SST509 | SST572 | Age-limit (disabled path) |
| CHKMBL | SST572 | Mobile validity |
| DATE10 / DAT507 | SST572 | Date utilities |
| ZAPMBR | SST572CL | Work-file cleanup |

### 16.2 Display Files

SST572FM (SCRN0, SCRN1, SCRN2, SCRN3, SCRN4).

## 17. Error Handling

| # | Message (as in source) | Trigger |
|---|---|---|
| 01 | You are not authorised to send sms for this store. | SGM527 fail |
| 02 | Please enter a valid class code. | Blank/invalid class |
| 03 | Class does not exist. | SGMCLS miss |
| 04 | There is no record in the list. | Empty list |
| 05 | SMS bal qty is not sufficient for this class to send message. | WCNT > WBALN |
| 06 | There is no record selected for SMS to be sent. | No 'X' selection |
| 07 | Contact phone number not found. Pls check SMS school contact file. | No contact |
| 08 | Pls use 'X' to select student. | Wrong selection mark |
| 09 | Template Message is not active, not allow to send. | SMTSTS <> 'A' |
| 10 | Store name is blank, check store contact# ! | Blank contact name |
| 11 | Template Message does not exist. | MKTSMT miss |
| 12 | Please enter message text. | YTXT2H blank |

## 18. Security

- SGM580 gate in the controller ('SCH', minimum level 1).
- SGM527 school authority for non-default schools.
- Balance control via OPTIONE.
- Banner: all SMS are logged; user responsible for contents.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    M[Menu] --> CLP[SST572CL]
    CLP --> SGM580[SGM580]
    CLP --> MBR[MBRGET / ADDMBR / ADDLFMBR]
    CLP --> MAIN[SST572]
    MAIN --> SGM527[SGM527]
    MAIN --> SST862[SST862]
    MAIN --> SGM601[SGM601]
    MAIN --> SGM602[SGM602]
    MAIN --> CHKMBL[CHKMBL]
    MAIN --> DATE10[DATE10 / DAT507]
    CLP --> SST951[SST951]
    CLP --> ZAP[ZAPMBR]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    SST572CL --> SST572
    SST572 --> SST572FM
    SST572CL --> SGM580
    SST572CL --> SST951
    SST572 --> MKTSMT
    SST572 --> MKTSTE
    SST572 --> SSTMTML2
    SST572 --> SSTMST
    SST572 --> SSTHHYL1
    SST572 --> WRKLBL
    SST572 --> WRKFIL
    SST572 --> TBLSTR
    SST572 --> SGMCLS
    SST572 --> OPTIONE
```

## 21. Logical Architecture

Three tiers: CL controller (auth + lifecycle), RPG screen processor
(validation + resolution + staging), and a file layer split into reference
(read-only), staging (per-run write), and downstream send (SST951). No
persistent state is created by this module.

## 22. Diagram Index

| Figure | Topic | Mermaid source |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependencies | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD (business view) | section 9A |

## 23. Technical Observations

### 23.1 Code Complexity
846-line fixed-format RPG with 7 subroutines and 5 screen states; moderate
complexity concentrated in GETMST/GETHHY phone resolution.

### 23.2 Notable Patterns
Per-run work-file members (MBRGET/ADDMBR/ZAPMBR); two-level phone cascade;
hard-coded template #33; commented-out legacy paths (*STHHD, 250815 skip,
16074C age limit).

### 23.3 Missing Documentation
Called programs SST951, SST862, SGM601, SGM602, CHKMBL, SST509 are not
staged; menu path not in staged source.

### 23.4 Commented-out / removed code
- Line 29 (15122 prefix): *STHHD file spec commented out (household read moved
  to SSTHHYL1).
- 250815 future-start skip commented out (18040C) -- future-start students now
  included.
- 16074C age-limit block (lines 653-700) fully commented out.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| OPTIONS / OPTIONE | Not found |
| TBLSTR | Not found |
| SGMCLS / SGMCLJ / SGMCLJL1 / SGMCCU | Not found |
| SSTMSX / SSTMST / SSTHHYL1 | Not found |
| SSTMTML2 | Not found |
| MKTSMT / MKTSTE | Not found |
| WRKLBL / WRKLBLL1 / WRKFIL | Not found (definitions) |

### A.2 Programs

| Program | Mark |
|---|---|
| SST572 / SST572CL | Available (staged in this folder) |
| SGM580 | Available (CTLSRC / _SUBPROGRAMS) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Not found (staged copies in _SUBPROGRAMS; source library unconfirmed) |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| SST508 | Available (staged in _SUBPROGRAMS) |
| SST509 | Available (staged in _SUBPROGRAMS) |
| SST862 / SST951 / SGM601 / SGM602 / CHKMBL | **Not found** |
| DATE10 / DAT507 | Available (CTLSRC / _SUBPROGRAMS) |

### A.3 Display Files

| File | Mark |
|---|---|
| SST572FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary
3 staged files in module folder. Not found: SST862, SST951, SGM601, SGM602,
CHKMBL (called programs) and all business file definitions except staged
sub-program references.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST572CL.CLP | 54 | 01_SOURCE_FILE\SST572CL_To_Inform_Urgent_Matters_By_Cls\ |
| SST572.RPG | 846 | same folder |
| SST572FM.DSPF | 246 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S591 (SST572) from staged source, per S501-S600 build instructions |

## Appendix D: Program Call Matrix

### SST572CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Auth gate | _SUBPROGRAMS (CTLSRC) |
| MBRGET / ADDMBR / ADDLFMBR | Work-file members | _SUBPROGRAMS (library unconfirmed) |
| SST572 | Main program | this folder |
| SST951 | SMS send | Not found |
| ZAPMBR | Cleanup | _SUBPROGRAMS (library unconfirmed) |

### SST572.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM527 | School authority | _SUBPROGRAMS |
| SST862 | Contact popup | Not found |
| SGM601 | Class view | _SUBPROGRAMS |
| SGM602 | Class search | Not found |
| SST509 | Age limit (disabled) | _SUBPROGRAMS |
| CHKMBL | Mobile validity | Not found |
| DATE10 / DAT507 | Dates | _SUBPROGRAMS (CTLSRC) |

---

*End of SST572 Functional Specification (Business View v2.0) -- Module S591*

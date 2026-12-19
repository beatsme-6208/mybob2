# SST580 -- To Inform Urgent Matters By Tchr#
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

SST580 ("To Inform Urgent Matters By Tchr#") lets a school user compose an
urgent-matter SMS and stage it for sending to students across the classes of
one teacher for one course over a date range. The message is built from fixed
SMS template #33 plus user text. Candidate classes come from a
course -> classes -> teacher-schedule chain (with a separate on-demand path
per amendment 20072); students are filtered by the date window; phones
resolve via the student-own / household cascade. On accept, selected students
and per-student message rows are written to per-run work files; the
controller (SST580CL) hands them to SST951 for transmission.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST580CL.CLP | 53 | Controller: auth, work-file setup, send hand-off, cleanup |
| SST580.RPG | 1060 | Main program: screens, validation, list, staging |
| SST580FM.DSPF | 266 | Display file: SCRN0..SCRN4 |

### 1.2 Scope

In scope: all behaviour of the three staged files. Out of scope: internal
behaviour of called programs (SST951, SST862, STC501, SGM507, SST508,
SST604, SGM601, SGM663, CHKMBL), template #33 text content (data), the menu
definition, and the business policy behind the audited-weekday exclusion.

## 2. Program Overview

### 2.1 SST580CL.CLP -- Controller

Same pattern as SST572CL: RTVUSRPRF; SGM580 with PRGNM='SST580', source 'SCH',
MINLVL 1 (exit if not 'OK'); MBRGET + ADDMBR (WRKLBL, WRKFIL) + ADDLFMBR
(WRKLBLL1); OVRDBF x3; CALL SST580 with 10 parameters; if 'OK' CALL SST951;
END: DLTOVR *ALL + ZAPMBR x3.

### 2.2 SST580.RPG -- Main Program (1060 lines)

Subroutines: LDSFLE (class chain + list), GETNSL (per-class students,
normal and on-demand paths), GETMST (student phone), GETPHN (school SMS
contact), GETHHY (household phone), GETTYP (household type to source code),
INTDTL. Screens: SCR00 (text), SCR01 (school/teacher/course/dates),
SCR02/SCR03 (student list), SCRN4 (footer with "Sel: I=Class Details
S=Student Class").

### 2.3 SST580FM.DSPF -- Display File

SCRN1 input fields: YTRNUM (school), YTCNUM (teacher), YGCSNM (course code),
VFRDT / VTODT (date from/to). Command keys: 02 teacher search (STC501), 03
school contact (SST862), 05 course search (SGM507). SCRN3 subfile: SEL,
student number, name, course start/end, mobile phone, source type.

## 3. Functional Specification

### 3.1 Message text entry (SCR00)
Template #33 loaded from MKTSMT (must exist / be active); user text (YTXT2H)
required (ERR,12).

### 3.2 Selection screen (SCR01)
School (TBLSTR ERR,2; SGM527 authority ERR,1 when non-default), teacher
(STCMST ERR,13/14; name via SST508), course (SGMCCTL1 ERR,3), dates from/to
(required ERR,15/17; format SGM525 ERR,16/18; year range DAT506; century
DAT512; to >= from ERR,19; from >= system date ERR,20). INVCAL chains produce
weekday literals; WRKAUD receives the distinct weekdays of the range.

### 3.3 Class and student list (LDSFLE / GETNSL / GETMST)
Course (SGMCCTJ1) -> school+course active classes (SGMCLSL1) -> schedules
(SGMCLJ) filtered by teacher, date-range overlap, and non-audited weekday.
Students from SSTMTML2 per class, skipping finished, start-after-range-end,
end-before-range-start rows. On-demand classes (type 'D', status 'A') use
SGMCLML1 + SSTMTFL1 (status 'W'/'B') per 20072. GETMST resolves phones
('+65' + CHKMBL; household fallback GETHHY/GETTYP).

### 3.4 Selection and staging (SCR02/SCR03, Cmd 07)
'S' -> SST604 enquiry; 'I' -> SGM601 (normal) / GGM663 (on-demand) class
details; 'X' selects. Balance check (ERR,5), empty list (ERR,4), no
selection (ERR,6), wrong mark (ERR,8). On accept: WRKLBL + WRKFIL rows per
selected student (no teacher/times fields), CANCOD = 'OK'.

### 3.5 Exit
Cmd 01 / return sets CANCOD = 'NK'; controller cleans up either way.

## 4. Logical Application Structure

- Presentation: SST580FM + popups (STC501, SGM507, SST862, SST604, SGM601,
  SGM663).
- Control: SST580CL.
- Processing: SST580.
- Data: reference files (read), per-run work files WRKLBL/WRKLBLL1/WRKFIL/
  WRKAUD (write).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
Controller authenticates and sets up work files. Main program loads template
#33, takes text, validates the school/teacher/course/date selection, builds
the audited-weekday set, resolves the school contact, walks the class chain,
loads eligible students with resolved phones, checks balance, and presents
the list. On accept it stages WRKLBL + WRKFIL and returns 'OK'; the
controller calls SST951, then zaps the work-file members.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Menu] --> B[SGM580 auth check]
    B -->|not authorised| Z1[Exit]
    B -->|OK| C[Create and override work files]
    C --> D[Screen 0: enter message text]
    D --> E[Screen 1: school, teacher, course, date range]
    E --> F{All fields valid and authorised}
    F -->|no| E
    F -->|yes| G[Build audited weekday set WRKAUD]
    G --> H[Resolve school contact phone]
    H --> I{Contact phone found}
    I -->|no| E
    I -->|yes| J[Find teacher classes for course in range]
    J --> K[Load eligible students per class]
    K --> L{Balance covers count}
    L -->|no| E
    L -->|yes| M[Screen 2: student list, mark X, I, S]
    M --> N{Cmd 07 accept}
    N -->|no| M
    N -->|yes| O[Write WRKLBL and WRKFIL rows]
    O --> P[Return OK to controller]
    P --> Q[Controller calls SST951 to send SMS]
    Q --> R[Cleanup work files and exit]
```

## 6. Decision Logic

| Decision | True path | False path |
|---|---|---|
| SGM580 CANCOD = 'OK' | work-file setup | END |
| School = default school | skip SGM527 | SGM527 check (ERR,1) |
| MKTSTE 'S' count = 1 | auto-fill contact | SST862 popup |
| SMTSTS = 'A' | proceed | ERR,9 / ERR,11 |
| Class status 'A' | include | skip (NXTCLS) |
| Schedule teacher = selected | include | skip |
| Class dates overlap range | include | skip |
| Schedule weekday in WRKAUD | skip | include |
| Class type 'D' | on-demand path (20072) | normal path |
| Student course finished or out of window | skip | include |
| Own phone '+65' + CHKMBL OK | source 01 | household fallback |
| Household phone valid | source 02/03/04 | row not selectable |
| WCNT <= WBALN | release list | ERR,5 |
| SEL = 'S' / 'I' / 'X' | enquiry / details / count | ERR,8 |
| CANCOD = 'OK' | controller calls SST951 | skip send |

## 7. State Transitions

INIT (template load) -> SCR00 (text) -> SCR01 (selection) -> LIST (subfile)
-> STAGED (work files written) -> EXIT. No persistent state changes; only
per-run work files are written and zapped.

## 8. Business Rules

(Complete business rules, same as the Business Rules Wiki section 4.)

### BR-001: Single Fixed Message Template (#33)
Message always built from template #33 (hard-coded); must exist (ERR,11) and
be active 'A' (ERR,9). Source: SST580.RPG (WMTNUM = 33).

### BR-002: Message Text Must Be Entered
YTXT2H required (ERR,12). Source: SST580.RPG SCR00.

### BR-003: Selection Is By School + Teacher + Course + Date Range
All five elements required and validated (ERR,2/13/15/17 blanks; ERR,3/14/
16/18 validity). Source: SST580.RPG SCR01.

### BR-004: School Authority Check
School must exist (ERR,2); SGM527 authority check when non-default (ERR,1).
Source: SST580.RPG SCR01.

### BR-005: Teacher And Course Validity
Teacher in STCMST (ERR,14, name via SST508); course in SGMCCTL1 (ERR,3).
Source: SST580.RPG SCR01.

### BR-006: Date Range Rules
Required (ERR,15/17), format (ERR,16/18, SGM525), year range (DAT506),
century (DAT512), to >= from (ERR,19), from >= system date (ERR,20); INVCAL
chains give weekday literals and WRKAUD is populated with the distinct
weekdays of the range. Source: SST580.RPG SCR01 date block.

### BR-007: School Contact Phone Resolution
MKTSTE type 'S': one row auto-fills; otherwise SST862 popup; no phone
(ERR,7) or blank name (ERR,10) blocks. Source: SST580.RPG GETPHN.

### BR-008: Class Selection Chain (Course -> Classes -> Schedules)
SGMCCTJ1 by course -> SGMCLSL1 (school+course, status 'A') -> SGMCLJ
filtered by teacher, date overlap, non-audited weekday. Source: SST580.RPG
LDSFLE.

### BR-009: Student Eligibility -- Date Window Filtering
Skip when start = end, start after range end, or end before range start.
Source: SST580.RPG GETNSL.

### BR-010: On-Demand Classes Treated Separately (20072)
Class type 'D' uses SGMCLML1 (type 'D', status 'A') + SSTMTFL1 (status 'W'
or 'B') instead of the normal chain. Source: SST580.RPG 20072 path.

### BR-011: Student Phone Must Be a Valid Singapore Mobile
'+65' prefix (after '+' filter) + CHKMBL. Source: SST580.RPG GETMST.

### BR-012: Household Phone Fallback
SSTHHYL1 scan; first valid '+65' number; source 02/03/04 by F/M/G (GETTYP);
own = 01; no valid number = not selectable (15122; *STHHD commented out).
Source: SST580.RPG GETHHY/GETTYP.

### BR-013: Row Selection Supports Inspection Marks
'S' -> SST604; 'I' -> SGM601 (normal) / SGM663 (on-demand); 'X' selects;
other marks ERR,8; blanks cleared. Source: SST580.RPG SCR02 loop.

### BR-014: SMS Balance Must Cover the Selection
WCNT vs WBALN (ERR,5); empty list (ERR,4); no selection (ERR,6).
Source: SST580.RPG.

### BR-015: Staging, Not Sending, Happens in This Program
Cmd 07 writes WRKLBL + WRKFIL rows (no teacher/times fields); CANCOD = 'OK';
controller calls SST951. Message source '3 ', type 'SCH', recipient source
'C'. Source: SST580.RPG Cmd 07; SST580CL.

### BR-016: Work Files Are Per-Run and Cleaned Up
MBRGET/ADDMBR/ADDLFMBR + OVRDBF; DLTOVR + ZAPMBR on exit; startup delete of
leftovers; WRKAUD written per run. Source: SST580CL; SST580.RPG.

## 9. User Stories

(Complete user stories with acceptance criteria, same as
SST580-User-Stories.md.)

### US-001 | As a school user, I enter the urgent-matter message text
So that students across a teacher's classes are informed of the same message.
Acceptance criteria:
1. The first screen shows the fixed template text (template #33) and a
   required message text entry field.
2. Blank text is rejected with "Please enter message text."
3. The entered text combines with the template parts to form the complete
   SMS text per selected student.
Trace: SST580.RPG SCR00 (ERR,12).

### US-002 | As a school user, I select the school, teacher, course and date
range
So that the message covers exactly the classes I intend.
Acceptance criteria:
1. All five elements are required (ERR,2 / ERR,13 / ERR,3 / ERR,15 /
   ERR,17).
2. Unknown school/teacher/course rejected (ERR,3 / ERR,14).
3. Date format (ERR,16/18), forward range (ERR,19), start on/after system
   date (ERR,20).
4. Search helpers: teacher (Cmd 02), course (Cmd 05), school contact
   (Cmd 03).
Trace: SST580.RPG SCR01.

### US-003 | As a school user, I see the students of the teacher's classes
in the selected course within the date range
So that I can choose who is notified.
Acceptance criteria:
1. Only active classes of school+course taught by the teacher with
   date-overlapping schedules are considered.
2. Finished, start-after-range-end, end-before-range-start students are not
   listed.
3. On-demand classes (type 'D') list via the on-demand files (20072).
4. Empty result shows "There is no record in the browse list. Please
   check."
Trace: SST580.RPG LDSFLE/GETNSL; ERR,4.

### US-004 | As a school user, the system resolves a valid Singapore mobile
number for each student
So that every listed row is actually deliverable.
Acceptance criteria:
1. Own phone used only if '+65' + CHKMBL valid.
2. Fallback scans household phones for the first valid number.
3. Source recorded as Student 01 / Father 02 / Mother 03 / Guardian 04.
4. No valid number means the row cannot be selected.
Trace: SST580.RPG GETMST/GETHHY/GETTYP.

### US-005 | As a school user, I can inspect class or student-class details
before sending
So that I select rows with confidence.
Acceptance criteria:
1. 'S' opens student-class enquiry (SST604).
2. 'I' opens class details: SGM601 normal, SGM663 on-demand.
3. Inspection marks do not select the row; they are cleared afterwards.
Trace: SST580.RPG SCR02 loop; SCRN4 legend.

### US-006 | As a school user, I mark the students to message and confirm
the SMS balance
So that only the rows I marked receive the SMS within my balance.
Acceptance criteria:
1. Balance check against OPTIONE 0183 (ERR,5).
2. 'X' selection only; other marks ERR,8.
3. No selection on accept gives ERR,6.
Trace: SST580.RPG SCR02.

### US-007 | As a school user, I stage the selected students for sending
So that the staged message is transmitted by the send program.
Acceptance criteria:
1. One WRKLBL row + one WRKFIL row per selected student on accept.
2. Program returns OK; controller hands data to SST951.
3. Per-run work-file members are removed afterwards.
Trace: SST580.RPG Cmd 07; SST580CL.

### US-008 | As a school user, I am restricted to schools I am authorised
for
So that I cannot message students at schools I do not cover.
Acceptance criteria:
1. SGM580 'SCH' level 1 gate in the controller; failure exits.
2. Non-default school triggers SGM527; failure shows "You are not authorised
   to send sms for this store."
Trace: SST580CL; SST580.RPG SCR01 (ERR,1).

## 9A. Embedded ERD (Business View)

(Full ERD content, same as SST580-ERD.md.)

### Entity Overview

| Business Entity | Physical File | Key | Role |
|---|---|---|---|
| School | TBLSTR | store number | School validity/name |
| Teacher | STCMST | teacher number | Target teacher |
| Course | SGMCCTL1 / SGMCCT / SGMCCTJ1 | course code | Course filter |
| Class Schedule | SGMCLSL1 / SGMCLJ | school+course / class | Active classes, schedules |
| On-Demand Class | SGMCLML1 | class | Type 'D' classes |
| On-Demand Student | SSTMTFL1 | class, student | Status 'W'/'B' |
| Student Class Enrolment | SSTMTML2 | class, student | Normal-path students |
| Student | SSTMST / SSTMSX | student number | Name, own mobile |
| Household Phone | SSTHHYL1 | household number | Fallback F/M/G |
| Store SMS Contact | MKTSTE | store, phone | Contact in SMS |
| SMS Message Template | MKTSMT | template number | Template #33 |
| Calendar | INVCAL | date | Weekday lookup |
| Audited Weekdays | WRKAUD | run member | Excluded weekdays (write) |
| SMS Balance | OPTIONE | user, 0183 | Balance gate |
| Staged Student List | WRKLBL (L1) | run member | Selected students (write) |
| Staged Message | WRKFIL | run member, student | Per-student message (write) |

### Entity Relationships Diagram

```mermaid
erDiagram
    SCHOOL ||--o{ CLASS_SCHEDULE : "hosts"
    COURSE ||--o{ CLASS_SCHEDULE : "scheduled in"
    TEACHER ||--o{ CLASS_SCHEDULE : "teaches"
    CLASS_SCHEDULE ||--o{ STUDENT_CLASS_ENROLMENT : "has enrolments"
    STUDENT ||--o{ STUDENT_CLASS_ENROLMENT : "enrolled in"
    STUDENT ||--o{ HOUSEHOLD_PHONE : "member of household"
    ON_DEMAND_CLASS ||--o{ ON_DEMAND_STUDENT : "enrols"
    SCHOOL ||--o{ STORE_SMS_CONTACT : "contacted by"
    STORE_SMS_CONTACT ||--o{ STAGED_MESSAGE : "quoted in"
    SMS_MESSAGE_TEMPLATE ||--o{ STAGED_MESSAGE : "provides fixed text"
    STUDENT_CLASS_ENROLMENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    ON_DEMAND_STUDENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    STAGED_STUDENT_LIST ||--|| STAGED_MESSAGE : "one message each"
    CALENDAR ||--o{ AUDITED_WEEKDAYS : "supplies weekday"
```

### Relationship Descriptions
- School hosts Class Schedule (status 'A' only).
- Course drives the course-to-class chain (SGMCCTJ1).
- Teacher filters schedules; dates must overlap the range and avoid audited
  weekdays.
- Enrolments filtered by the date window; household is the phone fallback.
- On-demand classes (20072) form the alternate listing path.
- Contact, template, staging and calendar relationships as described in the
  ERD document.

### Key Design Notes
- Date-range superset of S591 with a dual (normal / on-demand) listing path.
- WRKAUD is a per-run derived weekday table used as an exclusion filter.
- Phone resolution and work-file lifecycle identical to S591.

### Known Gaps
- Business file definitions and WRK* work-file definitions not staged.
- Audited-weekday business policy: "Unable to determine from source code."
- SST951, SST862, SGM507, CHKMBL not staged.

## 10. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | SGM580 level 1 (controller) | exit |
| V2 | Message text entered | ERR,12 |
| V3 | School entered and exists | ERR,2 |
| V4 | School authority (SGM527) | ERR,1 |
| V5 | Teacher entered | ERR,13 |
| V6 | Teacher valid | ERR,14 |
| V7 | Course entered and exists | ERR,3 |
| V8 | Date from entered | ERR,15 |
| V9 | Date from format | ERR,16 |
| V10 | Date to entered | ERR,17 |
| V11 | Date to format | ERR,18 |
| V12 | Date to >= date from | ERR,19 |
| V13 | Date from >= system date | ERR,20 |
| V14 | Template #33 exists and active | ERR,11 / ERR,9 |
| V15 | Contact phone resolvable, name not blank | ERR,7 / ERR,10 |
| V16 | Phone '+65' + CHKMBL, else household | row not selectable |
| V17 | List not empty | ERR,4 |
| V18 | Balance >= count | ERR,5 |
| V19 | Selection 'X' | ERR,6 / ERR,8 |

## 11. Business Objects

| Object | Carried by | Notes |
|---|---|---|
| Urgent-matter message | WMHTX1/WMHTX2 + MSGTX1/MSGTX2 | template #33 + user text |
| Contact block | MSGTX2 | appended per message |
| Eligible student row | SCRN3 subfile | SEL, student, name, dates, phone, source |
| Audited weekday set | WRKAUD | per-run derived filter |
| Staged student / message | WRKLBL / WRKFIL | per run member |
| SMS balance | WBALN (OPTIONE 0183) | gate |

## 12. Database Analysis

| File | Access | Key used | Purpose |
|---|---|---|---|
| SST580FM | CF | - | Screens SCRN0-SCRN4 |
| MENUCTL | IF | 1 | Command key labels |
| OPTIONE | IF | 0183 | SMS balance |
| INVCAL | IF | date | Calendar / weekday |
| TBLSTR | IF | store | School name/validity |
| STCMST | IF | teacher | Teacher validity |
| SGMCCTL1 | IF | course code | Course validity |
| SGMCCT / SGMCCTJ1 | IF | course | Course-to-class chain |
| SGMCLSL1 | IF | school+course | Active classes |
| SGMCLJ | IF | class | Schedules (teacher, dates) |
| SGMCLML1 | IF | class | On-demand classes |
| SSTMTFL1 | IF | class, student | On-demand students |
| SSTMSX / SSTMST | IF | student | Name, phone |
| SSTHHYL1 | IF | household | Household phones |
| SSTMTML2 | IF | class | Student-class list |
| MKTSMT | IF | template #33 | Fixed text |
| MKTSTE | IF | store | SMS contact |
| WRKLBLL1 / WRKFIL | UF | run member | Staging (write) |
| WRKAUD | UF | run member | Audited weekdays (write) |

### 12.1 ERD Diagram
See section 9A (embedded ERD) and SST580-ERD.md.

## 13. Data Flow

Menu -> SST580CL (SGM580; MBRGET/ADDMBR/ADDLFMBR; OVRDBF) -> SST580 (SCR00
text; SCR01 selection + WRKAUD + contact; LDSFLE list; Cmd 07 WRKLBL/WRKFIL)
-> CANCOD 'OK' -> SST580CL calls SST951 -> DLTOVR + ZAPMBR -> menu.

## 14. User Interface Analysis

### SCRN0 -- Message Text Entry
Template text display + YTXT2H (required).

### SCRN1 -- Selection Screen
School (YTRNUM), teacher (YTCNUM), course code (YGCSNM), date from (VFRDT),
date to (VTODT); command keys 02 teacher search, 03 school contact, 05
course search; contact phone + "name appeared in SMS" display.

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
| SGM580 | SST580CL | Auth gate |
| MBRGET / ADDMBR / ADDLFMBR | SST580CL | Work-file members |
| SST580 | SST580CL | Main program |
| SST951 | SST580CL | SMS send hand-off |
| SGM527 | SST580 | School authority |
| SST862 | SST580 | Contact popup |
| STC501 | SST580 | Teacher search |
| SGM507 | SST580 | Course search |
| SST508 | SST580 | Teacher name |
| SGM525 / DAT506 / DAT512 | SST580 | Date utilities |
| DATE10 | SST580 | System date |
| SST604 | SST580 | Student-class enquiry |
| SGM601 | SST580 | Class details (normal) |
| SGM663 | SST580 | Class details (on-demand) |
| CHKMBL | SST580 | Mobile validity |
| ZAPMBR | SST580CL | Cleanup |

### 16.2 Display Files

SST580FM (SCRN0, SCRN1, SCRN2, SCRN3, SCRN4).

## 17. Error Handling

| # | Message (as in source) | Trigger |
|---|---|---|
| 01 | You are not authorised to send sms for this store. | SGM527 fail |
| 02 | Please enter a valid school code. | School blank/invalid |
| 03 | Pls enter valid course code. | Course blank/invalid |
| 04 | There is no record in the browse list. Please check. | Empty list |
| 05 | SMS bal qty is not sufficient for this class to send message. | WCNT > WBALN |
| 06 | There is no record selected for SMS to be sent. | No 'X' selection |
| 07 | Contact phone number not found. Pls check SMS school contact file. | No contact |
| 08 | Pls use 'X' to select student. | Wrong selection mark |
| 09 | Template Message is not active, not allow to send. | SMTSTS <> 'A' |
| 10 | Store Name is blank, check School Contac# ! | Blank contact name |
| 11 | Template Message does not exist. | MKTSMT miss |
| 12 | Please enter message text. | YTXT2H blank |
| 13 | Teacher # must not be blank. | Teacher blank |
| 14 | Teacher # is not valid. | STCMST miss |
| 15 | Date from must not be blank ! | From blank |
| 16 | Date from must be in YYYYMM format. | From invalid |
| 17 | Date to must not be blank ! | To blank |
| 18 | Date to must be in YYYYMM format. | To invalid |
| 19 | Date to must be >= date from. | Backwards range |
| 20 | Date from must be >= system date. | Past start date |

## 18. Security

- SGM580 gate in controller ('SCH', minimum level 1).
- SGM527 school authority for non-default schools.
- Balance control via OPTIONE.
- Banner: all SMS are logged; user responsible for contents.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    M[Menu] --> CLP[SST580CL]
    CLP --> SGM580[SGM580]
    CLP --> MBR[MBRGET / ADDMBR / ADDLFMBR]
    CLP --> MAIN[SST580]
    MAIN --> SGM527[SGM527]
    MAIN --> SST862[SST862]
    MAIN --> STC501[STC501]
    MAIN --> SGM507[SGM507]
    MAIN --> SST508[SST508]
    MAIN --> DATES[SGM525 / DAT506 / DAT512 / DATE10]
    MAIN --> SST604[SST604]
    MAIN --> SGM601[SGM601]
    MAIN --> SGM663[SGM663]
    MAIN --> CHKMBL[CHKMBL]
    CLP --> SST951[SST951]
    CLP --> ZAP[ZAPMBR]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    SST580CL --> SST580
    SST580 --> SST580FM
    SST580CL --> SGM580
    SST580CL --> SST951
    SST580 --> MKTSMT
    SST580 --> MKTSTE
    SST580 --> STCMST
    SST580 --> SGMCCTJ1
    SST580 --> SGMCLSL1
    SST580 --> SGMCLJ
    SST580 --> SGMCLML1
    SST580 --> SSTMTFL1
    SST580 --> SSTMTML2
    SST580 --> INVCAL
    SST580 --> WRKLBL
    SST580 --> WRKFIL
    SST580 --> WRKAUD
```

## 21. Logical Architecture

CL controller (auth + work-file lifecycle + send) / RPG processor
(validation, dual-path listing, phone resolution, staging) / file layer
(reference read, per-run write). The audited-weekday derivation (INVCAL ->
WRKAUD) is the only computed intermediate data structure of the module.

## 22. Diagram Index

| Figure | Topic | Mermaid source |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependencies | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD (business view) | section 9A |

## 23. Technical Observations

### 23.1 Code Complexity
1060 lines, dual listing path (normal + on-demand), 20-entry error table;
highest complexity of the S591-S595 batch.

### 23.2 Notable Patterns
Per-run work files incl. a derived weekday table (WRKAUD); template #33
hard-coded; INVCAL-driven date enrichment; 20072 on-demand branch.

### 23.3 Missing Documentation
SST951, SST862, SGM507, CHKMBL not staged; menu path absent; audited-weekday
policy undocumented.

### 23.4 Commented-out / removed code
- 15122: *STHHD file spec commented out (household read moved to SSTHHYL1);
  associated GETHHY lines commented.
- Error texts 16/18 say "YYYYMM format" although the fields are full
  DDMMYYYY dates -- inherited text, kept verbatim here.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| OPTIONE | Not found |
| INVCAL | Not found |
| TBLSTR | Not found |
| STCMST | Not found |
| SGMCCTL1 / SGMCCT / SGMCCTJ1 | Not found |
| SGMCLSL1 / SGMCLJ | Not found |
| SGMCLML1 / SSTMTFL1 | Not found |
| SSTMSX / SSTMST / SSTHHYL1 | Not found |
| SSTMTML2 | Not found |
| MKTSMT / MKTSTE | Not found |
| WRKLBL / WRKLBLL1 / WRKFIL / WRKAUD | Not found (definitions) |

### A.2 Programs

| Program | Mark |
|---|---|
| SST580 / SST580CL | Available (staged in this folder) |
| SGM580 | Available (CTLSRC / _SUBPROGRAMS) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Not found (staged copies in _SUBPROGRAMS; source library unconfirmed) |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| STC501 | Available (staged in _SUBPROGRAMS) |
| SST508 | Available (staged in _SUBPROGRAMS) |
| SST604 | Available (staged in _SUBPROGRAMS) |
| SGM601 | Available (staged in _SUBPROGRAMS) |
| SGM663 | Available (staged in _SUBPROGRAMS) |
| SST862 / SST951 / SGM507 / CHKMBL | **Not found** |
| DATE10 / DAT507 / DAT506 / DAT512 / SGM525 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Mark |
|---|---|
| SST580FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary
3 staged files in module folder. Not found: SST862, SST951, SGM507, CHKMBL
(called programs) and all business file definitions except staged
sub-program references.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST580CL.CLP | 53 | 01_SOURCE_FILE\SST580CL_To_inform_Urgent_Matters_By_Tchr\ |
| SST580.RPG | 1060 | same folder |
| SST580FM.DSPF | 266 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S592 (SST580) from staged source, per S501-S600 build instructions |

## Appendix D: Program Call Matrix

### SST580CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Auth gate | _SUBPROGRAMS (CTLSRC) |
| MBRGET / ADDMBR / ADDLFMBR | Work-file members | _SUBPROGRAMS (library unconfirmed) |
| SST580 | Main program | this folder |
| SST951 | SMS send | Not found |
| ZAPMBR | Cleanup | _SUBPROGRAMS (library unconfirmed) |

### SST580.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM527 | School authority | _SUBPROGRAMS |
| SST862 | Contact popup | Not found |
| STC501 | Teacher search | _SUBPROGRAMS |
| SGM507 | Course search | Not found |
| SST508 | Teacher name | _SUBPROGRAMS |
| SGM525 / DAT506 / DAT512 | Date checks | _SUBPROGRAMS |
| DATE10 | System date | _SUBPROGRAMS (CTLSRC) |
| SST604 | Student-class enquiry | _SUBPROGRAMS |
| SGM601 | Class details | _SUBPROGRAMS |
| SGM663 | On-demand class details | _SUBPROGRAMS |
| CHKMBL | Mobile validity | Not found |

---

*End of SST580 Functional Specification (Business View v2.0) -- Module S592*

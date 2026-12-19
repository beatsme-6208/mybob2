# To Inform Lesson Delay By Sch/Course
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "To Inform Lesson Delay By Sch/Course" module (S594,
SST582), written in plain business language. Acceptance criteria are
traceable to the staged source (SST582CL.CLP, SST582.RPG,
SST582FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S594 -- To Inform Lesson Delay By Sch/Course |
| Primary Program | SST582 |
| Controller | SST582CL (SGM580 auth gate, work-file setup, SST895 send hand-off) |
| Menu | School SMS / Lesson Delay area -- exact menu option number not confirmed from source code |
| Access Level | School user level 1 (SGM580 'SCH', MINLVL 1); school authority via SGM527 for non-default schools |
| Source Files | 01_SOURCE_FILE\SST582CL_Inform_Lesson_Delay_By_SchCourse\ (SST582CL.CLP, SST582.RPG, SST582FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Selection | US-001, US-002 |
| Epic 2: Student list and phone resolution | US-003, US-004 |
| Epic 3: Selection and staging | US-005, US-006, US-007 |
| Epic 4: Access | US-008 |

---

## Epic 1: Selection

### US-001 | As a school user, I select the school and course for the lesson
delay message

So that all students of that course at that school are covered.

**Acceptance criteria**
1. The school number is required and must be a valid school ("Please enter
   a valid school code.").
2. The course code is required and must be a valid course ("Pls enter valid
   course code.").
3. Search helpers are available: school search (Cmd 02), school contact
   (Cmd 03), course code search (Cmd 05).

Trace: SST582.RPG SCR01 (ERR,2 / ERR,3; command keys).

### US-002 | As a school user, I see the school contact that will appear in
the SMS

So that recipients see the correct sender contact.

**Acceptance criteria**
1. The school contact phone and "Name Appeared in SMS" are shown on the
   selection screen.
2. When the store contact file holds exactly one SMS contact for the
   school, the fields are filled automatically.
3. Otherwise I am prompted via the school contact popup (SST862).
4. A missing contact phone ("Contact phone number not found...") or a blank
   contact name ("School name is blank...") blocks the run.
5. The complete message (fixed template #43 text plus the contact block) is
   displayed before any student is listed.

Trace: SST582.RPG GETPHN / SST862 calls (ERR,6 / ERR,7); message assembly;
WMHTXT display on SCRN1.

---

## Epic 2: Student list and phone resolution

### US-003 | As a school user, I see the eligible students of the course at
the school

So that I can choose who is notified of the delay.

**Acceptance criteria**
1. Only active classes of the school+course are considered.
2. Students whose course period is finished (start = end) or who ended on or
   before the system date are not listed.
3. Each row shows student number, name, course start/end dates, the mobile
   phone that will be used, and the phone source type.
4. An empty result is blocked with "There is no record selected for SMS to
   be sent."

Trace: SST582.RPG LDSFLE / GETNSL (SGMCCTJ1, SGMCLSL1 status 'A',
SSTMTML2 date skips); ERR,4.

### US-004 | As a school user, the system resolves a valid Singapore mobile
number for each student

So that every listed row is actually deliverable.

**Acceptance criteria**
1. A student's own phone is used only if it starts with '+65' (after the '+'
   filter) and passes the CHKMBL check.
2. If the own phone is blank or invalid, household phones are checked in
   order; the first valid '+65' number is used.
3. The phone source is recorded as Student (01), Father (02), Mother (03) or
   Guardian (04).
4. A student with no valid own or household number cannot be selected.

Trace: SST582.RPG GETMST / GETHHY / GETTYP (15122, SSTHHYL1).

---

## Epic 3: Selection and staging

### US-005 | As a school user, I can inspect class or student details before
sending

So that I select rows with confidence.

**Acceptance criteria**
1. Marking a row 'S' opens the student-class enquiry (SST604).
2. Marking a row 'I' opens the class details (SGM601).
3. Inspection marks do not select the row for sending; the mark is cleared
   afterwards.

Trace: SST582.RPG SCR02 loop (SST604 / SGM601 calls); SCRN4 legend "Sel:
I=Class Details S=Student Class".

### US-006 | As a school user, I mark the students to message and confirm the
SMS balance

So that only the rows I marked receive the SMS within my balance.

**Acceptance criteria**
1. The selectable student count is compared with my SMS balance (OPTIONE key
   0183) before the list is released; if lower, "SMS bal qty is not
   sufficient..." is shown.
2. Rows are marked 'X'; any other mark is rejected ("Pls use 'X' to select
   student.").
3. Accepting with no row marked is blocked.

Trace: SST582.RPG (WCNT vs WBALN ERR,5; SEL checks ERR,8; no-selection
checks ERR,4 / ERR,9 text reuse).

### US-007 | As a school user, I stage the selected students for sending

So that the staged message is transmitted by the send program.

**Acceptance criteria**
1. On accept, one row per selected student is written to the student-list
   work file (student, name, phone, class, school) and one message row (full
   assembled text) to the message work file.
2. The program returns OK; the controller hands the staged data to SST895.
3. The per-run work-file members are removed after the run.

Trace: SST582.RPG Cmd 07 loop; SST582CL (SST895 call, ZAPMBR cleanup).

---

## Epic 4: Access

### US-008 | As a school user, I am restricted to schools I am authorised
for

So that I cannot send delay messages for schools I do not cover.

**Acceptance criteria**
1. The controller checks my user authority (SGM580, source 'SCH', minimum
   level 1) before any screen is shown; failure exits the program.
2. If the selected school differs from my default school, my authority for
   that school is verified (SGM527); failure shows "You are not authorised
   to send sms for this store."

Trace: SST582CL (SGM580); SST582.RPG SCR01 (SGM527, ERR,1).

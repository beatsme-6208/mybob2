# To Inform Urgent Matters By Tchr#
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "To Inform Urgent Matters By Tchr#" module (S592,
SST580), written in plain business language. Acceptance criteria are
traceable to the staged source (SST580CL.CLP, SST580.RPG, SST580FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S592 -- To Inform Urgent Matters By Tchr# |
| Primary Program | SST580 |
| Controller | SST580CL (SGM580 auth gate, work-file setup, SST951 send hand-off) |
| Menu | School SMS / Urgent Matters area -- exact menu option number not confirmed from source code |
| Access Level | School user level 1 (SGM580 'SCH', MINLVL 1); school authority via SGM527 for non-default schools |
| Source Files | 01_SOURCE_FILE\SST580CL_To_inform_Urgent_Matters_By_Tchr\ (SST580CL.CLP, SST580.RPG, SST580FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Message preparation | US-001, US-002 |
| Epic 2: Student list and phone resolution | US-003, US-004 |
| Epic 3: Selection and staging | US-005, US-006, US-007 |
| Epic 4: Access | US-008 |

---

## Epic 1: Message preparation

### US-001 | As a school user, I enter the urgent-matter message text

So that students across a teacher's classes are informed of the same
message.

**Acceptance criteria**
1. The first screen shows the fixed template text (template #33) and a
   required message text entry field.
2. Leaving the text blank and pressing Enter shows "Please enter message
   text." and keeps me on the screen.
3. The text I enter is combined with the fixed template parts to form the
   complete SMS text written for each selected student.

Trace: SST580.RPG SCR00 (YTXT2H required, ERR,12); template #33 from MKTSMT.

### US-002 | As a school user, I select the school, teacher, course and date
range

So that the message covers exactly the classes I intend.

**Acceptance criteria**
1. School, teacher number, course code, date from and date to are all
   required; blanks are rejected (ERR,2 / ERR,13 / ERR,3 / ERR,15 / ERR,17).
2. An unknown school, teacher or course is rejected (ERR,3 / ERR,14).
3. The dates must be in valid format (ERR,16 / ERR,18), the range must run
   forward (ERR,19) and the start must be on or after the system date
   (ERR,20).
4. Search helpers are available: teacher search (Cmd 02), course code search
   (Cmd 05), school contact (Cmd 03).

Trace: SST580.RPG SCR01 validation block; command keys.

---

## Epic 2: Student list and phone resolution

### US-003 | As a school user, I see the students of the teacher's classes in
the selected course within the date range

So that I can choose who is notified.

**Acceptance criteria**
1. Only active classes of the school+course taught by the selected teacher
   whose class dates overlap the range are considered.
2. Students whose course period is finished (start = end), or who start after
   the range end, or who ended before the range start, are not listed.
3. On-demand classes (type 'D') are listed via the on-demand class and
   student lists (amendment 20072).
4. An empty result shows "There is no record in the browse list. Please
   check." and sending cannot proceed.

Trace: SST580.RPG LDSFLE / GETNSL (SGMCCTJ1, SGMCLSL1, SGMCLJ, SSTMTML2;
20072 on-demand path); ERR,4.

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

Trace: SST580.RPG GETMST / GETHHY / GETTYP (15122, SSTHHYL1).

---

## Epic 3: Selection and staging

### US-005 | As a school user, I can inspect class or student-class details
before sending

So that I select rows with confidence.

**Acceptance criteria**
1. Marking a row 'S' opens the student-class enquiry (SST604).
2. Marking a row 'I' opens class details: the normal class view (SGM601) for
   normal classes and the on-demand class view (SGM663) for on-demand
   classes.
3. Inspection marks do not select the row for sending; the mark is cleared
   afterwards.

Trace: SST580.RPG SCR02 loop (SST604 / SGM601 / SGM663 calls); SCRN4 legend
"Sel: I=Class Details S=Student Class".

### US-006 | As a school user, I mark the students to message and confirm the
SMS balance

So that only the rows I marked receive the SMS within my balance.

**Acceptance criteria**
1. The selectable student count is compared with my SMS balance (OPTIONE key
   0183); if lower, "SMS bal qty is not sufficient..." is shown.
2. Rows are marked 'X'; any other mark is rejected ("Pls use 'X' to select
   student.").
3. Accepting with no row marked shows "There is no record selected for SMS to
   be sent."

Trace: SST580.RPG (WCNT vs WBALN ERR,5; SEL checks ERR,6 / ERR,8).

### US-007 | As a school user, I stage the selected students for sending

So that the staged message is transmitted by the send program.

**Acceptance criteria**
1. On accept, one row per selected student is written to the student-list
   work file (student, phone, class, school) and one message row (full text +
   contact block) to the message work file.
2. The program returns OK; the controller hands the staged data to SST951.
3. The per-run work-file members are removed after the run.

Trace: SST580.RPG Cmd 07 loop; SST580CL (SST951 call, ZAPMBR cleanup).

---

## Epic 4: Access

### US-008 | As a school user, I am restricted to schools I am authorised for

So that I cannot message students at schools I do not cover.

**Acceptance criteria**
1. The controller checks my user authority (SGM580, source 'SCH', minimum
   level 1) before any screen is shown; failure exits the program.
2. If the entered school differs from my default school, my authority for
   that school is verified (SGM527); failure shows "You are not authorised to
   send sms for this store."

Trace: SST580CL (SGM580); SST580.RPG SCR01 (SGM527, ERR,1).

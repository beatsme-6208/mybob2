# To Inform Urgent Matters - By Cls
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "To Inform Urgent Matters - By Cls" module (S591, SST572),
written in plain business language. Acceptance criteria are traceable to the
staged source (SST572CL.CLP, SST572.RPG, SST572FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S591 -- To Inform Urgent Matters - By Cls |
| Primary Program | SST572 |
| Controller | SST572CL (SGM580 auth gate, work-file setup, SST951 send hand-off) |
| Menu | School SMS / Urgent Matters area -- exact menu option number not confirmed from source code |
| Access Level | School user level 1 (SGM580 'SCH', MINLVL 1); school authority via SGM527 for non-default schools |
| Source Files | 01_SOURCE_FILE\SST572CL_To_Inform_Urgent_Matters_By_Cls\ (SST572CL.CLP, SST572.RPG, SST572FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Message preparation | US-001, US-002 |
| Epic 2: Student list and phone resolution | US-003, US-004 |
| Epic 3: Selection and staging | US-005, US-006 |
| Epic 4: Access and inspection | US-007, US-008 |

---

## Epic 1: Message preparation

### US-001 | As a school user, I enter the urgent-matter message text

So that students of a class are informed of the same message.

**Acceptance criteria**
1. The first screen shows the fixed template text (template #33) and a required
   message text entry field.
2. Leaving the text blank and pressing Enter shows "Please enter message text."
   and keeps me on the screen.
3. The text I enter is appended to the fixed template parts to form the complete
   SMS text that will be written for each selected student.

Trace: SST572.RPG SCR00 (YTXT2H required, ERR,12); template #33 load from
MKTSMT (SMTTXT split into MSG01/MSG02/MSG03).

### US-002 | As a school user, I select one class for the message

So that the message reaches exactly the students of that class.

**Acceptance criteria**
1. The class number entry is required; a blank entry is rejected ("Please enter
   a valid class code.").
2. A class number that does not exist in the class master is rejected ("Class
   does not exist.").
3. Only one class can be processed per run.

Trace: SST572.RPG SCR01 (ERR,2 / ERR,3).

---

## Epic 2: Student list and phone resolution

### US-003 | As a school user, I see the list of students of the class who can
receive the message

So that I can choose who is notified.

**Acceptance criteria**
1. Students whose course period is finished (start = end) or who ended on or
   before the system date are not listed.
2. Students with a future course start date are listed (amendment 180420).
3. Each row shows student number, name, course start/end dates, the mobile phone
   that will be used, and the phone source type.
4. If the class is empty or all students are ineligible, "There is no record in
   the list." is shown and sending cannot proceed.

Trace: SST572.RPG LDSFLE / GETNSL (skip rules); 18040C commented future-start
skip; ERR,4.

### US-004 | As a school user, the system resolves a valid Singapore mobile
number for each student

So that every listed row is actually deliverable.

**Acceptance criteria**
1. A student's own phone is used only if it starts with '+65' (after the '+'
   filter) and passes the mobile validity check (CHKMBL).
2. If the student's phone is blank or invalid, household phones are checked in
   order; the first household number that is '+65' and valid is used.
3. The phone source is recorded as Student (01), Father (02), Mother (03) or
   Guardian (04) according to whose number was used.
4. A student with no valid own number and no valid household number cannot be
   selected for SMS.

Trace: SST572.RPG GETMST / GETHHY / GETTYP (15122 household read from
SSTHHYL1).

---

## Epic 3: Selection and staging

### US-005 | As a school user, I confirm the SMS balance is sufficient

So that I do not commit to sending more messages than my balance allows.

**Acceptance criteria**
1. The selectable student count is compared with my SMS balance (OPTIONE key
   0183) before the list is released.
2. If the balance is lower than the count, "SMS bal qty is not sufficient..."
   is shown and I return to the selection screen.

Trace: SST572.RPG (WCNT vs WBALN, ERR,5).

### US-006 | As a school user, I mark the students to message and stage them
for sending

So that only the rows I marked receive the SMS.

**Acceptance criteria**
1. Rows are marked 'X' for selection; any other mark is rejected ("Pls use 'X'
   to select student.").
2. Accepting with no row marked shows "There is no record selected for SMS to
   be sent."
3. On accept, one list row per selected student (student, phone, class,
   teacher, times) is written to the work file WRKLBL and one message row per
   selected student (message text + contact block) to WRKFIL.
4. The program then returns OK and the controller hands the staged data to the
   SMS send program (SST951); the work-file members are removed afterwards.

Trace: SST572.RPG Cmd 07 loop (ERR,6 / ERR,8); SST572CL (SST951 call, ZAPMBR
cleanup).

---

## Epic 4: Access and inspection

### US-007 | As a school user, I am restricted to classes I am authorised for

So that I cannot message students at schools I do not cover.

**Acceptance criteria**
1. The controller checks my user authority (SGM580, source 'SCH', minimum level
   1) before the screen is shown; if the check fails the program exits.
2. If the selected class belongs to a school other than my default school, my
   school authority for that school is verified (SGM527) and a failure shows
   "You are not authorised to send sms for this store."

Trace: SST572CL (SGM580); SST572.RPG SCR01 (SGM527, ERR,1).

### US-008 | As a school user, I can inspect the class or the school contact
before sending

So that I send the message with the correct contact shown to recipients.

**Acceptance criteria**
1. The school contact phone and the "name appeared in SMS" are shown on the
   class screen; when the store contact file has exactly one SMS contact they
   are filled automatically, otherwise I am prompted via the school contact
   popup (SST862).
2. A missing contact phone is blocked ("Contact phone number not found...") and
   a blank contact name is blocked ("Store name is blank...").
3. Class details and search helpers (SGM601 view, SGM602 search, SST862
   contact) are available from the command keys of the class screen.

Trace: SST572.RPG GETPHN / SST862 calls (ERR,7 / ERR,10); SCRN1 command keys.

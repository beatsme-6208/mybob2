# To Inform Lesson Delay By Sch/Course
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of
the "To Inform Lesson Delay By Sch/Course" module (SST582, module S594) in
plain business language. It is intended for business stakeholders, system
analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code (SST582CL.CLP,
SST582.RPG, SST582FM.DSPF). Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module lets a school user prepare and stage an SMS lesson-delay
message to all eligible students of one course at one school. It uses a
different fixed template (#43, "class delay start") from the urgent-matter
modules and hands the staged data to a different send program (SST895).

---

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

| Property | Value |
|---|---|
| Module Name | To Inform Lesson Delay By Sch/Course |
| Module No. | S594 |
| Primary Program | SST582 |
| Controller | SST582CL (CL wrapper with SGM580 auth gate and SMS send hand-off) |
| Screen File | SST582FM |
| DDS Record Formats | SCRN1 (selection: school, course, contact; message display), SCRN2 (student list control), SCRN3 (student list subfile), SCRN4 (footer) |
| Primary Database Files | MKTSMT (SMS template #43), MKTSTE (store SMS contact), TBLSTR (schools), SGMCCTL1 / SGMCCT / SGMCCTJ1 (course files), SGMCLSL1 (school+course class list), SSTMTML2 (student-class list), SSTMST / SSTMSX (students), SSTHHYL1 (household phones), OPTIONE (SMS balance) |
| Work Files (write) | WRKLBL / WRKLBLL1 (student list), WRKFIL (per-student message) |
| Business Area | Music School Administration -- SMS / Lesson Delay Communication |

Note: unlike S591/S592 this module has no message-text entry screen of its
own (SCRN0 is absent in the staged DSPF); the message is built from template
#43 and the selection fields only.

---

## 2. How to Access This Module

The menu calls controller program SST582CL. The controller retrieves the
user profile, calls SGM580 with source 'SCH' and minimum level 1, and exits
unless SGM580 returns 'OK'. It then allocates work-file members for WRKLBL,
WRKLBLL1 and WRKFIL (MBRGET / ADDMBR / ADDLFMBR), overrides them, calls
SST582, and on 'OK' calls SST895 to hand the staged message to SMS sending.
The overrides are removed and the work-file members zapped on exit.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in
SST582-User-Stories.md.

- **US-001:** Select a school and course for the delay message
- **US-002:** See the school contact that will appear in the SMS
- **US-003:** See the eligible students of the course
- **US-004:** Let the system resolve a valid mobile phone per student
- **US-005:** Inspect class or student details before sending
- **US-006:** Pick the students to message and confirm the SMS balance
- **US-007:** Stage the selected students and message for SMS sending
- **US-008:** Be restricted to schools I am authorised for

---

## 4. Business Rules

### BR-001: Single Fixed Message Template (#43)

**Rule:** The message is always built from SMS message template #43
("class delay start"), hard-coded in the program. The template must exist;
a missing template raises error 01 text on the screen (see technical
observation in the FS -- the source reuses ERR,1 for this case). The
template must be active (SMTSTS = 'A'), otherwise error 09
("Template Message is not active, not allow to send."). The template text
is split into two parts (MSGTX1 part 1 + MSGTX2 part 2 incl. the contact
block) and written per selected student.

Source: SST582.RPG (WMTNUM = 43; CHAIN MKTSMT; header note "Hard code
message template number 43").

### BR-002: Selection Is By School + Course

**Rule:** The run targets all active classes of one course at one school.
The school number must be entered and exist in the school table (ERR,2);
the course code must be entered and exist in the course table (ERR,3).
There is no teacher and no date-range element in this variant.

Source: SST582.RPG SCR01 (YTRNUM / YGCSNM validation).

### BR-003: School Authority Check

**Rule:** When the selected school differs from the user's default school,
the user's authority for that school is verified via SGM527; failure
blocks with ERR,1.

Source: SST582.RPG SCR01 (SGM527 call, ERR,1).

### BR-004: School Contact Phone Resolution

**Rule:** The "name appeared in SMS" contact block is resolved from MKTSTE
type 'S' for the selected school: exactly one row is used automatically; if
the phone or name is still blank the SST862 school contact popup is
offered. A blank phone after the popup is blocked (ERR,6) and a blank name
is blocked (ERR,7).

Source: SST582.RPG GETPHN subroutine and SST862 calls.

### BR-005: Message Text Assembly

**Rule:** The complete message is assembled from the template parts plus
the contact block (contact phone and contact name are embedded in the
second message part). The assembled text is shown to the user on the
selection screen before any student is listed.

Source: SST582.RPG SCR01 message assembly (MSGTX1 + MSGTX2, MSGTEL, TSCHM;
SETON 81 message display).

### BR-006: Class Selection Chain (Course -> Classes)

**Rule:** The candidate classes are found by: the course file (SGMCCTJ1)
positioned on the course code, then the school+course class list (SGMCLSL1)
with only active (status 'A') classes included.

Source: SST582.RPG LDSFLE (SGMCCTJ1 SETLL; SGMCLSL1 KLIST; SCLSTS = 'A'
filter).

### BR-007: Student Eligibility -- Finished Students Excluded

**Rule:** Students are listed from the student-class list (SSTMTML2) per
candidate class. A student is skipped when the course period is finished
(start = end) or when the end date is on/before the system date and
non-zero.

Source: SST582.RPG GETNSL (skip on SSMCSD = SSMCED; SSMCED <= WSYSD and
SSMCED <> 0).

### BR-008: Student Phone Must Be a Valid Singapore Mobile

**Rule:** The student's own phone is usable only if, after the '+' filter,
it begins with '+65' and passes the CHKMBL validity check. The '+65'
prefix is stripped from the stored value before validation. Otherwise the
phone is rejected for that student.

Source: SST582.RPG GETMST ('+65' prefix test; CHKMBL call).

### BR-009: Household Phone Fallback

**Rule:** When the student's own phone is blank or invalid, household
phones (SSTHHYL1, keyed by household number) are scanned and the first
'+65' + CHKMBL-valid number is used; the source type recorded is Father
(02), Mother (03) or Guardian (04) per household type F/M/G; the student's
own number is source 01. A student with no valid number cannot be
selected. The household read follows amendment 15122 (SSTHHYL1); the old
*STHHD reference is commented out.

Source: SST582.RPG GETHHY / GETTYP (15122).

### BR-010: Row Selection Supports Inspection Marks

**Rule:** On the student list, 'S' opens the student-class enquiry
(SST604) and 'I' opens the class details (SGM601). Only 'X' marks a row
for sending; any other non-blank mark is rejected (ERR,8); blank marks are
cleared on update.

Source: SST582.RPG SCR02 loop (SST604 / SGM601 calls; ERR,8).

### BR-011: SMS Balance Must Cover the Selection

**Rule:** The selectable count (WCNT) must not exceed the user's SMS
balance (WBALN, OPTIONE key 0183), checked before the list is released
(ERR,5). An empty list is blocked (ERR,4); accepting with no 'X' row is
blocked (ERR,4 on the pre-check; the source reuses ERR,9 text on the final
post-write check -- see technical observation).

Source: SST582.RPG (WCNT vs WBALN; SCR02 checks).

### BR-012: Staging, Not Sending, Happens in This Program

**Rule:** On accept (Cmd 07) the program writes one WRKLBL row per
selected student (student, name, phone, class, school) and one WRKFIL row
(WFDAF1 = full assembled text; WFDAF2 left blank), then returns CANCOD =
'OK'. The controller (SST582CL) calls SST895 with (MSGSRC, MSGTYP, SCH,
REFSRC, MSGTX1, MSGTX2) to transmit. Message source is '1 ', message type
'SCH', recipient source 'C' (student).

Source: SST582.RPG Cmd 07 block; SST582CL (SST895 call).

### BR-013: Work Files Are Per-Run and Cleaned Up

**Rule:** MBRGET/ADDMBR/ADDLFMBR allocate a unique member for WRKLBL,
WRKLBLL1 and WRKFIL; OVRDBF overrides; after the run DLTOVR and ZAPMBR
remove them. The program also deletes leftover work-file records at start.

Source: SST582CL; SST582.RPG startup delete loops.

---

## 5. Process Flow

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

---

## 6. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | School user authority level 1 via SGM580 (controller) | exit, no screen |
| V2 | Template #43 exists | ERR,1 (text reuse, see 23.4) |
| V3 | Template active | ERR,9 |
| V4 | School entered and exists | ERR,2 |
| V5 | School authority when non-default (SGM527) | ERR,1 |
| V6 | Course code entered and exists | ERR,3 |
| V7 | Contact phone resolvable | ERR,6 |
| V8 | Contact name not blank | ERR,7 |
| V9 | Student phone '+65' + CHKMBL valid, else household fallback | row not selectable |
| V10 | List not empty | ERR,4 |
| V11 | Balance >= selectable count | ERR,5 |
| V12 | Selection mark 'X' | ERR,8 |
| V13 | At least one row selected on accept | ERR,4 / ERR,9 (text reuse) |

---

## 7. Data Entities

### SMS Message Template (MKTSMT)
Template #43 supplies the fixed lesson-delay text; must be status 'A'.

### School (TBLSTR)
School number/name validity for the entered school.

### Course Files (SGMCCTL1, SGMCCT, SGMCCTJ1)
Course code validation (SGMCCTL1) and the course-to-class chain (SGMCCTJ1).

### Class List (SGMCLSL1)
Active (status 'A') classes of the school+course pair; the candidate set.

### Student-Class List (SSTMTML2)
Per-class students with course start/end dates and phone; basis of the
eligible-student list.

### Student (SSTMST / SSTMSX)
Name and own phone (SSPAGR); household linkage for the fallback.

### Household Phone (SSTHHYL1)
Fallback phones with type F/M/G.

### Store SMS Contact (MKTSTE)
Type 'S' rows: school contact phone and "name appeared in SMS".

### Work Files (WRKLBL, WRKLBLL1, WRKFIL)
Per-run staging: student list and per-student message.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose |
|---|---|
| SGM580 | School user authority gate (controller) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Per-run work-file member management (controller) |
| SST895 | SMS send hand-off after OK (controller) |
| SGM526 | School search popup (Cmd 02) |
| SGM527 | School authority check |
| SST862 | School contact selection popup (Cmd 03) |
| SGM507 | Course code search popup (Cmd 05) |
| SST604 | Student-class enquiry ('S' selection) |
| SGM601 | Class details ('I' selection) |
| CHKMBL | Mobile number validity |
| DATE10 / DAT507 | System date with century / date format conversion |

### Database Files Used

Read: SST582FM, MENUCTL, OPTIONE, TBLSTR, SGMCCTL1, SGMCCT, SGMCCTJ1,
SGMCLSL1, SSTMSX, SSTMST, SSTHHYL1, SSTMTML2, MKTSMT, MKTSTE.
Write: WRKLBLL1, WRKFIL.

---

## 9. Security and Authorization

- Controller-level gate: SGM580 with source 'SCH', minimum level 1.
- School-level check: SGM527 when the selected school differs from the
  user's default school.
- SMS balance enforced from OPTIONE (key 0183).
- Screen banner reminds the user that all SMS are logged and the user is
  responsible for message contents.

---

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 01 | You are not authorised to send sms for this store. |
| 02 | Please enter a valid school code. |
| 03 | Pls enter valid course code. |
| 04 | There is no record selected for SMS to be sent. |
| 05 | SMS bal qty is not sufficient for this class to send message. |
| 06 | Contact phone number not found.Pls check SMS school contact file. |
| 07 | School name is blank, check School Contac# ! |
| 08 | Pls use 'X' to select student. |
| 09 | Template Message is not active, not allow to send. |

Note: the source has no "template does not exist" text of its own; a
missing template #43 surfaces as error 01 text, and the final no-selection
check on accept surfaces as error 09 text (technical observation, section
23.4 of the FS).

---

## 11. Known Gaps and Business Risks

- SST895 (SMS send), SST862, SGM526, SGM507, CHKMBL are not staged in this
  project; their internal behaviour is "Unable to determine from source
  code."
- The exact menu option that invokes SST582CL is not part of the staged
  source.
- The commented-out *STHHD household file shows an earlier design; current
  behaviour uses SSTHHYL1 (15122).
- Template #43 text content is data (MKTSMT), not source.
- The error-index reuse (ERR,1 for missing template; ERR,9 for the final
  no-selection check) means users can see misleading messages; this is
  documented behaviour of the current source, not a documentation gap.

---

## 12. Considerations for Modernisation

- Externalise template number 43 (and template selection) as configuration.
- Re-implement per-run work-file staging as a transactional outbox.
- Fix the error-index reuse so missing-template and no-selection failures
  show their own messages.
- Consolidate the phone-resolution cascade (student own, then household
  F/M/G) into a shared service with S591/S592, which implement the same
  logic.
- Unify the three SMS-send hand-off programs (SST951, SST895) into one
  documented send interface if they remain distinct in production.

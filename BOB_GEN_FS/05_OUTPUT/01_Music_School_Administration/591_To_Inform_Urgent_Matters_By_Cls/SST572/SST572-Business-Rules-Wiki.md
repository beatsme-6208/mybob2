# To Inform Urgent Matters - By Cls
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
"To Inform Urgent Matters - By Cls" module (SST572, module S591) in plain business
language. It is intended for business stakeholders, system analysts, testers, and
anyone planning migration or modernisation work.

All rules are traced directly to the staged source code (SST572CL.CLP, SST572.RPG,
SST572FM.DSPF). Statements marked "Unable to determine from source code" indicate
areas where the source does not provide sufficient evidence to make a definitive
claim.

This module lets a school user prepare and stage an SMS urgent-matter message to
every eligible student of one class. It does not itself transmit SMS; on accept it
writes a student/message work file and returns control to the controller, which
hands the message to the SMS sending program.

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
| Module Name | To Inform Urgent Matters - By Cls |
| Module No. | S591 |
| Primary Program | SST572 |
| Controller | SST572CL (CL wrapper with SGM580 auth gate and SMS send hand-off) |
| Screen File | SST572FM |
| DDS Record Formats | SCRN0 (message text entry), SCRN1 (class selection), SCRN2 (student list control), SCRN3 (student list subfile), SCRN4 (footer) |
| Primary Database Files | SSTMTML2 (student-class list), MKTSMT (SMS message template #33), MKTSTE (store contact, SMS type), SGMCLS / SGMCLJ / SGMCLJL1 / SGMCCU (class files), STCMSX / SSTMSX / SSTMST (student files), SSTHHYL1 (household phones), TBLSTR (school names), OPTIONS (age limit), OPTIONE (SMS balance) |
| Work Files (write) | WRKLBL / WRKLBLL1 (student list), WRKFIL (per-student message data) |
| Business Area | Music School Administration -- SMS / Urgent Matters Communication |

---

## 2. How to Access This Module

The menu calls controller program SST572CL. The controller retrieves the current
user profile, calls SGM580 with message source 'SCH' and minimum level 1, and
exits immediately unless SGM580 returns 'OK'. Only then are the work-file members
created, the work files overridden, and SST572 called. If SST572 returns 'OK' the
controller calls SST951 to hand the staged message to SMS sending; either way the
work-file overrides are removed and the work-file members are zapped.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST572-User-Stories.md.

- **US-001:** Enter the urgent-matter message text
- **US-002:** Select a class and see the eligible student list
- **US-003:** Let the system resolve a valid mobile phone per student
- **US-004:** Pick the students to message and confirm the SMS balance
- **US-005:** Stage the selected students and message for SMS sending
- **US-006:** Be restricted to classes at schools I am authorised for
- **US-007:** Inspect the class or school contact before sending

---

## 4. Business Rules

### BR-001: Single Fixed Message Template (#33)

**Rule:** The message is always built from SMS message template #33, hard-coded in
the program. The template text (SMTTXT) is split into three parts (MSG01, MSG02,
MSG03); parts 1 and 2 form the text actually written to each student's message
record (MSGTX1 + MSGTX2). The template must exist and be active (SMTSTS = 'A');
otherwise sending is blocked with an error.

Source: SST572.RPG (WMTNUM initialised to 33; CHAIN MKTSMT; ERR,9 for not active,
ERR,11 for missing template).

### BR-002: Message Text Must Be Entered

**Rule:** On the first screen the user must type message text (field YTXT2H)
before proceeding; blank text is rejected.

Source: SST572.RPG SCR00 validation (ERR,12).

### BR-003: One Class per Message Run

**Rule:** The user enters one class number on the second screen. The class must
exist in the class master (SGMCLS); a blank or non-existent class is rejected.

Source: SST572.RPG SCR01 (ERR,2 / ERR,3).

### BR-004: School Authority Check When Class Is Outside Default School

**Rule:** If the selected class belongs to a school different from the user's
default school, the user's school authority is verified via SGM527; users without
authority for that school are blocked.

Source: SST572.RPG SCR01 (SGM527 call; ERR,1).

### BR-005: School Contact Phone Is Resolved Automatically, With Fallback

**Rule:** The "name appeared in SMS" contact block is resolved from the store
contact file (MKTSTE) for the class school, type 'S' (SMS). If exactly one SMS
contact exists it is used automatically; if none or more than one exist, the user
is taken to the school contact selection popup (SST862). If no contact phone can
be obtained, sending is blocked; a blank contact name is also blocked.

Source: SST572.RPG GETPHN subroutine and SST862 call (ERR,7 / ERR,10).

### BR-006: Student Eligibility -- Completed and Expired Students Excluded

**Rule:** Students of the class are listed from the student-class list (SSTMTML2).
Students whose course period is finished (start = end) or whose end date is on or
before the system date are skipped and never listed.

Source: SST572.RPG LDSFLE (skip on SSMCSD = SSMCED or end date <= system date).

### BR-007: Future-Start Students Are Included (Amendment 180420)

**Rule:** Students whose course has a future start date are now included in the
list. An earlier version (250815) that skipped future-start students was removed
and its skip code is commented out (18040C).

Source: SST572.RPG LDSFLE (18040C commented block; header amendment 180420).

### BR-008: Student Phone Must Be a Valid Singapore Mobile

**Rule:** The student's own phone (SSPAGR) is usable only if, after the '+' filter,
it begins with '+65' and passes the CHKMBL mobile validity check. Otherwise the
phone is rejected for that student.

Source: SST572.RPG GETMST ('+65' prefix test; CHKMBL call; ERRHP# check).

### BR-009: Household Phone Fallback

**Rule:** When the student's own phone is blank or invalid, the system falls back
to household phones (SSTHHYL1, keyed by household number). The first household
phone that is '+65' prefix and CHKMBL-valid is used. The source type recorded is
Father (02), Mother (03), or Guardian (04) based on the household type (SHYTYP
F/M/G); the student's own number is source 01. If no valid household phone exists
the student cannot be selected.

Source: SST572.RPG GETHHY / GETTYP subroutines (15122 amendment: read *STHHY
household instead of the old commented household file).

### BR-010: Age Limit Check Code Is Disabled

**Rule:** A commented-out block (16074C) shows that an age-limit filter
(against the age limit stored in OPTIONS key 8220, via student file SST509)
existed. In the current code the age-limit skip is commented out, so age does not
filter the list; the household fallback in BR-009 is the active path for
invalid/blank student phones.

Source: SST572.RPG lines 653-700 (16074C commented block).

### BR-011: SMS Balance Must Cover the Selection

**Rule:** Before the list screen is released, the count of selectable students
(WCNT) is compared against the user's SMS balance (WBALN, from OPTIONE key 0183).
If the balance is lower, sending is blocked. On accept, the number actually
selected must also be greater than zero.

Source: SST572.RPG (WCNT vs WBALN, ERR,5; WCNT = 0, ERR,6).

### BR-012: Selection Mark Must Be 'X'

**Rule:** On the student list each row carries a selection flag. Only rows marked
'X' are accepted; any other non-blank mark is rejected with a prompt to use 'X'.
Blank rows are silently cleared on update.

Source: SST572.RPG SCR03 loop (SEL = 'X' counted; SEL <> ' ' and <> 'X' gives
ERR,8).

### BR-013: Staging, Not Sending, Happens in This Program

**Rule:** On accept (Cmd 07) the program writes one row per selected student to
the student-list work file (WRKLBL: student, phone, class, teacher, times) and
one message row per selected student to the message work file (WRKFIL: message
part 1 = full text, part 2 = contact block), then returns CANCOD = 'OK'. The
controller (SST572CL) then calls SST951 to transmit. Message source is '1 '
(By Class), message type 'SCH', recipient source 'C' (student).

Source: SST572.RPG Cmd 07 block; SST572CL (SST951 call).

### BR-014: Work Files Are Per-Run and Cleaned Up

**Rule:** The controller allocates a unique work-file member (MBRGET), adds
members to WRKLBL, WRKLBLL1 and WRKFIL (ADDMBR / ADDLFMBR), overrides the files
to that member, and after the run removes the overrides and zaps all three
members (ZAPMBR). Each run therefore starts from an empty work file; the program
also defensively deletes any leftover work-file records at start.

Source: SST572CL (MBRGET / ADDMBR / ADDLFMBR / OVRDBF / DLTOVR / ZAPMBR);
SST572.RPG startup delete loop.

---

## 5. Process Flow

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

---

## 6. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | School user authority level 1 via SGM580 (controller) | exit, no screen |
| V2 | Message text entered | ERR,12 |
| V3 | Class number entered | ERR,2 |
| V4 | Class exists in class master | ERR,3 |
| V5 | School authority when class school differs from default (SGM527) | ERR,1 |
| V6 | SMS message template #33 exists | ERR,11 |
| V7 | Template status active | ERR,9 |
| V8 | School contact phone resolvable | ERR,7 |
| V9 | Contact name not blank | ERR,10 |
| V10 | Student phone '+65' prefix and CHKMBL valid, else household fallback | row not selectable |
| V11 | SMS balance >= selectable count | ERR,5 |
| V12 | At least one row exists in list | ERR,4 / ERR,6 |
| V13 | Selection mark 'X' | ERR,8 |

---

## 7. Data Entities

### SMS Message Template (MKTSMT)

Template #33 supplies the fixed urgent-matter text. Text field SMTTXT is split
into three message parts. Status 'A' = active; only active templates may be used.

### Student-Class List (SSTMTML2)

Keyed by class. Supplies student number, course start/end dates, student phone.
Basis of the eligible-student list (BR-006, BR-007).

### Store Contact (MKTSTE)

Keyed by store/school. Type 'S' rows hold the school SMS contact phone and name.
One row per school is required for auto-resolution (BR-005). Maintained by module
S593 (SST902).

### Household Phone (SSTHHYL1)

Household phones keyed by household number, with type F/M/G. Fallback source of
the mobile number when the student's own number is unusable (BR-009).

### Student Master (SSTMST / SSTMSX)

Student name and phone (SSPAGR). Chain by student number to resolve the
student's own mobile.

### School / Class Reference Files

TBLSTR (school names), SGMCLS (class master), SGMCLJ / SGMCLJL1 (class
schedules), SGMCCU (class-unit), STCMSX / SSTMSX (student cross references),
OPTIONS (8220 = age limit, historical), OPTIONE (0183 = SMS balance).

### Work Files (WRKLBL / WRKLBLL1 / WRKFIL)

Per-run staging. WRKLBL lists the selected students; WRKFIL carries the message
text and contact block per student for the sending program SST951.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose |
|---|---|
| SGM580 | School user authority gate (controller) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Per-run work-file member management (controller) |
| SST951 | SMS send hand-off after OK (controller) |
| SGM527 | School authority check for non-default school |
| SST862 | School contact selection popup |
| SGM601 | Class view popup |
| SGM602 | Class search popup |
| SST509 | Age-limit student check (legacy, path disabled) |
| CHKMBL | Mobile number validity check |
| DATE10 / DAT507 | System date with century / date format conversion |
| GETPHN / GETMST / GETHHY / GETTYP | Internal subroutines (phone resolution) |

### Database Files Used

Read: SST572FM, MENUCTL, OPTIONS, OPTIONE, TBLSTR, SGMCLS, SGMCLJ, SGMCLJL1,
SGMCCU, SSTMSX, SSTMST, SSTHHYL1, SSTMTML2, MKTSMT, MKTSTE.
Write: WRKLBLL1, WRKFIL.

---

## 9. Security and Authorization

- Controller-level gate: SGM580 with source 'SCH', minimum level 1; program
  exits if not authorised.
- School-level check: SGM527 when the class belongs to a school other than the
  user's default school.
- SMS balance enforced from OPTIONE (key 0183) for the internal user.
- Screen banner reminds the user: all SMS sent are logged and the user is
  responsible for message contents.

---

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 01 | You are not authorised to send sms for this store. |
| 02 | Please enter a valid class code. |
| 03 | Class does not exist. |
| 04 | There is no record in the list. |
| 05 | SMS bal qty is not sufficient for this class to send message. |
| 06 | There is no record selected for SMS to be sent. |
| 07 | Contact phone number not found. Pls check SMS school contact file. |
| 08 | Pls use 'X' to select student. |
| 09 | Template Message is not active, not allow to send. |
| 10 | Store name is blank, check store contact# ! |
| 11 | Template Message does not exist. |
| 12 | Please enter message text. |

---

## 11. Known Gaps and Business Risks

- SST951 (SMS send), SST862, SGM601, SGM602, CHKMBL, SST509 are not staged in
  this project; their internal behaviour is "Unable to determine from source
  code."
- The exact menu option that invokes SST572CL is not part of the staged source.
- The commented-out *STHHD household file and the 16074C age-limit block show
  earlier designs; current behaviour follows BR-009/BR-010 only.
- Template #33 text content is data (MKTSMT), not source; the actual wording of
  the urgent-matter SMS is not recoverable from source code.

---

## 12. Considerations for Modernisation

- Externalise template number 33 (and template selection) as configuration.
- Re-implement the work-file staging (WRKLBL/WRKFIL + member override) as a
  transactional outbox or message queue.
- Consolidate phone resolution (student own, then household F/M/G) into a single
  documented resolution service; the current two-level fallback with '+65'
  prefix and CHKMBL checks is a natural candidate.
- The disabled age-limit logic should be either removed or re-enabled with a
  clear policy decision.
- Migrate hard-coded error table (ERR,1..12) to a message catalogue.

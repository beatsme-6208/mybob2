# To Inform Urgent Matters By Tchr#
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of
the "To Inform Urgent Matters By Tchr#" module (SST580, module S592) in plain
business language. It is intended for business stakeholders, system analysts,
testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code (SST580CL.CLP,
SST580.RPG, SST580FM.DSPF). Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module lets a school user prepare and stage an SMS urgent-matter message
to students across the classes of one teacher for one course over a date
range. Like module S591 it does not transmit SMS itself; on accept it writes
student/message work files and the controller hands them to the SMS send
program.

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
| Module Name | To Inform Urgent Matters By Tchr# |
| Module No. | S592 |
| Primary Program | SST580 |
| Controller | SST580CL (CL wrapper with SGM580 auth gate and SMS send hand-off) |
| Screen File | SST580FM |
| DDS Record Formats | SCRN0 (message text), SCRN1 (teacher/course/date selection), SCRN2 (student list control), SCRN3 (student list subfile), SCRN4 (footer) |
| Primary Database Files | MKTSMT (SMS template #33), MKTSTE (store SMS contact), TBLSTR (schools), STCMST (teacher master), SGMCCTL1 / SGMCCT / SGMCCTJ1 (course files), SGMCLSL1 / SGMCLJ (class schedule), SGMCLML1 / SSTMTFL1 (on-demand classes), SSTMTML2 (student-class list), SSTMST / SSTMSX (students), SSTHHYL1 (household phones), INVCAL (calendar), OPTIONE (SMS balance) |
| Work Files (write) | WRKLBL / WRKLBLL1 (student list), WRKFIL (per-student message), WRKAUD (audited weekdays) |
| Business Area | Music School Administration -- SMS / Urgent Matters Communication |

---

## 2. How to Access This Module

The menu calls controller program SST580CL. The controller retrieves the
user profile, calls SGM580 with source 'SCH' and minimum level 1, and exits
unless SGM580 returns 'OK'. It then allocates work-file members for WRKLBL,
WRKLBLL1, WRKFIL (MBRGET / ADDMBR / ADDLFMBR), overrides them, calls SST580,
and on 'OK' calls SST951 to hand the staged message to SMS sending. The
overrides are removed and the work-file members zapped on exit.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in
SST580-User-Stories.md.

- **US-001:** Enter the urgent-matter message text
- **US-002:** Select school, teacher, course and the date range
- **US-003:** See the eligible students across the teacher's classes
- **US-004:** Let the system resolve a valid mobile phone per student
- **US-005:** Inspect class or student-class details before sending
- **US-006:** Pick the students to message and confirm the SMS balance
- **US-007:** Stage the selected students and message for SMS sending
- **US-008:** Be restricted to schools I am authorised for

---

## 4. Business Rules

### BR-001: Single Fixed Message Template (#33)

**Rule:** The message is always built from SMS message template #33,
hard-coded. The template must exist (ERR,11) and be active, status 'A'
(ERR,9). The template text plus the user entered text form the complete SMS
text written for each selected student.

Source: SST580.RPG (WMTNUM = 33; CHAIN MKTSMT; header note "Hard code message
template number 33").

### BR-002: Message Text Must Be Entered

**Rule:** Message text (YTXT2H) is required on the first screen; blank is
rejected (ERR,12).

Source: SST580.RPG SCR00.

### BR-003: Selection Is By School + Teacher + Course + Date Range

**Rule:** Unlike the by-class module, this module targets all classes of one
teacher for one course within a date range. All of school, teacher number,
course code, date from and date to are required and validated (ERR,2/13/15/17
for blanks; ERR,3/14/16/18 for validity).

Source: SST580.RPG SCR01 validations.

### BR-004: School Authority Check

**Rule:** The school must exist in the school table (ERR,2); when it differs
from the user's default school, SGM527 verifies the user's authority for it
(ERR,1).

Source: SST580.RPG SCR01 (TBLSTR chain; SGM527 call).

### BR-005: Teacher And Course Validity

**Rule:** The teacher number must exist in the teacher master (ERR,14) and the
teacher name is resolved via SST508. The course code must exist in the course
table (ERR,3).

Source: SST580.RPG SCR01 (STCMST chain ERR,13/14; SST508 name; SGMCCTL1 chain
ERR,3).

### BR-006: Date Range Rules

**Rule:** Date from and date to are required (ERR,15/17), must be in valid
date format (ERR,16/18 via SGM525), within the valid year range (DAT506),
century-built (DAT512), the range must run forward (to >= from, ERR,19) and
the start must be on or after the system date (ERR,20). The calendar file
(INVCAL) is chained for both end dates to produce the weekday literals and to
populate the audited-weekday work file (WRKAUD) with the distinct days of the
week present in the range.

Source: SST580.RPG SCR01 date block (SGM525, DAT506, DAT512, INVCAL chains,
WRKAUD population).

### BR-007: School Contact Phone Resolution

**Rule:** The "name appeared in SMS" contact block is resolved from MKTSTE
type 'S' for the selected school: exactly one row is used automatically;
otherwise the SST862 school contact popup is offered. No phone (ERR,7) or
blank name (ERR,10) blocks sending.

Source: SST580.RPG GETPHN subroutine and SST862 calls.

### BR-008: Class Selection Chain (Course -> Classes -> Schedules)

**Rule:** The candidate classes are found by: the course file (SGMCCTJ1) for
the course code, then the school+course class list (SGMCLSL1, status 'A'
only), then the class schedules (SGMCLJ) filtered to those taught by the
selected teacher whose class dates overlap the entered range. Schedule rows
falling on an audited weekday (WRKAUD) are excluded.

Source: SST580.RPG LDSFLE (SGMCCTJ1 SETLL; SGMCLSL1 KLIST; SGMCLJ filter with
WRKAUD day test).

### BR-009: Student Eligibility -- Date Window Filtering

**Rule:** Students are listed from the student-class list (SSTMTML2) per
candidate class. A student is skipped when the course period is finished
(start = end), when the start date is after the range end, or when the end
date is before the range start.

Source: SST580.RPG GETNSL (skip conditions SSMCSD = SSMCED, SSMCSD > to,
SSMCED < from).

### BR-010: On-Demand Classes Treated Separately (20072)

**Rule:** Classes with class type 'D' (on-demand) follow a different listing
path (amendment 20072): the on-demand class list (SGMCLML1, type 'D', status
'A') and the on-demand student list (SSTMTFL1, status 'W' or 'B') are used
instead of the normal schedule-driven list.

Source: SST580.RPG GETNSL / on-demand path (YCMTYP 'N' vs 'D'; 20072 prefix).

### BR-011: Student Phone Must Be a Valid Singapore Mobile

**Rule:** The student's own phone is usable only if, after the '+' filter, it
begins with '+65' and passes the CHKMBL validity check; otherwise it is
rejected for that student.

Source: SST580.RPG GETMST.

### BR-012: Household Phone Fallback

**Rule:** When the student's own phone is blank or invalid, household phones
(SSTHHYL1) are scanned and the first '+65' + CHKMBL-valid number is used,
with source type Father (02), Mother (03) or Guardian (04) per household type
F/M/G; the student's own number is source 01. A student with no valid number
cannot be selected. The household read follows amendment 15122 (SSTHHYL1);
the old *STHHD reference is commented out.

Source: SST580.RPG GETHHY / GETTYP (15122).

### BR-013: Row Selection Supports Inspection Marks

**Rule:** On the student list, 'S' opens the student-class enquiry (SST604)
and 'I' opens class details (SGM601 for normal classes, SGM663 for on-demand
classes). Only 'X' marks a row for sending; other non-blank marks are
rejected (ERR,8); blank marks are cleared.

Source: SST580.RPG SCR02 loop (SST604 / SGM601 / SGM663 calls; ERR,8).

### BR-014: SMS Balance Must Cover the Selection

**Rule:** The selectable count must not exceed the user's SMS balance
(OPTIONE key 0183) (ERR,5); an empty list is blocked (ERR,4); accepting with
no 'X' row is blocked (ERR,6).

Source: SST580.RPG (WCNT vs WBALN; SCR02 checks).

### BR-015: Staging, Not Sending, Happens in This Program

**Rule:** On accept (Cmd 07) the program writes one WRKLBL row per selected
student (student, phone, class, school -- without teacher/times fields used
in the by-class variant) and one WRKFIL row (WFDAF1 = full text, WFDAF2 =
contact block), then returns CANCOD = 'OK'. The controller (SST580CL) calls
SST951 to transmit. Message source is '3 ' (By Teacher), message type 'SCH',
recipient source 'C' (student).

Source: SST580.RPG Cmd 07 block; SST580CL (SST951 call).

### BR-016: Work Files Are Per-Run and Cleaned Up

**Rule:** MBRGET/ADDMBR/ADDLFMBR allocate a unique member for WRKLBL,
WRKLBLL1 and WRKFIL; OVRDBF overrides; after the run DLTOVR and ZAPMBR remove
them. The program also deletes leftover work-file records at start. WRKAUD
(additional audited-day file) is written per run.

Source: SST580CL; SST580.RPG startup delete loops.

---

## 5. Process Flow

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

---

## 6. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | School user authority level 1 via SGM580 (controller) | exit, no screen |
| V2 | Message text entered | ERR,12 |
| V3 | School entered and exists | ERR,2 |
| V4 | School authority when non-default (SGM527) | ERR,1 |
| V5 | Teacher number entered | ERR,13 |
| V6 | Teacher exists in teacher master | ERR,14 |
| V7 | Course code entered and exists | ERR,3 |
| V8 | Date from entered | ERR,15 |
| V9 | Date from format valid | ERR,16 |
| V10 | Date to entered | ERR,17 |
| V11 | Date to format valid | ERR,18 |
| V12 | Date to >= date from | ERR,19 |
| V13 | Date from >= system date | ERR,20 |
| V14 | SMS template #33 exists and active | ERR,11 / ERR,9 |
| V15 | School contact phone resolvable, name not blank | ERR,7 / ERR,10 |
| V16 | Student phone '+65' + CHKMBL valid, else household fallback | row not selectable |
| V17 | List not empty | ERR,4 |
| V18 | Balance >= selectable count | ERR,5 |
| V19 | Selection mark 'X' | ERR,6 / ERR,8 |

---

## 7. Data Entities

### SMS Message Template (MKTSMT)
Template #33 supplies the fixed urgent-matter text; must be status 'A'.

### School (TBLSTR) and Teacher Master (STCMST)
School number/name validity; teacher number/name validity. Teacher name is
concatenated by SST508.

### Course Files (SGMCCTL1, SGMCCT, SGMCCTJ1)
Course code validation (SGMCCTL1) and the course-to-class chain (SGMCCTJ1).

### Class Schedule (SGMCLSL1, SGMCLJ)
Active classes of school+course (SGMCLSL1, status 'A') and per-teacher
schedules with class dates (SGMCLJ).

### On-Demand Files (SGMCLML1, SSTMTFL1)
On-demand classes (type 'D', status 'A') and on-demand students (status 'W'
or 'B') used by the 20072 on-demand path.

### Student-Class List (SSTMTML2)
Per-class students with course start/end dates and phone; basis of the
eligible-student list with range filtering.

### Household Phone (SSTHHYL1)
Fallback phones with type F/M/G.

### Store SMS Contact (MKTSTE)
Type 'S' rows: school contact phone and "name appeared in SMS".

### Calendar (INVCAL)
Chained per date to obtain weekday; builds the audited-day set (WRKAUD).

### Work Files (WRKLBL, WRKLBLL1, WRKFIL, WRKAUD)
Per-run staging: student list, per-student message, audited weekdays.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose |
|---|---|
| SGM580 | School user authority gate (controller) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Per-run work-file member management (controller) |
| SST951 | SMS send hand-off after OK (controller) |
| SGM527 | School authority check |
| SST862 | School contact selection popup |
| STC501 | Teacher search popup (Cmd 02) |
| SGM507 | Course code search popup (Cmd 05) |
| SST508 | Teacher name concatenation |
| SGM525 / DAT506 / DAT512 | Date format / year range / century utilities |
| SST604 | Student-class enquiry ('S' selection) |
| SGM601 | Class details ('I' selection, normal) |
| SGM663 | On-demand class details ('I' selection) |
| CHKMBL | Mobile number validity |
| DATE10 | System date with century |

### Database Files Used

Read: SST580FM, MENUCTL, OPTIONE, INVCAL, TBLSTR, SGMCLML1, SSTMTFL1,
SGMCLSL1, SGMCLJ, SGMCCTL1, SGMCCT, SGMCCTJ1, STCMST, SSTMSX, SSTMST,
SSTHHYL1, SSTMTML2, MKTSMT, MKTSTE.
Write: WRKLBLL1, WRKFIL, WRKAUD.

---

## 9. Security and Authorization

- Controller-level gate: SGM580 with source 'SCH', minimum level 1.
- School-level check: SGM527 when the entered school differs from the user's
  default school.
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
| 04 | There is no record in the browse list. Please check. |
| 05 | SMS bal qty is not sufficient for this class to send message. |
| 06 | There is no record selected for SMS to be sent. |
| 07 | Contact phone number not found. Pls check SMS school contact file. |
| 08 | Pls use 'X' to select student. |
| 09 | Template Message is not active, not allow to send. |
| 10 | Store Name is blank, check School Contac# ! |
| 11 | Template Message does not exist. |
| 12 | Please enter message text. |
| 13 | Teacher # must not be blank. |
| 14 | Teacher # is not valid. |
| 15 | Date from must not be blank ! |
| 16 | Date from must be in YYYYMM format. |
| 17 | Date to must not be blank ! |
| 18 | Date to must be in YYYYMM format. |
| 19 | Date to must be >= date from. |
| 20 | Date from must be >= system date. |

---

## 11. Known Gaps and Business Risks

- SST951, SST862, STC501 (staged copy exists), SGM507, SST508 (staged),
  SST604 (staged), SGM601 (staged), SGM663 (staged), CHKMBL are external;
  unstaged ones are "Unable to determine from source code." internally.
- The exact menu option that invokes SST580CL is not part of the staged
  source.
- The commented-out *STHHD household file shows an earlier design; current
  behaviour uses SSTHHYL1 (15122).
- Template #33 text content is data (MKTSMT), not source.
- The meaning of audited weekdays (which weekdays are "audited" and why
  schedules on those days are excluded) is not explained in source; the
  mechanism (INVCAL-driven WRKAUD population and day-of-week exclusion) is
  confirmed, the business policy behind it is "Unable to determine from
  source code."

---

## 12. Considerations for Modernisation

- Externalise template number 33 as configuration.
- Re-implement per-run work-file staging (WRKLBL/WRKFIL/WRKAUD + member
  override) as a transactional outbox.
- Consolidate the normal vs on-demand class listing (BR-008 vs BR-010) into
  one documented pipeline; the dual path is a maintenance hotspot.
- Document the audited-weekday policy or remove it if obsolete.
- Migrate the hard-coded error table (ERR,1..20) to a message catalogue;
  note the date error texts say "YYYYMM" while the fields are full dates.

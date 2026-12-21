# To Inform Teacher On MC
## Entity Relationship Diagram (Business View)

> **Module:** To Inform Teacher On MC (SST861CL / SST861)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (utilities)
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, TBLSTR, SGMCCU, STCMSX, SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, *STHHD, MKTSMT, MKTSTE, SGMOPN, SGMOPD, INVCAL, OPTIONE, OPTIONS, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL, SST861FM (display)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class # | Existence, active status, school, course unit, actual start/end dates |
| Class Schedule | SGMCLJ (view SGMCLJL1) | Class # (+ period) | Meeting day, start/end times, teacher; drives the default cancel/resume dates |
| School Master | TBLSTR | School # | School name shown on the selection screen |
| Course Unit | SGMCCU | Course Unit # | Course unit name and description shown on the selection screen |
| Teacher Master | STCMSX | Teacher # | Teacher name substituted into the SMS |
| Student-Class Registration | SSTMTML2 | Class # (+ student) | Which students belong to the class and for which dates |
| Student Master | SSTMSX | Student # | Student name |
| Student Contact | SSTMST | Student # | Student phone and birthdate (age) |
| Household Contact | SSTHHYL1 | Household # | Fallback phone (father/mother/guardian) and relationship |
| SMS Template | MKTSMT | Template # | Template number 2 text and active status |
| SMS School Contact | MKTSTE | School # (+ contact) | School contact phone and the name appeared in the SMS |
| School Operation Hours | SGMOPN (period) / SGMOPD (daily) | School # (+ day) | Operation period and daily time windows used in validation |
| Calendar | INVCAL | Century + YYMMDD | Date-to-weekday lookup for cancel and resume dates |
| SMS Options | OPTIONE (0183) / OPTIONS (8220) | Option code | SMS balance quantity; household age limit (used in the age-based household routing, section 3.14) |
| Selection Work List | WRKLBL (view WRKLBLL1) | per-session member | One row per selected student, handed to the SMS sender |
| Message Work File | WRKFIL | per-session member | Assembled message text per student, handed to the SMS sender |

Field-level detail below is derived from program usage in SST861.RPG; the physical
file DDS members are not staged, so storage lengths and full field lists are unable
to determine from source code.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "runs"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has meeting times"
    CLASS_MASTER }o--|| COURSE_UNIT : "teaches"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "assigned to"
    CALENDAR ||--o{ CLASS_SCHEDULE : "covers dates of"
    CLASS_MASTER ||--o{ STUDENT_CLASS_REG : "enrols"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_REG : "belongs to"
    STUDENT_MASTER ||--o| STUDENT_CONTACT : "holds phone and birthdate"
    STUDENT_CONTACT ||--o{ HOUSEHOLD_CONTACT : "member of household"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "provides"
    SCHOOL_MASTER ||--o{ SCHOOL_OPER_HOURS : "defines"
    CALENDAR ||--o{ SCHOOL_OPER_HOURS : "validates dates of"
    SMS_TEMPLATE ||--o{ SELECTION_WORK_LIST : "words the message for"
    SMS_SCHOOL_CONTACT ||--o{ MESSAGE_WORK_FILE : "name and phone in"
    STUDENT_CLASS_REG ||--o{ SELECTION_WORK_LIST : "source of"
    SELECTION_WORK_LIST ||--|| MESSAGE_WORK_FILE : "paired with"

    CLASS_MASTER {
        string ClassNumber
        string SchoolNumber
        string CourseUnitNumber
        string ClassStatus
        date ActualStartDate
        date ActualEndDate
    }
    CLASS_SCHEDULE {
        string ClassNumber
        date ScheduleStartDate
        date ScheduleEndDate
        string MeetingDayCode
        time LessonStartTime
        time LessonEndTime
        string TeacherNumber
    }
    STUDENT_CLASS_REG {
        string ClassNumber
        string StudentNumber
        date RegistrationStartDate
        date RegistrationEndDate
    }
    STUDENT_CONTACT {
        string StudentNumber
        string Phone
        date BirthDate
    }
    HOUSEHOLD_CONTACT {
        string HouseholdNumber
        string RelationshipType
        string Phone
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string TemplateText
        string Status
    }
    SMS_SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SCHOOL_OPER_HOURS {
        string SchoolNumber
        date PeriodStart
        date PeriodEnd
        string DayCode
        time WindowStart
        time WindowEnd
    }
    SELECTION_WORK_LIST {
        string StudentNumber
        string StudentName
        string Phone
        string ClassNumber
        string SchoolNumber
        string TeacherName
        time LessonStartTime
        time LessonEndTime
    }
    MESSAGE_WORK_FILE {
        string StudentNumber
        string StudentName
        string MessageText
        string TemplateText
    }
```

---

## 3. Entity Definitions

### 3.1 Class Master (SGMCLS)

Chained by class number to test existence and status; supplies the school, course
unit, and actual start/end dates.

| Field | Type | Business meaning |
|---|---|---|
| Class # | numeric | The class being cancelled |
| School # | numeric | School that runs the class (drives the per-school authority check) |
| Course Unit # | numeric | Link to the course unit |
| Class Status | char | Must be 'A' (active) to send the message |
| Actual Start Date | date (YYYYMMDD) | Earliest allowed cancel/resume date |
| Actual End Date | date (YYYYMMDD) | Latest allowed cancel/resume date |

Source: SST861.RPG lines 261-299 (CHAIN SGMCLS; SCLSTS check; STRNUM; SCLASD/SCLAED
used in validation and displayed after DMY conversion at lines 786-799).

### 3.2 Class Schedule (SGMCLJ; view SGMCLJL1)

Positioned by class number; the row whose start/end date range covers the cancel
date supplies the meeting day, lesson times, and teacher. The view is used as a
fallback to obtain the teacher when no covering row is found.

| Field | Type | Business meaning |
|---|---|---|
| Class # | numeric | Link to the class |
| Schedule Start Date | date | Period of the schedule row |
| Schedule End Date | date | Period of the schedule row |
| Meeting Day Code | char | Weekday on which the class meets (name via day-code table) |
| Lesson Start Time | time (hhmm) | Default for the cancel time and resume time |
| Lesson End Time | time (hhmm) | Displayed on the selection screen |
| Teacher # | numeric | Link to the teacher master |

Source: SST861.RPG lines 300-362 (SETLL/READ SGMCLJ with SCJSDT/SCJEDT coverage test;
CHAIN SGMCLJL1 fallback; TBLF04 day-name lookup).

### 3.3 School Master (TBLSTR)

Chained by school number; the school name is shown on the selection screen.

| Field | Type | Business meaning |
|---|---|---|
| School # | numeric | The school key (also the menu store code) |
| School Name | char | Displayed as the school on the selection screen |

Source: SST861.RPG lines 775-777 (CHAIN TBLSTR; MOVEL STRNAM YTRNAM).

### 3.4 Course Unit (SGMCCU)

Chained by the class's course unit number; name and description shown on the
selection screen.

| Field | Type | Business meaning |
|---|---|---|
| Course Unit # | numeric | Link from the class master |
| Course Unit Name | char | Displayed on the selection screen |
| Course Unit Description | char | Displayed on the selection screen |

Source: SST861.RPG lines 783-785 (CHAIN SGMCCU on SGUNUM).

### 3.5 Teacher Master (STCMSX)

Chained by teacher number; the teacher name is substituted into the SMS message
(text appears as the instructor in the template).

| Field | Type | Business meaning |
|---|---|---|
| Teacher # | numeric | From the class schedule row |
| Teacher Name | char | Substituted into the message (fragments 1 and 3) |

Source: SST861.RPG lines 345-346 (CHAIN STCMSX on YCJTCH; STASNM to YCJTCT) and
lines 708-709, 746 (MSGNM / MSGTNM substitution).

### 3.6 Student-Class Registration (SSTMTML2)

Positioned by class number; the source list of recipients. A registration is
included when it is not a zero-length period, has not ended before today, and the
registration start date is on or before the cancel date.

| Field | Type | Business meaning |
|---|---|---|
| Class # | numeric | Link to the class |
| Student # | numeric | Link to the student master/contact |
| Registration Start Date | date (YYYYMMDD) | Displayed; must be on/before the cancel date |
| Registration End Date | date (YYYYMMDD) | Displayed; zero or future means ongoing |

Source: SST861.RPG lines 924-935 (SETLL/READ SSTMTML2; skip conditions) and lines
937-948 (date formatting for display).

### 3.7 Student Master (SSTMSX)

Chained by student number for the student name.

| Field | Type | Business meaning |
|---|---|---|
| Student # | numeric | The student key |
| Student Name | char | Shown in the list and stored in the work files |

Source: SST861.RPG lines 954-956 (CHAIN SSTMSX; SSNAME to YSNAME/QSNAME).

### 3.8 Student Contact (SSTMST)

Chained by student number; supplies the student's phone (primary recipient number)
and birthdate (age, computed and used by the age-based household routing, section
3.14).

| Field | Type | Business meaning |
|---|---|---|
| Student # | numeric | The student key |
| Phone | char | Must start with "+65" for use; local number kept after stripping |
| Birth Date | date | Age computed by the age utility; if below the household age limit, forces the household phone routing |

Source: SST861.RPG lines 957-971 (CHAIN SSTMST; SST509 age call) and lines 976-1003
(phone format handling and mobile validation).

### 3.9 Household Contact (SSTHHYL1)

Positioned by the student's household number; the fallback phone source. Each
record is one household member contact with a relationship type; the first contact
with a valid phone is used, and the relationship is shown as the phone source
(Father / Mother / Guardian).

| Field | Type | Business meaning |
|---|---|---|
| Household # | numeric | Link from the student record |
| Relationship Type | char | F (Father), M (Mother), G (Guardian) |
| Phone | char | Must start with "+65" and pass mobile validation |

Source: SST861.RPG lines 1243-1285 (GETHHY: SETLL/READ SSTHHYL1 on SSHHDN) and
lines 1289-1301 (GETTYP: relationship to display text). Note: the old household
file (*STHHD) is not opened: its file spec (line 40, change 241122) is a comment
(column 7 '*') as is its old read (lines 1015-1017).

### 3.10 SMS Template (MKTSMT)

Chained by template number; the module is locked to template number 2. The text
(256 characters) is split into three fragments; the record must exist and its
status must be 'A'.

| Field | Type | Business meaning |
|---|---|---|
| Template # | numeric | Hardcoded to 2 |
| Template Text | char (256) | Split at characters 50 and 107 into fragments 1/2/3 |
| Template Status | char | Must be 'A' (active) |

Source: SST861.RPG lines 203-215 (Z-ADD 2 WMTNUM; CHAIN MKTSMT; load SMTTXT), lines
89-94 (fragment layout), lines 229-242 and 695-707 (existence/active checks).

### 3.11 SMS School Contact (MKTSTE)

Read for the class's school; records of contact type 'S' are SMS contacts. A single
'S' contact is auto-resolved; otherwise the contact is chosen through the contact
selection program.

| Field | Type | Business meaning |
|---|---|---|
| School # | numeric | The class's school |
| Contact Type | char | 'S' = SMS contact |
| Contact Phone | char (20) | The phone given to students in the message |
| Contact Name | char (8) | The name that appears in the SMS |

Source: SST861.RPG lines 1043-1062 (GETPHN: SETLL/READ MKTSTE, STETYP = 'S'
counting, single-contact auto resolution) and lines 365-374 (SST862 selection
interface).

### 3.12 School Operation Hours (SGMOPN / SGMOPD)

SGMOPN holds the operation period (start/end date) per school; SGMOPD holds the
daily time windows per day code. Both cancel and resume times must fall inside a
window of a period that covers the respective date.

| Field | Type | Business meaning |
|---|---|---|
| School # | numeric | The class's school |
| Period Start / End Date | date | The window of validity of the daily times (zero end treated as open-ended) |
| Day Code | char | Weekday the time window applies to |
| Window Start / End Time | time (hhmm) | Daily opening and closing |

Source: SST861.RPG lines 1077-1102 (CHKOPN) and lines 1106-1135 (CHKNXT).

### 3.13 Calendar (INVCAL)

Chained by century + YYMMDD; proves the date exists and yields its weekday code.
Also used by the next-occurrence routine to find the default cancel date and the
resume date.

| Field | Type | Business meaning |
|---|---|---|
| Century | numeric | Part of the date key |
| YYMMDD | numeric | Part of the date key |
| Day Code | char | Weekday of the date (name via day-code table) |
| Backup Date | date | Used by the next-occurrence scan |

Source: SST861.RPG lines 442-447 (CHAIN INVCAL), lines 1150-1165 (DAT512/DAT513
usage), lines 1188-1211 (NXTLES scan of INVCAL).

### 3.14 SMS Options (OPTIONE / OPTIONS)

OPTIONE record 0183 holds the SMS balance quantity compared against the selectable
student count (zero when the record is absent). OPTIONS record 8220 holds the
household age limit, which is read at startup and used by the active age-based
household routing (change 131224: a student younger than the limit goes straight
to the household phone; default 0 when absent makes the test never fire).

| Field | Type | Business meaning |
|---|---|---|
| Option Code | numeric | 0183 (SMS balance), 8220 (household age limit) |
| Value | numeric | Balance quantity / age limit (field read as CTLQNV in both records) |

Source: SST861.RPG lines 159-165 (CHAIN OPTIONE 0183; CHAIN OPTIONS 8220) and lines
968-971 (active age-based routing branch; the comments at lines 966-967 sit above it).

### 3.15 Selection Work List (WRKLBL; view WRKLBLL1)

Per-session work file (member created by the controller). One row per selected
student, written on Accept; consumed by the SMS sending program (SST895, source not
staged).

| Field | Type | Business meaning |
|---|---|---|
| Student # | numeric | The selected student |
| Student Name | char | Display name |
| Phone | char | Resolved recipient phone (student or household) |
| Class # | char | The cancelled class |
| School # | numeric | The class's school |
| Teacher Name | char | The class teacher |
| Lesson Start Time | time | From the class schedule |
| Lesson End Time | time | From the class schedule |

Source: SST861.RPG lines 869-881 (WRITER WRKLBL field mapping).

### 3.16 Message Work File (WRKFIL)

Per-session work file (member created by the controller). One row per selected
student carrying the assembled message text; the second text field carries the raw
template text. Consumed by the SMS sending program (SST895, source not staged).

| Field | Type | Business meaning |
|---|---|---|
| Student # (key) | numeric | Pairs the message row with the selection row |
| Student Name | char | Recipient name |
| Message Text | char (256) | The assembled SMS (teacher, cancel date/day/time, resume date/time, contact name, phone) |
| Template Text | char (203) | The raw template 2 text; usage by the sender is unable to determine from source code |

Source: SST861.RPG lines 883-893 (WRITER WRKFIL field mapping).

---

## 4. Relationship Descriptions

- **SCHOOL_MASTER runs CLASS_MASTER (1 to many):** each class belongs to one school;
  the class master's school number is checked against the user's default school and
  (when different) against the user's authorisation.
- **CLASS_MASTER has meeting times CLASS_SCHEDULE (1 to many):** a class can have
  multiple schedule rows covering different periods; the row covering the cancel
  date is the one used for defaults.
- **CLASS_SCHEDULE assigned to TEACHER_MASTER (many to 1):** the teacher of the
  covering schedule row is named in the SMS.
- **CALENDAR covers dates of CLASS_SCHEDULE (1 to many):** the meeting day code of a
  schedule row is a calendar weekday; the next-occurrence defaults scan the
  calendar.
- **CLASS_MASTER enrols STUDENT_CLASS_REG (1 to many):** each registration ties a
  student to a class for a date range; the recipient list is the registrations of
  the class whose start is on/before the cancel date and that have not ended.
- **STUDENT_MASTER belongs to STUDENT_CLASS_REG (1 to many):** a student may hold
  registrations in many classes.
- **STUDENT_MASTER holds phone and birthdate STUDENT_CONTACT (1 to 0..1):** the
  student's own phone is the primary recipient number when valid.
- **STUDENT_CONTACT member of household HOUSEHOLD_CONTACT (1 to many):** when the
  student's own phone is missing or invalid, the first valid household contact
  phone (father/mother/guardian) is used.
- **SCHOOL_MASTER provides SMS_SCHOOL_CONTACT (1 to many):** the contact name and
  phone appear in every SMS of the module; exactly one 'S' contact is
  auto-resolved, otherwise the user selects.
- **SCHOOL_MASTER defines SCHOOL_OPER_HOURS (1 to many):** the operation period and
  daily windows constrain both the cancel time and the resume time.
- **SMS_TEMPLATE words the message for SELECTION_WORK_LIST (1 to many):** template
  2 is the single source of the message wording; every accepted run reuses it.
- **SMS_SCHOOL_CONTACT name and phone in MESSAGE_WORK_FILE (1 to many):** the
  resolved contact is substituted into the message text.
- **STUDENT_CLASS_REG source of SELECTION_WORK_LIST (1 to many):** selected
  registrations become selection work-list rows.
- **SELECTION_WORK_LIST paired with MESSAGE_WORK_FILE (1 to 1 per student):** each
  selected student has one selection row and one message row, paired by student
  number, both consumed by the SMS sending program.

---

## 5. Key Design Notes

- **Read-mostly module with two work files.** All master and reference files are
  opened key-chained read-only; the only writes in the screen program go to the
  per-session work files WRKLBL and WRKFIL. The actual send and any logging happen
  downstream in SST895 (source not staged).
- **Per-session work-file isolation.** The controller obtains a free member name
  (MBRGET), adds members to WRKLBL/WRKFIL/WRKLBLL1, overrides the files to those
  members for the session, and deletes them at the end. This is the standard
  pattern for passing a selected list to a separate sending program without
  shared-state collisions.
- **The message is template-driven, not user-composed.** The user never types the
  message body; the 256-character template is split into three fragments and the
  program substitutes the dynamic values. This keeps wording centralised but means
  any wording change is a template-table change, and the fragment boundaries
  (characters 50 and 107) must be respected by the template content.
- **Defaulting is schedule-driven.** Cancel date/time and resume date/time default
  from the covering class schedule row (next and following occurrence of the
  meeting day at the lesson start time); the resume defaults are suppressed once
  the user has entered a resume date (change of 27/01/2011).
- **Recipient phone resolution is two-tier.** Student's own mobile (must be in the
  expected format and pass the mobile validator), then household contact fallback
  (first valid of the household's contact records, with the relationship shown).
  Age-based forced household routing applies from change 131224: a student whose
  age is below the household age limit is routed straight to the household
  contact (active code at lines 968-971).
- **Validation depth.** Both dates are validated five ways each (presence, format,
  year range, not-past, within class period, calendar existence) and both times
  three ways each (range, not-past-today, within operation hours), plus one-time
  confirmation prompts when either pair differs from the class schedule.
- **The old household file (*STHHD) is no longer opened:** its file spec (line 40)
  and its read (lines 1015-1017) are both commented out (change 241122 moved the
  read to SSTHHYL1).

---

## 6. Known Gaps and Migration Notes

- **Physical DDS not staged.** Field lists above are reconstructed from program
  usage (field names as referenced by SST861.RPG). Storage lengths, indexes, and
  additional fields are unable to determine from source code.
- **SST895 (sender), SST862 (contact selection), CHKMBL (mobile validator), and
  DAT513 (next weekday occurrence) are not staged;** their internal data use is
  unable to determine from source code.
- **Work-file field names** (WSNUMB, WSNAME, WSADD1, WSPOST, WTRNUM, WSADD2,
  WGUNUM, WGCNUM on WRKLBL; WFKYF1, MSGNM, WFDAF1, WFDAF2 on WRKFIL) are as
  referenced by the program; the physical definitions of WRKLBL/WRKFIL are not
  staged.
- **Migration note:** the work-file hand-off, the template fragment layout, and the
  two-tier phone resolution are the three structures a modernisation must preserve
  or explicitly replace; each is currently implicit in code.
- **Migration note:** the *STHHD file spec is already commented out (the file is
  not opened); the legacy comment block (lines 1015-1017) can be physically
  removed. The household age-limit option read (8220) is used by the age-based
  routing; retire or configure it explicitly if the rule changes.

---

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 -- ERD (Business View) | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

---

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD for S610 To Inform Teacher On MC (SST861); entity names in business terms per the v2 standard |

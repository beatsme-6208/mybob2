# To Remind New Class Commence
## Entity Relationship Diagram (Business View)

> **Module:** To Remind New Class Commence (SST876CL / SST876)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, TBLSTR, STCMSX, SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, OPTIONE, OPTIONS, SGMOPN, SGMOPD, INVCAL, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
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

---

## 1. Entity Overview

The SST876 module reads twelve reference/listing files, three validation-reference
files (the operation-hours tables SGMOPN/SGMOPD and the inventory calendar INVCAL,
used by the date/time validation), two options files, and the system control file, and
writes to three per-session work files. The central entities are the **Class Master**
(SGMCLS), the **Student Class Enrolment Listing** (SSTMTML2), and the **SMS Template
Master** (MKTSMT). The work files carry the accepted selection and the assembled
messages to the sending program.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Class Master | SGMCLS | SCSRC | Class number | Central -- class existence, school, commencement date, course unit |
| Class Schedule | SGMCLJ | SCSRC | Class number (plus schedule order) | Commencement time default; today's lesson day/time/teacher |
| Latest Class Schedule | SGMCLJL1 | SCSRC | Class number -- logical, latest row per class | Fallback schedule (start time, teacher) |
| Course Unit Master | SGMCCU | SCSRC | Course unit number | Course unit code/description for display and message |
| School Master | TBLSTR | SCSRC (JDA Store Table) | School number | School name display |
| Teacher Master | STCMSX | SCSRC | Teacher number | Teacher name display |
| Student Class Enrolment Listing | SSTMTML2 | SCSRC | Class number | Central -- student selection subfile rows |
| Student Master | SSTMSX | SCSRC | Student number | Student name resolution |
| Student Profile | SSTMST | SCSRC | Student number | Birth date, student mobile, phone source, household number |
| Household Phone List | SSTHHYL1 | SCSRC | Household number (plus active flag) | Fallback mobile numbers when the student's own is unusable |
| SMS Template Master | MKTSMT | SCSRC | Template number | Central -- template 7 supplies the SMS text slots |
| School SMS Contact | MKTSTE | SCSRC | School number (plus phone) | Read by school number (GETPHN): a single 'S' contact auto-fills the contact; otherwise SST862 |
| SMS Options | OPTIONE / OPTIONS | SCSRC | Control code (0183 / 8220) | Remaining SMS balance (OPTIONE); age limit gating the household phone fallback (OPTIONS) |
| Operation Hours | SGMOPN / SGMOPD | SCSRC | School (SGMOPN); school plus day code (SGMOPD) | Time validation for the commencement time |
| Inventory Calendar | INVCAL | SCSRC | Century plus YYMMDD | Calendar existence check; day code for the day-of-week display and message slot |
| System Control | MENUCTL | CTLSRC | (accessed by position) | Screen header/footer text |
| Session Label File | WRKLBL | -- | Multi-member (member per run) | One detail row per selected student |
| Session Label Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Controller work file |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | One message row per selected student (two text parts) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Class, Enrolment, Phones, and SMS Template

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER {
        numeric ClassNumber PK
        numeric SchoolNumber
        numeric CourseUnitNumber
        numeric ActualCommenceDate
        numeric ActualEndDate
    }
    CLASS_SCHEDULE {
        numeric ClassNumber FK
        numeric ScheduleStartDate
        numeric ScheduleEndDate
        numeric StartTime
        numeric EndTime
        numeric TeacherNumber
        string DayCode
    }
    LATEST_CLASS_SCHEDULE {
        numeric ClassNumber PK
        numeric StartTime
        numeric TeacherNumber
    }
    COURSE_UNIT_MASTER {
        numeric CourseUnitNumber PK
        string CourseUnitCode
        string CourseUnitDescription
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    STUDENT_CLASS_ENROLLMENT {
        numeric ClassNumber FK
        numeric StudentNumber FK
        numeric EnrolmentStartDate
        numeric EnrolmentEndDate
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_PROFILE {
        numeric StudentNumber PK
        numeric BirthDate
        string StudentMobile
        string PhoneSourceType
        numeric HouseholdNumber
    }
    HOUSEHOLD_PHONE_LIST {
        numeric HouseholdNumber PK
        string ActiveFlag
        string Phone
        string ContactTypeFlag
    }
    SMS_TEMPLATE_MASTER {
        numeric TemplateNumber PK
        string TemplateStatus
        string TemplateText
    }
    SCHOOL_SMS_CONTACT {
        numeric SchoolNumber FK
        string ContactPhone
        string ContactName
    }
    SMS_OPTIONS {
        string ControlCode PK
        numeric SMSBalance
        numeric AgeLimit
    }
    SESSION_MESSAGE_FILE {
        numeric StudentNumber PK
        string MessagePartOne
        string MessagePartTwo
    }
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "offers"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "scheduled by"
    CLASS_MASTER ||--|| LATEST_CLASS_SCHEDULE : "latest schedule of"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "uses"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT : "enrols"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT : "has"
    STUDENT_MASTER ||--|| STUDENT_PROFILE : "profile of"
    STUDENT_PROFILE ||--o{ HOUSEHOLD_PHONE_LIST : "household phones for"
    SCHOOL_MASTER ||--o{ SCHOOL_SMS_CONTACT : "contacts for"
    CLASS_MASTER ||--o{ SESSION_MESSAGE_FILE : "message rows for"
    STUDENT_MASTER ||--|| SESSION_MESSAGE_FILE : "personalised for"
```

> **Rendering note:** the LATEST_CLASS_SCHEDULE relationship represents the SGMCLJL1
> logical file, the latest schedule row of a class; it is not a second physical table.
> The SMS_TEMPLATE_MASTER text is referenced by the module by a hard-coded template
> number (7) -- an application-level reference, not a database key. The
> SESSION_MESSAGE_FILE rows are written per run into a multi-member work file (WRKFIL).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Class Master (SGMCLS)

**Purpose:** Register of classes. The entered class number is chained here to prove
existence and to obtain the class's school, actual commencement date, and course unit.

> **Gap:** the SGMCLS file source is not staged. The fields below are those provable
> from SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | PK | Entered by the user or via the class search (SGM602) |
| Class School Number | STRNUM | Numeric 3,0 (inferred) | -- | Compared with the user's default school; drives the SGM527 authority check |
| Actual Commencement Date | SCLASD | Numeric 8,0 (year-month-day) | -- | Defaulted into the Commencement Date field (converted to day/month/year) |
| Actual End Date | SCLAED | Numeric 8,0 (year-month-day) | -- | Displayed on the student screen (day/month/year) |
| Course Unit Number | SGUNUM | Numeric (inferred) | -- | Chains the Course Unit Master for the course unit in the message |

---

### 3.2 Class Schedule (SGMCLJ)

**Purpose:** Recurring schedule rows of a class. Used to default the Commencement Time
(the start time of the row covering the current month) and to display today's lesson
day, times, and teacher.

> **Gap:** the SGMCLJ file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | FK | Read positioned at the class number |
| Schedule Start Date | SCJSDT | Numeric 9,0 (YYYYMMDD) | -- | Rows with start = end are skipped; /100 gives the year-month |
| Schedule End Date | SCJEDT | Numeric 9,0 (YYYYMMDD) | -- | Blank/0 treated as open-ended (999999999) |
| Start Time | SCJSTI | Numeric 4,0 (HHMM) | -- | Defaults the Commencement Time; displayed on the student screen |
| End Time | SCJETI | Numeric 4,0 (HHMM) | -- | Displayed on the student screen; stored per selected student |
| Teacher Number | SCJTCH | Numeric 5,0 (inferred) | FK | Chains the Teacher Master |
| Day Code | SCJDAY | Character 1-3 | -- | Resolved to a day name via the day-code table (TBLF04) |

---

### 3.3 Latest Class Schedule (SGMCLJL1)

**Purpose:** The latest schedule row of a class, used as a fallback when no schedule row
covers the current month (supplies the Commencement Time default) and when no schedule
covers today (supplies the teacher on the student screen).

> **Gap:** the SGMCLJL1 logical file source is not staged. Underlying record: Unable to
> determine from source code (see Class Schedule fields of the same shape).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | PK | Chained by class number |
| Start Time | SCJSTI | Numeric 4,0 (HHMM) | -- | Fallback Commencement Time |
| Teacher Number | SCJTCH | Numeric 5,0 (inferred) | FK | Fallback teacher on the student screen |

---

### 3.4 Course Unit Master (SGMCCU)

**Purpose:** Register of course units. Chained by the class's course unit number to
obtain the course unit code and description shown on screen 2 and inserted into the
message (40-character slot).

> **Gap:** the SGMCCU file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Numeric | PK | From the Class Master |
| Course Unit Code | SGUSNM | Character 8 (inferred) | -- | Displayed on the student screen |
| Course Unit Description | SGUDSC | Character 40 (inferred) | -- | Displayed on both screens; message slot MSGCU |

---

### 3.5 School Master (TBLSTR)

**Purpose:** Register of schools/stores. Chained by the class's school number to obtain
the school name shown on the student screen.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | The class's school |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed on the student screen |

> **Gap:** the TBLSTR file source is not staged in this module's context; full record
> layout: Unable to determine from source code.

---

### 3.6 Teacher Master (STCMSX)

**Purpose:** Register of teachers. Chained by teacher number to obtain the teacher name
shown on the student screen and stored per selected student.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key field) | Numeric 5,0 (inferred) | PK | From the Class Schedule |
| Teacher Name | STASNM | Character 40 (inferred) | -- | Displayed and stored per selected student |

> **Gap:** the STCMSX file source is not staged; full record layout: Unable to
> determine from source code.

---

### 3.7 Student Class Enrolment Listing (SSTMTML2)

**Purpose:** Per-student enrolment rows per class; the source of the student selection
subfile. Read positioned at the class number.

> **Gap:** the SSTMTML2 file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (key field) | Numeric | FK | Read positioned at the accepted class |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | FK | Chains Student Master and Student Profile |
| Enrolment Start Date | SSMCSD | Numeric 8,0 (year-month-day) | -- | Displayed (day/month/year); skip rule: start = end < today |
| Enrolment End Date | SSMCED | Numeric 8,0 (year-month-day) | -- | Displayed (day/month/year); skip rule as above |

---

### 3.8 Student Master (SSTMSX)

**Purpose:** Student name resolution for the subfile rows.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (key field) | Numeric 8,0 (inferred) | PK | From the enrolment row |
| Student Name | SSNAME | Character 25/44 (inferred) | -- | Displayed in the subfile; inserted into the message name slot on Accept |

> **Gap:** the SSTMSX file source is not staged; full record layout: Unable to
> determine from source code.

---

### 3.9 Student Profile (SSTMST)

**Purpose:** Per-student contact and personal data: birth date, the student's own
mobile number, the source of that number, and the household number used for the
fallback phone lookup.

> **Gap:** the SSTMST file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (key field) | Numeric 8,0 (inferred) | PK | Chained by the enrolment's student number |
| Birth Date | SSBDAT | Numeric 8,0 (inferred) | -- | When present, age is calculated (SST509); age below the OPTIONS age limit forces the household phone fallback |
| Student Mobile | SSPAGR | Character 10 (inferred) | -- | Primary number; blank or invalid -> household fallback |
| Phone Source Type | SRC | Character 4 (inferred) | -- | 01 Student / 02 Father / 03 Mother / 04 Guardian (first char shown) |
| Household Number | SSHHDN | Numeric/char (inferred) | FK | Keys the Household Phone List lookup |

---

### 3.10 Household Phone List (SSTHHYL1)

**Purpose:** Active phone numbers of a household, used when the student's own number is
missing or invalid. Read by household number with the active flag 'Y'. Introduced
25/11/2022 to replace the older household master file (*STHHD, file specification now
commented out).

> **Gap:** the SSTHHYL1 file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Household Number | (key field) | Numeric/char (inferred) | PK | From the Student Profile |
| Active Flag | (key field 2) | Character 1 | PK | 'Y' rows are used |
| Phone Number | SHYHPN | Character 20 (inferred) | -- | Must start with '+'; '+65' normalised to local; format-checked (CHKMBL) |
| Contact Type Flag | SHYTYP | Character 1 (inferred) | -- | 'F'/'M'/'G' map to the displayed contact source |

---

### 3.11 SMS Template Master (MKTSMT)

**Purpose:** SMS message templates. Template number 7 is hard-coded as the text source
for this module; the 256-character template text is slot-laid out (fixed prefix,
student name, fixed middle, course unit, date/time block) and a 202-character view of
it forms the second message part.

> **Gap:** the MKTSMT file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (key field) | Numeric | PK | Hard-coded value 7 |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active) to send |
| Template Text | SMTTXT | Character 256 | -- | Slot layout: prefix 1-5, name 6-49, middle 50-138, course unit 139-178, date/time block 180-256 (date 7-16, day 18-20, time 22-26); second-part view 1-202 (school name slot 95-102, phone slot 104-111) |

---

### 3.12 School SMS Contact (MKTSTE)

**Purpose:** School-level SMS contact records (phone plus the name appearing in the
SMS). Read by school number (SETLL/READ) in subroutine GETPHN (lines 860-879, active;
an earlier implementation of the subroutine is preserved in the source as a
commented-out block, lines 881-899, marker 11080). The 'S' (SMS) rows are counted and,
when exactly one exists, its phone and name auto-fill the contact fields; otherwise
the school contact selection program SST862 (not staged) resolves the contact.

> **Gap:** the MKTSTE file source is not staged; full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field) | Numeric 3,0 (inferred) | PK | SETLL/READ position from the class's school number |
| Contact Type | STETYP | Character 1 (inferred) | -- | 'S' (SMS) rows are counted by GETPHN |
| Contact Phone | STEPHN | Character 20 (inferred) | -- | Auto-filled into the contact phone when exactly one 'S' row exists |
| Contact Name | STENAM | Character 8 (inferred) | -- | Auto-filled into the contact name when exactly one 'S' row exists |

---

### 3.13 SMS Options (OPTIONE / OPTIONS)

**Purpose:** OPTIONE (chained with key 0183) holds the remaining SMS balance used for
the pre-send check. OPTIONS (added 24/10/2017, chained with key 8220) holds the
age-limit value used to route young students to the household phone list.

> **Gap:** file sources are not staged; full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Code | (key field) | Character | PK | Chain keys: OPTIONE 0183, OPTIONS 8220 |
| SMS Balance | CTLQNV | Numeric (inferred) | -- | From OPTIONE (CTLQNV at position 103); selectable students must not exceed it |
| Age Limit | CTLQNV | Numeric 52 (inferred) | -- | From OPTIONS; age below this value forces the household phone fallback |

---

### 3.14 System Control (MENUCTL)

**Purpose:** Provides the centred system name and the screen footer title. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name (centred) | CTLCTR | Character 40 (inferred) | -- | Screen header of both screens |
| Screen Title | CTLSCR | Character 78 (inferred) | -- | Screen footer |

---

### 3.15 Session Work Files (WRKLBL / WRKLBLL1 / WRKFIL)

**Purpose:** Multi-member per-session files. The controller creates one member per run,
overrides the files to it, and zeroes it on exit. WRKLBL stores one detail row per
selected student; WRKFIL stores one message row per selected student keyed by student
number, with two text parts per row; WRKLBLL1 is the logical over WRKLBL.

> **Gap:** file sources are not staged; field names below are the RPG field names used
> by this module. Full record layout: Unable to determine from source code.

**WRKLBL detail row**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | WSNUMB | Numeric 8,0 (inferred) | -- | From the subfile row |
| Student Name | WSNAME | Character 25 (inferred) | -- | From the subfile row |
| Mobile Number | WSADD1 | Character 10 (inferred) | -- | The number to be used |
| Class Number | WSPOST | Character 8 (inferred) | -- | The reminded class |
| Sending School | WTRNUM | Numeric 3,0 (inferred) | -- | The class's school |
| Teacher Name | WSADD2 | Character 40 (inferred) | -- | From the schedule context |
| Lesson Start Time | WGUNUM | Numeric 4,0 (inferred) | -- | From the schedule context |
| Lesson End Time | WGCNUM | Numeric 4,0 (inferred) | -- | From the schedule context |

**WRKFIL message row**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | WFKYF1 | Character 8 (inferred) | PK | Row key |
| Message Part One | WFDAF1 | Character 256 | -- | Template 7 re-assembled with this student's name, course unit, date, time |
| Message Part Two | WFDAF2 | Character 203 | -- | Template text (202 chars) with the school contact phone in the phone slot |

---

### 3.16 Operation Hours (SGMOPN, SGMOPD)

**Purpose:** SGMOPN holds the per-school operation periods (validity from/to date);
SGMOPD holds the time slots per school and day code. Read by subroutine CHKOPN during
the commencement time validation (error 23 when no slot covers the time).

> **Gap:** the SGMOPN/SGMOPD file sources are not staged. Fields below are provable
> from SST876.RPG usage only. Full record layouts: Unable to determine from source code.

**SGMOPN**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field) | Numeric 3,0 (inferred) | PK | SETLL/READ position from the class's school |
| Period Start Date | STREDT | Numeric 8,0 (inferred) | -- | 0 treated as open start |
| Period End Date | STRNDT | Numeric 8,0 (inferred) | -- | 0 treated as open-ended (99999999) |

**SGMOPD**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | SOPCOD | Numeric 3,0 (inferred) | PK | Key field 1 |
| Day Code | (key field 2) | Character 1-3 (inferred) | PK | Key field 2, from the inventory calendar row |
| Slot Start Time | SOPSTI | Numeric 4,0 (HHMM) | -- | Time must be >= slot start |
| Slot End Time | SOPETI | Numeric 4,0 (HHMM) | -- | Time must be < slot end |

---

### 3.17 Inventory Calendar (INVCAL)

**Purpose:** Calendar of valid dates. Chained during the commencement date validation:
the date must exist (error 16 when not found) and the row's day code is resolved
through the day-code table (TBLF04) to the full day name shown on screen 1 and the
3-character day code written into the message's day-of-week slot.

> **Gap:** the INVCAL file source is not staged. Fields below are provable from
> SST876.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Century | (key field 1) | Numeric 10 (inferred) | PK | From DAT512 |
| Date (YYMMDD) | (key field 2) | Numeric 6,0 (inferred) | PK | From DAT512 |
| Day Code | DATDAY | Character/numeric 1-3 (inferred) | -- | Resolved via the day-code table (TBLF04 'SZDAYC') |

---

## 4. Relationship Descriptions

1. **SCHOOL_MASTER ||--o{ CLASS_MASTER "offers":** each class belongs to exactly one
   school (the class school number). The module compares it with the user's default
   school to decide whether a per-school authority check is required.
2. **CLASS_MASTER ||--o{ CLASS_SCHEDULE "scheduled by":** a class has zero or more
   schedule rows. The row covering the current month supplies the Commencement Time
   default; the row covering today supplies the displayed day/times/teacher.
3. **CLASS_MASTER ||--|| LATEST_CLASS_SCHEDULE "latest schedule of":** the SGMCLJL1
   logical presents the latest schedule row per class; used as fallback for the time
   default and the teacher display.
4. **CLASS_MASTER }o--|| COURSE_UNIT_MASTER "uses":** each class references one course
   unit; the course unit description is inserted into the message.
5. **CLASS_SCHEDULE }o--|| TEACHER_MASTER "taught by":** the schedule row's teacher
   number resolves to the teacher name for display and for the per-student detail row.
6. **CLASS_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT "enrols":** the subfile lists the
   class's enrolment rows (excluding finished same-day rows).
7. **STUDENT_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT "has":** each enrolment row
   belongs to one student, whose name is resolved from the Student Master.
8. **STUDENT_MASTER ||--|| STUDENT_PROFILE "profile of":** one profile per student,
   carrying the mobile number, its source, and the household number.
9. **STUDENT_PROFILE ||--o{ HOUSEHOLD_PHONE_LIST "household phones for":** fallback
   numbers are read by household number with the active flag; only +65 (local) numbers
   that pass the format check are usable.
10. **SCHOOL_MASTER ||--o{ SCHOOL_SMS_CONTACT "contacts for":** read by school number
    in this program (GETPHN); when the school has exactly one 'S' contact it is
    auto-filled, otherwise the contact selection program SST862 (not staged) resolves
    it.
11. **CLASS_MASTER ||--o{ SESSION_MESSAGE_FILE "message rows for" / STUDENT_MASTER
    ||--|| SESSION_MESSAGE_FILE "personalised for":** on Accept, one WRKFIL row is
    written per selected student (keyed by student number), holding the two message
    parts personalised with that student's name.

---

## 5. Key Design Notes

- **Template-driven text:** the SMS wording lives entirely in template 7 of the SMS
  Template Master, laid out as fixed slots. The program only fills the slots (student
  name, course unit, date, time, phone); the slot offsets are hard-coded in the program,
  so template and program must stay in sync.
- **Two-part message:** the assembled SMS is stored as two parts (256 + 203 characters)
  per student; how the sending program combines and dispatches them is Unable to
  determine from source code (SST895 not staged).
- **Work-file handover:** the accepted selection and messages exist only in per-session
  work-file members (WRKLBL/WRKFIL) until the sending program processes them; the
  controller zeroes the members on every exit.
- **Phone resolution ladder:** student's own mobile first, then the household active
  phone list (first valid +65 number); the displayed source flag distinguishes
  student/father/mother/guardian.
- **Retired household master:** the *STHHD file specification is commented out; the
  household phone list (SSTHHYL1) replaced it on 25/11/2022.
- **Age-based phone routing:** the student age (SST509, 0 when no birth date) is
  compared with the age limit in OPTIONS; a student below the limit bypasses the
  student's own number and is always routed to the household phone list.
- **Validation reference data:** the commencement date must exist in the inventory
  calendar (INVCAL), the time must fall inside an operation-hours slot
  (SGMOPN/SGMOPD), and the day-of-week display/message slot are resolved from the
  calendar row's day code through the day-code table (TBLF04).

---

## 6. Known Gaps and Migration Notes

- All physical file layouts except those of the screen file are Unknown at definition
  level: SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, TBLSTR, STCMSX, SSTMTML2, SSTMSX, SSTMST,
  SSTHHYL1, MKTSMT, MKTSTE, OPTIONE, OPTIONS, SGMOPN, SGMOPD, INVCAL, WRKLBL,
  WRKLBLL1, WRKFIL file sources are not staged. Fields above are provable from
  SST876.RPG usage only; anything beyond that is Unable to determine from source code.
- The sending program SST895, the contact selection program SST862, and the mobile
  format checker CHKMBL are not staged; their behaviour is not documented here.
- Numeric date fields use packed year-month-day (or year-month-day with a trailing
  zero in the 9-position schedule dates); migration to native date types must preserve
  the /100 month-window arithmetic on the schedule dates.
- The day-of-week table lookup (day-code table via TBLF04) is exercised in the active
  date validation: the inventory calendar row's day code is resolved to the full day
  name shown on screen 1, and the 3-character day code is written into the message's
  day-of-week slot.

---

## Diagram File Index

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

---

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 rebuild from staged source (SST876.RPG, SST876CL.CLP, SST876FM.DSPF) |

---

*End of SST876 ERD (Business View v2.0)*
*Document standard: Business View v2 | December 2026*

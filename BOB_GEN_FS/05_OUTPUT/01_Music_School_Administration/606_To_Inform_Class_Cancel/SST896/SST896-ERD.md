# To Inform Class Cancel
## Entity Relationship Diagram (Business View)
> **Module:** To Inform Class Cancel (SST896CL / SST896)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, STCMSX, SSTMSX, SSTMST, SSTMTML2, SSTHHYL1, *STHHD (retired), MKTSMT, MKTSTE, TBLSTR, SGMOPN, SGMOPD, INVCAL, MENUCTL, OPTIONE, OPTIONS, WRKLBL, WRKLBLL1, WRKFIL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | The class being cancelled; must be active |
| Class Schedule | SGMCLJ (lookup SGMCLJL1) | Class number | Scheduled day/time/teacher; source of defaults |
| Course Unit | SGMCCU | Course unit code | Course unit name/description shown on list screen |
| Teacher Master | STCMSX | Teacher number | Teacher name shown on list screen |
| Student Master | SSTMSX | Student number | Student name for the message |
| Student Detail | SSTMST | Student number | Birth date, student phone, household number |
| Student Enrolment | SSTMTML2 | Class number | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (15 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| School Master | TBLSTR | School number | School name on the list screen |
| School Operating Day | SGMOPN | School number | Operating days with valid date range |
| Operating Hour | SGMOPD | School + day of week | Opening start/end time per day |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for dates |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS balance value |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 | Balance switch; student age limit (applied) |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "has classes"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "scheduled by"
    CLASS_MASTER ||--o| COURSE_UNIT : "belongs to"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrols"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_SCHEDULE }o--o| INVENTORY_CALENDAR : "day of week from"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "for student"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operates on"
    SCHOOL_OPERATION_DAY ||--o{ OPERATION_HOUR : "hour window per day"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    CLASS_MASTER ||--o{ SMS_BATCH_LIST : "cancelled lesson of"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    SCHOOL_MASTER {
        string SchoolName
        string SchoolNumber
    }
    CLASS_MASTER {
        string ClassNumber
        string Status
        date ActualCommencementDate
        date ActualEndDate
        string CourseUnitCode
    }
    CLASS_SCHEDULE {
        string ClassNumber
        string ScheduledDay
        time StartTime
        time EndTime
        string TeacherNumber
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
        string CourseUnitDescription
    }
    TEACHER_MASTER {
        string TeacherNumber
        string TeacherName
    }
    STUDENT_MASTER {
        string StudentNumber
        string StudentName
    }
    STUDENT_DETAIL {
        string StudentNumber
        date BirthDate
        string StudentPhone
        string HouseholdNumber
    }
    STUDENT_ENROLLMENT {
        string ClassNumber
        string StudentNumber
        date EnrolmentStartDate
        date EnrolmentEndDate
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
        string Status
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SCHOOL_OPERATION_DAY {
        string SchoolNumber
        date ValidFrom
        date ValidTo
    }
    OPERATION_HOUR {
        string DayOfWeek
        time StartTime
        time EndTime
    }
    INVENTORY_CALENDAR {
        string Century
        string Date
        string DayOfWeek
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string ClassNumber
        string SchoolNumber
        string TeacherName
        time ClassStartTime
        time ClassEndTime
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePrefix
        string MessageSuffix
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
    }
```

## 3. Entity Definitions

### 3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The class being cancelled (key) |
| SCLSTS | Char 1 | Class status; only 'A' (active) classes may be used |
| SCLASD | Date | Actual commencement date (bounds the cancel/resume dates) |
| SCLAED | Date | Actual end date (bounds the cancel date) |
| SGUNUM | Char | Course unit the class belongs to |

### 3.2 Class Schedule (SGMCLJ, lookup SGMCLJL1)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Schedule rows for a class (key) |
| SCJSDT / SCJEDT | Date | Scheduled start/end of a schedule row (zero = open-ended) |
| SCJSTI | Time | Scheduled start time (default for cancel time and resume time) |
| SCJETI | Time | Scheduled end time |
| SCJTCH | Numeric | Teacher number |
| SCJDAY | Char | Day of week (translated via the day table) |

### 3.3 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name/code shown on the list screen |
| SGUDSC | Char | Course unit description shown on the list screen |

### 3.4 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Teacher (key) |
| STASNM | Char | Teacher name shown on the list screen |

### 3.5 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name inserted into the message |

### 3.6 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (age calculation via SST509) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable) |
| SSHHDN | Char | Household number (links to household phones) |

### 3.7 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class the student is enrolled in (key) |
| SSNUMB | Numeric | Student number |
| SSMCSD | Date | Enrolment start date (future-start students are skipped) |
| SSMCED | Date | Enrolment end date (ended enrolments are skipped) |

### 3.8 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

### 3.9 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 15 (key) |
| SMTTXT | Char | Message text (split into parts MSG00..MSG04 in the program) |
| SMTSTS | Char | Status; must be 'A' (active) for the module to run |

### 3.10 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STETYP | Char | Contact type; 'S' = school SMS contact |
| STEP HN | Char | Contact phone number (appears in the SMS) |
| STENAM | Char | Contact/store name (appears in the SMS) |

### 3.11 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STRNAM | Char | School name shown on the list screen |

### 3.12 School Operating Day (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STREDT | Date | Operating-day valid-from date |
| STRNDT | Date | Operating-day valid-to date (zero = open-ended) |

### 3.13 Operating Hour (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| SOPCOD + day of week | Char | School code + day of week (key) |
| SOPSTI | Time | Opening start time (inclusive) |
| SOPETI | Time | Opening end time (exclusive) |

### 3.14 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| DATCEN + DATBAK | Numeric | Century + YYMMDD date (key) |
| DATDAY | Char | Day of week for the date (translated via the day table) |

### 3.15 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLQNV | Numeric | Value used as the SMS balance count when system option 0183 is absent |

### 3.16 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | If the record exists, the SMS balance is treated as zero |
| Option 8220 (OPTIONS) | Char | Student age limit -- read at start-up (zero when the record is absent); a student whose age is below the limit uses the household number |

### 3.17 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number used for this student |
| WSPOST | Char | Class number |
| WTRNUM | Numeric | School number |
| WSADD2 | Char | Teacher name |
| WGUNUM / WGCNUM | Time | Class start / end time |

### 3.18 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message prefix (template with the student's name inserted) |
| WFDAF2 | Char | Message suffix (dates, times, contact details) |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- CLASS_MASTER:** a school has many classes; the class master record
  identifies the class and its actual commencement/end dates and course unit.
- **CLASS_MASTER -- CLASS_SCHEDULE:** a class has one or more schedule rows carrying the
  day of week, start/end times and teacher; the module uses them for defaults and for
  the soft "differs from schedule" prompt.
- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up for
  the list-screen header.
- **CLASS_SCHEDULE -- TEACHER_MASTER:** the schedule's teacher number resolves to the
  teacher name.
- **CLASS_MASTER -- STUDENT_ENROLLMENT -- STUDENT_MASTER:** the class's enrolled
  students come from the enrolment rows; each row references a student master record.
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more household numbers with a
  relationship type; the first valid one is used as the fallback message number.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS.
- **SCHOOL_MASTER -- SCHOOL_OPERATION_DAY -- OPERATION_HOUR:** operating days carry a
  date range; each operating day references hour windows per day of week, used to check
  the cancel and resume times.
- **CLASS_SCHEDULE -- INVENTORY_CALENDAR:** both the cancel and resume dates must
  resolve to a day of week through the calendar (also used to compute default dates).
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 15 supplies the fixed wording of every
  per-student message.
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each selected
  student produces one batch detail record and one message text record, paired by
  student number; the controller passes both work files to the SMS sender.

## 5. Key Design Notes

- The module is read-only against all master files; the only writes are the two work
  files (batch list and batch text) that carry the accepted batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD) on
  24/11/2022; the old file is retired in this module.
- The student list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The age limit option (8220) and its dependent rule (under-age student is routed to the
  household number) are active in the staged source (RPG lines 154-156 and 956-960,
  which carry 13124/06124 change markers in columns 1-5 but have column 7 blank, so
  they are not commented out); the rule is inactive only when the option record is
  absent.

## 6. Known Gaps and Migration Notes

- The SMS sender program SST895 and its target files are not staged; the destination of
  the work files after acceptance is "Unable to determine from source code."
- Files *STHHD (retired), OPTIONE/OPTIONS details beyond the keys used, and the internal
  layout of WRKLBL/WRKFIL beyond the fields written are not fully documented in the
  staged source.
- The day table (SZDAYC) looked up via TBLF04 is a table file not staged in this
  folder; its content (day codes to names) is standard.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST896CL.CLP, SST896.RPG, SST896FM.DSPF |

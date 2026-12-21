# To Inform School Holiday - By Cls
## Entity Relationship Diagram (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S617 | Primary Program: SST952 | Controller: SST952CL

---

Entity names in this document are UPPER_SNAKE business terms. Physical file names
appear only in the overview table and the entity definitions, per the Business View
v2 standard. The diagram is provided as a mermaid `erDiagram` source block; no image
is rendered by this build.

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | The class being informed; must exist |
| Class Schedule | SGMCLJ (lookup SGMCLJL1) | Class number | Scheduled day/time/teacher for the list header |
| Course Unit | SGMCCU | Course unit code | Course unit code/description on the list header |
| Teacher Master | STCMSX | Teacher number | Teacher name on the list header |
| Student Master | SSTMSX | Student number | Student name |
| Student Detail | SSTMST | Student number | Birth date, student phone, household number |
| Student Enrolment | SSTMTML2 | Class number | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (60 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| School Master | TBLSTR | School number | School name on the list header |
| Inventory Calendar | INVCAL | Century + date | Day-of-week text for the holiday dates |
| Menu Control | MENUCTL | Control key 1 | Control values; SMS balance source |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 | Balance switch; household age limit |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

## 2. ERD Diagram

### Figure 4 -- Entity Relationship Diagram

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
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    CLASS_MASTER ||--o{ SMS_BATCH_LIST : "holiday lesson of"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"
    SYSTEM_CONTROL ||--o| STUDENT_DETAIL : "age limit for"
    INVENTORY_CALENDAR ||--o{ SMS_BATCH_TEXT : "dates appear as"

    SCHOOL_MASTER {
        string SchoolName
        string SchoolNumber
    }
    CLASS_MASTER {
        string ClassNumber
        date ActualCommencementDate
        date ActualEndDate
        string CourseUnitCode
    }
    CLASS_SCHEDULE {
        string ClassNumber
        date ScheduleStartDate
        date ScheduleEndDate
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
        string HouseholdAgeLimit
        string BalanceSwitch
    }
```

## 3. Entity Definitions

### 3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The class being informed (key) |
| SCLASD | Date | Actual commencement date (display only on the list header) |
| SCLAED | Date | Actual end date (display only on the list header) |
| STRNUM | Numeric | School of the class (drives the SGM527 re-check and contact default) |
| SGUNUM | Char | Course unit the class belongs to |

Note: the class status field is not read by this module; no active-status check is
performed.

### 3.2 Class Schedule (SGMCLJ, lookup SGMCLJL1)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Schedule rows for a class (key) |
| SCJSDT / SCJEDT | Date | Scheduled start/end of a schedule row; the row straddling the system date is used for the header |
| SCJSTI | Time | Scheduled start time (display on the list header) |
| SCJETI | Time | Scheduled end time (display on the list header) |
| SCJTCH | Numeric | Teacher number (also recovered via the SGMCLJL1 lookup when no dated row qualifies) |
| SCJDAY | Char | Day of week (translated via the day table) |

### 3.3 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit code/name shown on the list header |
| SGUDSC | Char | Course unit description shown on the list header |

### 3.4 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Teacher (key) |
| STASNM | Char | Teacher name shown on the list header |

### 3.5 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name inserted into the per-student message |

### 3.6 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (age calculation via SST509; feeds the household age-limit rule) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable) |
| SSHHDN | Char | Household number (links to household phones) |

A student whose detail record is missing is shown in the list but not selectable.

### 3.7 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class the student is enrolled in (key) |
| SSNUMB | Numeric | Student number |
| SSMCSD | Date | Enrolment start date (students starting after the holiday end date are skipped) |
| SSMCED | Date | Enrolment end date (ended enrolments and enrolments ending before the holiday start date are skipped) |

### 3.8 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

The old household file (*STHHD) is retired in this module (file spec retained, chain
commented out on 28/11/2022).

### 3.9 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 60 (key) |
| SMTTXT | Char | Message text (split into parts MSG00..MSG05 and MSG10..MSG12 in the program) |

The program does not read or check a template status field; no status field is
referenced in the staged source.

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
| STRNAM | Char | School name shown on the list header |

### 3.12 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| DATCEN + DATBAK | Numeric | Century + YYMMDD date (key; built via DAT512) |
| DATDAY | Char | Day of week for the date; a miss sets the message text to the placeholder 'DAT' (no error) |

### 3.13 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLQNV | Numeric | Control-queue value; the available SMS count taken when system option 0183 is present (offset 103) |

### 3.14 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | When the record exists, the SMS balance is the control-queue value (offset 103); when absent, the balance is forced to zero |
| Option 8220 (OPTIONS) | Char | Household age limit (CTLQNV); students younger than this are sent via the household number (zero when the record is absent) |

### 3.15 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number used for this student |
| WSPOST | Char | Class number |
| WTRNUM | Numeric | School number |
| WSADD2 | Char | Teacher name |
| WGUNUM / WGCNUM | Time | Class start / end time (from the schedule row shown on the list header) |

### 3.16 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message prefix (template parts with the student's name inserted and the holiday period in place of the fourth part) |
| WFDAF2 | Char | Message suffix (template lead-in, contact name, contact phone, closing text) |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- CLASS_MASTER:** a school has many classes; the class master
  record identifies the class, its school (used for the authority re-check), its
  actual commencement/end dates (display only) and its course unit.
- **CLASS_MASTER -- CLASS_SCHEDULE:** a class has one or more schedule rows carrying
  the day of week, start/end times and teacher; the module displays the row
  straddling the system date in the list header (teacher fallback via SGMCLJL1).
- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up
  for the list header.
- **CLASS_SCHEDULE -- TEACHER_MASTER:** the schedule's teacher number resolves to the
  teacher name shown on the list header and written into the batch list on
  acceptance.
- **CLASS_MASTER -- STUDENT_ENROLLMENT -- STUDENT_MASTER:** the class's students come
  from the enrolment rows filtered to the holiday window; each row references a
  student master record for the name.
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more phone numbers with a
  relationship type; the first valid one is used when the student's own number is
  absent or unusable, or always for students below the household age limit.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS; a single contact is auto-filled.
- **INVENTORY_CALENDAR -- SMS_BATCH_TEXT:** both holiday dates resolve to a day of
  week through the calendar; the resolved day text appears in the assembled message.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 60 supplies the fixed wording of every
  per-student message; its fourth text part is replaced by the holiday period.
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each selected
  student produces one batch detail record and one message text record, paired by
  student number; the controller passes both work files to the SMS sender.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST / STUDENT_DETAIL:** the menu control (with the
  option 0183 switch) balances the batch; the option 8220 age limit steers the
  per-student phone resolution.

## 5. Key Design Notes

- The module is read-only against all master files; the only writes are the two work
  files (batch list and batch text) that carry the accepted batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the old household file (*STHHD) in
  this module on 28/11/2022; the old chain is commented out in the source.
- The student list is a derived, in-session subfile (display file SCRN3), not a
  stored entity.
- There is no operating-hours entity in this module (no time is entered; only a date
  range), unlike the related class-cancellation module.
- The SMS template entity has no status check in this module: the template is loaded
  by number only, and the dormant error messages for a missing/inactive template are
  never raised.

## 6. Known Gaps and Migration Notes

- Physical file definitions (key fields, lengths) are documented from usage in the
  staged RPG only; the DDS for the master files is not staged with this module
  ("Unable to determine from source code." for any layout detail not referenced).
- The SMS sender (SST895) is not staged; the batch-list and batch-text layouts are
  documented from the write statements in SST952 only.
- System option 0183 (balance switch) and 8220 (household age limit) meanings are
  inferred from the call sites; no option catalogue is staged.

## Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 of this document | diagrams/fig4_erd.jpg |

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Created from staged source (SST952CL.CLP, SST952.RPG, SST952FM.DSPF) under the Business View v2 standard (S601-S765 batch spec) |

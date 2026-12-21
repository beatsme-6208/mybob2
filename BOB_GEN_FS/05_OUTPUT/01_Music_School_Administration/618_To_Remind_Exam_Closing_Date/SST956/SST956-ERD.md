# To Remind Exam Closing Date
## Entity Relationship Diagram (Business View)
> **Module:** To Remind Exam Closing Date (SST956CL / SST956)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMCLS, SGMCCU, SGMGRDL1, SSTMSX, SSTMST, SSTMTML2, SSTHHYL1, *STHHD (retired), MKTSMT, MKTSTE, INVCAL, MENUCTL, OPTIONE, OPTIONS, WRKLBL, WRKLBLL1, WRKFIL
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
| Class Master | SGMCLS | Class number | The class being reminded; school, course unit, class closing date |
| Course Unit | SGMCCU | Course unit code | Course unit code and description shown on the review screen |
| Exam Grade | SGMGRDL1 | Exam grade code | Exam grade description inserted into the message |
| Student Master | SSTMSX | Student number | Student name for the message |
| Student Detail | SSTMST | Student number | Student phone, household number, birth date (age-limit rule) |
| Student Enrolment | SSTMTML2 | Class number + student number | Which students are in the class (start/end dates) |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (27 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for the closing date |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS balance value |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 | Balance switch; household age limit (active) |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER ||--o| COURSE_UNIT : "belongs to"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrols"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "for student"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    CLASS_MASTER ||--o| INVENTORY_CALENDAR : "closing date day from"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    EXAM_GRADE ||--o{ SMS_BATCH_TEXT : "named in"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    CLASS_MASTER ||--o{ SMS_BATCH_LIST : "reminded on"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    CLASS_MASTER {
        string ClassNumber
        string SchoolNumber
        string CourseUnitCode
        date ClassClosingDate
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
        string CourseUnitDescription
    }
    EXAM_GRADE {
        string ExamGradeCode
        string ExamGradeDescription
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
| WCLNUM | Numeric | Class number (key); the class being reminded |
| STRNUM | Numeric | School number the class belongs to (used as the run school on the review screen) |
| WCLSDT | Date | Class closing date -- the entry field value that is validated in this module |
| SGUNUM | Char | Course unit the class belongs to (looked up for the review screen) |

### 3.2 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit code/name shown on the review screen |
| SGUDSC | Char | Course unit description shown on the review screen |

### 3.3 Exam Grade (SGMGRDL1)

| Field | Type | Business meaning |
|---|---|---|
| WXMGNM | Char | Exam grade code (key); entered or searched (Cmd 04 via SXM508) |
| SXMGDS | Char | Exam grade description inserted into the message and shown on screen |

### 3.4 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name inserted into the message per student |

### 3.5 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (drives the SST509 age calculation when present; age-limit rule) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable; prefix stripped) |
| SSHHDN | Char | Household number (links to household phones) |

### 3.6 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class number + SSNUMB | Numeric | Enrolment key for the class |
| SSMCSD | Date | Enrolment start date (start = end treated as not active) |
| SSMCED | Date | Enrolment end date (end date before the system date is skipped) |

### 3.7 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable; prefix stripped) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

### 3.8 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 27 (key) |
| SMTTXT | Char | Message text (split into parts in the program) |
| SMTSTS | Char | Status; must be 'A' (active) for the module to run |

### 3.9 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STETYP | Char | Contact type; 'S' = school SMS contact |
| STEP HN | Char | Contact phone number (appears in the SMS) |
| STENAM | Char | Contact/store name (appears in the SMS) |

### 3.10 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century + date | Numeric | Century + YYMMDD date (key; built via the date conversion program) |
| DATDAY | Char | Day of week for the date (translated via the day table) |

### 3.11 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Balance value (WBALN in the program) | Numeric | Available SMS count; final value set by the option 0183 result (see System Options) |

### 3.12 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | When the record exists, the SMS balance is the control-queue value (offset 103); when absent, the balance is forced to zero |
| Option 8220 (OPTIONS) | Char | Household age limit -- active; when the record exists, the limit is the control-queue value (offset 52, source label AgeLimit); when absent, the limit is zero |

### 3.13 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number used for this student |
| WSPOST | Char | Class number |
| WTRNUM | Numeric | School number |

### 3.14 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message prefix (template with the student's name inserted) |
| WFDAF2 | Char | Message suffix (contact name and number) |

## 4. Relationship Descriptions

- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up
  for the review screen header.
- **CLASS_MASTER -- STUDENT_ENROLLMENT -- STUDENT_MASTER:** the class's enrolled
  students come from the enrolment rows; each row references a student master record.
  Enrolments that have ended are excluded from the list.
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more household phone numbers with a
  relationship type; the first valid one is used as the fallback message number when
  the student's own number is unusable, or when the student is below the household
  age limit.
- **CLASS_MASTER -- INVENTORY_CALENDAR:** the closing date must resolve to a day of
  week through the calendar; the resolved day is shown on screen and inserted into
  the message.
- **EXAM_GRADE -- SMS_BATCH_TEXT:** the exam grade description chosen on the entry
  screen is inserted into every per-student message.
- **SCHOOL_CONTACT -- SMS_BATCH_TEXT:** the selected school contact name and number
  form the signature part of every per-student message.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 27 supplies the fixed wording of every
  per-student message.
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each
  selected student produces one batch detail record and one message text record,
  paired by student number; the controller passes both work files to the SMS sender.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST:** the menu control / system option values gate
  the batch size (SMS balance) before acceptance.

## 5. Key Design Notes

- The module is read-only against all master files; the only writes are the two work
  files (batch list and batch text) that carry the accepted batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD)
  on 24/11/2022; the old file is retired in this module.
- The student list is a derived, in-session subfile (display file SCRN3), not a
  stored entity.
- The age limit option (8220) and its dependent rule (under-age student routed to
  the household number) are active in the staged code; the rule is effective only
  while the option 8220 record is defined and the student's birth date is present
  (otherwise the limit is zero and the rule cannot trigger).

## 6. Known Gaps and Migration Notes

- The SMS sender program SST895 and its target files are not staged; the destination
  of the work files after acceptance is "Unable to determine from source code."
- The file definitions (DDS) for the physical files used are not staged in this
  folder; file layouts are documented only where fields are referenced in the staged
  RPG.
- The day table (SZDAYC) looked up via TBLF04 is a table file not staged in this
  folder; its content (day codes to names) is standard.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST956CL.CLP, SST956.RPG, SST956FM.DSPF |

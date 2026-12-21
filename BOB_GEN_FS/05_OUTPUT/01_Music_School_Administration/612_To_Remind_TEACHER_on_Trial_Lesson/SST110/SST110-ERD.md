# To Remind TEACHER on Trial Lesson
## Entity Relationship Diagram (Business View)
> **Module:** To Remind TEACHER on Trial Lesson (SST110CL / SST110)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCMSX, STCMST, TBLSTR, MKTSMT, MKTSTE, SGMOPN, SGMOPD, INVCAL, MENUCTL, OPTIONE, WRKLBL, WRKLBLL1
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
| Teacher Master | STCMSX | Teacher number | Teacher existence check; teacher name for the message |
| Teacher Student Schedule | STCMST | Teacher number (then per-student rows) | The teacher's students: number, name, phone, schedule dates |
| School Master | TBLSTR | School number | School resolved from the user's default school number |
| SMS Template | MKTSMT | Template number (59 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS ('S' type) |
| School Operating Day | SGMOPN | School number | Operating days with valid date range |
| Operating Hour | SGMOPD | School + day of week | Opening start/end time per day |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for the trial lesson date |
| Menu Control | MENUCTL | Control key | Source of the SMS balance value |
| System Option | OPTIONE | Option key (0183) | Zeroes the SMS balance when the record exists |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch records written on acceptance |

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operates on"
    SCHOOL_OPERATION_DAY ||--o{ OPERATION_HOUR : "hour window per day"
    TEACHER_MASTER ||--o{ TEACHER_STUDENT_SCHEDULE : "has students"
    TEACHER_STUDENT_SCHEDULE }o--o| INVENTORY_CALENDAR : "dates checked against"
    SMS_TEMPLATE ||--o{ SMS_BATCH_LIST : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_LIST : "signs the message"
    SCHOOL_MASTER ||--o{ SMS_BATCH_LIST : "school of the batch"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    TEACHER_MASTER {
        string TeacherNumber
        string TeacherName
    }
    TEACHER_STUDENT_SCHEDULE {
        string TeacherNumber
        string StudentNumber
        string StudentName
        string MobilePhone
        date PrimaryScheduleDate
        date SecondaryScheduleDate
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
        string SchoolCode
        string DayOfWeek
        time StartTime
        time EndTime
    }
    INVENTORY_CALENDAR {
        string Century
        string Date
        string DayOfWeek
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
        string BalanceSwitchOption
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string SchoolNumber
    }
```

## 3. Entity Definitions

### 3.1 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| WTCNUM | Numeric | Teacher number (key, entered or searched on screen) |
| STASNM | Char | Teacher name; displayed on screen and inserted into the message |

### 3.2 Teacher Student Schedule (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Read starts at the teacher's first row in key order |
| STCNUM | Numeric | Student number on the row (copied to the subfile and to the batch record) |
| STASNM | Char | Student name on the row |
| STPAGR | Char | Student's phone number (must start with '+65' to be usable; prefix stripped) |
| STJDAT | Date | Primary schedule date; a row after the system date terminates the read |
| STQDAT | Date | Secondary schedule date (zero = absent); a row before the system date terminates the read |

The exact key layout and business meaning of the two schedule date fields are "Unable
to determine from source code." (file definition not staged).

### 3.3 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| YTRNUM | Numeric | School number (key; the user's default school is chained here) |
| STRNAM | Char | School name (looked up at start-up; not shown on screen in this module) |

### 3.4 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 59 (key) |
| SMTTXT | Char | Message text (split into parts in the program: first 49 chars, remainder) |
| SMTSTS | Char | Status; must be 'A' (active) for the module to run |

### 3.5 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| STETYP | Char | Contact type; 'S' = school SMS contact |
| STEP HN | Char | Contact phone number (inserted into the message) |
| STENAM | Char | Contact/store name (appears in the message as the sender name) |

### 3.6 School Operating Day (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key for the read) |
| STREDT | Date | Operating-day valid-from date |
| STRNDT | Date | Operating-day valid-to date (zero is treated as open-ended, 99999999) |

### 3.7 Operating Hour (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| SOPCOD + day of week | Char | School code + day of week (key) |
| SOPSTI | Time | Opening start time (inclusive) |
| SOPETI | Time | Opening end time (exclusive) |

### 3.8 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| DATCEN + date | Numeric | Century + YYMMDD date (key) |
| DATDAY | Char | Day of week for the date (translated via the day table SZDAYC) |

### 3.9 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record (chained at start-up) |
| CTLQNV | Numeric | Value used as the SMS balance count when system option 0183 is absent |

### 3.10 System Option (OPTIONE)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 | Char | If the record exists, the SMS balance is treated as zero |

### 3.11 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| WSNUMB | Numeric | Student number (per-student record; chain key) |
| WSNAME | Char | Student name |
| WSADD1 | Char | Phone number to be used for this student |
| WSPOST | Char | School number |
| WTRNUM | Numeric | School number (second school field on the record) |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/phone in the SMS; when exactly one exists it is auto-filled.
- **SCHOOL_MASTER -- SCHOOL_OPERATION_DAY -- OPERATION_HOUR:** operating days carry a
  date range; each operating day references hour windows per day of week, used to check
  the trial lesson time.
- **TEACHER_MASTER -- TEACHER_STUDENT_SCHEDULE:** a teacher has many student schedule
  rows; the module reads them from the teacher's first row in key order until a
  date-bound row is reached.
- **TEACHER_STUDENT_SCHEDULE -- INVENTORY_CALENDAR:** the entered trial lesson date
  (not a row field) must resolve to a day of week through the calendar before the list
  is built.
- **SCHOOL_MASTER -- SMS_BATCH_LIST:** each batch record carries the school number of
  the run (the user's default school).
- **SMS_TEMPLATE -- SMS_BATCH_LIST:** template 59 supplies the fixed wording of the
  message sent for every selected student (the assembled text is passed to the dispatch
  program; the work file carries the per-student recipients).
- **SCHOOL_CONTACT -- SMS_BATCH_LIST:** the confirmed contact name and phone are
  embedded in the message text sent to every selected student.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST:** the menu control balance value (zeroed by system
  option 0183) is loaded at start-up; no batch-size comparison is present in the staged
  program.

## 5. Key Design Notes

- The module is read-only against all master files; the only write is the work list
  file (WRKLBL), which carries the accepted batch to the dispatch program MKT660.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The student list itself is a derived, in-session subfile (display file SCRN3), not a
  stored entity.
- Unlike the sibling class-cancellation module, there is no per-student message text
  work file: every selected student receives the same assembled message, and only one
  work file (WRKLBL) exists in this module.
- The SMS dispatch call (MKT660) is made by the RPG itself, not by the controller; the
  controller's message text parameters are effectively vestigial.

## 6. Known Gaps and Migration Notes

- STCMST (Teacher Student Schedule) file definition is not staged; the key layout and
  the business meaning of the two schedule date fields are "Unable to determine from
  source code."
- MKT660 (SMS dispatch) is not staged; its use of the work file and its logging
  behaviour are "Unable to determine from source code."
- The SMS balance (menu control value, zeroed by option 0183) is loaded but not checked
  in the staged program; if a migration keeps the current behaviour, the batch can
  exceed the balance without a visible error.

## 7. Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 | diagrams/fig4_erd.jpg |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD derived from staged source (S612, SST110) |

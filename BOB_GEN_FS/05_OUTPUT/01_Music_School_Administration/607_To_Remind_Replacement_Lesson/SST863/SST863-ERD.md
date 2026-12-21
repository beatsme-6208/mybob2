# To Remind Replacement Lesson
## Entity Relationship Diagram (Business View)

> **Module:** To Remind Replacement Lesson (SST863CL / SST863)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, SGMCCU, SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, STCMSX, MKTSMT, MKTSTE, INVCAL, SGMOPN, SGMOPD, TBLSTR, OPTIONE, OPTIONS, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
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

The module reads a class master, a class schedule, the class enrolment (the primary
listing source), and a set of read-only reference masters (student, teacher, course unit,
school, SMS template, contact, calendar, operation hours, options, system control). It
writes only to the per-run work files. None of the physical file definitions is staged;
every field below is inferred from the SST863.RPG usage and marked as such where the type
is not provable.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Class Master | SGMCLS | SCSRC | Class number | Central -- validates the entered class; resolves school, course unit, actual commencement/end dates |
| Class Schedule | SGMCLJ | SCSRC | Class number (SETLL) | Schedule row covering today: teacher, day, start/end times for the screen header |
| Class Schedule Logical | SGMCLJL1 | SCSRC | Class number + (inferred) schedule key | Teacher number resolution (chain) |
| Course Unit | SGMCCU | SCSRC | Course unit number | Course unit name/description in the screen header |
| Student Class Enrolment | SSTMTML2 | SCSRC | Class number (SETLL) | Central listing source -- one row per enrolled student |
| Student Master | SSTMSX | SCSRC | Student number | Current student name (refresh) |
| Student Exclusion Flag | SSTMST | SCSRC | Student number (inferred) | Found -> row unselectable (business purpose not provable) |
| Household Phone List | SSTHHYL1 | SCSRC | Household number (SETLL) | Fallback phone source (Father/Mother/Guardian) |
| Teacher Master | STCMSX | SCSRC | Teacher number | Teacher name in the screen header |
| SMS Template | MKTSMT | SCSRC | Template number (3) | SMS text (256 chars used) and active status |
| School SMS Contact | MKTSTE | SCSRC | School number (SETLL, read in active code) | Primary auto-fill source -- the school's single 'S' contact fills the contact fields on every Enter |
| Inventory Calendar | INVCAL | SCSRC | Century + year-month-day | Date existence check and day code |
| School Operation Day | SGMOPN | SCSRC | School number (SETLL) | Operation-day validity period per day code |
| School Operation Detail | SGMOPD | SCSRC | Operation day + day code (SETLL) | Time slots (start/end time) for the hours check |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School name in the screen header |
| SMS Options | OPTIONE | CTLSRC | Record key 0183 (inferred) | SMS balance quantity (field 103) |
| System Options | OPTIONS | CTLSRC | Key 'CTLQAL' (inferred) | Household age limit (field 52) -- routes young students straight to the household phone list |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Work Label File | WRKLBL | -- | Multi-member (member per run) | One metadata record per selected student |
| Work Label Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Leftover cleanup at start (read/delete) |
| Work Message File | WRKFIL | -- | Multi-member (member per run) | One composed SMS text per selected student |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Class, Enrolment, Phone Resolution, and Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER {
        numeric ClassNumber PK
        numeric SchoolNumber
        numeric CourseUnitNumber
        numeric ActualCommencementDate
        numeric ActualEndDate
    }
    CLASS_SCHEDULE {
        numeric ClassNumber FK
        numeric ScheduleStartDate
        numeric ScheduleEndDate
        string DayCode
        numeric StartTime
        numeric EndTime
        numeric TeacherNumber FK
    }
    COURSE_UNIT {
        numeric CourseUnitNumber PK
        string CourseUnitName
        string CourseUnitDescription
    }
    STUDENT_CLASS_ENROLLMENT {
        numeric ClassNumber FK
        numeric StudentNumber
        string StudentName
        numeric EnrolmentStartDate
        numeric EnrolmentEndDate
        string MobilePhone
        numeric BirthDate
        numeric HouseholdNumber FK
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_EXCLUSION_FLAG {
        numeric StudentNumber PK
    }
    HOUSEHOLD_PHONE_LIST {
        numeric HouseholdNumber FK
        string HouseholdPhone
        string ContactType
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    SMS_TEMPLATE {
        numeric TemplateNumber PK
        string TemplateText
        string TemplateStatus
    }
    SCHOOL_OPERATION_DAY {
        numeric SchoolNumber FK
        string DayCode
        numeric ValidFrom
        numeric ValidTo
    }
    SCHOOL_OPERATION_DETAIL {
        numeric SchoolNumber FK
        string DayCode
        numeric SlotStartTime
        numeric SlotEndTime
    }
    INVENTORY_CALENDAR {
        numeric Century
        numeric YearMonthDay
        string DayCode
    }
    SCHOOL_SMS_CONTACT {
        numeric SchoolNumber FK
        string SmsContactType
        string ContactPhone
        string ContactName
    }
    SMS_OPTIONS {
        numeric SmsBalanceQuantity
    }
    SYSTEM_OPTIONS {
        numeric HouseholdAgeLimit
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    WORK_STAGING {
        numeric StudentNumber FK
        string StudentName
        string Phone
        numeric ClassNumber
        numeric SchoolNumber
        string TeacherName
        string SmsText
    }
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedule rows"
    CLASS_MASTER ||--|| COURSE_UNIT : "runs course unit"
    CLASS_MASTER ||--o{ STUDENT_CLASS_ENROLLMENT : "enrols students"
    CLASS_MASTER }o--|| SCHOOL_MASTER : "held at school"
    CLASS_MASTER }o--o{ SCHOOL_SMS_CONTACT : "registered SMS contacts of"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    STUDENT_CLASS_ENROLLMENT }o--|| STUDENT_MASTER : "student of"
    STUDENT_CLASS_ENROLLMENT }o--|| HOUSEHOLD_PHONE_LIST : "household fallback phone"
    STUDENT_EXCLUSION_FLAG ||--o{ STUDENT_CLASS_ENROLLMENT : "flags unselectable student"
    SCHOOL_OPERATION_DAY ||--o{ SCHOOL_OPERATION_DETAIL : "day has time slots"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operating days of"
    INVENTORY_CALENDAR ||--o{ SCHOOL_OPERATION_DAY : "day code from calendar"
    SMS_TEMPLATE ||--o{ WORK_STAGING : "wording for each message"
    STUDENT_CLASS_ENROLLMENT ||--|| WORK_STAGING : "selected student staged"
```

> **Rendering note:** WORK_STAGING combines the two per-run work files (WRKLBL holds the
> metadata fields; WRKFIL holds the SMS text, both keyed per selected student and both
> multi-member with one member per run). CLASS_SCHEDULE appears twice in the physical
> source (SGMCLJ and the logical SGMCLJL1); the logical is a keyed view over the same
> family, not a second physical table. STUDENT_EXCLUSION_FLAG (SSTMST) is shown one-to-many
> for readability; the module only chains it by student number. The HOUSEHOLD_PHONE_LIST
> relationship is a runtime fallback lookup, not a stored pointer.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Types marked "(inferred)" are not
directly provable because the file definitions are not staged.

---

### 3.1 Class Master (SGMCLS)

**Purpose:** Register of classes; the entry point of the module. Chained by the entered
class number.

> **Gap:** the SGMCLS file source is not staged. Fields below are those provable from
> SST863.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (chain field, YCLSNM) | Numeric 8,0 (inferred) | PK (inferred) | Entered on screen; CHAIN SGMCLS |
| School Number | YTRNUM (renamed source field) | Numeric 3,0 (inferred) | -- | Class school; authority check, contact lookup, operation hours |
| Course Unit Number | SGUNUM | Numeric (inferred) | -- | Chains the Course Unit for the header |
| Actual Commencement Date | SCLASD | Numeric 8,0 (inferred) | -- | Year-month-day; display-converted; replacement date must be on/after it |
| Actual End Date | SCLAED | Numeric 8,0 (inferred) | -- | Year-month-day; display-converted (the between-start/end check using it is commented out) |

---

### 3.2 Class Schedule (SGMCLJ) and Class Schedule Logical (SGMCLJL1)

**Purpose:** Schedule rows per class. Read sequentially from the class number to find a
row whose schedule period covers today (start on/before today and end on/after today);
that row supplies the day code, start/end times, and teacher number for the screen header.
The logical SGMCLJL1 is chained to resolve the teacher number.

> **Gap:** neither file source is staged. Fields below are provable from SST863.RPG usage
> only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (SETLL field, YCLSNM) | Numeric 8,0 (inferred) | Key (inferred) | SETLL/READE SGMCLJ |
| Schedule Start Date | SCJSDT | Numeric 8,0 (inferred) | -- | Row considered when it covers today |
| Schedule End Date | SCJEDT | Numeric 8,0 (inferred) | -- | Row considered when it covers today |
| Day Code | SCJDAY | Character 3 (inferred) | -- | Converted to day name via TBLF04 'SZDAYC' |
| Start Time | SCJSTI | Numeric 4,0 (inferred) | -- | Displayed and staged per selected student |
| End Time | SCJETI | Numeric 4,0 (inferred) | -- | Displayed and staged per selected student |
| Teacher Number | SCJTCH | Numeric 5,0 (inferred) | -- | Chains the Teacher Master; also chained on SGMCLJL1 |

---

### 3.3 Student Class Enrolment (SSTMTML2)

**Purpose:** The primary listing source: enrolment of students in the entered class, read
by class number.

> **Gap:** the SSTMTML2 file source is not staged. Fields below are provable from
> SST863.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (SETLL field, YCLSNM) | Numeric 8,0 (inferred) | Key (inferred) | SETLL/READE by class |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | -- | Student row key; chains SSTMSX / SSTMST |
| Student Name | SSNAME | Character 25 (inferred) | -- | Fallback name when no student master row |
| Enrolment Start Date | SSMCSD | Numeric 8,0 (inferred) | -- | Display-converted; future start -> row skipped (250815) |
| Enrolment End Date | SSMCED | Numeric 8,0 (inferred) | -- | Display-converted; end before today (or = start) -> row skipped |
| Mobile Phone | SSPAGR | Character 10 (inferred) | -- | Student's own number; +65 prefix filter and CHKMBL check |
| Birth Date | SSBDAT | Numeric 8,0 (inferred) | -- | Source of the SST509 age calculation (age-limit routing to the household list) |
| Household Number | SSHHDN | Numeric (inferred) | -- | Key of the household phone fallback read |

---

### 3.4 Student Master (SSTMSX)

**Purpose:** Current student names; chained by student number to refresh the name shown in
the list (the enrolment name is used when no master row is found).

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field, YSNUMB) | Numeric 8,0 (inferred) | PK (inferred) | CHAIN SSTMSX |
| Student Name | SSNAME | Character 25 (inferred) | -- | Shown in the list (YSNAME/QSNAME) |

---

### 3.5 Student Exclusion Flag (SSTMST)

**Purpose:** Chained by student number; a found record forces the row unselectable.

> **Gap:** file source not staged and the business purpose is not documented in the
> source. Meaning: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field, YSNUMB) | Numeric 8,0 (inferred) | PK (inferred) | CHAIN SSTMST; found -> unselectable |

---

### 3.6 Household Phone List (SSTHHYL1)

**Purpose:** Household phone entries keyed by household number; the fallback phone source
when the student's own number is unusable. (Read changed from the household master *STHHD
to this file in the 251122 change.)

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Household Number | (SETLL field, SSHHDN) | Numeric (inferred) | Key (inferred) | SETLL/READE by household |
| Household Phone | SHYHPN | Character 20 (inferred) | -- | Must start with +65 and pass CHKMBL to be usable |
| Contact Type | SHYTYP | Character 1 (inferred) | -- | F -> Father, M -> Mother, G -> Guardian (shown as "From") |

---

### 3.7 Teacher Master (STCMSX)

**Purpose:** Teacher names; chained by teacher number for the screen header.

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain field, YCJTCH) | Numeric 5,0 (inferred) | PK (inferred) | CHAIN STCMSX |
| Teacher Name | STASNM | Character 40 (inferred) | -- | Shown in the header (YCJTCT); staged per selected student |

---

### 3.8 Course Unit (SGMCCU)

**Purpose:** Course unit names and descriptions; chained by the class course unit number
for the screen header.

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (chain field, SGUNUM) | Numeric (inferred) | PK (inferred) | CHAIN SGMCCU |
| Course Unit Name | SGUSNM | Character 8 (inferred) | -- | Header "Course Unit" |
| Course Unit Description | SGUDSC | Character 40 (inferred) | -- | Header, next to the name |

---

### 3.9 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. The class school is chained
here to display the school name in the student-screen header.

> **Gap:** file source not staged in this module's staging (TBLSTR is a shared master
> used across the system). Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | (chain field, YTRNUM) | Numeric 3,0 (inferred) | PK (inferred) | CHAIN TBLSTR by the class school |
| Store Name | STRNAM | Character 30 (inferred) | -- | Shown in the header (YTRNAM) |

---

### 3.10 SMS Template (MKTSMT)

**Purpose:** SMS message templates. Template number 3 (hard-coded in this module) is
chained by number; the template text (up to 256 characters used) is split into prefix
(1-5), name area (6-49), and body (50-256); the status must be 'A' (active).

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (chain field, WMTNUM = 3) | Numeric 8,0 (inferred) | PK (inferred) | Hard-coded in the program (was 6 before 110810) |
| Template Text | SMTTXT | Character (up to 459; 256 used) | -- | Wording of the SMS |
| Template Status | SMTSTS | Character 1 | -- | 'A' = active; anything else blocks sending |

---

### 3.11 School SMS Contact (MKTSTE)

**Purpose:** School SMS contacts. Read in active code: on every Enter the subroutine
GETPHN runs SETLL/READE on this file by school number, counts the 'S'-type contacts, and
fills the contact fields from the record when exactly one exists; when both fields are
still blank the external lookup SST862 (not staged) is also called. An older commented-out
variant of the subroutine (CHAIN by school and phone, source lines 873-891) is no longer
used.

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (SETLL field, YTRNUM) | Numeric 3,0 (inferred) | Key (inferred) | SETLL/READE MKTSTE in the active GETPHN read |
| Contact Type | STETYP | Character 1 (inferred) | -- | 'S'-type contacts counted in the active read |
| Contact Phone | STEPHN | Character 20 (inferred) | -- | Fills the School Contact # when exactly one 'S' contact exists |
| Contact Name | STENAM | Character 8 (inferred) | -- | Fills the Name Appeared in SMS with the phone |

---

### 3.12 Inventory Calendar (INVCAL)

**Purpose:** Calendar keyed by century and year-month-day; confirms the replacement date
exists in the calendar and supplies the day code for the day-name lookup (TBLF04 table
'SZDAYC').

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Century | ZCANCC (key field) | Numeric 10,0 | Key (part) | From DAT512 split of the date |
| Year-Month-Day | ZCANC6 (key field) | Numeric 6,0 | Key (part) | YYMMDD |
| Day Code | DATDAY | Character 3 (inferred) | -- | Lookup value for the day name |

---

### 3.13 School Operation Day (SGMOPN) and Operation Detail (SGMOPD)

**Purpose:** Per-school operation-day records (SGMOPN) with a validity period, and per-day
time slots (SGMOPD). The operation-hours check walks the days covering the replacement
date and tests the replacement time against the slots.

> **Gap:** file sources not staged. Full record layouts: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (SETLL field, YTRNUM) | Numeric 3,0 (inferred) | Key (inferred) | SETLL SGMOPN by school |
| Day Code | SOPCOD | Character 3 (inferred) | Key (SGMOPD part) | Matches the calendar day code |
| Valid From | STREDT | Numeric 8,0 (inferred) | -- | Day validity start |
| Valid To | STRNDT | Numeric 8,0 (inferred) | -- | Day validity end; zero treated as open-ended (99999999) |
| Slot Start Time | SOPSTI | Numeric 4,0 (inferred) | -- | Replacement time must be at or after |
| Slot End Time | SOPETI | Numeric 4,0 (inferred) | -- | Replacement time must be before |

---

### 3.14 SMS Options (OPTIONE) and System Options (OPTIONS)

**Purpose:** OPTIONE record 0183 supplies the SMS balance quantity (field 103). OPTIONS
key 'CTLQAL' supplies the household age limit (field 52) used to route students below
that age straight to the household phone list.

> **Gap:** file sources not staged. Full record layouts: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| SMS Balance Quantity | WBALN (field 103) | Numeric (inferred) | -- | OPTIONE key 0183; selectable students must not exceed it |
| Household Age Limit | WAGEL (field 52) | Numeric (inferred) | -- | OPTIONS key 'CTLQAL'; compared against the SST509-computed student age |

---

### 3.15 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screens. Accessed as a single control record (OPEN / CHAIN key 1 / CLOSE). Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 20) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed on SCRN1 row 21 and SCRN4 row 23 |

---

### 3.16 Controller Work Files (WRKLBL, WRKLBLL1, WRKFIL)

**Purpose:** Multi-member work files prepared by the controller after a successful Accept.
A member name is obtained from MBRGET; members are created in WRKLBL and WRKFIL (ADDMBR)
and in WRKLBLL1 (logical over WRKLBL, via ADDLFMBR); the files are overridden to the new
member (SHARE(*YES)); at the end the overrides are removed and the members zeroed
(ZAPMBR). SST863 deletes any leftover records at start and, on Accept, writes one
metadata record (WRKLBL) and one composed SMS text record (WRKFIL) per selected student.

> **Gap:** the work-file record layouts are not staged. The WRKLBL/WRKFIL field names used
> here are the record-level fields visible in SST863.RPG (RWRKLBL / RWRKFIL). Full record
> layouts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | WSNUMB (WRKLBL) / WFKYF1 (WRKFIL) | Numeric 8,0 (inferred) | WRKFIL key (inferred) | Per selected student |
| Student Name | WSNAME | Character 25 (inferred) | -- | WRKLBL |
| Phone | WSADD1 | Character 10 (inferred) | -- | WRKLBL -- the number used (own or household) |
| Class Number | WSPOST | Numeric 8,0 (inferred) | -- | WRKLBL |
| School Number | WTRNUM | Numeric 3,0 (inferred) | -- | WRKLBL |
| Teacher Name | WSADD2 | Character 40 (inferred) | -- | WRKLBL |
| Class Start Time | WGUNUM | Numeric 4,0 (inferred) | -- | WRKLBL |
| Class End Time | WGCNUM | Numeric 4,0 (inferred) | -- | WRKLBL |
| SMS Text | WFDAF1 | Character 256 (inferred) | -- | WRKFIL -- the composed per-student message |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Schedule | Class Master | SGMCLJ -> SGMCLS | Many-to-one (by class) | Confirmed | SETLL/READE the schedule by the validated class number to find the row covering today. |
| R-002 | Class Master | School Master | SGMCLS -> TBLSTR | Many-to-one, read-only | Confirmed | The class school chains the School Master for the header name; the same school drives SGM527 authority, the SST862 contact lookup, and the operation-hours check. |
| R-003 | Class Master | Course Unit | SGMCLS -> SGMCCU | Many-to-one, read-only | Confirmed | The class course unit number chains the Course Unit for the header name/description; a missing row leaves the fields blank. |
| R-004 | Student Class Enrolment | Class Master | SSTMTML2 -> SGMCLS | Many-to-one (by class) | Confirmed | The subfile is the enrolment rows of the entered class; skip rules filter by enrolment start/end vs today. |
| R-005 | Student Class Enrolment | Student Master | SSTMTML2 -> SSTMSX | Many-to-one, read-only | Confirmed | Name refresh by student number; missing master row -> enrolment name used. |
| R-006 | Student Class Enrolment | Household Phone List | SSTMTML2 -> SSTHHYL1 | Many-to-one, runtime fallback | Confirmed | When the student's own number is unusable, or the student is below the household age limit: the first valid +65 household entry (Father/Mother/Guardian) is used. |
| R-007 | Student Exclusion Flag | Student Class Enrolment | SSTMST -> (row filter) | Application filter | Confirmed | A found student makes the row unselectable; file purpose Unable to determine from source code. |
| R-008 | Class Schedule | Teacher Master | SGMCLJ -> STCMSX | Many-to-one, read-only | Confirmed | The schedule row's teacher number chains the Teacher Master for the header name. |
| R-009 | SMS Template | (work staging) | MKTSMT -> WRKFIL | One-to-many (runtime) | Confirmed | Template 3 (must be active) supplies the wording; one composed message per selected student. |
| R-010 | Inventory Calendar | replacement date check | INVCAL (key century + YYMMDD) | Existence check | Confirmed | The date must exist in the calendar; its day code is looked up in the shared day table for the day name. |
| R-011 | School Operation Day | School Operation Detail | SGMOPN -> SGMOPD | One-to-many (by school + day) | Confirmed | The hours check walks days covering the date and tests the time against the slots. |
| R-012 | SMS Options | student count gate | OPTIONE (record 0183) | Application gate | Confirmed | Selectable student count must not exceed the SMS balance quantity. |
| R-013 | Student Class Enrolment | Work Staging | SSTMTML2 -> WRKLBL/WRKFIL | One-to-one (per selected student) | Confirmed | On Accept, each 'X' row produces one metadata record and one message record. |
| R-014 | Class Master | System Control | -- | n/a (screen header) | Confirmed | The screens display the centred system name and footer from System Control, read once at startup. |
| R-015 | Class Master | School SMS Contact | SGMCLS -> MKTSTE | Many-to-many (by school), read-only | Confirmed | On every Enter, the active GETPHN read scans the school's contacts; a single 'S'-type contact auto-fills the contact fields. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-tier listing | Class validation (chain) first, then the enrolment listing (SETLL by class); the student list and all downstream logic exist only after the class validates. |
| Enrolment-window filter | A student is listed only while the enrolment period covers today: end date before today (or equal to start) skips the row; start date after today skips the row (250815 change). |
| Phone resolution order | Students below the household age limit go straight to the household list; otherwise the own mobile (must be +65 and pass CHKMBL) first; otherwise the household list in stored order, first valid +65 entry wins; the "From" column records Student/Father/Mother/Guardian. |
| +65 hard-coding | Both the student and household numbers are filtered on the literal '+65' prefix; any other international format is unusable in this module. |
| Hard-coded template | SMS wording comes from template number 3, hard-coded, with fixed placeholder positions (name chars 6-49; date/time/phone/store inside the body); the template must have status 'A'. |
| Operation-hours gate | The replacement time must sit inside a school time slot (start <= time < end) for a day record whose validity period covers the date; a blank validity end is treated as open-ended. |
| Balance gate | The count of selectable students (not the count selected) is checked against the SMS balance quantity at load time. |
| Work files are transient | The controller creates a member per run, overrides the three files, SST863 stages per-student records, and the members are zeroed at the end; leftover records from an interrupted run are deleted at the next start. |
| Dates converted at runtime | Stored dates are year-month-day numerics; DAT507/DAT512 convert between formats for validation and display. Times are 4-digit HHMM numerics with colon edit codes. |
| No permanent writes | Apart from the work files, the module writes nothing to any database file. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | None of the 21 physical/display file sources used by this module is staged (SGMCLS, SGMCLJ/L1, SGMCCU, SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, STCMSX, MKTSMT, MKTSTE, INVCAL, SGMOPN, SGMOPD, TBLSTR, OPTIONE, OPTIONS, MENUCTL, WRKLBL/WRKLBLL1/WRKFIL). All field types above are inferred from usage. | Migration risk -- layouts and keys must be recovered from the live system |
| SMS chain not staged | SST895 (sender/logger), SST862 (contact lookup), SST509 (age calculation), CHKMBL (mobile validator) are actively called but not staged. | Transmission, logging, contact selection, age computation, and phone-validation behaviour cannot be rebuilt from staging alone |
| SSTMST purpose unknown | The unselectable-student flag depends on a file with no documented purpose. | Business must confirm the intended use before migration |
| No database-level referential integrity | All relationships (R-001 to R-015) are application-enforced. | Data integrity risk |
| Shared date/table utilities | DATE10, DAT507, SGM525, DAT506, DAT512, TBLF04, GETALP, SGM527, SGM601, SGM602, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR are external shared programs (staged in _SUBPROGRAMS). | Deployment dependency on the utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: class, enrolment, phone resolution, and reference masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST863 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram in business terms (UPPER_SNAKE) per Business View v2 mandate |
| 2.1 | December 2026 | Fix audit: MKTSTE confirmed read by active code (GETPHN) and added to the diagram; household age limit confirmed used by active code; false dead-code / artifact claims removed |

---

*End of SST863 ERD -- Business View v2.0*
*Physical field names confirmed from local read of staged source: SST863.RPG (all file usage), SST863CL.CLP, SST863FM.DSPF*
*All file layouts inferred from usage (no file definitions staged)*
*Document standard: Business View v2 | December 2026*

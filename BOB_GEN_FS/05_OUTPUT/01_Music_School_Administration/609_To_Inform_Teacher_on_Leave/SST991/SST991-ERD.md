# To Inform Teacher on Leave
## Entity Relationship Diagram (Business View)

> **Module:** To Inform Teacher on Leave (SST991CL / SST991)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMCLS, SGMCLJ, SGMCLJL1, STCLVT, STCMSX, SGMCCU, TBLSTR, SGMOPN, SGMOPD, SSTMSX, SSTMST, SSTMTML2, SSTHHYL1, MKTSMT, MKTSTE, INVCAL, MENUCTL, OPTIONE, OPTIONS, WRKLBL, WRKLBLL1, WRKFIL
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class number | Class existence, status, school, course unit, actual dates |
| Class Schedule | SGMCLJ | Class number + schedule period | Scheduled day, times, teacher; source of defaults |
| Schedule Teacher View | SGMCLJL1 | Class number (logical) | Teacher fallback when no schedule period covers the date |
| Teacher Leave Type | STCLVT | Leave type code | Leave type code, description, status |
| Teacher Master | STCMSX | Teacher number | Teacher name for display and SMS |
| Course Unit | SGMCCU | Course unit number | Course unit name/description display |
| School | TBLSTR | School number | School name display |
| School Operating Hours | SGMOPN | School + period | Operating period date range for the school |
| Operating Day Slot | SGMOPD | School + day | Start/end time slot per day for operating-hours validation |
| Student Master | SSTMSX | Student number | Student name |
| Student Extended Master | SSTMST | Student number | Birth date, own mobile number, household number |
| Student Class Enrolment | SSTMTML2 | Student number + class number | Builds the recipient subfile |
| Household Phone History | SSTHHYL1 | Household number (sequential) | Fallback recipient numbers, member type |
| SMS Template | MKTSMT | Template number | Template 38 text and status |
| School Contact | MKTSTE | School number (sequential) | School SMS contacts (type 'S') and name |
| Inventory Calendar | INVCAL | Century + YYMMDD | Day-of-week lookup for entered dates |
| Menu Control | MENUCTL | Control record | Control centre / screen identifiers displayed |
| School Option | OPTIONE | Option number (0183) | SMS balance quantity |
| System Option | OPTIONS | Option number (8220) | Household age limit (BR-018 age routing) |
| SMS Recipient Detail | WRKLBL / WRKLBLL1 | Run member (per-recipient rows) | Per-recipient data written on accept |
| SMS Text Work | WRKFIL | Student number (run member) | Per-recipient personalized SMS text |

Note: field-level keys and layouts for the work files (WRKLBL/WRKFIL) are inferred from
program usage; their physical file definitions are not staged (see section 6).

---

## 2. ERD Diagrams

### Figure 1 -- To Inform Teacher on Leave (module data model)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedule periods"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER }o--|| SCHOOL : "run at"
    CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "enrolls"
    STUDENT_ENROLLMENT }o--|| STUDENT_MASTER : "student is"
    STUDENT_MASTER ||--o| STUDENT_EXT_MASTER : "has extended profile"
    STUDENT_EXT_MASTER }o--o{ HOUSEHOLD_PHONE_HISTORY : "household contacts"
    SCHOOL ||--o{ OPENING_HOURS : "operates"
    OPENING_HOURS ||--o{ OPERATING_DAY_SLOT : "day slots"
    SCHOOL ||--o{ SCHOOL_CONTACT : "has SMS contacts"
    CLASS_MASTER ||--o{ SMS_RECIPIENT_DETAIL : "generates batch"
    SMS_RECIPIENT_DETAIL ||--|| SMS_TEXT_WORK : "text for"

    CLASS_MASTER {
        string ClassNumber PK
        string SchoolNumber
        string ClassStatus
        string CourseUnitNumber
        date ActualStartDate
        date ActualEndDate
    }
    CLASS_SCHEDULE {
        string ClassNumber FK
        date ScheduleStartDate
        date ScheduleEndDate
        string DayOfWeek
        time StartTime
        time EndTime
        string TeacherNumber FK
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string LeaveDescription
        string LeaveStatus
    }
    SCHOOL {
        string SchoolNumber PK
        string SchoolName
    }
    OPENING_HOURS {
        string SchoolNumber FK
        date PeriodStartDate
        date PeriodEndDate
    }
    OPERATING_DAY_SLOT {
        string SchoolNumber FK
        string DayOfWeek
        time SlotStart
        time SlotEnd
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string StudentName
    }
    STUDENT_EXT_MASTER {
        string StudentNumber PK
        date BirthDate
        string OwnMobileNumber
        string HouseholdNumber
    }
    STUDENT_ENROLLMENT {
        string StudentNumber FK
        string ClassNumber FK
        date EnrolmentStartDate
        date EnrolmentEndDate
    }
    HOUSEHOLD_PHONE_HISTORY {
        string HouseholdNumber FK
        string PhoneNumber
        string MemberType
    }
    SMS_TEMPLATE {
        string TemplateNumber PK
        string TemplateText
        string TemplateStatus
    }
    SCHOOL_CONTACT {
        string SchoolNumber FK
        string ContactType
        string ContactPhone
        string ContactName
    }
    INVENTORY_CALENDAR {
        string Century
        string YearMonthDay
        string DayCode
    }
    SMS_RECIPIENT_DETAIL {
        string StudentNumber
        string RecipientPhone
        string ClassNumber
        string SchoolNumber
        string TeacherName
    }
    SMS_TEXT_WORK {
        string RecipientKey PK
        string MessagePart1
        string MessagePart2
    }
```

Legend for entities that are referenced but structurally independent in this diagram:
LEAVE_TYPE (selected by the user, embedded in the SMS), SMS_TEMPLATE (fixed number 38),
INVENTORY_CALENDAR (day-of-week lookup), MENU_CONTROL, SCHOOL_OPTION (key 0183), and
SYSTEM_OPTION (key 8220) are read as lookups and carry no structural relationship to the
entities above.

---

## 3. Entity Definitions

Field tables list the fields referenced by the staged source of this module. Fields not
referenced by the module are out of scope. "Unable to determine from source code" is used
where the source cannot prove a detail.

### 3.1 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric (8) | Key; the class being informed |
| School number | Numeric | School the class runs at (drives authority check, contact, operating hours) |
| Class status | Alpha (1) | 'A' = active; anything else blocks the send |
| Course unit number | Numeric | Links to the course unit taught |
| Actual start date | Date (YYYYMMDD) | Class actual commence date (validation window and display) |
| Actual end date | Date (YYYYMMDD) | Class actual end date (validation window and display) |

### 3.2 Class Schedule (SGMCLJ)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Key part 1 |
| Schedule start date | Date (YYYYMMDD) | Period start of this schedule row |
| Schedule end date | Date (YYYYMMDD) | Period end (equal to start = no period) |
| Day of week | Alpha/code | Scheduled day (translated via day table) |
| Start time | Numeric (HHMMSS) | Scheduled lesson start (default cancel/resume time) |
| End time | Numeric (HHMMSS) | Scheduled lesson end (displayed) |
| Teacher number | Numeric | Teacher of the scheduled lesson |

### 3.3 Schedule Teacher View (SGMCLJL1)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Key (logical over the class schedule) |
| Teacher number | Numeric | Used when no schedule period covers the cancel date |

### 3.4 Teacher Leave Type (STCLVT)

| Field | Type | Business meaning |
|---|---|---|
| Leave type code | Alpha (2) | Key; entered or searched (Cmd04, STC841, initial '88') |
| Leave description | Alpha (35) | Shown on screen and embedded in the SMS |
| Leave status | Alpha (1) | 'A' = active required |

### 3.5 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric | Key |
| Teacher name | Alpha (40) | Displayed and used in the SMS (teacher position of template) |

### 3.6 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit number | Numeric | Key (from the class master) |
| Course unit name | Alpha (8) | Displayed on screen 2 |
| Course unit description | Alpha (40) | Displayed on screen 2 |

### 3.7 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Key |
| School name | Alpha (30) | Displayed on screen 2 |

### 3.8 School Operating Hours (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Key part 1 |
| Period start date | Date | Start of the operating period (0 treated as open-ended) |
| Period end date | Date | End of the period (0 = no end; treated as 99999999) |

### 3.9 Operating Day Slot (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| School code | Numeric | Key part 1 (school) |
| Day of week | Code | Key part 2 |
| Slot start time | Numeric (HHMM) | Operating start for the day |
| Slot end time | Numeric (HHMM) | Operating end for the day (time must be >= start and < end) |

### 3.10 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key |
| Student name | Alpha (25) | Displayed in the subfile; a missing record blanks the name |

### 3.11 Student Extended Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key |
| Birth date | Date | Used to compute age (SST509); zero = not set |
| Own mobile number | Alpha (20) | Must start with +65 to be usable; stripped before validation |
| Household number | Numeric | Key for the household phone history fallback |

Note: the source chains both the student master and this file by student number; the
three fields above are used inside the block that executes when this file's record is
found, so they are attributed to it. The file's full layout is Unable to determine from
source code (file definition not staged).

### 3.12 Student Class Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key part 1 (SSNUMB) |
| Class number | Numeric | Key part 2 (subfile built by class) |
| Enrolment start date | Date (YYYYMMDD) | Displayed; row skipped if after the cancel date |
| Enrolment end date | Date (YYYYMMDD) | Displayed; row skipped if 0/blank with no period or finished before today |

### 3.13 Household Phone History (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household number | Numeric | Key (sequential scan per household) |
| Phone number | Alpha | Candidate recipient number (must start +65, pass mobile check) |
| Member type | Alpha (1) | F = Father, M = Mother, G = Guardian (label in subfile) |

### 3.14 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | Key; fixed at 38 by this module |
| Template text | Alpha (256) | Split into four parts by fixed character positions |
| Template status | Alpha (1) | 'A' = active required |

### 3.15 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Key part 1 (sequential scan per school) |
| Contact type | Alpha (1) | 'S' = SMS contact (others ignored by GETPHN) |
| Contact phone | Alpha (20) | School SMS contact number |
| Contact name | Alpha (8) | Name shown as "Name Appeared in SMS" |

### 3.16 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century | Numeric (10) | Key part 1 |
| Year-month-day | Numeric (60, YYMMDD) | Key part 2 |
| Day code | Alpha (1) | Weekday code (translated via the day table) |

### 3.17 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control centre identifier | Alpha | Displayed top-left of screen 1 |
| Control screen identifier | Alpha (78) | Displayed on screen 1 (row 21) |

### 3.18 School Option (OPTIONE)

| Field | Type | Business meaning |
|---|---|---|
| Option number | Key (chained with key '0183') | Option record identifier in source |
| Option value (CTLQNV) | Numeric | Read into the SMS balance quantity; zero when the record is absent |

### 3.19 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option number | Key (chained with key '8220') | Option record identifier in source (comment "AgeLimit") |
| Option value (CTLQNV) | Numeric | Read into the household age limit; a student computed as younger than this value is routed to the parent/guardian number (Business Rules BR-018). Zero when the record is absent, in which case no student is age-routed |

### 3.20 SMS Recipient Detail (WRKLBL / WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Recipient student |
| Student name | Alpha | Recipient name |
| Recipient phone | Alpha (10) | Resolved mobile number (student or household) |
| Class number | Numeric | Class being informed |
| School number | Numeric | School of the class |
| Teacher name | Alpha (40) | Teacher of the class (display/sms context) |
| Class start time | Numeric (HHMMSS) | Scheduled start of the lesson |
| Class end time | Numeric (HHMMSS) | Scheduled end of the lesson |

Layout inferred from program usage; physical file definition not staged.

### 3.21 SMS Text Work (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Recipient key | Alpha (10) | Student number of the personalized copy |
| Message part 1 | Alpha (256) | Personalized SMS text part 1 (student name inserted) |
| Message part 2 | Alpha (203) | SMS text part 2 (closing with contact name/phone) |

Layout inferred from program usage; physical file definition not staged.

---

## 4. Relationship Descriptions

1. **Class Master -- Class Schedule (1:n).** A class has zero or more schedule periods
   (day/time/teacher). The module picks the period whose start/end dates cover the entered
   cancel date.
2. **Class Schedule -- Teacher Master (n:1).** Each schedule row names its teacher; the
   teacher name is resolved for display and the SMS.
3. **Class Master -- School (n:1).** The class's school drives the authority check
   (SGM527), the operating-hours check, and the school SMS contact lookup.
4. **Class Master -- Course Unit (n:1).** The class's course unit is displayed on screen
   2.
5. **Class Master -- Student Class Enrolment (1:n).** Enrolment rows for the class build
   the recipient subfile; current-ness is filtered (no period, finished, or starting
   after the cancel date are excluded).
6. **Student Class Enrolment -- Student Master (n:1)** and **Student Master -- Student
   Extended Master (1:0..1).** The student name comes from the master; birth date, own
   mobile number, and household number come from the extended master.
7. **Student Extended Master -- Household Phone History (n:0..n).** When the student's
   own number is unusable, the household's phone history rows are scanned in order for
   the first valid number; the member type labels the contact.
8. **School -- School Operating Hours (1:n)** and **School Operating Hours -- Operating
   Day Slot (1:n).** The cancel and resume times must each fall inside a day slot of an
   operating period covering the date.
9. **School -- School Contact (1:n).** Contacts of type 'S' are SMS contacts; exactly one
   is auto-filled, otherwise the search (SST862) is used.
10. **Class Master -- SMS Recipient Detail (1:n, transient).** On accept, one detail row
    per selected student is written into the run's work-file member.
11. **SMS Recipient Detail -- SMS Text Work (1:1, transient).** Each detail row has a
    matching personalized text row keyed by student number.
12. **Independent lookups.** Teacher Leave Type, SMS Template (38), Inventory Calendar,
    Menu Control, School Option (0183), and System Option (8220) are read as standalone
    lookups and are not structurally related to the entities above.

---

## 5. Key Design Notes

1. **Transient batch pattern.** The module does not create permanent recipient records.
   It stages per-recipient rows in per-run work-file members (created and destroyed by
   the controller) and hands them to the downstream sender (SST895). This is a classic
   OPM batch hand-off; a managed outbox table would be the modern equivalent.
2. **Two-part message storage.** The SMS is stored as two text parts (256 and 203
   characters) because the send channel splits long messages; the two parts are always
   stored together and reconstructed in order.
3. **Template-driven wording.** All user-facing wording lives in SMS template 38
   (MKTSMT); the module only fills fixed positions. Changing the message is a template
   maintenance task (EDU/MD), not a code change -- but the template number is hard-coded.
4. **Recency filter is date-driven.** The recipient list depends on the cancel date
   (enrolments starting after it are excluded), so the same class yields different
   recipient sets depending on the cancellation date chosen.
5. **Household fallback is first-valid-wins.** The household scan stops at the first
   number that starts with +65 and passes the mobile check; no priority among
   Father/Mother/Guardian is expressed beyond record order.
6. **Options keyed by numeric option numbers.** SMS balance (0183 in OPTIONE) and the
   household age limit (8220 in OPTIONS) come from generic option records; the business
   meaning is carried only by the key and code comments.

---

## 6. Known Gaps and Migration Notes

| # | Gap | Migration note |
|---|---|---|
| 1 | Work file physical/logical definitions (WRKLBL, WRKLBLL1, WRKFIL) not staged | Recipient detail/text layouts inferred from program usage; rebuild must confirm field lengths against the live files |
| 2 | SST895 (sender), SST862 (contact search), STC841 (leave type search), CHKMBL (mobile check), DAT513 (calendar helper) not staged | Downstream send/logging and validator rules cannot be verified from staging |
| 3 | Option records 0183 / 8220 have no staged definitions | Meaning inferred from key literals and code comments ("AgeLimit", SMS balance usage) |
| 4 | Age-limit routing (BR-018) is active, but the threshold is the live value of option 8220 | Confirm the live 8220 value before rebuild; a student with no birth date is age-routed whenever the limit is positive |
| 5 | SGMCLJL1 is a logical view used only for teacher fallback | In a rebuild, a simple class-level "current teacher" attribute may replace it |

---

## Diagram File Index

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document (and FS section 12.x / 9A) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S609 To Inform Teacher on Leave (SST991), generated from staged source |

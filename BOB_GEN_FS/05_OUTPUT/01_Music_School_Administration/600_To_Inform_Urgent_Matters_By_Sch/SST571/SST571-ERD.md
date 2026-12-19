# To Inform Urgent Matters By Sch
## Entity Relationship Diagram (Business View)

> **Module:** To Inform Urgent Matters By Sch (SST571CL / SST571)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** OPTIONS, SGMCLSL2, SGMCLJ (SGMCLJL1), SGMCLML1, SSTMTFL1, SSTMTML2, INVCAL, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, TBLSTR, OPTIONE, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL, WRKAUD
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

Nineteen database files are accessed by the SST571 module. Fifteen are read-only
reference or configuration files; four are per-session work files prepared by the
controller. The household master *STHHD appears in the source F-spec but is disabled
(commented out, 15122) and is not accessed at runtime.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| SMS Template Master | MKTSMT | SCSRC (inferred) | Template number (57 used) | Supplies the fixed message frame and pre-fill (status must be 'A') |
| School Master | TBLSTR | CTLSRC/MMSRC | School number | Validates the School Base and supplies the school name |
| SMS School Contact | MKTSTE | SCSRC (inferred) | School number (sequential read) | School-type contacts; phone + name shown in the SMS |
| System Options (Age Limit) | OPTIONS | SCSRC (inferred) | Option number (8220 chained) | Household age limit (field at position 52) |
| Class List | SGMCLSL2 | SCSRC (inferred) | School number (positioned) | Normal classes at the school |
| Class Meeting Schedule | SGMCLJ (SGMCLJL1) | SCSRC (inferred) | Class number (positioned) | Meeting day-of-week and schedule window per class |
| On-Demand Class List | SGMCLML1 | SCSRC (inferred) | Class type 'D' + school (positioned) | Active on-demand classes |
| On-Demand Session | SSTMTFL1 | SCSRC (inferred) | On-demand class number (positioned) | Eligible sessions (status 'W' or 'B', start date in period) |
| Student-Class Registration | SSTMTML2 | SCSRC (inferred) | Class number (positioned) | Per-class student enrolments with dates |
| Calendar | INVCAL | SCSRC (inferred) | Century + year-month-day (chained) | Weekday literals for the entered dates; distinct weekday set of the period |
| Student Master | SSTMSX | SCSRC (inferred) | Student number | Student name |
| Student Contact | SSTMST | SCSRC (inferred) | Student number | Student's personal handphone and birth date (age) |
| Household Contact | SSTHHYL1 | SCSRC (inferred) | Household number (positioned) | Household phone fallback with contact role (younger students) |
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183) | Supplies the school SMS balance (field at position 103) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Session Send Log | WRKLBL / WRKLBLL1 | -- | Multi-member (member per run) | Per-recipient send-log records; dedupe key (row key) |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | Per-recipient message records (row key + two segments) |
| Session Weekday Audit | WRKAUD | -- | Multi-member (member per run) | Set of distinct weekday names occurring in the period |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Classes, Schedules, Enrolments, Calendar, Contacts, Session Work

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SMS_TEMPLATE_MASTER {
        numeric TemplateNumber PK
        string TemplateStatus
        string TemplateText
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    SMS_SCHOOL_CONTACT {
        numeric SchoolNumber FK
        string ContactType
        string ContactPhone
        string ContactName
    }
    AGE_LIMIT_OPTION {
        numeric OptionNumber PK
        numeric HouseholdAgeLimit
    }
    CLASS_LIST {
        numeric ClassNumber PK
        numeric SchoolNumber FK
    }
    CLASS_SCHEDULE {
        numeric ClassNumber FK
        date ScheduleStart
        date ScheduleEnd
        string MeetingDay
    }
    ONDEMAND_CLASS {
        numeric ClassNumber PK
        numeric SchoolNumber FK
        string ClassStatus
    }
    ONDEMAND_SESSION {
        numeric SessionNumber
        numeric OnDemandClassNumber FK
        string SessionStatus
        date SessionStart
        date SessionEnd
    }
    STUDENT_CLASS_REG {
        numeric StudentNumber
        numeric ClassNumber FK
        date EnrolStart
        date EnrolEnd
        numeric HouseholdNumber
    }
    CALENDAR {
        numeric Century
        numeric YearMonthDay PK
        string DayOfWeekLiteral
        string DayOfWeek
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_CONTACT {
        numeric StudentNumber FK
        string Handphone
        date BirthDate
    }
    HOUSEHOLD_CONTACT {
        numeric HouseholdNumber FK
        string Handphone
        string ContactType
    }
    BALANCE_OPTION {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SESSION_SEND_LOG {
        numeric RowKey
        string StudentName
        string Handphone
        numeric SchoolNumber
    }
    SESSION_MESSAGE_FILE {
        numeric RowKey
        string MessageSegment1
        string MessageSegment2
    }
    SESSION_WEEKDAY_AUDIT {
        string Weekday
    }
    SCHOOL_MASTER ||--o{ CLASS_LIST : "normal classes located at"
    SCHOOL_MASTER ||--o{ ONDEMAND_CLASS : "on-demand classes located at"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "contacts registered for"
    CLASS_LIST ||--o{ CLASS_SCHEDULE : "schedules per class"
    ONDEMAND_CLASS ||--o{ ONDEMAND_SESSION : "sessions per on-demand class"
    CLASS_LIST ||--o{ STUDENT_CLASS_REG : "enrolments in class"
    ONDEMAND_CLASS ||--o{ STUDENT_CLASS_REG : "enrolments in on-demand class"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_REG : "enrolled in"
    STUDENT_MASTER ||--o| STUDENT_CONTACT : "contact record for"
    STUDENT_CONTACT }o--o{ HOUSEHOLD_CONTACT : "younger students fall back to"
    CALENDAR ||--o{ CLASS_SCHEDULE : "weekday matched for"
    CALENDAR ||--|| SESSION_WEEKDAY_AUDIT : "weekday set collected from"
    SMS_TEMPLATE_MASTER ||--|| SESSION_MESSAGE_FILE : "frame assembled into"
    BALANCE_OPTION ||--o{ SESSION_SEND_LOG : "balance checked for"
    AGE_LIMIT_OPTION ||--o{ HOUSEHOLD_CONTACT : "age gate for fallback"
```

> **Rendering note:** the STUDENT_CLASS_REG rows for on-demand classes are the eligible
> on-demand sessions listed directly by the program (status 'W' or 'B', session start date
> within the period); no separate enrolment record is required for them. CALENDAR to
> CLASS_SCHEDULE is an application-level day-of-week membership test (the schedule's
> meeting day must be in the period's weekday set). AGE_LIMIT_OPTION to HOUSEHOLD_CONTACT
> is an application-level gate: the household fallback is only attempted for students
> whose age is below the option value. All relationships are application-enforced
> lookups, not database constraints.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 SMS Template Master (MKTSMT)

**Purpose:** Register of SMS message templates. Read-only; this module chains template
number 57 only. Provable fields: status (SMTSTS, must be 'A') and the template text
(SMTTXT, which pre-fills the single message field and supplies the contact-block
fragments).

> **Gap:** the MKTSMT file source is not staged. Full record layout: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (chain field) | Numeric | PK (inferred) | Hardcoded 57 in this module |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active), else no send |
| Template Text | SMTTXT | Character (long) | -- | Pre-fills the message field; supplies the contact-block fragments |

### 3.2 School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only; chained by the School Base to validate
the school and display the name.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | Validated as non-zero and present |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed next to the School Base field |

### 3.3 SMS School Contact (MKTSTE)

**Purpose:** Register of school SMS contacts, read positionally by school number. Only rows
with contact type 'S' are counted; exactly one auto-fills, otherwise SST862 searches.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | Position read from the school |
| Contact Type | STETYP | Character 1 | -- | Only 'S' rows counted |
| Contact Phone | STEPHN | Character 20 | -- | "Contact phone number not found" when blank |
| Contact Name | STENAM | Character 8 | -- | Becomes the "Name Appeared in SMS" |

### 3.4 System Options -- Household Age Limit (OPTIONS)

**Purpose:** System options file; this module chains option 8220 and takes the household
age limit from the control field at position 52 (CTLQNV). Read-only. If the record is
missing, the limit is treated as 0 (every student treated as an adult).

Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 8220 record is chained |
| Household Age Limit | CTLQNV (position 52) | Numeric (width inferred) | -- | Age on/after this uses the own handphone; below it uses the household fallback |

### 3.5 Class List (SGMCLSL2)

**Purpose:** Normal classes by school, positioned by school number. Each class's schedules
are then read from the class meeting schedule file.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SCLNUM | Numeric (inferred) | PK | Key of the schedule and enrolment reads |
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | The validated school |

Full layout: Unable to determine from source code.

### 3.6 Class Meeting Schedule (SGMCLJ / SGMCLJL1)

**Purpose:** Meeting schedules for a class, positioned by class number. A schedule is
eligible when it overlaps the period and its meeting day is in the period's weekday set.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (position key) | Numeric | K1 (inferred) | From the class list |
| Schedule Start Date | SCJSDT | Date (YMD 8) | -- | > period end or = schedule end -> schedule skipped |
| Schedule End Date | SCJEDT | Date (YMD 8) | -- | < period start -> schedule skipped |
| Meeting Day of Week | SCJDAY | Character (weekday name) | -- | Must be in the period's weekday set (WRKAUD chain) |

Full layout: Unable to determine from source code.

### 3.7 On-Demand Class List (SGMCLML1)

**Purpose:** On-demand classes keyed by class type 'D' and school, positioned accordingly.
Only active classes contribute.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SCMCLN | Numeric (inferred) | PK | Key of the session read |
| Class Type | (position key) | Character 1 | K1 (inferred) | 'D' |
| School Number | (position key) | Numeric 3,0 | K2 (inferred) | The validated school |
| Class Status | SCMSTS | Character 1 | -- | Must be 'A' (active) |

Full layout: Unable to determine from source code.

### 3.8 On-Demand Session (SSTMTFL1)

**Purpose:** Session records of an on-demand class, positioned by on-demand class number.
Eligible sessions are listed directly as subfile rows.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| On-Demand Class Number | (position key) | Numeric | K1 (inferred) | From the on-demand class list |
| Session Number | SFNUMB | Numeric (inferred) | -- | Carried to the subfile row as the row key |
| Session Status | SFLSTS | Character 1 | -- | 'W' or 'B' -> eligible |
| Session Start Date | SFLSDT | Date (YMD 8) | -- | Must fall within the period (active window check, 20072) |
| Session Start (display) | SCMSSD | Date (YMD 8) | -- | Shown on the row (converted DMY) |
| Session End (display) | SCMAED | Date (YMD 8) | -- | Shown on the row (converted DMY) |

Full layout: Unable to determine from source code.

### 3.9 Student-Class Registration (SSTMTML2)

**Purpose:** Per-class student enrolment records, positioned by class number. Drives the
subfile rows for normal classes.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (position key) | Numeric | K1 (inferred) | From the class list |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | -- | Name/phone lookup key; carried to the row |
| Class | SCLNUM | Numeric (inferred) | -- | Carried to the subfile (hidden) and to SGM663 |
| Enrolment Start | SSMCSD | Date (YMD 8) | -- | = enrolment end, or > period end -> skipped |
| Enrolment End | SSMCED | Date (YMD 8) | -- | Zero or >= period start = in period |
| Household Number | SSHHDN | Numeric (inferred) | -- | Key of the household contact fallback |

Full layout: Unable to determine from source code.

### 3.10 Calendar (INVCAL)

**Purpose:** Calendar file. Chained by (century + year-month-day) for the entered Date
From / Date To to supply the day-of-week literal shown next to each date, and scanned
forward over the period to collect the set of distinct weekday names (stored in WRKAUD).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Century | (chain field) | Numeric | K1 | From the DAT512 split of the date |
| Year-Month-Day | (chain field) | Numeric (YMD 8) | K2 | From the DAT512 split of the date |
| Day-of-Week Literal | DATLIT | Character | -- | Shown next to the entered date |
| Day of Week | DATDAY | Character | -- | Stored in the session weekday audit |

Full layout: Unable to determine from source code.

### 3.11 Student Master (SSTMSX)

**Purpose:** Student name lookup keyed by student number. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric 8,0 | PK (inferred) | From the enrolment record |
| Student Name | SSNAME | Character 25 (inferred) | -- | Displayed on the subfile row |

### 3.12 Student Contact (SSTMST)

**Purpose:** The student's personal handphone and birth date, keyed by student number.
Read-only. The birth date feeds the age computation (SST509) that decides own-phone versus
household fallback.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric 8,0 | PK (inferred) | From the enrolment record |
| Handphone | SSPAGR | Character 10 | -- | Validated for adults: not blank, +65 prefix, CHKMBL format |
| Birth Date | SSBDAT | Date (YMD 8) | -- | Zero -> age 0; otherwise SST509 computes the age |

### 3.13 Household Contact (SSTHHYL1)

**Purpose:** Logical household contact list, positioned by household number. Used for
students below the household age limit; the first contact with a valid phone is used.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Household Number | (position key) | Numeric | K1 (inferred) | From the student |
| Contact Phone | SHYHPN | Character 10 (inferred) | -- | Validated: +65 prefix, CHKMBL format |
| Contact Type | SHYTYP | Character 1 | -- | F -> Father, M -> Mother, G -> Guardian |

Full layout: Unable to determine from source code.

### 3.14 System Options / SMS Balance (OPTIONE)

**Purpose:** System options file; this module reads the record for option 0183 and takes
the school SMS balance from the control field at position 103 (CTLQNV). Read-only. If the
record is missing the balance is treated as 0.

Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Selectable student count must not exceed it |

### 3.15 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Row 1 header |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 3.16 Session Work Files (WRKLBL/WRKLBLL1, WRKFIL, WRKAUD)

**Purpose:** Multi-member work files prepared by the controller (member name from MBRGET;
members created by ADDMBR / ADDLFMBR; overridden with SHARE(*YES); zeroed with ZAPMBR on
exit).

| Business Entity | Physical File | Provable Fields | Notes |
|---|---|---|---|
| Session Send Log | WRKLBL (logical WRKLBLL1) | Row key (WSNUMB), student name (WSNAME = YSNAME), handphone (WSADD1 = YSPAGR), school (WSPOST = YTRNUM, WTRNUM = YTRNUM) | One record per selected student; dedupe by row key via WRKLBLL1 chain |
| Session Message File | WRKFIL | Row key (WFKYF1 = YSNUMB), first message segment (WFDAF1 = WMHTX1, the user text), second message segment (WFDAF2 = MSGTX2, the contact block) | One record per selected student |
| Session Weekday Audit | WRKAUD | Weekday name (WRKCEN) | Distinct weekdays of the period; cleared and re-loaded on each valid date pair |

> **Gap:** the work-file definitions are not staged: Unable to determine from source code.
> Only the fields assigned by SST571 are listed.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Master | Class List | TBLSTR -> SGMCLSL2 | One-to-many (app-level) | Confirmed | Normal classes are positioned by the validated school number. |
| R-002 | Class List | Class Meeting Schedule | SGMCLSL2 -> SGMCLJ | One-to-many (app-level) | Confirmed | Schedules are positioned by class number; period-overlap and weekday-membership filtering is in the program. |
| R-003 | School Master | On-Demand Class List | TBLSTR -> SGMCLML1 | One-to-many (app-level) | Confirmed | On-demand classes are positioned by class type 'D' + school; only status 'A' classes contribute. |
| R-004 | On-Demand Class List | On-Demand Session | SGMCLML1 -> SSTMTFL1 | One-to-many (app-level) | Confirmed | Sessions are positioned by on-demand class number; status 'W' or 'B' are eligible and the session start date must fall within the period (active window check, 20072). |
| R-005 | Class List | Student-Class Registration | SGMCLSL2 -> SSTMTML2 | One-to-many (app-level) | Confirmed | Enrolments are positioned by class number; period-overlap filtering is in the program (inactive enrolments included when they overlap the period). |
| R-006 | Calendar | Class Meeting Schedule | INVCAL -> SGMCLJ | Many-to-many (app-level set) | Confirmed | The schedule's meeting day must be in the set of weekdays that occur in the period (collected in WRKAUD from the INVCAL scan). |
| R-007 | Calendar | Session Weekday Audit | INVCAL -> WRKAUD | Many-to-one (app-level) | Confirmed | The INVCAL scan over the period writes one WRKAUD record per distinct weekday found. |
| R-008 | School Master | SMS School Contact | TBLSTR -> MKTSTE | One-to-many (app-level) | Confirmed | School-type ('S') contact rows are read for the school; exactly one auto-fills, otherwise SST862 searches. |
| R-009 | Student Master | Student-Class Registration | SSTMSX -> SSTMTML2 | One-to-many (app-level) | Confirmed | The student name is looked up per enrolment. |
| R-010 | Student Master | Student Contact | SSTMSX -> SSTMST | One-to-zero/one (app-level) | Confirmed | The personal handphone and birth date are looked up per student. |
| R-011 | Student Contact | Household Contact | SSTMST -> SSTHHYL1 | One-to-many fallback (app-level) | Confirmed | For students below the household age limit, household contacts are read by household number; the first valid one is used (labelled Father/Mother/Guardian). |
| R-012 | SMS Template Master | Session Message File | MKTSMT -> WRKFIL | Application-level assembly | Confirmed | The template pre-fills the message field; the user text plus the contact block are written per recipient message record. |
| R-013 | Student-Class Registration | Session Send Log | SSTMTML2 -> WRKLBL | One-to-zero/one (app-level) | Confirmed | A selected student writes one send-log record; duplicate row keys are skipped via the WRKLBLL1 chain. |
| R-014 | System Options (Balance) | Session Send Log | OPTIONE -> WRKLBL | Application-level check | Confirmed | The balance (option 0183) must cover the selectable student count before the selection screen is accepted. |
| R-015 | System Control | (all screens) | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | Header/footer read at startup. No writes. |
| R-016 | System Options (Age Limit) | Household Contact | OPTIONS -> SSTHHYL1 | Application-level gate | Confirmed | The household fallback is attempted only when the student's computed age (SST509) is below the option value (option 8220); with a missing record the limit is 0 and the fallback is never reached. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-heavy, session-write module | All master files are read-only; the only writes are to the per-session WRKLBL/WRKFIL/WRKAUD members. |
| Work files are transient | The controller creates members per session, overrides the files to them, and zeroes them at the end. |
| Dedupe on row key | Before writing, the module chains the WRKLBLL1 logical by the row key (student number; session number for on-demand rows) to avoid duplicate send-log/message records. |
| Template is a fixed number | Template 57 is hardcoded; the message frame cannot be varied from this screen. |
| Future-only date period | The Date From must be on/after the system date; the period drives the weekday-set collection, the class schedule filtering, and the enrolment inclusion window. |
| Weekday-set gate for normal classes | Normal-class students are listed only when the class has a schedule that overlaps the period AND meets on a weekday occurring in the period (WRKAUD). |
| On-demand session window active | Unlike the backdatable sibling module, the on-demand session start-date window check (20072) is active here. |
| Age-gated two-level phone resolution | Own handphone for students at/above the household age limit; household contacts (by household number) for younger students, with the contact role displayed. |
| Household master retired | The *STHHD F-spec is disabled (15122); the SSTHHYL1 logical read replaced the direct household chain. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Most file definitions not staged | SGMCLSL2, SGMCLJ, SGMCLML1, SSTMTFL1, SSTMTML2, INVCAL, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, TBLSTR, OPTIONS, OPTIONE layouts are absent from staging; only the fields this module touches are known. | Migration risk -- files must be recovered or rebuilt from the live system |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL/WRKAUD layouts are absent; the send-log consumer is not staged either. | The audit/send-log chain cannot be re-implemented from staging alone |
| SMS sender not staged | SST951 (dispatcher), SST862 (contact search), CHKMBL (format check), and SST509 (age computation) are not in staging. | The SMS pipeline must be recovered or rebuilt |
| Age-limit option semantics | The business meaning and units of the OPTIONS 8220 value are Unable to determine from source code; a missing record means a limit of 0. | Phone-resolution behaviour may be misconfigured if the option is missing |
| No database-level referential integrity | R-001 to R-016 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10, DAT507, DAT512, SGM525, DAT506 are external shared programs; the INVCAL scan is an application-level calendar. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: classes, schedules, enrolments, calendar, contacts, session work (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST571 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.0 (S600) | December 2026 | Copied+adapted from S590 set (same program SST571 under two S Nos); S-No metadata updated |

---

*End of SST571 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: MENUCTL.pf*
*SGMCLSL2 / SGMCLJ / SGMCLML1 / SSTMTFL1 / SSTMTML2 / INVCAL / SSTMSX / SSTMST /
SSTHHYL1 / MKTSMT / MKTSTE / TBLSTR / OPTIONS / OPTIONE / WRK* layouts partially
inferred from SST571.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*

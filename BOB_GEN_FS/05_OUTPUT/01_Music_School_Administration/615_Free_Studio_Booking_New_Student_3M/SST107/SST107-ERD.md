# Free Studio Booking-New Student-3M
## Entity Relationship Diagram (Business View)

> Module: S615 -- Music School Administration
> Called program: SST107CL (CL controller) / SST107 (OPM RPG)
> Source basis: staged source only (SST107CL.CLP, SST107.RPG, SST107FM.DSPF)
> Standard: Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md)
> Generated: 2026-12-20 (v1.0 restored after the takeover v2.0 misread the
> sequence-area change markers as comment markers; the age-based household
> routing is ACTIVE in the source)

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

| # | Entity (business term) | Source file(s) | Role in this module |
|---|---|---|---|
| 1 | CLASS_MASTER | SGMCLS | The class being texted; existence, school, course unit, actual dates |
| 2 | CLASS_SCHEDULE | SGMCLJ | Schedules of the class; the one covering today supplies day/time and teacher |
| 3 | CLASS_SCHEDULE_LOOKUP | SGMCLJL1 | Fallback lookup for the class teacher when no schedule covers today |
| 4 | COURSE_UNIT | SGMCCU | Course unit of the class (display) |
| 5 | TEACHER_MASTER | STCMSX | Teacher contact name for the schedule (display + batch list record) |
| 6 | STUDENT_MASTER | SSTMSX | Student full name (list display) |
| 7 | STUDENT_DETAIL | SSTMST | Student name used in the message, date of birth, own mobile, household number |
| 8 | STUDENT_CLASS_ENROLMENT | SSTMTML2 | Per-class enrolment records; determines who is listed |
| 9 | HOUSEHOLD_PHONE | SSTHHYL1 | Parent/guardian phone numbers and contact type (F/M/G) |
| 10 | SMS_TEMPLATE | MKTSMT | Fixed template 56 (wording, status) |
| 11 | SCHOOL_CONTACT | MKTSTE | School SMS contacts (type "S"): phone and store name |
| 12 | SCHOOL_MASTER | TBLSTR | School name for the list screen header |
| 13 | SCHOOL_USER_AUTHORITY | SCHUAL | User's authority level at the default school |
| 14 | SCHOOL_PROGRAM_AUTHORITY | SCHPAL | Program-specific authority level for SST107 (per school) |
| 15 | SYSTEM_OPTION | OPTIONE, OPTIONS | SMS balance quantity; household age limit |
| 16 | MENU_CONTROL | MENUCTL | User menu control record (control values at start) |
| 17 | SMS_BATCH_LIST | WRKLBL, logical WRKLBLL1 | Session work file: one row per selected student |
| 18 | SMS_BATCH_TEXT | WRKFIL | Session work file: per-student message, keyed by student number |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

```mermaid
erDiagram
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedules"
    CLASS_MASTER }o--|| SCHOOL_MASTER : "belongs to school"
    CLASS_MASTER }o--|| COURSE_UNIT : "offers course unit"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by teacher"
    CLASS_SCHEDULE_LOOKUP }o--|| CLASS_MASTER : "teacher fallback by class"
    STUDENT_CLASS_ENROLMENT }o--|| CLASS_MASTER : "enrolment in class"
    STUDENT_CLASS_ENROLMENT }o--|| STUDENT_DETAIL : "covers student"
    STUDENT_DETAIL }o--|| STUDENT_MASTER : "detail of student"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones by household no"
    SCHOOL_CONTACT }o--|| SCHOOL_MASTER : "SMS contact of school"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "template wording per student"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "one row per student no"
    SCHOOL_USER_AUTHORITY }o--|| SCHOOL_MASTER : "authorised school"
    SCHOOL_PROGRAM_AUTHORITY }o--|| SCHOOL_MASTER : "program level per school"

    CLASS_MASTER {
        number class_number "class number, key"
        number school "class school"
        number course_unit "course unit no"
        date actual_commence "actual commence date, windowed"
        date actual_end "actual end date, display"
    }
    CLASS_SCHEDULE {
        number class_number "class no, key"
        date schedule_start "schedule start"
        date schedule_end "schedule end"
        number start_time "start time"
        number end_time "end time"
        char day "day of week"
        number teacher "teacher no"
    }
    STUDENT_DETAIL {
        number student_no "student no, key"
        char name "name used in message"
        date birth_date "date of birth, age source"
        char mobile "own mobile, plus 65 check"
        number household_no "household no"
    }
    STUDENT_CLASS_ENROLMENT {
        number class_number "class no, key part 1"
        number student_no "student no, key part 2"
        date enrolment_start "start date, must be on or before today"
        date enrolment_end "end date, must be unset"
    }
    HOUSEHOLD_PHONE {
        number household_no "household no, key part 1"
        char phone "phone, plus 65 check"
        char contact_type "F father, M mother, G guardian"
    }
    SMS_TEMPLATE {
        number template_no "template no, key, fixed at 56"
        char status "must be A active"
        char text "wording with placeholders"
    }
    SCHOOL_CONTACT {
        number school "school no, key part 1"
        char contact_type "S for SMS contact"
        char phone "contact phone"
        char store_name "name appeared in SMS"
    }
    SMS_BATCH_LIST {
        number student_no "student no"
        char name "student name"
        char phone "phone to use"
        number class_no "class no"
        number school_no "school no"
        char teacher_contact "teacher contact name"
        number start_time "schedule start time"
        number end_time "schedule end time"
    }
    SMS_BATCH_TEXT {
        number student_no "student no, key"
        char message_part1 "template with student name inserted"
        char message_part2 "message with school and phone"
    }
```

## 3. Entity Definitions

- CLASS_MASTER (SGMCLS): key class number; class school, course unit number,
  actual commence/end dates. Existence (error 03), school (contact +
  cross-school) and commence date (errors 13/14) are enforced.
- CLASS_SCHEDULE (SGMCLJ, lookup SGMCLJL1): key class number, multiple rows.
  The row whose start/end dates straddle today supplies day, times and
  teacher; otherwise SGMCLJL1 is chained for the class teacher. Day
  translated via TBLF04 ('SZDAYC' table).
- COURSE_UNIT (SGMCCU): key course unit number; number + description
  displayed.
- TEACHER_MASTER (STCMSX): key teacher number; contact name for display and
  the batch list record.
- STUDENT_MASTER (SSTMSX): key student number; full name for the list
  column.
- STUDENT_DETAIL (SSTMST): key student number; name inserted into the message
  and batch list record (change 03015), date of birth (age), own mobile,
  household number.
- STUDENT_CLASS_ENROLMENT (SSTMTML2): key class + student; sequential read by
  class; inclusion: end date unset, start <> end, start not after today
  (change 25085).
- HOUSEHOLD_PHONE (SSTHHYL1): key household number; first valid "+65" number
  used; type F/M/G mapped to Father/Mother/Guardian. Older household master
  (STHHD) reference commented out (change 07122).
- SMS_TEMPLATE (MKTSMT): key template number (fixed 56); status must be "A";
  placeholders: name 6-49, store name 87-94, phone 104-111.
- SCHOOL_CONTACT (MKTSTE): key school; type "S" records; last type-"S" read
  wins; count <> 1 triggers SST862 pick.
- SCHOOL_MASTER (TBLSTR): key school number; school name for the header.
- SCHOOL_USER_AUTHORITY (SCHUAL): key user + default school; user level (0 if
  absent).
- SCHOOL_PROGRAM_AUTHORITY (SCHPAL): keyed by program name 'SST107'; program-
  specific level (0 if absent).
- SYSTEM_OPTION (OPTIONE, OPTIONS): OPTIONE supplies the SMS balance (0 if
  absent); OPTIONS supplies the household age limit (0 disables routing).
- MENU_CONTROL (MENUCTL): user control record chained at start-up.
- SMS_BATCH_LIST (WRKLBL, logical WRKLBLL1): session file, one row per
  selected student (student no, name, phone, class, school, teacher contact,
  schedule times); private member per session; leftovers cleared; removed at
  end.
- SMS_BATCH_TEXT (WRKFIL): session file keyed by student number; message part
  1 (template with name inserted) and message part 2 (school name + phone
  text); consumed by SST895 after acceptance.

## 4. Relationship Descriptions

1. CLASS_MASTER 1 -- many CLASS_SCHEDULE (row covering today is used).
2. CLASS_SCHEDULE many -- 1 TEACHER_MASTER.
3. CLASS_MASTER many -- 1 SCHOOL_MASTER (drives contact + cross-school).
4. CLASS_MASTER many -- 1 COURSE_UNIT.
5. STUDENT_CLASS_ENROLMENT many -- 1 CLASS_MASTER (list read by class).
6. STUDENT_CLASS_ENROLMENT many -- 1 STUDENT_DETAIL.
7. STUDENT_DETAIL 1 -- many HOUSEHOLD_PHONE (first valid "+65" used for young
   or number-less students).
8. SCHOOL_CONTACT many -- 1 SCHOOL_MASTER (type "S" only).
9. SMS_TEMPLATE 1 -- many SMS_BATCH_TEXT (template 56 supplies every message).
10. SMS_BATCH_LIST 1 -- 1 SMS_BATCH_TEXT (aligned by student number).
11. SCHOOL_USER_AUTHORITY / SCHOOL_PROGRAM_AUTHORITY: both keyed to the school
    context; together gate the commence-date window.

## 5. Key Design Notes

- The two session work files are the module's output contract: the controller
  creates a private member per session, the main program fills it on
  acceptance, and SST895 (not staged) consumes it while the overrides are in
  effect.
- The "new student, first 3 months" window is enforced via the class actual
  commence date (previous month) for lower-authority users; the enrolment-level
  rule adds "still enrolled and already started".
- Recipient resolution cascade: own valid mobile -> (age below limit or own
  invalid/missing) household valid mobile -> not selectable.
- The message is one template with positional placeholders; per-student
  variation is only the inserted name.
- The SMS balance is checked against the count of selectable (not selected)
  students, so an over-balance class is blocked before selection.

## 6. Known Gaps and Migration Notes

- Physical file DDS definitions (except SST107FM) are not staged; field
  layouts beyond what the source uses are Unable to determine from source
  code.
- SST895, SST862 and CHKMBL are not staged; their behaviour is Unable to
  determine from source code.
- The household age limit and SMS balance sit in generic option-file quantity
  fields; migration should give them named configuration entries.
- The commented-out household master (STHHD) reference should be dropped in
  migration; the active source is SSTHHYL1.
- Leftover error message 12 should be removed.

## 7. Diagram File Index

| Diagram | Format | Location |
|---|---|---|
| Figure 4 -- Entity Relationship Diagram | mermaid erDiagram (placeholder, not rendered) | Section 2 of this file; embedded as section 9A of the Complete Functional Specification |

No image files are rendered in this batch (md-only build per S601-S765 rules).

## 8. Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | 2026-12-20 | Initial build from staged source (SST107CL.CLP, SST107.RPG, SST107FM.DSPF) |
| 1.0r | 2026-12-20 | Restored after the takeover v2.0 misread sequence-area change markers as comment markers (age routing is active) |

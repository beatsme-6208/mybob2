# Teacher Class Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Class Enquiry (STC571CL / STC571)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCMST, SGMCLS, SGMCLJ, SGMCCU, KSCKLD, WRKREG, MENUCTL, TBLFLD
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
| Teacher | STCMST | Teacher Number | Validated and named per search |
| Class | SGMCLS | Class Number | Class master data per row |
| Class Schedule | SGMCLJ | Teacher + Class + Schedule Start + Schedule End | Teacher-keyed read (JL2) and class-keyed lookup (JL1) |
| Course Unit | SGMCCU | Course Unit Number | Unit short name per row; short-name lookup (SGMCCUL1) |
| Kiosk Class Booking | KSCKLD | Class + Status 'A' | Kiosk count subtracted from reserved size |
| Table Default | TBLFLD | Table Name + Value | Default class status and day-code default |
| Class Schedule Work Row | WRKREG | Per-run member | Staging of matched rows before display |
| Menu Control | MENUCTL | Control Number | Start-up screen control values |

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ CLASS_SCHEDULE : "is scheduled for"
    CLASS ||--o{ CLASS_SCHEDULE : "has occurrences"
    COURSE_UNIT ||--o{ CLASS : "groups"
    CLASS ||--o| KIOSK_BOOKING : "may have"
    CLASS_SCHEDULE ||--o| CLASS_SCHEDULE_WORK : "staged as"
    TABLE_DEFAULT ||--o| TEACHER : "default status seed"

    TEACHER {
        integer TeacherNumber PK
        string FirstName
        string LastName
        string OtherName
    }
    CLASS {
        integer ClassNumber PK
        integer SchoolNumber
        integer CourseUnitNumber FK
        date ActualStartDate
        integer MaxSize
        integer CurrentSize
        integer ReservedSize
        string ClassStatus
    }
    CLASS_SCHEDULE {
        integer TeacherNumber PK
        integer ClassNumber PK
        date ScheduleStartDate PK
        date ScheduleEndDate PK
        string DayCode
        time ScheduleStartTime
        time ScheduleEndTime
        integer StudioNumber
    }
    COURSE_UNIT {
        integer CourseUnitNumber PK
        string UnitShortName
        string UnitDescription
    }
    KIOSK_BOOKING {
        integer ClassNumber PK
        string BookingStatus PK
        integer BookingCount
    }
    CLASS_SCHEDULE_WORK {
        integer SchoolNumber
        integer ClassNumber
        string UnitShortNameSlot
        date ClassStartDate
        date ScheduleStartDateSlot
        string DayCode
        time ScheduleStartTime
        time ScheduleEndTime
        integer StudioNumber
        integer MaxSize
        integer CurrentSize
        integer ReservedSize
        string MatchedFlag
    }
    TABLE_DEFAULT {
        string TableName PK
        string TableValue PK
        string Description
    }
```

## 3. Entity Definitions

### TEACHER (STCMST)

The teacher master. Chained on every search to validate the teacher number;
its name fields (first/last/other) feed the name assembly that is displayed
beside the teacher-number field.

### CLASS (SGMCLS)

The class master. Chained for every candidate schedule row; a row without a
class master record is skipped. Supplies school number, course unit number,
actual start date, maximum size, current enrolment, reserved size and class
status used by the status filter.

### CLASS_SCHEDULE (SGMCLJ, via SGMCLJL2 and SGMCLJL1)

The class-schedule join. SGMCLJL2 is keyed teacher-first (Teacher, Class,
Schedule Start, Schedule End) and drives the forward read for the entered
teacher. SGMCLJL1 is keyed class-first (Class, Schedule End desc, Schedule
Start desc) and provides the class-keyed schedule-detail lookup; the schedule
dates used by that lookup are carried in the shared record area from the
teacher-keyed read. One schedule row is kept per class (the first that passes
all filters).

### COURSE_UNIT (SGMCCU, via SGMCCUL1)

The course-unit master. SGMCCUL1 is keyed by unit short name for the Cmd 03
search resolution and the course-unit filter; the unit number drives the
SGMCCU chain that supplies the row's unit short name.

### KIOSK_BOOKING (KSCKLD, via KSCKLDL1)

Kiosk class bookings, keyed by class and status. The module chains on class
number with status 'A'; the booking count is shown in the KIOSK column and
subtracted from the reserved size (net reservation).

### TABLE_DEFAULT (TBLFLD, via TBLFLDL1)

Table defaults. The SZSTSF default seeds the class-status field at start-up;
TBLF03/TBLF04 provide the SZDAYC day-code default and validate day codes and
class statuses against SZDAYC/SCLSTS.

### CLASS_SCHEDULE_WORK (WRKREG, per-run member, via WRKREGL1)

The shared attendance work file, repurposed as a staging area: the controller
creates a unique member per run, LDSFLE deletes any existing rows, writes each
matched class row (flagged with class type 'G'), then reads the member back to
fill the subfile. Field reuse: the unit short name travels in the field
captioned "Telephone Number", the schedule start date in the field captioned
"Printing Date". The member is deleted after the run.

### MENU_CONTROL (MENUCTL)

Chain-read once at start-up for the screen control values referenced by the
display file.

## 4. Relationship Descriptions

- **TEACHER to CLASS_SCHEDULE (1:N):** a teacher appears on many schedule
  rows; the module reads exactly the rows of the entered teacher (forward read
  from the teacher's position on SGMCLJL2).
- **CLASS to CLASS_SCHEDULE (1:N):** a class has many schedule occurrences;
  the list keeps at most one occurrence per class (the first passing row).
- **COURSE_UNIT to CLASS (1:N):** a class belongs to one course unit; the
  course-unit filter and the Cmd 03 short-name resolution both key on the unit.
- **CLASS to KIOSK_BOOKING (1:0..1 for status 'A'):** the kiosk booking for
  status 'A' adjusts the reserved size downward.
- **CLASS_SCHEDULE to CLASS_SCHEDULE_WORK (1:1 per matched class):** each
  matched schedule row is staged once as a work row, then rendered once as a
  subfile row.
- **TABLE_DEFAULT to TEACHER (seed):** the SZSTSF default seeds the status
  filter, not the teacher record.

## 5. Key Design Notes

1. **Two access paths, one physical file.** SGMCLJL2 (teacher-first) and
   SGMCLJL1 (class-first) are logicals over SGMCLJ; the module reads the
   former to find candidate rows and the latter to fetch schedule detail.
2. **Work-file staging.** Rows are staged in WRKREG before display; this
   decouples the filter/search pass from the screen render and isolates
   concurrent users by member.
3. **Net reserved size.** The reserved column is a computed display value
   (reserved minus kiosk 'A' bookings), not a stored value.
4. **Display conversions.** All dates shown on the subfile are converted from
   internal YYYYMMDD to DDMMYYYY at render time.

## 6. Known Gaps and Migration Notes

- SST508 (name assembly) is a 155-byte stub; the assembled name format is
  assumed from the parameter layout (first/last/other).
- The JL1 class-keyed lookup relies on record-area carry-over of the schedule
  dates; exact key-match semantics are Unable to determine from source code.
- WRKREG field captions are stale for this module (see Entity Definitions).
- STC565 (hand-off caller) and SST605 ('S' selection callee) are Not found;
  no entities are affected beyond their call interfaces.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD from staged sources (Business View v2 -- menu-name title, ASCII only, business-term entities). |
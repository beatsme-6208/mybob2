# Student Leave Application Entry
## Entity Relationship Diagram

**Module:** Student Leave Application Entry
**Primary Program:** SST205
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    STUDENT_LEAVE_DETAIL {
        string ApplicationNumber PK
        string LeaveType
        string StudentNumber FK
        string SchoolNumber FK
        string ClassNumber FK
        string CourseUnitNumber FK
        string LessonDay
        date LeaveDate
        string TeacherNumber FK
        number ClassStartTime
        number ClassEndTime
        number ClassHours
        string Remarks
        string Status
        number CreatedBy
        date CreatedDate
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolNumber
        string Status
    }
    CLASS_MASTER {
        string ClassNumber PK
        string CourseUnitCode
        string SchoolNumber
    }
    CLASS_SCHEDULE {
        string ClassNumber PK
        string DayOfWeek
        number StartTime
        number EndTime
        string TeacherNumber
    }
    COURSE_UNIT {
        string CourseUnitNumber PK
        string CourseShortName
        string CourseDescription
        number LessonsPerEnrolment
    }
    STUDENT_ENROLLMENT {
        string StudentNumber PK
        string ClassNumber FK
        date EnrollmentStart
        date EnrollmentEnd
    }
    CALENDAR {
        date CalendarDate PK
        string DayCode
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string Description
    }

    STUDENT_LEAVE_DETAIL }o--|| STUDENT_MASTER : "applies to student"
    STUDENT_LEAVE_DETAIL }o--|| CLASS_MASTER : "for class"
    STUDENT_LEAVE_DETAIL }o--|| COURSE_UNIT : "for course unit"
    STUDENT_MASTER ||--o{ STUDENT_ENROLLMENT : "has enrollments"
    STUDENT_ENROLLMENT }o--|| CLASS_MASTER : "in class"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has schedule"
    CALENDAR ||--o{ STUDENT_LEAVE_DETAIL : "confirms lesson day"
    LEAVE_TYPE ||--o{ STUDENT_LEAVE_DETAIL : "defines type"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail | SSTLVD (via SSTLVDL1, SSTLVDL4) | Write / Read | Core leave application record. Written with status 'W' on creation |
| Student Master | SSTMST / SSTMSX | Read | Validates student existence and name |
| Class Master | SGMCLS | Read | Class record for selected enrollment |
| Class Schedule | SGMCLJ | Read | Day-of-week and time for class. Matched to leave date day |
| Course Unit | SGMCCU / SGMCCA | Read | Course unit description and lessons per enrolment |
| Student Enrollment | SSTMTML4 | Read | Verifies student is active on the leave date |
| Calendar | INVCAL | Read | Maps leave date to its day code |
| Leave Type | STCLVT | Read | Provides description for leave type code (default 'MC') |
| Options | OPTIONS | Read | Back-date limit (key 8318) |
| Screen Control | MENUCTL | Read | Screen header |
| User Profile | MENUPRF | Read | User ID resolution |
| School-User Allocation | SCHUALL1 | Read | User school number |

---

## Key Relationships

| Relationship | Description |
|---|---|
| Leave Detail to Student Master | Each leave application belongs to one student |
| Leave Detail to Class Master | Each leave is linked to one class |
| Student Enrollment confirms eligibility | Student must be enrolled and active on the leave date |
| Calendar provides day code | Leave date looked up in calendar to confirm it is a lesson day |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Status 'W' on creation | New leave records always created with status 'W' (Waiting for approval) |
| Application number auto-incremented | WRTLVD reads last SSTLVD record and increments application number by 1 |
| Back-date limit from OPTIONS key 8318 | Maximum days allowed for back-dating a new leave application |
| ERR 05 commented out | The rule "leave date must be >= 1/1/2026" is present in source but commented out |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

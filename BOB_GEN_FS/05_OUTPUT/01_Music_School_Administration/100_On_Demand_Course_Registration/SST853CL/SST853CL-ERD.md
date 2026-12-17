# On Demand Course Registration
## Entity Relationship Diagram

**Module:** On Demand Course Registration
**Primary Program:** SST853CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    ON_DEMAND_CLASS {
        string ClassNumber PK
        string CourseUnitNumber FK
        string SchoolNumber FK
        date StartDate
        date EndDate
        number LessonCount
        string Status
        string ClassType
        number CreatedBy
        date CreatedDate
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolNumber
        date QuitDate
    }
    WORK_FILE_ENROLMENT {
        string MemberKey PK
        string StudentNumber FK
        string ClassNumber FK
        string SchoolNumber FK
        date StartDate
        string EnrolType
        string ProcessStatus
    }
    COURSE_UNIT {
        string CourseUnitNumber PK
        string CourseShortName
        string CourseCode
        string CourseType
        number LessonsPerEnrolment
        number ValidityPeriod
    }
    COURSE_UNIT_FEE {
        string CourseUnitNumber PK
        string SchoolNumber PK
        date EffectiveDateFrom PK
        number FeeAmount
    }
    STUDENT_LOCK {
        string StudentNumber PK
        string LockProgram
        number LockSequence
        string TerminalID
    }
    MEMBER_LOCK {
        string MemberNumber PK
        string LockProgram
        string TerminalID
    }
    STORE_REFERENCE {
        string StoreNumber PK
        string StoreName
    }

    ON_DEMAND_CLASS }o--|| COURSE_UNIT : "for course unit"
    ON_DEMAND_CLASS }o--|| STORE_REFERENCE : "at school"
    WORK_FILE_ENROLMENT }o--|| STUDENT_MASTER : "enrols student"
    WORK_FILE_ENROLMENT }o--|| ON_DEMAND_CLASS : "in class"
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fees"
    STUDENT_MASTER ||--o| STUDENT_LOCK : "locked during registration"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| On Demand Class | SGMCLM | Write / Update | Class master record. Created status 'W', updated to 'A' after invoice |
| Student Master | SSTMST | Update | Validated on registration; quit date cleared if student rejoins |
| Work File Enrolment | WRKSST | Write / Delete | Per-session work record; processed by SEN501JQ background job |
| Course Unit | SGMCCUL1 / SGMCCT | Read | Validated course unit and course code |
| Course Unit Extension | SGMCUE | Read | Lessons per enrolment and validity period |
| Course Unit Fee | SGMCUF | Read | Fee applicable to school and effective date |
| Student Lock | SSTLCK | Write / Delete | Prevents concurrent registration for same student |
| Member Lock | ECMLCK | Write / Delete | Prevents concurrent processing of same member |
| Member Profile | ECMMBR | Read | E-commerce member profile |
| Customer ID | MKTCIDL1 | Read | Maps student to member profile |
| Store Reference | TBLSTR | Read | School name resolution |
| Options | OPTIONS | Read | Receipt sequence for locking (key 8241) |
| School-User Allocation | SCHUALL1 | Read | User + school mapping |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Key Relationships

| Relationship | Description |
|---|---|
| Class to Course Unit | Each On Demand class is for one course unit of type 'D' |
| Work File to Student and Class | Enrolment work record links student to new class for background processing |
| Student Lock prevents concurrency | SSTLCK and ECMLCK ensure only one registration at a time per student/member |

---

## Critical Findings

| Finding | Detail |
|---|---|
| MBRGET/ADDMBR/ZAPMBR not confirmed | These session management programs used in CLP; library unknown |
| Background job SEN501JQ | Actual enrolment processing deferred to background batch |
| Loop for multiple registrations | CLP SCREEN1 loop allows multiple students without restarting |
| Student rejoin handling | UPSMST clears quit date and calls ECM615CL for profile reactivation |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

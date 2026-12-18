# Teacher Leave Application By Day
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Leave Application By Day (STC772CL / STC772)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCMST, STCLVT, STCMLH, STCMLD, STCETL, STCAPL, STCAPLL1, STCREL, SGMCLS, SGMCLJ (+ L1/L2), SGMCCU, SGMCCA, SGMCLD (via SGMCLDL1), SSTMTML2, INVCAL, OPTIONS, MENUPRF, MENUCTL, WRKTML (+ WRKTMLL1), WRKREG (+ WRKREGL1/L5)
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

STC772 is a single program that reads eight reference/schedule files, writes
three transactional files, and maintains one entitlement balance. The central
transactional entities are Leave Application (STCAPL) and Leave Application
Detail (STCREL), both written at acceptance.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Teacher | STCMST | Teacher Number | Existence + quit-date check; name (read) |
| Leave Type | STCLVT | Leave Type (2A) | Existence / active / day-unit checks; description (read) |
| Monthly Leave Approval | STCMLH | Teacher + Leave Type (+ period) | HR-approved monthly periods; must exist and cover the leave with status 'A' (read) |
| Leave Date Pay Override | STCMLD | Teacher + Leave Type + Year-Month | Per-day deduct / relief-pay flags (read) |
| Leave Entitlement | STCETL | Teacher + Leave Type + Start Year-Month | Period coverage + available balance; **updated at acceptance** |
| Leave Application | STCAPL | Application Number | Next-number allocation; overlap scan; **written at acceptance** |
| Leave Application Index | STCAPLL1 | Teacher (+ leave type) | Scan of the teacher's existing applications |
| Leave Application Detail | STCREL | Application Number + Sequence | **One row per affected class day, written at acceptance** |
| Class | SGMCLS | Class Number | Class dates (skip classes outside the leave); lesson peak (read) |
| Class Schedule | SGMCLJ (L1 by class, L2 by teacher) | Class / Teacher | Scheduled teaching day, times, student counts (read) |
| Course Unit | SGMCCU | Course Unit Number | Course name, branch (read) |
| Course Attribute | SGMCCA | Course Unit Number | Lesson count per course, default 4 (read) |
| Class Holiday | SGMCLD (via SGMCLDL1) | Holiday period + type | Public ('P') / school ('C') holidays (read) |
| Student Enrolment Period | SSTMTML2 | Class Number | Students enrolled on a date (read) |
| School Calendar | INVCAL | Century + Date (week) | Weekday of each day in the leave period (read) |
| System Option | OPTIONS | Item 8306 | "DayForward" latest-allowed-date offset (read) |
| User Preference | MENUPRF | User ID | Numeric user number for stamps (read) |
| System Control | MENUCTL | positional (key 1) | Screen header text (read) |
| Session Leave Calendar | WRKTML (+ WRKTMLL1) | member-qualified per session | Day-by-day calendar of the leave period (written by CRTTML) |
| Session Class-Day Register | WRKREG (+ WRKREGL1, WRKREGL5) | member-qualified per session | Affected class days; feeds the subfile and the detail writes |

---

## 2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

### Figure 4 -- Leave Application Core Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER {
        number TeacherNumber PK
        string TeacherName
        number QuitDate
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
        char Status
        char UnitOfMeasure
    }
    MONTHLY_LEAVE_APPROVAL {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFrom
        number PeriodTo
        char ApprovalStatus
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM PK
        number Balance
        number Adjustment
        number Pending
        number UsedUp
    }
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        char Status
        number DaysApplied
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        number Sequence PK
        number ClassNumber
        number LessonDate
        char DetailStatus
        char DeductPayFlag
        char ReliefPayFlag
    }
    TEACHER ||--o{ MONTHLY_LEAVE_APPROVAL : "has HR approved periods"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ MONTHLY_LEAVE_APPROVAL : "classifies"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
```

### Figure 4b -- Schedule and Impact-Calculation Relationships

> **Figure 4b -- ERD**
> Rendered image (to be created separately): `diagrams/fig4b_erd_schedule.jpg`

```mermaid
erDiagram
    CLASS {
        number ClassNumber PK
        number ClassStartDate
        number ClassEndDate
    }
    CLASS_SCHEDULE {
        number ClassNumber FK
        number TeacherNumber FK
        string TeachingDayOfWeek
        number ScheduleStart
        number ScheduleEnd
        string StartTIme
        string EndTime
    }
    COURSE_UNIT {
        number CourseUnitNumber PK
        string CourseName
        number BranchNumber
    }
    CLASS_HOLIDAY {
        number HolidayStart
        number HolidayEnd
        string HolidayType
    }
    STUDENT_ENROLMENT {
        number ClassNumber FK
        number EnrolmentStart
        number EnrolmentEnd
    }
    SCHOOL_CALENDAR {
        number CalendarDate PK
        string DayOfWeek
    }
    SESSION_CLASS_DAY {
        number BranchNumber
        number LessonDate
        string PayFlags
    }
    CLASS ||--o{ CLASS_SCHEDULE : "scheduled by"
    TEACHER ||--o{ CLASS_SCHEDULE : "teaches"
    CLASS_SCHEDULE ||--o{ SESSION_CLASS_DAY : "generates"
    CLASS ||--o{ STUDENT_ENROLMENT : "enrolled in"
    CLASS_HOLIDAY }o--o{ SESSION_CLASS_DAY : "excludes days"
    SCHOOL_CALENDAR ||--o{ SESSION_CLASS_DAY : "weekday source"
    COURSE_UNIT ||--o{ CLASS : "courses in"
```

---

## 3. Entity Definitions

Field lists below are limited to what the staged program sources prove. For
files whose definitions are NOT staged (STCMLH, STCMLD, STCETL, STCAPL,
STCREL, WRKTML, WRKREG), fields are those referenced by STC772 source; the
full layout is "Unable to determine from source code".

### 3.1 Teacher (STCMST)

Chained by Teacher Number.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Primary key |
| Family Name / Last Name / Other Name | Character | Name parts (STFNAM, STLNAM, STONAM) -- SST508 assembly |
| Quit Date (STQDAT) | Numeric 8,0 | 'no longer ACTIVE' check: rejected when non-zero and <= current date |

Complete layout: Unable to determine from source code (file definition not
staged; a staged copy exists under the SST930 folder for a different context).

### 3.2 Leave Type (STCLVT)

Chained by Leave Type (2 characters). Staged DDS exists
(`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`).

| Field | Type | Business meaning |
|---|---|---|
| Leave Type | Character 2 | Key |
| Leave Description (SLVDSC) | Character 35 | Shown beside the type |
| Status (SLVSTS) | Character 1 | 'A' = active |
| Unit of Measure (SLVUOM) | Character 1 | 'D' = day; only unit accepted by this module |

### 3.3 Monthly Leave Approval (STCMLH)

Chained and read (SETLL/READE) on teacher + leave type.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From (SMLSDT) | Numeric 8,0 | Approved period start |
| Period To (SMLEDT) | Numeric 8,0 | Approved period end |
| Status (SMLSTS) | Character 1 | 'A' = active; coverage requires this value |

Complete layout: Unable to determine from source code (definition not staged).

### 3.4 Leave Date Pay Override (STCMLD)

Chained on teacher + leave type + leave year-month (KMLD1 key list).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From / Year-Month (SMLSDT / WCLAYM) | Numeric | Key part 3 (year-month) |
| Deduct From Pay (SMDDPY) | Character 1 | Per-day override of the teacher-pay deduction flag |
| Relief Pay (SMDPAY) | Character 1 | Per-day override of the reliever-pay flag |

Complete layout: Unable to determine from source code (definition not staged).

### 3.5 Leave Entitlement (STCETL)

Read (SETLL/READE) on teacher + leave type; **updated at acceptance** via the
UPDAPL key list (teacher + leave type + entitlement start year-month).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From Year-Month (STESYM) | Numeric 6,0 | Entitlement period start (YYYYMM) |
| Period To Year-Month (STEEYM) | Numeric 6,0 | Entitlement period end (YYYYMM) |
| Balance (STEBAL) | Numeric 7,2 | Remaining entitlement |
| Adjustment (STEADD) | Numeric | Add to balance |
| Pending (STEPST) | Numeric | Pre-allocated / pending (subtracted for availability) |
| Used Up (STEUTL) | Numeric | Consumed; **increased by days applied at acceptance** |
| Unit of Measure (STEUOM) | Character 1 | Copied onto the application header (SAPLDH) |
| Update audit (STELUD / STELUT / STELUB) | -- | Last update date / time / user (stamped at acceptance) |

Complete layout: Unable to determine from source code (definition not staged).

### 3.6 Leave Application (STCAPL)

Header of a leave application. Read via STCAPLL1 (positioned on teacher, and
scanned for overlaps) and via SETGT/READP for next-number allocation.
**Written at acceptance.**

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SAPPNO) | Numeric 8,0 | Key; next = highest + 1 |
| Teacher Number (SAPTC#) | Numeric 5,0 | Teacher on leave |
| Leave Type (SAPLVT) | Character 2 | Type applied |
| Day/Hour Flag (SAPLDH) | Character 1 | Set from the entitlement unit of measure (STEUOM, expected 'D') |
| Start Date (SAPSDT) / End Date (SAPEDT) | Numeric 8,0 | Leave period (YYYYMMDD) |
| Status (SAPSTS) | Character 1 | 'A' written at acceptance; 'V' = voided (skipped by overlap scan) |
| Time (SAPSTM) | Numeric | Zero-filled at write |
| Days Applied (SAPTHR) | Numeric 3,0 | Number of calendar days applied |
| Remarks (SAPRMK) | Character | Blanks at write |
| Creation audit (SAPCDT / SAPCTI / SAPCSM) | -- | Date / time / user number |
| Approval audit (SAPADT / SAPATM / SAPASM) | -- | Date/time set to the creation stamp; approver number zero-filled |
| Cancellation audit (SAPCCM / SAPCCD / SAPCCT) | -- | Zero-filled at write |

Complete layout: Unable to determine from source code (definition not staged).

### 3.7 Leave Application Detail (STCREL)

One detail per affected class day. **Written at acceptance** (CRTREL), keyed by
application number + sequence.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SCAPP#) | Numeric 8,0 | Key part 1 |
| Sequence (SCASEQ) | Numeric 3,0 | Key part 2 (1..n over the working register) |
| Teacher Number (SCMTC#) | Numeric 5,0 | Teacher |
| Class Number (SCCLS#) | Numeric | Relieved class |
| Course Unit Number (SCCCS#) | Numeric | Course |
| Course Name (SCCRSC) | Character | From the course unit |
| Day of Week (SCCDAY) | Character 1 | Teaching day of week |
| Lesson Date (SCLADT) | Numeric 8,0 | Affected date |
| Branch Number (SCCSTR) | Numeric 3,0 | From the course unit (STRNUM) |
| Student Count (SCSTD# / SCSTDN) | Numeric | Planned / enrolled counts |
| Start / End Time (SCCSTI / SCCETI) | Numeric 4,0 | Class lesson times |
| Class Hours (SCCHR#) | Numeric 5,2 | (end - start) in decimal hours |
| Lesson Count (SCLES#) | Numeric | Default 4, or course attribute count (SGALE#) |
| Class Lesson Peak (SCLHRS) | Character | From SGMCLS (SCLPEK) |
| Deduct From Pay (SCDEPY) / Relief Pay (SCRPAY) | Character 1 | Resolved per-day flags |
| Detail Status (SCRSTS) | Character 1 | 'P' when both flags 'N'; else 'A' |
| Pay Relief Status (SCRPST) | Character 1 | Same value as SCRSTS at write |
| Create/Update/Pay/Cancel audits (SCPCD..SCPFID, SCPV*) | -- | Creation and update stamps set; others zero-filled |

Complete layout: Unable to determine from source code (definition not staged).

### 3.8 Class (SGMCLS)

Chained by Class Number. Fields used: class start (SCLASD), class end
(SCLAED), lesson peak (SCLPEK). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf`.

### 3.9 Class Schedule (SGMCLJ, logicals SGMCLJL1 / SGMCLJL2)

L1 = by class number; L2 = by teacher number (used for the teacher's class
scan). Fields used: teacher (SCJTCH), teaching day (SCJDAY), schedule start
(SCJSDT), schedule end (SCJEDT), start time (SCJSTI), end time (SCJETI),
planned student start/number (STDSTR, STDNUM). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJ.pf`, `SGMCLJL1.lf`, `SGMCLJL2.lf`.

### 3.10 Course Unit (SGMCCU) and Course Attribute (SGMCCA)

SGMCCU chained by course unit number: course name (SGUSNM), branch (STRNUM),
course dates. SGMCCA chained by course unit number: lesson count (SGALE#,
default 4 when not found). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJ.pf`
folder holds SGMCLS/SGMCLJ; SGMCCU/SGMCCA definitions were referenced by this
program (usage confirmed).

### 3.11 Class Holiday (SGMCLD, via SGMCLDL1)

Read from highest key downward (SETGT/READP) per affected date. Fields used:
holiday start (SCLSDT), holiday end (SCLSDT range end), holiday type (SCLTYP:
'P' public, 'C' school). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLD`
family (SGMCLDL1.lf staged).

### 3.12 Student Enrolment Period (SSTMTML2)

Read by class number; fields: enrolment start (SSMCSD), enrolment end (SSMCED;
zero treated as 99999999 = far future). Counts students whose enrolment covers
the affected date.

### 3.13 School Calendar (INVCAL)

Chained by century (1) + date (WTMDT6); returns the weekday (DATDAY). Used to
walk the leave period day by day. Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\INVCAL.pf`.

### 3.14 System Option (OPTIONS), User Preference (MENUPRF), System Control (MENUCTL)

OPTIONS item 8306 -> "DayForward" (CTLQNV -> WFDAY, days forward limit).
MENUPRF chained by user ID -> numeric user number (INUSR#) for stamps.
MENUCTL key 1 -> screen header (CTLCTR / CTLSCR). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`, `MENUCTL.pf`.

### 3.15 Session Leave Calendar (WRKTML, via WRKTMLL1)

Written by CRTTML: one row per day of the leave period that exists in the
school calendar. Fields used: date (WTMDT6 / WTMDT8), teacher (WTCHR#),
weekday (WTRDAY). Definition not staged -- layout inferred from usage.

### 3.16 Session Class-Day Register (WRKREG, via WRKREGL1 / WRKREGL5)

Written by LDSFLE (one row per affected class day) and consumed by CRTREL
(WRKREGL5 read for the detail writes) and by the subfile load (WRKREGL1
read). Fields used: branch (WTRNUM), lesson date (WPRDTE), course (WGUNUM),
course name (WSTELH), class (WCLNUM), weekday (WCJDAY), times (WCJSTI /
WCJETI), student counts (WSNUMB / WTDNUM), flags (WREF1 / WREF2), use-by logic
flag (WGUTYP='G'). Definition not staged -- layout inferred from usage.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed | Overlap scan positions STCAPLL1 on the teacher; STC741 (void) loads the header by application number. |
| R-002 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed | CRTREL writes one detail per affected class day with sequence 1..n. |
| R-003 | Teacher | Monthly Leave Approval | STCMST -> STCMLH | One-to-many | Confirmed | CHAIN + SETLL/READE on teacher + type; an active 'A' record must cover the leave. |
| R-004 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per type/period) | Confirmed | SETLL/READE on teacher + type; covering record must exist with positive available balance; updated at acceptance. |
| R-005 | Leave Type | Leave Entitlement / Monthly Approval / Application | STCLVT -> STCETL, STCMLH, STCAPL | One-to-many | Confirmed | Leave type is a key part of STCMLH/STCETL and a field on STCAPL. |
| R-006 | Teacher | Class Schedule | STCMST -> SGMCLJL2 | One-to-many | Confirmed | L2 positions on the teacher; rows where SCJTCH = teacher are the teaching schedule. |
| R-007 | Class | Class Schedule | SGMCLS -> SGMCLJL1 | One-to-many | Confirmed | L1 positions on the class number; SCJSDT<>SCJEDT required. |
| R-008 | Class Schedule | Session Class-Day Register | SGMCLJL1 -> WRKREG | One-to-many (filtered) | Confirmed | Each teaching day-of-week generates one register row per leave-period calendar day falling on that weekday, subject to holiday/enrolment exclusions. |
| R-009 | Session Class-Day Register | Leave Application Detail | WRKREG -> STCREL | One-to-one (at acceptance) | Confirmed | CRTREL reads WRKREGL5 and writes one detail per row. |
| R-010 | Class | Student Enrolment Period | SGMCLS -> SSTMTML2 | One-to-many | Confirmed | Enrolment rows counted for the affected date (zero count = day excluded). |
| R-011 | School Calendar | Session Leave Calendar | INVCAL -> WRKTML | One-to-many (per day) | Confirmed | One calendar row per leave-period day present in INVCAL. |
| R-012 | Class Holiday | Session Class-Day Register | SGMCLD -> WRKREG | Exclusion guard | Confirmed | 'P'/'C' holiday days are excluded unless both pay flags are 'Y' or type is 'LA'. |
| R-013 | Course Unit | Class / Course Attribute | SGMCCU -> SGMCLS, SGMCCA | Reference | Confirmed | Course name/branch for detail rows; lesson count default 4. |
| R-014 | System Control / Option / Preference | (screens, stamps) | MENUCTL, OPTIONS, MENUPRF | Support | Confirmed | Header text; DayForward limit; acting-user number. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Working files are session-scoped by member name | The CLP creates ONE member (MBRGET) added to WRKTML (+ WRKTMLL1) and WRKREG (+ WRKREGL1, WRKREGL5), overrides all five, and removes them at program return. |
| Working registers are rebuilt on every acceptance | LDSFLE deletes existing WRKREGL1 rows before rebuilding; CRTTML deletes WRKTML rows before rebuilding the calendar. |
| Read-mostly with three write points | Acceptance writes STCAPL (1 row), STCREL (n rows), and updates STCETL (1 row). All other file opens are read. |
| Application status written as 'A' | There is no approval queue in this module; SAPSTS='A' at write with approval stamps set to the creation stamp and approver/cancel fields zero-filled. |
| Next-number allocation with retry | SETGT *HIVAL + READP finds the highest number; CHAIN verifies; WRITER error 86 loops back to RETRY. |
| Holiday scan reads from the highest key down | Each affected date does a full backward READP over SGMCLDL1 until the date range matches (08120 amendment) -- O(holidays) per day. |
| STCMSX is the older teacher file | Not used by this module (STCMST is used; the program header records the 09 Oct 2013 rename in the family). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Core file definitions missing from staging | STCMLH, STCMLD, STCETL, STCAPL, STCREL, WRKTML, WRKREG (+ logicals) are not staged. | Full field-level migration cannot be completed without retrieving them; layouts above are inferred from program usage only. |
| Status value set is inferred | 'A' (active/approved), 'V' (voided, skipped), 'P' (no-update detail) are observed in code, not in a table definition. | A complete lifecycle cannot be proven from staged source. |
| Approval/cancellation workflow not staged | The stamps SAPASM/SAPCCM left zero-filled imply a later module fills them; not staged. | Downstream approval semantics "Unable to determine from source code". |
| Deduction transaction removal | CRTREX/GETFEE (STCREX writes, *GMCUF/*TCTFE/*TCCOM files) fully commented out (04107 / 23104). | Where deductions now come from is not provable from staged source. |
| ERR,14 message buffer quirk | The fixed text of "Latest until date must be <= ..." is no longer copied into ERRMSD (lines 407-408 commented); only date slots are moved. | Displayed message may lack its fixed prefix; fix during migration. |
| WRKREG name collision | The same file name appears in the staged SST930 student module with a different business context. | Library resolution must be verified when re-implementing. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 (Section 2) | Leave application core relationships (to be rendered separately) |
| `diagrams\fig4b_erd_schedule.jpg` | Figure 4b (Section 2) | Schedule and impact-calculation relationships (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD (Business View v2; business-term entity names per batch mandate) |

---

*End of STC772 ERD -- Business View v2.0*
*Field usage confirmed from local reads of STC772.RPG (all 1487 lines), STC772CL.CLP, STC772FM.DSPF*
*File definitions for STCMLH/STCMLD/STCETL/STCAPL/STCREL/WRKTML/WRKREG not staged -- layouts inferred from program usage*

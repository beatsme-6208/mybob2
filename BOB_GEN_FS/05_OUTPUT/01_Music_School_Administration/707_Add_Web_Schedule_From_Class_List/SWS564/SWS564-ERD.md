# Add Web Schedule From Class List

## Entity Relationship Diagram (Business View)

> Module S707 - Program SWS564 - Batch 11 (S601-S765)
> Reverse-engineered from staged source and staged file definitions only.
> No AS/400 access was used.

---

## About This Document

This ERD describes the data landscape of "Add Web Schedule From Class List":
the files the program reads, the single file it writes, and the business
entities they represent. Entity names use UPPER_SNAKE business terms; physical
file names are given alongside for traceability.

**Sources used (all staged locally):**

| Item | Source |
|---|---|
| Program behaviour | SWS564.RPG (1,113 lines), SWS564FM.DSPF (276 lines) |
| File definitions | Staged .pf/.lf definitions under 01_SOURCE_FILE\_SUBPROGRAMS and module folders |
| Not staged | SGMWCD, SGMWCDL1, SGMWSDL3 (web course files) - see section 6 |

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
Version History

---

## 1. Entity Overview

| Business entity | Physical file(s) | Role in this module | Staged? |
|---|---|---|---|
| WEB_CLASS_SCHEDULE | SGMWSD | **Output** - one record written per published class | Yes (.pf) |
| CLASS_MASTER | SGMCLS | Candidate existence, status, sizes, actual start date | Yes (.pf) |
| SCHOOL_CLASS_MASTER | SGMCLM (+ SGMCLML1) | Candidate scan driver: class, type, school, unit, dates | Yes (.pf, .lf) |
| CLASS_SUBJECT_SCHEDULE | SGMCLJ (+ SGMCLJL1) | Day/time/studio/teacher rows; must span class actual start | Yes (.pf, .lf) |
| COURSE_MASTER | SGMCCT (+ SGMCCTL1) | Course description and short name; web-course-code validity | Yes (.pf, .lf) |
| COURSE_UNIT | SGMCCU (+ SGMCCUL1) | Course unit description and short name; existence check | Yes (.pf, .lf) |
| COURSE_UNIT_FEE | SGMCUF | Fee source: tuition + facility + misc + assessment | Yes (.pf) |
| WEB_COURSE | SGMWCD | Web-course code validity check input | **Not found** |
| WEB_COURSE_UNIT | SGMWCDL1 | Web-unit validity scan (detail spans system date) | **Not found** |
| EXISTING_WEB_SCHEDULE | SGMWSDL3 (logical on SGMWSD) | Duplicate check: class already published for a future date | **Not found** |
| SCHOOL | TBLSTR | School existence and name | Yes (.pf) |
| TEACHER | STCMST | Teacher display name on list rows (via name service) | Yes (.pf) |
| SCHOOL_USER_ACCESS | SCHUAL (via SCHUALL1) | Start-up pre-fill of the mode-1 school search field | Yes (.lf) |
| MENU_USER_PREFERENCE | MENUPRF | Profile to internal user number (audit trail) | Yes (.pf) |
| SCREEN_CONTROL | MENUCTL | Screen header control record | Yes (.pf) |
| CURRENT_DATE | INVDAT | Current date for GST resolution | Yes (.pf) |
| GST_OPTION | OPTIONS (entry 7503) | GST version code for the GST service | Yes (.pf) |

---

## 2. ERD Diagram

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_CLASS_MASTER : "runs"
    SCHOOL_CLASS_MASTER ||--o{ CLASS_SUBJECT_SCHEDULE : "has rows"
    CLASS_SUBJECT_SCHEDULE }o--|| TEACHER : "taught by"
    SCHOOL_CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    COURSE_UNIT }o--|| COURSE_MASTER : "belongs to"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "prices"
    COURSE_UNIT_FEE }o--o| SCHOOL : "for store or all"
    CLASS_MASTER ||--|| SCHOOL_CLASS_MASTER : "mirrors"
    CLASS_MASTER ||--o{ WEB_CLASS_SCHEDULE : "published as"
    WEB_CLASS_SCHEDULE }o--|| SCHOOL : "appears at"
    WEB_CLASS_SCHEDULE }o--|| COURSE_UNIT : "carries unit"
    COURSE_UNIT ||--o{ WEB_COURSE_UNIT : "web validity"
    WEB_COURSE ||--o{ WEB_COURSE_UNIT : "contains detail"
    WEB_CLASS_SCHEDULE }o..o{ EXISTING_WEB_SCHEDULE : "duplicate check"
    SCHOOL_USER_ACCESS }o--|| SCHOOL : "school access"
    MENU_USER_PREFERENCE ||..o{ WEB_CLASS_SCHEDULE : "audit user"
    GST_OPTION ||..o{ WEB_CLASS_SCHEDULE : "gst version"
    CURRENT_DATE ||..o{ WEB_CLASS_SCHEDULE : "gst date"

    SCHOOL {
        int StoreNumber PK
        string StoreName
    }
    SCHOOL_CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber FK
        int CourseNumber FK
        int CourseUnitNumber FK
        string ClassType
        date ActualStartDate
        date ActualEndDate
        string Status
    }
    CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber FK
        int CourseUnitNumber FK
        date ActualStartDate
        date ActualEndDate
        int MaximumSize
        int CurrentSize
        int ReservedSize
        string PeakFlag
        string Status
    }
    CLASS_SUBJECT_SCHEDULE {
        int ClassNumber FK
        string DayCode
        date SubjectStartDate
        time SubjectStartTime
        int StudioStore
        int StudioNumber
        int TeacherNumber FK
        date SubjectEndDate
        time SubjectEndTime
    }
    TEACHER {
        int TeacherNumber PK
    }
    COURSE_MASTER {
        int CourseNumber PK
        string CourseShortName UK
        string CourseDescription
        string Status
    }
    COURSE_UNIT {
        int UnitNumber PK
        string UnitShortName
        int CourseNumber FK
        string UnitType
    }
    COURSE_UNIT_FEE {
        int UnitNumber FK
        int StoreNumber
        string PeakFlag
        date FeeStartDate
        date FeeEndDate
        decimal TuitionFee
        decimal FacilityFee
        decimal MiscFee
        decimal AssessmentFee
    }
    WEB_CLASS_SCHEDULE {
        int ScheduleYYYYMM PK
        int SchoolId PK
        int SchoolNumber PK
        string UnitCode PK
        date ScheduleDate PK
        time ScheduleStartTime PK
        string SchoolName
        int CourseUnitNumber
        string ScheduleDay
        time ScheduleEndTime
        decimal CourseFee
        decimal GstRate
        string SchoolType
        string RecordStatus
        date WebPublishDate
        date WebRemoveDate
        int ClassNumber
        int CreatedBy
        date CreatedDate
        time CreatedTime
        int UpdatedBy
        date UpdatedDate
        time UpdatedTime
    }
    WEB_COURSE {
        string note "Not found in staged sources"
    }
    WEB_COURSE_UNIT {
        string note "Not found in staged sources"
    }
    EXISTING_WEB_SCHEDULE {
        string note "Logical on SGMWSD, not staged"
    }
    SCHOOL_USER_ACCESS {
        string note "Pre-fills the school search field"
    }
    MENU_USER_PREFERENCE {
        string UserProfile PK
        int UserNumber
    }
    GST_OPTION {
        int OptionNumber PK
        string VersionCode
    }
    CURRENT_DATE {
        int CurrentDate
    }
```

---

## 3. Entity Definitions

### 3.1 WEB_CLASS_SCHEDULE (SGMWSD) - output file

Record RSGMWSD, TEXT 'WMT Class Schedule'. The only file this module writes.
Key (all six segments, in order): Schedule YYYYMM, School ID, School Number,
Course Unit Code, Schedule Date, Schedule Start Time.

| Field | Type | Column heading | Written value in this module |
|---|---|---|---|
| SGWMTH | 6 0 | Schedule YYYYMM | Current year + schedule month position |
| SGWSID | 3 0 | School ID | Fixed value 1 |
| SGWSTR | 3 0 | School Number | Class school number |
| SGWSNM | 40 | School Name | School name from school master |
| SGWCRS | 6 0 | Course Unit | Course unit number |
| SGWDTE | 8 0 | Schedule Date | Class actual start date |
| SGWDAY | 1 0 | Schedule Day | Day code of the matched schedule row |
| SGWSTM | 4 0 | Schedule Start Time | Schedule row start time |
| SGWETM | 4 0 | Schedule End Time | Schedule row end time |
| SGWFEE | 7 2 | Course Fee | Computed fee (tuition + facility + misc + assessment) |
| SGWGST | 5 2 | GST Rate | GST service result for the schedule date |
| SGWTYP | 1 | School Type | Value 1 |
| SGWSTS | 1 | Record Status | Active ("A") |
| SGWCDT | 8 0 | Created Date | System date |
| SGWCTI | 6 0 | Created Time | System time |
| SGWCID | 5 0 | Created By | Internal user number (menu preference) |
| SGWUDT | 8 0 | Updated Date | System date |
| SGWUTI | 6 0 | Updated Time | System time |
| SGWUID | 5 0 | Updated By | Internal user number |
| SGWPDT | 8 0 | Web Publish Date | Date Publish To Web as keyed |
| SGWRDT | 8 0 | Web Remove Date | Date Remove From Web as keyed |
| SGWCUN | 8 | Course Unit Code | Unit code |
| SGWCLS | 8 0 | Class# | Class number (added by the 051223 change) |

### 3.2 CLASS_MASTER (SGMCLS)

Record RSGMCLS, TEXT 'Class Master', unique, key: Class Number.
Used for: existence check, actual start date (shown on the list and used as the
schedule date), status and type filters, size figures for the list, and the
peak-season flag used in fee lookup.

| Field | Type | Column heading |
|---|---|---|
| SCLNUM | 8 0 | Class Number (key) |
| STRNUM | 3 0 | Store Number |
| SGUNUM | 6 0 | Course Unit Number |
| SCLSSD / SCLSED | 8 0 | Schedule Start / End Date |
| SCLASD / SCLAED | 8 0 | Actual Start / End Date |
| SCLLST | 6 0 | Last Bill Month |
| SCTCHC | 2 0 | Fee Term Code |
| SCLMAX / SCLMIN / SCLCUR / SCLRES / SCLACC | 3 0 | Maximum / Minimum / Current / Reserved / Accumulated Size |
| SCLREL | 1 | Release For Booking |
| SCLPEK | 1 | Hour Status Flag (peak flag) |
| SGAGCD | 3 0 | Age Group |
| SCLSTS | 1 | Class Status |
| SCLCDT/CTI/CID, SCLUDT/UTI/UID | - | Audit fields |

### 3.3 SCHOOL_CLASS_MASTER (SGMCLM, with SGMCLML1)

Record RSGMCLM, TEXT 'School Class Master', unique, key: Class Number.
The candidate scan reads this file (and its L1 logical by type/store/course/unit
and by class+dates) to find classes for the school being searched.

| Field | Type | Column heading |
|---|---|---|
| SCMCLN | 8 0 | Class Number (key) |
| SCMSTR | 3 0 | Store Number |
| SCMCNM | 6 0 | Course Number |
| SCMUNM | 6 0 | Course Unit Number |
| SCMTYP | 2 | Class Type (must be normal type) |
| SCMSSD / SCMSED | 8 0 | Schedule Start / End Date |
| SCMASD / SCMAED | 8 0 | Actual Start / End Date |
| SCMLSN | 3 0 | No. Of Lesson |
| SCMSTS | 1 | Class Status (must not be deleted) |
| SCMCDT/CTI/CID, SCMUDT/UTI/UID | - | Audit fields |

SGMCLML1 is a logical on SGMCLM providing alternate access paths (type/store/
course/unit, class number with end/start date ranges). Definition staged.

### 3.4 CLASS_SUBJECT_SCHEDULE (SGMCLJ, with SGMCLJL1)

Record RSGMCLJ, TEXT 'Class Subject', unique, key: Class Number + Day Code +
Subject Start Date + Subject Start Time.
Supplies the day code, start/end time, studio, and teacher for each candidate.
The program searches forward from the class actual start date, then backward,
and skips rows that end before the start unless open-ended or equal start/end.

| Field | Type | Column heading |
|---|---|---|
| SCLNUM | 8 0 | Class Number (key) |
| SCJDAY | 1 | Day Code (key) |
| SCJSDT | 8 0 | Subject Start Date (key) |
| SCJSTI | 4 0 | Subject Start Time (key) |
| SGSNUM | 6 0 | Subject Number |
| STDSTR / STDNUM | 3 0 | Studio Store No. / Studio No. |
| SCJETI | 4 0 | Subject End Time |
| SCJEDT | 8 0 | Subject End Date |
| SCJTCH | 5 0 | Teacher Number |

SGMCLJL1 is a logical on SGMCLJ providing the class+date-range access path used
for the forward/backward schedule search. Definition staged.

### 3.5 COURSE_MASTER (SGMCCT, with SGMCCTL1)

Record RSGMCCT, TEXT 'Course Master File', unique, key: Course Number.
Used for course existence and short-name display; the web-course-code validity
check (message 15) is performed against the web course file, which is not staged.

| Field | Type | Column heading |
|---|---|---|
| SGCNUM | 6 0 | Course Number (key) |
| SGBNUM / SGBSBS / SGBCAT / SGBSCT | 3 0 | Base / Sub-Base / Category / Sub-Category Number |
| SGCDSC | 40 | Course Description |
| SGCSNM | 8 | Course Short Name |
| SGCPTY / SGCFTM / SGCMLV / SGCTYP | - | Payment type / Fee term / Max level / Course type |
| SGCREG / SGCROY / SGCSTS | - | MOE registered flag / Royalty vendor / Record status |
| Audit fields | - | Created / Updated date, time, by |

SGMCCTL1 is a logical on SGMCCT providing short-name access. Definition staged.

### 3.6 COURSE_UNIT (SGMCCU, with SGMCCUL1)

Record RSGMCCU, TEXT 'Course Unit Master', unique, key: Course Unit Number.
Used for unit existence and short-name display on the candidate list.

| Field | Type | Column heading |
|---|---|---|
| SGUNUM | 6 0 | Course Unit (key) |
| SGCNUM | 6 0 | Course Number |
| SGULVL | 2 0 | Level Number |
| SGUTYP | 1 | Class Type |
| SGUDSC | 40 | Description |
| SGUSNM | 8 | Short Name |
| SGUNCU / SGUCTY | - | Next course unit / Certificate type |
| SGUMAX / SGUMIN | 3 0 | Maximum / Minimum Size |
| Audit fields | - | Created / Updated date, time, by |

SGMCCUL1 is a logical on SGMCCU providing short-name access (used by the
Cmd03 unit popup flow). Definition staged.

### 3.7 COURSE_UNIT_FEE (SGMCUF)

Record RSGMCUF, TEXT 'Course Unit Fee', unique, key: Course Unit No. + Store
Number + Peak Status + Fee Start Date.
Fee lookup order in this module: unit + class school + peak flag with the class
actual start inside the fee window; fallback unit + store 0 (all stores).

| Field | Type | Column heading |
|---|---|---|
| SGUNUM | 6 0 | Course Unit No. (key) |
| STRNUM | 3 0 | Store Number, 0 - all (key) |
| SCFPEK | 1 | Crs Fee Peak Status (key) |
| SCFSDT | 8 0 | Crs Fee Start Date (key) |
| SCFTUT | 7 2 | Crs Tution Fee |
| SCFFAC | 7 2 | Crs Facility Fee Amt |
| SCFMSC | 7 2 | Crs Misc Fee Amt |
| SCFASF | 7 2 | Crs Assessment Amt |
| SCRYPP | 5 2 | Crs Royalty Payble % |
| SCFEDT | 8 0 | Crs Fee End Date |
| Audit fields | - | Creation / Update date, time, by |

### 3.8 WEB_COURSE (SGMWCD) - NOT FOUND

Used by the web-course-code validity check (message 15: "Course code is not valid
web course code."). The file definition was not found in the staged sources.
Internal structure: Unable to determine from source code.

### 3.9 WEB_COURSE_UNIT (SGMWCDL1) - NOT FOUND

Used by the web-unit validity scan: a set-position/read sequence over this
logical requires that some web course detail record for the unit spans the system
date (message 16: "Course unit is not valid web course unit."). The file
definition was not found in the staged sources. Internal structure: Unable to
determine from source code.

### 3.10 EXISTING_WEB_SCHEDULE (SGMWSDL3) - NOT FOUND

A logical on SGMWSD (renamed in the program to the duplicate-check view) used to
exclude classes that already have a web schedule row with a date on or after the
system date. The logical definition was not found in the staged sources; the
underlying record layout is known from SGMWSD (section 3.1).

### 3.11 SCHOOL (TBLSTR)

School master. Used for school existence ("Please enter valid school number.")
and to carry the school name onto written records. Definition staged (full .pf).

### 3.12 TEACHER (STCMST)

Teacher master, chained by teacher number from the matched schedule row; the
display name is resolved through the name service (ARR004) for the list row.
Definition staged (full .pf).

### 3.13 SCHOOL_USER_ACCESS (SCHUAL via SCHUALL1)

At start-up the program chains the school access logical by the signed-on user's
key (user number plus a fixed access flag) and, on a hit, pre-fills the mode-1
school search field with the access record's school number. The Cmd04 key-picker
screen (SCRN4) is not populated from this file (its key rows are never filled by
the program - see Known Gaps). Definition staged (.lf).

### 3.14 MENU_USER_PREFERENCE (MENUPRF)

Record RMENUPRF, unique, key: User Profile. The program chains by the signed-on
profile to resolve the internal user number stamped into the audit fields of
every written record.

| Field | Type | Column heading |
|---|---|---|
| MENPRF | 10 | USER PROFILE (key) |
| MENDEF | 6 | DEFAULT MENU |
| MENJBD | 10 | DEFAULT JOB DESC |
| MENPRQ | 10 | OVERRIDE OUTQ |
| MENUJQ | 10 | USERS OVERRIDE JOBQ |
| MENCMP | 3S 0 | DEFAULT G/L COMPANY |
| MENUSR | 5 0 | USER NUMBER |

### 3.15 SCREEN_CONTROL (MENUCTL), CURRENT_DATE (INVDAT), GST_OPTION (OPTIONS)

- MENUCTL: chained at start-up to load the screen header control record. The
  program does not test the chain result (see Known Gaps). Definition staged.
- INVDAT: Current Date File; chained by key 1 to read the current date used in
  GST resolution. Definition staged (in the SST930 module folder).
- OPTIONS: chained by key 7503 to read the GST version code passed to the GST
  service. Definition staged.

---

## 4. Relationship Descriptions

1. **SCHOOL runs SCHOOL_CLASS_MASTER** - each class belongs to one school/store;
   the search always starts from a school number.
2. **SCHOOL_CLASS_MASTER has rows in CLASS_SUBJECT_SCHEDULE** - one class has one
   or more day/time/studio rows; the row spanning the class actual start date is
   the one published.
3. **CLASS_SUBJECT_SCHEDULE is taught by TEACHER** - teacher number on the row;
   the display name is resolved by the name service.
4. **SCHOOL_CLASS_MASTER offers COURSE_UNIT**, which **belongs to COURSE_MASTER** -
   course/unit short names appear on the candidate list.
5. **COURSE_UNIT_FEE prices COURSE_UNIT** per store (or all stores, store 0) and
   peak flag, with a validity window that must contain the class actual start date.
6. **CLASS_MASTER mirrors SCHOOL_CLASS_MASTER** - the class master carries the
   actual start date, sizes, and peak flag used by the filters and the fee lookup.
7. **CLASS_MASTER is published as WEB_CLASS_SCHEDULE** - on accept, one record per
   class is written, keyed by schedule month, school, unit code, schedule date,
   and start time.
8. **WEB_CLASS_SCHEDULE is duplicate-checked against EXISTING_WEB_SCHEDULE** - a
   matching row with a date on or after the system date removes the class from
   the candidate list.
9. **COURSE_UNIT has web validity via WEB_COURSE_UNIT / WEB_COURSE** - the unit
   must have web course detail spanning the system date (files not staged).
10. **SCHOOL_USER_ACCESS belongs to SCHOOL** - the start-up chain pre-fills the
    mode-1 school search field from the user's school access record; the key-picker
    screen is not populated from it.
11. **MENU_USER_PREFERENCE supplies the audit user** - profile to internal user
    number on every written record.
12. **GST_OPTION and CURRENT_DATE feed the GST rate** - option 7503 gives the
    version code; the current date and the GST service give the rate written to
    each record.

---

## 5. Key Design Notes

- The output file key (Schedule YYYYMM + School ID + School Number + Course Unit
  Code + Schedule Date + Schedule Start Time) means one class's slot is unique
  per publish window; the duplicate check in 3.10 enforces this at scan time
  rather than at write time.
- Fixed School ID value 1 on every written record (hard-coded in the program).
- The class number was added to the output record by the 051223 change; before
  that, records could not be traced back to the source class from this file alone.
- The fee and GST are computed at write time, not stored anywhere else; the
  written record is self-contained.

---

## 6. Known Gaps and Migration Notes

1. **SGMWCD, SGMWCDL1, SGMWSDL3 not staged.** Their internal structures are
   "Unable to determine from source code." Migration must recreate equivalent
   web-course validity and duplicate-check data.
2. **SGMWSDL6.lf** is staged in the subprogram folder but is not used by this
   program; noted to avoid confusion.
3. **STCMST and INVDAT definitions** come from other module folders (SST930)
   where they were staged as part of that module's sweep; they are complete
   definitions and are usable here.
4. **MENUCTL chain result untested** - a missing screen control record has no
   defined effect ("Unable to determine from source code.").

---

## Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | 2026-12-21 | Business View ERD generated from staged SWS564.RPG, SWS564FM.DSPF, and staged file definitions; S707 batch. |

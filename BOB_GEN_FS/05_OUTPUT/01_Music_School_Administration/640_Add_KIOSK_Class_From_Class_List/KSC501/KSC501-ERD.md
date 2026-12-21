# Add KIOSK Class From Class List
## Entity Relationship Diagram (Business View)
> **Module:** Add KIOSK Class From Class List (KSC501)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** KSCKLD, KSCKLDL1, SGMCLS, SGMCLM, SGMCLML1, SGMCLML4, SGMCLJ, SGMCLJL1, SGMCCT, SGMCCTL1, SGMCU, SGMCCUL1, SGMCCA, SGMCUF, SGMFTM, KSCCSH, STCMST, TBLSTR, SCHUAL/SCHUALL1, MENUPRF, MENUCTL, INVDAT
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
| KIOSK Class Schedule | KSCKLD | School + KIOSK start + KIOSK remove + course code + course unit (staged def); class number + status (staged logical KSCKLDL1) | Written: one record per accepted class |
| KIOSK Class Schedule (active) | KSCKLDL1 (logical on KSCKLD) | Class number + record status | Read: dedupe check (already-on-KIOSK filter) |
| Class Master | SGMCLS | Class number | Read + updated: reserved count increased by KIOSK allocation (see Key Design Notes) |
| School Class Master (search) | SGMCLM | Class number | Read: candidate class search source |
| School Class Master by type/store/course/unit | SGMCLML1 (logical on SGMCLM) | Type + store + course + unit + schedule start | Read: forward search of candidates |
| School Class Master by store/class | SGMCLML4 (logical on SGMCLM) | Store + class number | Read: candidate search (mode 2, selected via Cmd 05) |
| Class Schedule | SGMCLJ | Class + day + subject start date + start time | Read: day/time/studio/teacher per class |
| Class Schedule (recent first) | SGMCLJL1 (logical on SGMCLJ) | Class + end date DESC + start date DESC | Read: backward schedule-row search |
| Course Master | SGMCCT | Course number | Read: course short name resolution and validation |
| Course Master by short name | SGMCCTL1 (logical on SGMCCT) | Course short name | Read: short-name lookups |
| Course Unit | SGMCU | (definition not staged) | Read: unit short name resolution, unit type, course number |
| Course Unit by short name | SGMCCUL1 (logical on SGMCU) | Unit short name | Read: short-name lookups |
| Course Unit Age Range | SGMCCA | Course unit number | Read: age range for selection validation and birth-date computation |
| Course Unit Fee | SGMCUF | Unit + store + peak + fee start date | Read: monthly fee resolution (store first, all-store fallback) |
| Fee Term | SGMFTM | Fee term code | Read: period months for the course |
| KIOSK Course Header | KSCCSH | (definition not staged; chained on course short name) | Read: KIOSK-enabled course gate (status "A") |
| Teacher | STCMST | Teacher number | Read: teacher name for display |
| School (store) | TBLSTR | Store number | Read: school number validity; school name |
| School User (user-to-school) | SCHUAL (PF) / SCHUALL1 (LF) | User number, default flag, store number | Read: default school for the user |
| Menu User Preference | MENUPRF | (definition staged; chained on user ID) | Read: internal user number |
| Screen Control | MENUCTL | (key 1 record) | Read: screen header |
| Current Date | INVDAT | (key 1 record) | Read: current date and century at start-up |

## 2. ERD Diagrams

### Figure 4 -- KIOSK Class Load ERD

> **Figure 4 -- ERD** (rendered image to be created separately:
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_CLASS_MASTER : "runs"
    SCHOOL_CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has rows"
    CLASS_SCHEDULE }o--|| TEACHER : "taught by"
    SCHOOL_CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    COURSE_UNIT }o--|| COURSE_MASTER : "belongs to"
    COURSE_UNIT ||--o| COURSE_UNIT_AGE_RANGE : "age range"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "prices"
    COURSE_UNIT_FEE }o--o| SCHOOL : "for store or all"
    COURSE_MASTER }o--|| FEE_TERM : "billed per"
    KIOSK_COURSE_HEADER }o--|| COURSE_MASTER : "enables for kiosk"
    CLASS_MASTER ||--o{ KIOSK_CLASS_SCHEDULE : "pushed to"
    KIOSK_CLASS_SCHEDULE }o--|| SCHOOL : "appears at"
    SCHOOL_USER ||--o{ SCHOOL : "authorised for"
    SCHOOL_USER ||--o| SCHOOL : "defaults to"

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
    CLASS_SCHEDULE {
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
        string FirstName
        string LastName
        string OtherName
    }
    COURSE_MASTER {
        int CourseNumber PK
        string CourseShortName UK
        string CourseType
        int FeeTermCode FK
        string Status
    }
    COURSE_UNIT {
        int UnitNumber PK
        string UnitShortName
        int CourseNumber FK
        string UnitType
    }
    COURSE_UNIT_AGE_RANGE {
        int CourseUnitNumber PK
        decimal AgeFrom
        decimal AgeTo
    }
    COURSE_UNIT_FEE {
        int UnitNumber FK
        int StoreNumber
        string PeakStatus
        date FeeStartDate
        decimal TuitionFee
        decimal FacilityFee
        decimal MiscFee
        decimal AssessmentFee
        date FeeEndDate
    }
    FEE_TERM {
        int FeeTermCode PK
        string FeeTermDescription
        int NoOfMonthsCharged
    }
    KIOSK_COURSE_HEADER {
        string CourseShortName
        string KioskStatus
    }
    CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber
        int CourseUnitNumber
        date ActualStartDate
        date ActualEndDate
        int MaximumSize
        int CurrentSize
        int ReservedSize
        string ReleaseForBooking
        string Status
    }
    KIOSK_CLASS_SCHEDULE {
        int StoreNumber
        date KioskStartDate
        date KioskRemoveDate
        string CourseShortName
        string UnitShortName
        int ClassNumber
        int AllocatedCount
        int BalanceCount
        decimal MonthlyFeeWithoutGST
        date BirthDateFrom
        date BirthDateTo
        string Status
        date CreatedDate
        int CreatedBy
    }
    SCHOOL_USER {
        int UserNumber
        string DefaultFlag
        int StoreNumber
    }
```

Note: attribute names in the diagram are business terms, not RPG field names; the
mapping to physical fields is in section 3. CURRENT_DATE (INVDAT), MENU_USER
(MENUPRF) and SCREEN_CONTROL (MENUCTL) are single-record control files used at
start-up and are intentionally not part of the entity relationship diagram.

## 3. Entity Definitions

### 3.1 KIOSK Class Schedule (KSCKLD)

The target of this module: the list of classes exposed to the KIOSK.

| Field (physical) | Type | Business meaning |
|---|---|---|
| KSCSTR | 3,0 | School (store) number |
| KSCSTD | 8,0 | KIOSK publish (upload) date, YYYYMMDD |
| KSCRVD | 8,0 | KIOSK remove date, YYYYMMDD |
| KSCCSN | 8 | Course short name |
| KSCCSU | 8 | Course unit short name |
| KSCCRU | 6,0 | Course unit number |
| KSCPEK | 1 | Peak / non-peak code |
| KSCPYP | 2,0 | Payment period (fee term code) |
| KSCCTY | 1 | Course type |
| KSCDTE | 8,0 | Schedule date (class actual start date), YYYYMMDD |
| KSCDAY | 1 | Day of week code |
| KSCSTM | 4,0 | Start time (HHMM) |
| KSCETM | 4,0 | End time (HHMM) |
| KSCFEE | 7,2 | Monthly fee without GST |
| KSCBDF | 8,0 | Birth date from (oldest student), YYYYMMDD |
| KSCBDT | 8,0 | Birth date to (youngest student), YYYYMMDD |
| KSCALC | 3,0 | Allocated count (KIOSK seats) |
| KSCRGC | 3,0 | Registered count (KIOSK registrations) |
| KSCBLC | 3,0 | Balance count (allocated minus registered) |
| KSCSTS | 1 | Record status (written as "A" = active) |
| KSCCDT | 8,0 | Created date (system date) |
| KSCCTI | 6,0 | Created time |
| KSCCID | 5,0 | Created by (internal user number) |
| KSCUDT | 8,0 | Updated date (system date) |
| KSCUTI | 6,0 | Updated time |
| KSCUID | 5,0 | Updated by (internal user number) |
| KSCCLS | 8,0 | Class number (written by KSC501; see section 6) |

### 3.2 Class Master (SGMCLS)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SCLNUM | 8,0 | Class number (key) |
| STRNUM | 3,0 | Store (school) number |
| SGUNUM | 6,0 | Course unit number |
| SCLSSD / SCLSED | 8,0 | Schedule start / end date |
| SCLASD / SCLAED | 8,0 | Actual start / end date |
| SCLLST | 6,0 | Last bill month |
| SCTCHC | 2,0 | Fee term code |
| SCLMAX | 3,0 | Maximum class size |
| SCLMIN | 3,0 | Minimum class size |
| SCLCUR | 3,0 | Current size (enrolled) |
| SCLRES | 3,0 | Reserved size (increased by KIOSK allocation) |
| SCLACC | 3,0 | Accumulated size |
| SCLREL | 1 | Release for booking flag (check removed 10/04/2023) |
| SCLPEK | 1 | Peak / non-peak code |
| SGAGCD | 3,0 | Age group code |
| SCLSTS | 1 | Class status |
| audit fields | -- | created/updated date, time, user |

### 3.3 School Class Master (SGMCLM, with SGMCLML1 / SGMCLML4)

Search source for candidate classes (separate physical file from SGMCLS).

| Field (physical) | Type | Business meaning |
|---|---|---|
| SCMCLN | 8,0 | Class number (key) |
| SCMSTR | 3,0 | Store (school) number |
| SCMCNM | 6,0 | Course number |
| SCMUNM | 6,0 | Course unit number |
| SCMTYP | 2 | Class type ("N" = normal; also used as first search key) |
| SCMSSD / SCMSED | 8,0 | Schedule start / end date |
| SCMASD / SCMAED | 8,0 | Actual start / end date (window filters use these) |
| SCMLSN | 3,0 | Number of lessons |
| SCMSTS | 1 | Class status ("A" = active) |
| audit fields | -- | created/updated date, time, user |

Logical keys: SGMCLML1 = class type + store + course + unit + schedule start (forward
search); SGMCLML4 = store + class number (mode 2 search, selected via Cmd 05).

### 3.4 Class Schedule (SGMCLJ, with SGMCLJL1)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SCLNUM | 8,0 | Class number (key part) |
| SCJDAY | 1 | Day code (key part) |
| SCJSDT | 8,0 | Subject start date (key part) |
| SCJSTI | 4,0 | Subject start time HHMM (key part) |
| SGSNUM | 6,0 | Subject number |
| STDSTR | 3,0 | Studio store number |
| STDNUM | 3,0 | Studio number |
| SCJETI | 4,0 | Subject end time HHMM |
| SCJEDT | 8,0 | Subject end date |
| SCJTCH | 5,0 | Teacher number |

Logical key SGMCLJL1 = class number + end date DESC + start date DESC (backward search
for the most recent schedule row).

### 3.5 Course Master (SGMCCT, with SGMCCTL1)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SGCNUM | 6,0 | Course number (key) |
| SGBNUM / SGBSBS | 3,0 | Course base / sub-base number |
| SGBCAT / SGBSCT | 3,0 | Category / sub-category |
| SGCDSC | 40 | Course description |
| SGCSNM | 8 | Course short name (SGMCCTL1 key) |
| SGCPTY | 1 | Course payment type |
| SGCFTM | 2,0 | Fee term code (feeds the period-months lookup) |
| SGCMLV | 2,0 | Course maximum level |
| SGCTYP | 2 | Course type |
| SGCREG | 1 | Course MOE registered flag |
| SGCSTS | 1 | Record status ("A" = active) |
| audit fields | -- | created/updated date, time, user |

### 3.6 Course Unit (SGMCU, with SGMCCUL1)

Physical definition not staged (see section 6). Fields used by this module, from RPG
usage and the logical definition: unit number (SGUNUM, 6,0), unit short name (SGUSNM,
8; SGMCCUL1 key), course number (SGCNUM, 6,0), unit type (SGUTYP, 1).

### 3.7 Course Unit Age Range (SGMCCA)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SGANUM | 6,0 | Course unit number (key) |
| SGALE# | 2,0 | Number of lessons per month |
| SGAAFR | 5,2 | Age from (younger bound) |
| SGAATO | 5,2 | Age to (older bound) |
| audit fields | -- | created/updated date, time, user |

### 3.8 Course Unit Fee (SGMCUF)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SGUNUM | 6,0 | Course unit number (key part) |
| STRNUM | 3,0 | Store number; 0 = all stores (key part) |
| SCFPEK | 1 | Course fee peak status (key part) |
| SCFSDT | 8,0 | Fee start date (key part; effective window start) |
| SCFTUT | 7,2 | Tuition fee |
| SCFFAC | 7,2 | Facility fee amount |
| SCFMSC | 7,2 | Miscellaneous fee amount |
| SCFASF | 7,2 | Assessment amount |
| SCRYPP | 5,2 | Royalty payable percent |
| SCFEDT | 8,0 | Fee end date (effective window end; 0 = open) |
| audit fields | -- | created/updated date, time, user |

### 3.9 Fee Term (SGMFTM)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SFTCHC | 2,0 | Fee term code (key) |
| SFTDSC | 40 | Fee term description |
| SFTSTN | 2,0 | Starting month |
| SFTMNU | 2,0 | Number of months charged (stored as the period months on the KIOSK record) |
| SFTIND | 1 | Charges indicator |
| audit fields | -- | created/updated date, time, user |

### 3.10 KIOSK Course Header (KSCCSH)

Definition not staged. Used by this module as a chain target on course short name with
a status field ("A" = active) -- the KIOSK-enabled course gate.

### 3.11 Teacher (STCMST)

| Field (physical) | Type | Business meaning |
|---|---|---|
| STCNUM | 5,0 | Teacher number (key) |
| STFNAM | 12 | First name (surname) |
| STLNAM | 16 | Middle or last name |
| STONAM | 16 | Last or maiden name |
| (remaining fields) | -- | address, contact, personal data -- not used by this module |

### 3.12 School (TBLSTR)

Store table ("MMS Store Table"). Fields used: STRNUM (3S,0 store number, key), STRNAM
(30 store name). The school number entered on the search screen is validated by a
chain on this file; the school name is displayed on the review screen.

### 3.13 School User (SCHUAL / SCHUALL1)

Logical key: user number (SCHNUM) + default flag (SCHDFS, descending) + store number
(STRNUM). This module chains user + "Y" to obtain the user's default school; on a
miss the default school stays zero.

### 3.14 Menu User Preference (MENUPRF)

Chained on the signed-on user ID to resolve the internal user number (INUSR#); zero
when no preference record exists.

### 3.15 Screen Control (MENUCTL) and Current Date (INVDAT)

Single-record control files. MENUCTL (key 1) supplies the screen header (system name
centred, screen name). INVDAT ("Current Date File", key 1) supplies the current date
(DATCUR) and century (DATCEN) at start-up (subroutine RTRGST); the values are not used
further by the module logic in the staged source.

## 4. Relationship Descriptions

1. **SCHOOL ||--o{ SCHOOL_CLASS_MASTER** -- a school runs many classes; each candidate
   class carries a store number. The entered school and the per-record school authority
   checks both reference the school (TBLSTR validity, SGM527 authority).
2. **SCHOOL_CLASS_MASTER ||--o{ CLASS_SCHEDULE** -- a class has one or more schedule
   rows (day, times, studio, teacher). The module picks the row for the selected day
   (forward match, else most recent matching row).
3. **CLASS_SCHEDULE }o--|| TEACHER** -- each schedule row names a teacher; the teacher
   name is assembled from the teacher master (first + last + other, via ARR004 when the
   direct chain misses).
4. **SCHOOL_CLASS_MASTER }o--|| COURSE_UNIT** and **COURSE_UNIT }o--|| COURSE_MASTER**
   -- the class is narrowed by course unit short name and course short name lookups;
   the unit lookup also yields the course number and the unit type.
5. **COURSE_UNIT ||--o| COURSE_UNIT_AGE_RANGE** -- each unit has at most one age-range
   record; required for selected classes (validation) and for the birth-date window on
   the KIOSK record.
6. **COURSE_UNIT_FEE }o--|| COURSE_UNIT (and }o--o| SCHOOL)** -- fee rows are keyed by
   unit + store (0 = all stores) + peak + fee start date; the module resolves the fee
   whose effective window contains the class actual start date, store-specific first.
7. **COURSE_MASTER }o--|| FEE_TERM** -- the course's fee term code yields the number of
   months charged, stored on the KIOSK record.
8. **KIOSK_COURSE_HEADER }o--|| COURSE_MASTER** -- the entered course must exist in the
   KIOSK course header with status "A" (KIOSK-enabled courses).
9. **CLASS_MASTER ||--o{ KIOSK_CLASS_SCHEDULE** -- each class master record can be
   pushed to the KIOSK as one active KIOSK class schedule record; the KIOSK record
   carries the allocated seat count, and the class master reserved count is the
   corresponding reservation (see Key Design Note 2 for the flow caveat).
10. **SCHOOL_USER ||--o{ SCHOOL** -- the school user-to-school logical (SCHUALL1)
    provides the user's default school and feeds the SGM527 cross-school authority
    checks; the menu preference file maps the signed-on user ID to the internal user
    number used throughout.

## 5. Key Design Notes

1. **Two class files.** Candidate classes are read from SGMCLM (School Class Master,
   with logical views SGMCLML1/SGMCLML4), while the seat reservation update targets
   SGMCLS (Class Master). They are distinct physical files with distinct key structures
   (SGMCLM keyed on class number with type/store/course/unit fields; SGMCLS keyed on
   class number with size fields). The module assumes the two are kept in sync; the
   sync mechanism is outside this module (Unable to determine from source code).
2. **Acceptance flow caveat (KSCCLS write path).** As written, the class master chain
   on the found (normal) path invokes the record lock audit handler (DEV500) and
   returns to the start screen before the reserved-count update and the KIOSK write;
   those only execute on the not-found path. See the Functional Specification,
   Technical Observations.
3. **Dedupe by logical view.** The "already on the KIOSK" filter chains KSCKLDL1 (class
   number + status) with a status of "A"; an inactive KIOSK record for the same class
   would not block a new load.
4. **Fee effective window.** SGMCUF is walked by SETLL/READP on the unit key; a zero
   fee end date is treated as open-ended (99999999). The matching date is the class
   actual start date (YYYYMMDD), not the upload date.
5. **KIOSK record key (staged definition).** The staged KSCKLD definition is keyed on
   school + KIOSK start + KIOSK remove + course short name + course short unit; the
   staged logical KSCKLDL1 is keyed on class number + status, which implies the
   production file carries the class number field (see Known Gaps).
6. **Audit fields.** Every KIOSK record carries create and update date/time/user at
   write time (system date, clock time, internal user number).

## 6. Known Gaps and Migration Notes

1. **KSCCLS version mismatch.** KSC501 writes a class-number field (KSCCLS) on KSCKLD
   and the staged logical KSCKLDL1 is keyed on it, but the staged KSCKLD physical
   definition does not include KSCCLS (it does include KSCALC, KSCRGC, KSCBLC, audit
   fields). The staged .pf appears to be an earlier revision of the file; the exact
   current production layout is: Unable to determine from source code.
2. **KSCCSH and SGMCU definitions not staged.** Their fields are documented from usage
   in KSC501.RPG only (see section 3.6, 3.10).
3. **SCHUAL base file definition not staged** (only the logical SCHUALL1/SCHUALL2).
4. **KIOSK registration counts (KSCRGC)** are written as zero by this module; the
   program that increments them (KIOSK registration side) is outside this module.
5. **INVDAT is a shared current-date file** maintained by the batch environment; this
   module only reads it. If the file is not current, start-up date/century values are
   affected (module logic impact: Unable to determine from source code, the values are
   not used further in the staged RPG).

## Diagram File Index

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 2 (this document) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2; entity definitions from staged DDS where available (KSCKLD.pf, KSCKLDL1.lf, SGMCLS.pf, SGMCLM.pf, SGMCLML1.lf, SGMCLML4.lf, SGMCLJ.pf, SGMCLJL1.lf, SGMCCT.pf, SGMCCTL1.lf, SGMCCUL1.lf, SGMCCA.pf, SGMCUF.pf, SGMFTM.pf, STCMST.pf, TBLSTR.pf, SCHUALL1.lf, MENUCTL.pf, MENUPRF.pf, INVDAT.pf); KSCCSH and SGMCU from RPG usage. |

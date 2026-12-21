# Print Web New Schedule Listing
## Entity Relationship Diagram (Business View)

> **Module:** Print Web New Schedule Listing (SWS549CL / SWS549)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMWSD, TBLSTR, SFCMST, SFCSTR, SGMCCU, SGMCCT, SGMFTM, MENUCTL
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
| Web Class Schedule | SGMWSD | Schedule Month + School ID + School Number + Course Unit Code + Schedule Date + Start Time | The printed population: read from the top of the entered Web Upload Month; supplies fee, GST rate, day code, record status, school type and web dates |
| Store Master | TBLSTR | Store Number | Yamaha school name source (Store Name) for school-type schedules and for the Cmd02 store search |
| Franchise Master | SFCMST | Franchise ID | Franchise description source (validated existence of the entered Franchise ID). Definition not staged -- fields inferred from usage |
| Franchise Store Master | SFCSTR | Franchise ID + School Number | Franchise store location name source for the Cmd03 search and franchise school break headings. Definition not staged -- fields inferred from usage |
| Course Unit Master | SGMCCU | Course Unit | Supplies course description, course unit short name and course number for each schedule |
| Course Master | SGMCCT | Course Number | Supplies course short name and fee term code |
| Fee Term Master | SGMFTM | Fee Term Code | Supplies "No. Of Month Charge" -- the number of months the course fee covers |
| Screen Header Control | MENUCTL | Fixed control record | Standard screen header control; read once at start-up, chain failure untested |

## 2. ERD Diagrams

### Figure 4 -- Web New Schedule Data Model

> **Figure 4 -- Web New Schedule Data Model**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE {
        string ScheduleMonth PK "Schedule YYYYMM, print scan key"
        string SchoolId "Franchise value, 1 means Yamaha"
        string SchoolNumber "School or store number"
        string SchoolName "School name as held on the schedule"
        string CourseUnit "Course unit number"
        date ScheduleDate "Schedule date, internal YMD"
        string ScheduleDay "Day code 1 to 7"
        string StartTime "Schedule start time"
        string EndTime "Schedule end time"
        decimal CourseFee "Course fee"
        decimal GstRate "GST rate in percent"
        string SchoolType "School type flag"
        string RecordStatus "A active, C upload completed"
        date WebPublishDate "Web publish date"
        date WebRemoveDate "Web remove date"
        string CourseUnitCode "Course unit code"
        string ClassNumber "Class number"
    }
    STORE {
        string StoreNumber PK "Store number"
        string StoreName "Store name"
    }
    FRANCHISE {
        string FranchiseId PK "Franchise ID, definition not staged"
        string FranchiseDescription "Franchise description, inferred from usage"
    }
    FRANCHISE_STORE {
        string FranchiseId PK "Franchise ID, definition not staged"
        string StoreNumber "School number, definition not staged"
        string LocationDescription "Location name, inferred from usage"
    }
    COURSE_UNIT {
        string CourseUnit PK "Course unit number"
        string CourseNumber "Course number"
        string Description "Course unit description"
        string ShortName "Course unit short name"
    }
    COURSE {
        string CourseNumber PK "Course number"
        string CourseDescription "Course description"
        string CourseShortName "Course short name"
        string FeeTermCode "Fee term code"
    }
    FEE_TERM {
        string FeeTermCode PK "Fee term code"
        string FeeTermDescription "Fee term description"
        string StartingMonth "Starting month"
        string MonthsCharged "No. of month charge"
    }
    SCREEN_HEADER {
        string ControlRecord "Fixed screen header control record"
    }
    COURSE ||--o{ COURSE_UNIT : "contains course units"
    FEE_TERM ||--o{ COURSE : "prices courses"
    COURSE_UNIT ||--o{ WEB_SCHEDULE : "scheduled by course unit"
    FRANCHISE ||--o{ FRANCHISE_STORE : "has stores"
    WEB_SCHEDULE }o--|| FRANCHISE : "belongs to franchise"
    WEB_SCHEDULE }o--|| STORE : "Yamaha school name source"
    WEB_SCHEDULE }o--|| FRANCHISE_STORE : "franchise school name source"
```

## 3. Entity Definitions

### 3.1 Web Class Schedule (SGMWSD)

File text: "WMT Class Schedule". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf`. Key order: Schedule Month, School ID, School Number, Course Unit Code, Schedule Date, Start Time.

| Field | Type | Business meaning |
|---|---|---|
| SGWMTH | 6 0 | Schedule YYYYMM -- first key field; the print run scans this month only |
| SGWSID | 3 0 | School ID -- holds the franchise value; 1 means Yamaha school |
| SGWSTR | 3 0 | School Number -- matched against the entered School/Store filter |
| SGWSNM | 40 | School Name as held on the schedule |
| SGWCRS | 6 0 | Course Unit -- chain key into the Course Unit Master |
| SGWDTE | 8 0 | Schedule Date (internal YMD); printed as DMY |
| SGWDAY | 1 0 | Schedule Day code 1-7; printed as MONDAY..SUNDAY |
| SGWSTM | 4 0 | Schedule Start Time |
| SGWETM | 4 0 | Schedule End Time |
| SGWFEE | 7 2 | Course Fee -- base of the fee computation |
| SGWGST | 5 2 | GST Rate in percent; divided by 100 at print time |
| SGWTYP | 1 | School Type -- 1 selects the Yamaha store-master name path |
| SGWSTS | 1 | Record Status -- matched against the Record Status filter (A/C) |
| SGWCDT | 8 0 | Created Date |
| SGWCTI | 6 0 | Created Time |
| SGWCID | 5 0 | Created By |
| SGWUDT | 8 0 | Updated Date |
| SGWUTI | 6 0 | Updated Time |
| SGWUID | 5 0 | Updated By |
| SGWPDT | 8 0 | Web Publish Date |
| SGWRDT | 8 0 | Web Remove Date |
| SGWCUN | 8 | Course Unit Code |
| SGWCLS | 8 0 | Class Number -- added by the 061223 change noted in the program header |

### 3.2 Store Master (TBLSTR)

File text: "MMS Store Table". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3S 0 | Store Number -- key; the entered School/Store value |
| STRNAM | 30 | Store Name -- shown as the resolved school name (Cmd02 search and Yamaha school break headings) |

### 3.3 Franchise Master (SFCMST)

Definition NOT staged -- field names below are inferred from usage in SWS549.RPG only: Unable to determine from source code for anything beyond these usages.

| Field | Type | Business meaning |
|---|---|---|
| Franchise ID (used as chain key FID) | numeric | Franchise identifier; validated for existence before printing |
| SFFRDS | character | Franchise description -- shown as the resolved franchise name |

### 3.4 Franchise Store Master (SFCSTR)

Definition NOT staged -- field names below are inferred from usage in SWS549.RPG only: Unable to determine from source code for anything beyond these usages.

| Field | Type | Business meaning |
|---|---|---|
| Franchise ID (chain key part 1, FID) | numeric | Franchise identifier combined with the school number |
| School Number (chain key part 2, SCHSTR or record SGWSTR) | numeric | Store/school number within the franchise |
| SFLOCD | character | Location description -- shown as the resolved school name for franchise schedules and break headings |

### 3.5 Course Unit Master (SGMCCU)

File text: "Course Unit Master". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | 6 0 | Course Unit -- key; chained with the schedule's course unit value |
| SGUDSC | 40 | Description -- printed as the course name column |
| SGUSNM | 8 | Short Name -- printed course unit short name |
| SGCNUM | 6 0 | Course Number -- chain key into the Course Master |

### 3.6 Course Master (SGMCCT)

File text: "Course Master File". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM | 6 0 | Course Number -- key |
| SGCSNM | 8 | Course Short Name -- printed course short name |
| SGCFTM | 2 0 | Fee Term Code -- chain key into the Fee Term Master |

### 3.7 Fee Term Master (SGMFTM)

File text: "School Fee Term Table". Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMFTM.pf`. Used fields only:

| Field | Type | Business meaning |
|---|---|---|
| SFTCHC | 2 0 | Fee Term Code -- key |
| SFTMNU | 2 0 | No. Of Month Charge -- the months multiplier of the total amount |
| SFTDSC | 40 | Fee Term Description |
| SFTSTN | 2 0 | Starting Month |

### 3.8 Screen Header Control (MENUCTL)

File text: screen header control file. Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`. The program opens, chains the single fixed control record and closes it at start-up; the chain-failure indicator is never tested, so a missing control record is silently ignored. The screen references two of its fields (screen control counter and screen control field) for the standard header area.

## 4. Relationship Descriptions

1. COURSE contains COURSE_UNIT: each course unit belongs to one course (SGMCCU.SGCNUM -> SGMCCT.SGCNUM, chain, not-found tolerated).
2. FEE_TERM prices COURSE: each course carries one fee term code (SGMCCT.SGCFTM -> SGMFTM.SFTCHC, chain, not-found tolerated); the fee term supplies the months multiplier.
3. COURSE_UNIT schedules WEB_SCHEDULE: each schedule references one course unit (SGMWSD.SGWCRS -> SGMCCU.SGUNUM, chain, not-found tolerated).
4. FRANCHISE has FRANCHISE_STORE: a franchise owns many stores (logical; both masters keyed by franchise id + school number).
5. WEB_SCHEDULE belongs to FRANCHISE: the schedule's school ID holds the franchise value; the print filter requires equality with the entered Franchise ID.
6. WEB_SCHEDULE -- STORE: when the schedule's school type is 1 (Yamaha), the school name comes from the store master via the school number.
7. WEB_SCHEDULE -- FRANCHISE_STORE: for franchise records the school break heading name comes from the franchise store master via school ID + school number.
8. SCREEN_HEADER has no data relation to the schedule data; it only fills the standard screen header.

## 5. Key Design Notes

1. The scan is month-bounded: SGMWSD's key starts with Schedule YYYYMM, so the set-position/read-equal on the entered month reads exactly that month's records in key order and stops at the end of the month.
2. School ID doubles as the franchise value: 1 means Yamaha (store-master name path), any other value is a franchise id (franchise-store-master name path). The same dual meaning drives the validation branches and the break-heading name resolution.
3. The record-status filter domain is blank/A/C; the print loop compares the filter against the schedule's record status only when the filter is not blank.
4. GST is stored as a percentage on the schedule (e.g. 7.00) and divided by 100 at print time (half-adjusted); the months multiplier comes from the fee term master, not from the schedule.
5. SFCMST and SFCSTR definitions are not staged; their field names (franchise description, location description) are inferred from usage in SWS549.RPG and must be confirmed before migration.
6. The RPG contains no definition section: working fields (error text, resolved names, day name, months figure, fee accumulators) are referenced by name in calculations only; their sizes/types are not declared in the staged source (family-wide source style, also present in SGM580 and SWS580).
7. The print file SWS549RPO is declared as a printer file only; its record formats (header, school break, detail, footer) are defined in the unstaged PRTF member.

## 6. Known Gaps and Migration Notes

1. SFCMST, SFCSTR and SWS549RPO definitions are not staged: "Unable to determine from source code" for their exact field layouts, lengths and the printout column structure.
2. SWS551 (Cmd04 schedule enquiry target) is not staged; the relationship between the web schedule data and that enquiry cannot be determined from source code.
3. The sibling modules S710 (SGMWSDL5 list file) and S711 reference other access paths of the same schedule data; the exact relationship between SGMWSD and those views cannot be determined from the staged source of this module.
4. MENUCTL is a shared screen-header control file; its record content is fixed housekeeping, not business data.
5. The months multiplier is not stored per schedule: any migration that keeps fee totals must recompute them from the fee term master, and must handle the stale-multiplier defect documented in the wiki.

## 7. Diagram File Index

| Figure | File name | Mermaid source location |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Business Rules Wiki section 5; FS section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | FS section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | FS section 19 |
| Figure 4 -- Web New Schedule Data Model | diagrams/fig4_erd.jpg | This document, section 2; FS section 12.4 and 9A |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS549 (S No 712), built from staged SWS549CL.CLP + SWS549.RPG + SWS549FM.DSPF and the companion file definitions staged in _SUBPROGRAMS (SGMWSD, TBLSTR, SGMCCU, SGMCCT, SGMFTM, MENUCTL) |

---

*End of ERD -- Print Web New Schedule Listing (SWS549, S No 712)*

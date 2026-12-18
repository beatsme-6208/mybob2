# Extract Teaching Day/Course/AvgHrs
## Entity Relationship Diagram (Business View)

> **Module:** Extract Teaching Day/Course/AvgHrs (STC833CL / STC833)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STC833FM, TBLSTR, SGMBSE, MENUPRF, WRKDPT, WRKDLC, MENUCTL, TBLFLD, OPTIONS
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
| School | TBLSTR | STRNUM | Validates an entered school base; name lookup |
| Course Base | SGMBSE | SGBNUM | Validates an entered course base; description lookup |
| User Menu Preference | MENUPRF | MENPRF | Resolves the education user number for the signed-on user |
| School Selection (work file) | WRKDLC | WSTORE + WDEPT | Holds the selected school(s) for the batch job (private member) |
| Course Base Selection (work file) | WRKDPT | ASNUM + IDEPT + ISDEPT + ICLAS + ISCLAS + INUMBR | Holds the selected course base(s) for the batch job (private member) |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |
| Code Table | TBLFLD | TBLNAM + TBLVAL | Validates the teaching group (partition STCGRP) |
| System Option | OPTIONS | CTLQS# | Question 9322 -- target job queue for the batch job |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_SELECTION : "selected into"
    COURSE_BASE ||--o{ COURSE_BASE_SELECTION : "selected into"
    USER_MENU_PREFERENCE }o--|| SCHOOL : "user works in"
    CODE_TABLE ||--o{ REPORT_SELECTION : "validates group in"
    SYSTEM_OPTION ||--o| BATCH_JOB_SUBMISSION : "routes job to"

    SCHOOL {
        number SchoolNumber
        string SchoolName
    }
    COURSE_BASE {
        number CourseBaseNumber
        string Description
        string ShortName
        char Status
    }
    USER_MENU_PREFERENCE {
        string UserProfile
        number UserNumber
        string UserJobQueueOverride
    }
    SCHOOL_SELECTION {
        number School
        number Department
    }
    COURSE_BASE_SELECTION {
        number CourseBase
        number Department
        number SubDepartment
    }
    CODE_TABLE {
        string PartitionName
        string CodeValue
        string Description
        char IsDefault
    }
    SYSTEM_OPTION {
        number OptionNumber
        string Description
        string AlphaValue
    }
    REPORT_SELECTION {
        number ReportMonth
        char SchoolFlag
        char CourseBaseFlag
        string Group
        date RunAtDate
        time RunAtTime
    }
    BATCH_JOB_SUBMISSION {
        string JobName
        string JobQueue
    }
```

Note: REPORT_SELECTION and BATCH_JOB_SUBMISSION are not physical files; they
represent the in-program selection state and the job submission that carry
the selections to the background job.

## 3. Entity Definitions

### 3.1 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3S 0 | School (store) number -- key |
| STRNAM | 30 | School name |

Only the fields used by this module are listed; the staged DDS contains the
full store master layout.

### 3.2 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | 3 0 | Course base number -- key |
| SGBSBS | 3 0 | Sub-base number |
| SGBCAT | 3 0 | Category number |
| SGBSCT | 3 0 | Sub-category number |
| SGBBSD | 40 | Course base description |
| SGBSNM | 8 | Course base short name |
| SGBSTS | 1 | Course base status |

### 3.3 User Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10 | User profile (signed-on IBM i user) -- key |
| MENDEF | 6 | Default menu |
| MENJBD | 10 | Default job description |
| MENPRQ | 10 | Override print queue |
| MENUJQ | 10 | User override job queue |
| MENCMP | 3S 0 | Default G/L company |
| MENUSR | 5 0 | Education user number |

### 3.4 School Selection (WRKDLC)

Shared work file reused for this module; one private member per run.

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | 3 0 | Selected school number -- key part 1 |
| WDEPT | 3 0 | Billing department (not used by this module) -- key part 2 |
| WCHARG | 9 2 | Total charges (not used by this module) |
| WCAMTD | 9 2 | Type D charges (not used by this module) |
| WCAMTT | 9 2 | Type T charges (not used by this module) |
| WCAMTO | 9 2 | Type O charges (not used by this module) |

### 3.5 Course Base Selection (WRKDPT)

Shared work file reused for this module; one private member per run.

| Field | Type | Business meaning |
|---|---|---|
| ASNUM | 3 0 | Selected course base number -- key part 1 |
| IDEPT | 3 0 | Billing department (written as 0) -- key part 2 |
| ISDEPT | 3 0 | Billing sub-department (written as 0) -- key part 3 |
| ICLAS | 3 0 | Class (written as 0) -- key part 4 |
| ISCLAS | 3 0 | Sub-class (written as 0) -- key part 5 |
| INUMBR | 3 0 | Number (written as 0) -- key part 6 |

### 3.6 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

### 3.7 Code Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| TBLNAM | 6 | Partition name (STCGRP for this module) -- key part 1 |
| TBLVAL | 6 | Code value -- key part 2 |
| TBLDSC | 35 | Description |
| TBLDEF | 1 | Y if default value |

### 3.8 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | 4S 0 | Question/option number (9322 for this module) -- key |
| CTLQDS | 60 | Option description |
| CTLQST | 1 | Option status |
| CTLQNV | 10S 3 | Numeric value |
| CTLQED | 1 | Edit code |
| CTLQAL | 10 | Alpha value (job queue name for 9322) |

## 4. Relationship Descriptions

- **SCHOOL to SCHOOL_SELECTION**: when a single school is entered it is
  validated against TBLSTR and written as one row (WSHARE = school number) in
  the private WRKDLC member. When the school multi-selection subfile is used,
  SST632 writes the chosen schools to the same member.
- **COURSE_BASE to COURSE_BASE_SELECTION**: an entered course base is
  validated against SGMBSE and written as one row (ASNUM = course base number,
  other key parts 0) in the private WRKDPT member.
- **USER_MENU_PREFERENCE to SCHOOL**: the signed-on user profile resolves to
  an education user number (MENUSR) which identifies the user for the run.
- **CODE_TABLE to REPORT_SELECTION**: the group value is looked up in the
  STCGRP partition; the default ('?') is resolved through the TBLF03 default
  lookup and the description through the TBLF04 lookup.
- **SYSTEM_OPTION to BATCH_JOB_SUBMISSION**: option 9322 supplies the job
  queue name used by SBMJOB.

## 5. Key Design Notes

- WRKDPT and WRKDLC are generic shared work files (their DDS headers
  reference INVMST and delivery-charge text respectively). This module
  reuses them with a private member per run (MBRGET roll name, OVRDBF) so
  concurrent users never share selection data.
- The selection state that is NOT written to a file (report month, school
  flag Y/N, course base flag Y/N, group, run at date/time) is passed to the
  batch job as CALL parameters.
- MENUCTL is opened, record 1 is chained, and the file is closed again -- it
  is a one-record control file.

## 6. Known Gaps and Migration Notes

- The batch job STC834JQ (consumer of the work-file members) is Not found in
  staging; its file usage cannot be documented here.
- The all-schools / all-course-bases rows that a legacy version wrote to the
  work files are commented out; the "all" case is now conveyed only by the
  Y/N flag parameters.
- When migrating, the two generic work files should be replaced by a
  purpose-built selection table or a structured request message.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation of staged source |

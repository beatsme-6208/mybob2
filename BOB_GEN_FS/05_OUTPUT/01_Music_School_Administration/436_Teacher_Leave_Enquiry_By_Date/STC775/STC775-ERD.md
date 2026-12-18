# Teacher Leave Enquiry By Date
## Entity Relationship Diagram (Business View)
> **Module:** Teacher Leave Enquiry By Date (STC775CL / STC775)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCMST, STCRELLA, STCAPL, MENUCTL, MENUPRF, SZDAYC, SAPLVT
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
| Teacher Master | STCMST | Teacher number | Existence check for the entered teacher; class-teacher lookup for the replacing teacher |
| Teacher Relief Leave | STCRELLA | Teacher number + relief date | Enquiry result set -- the relief leave records listed |
| Leave Application | STCAPL | Application number | Supplies leave type and application date for each relief record |
| Menu Control | MENUCTL | Control record | Menu strip fields (controller, screen help) |
| Menu Profile | MENUPRF | User id | Signed-on user number used for authority checks |
| Day Code Table | SZDAYC | Day code | Valid/active day codes for the applied-day filter and list |
| Leave Type Table | SAPLVT | Leave type | Valid leave types for the leave-type filter list |

## 2. ERD Diagrams

### Figure 4 -- Teacher Leave Enquiry By Date (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_RELIEF_LEAVE : "is relieved on"
    TEACHER_RELIEF_LEAVE }o--|| LEAVE_APPLICATION : "arises from"
    MENU_PROFILE ||--o{ TEACHER_RELIEF_LEAVE : "checks access to"
    DAY_CODE_TABLE ||--o{ TEACHER_RELIEF_LEAVE : "classifies day of"
    LEAVE_TYPE_TABLE ||--o{ LEAVE_APPLICATION : "classifies type of"
    TEACHER_MASTER {
        string TeacherNumber "enquiry key"
        string TeacherName "resolved via name lookup"
    }
    TEACHER_RELIEF_LEAVE {
        string TeacherNumber "key part 1"
        date ReliefDate "key part 2 - range filter"
        string ClassNumber "optional exact-match filter"
        string ClassStatus "voided records hidden"
        string AppliedDay "optional filter"
        string StartStr "class start"
        string EndStr "class end"
        string Room "class room"
        string ReplaceTeacher "replacing teacher number"
        string ReplacedTeacherName "resolved via name lookup"
        date LeaveAppliedDate "upper range bound"
        string LeaveApplicationNumber "link to application"
        string LeaveApplicationSeq "link to application"
        string School "row-level authority check"
    }
    LEAVE_APPLICATION {
        string ApplicationNumber "key"
        string ApplicationSeq "key"
        string LeaveType "optional filter"
        date ApplicationDate "shown on row"
    }
    MENU_PROFILE {
        string UserId "signed-on user"
        string UserNumber "authority check input"
    }
    DAY_CODE_TABLE {
        string DayCode "filter value"
        string Description "shown beside code"
        string ActiveFlag "only active codes accepted"
    }
    LEAVE_TYPE_TABLE {
        string LeaveType "filter value"
    }
```

## 3. Entity Definitions

### 3.1 Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric (5) | Primary key; the teacher being enquired on |
| Teacher name | Text | Displayed as "Teacher On Leave"; resolved through the SST508 name lookup, not from the master record itself |

### 3.2 Teacher Relief Leave (STCRELLA)

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric (5) | First key part; SETLL starts at the entered teacher and Date From |
| Relief date | Numeric date | Second key part; drives range order and listing |
| Leave-applied date | Numeric date | Upper bound of the displayed range (amended 14 Apr 2015) |
| Class number | Numeric | Optional exact-match filter |
| Class status | Char | 'V' = voided; voided records are never listed |
| Applied day code | Char | Optional filter; validated against SZDAYC |
| Class start / end strings | Numeric | Class start and end times shown on the row |
| Room | Char | Class room shown on the row |
| Replacing teacher number | Char | Passed to the name lookup for the "Teacher Name" column |
| Leave application number / sequence | Numeric | Link to the leave application for detail |
| School | Numeric | Input to the SGM527 row-level access check |

### 3.3 Leave Application (STCAPL)

| Field | Type | Business meaning |
|---|---|---|
| Application number | Numeric | Key; chained from the relief record's application number |
| Application sequence | Numeric | Key; part of the detail call parameters |
| Leave type | Char (2) | Shown on the row; subject to the leave-type filter |
| Application date | Numeric date | Shown as the "Applied Date" column |

### 3.4 Menu Control (MENUCTL) / Menu Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Controller field | Char | Menu strip controller shown at top of screen |
| Screen help fields | Char | Command help lines (SCRN3 control record) |
| User id | Char | Signed-on user; chained to obtain the user number |
| User number | Numeric | Input to SGM527 row-level authority checks |

### 3.5 Day Code Table (SZDAYC) and Leave Type Table (SAPLVT)

| Field | Type | Business meaning |
|---|---|---|
| Day code / leave type | Char (6) | Filter values; '?' triggers a list retrieval (TBLF03) |
| Description | Text (35) | Day-code description shown on screen |
| Active flag | Char (1) | 'Y' = active; TBLF04 validation rejects inactive codes |

## 4. Relationship Descriptions

- A **Teacher** has many **Relief Leave** records; the enquiry is always anchored on one
  teacher number (key part 1 of the relief-leave key).
- Each **Relief Leave** record arises from at most one **Leave Application** (application
  number + sequence). The link is optional in practice: if the application cannot be chained,
  the row still displays with blank leave type and application date.
- The **Leave Application** carries a **Leave Type** classified by the SAPLVT table.
- Each **Relief Leave** record is classified by a **Day Code** (SZDAYC) and belongs to a
  **School** used for row-level access checking against the signed-on **Menu Profile** user.

## 5. Key Design Notes

- The relief-leave file is keyed (teacher number, date); the enquiry positions with SETLL on
  the teacher and Date From, then reads forward until the leave-applied date passes Date To.
- All filtering (class, day, leave type) is done in the read loop, not by the file key.
- Authority is enforced per displayed row, not per file open.

## 6. Known Gaps and Migration Notes

- STCAPL, STCRELLA and STCMST field layouts are inferred from the program's field usage; the
  physical DDS/LF definitions were not staged. Full record layouts: "Unable to determine from
  source code."
- SZDAYC and SAPLVT are accessed only through TBLF03/TBLF04; their file structures are not
  staged.
- STC732 (detail viewer) and SST508 (name lookup) behaviour beyond their call interfaces is
  not staged.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources |
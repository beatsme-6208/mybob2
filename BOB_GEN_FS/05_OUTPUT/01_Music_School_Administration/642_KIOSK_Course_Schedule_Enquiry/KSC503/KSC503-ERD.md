# KIOSK Course Schedule Enquiry
## Entity Relationship Diagram (Business View)
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

Entity relationship view for the KIOSK Course Schedule Enquiry module. The module
is read-only: every entity below is referenced for display purposes only; KSC503
performs no create, update or delete on any of them. Entity names use
UPPER_SNAKE case and map to the physical/logical files opened by the program.
The diagram block is a Mermaid `erDiagram` placeholder and is not rendered to an
image in this document set.

Field attributes are the business-level fields visible in the staged source and
display file; a physical file may contain further fields not used by this module.

## 1. Entities

| Entity | File | Role in this module |
|---|---|---|
| KIOSK_SCHED_HEADER | KSCKSH | Course list source: one row per school and course offering on the KIOSK, with course code, course description and the birth-date window. Keyed by school + course (SETLL), read forward. |
| KIOSK_SCHED_DETAIL | KSCKSD | Class list source: one row per class schedule line (school, course, day/time), with class number, course unit, start date, day code, times, fee/GST amounts, payment period and capacity counts. Keyed by school + course (SETLL), read forward. |
| KIOSK_SCHED_DETAIL_BY_CLASS | KSCKSDL1 (logical on KSCKSD) | Alternative key of KIOSK_SCHED_DETAIL by class number; used to fetch the full schedule line for the selected class on the detail screen. |
| COURSE_MASTER | SGMCCT (via logical SGMCCTL1) | Course short name and description; used to validate the entered course (key on short name) and to echo the course description. |
| COURSE_UNIT | SGMCCU (via logical SGMCCUL1) | Course unit description shown on the schedule detail screen (key on unit short name). |
| STORE_MASTER | TBLSTR | School/store name; used for the pre-loaded school, the entered school and each listed school. |
| SCHOOL_USER | SCHUALL1 | Association of a user to a school (with a flag); used at start-up to pre-load the user's own school. |
| USER_MASTER | SCHUSR | User/teacher name; used to resolve the created-by and updated-by names on the detail screen (key on user number). |
| MENU_USER_PREF | MENUPRF | The signed-in user's preference record; its presence selects which user number is used for the per-school authority checks. |
| SCREEN_CONTROL | MENUCTL | Screen control text shown in the screen header and in the command area. |
| DAY_CODE_TABLE | table "SZDAYC" (via TBLF04 lookup) | Day-code to day-of-week text lookup used on the detail screen. |
| CURRENT_DATE | via DAT508 / DAT507 | System date with century, obtained and converted for display; not a stored entity. |

## 2. Relationships

| From | To | Relationship | Basis in source |
|---|---|---|---|
| KIOSK_SCHED_HEADER | KIOSK_SCHED_DETAIL | One header offering has zero or more schedule detail lines for the same school + course | Both files are positioned by the same school+course key (KSCSH / KSCSD keylists) |
| KIOSK_SCHED_DETAIL | KIOSK_SCHED_DETAIL_BY_CLASS | Same rows, additional key by class number | KSCKSDL1 is a logical file on KSCKSD |
| KIOSK_SCHED_HEADER | COURSE_MASTER | Header row references a course by short name | CHAIN SGMCCTL1 by short name for validation/description |
| KIOSK_SCHED_DETAIL | COURSE_UNIT | Detail row references a course unit by unit code | CHAIN SGMCCUL1 by unit on the detail screen |
| KIOSK_SCHED_HEADER | STORE_MASTER | Header row references a school by school number | CHAIN TBLSTR by school number |
| KIOSK_SCHED_DETAIL | STORE_MASTER | Detail row references a school by school number | CHAIN TBLSTR by school number |
| KIOSK_SCHED_DETAIL | DAY_CODE_TABLE | Detail row references a day code | TBLF04 lookup on table "SZDAYC" |
| KIOSK_SCHED_DETAIL | USER_MASTER | Detail row stores created-by and updated-by user numbers | CHAIN SCHUSR by user number |
| MENU_USER_PREF | USER_MASTER | Preference record is keyed by the signed-in user | CHAIN MENUPRF by user identifier |
| SCHOOL_USER | STORE_MASTER | Association row references the user's school | CHAIN SCHUALL1 then CHAIN TBLSTR |

## 3. Entity Relationship Diagram (Mermaid, placeholder)

```mermaid
erDiagram
    KIOSK_SCHED_HEADER ||--o{ KIOSK_SCHED_DETAIL : "lists classes by school and course"
    KIOSK_SCHED_DETAIL ||--|| KIOSK_SCHED_DETAIL_BY_CLASS : "same rows keyed by class"
    KIOSK_SCHED_HEADER }o--|| COURSE_MASTER : "references course by short name"
    KIOSK_SCHED_DETAIL }o--|| COURSE_UNIT : "references course unit"
    KIOSK_SCHED_HEADER }o--|| STORE_MASTER : "references school"
    KIOSK_SCHED_DETAIL }o--|| STORE_MASTER : "references school"
    KIOSK_SCHED_DETAIL }o--|| DAY_CODE_TABLE : "references day code"
    KIOSK_SCHED_DETAIL }o--|| USER_MASTER : "created and updated by user"
    MENU_USER_PREF }o--|| USER_MASTER : "keyed by signed-in user"
    SCHOOL_USER }o--|| STORE_MASTER : "user school association"

    KIOSK_SCHED_HEADER {
        KSHTRN school_number
        KSHCSN course_short_name
        KSHCDS course_description
        KSHBDF birth_date_from
        KSHBDT birth_date_to
    }
    KIOSK_SCHED_DETAIL {
        KSDTRN school_number
        KSDCSN course_short_name
        KSDCLS class_number
        KSDCSU course_unit
        KSDSDT class_start_date
        KSDDCD day_code
        KSDSTH start_time
        KSDENH end_time
        KSDCSA course_fee_net
        KSDCGS course_fee_gst
        KSDRGA reg_fee_net
        KSDRGS reg_fee_gst
        KSDDPA deposit_net
        KSDDGS deposit_gst
        KSDPYP payment_period
        KSDALC allocated_count
        KSDRGC registered_count
        KSDRSC reserved_count
        KSDBLC balance_count
        KSDBDF birth_date_from
        KSDBDT birth_date_to
        KSDCTY course_type
        KSDCCD created_date
        KSDCCH created_time
        KSDCCM created_by
        KSDCUD updated_date
        KSDCUH updated_time
        KSDCUM updated_by
    }
    KIOSK_SCHED_DETAIL_BY_CLASS {
        KSDCLS class_number
    }
    COURSE_MASTER {
        SGCSNM course_short_name
        SGCDSC course_description
    }
    COURSE_UNIT {
        SGUSNM course_unit
        SGUDSC unit_description
    }
    STORE_MASTER {
        STRNUM school_number
        STRNAM school_name
    }
    SCHOOL_USER {
        INUSR user_number
        STRNUM school_number
        FLAG active_flag
    }
    USER_MASTER {
        USRNUM user_number
        SCHNAM user_name
    }
    MENU_USER_PREF {
        USERID signed_in_user
        MENUSR user_number
    }
    SCREEN_CONTROL {
        CTLCTR control_text
    }
    DAY_CODE_TABLE {
        TBLVAL day_code
        TBLDSC day_text
    }
```

## 4. Notes

- KSC503 opens KIOSK_SCHED_HEADER, KIOSK_SCHED_DETAIL (and its logical
  KIOSK_SCHED_DETAIL_BY_CLASS), COURSE_MASTER, COURSE_UNIT, STORE_MASTER,
  SCHOOL_USER, USER_MASTER, MENU_USER_PREF and SCREEN_CONTROL all read-only.
  The day-code table is not an opened file; it is read through the TBLF04 lookup
  program (table "SZDAYC").
- No entity in this module is written by KSC503. The module's data model is
  owned by the KIOSK course schedule maintenance side of the system (outside
  this module's staged source).
- Attribute names above use the file field names for traceability; business names
  are shown alongside where they differ.

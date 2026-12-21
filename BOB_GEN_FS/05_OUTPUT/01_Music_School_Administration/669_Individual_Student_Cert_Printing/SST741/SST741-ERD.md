# Individual Student Cert Printing

## Entity Relationship Diagram (Business View)

> **Module:** Individual Student Cert Printing (SST741CL / SST741)
> **System:** Yamaha Music (Asia) AS/400 -- Music School Administration
> **Source Libraries:** BIBASSRC/SCSRC (program and screen), BIBASSRC/CTLSRC (shared utilities), records read from the school data files
> **Physical files read:** MENUCTL, SSTMSX, SSTMTM, SGMCLS, SGMCCU, SGMCCUL1, SGMCLJ, SGMCLJL1, TBLSTR, certificate type table SGUCTY, system options OPTIONX (via utilities)
> **Physical files written:** SSTCPH (certificate header), SSTCPD (certificate detail)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | Resolved by the security program SGM580; no file read here | User ID / school user number | Signed-in user; entry access gate; the user number is stored on the certificate request |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Screen titles and the user level this function requires; read once at start-up |
| STUDENT | SSTMSX (student master, extended) | Student number | Supplies the student name shown on the screen and proves the student exists |
| STUDENT_CLASS | SSTMTM (student movement / class record) | Student number + class number + class start date | Proves the student was in the class; supplies the completion date |
| CLASS | SGMCLS (class master) | Class number | Confirms the class exists; supplies the class's course unit and store |
| COURSE_UNIT | SGMCCU (course unit master) | Course unit number | Confirms the class's course unit and supplies its short code |
| COURSE_UNIT_BY_CODE | SGMCCUL1 (course unit master keyed by short code) | Course unit short name | Finds a course unit from the code the user typed; checks its certificate type |
| CLASS_SUBJECT_SCHEDULE | SGMCLJ (class subject) | Class number + day + start date + start time | Supplies the teacher for the printing month |
| CLASS_SUBJECT_BY_DATE | SGMCLJL1 (class subject, reversed date order) | Class number + end date + start date | Fallback teacher: the class's last scheduled subject |
| STORE | TBLSTR (store master) | Store number | Validity check on the class's store number |
| CERTIFICATE_TYPE | SGUCTY code table, read through utilities TBLF03 / TBLF04 | Type code | Certificate type description and validity |
| SYSTEM_OPTIONS | OPTIONX, read through utility DAT506 | Unable to determine from source code | Valid year range for the printing month |
| CERTIFICATE_REQUEST | SSTCPH (certificate header) | Certificate number | One header record per accepted request; written, never updated |
| CERTIFICATE_REQUEST_LINE | SSTCPD (certificate detail) | Certificate number (plus student / class) | One detail line per accepted request; written, never updated |
| TEACHER | Not read by this module | Teacher number | Only the teacher number is copied onto the certificate line; the teacher master is never read |

---

## 2. ERD Diagrams

### 2.1 Master data read by the module

```mermaid
flowchart TD
    U[USER signed-in school user] --> MC[MENU_CONTROL menu titles and required user level]
    U --> SA[SCHOOL SECURITY CHECK program SGM580]
    SA --> SC[Certificate entry screen]
    SC -->|Cmd 02 class search| S604[STUDENT_CLASS_ENQUIRY helper program SST604]
    S604 --> ST[STUDENT]
    S604 --> CL[CLASS]
    SC --> ST
    SC --> CL
    CL --> CU[COURSE_UNIT]
    CU -->|short code lookup| CUC[COURSE_UNIT_BY_CODE]
    SC --> SCTY[CERTIFICATE_TYPE table SGUCTY]
    SC --> OPT[SYSTEM_OPTIONS valid year range]
    SC --> SCLS[STUDENT_CLASS movement record]
    CL --> CSS[CLASS_SUBJECT_SCHEDULE]
    CSS --> CSB[CLASS_SUBJECT_BY_DATE fallback]
    CL --> STR[STORE]
```

### 2.2 Entity relationship diagram -- logical view

```mermaid
erDiagram
    USER ||--o{ CERTIFICATE_REQUEST : "raises"
    STUDENT ||--o{ STUDENT_CLASS : "is enrolled in"
    CLASS ||--o{ STUDENT_CLASS : "contains"
    CLASS }o--|| COURSE_UNIT : "is taught as"
    COURSE_UNIT ||--o{ CERTIFICATE_REQUEST_LINE : "is certified for"
    CERTIFICATE_TYPE ||--o{ COURSE_UNIT : "classifies"
    CERTIFICATE_TYPE ||--o{ CERTIFICATE_REQUEST : "is type of"
    CERTIFICATE_REQUEST ||--o{ CERTIFICATE_REQUEST_LINE : "lists"
    CLASS ||--o{ CLASS_SUBJECT_SCHEDULE : "is timetabled by"
    STORE ||--o{ CLASS : "owns"
    STUDENT ||--o{ CERTIFICATE_REQUEST_LINE : "is named on"

    STUDENT {
        numeric student_number
        string student_name
        string preferred_name
    }
    STUDENT_CLASS {
        numeric student_number
        numeric original_class_number
        numeric current_class_number
        numeric current_start_date
        numeric current_end_date
    }
    CLASS {
        numeric class_number
        numeric store_number
        numeric course_unit_number
        numeric schedule_start_date
        numeric schedule_end_date
        numeric actual_start_date
        numeric actual_end_date
    }
    COURSE_UNIT {
        numeric course_unit_number
        string short_name
        numeric certificate_type
        string description
    }
    CLASS_SUBJECT_SCHEDULE {
        numeric class_number
        string day_code
        numeric subject_start_date
        numeric subject_end_date
        numeric subject_number
        numeric teacher_number
    }
    CERTIFICATE_REQUEST {
        numeric certificate_number
        numeric print_year_month
        string certificate_type
        string request_status
        numeric request_date
        numeric completion_date
        numeric request_time
        numeric requested_by_user
    }
    CERTIFICATE_REQUEST_LINE {
        numeric certificate_number
        numeric store_number
        numeric class_number
        numeric student_number
        numeric course_unit_number
        string course_unit_code
        numeric teacher_number
        numeric class_record_count
        string name_print_option
    }
```

### 2.3 Write path (what the module creates)

```mermaid
flowchart TD
    OK[All checks passed and Cmd 06 or Cmd 07 pressed] --> HN[Read highest certificate number on CERTIFICATE_REQUEST]
    HN --> HW[Write one CERTIFICATE_REQUEST header status A]
    HW --> DW[Write one CERTIFICATE_REQUEST_LINE detail]
    DW --> J{Certificate type}
    J -->|A or G| P1[Call print program SST709 with certificate number]
    J -->|F| P2[Call print program SST848CL with certificate number]
    P1 --> CL2[Screen fields cleared]
    P2 --> CL2
```

---

## 3. Entity Definitions

### 3.1 USER

The signed-in school user. The controller asks the school security program
whether this user may use function SST741 for the school user group at the
minimum level held on the menu control record. The user's internal school user
number is passed into the certificate program and written to the certificate
header as "requested by".

### 3.2 MENU_CONTROL

The single system control record. It supplies the system name, the centred
system name and the screen name shown on the certificate screen, and it carries
the user level this function requires. It is opened, read once (record 1) and
closed at start-up. The key layout of the file is Unable to determine from
source code because no key field is used by this program.

### 3.3 STUDENT (student master, extended)

Read by student number. Supplies the student name shown on the screen and the
existence test ("Student Record not exist, please check !"). The staged
definition holds the student number, the student name and the preferred name;
the preferred name is what the certificate print program uses when the request
was raised with "Cmd 06 = Accept Print in Prefered Name".

### 3.4 STUDENT_CLASS (student movement / class record)

Read by the three-part key student number, class number and class start date.
It is the authoritative proof that a particular student attended a particular
class, and its current end date is the completion date used for the certificate
and for the "class has not completed" rule. Staged fields include the original
class number, the current class number, the current start date, the current end
date and movement/transaction details.

### 3.5 CLASS (class master)

Read by class number, twice: once during the class search and again when the
request is accepted. Supplies the class's course unit number and the store
number that is written to the certificate detail line, and it is the entry point
to the class subject schedules.

### 3.6 COURSE_UNIT and COURSE_UNIT_BY_CODE

The course unit master read two ways: by internal number (to describe the
class's own course unit) and by short name (to resolve what the administrator
typed). The short-name read is the one that checks the certificate type: the
course unit's own certificate type must equal the type entered on the screen.
The short name is written to the certificate detail line as the course unit
code.

### 3.7 CLASS_SUBJECT_SCHEDULE and CLASS_SUBJECT_BY_DATE

The class's subject timetables. The module walks all subject lines of the class
to find the one whose period covers the printing month, and reads the same file
in reverse date order when no subject covers the month. Both reads supply only
the teacher number.

### 3.8 STORE

Read by the class's store number purely as a validity check. The outcome of the
check is not used in what is written; see gap G3 in the Business Rules Wiki.

### 3.9 CERTIFICATE_TYPE (code table SGUCTY)

A maintained code table rather than a file this module opens: it is read through
the shared table utilities. It gives the printed description shown beside the
certificate type field and it is the final validity test for the type. The
staged source also shows the same table being used by an unreachable "?" browse
(see gap G5).

### 3.10 SYSTEM_OPTIONS

Not opened by this module; the shared year-range utility reads the options and
returns the from-year and to-year used to police the printing month, together
with the message text shown when the year is out of range.

### 3.11 CERTIFICATE_REQUEST (certificate header, file SSTCPH)

One record per accepted entry. Fields the module writes, in business terms:
certificate number, printing year/month, certificate type, status (always "A"
when created), request date, the student's class completion date, request time
and the requesting school user number. No DDS for this file is staged, so the
full record layout, any additional maintained-by/last-changed fields and any
later status values are Unable to determine from source code.

### 3.12 CERTIFICATE_REQUEST_LINE (certificate detail, file SSTCPD)

One record per accepted entry, carrying the certificate number of its header.
Fields the module writes: store number, class number, student number, course
unit number, course unit short code, teacher number, the count of student class
records found for that student and class, and the name print option -- "P" when
printed in the preferred name, "X" when printed in the NRIC name. As with the
header, the full record layout is Unable to determine from source code; the
field above for the name print option was added by the 19 Sep 2009 change.

### 3.13 TEACHER

Not an entity this module reads. Only the teacher number from the subject
schedule is copied forward. Whether the certificate print program resolves that
number into a name, and from which file, is Unable to determine from source
code.

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Business meaning |
|---|---|---|
| USER raises CERTIFICATE_REQUEST | one user, many requests | Every request carries the school user number of the person who raised it |
| STUDENT is enrolled in STUDENT_CLASS | one student, many class records | A student can appear in many classes over time; the certificate is for one of them |
| CLASS contains STUDENT_CLASS | one class, many students | A class is made up of student enrolments |
| CLASS is taught as COURSE_UNIT | many classes, one course unit | Many classes over time teach the same course unit |
| COURSE_UNIT classifies CERTIFICATE_TYPE | many course units, one type | A course unit belongs to exactly one certificate type; this drives the "Course Unit Code not exist for Certificate Type" rule |
| COURSE_UNIT is certified for CERTIFICATE_REQUEST_LINE | one course unit, many certificate lines | The same course unit is certified again and again |
| CERTIFICATE_REQUEST lists CERTIFICATE_REQUEST_LINE | one header, one or more lines | As written by this module, one acceptance creates exactly one line; whether other programs add lines to the same header is Unable to determine from source code |
| CLASS is timetabled by CLASS_SUBJECT_SCHEDULE | one class, many subject lines | Subject periods carry the teacher used on the certificate |
| STORE owns CLASS | one store, many classes | The store on the certificate line comes from the class |
| STUDENT is named on CERTIFICATE_REQUEST_LINE | one student, many lines | The line is for one student; the name itself is resolved by the print program |

---

## 5. Key Design Notes

1. **Dates are numeric, internal format year/month/day.** The screen shows
   day/month/year; conversion is done by the shared date utility every time a
   date crosses the screen boundary.
2. **The printing month is the join key of the whole module.** It must match the
   student's completion month, and it selects which subject timetable supplies
   the teacher. A wrong month therefore fails twice -- once as a rejection, once
   as a wrong teacher.
3. **The student class key is three parts.** Student number, class number and
   class start date. This is why the class search must be run before an entry can
   be accepted: the start date cannot be typed.
4. **Certificate numbers come from the data, not from a generator.** The highest
   existing number is read and one is added; there is no sequence object and no
   lock.
5. **Two alternate views of the same master.** SGMCCUL1 (course unit by short
   name) and SGMCLJL1 (class subject in reverse date order) are logical files
   over SGMCCU and SGMCLJ; in the logical model they are the same entities as
   their base tables, used for a different access path.
6. **Only inserts.** Both certificate files are write-only for this module -- no
   update, no delete, no read-back after writing.
7. **The certificate type table is shared.** The same SGUCTY table also holds the
   certificate type on every course unit master record, so a type code change is
   felt in two places at once.
8. **No teacher, printer or output entity in this module.** Everything about the
   physical certificate is downstream of the two print programs.

---

## 6. Known Gaps and Migration Notes

| Ref | Gap | Migration note |
|---|---|---|
| E1 | No DDS is staged for SSTCPH or SSTCPD, so the certificate master layout is known only from what this program writes. | Recover the record layout from the live file before designing a replacement; assume at least the fields listed in 3.11 and 3.12. |
| E2 | SST709 and SST848CL, which consume the records written here, are Not found. | The consumer contract (which fields drive which part of the certificate, and whether status is later updated) is Unable to determine from source code. |
| E3 | The name print option is a single character with values "P" and "X"; no other value is ever written. | Treat "X" as NRIC name, not as a delete or exclusion flag, when migrating. |
| E4 | The store validity check has no effect on the written data. | Either enforce it properly or drop it; keeping it as-is gives false assurance. |
| E5 | Certificate number generation is unguarded. | Replace with a real sequence or apply a lock during a rewrite. |
| E6 | The count written on the detail line counts student class records for student + class + start date, which for a single class is normally one; its intended business meaning is not documented in the source. | Confirm with the business before migrating; it is displayed as "number of certificates" in some print layouts. Unable to determine from source code. |
| E7 | SSTMTM is shared with the student movement modules; this module only reads it. | A change to the movement key (for example, allowing several start dates for the same class) breaks this module's three-part key. |
| E8 | The certificate type "?" browse implies the table browse utility can return codes one at a time; only the description lookup path is live. | If a replacement offers type selection, use a list of A / G / F with descriptions rather than reviving the dead browse. |

---

## 7. Diagram File Index

| Figure | Business content | Mermaid source in this document | Status |
|---|---|---|---|
| fig1 | Master data read by the module | section 2.1 | Mermaid only -- no image rendered in this markdown build |
| fig2 | Entity relationship diagram, logical view | section 2.2 | Mermaid only -- no image rendered in this markdown build |
| fig3 | Write path after acceptance | section 2.3 | Mermaid only -- no image rendered in this markdown build |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | First Business View v2 ERD for module S669, derived from staged program source and staged DDS |

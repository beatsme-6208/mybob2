# GIRO Student On Urgent Matters -Sch
## Entity Relationship Diagram (Business View)

> **Module:** GIRO Student On Urgent Matters -Sch (SST576CL / SST576)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMCLSL2, SSTMTML2, SSTPYM, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, TBLSTR, OPTIONE, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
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

---

## 1. Entity Overview

Eleven database files are accessed by the SST576 module. Eight are read-only reference or
configuration files; three are per-session work files prepared by the controller. The
household master *STHHD appears in the source F-spec but is disabled (commented out, 15122)
and is not accessed at runtime.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| SMS Template Master | MKTSMT | SCSRC (inferred) | Template number (33 used) | Supplies the fixed message frame (status must be 'A') |
| School Master | TBLSTR | CTLSRC/MMSRC | School number | Validates the School Base and supplies the school name |
| SMS School Contact | MKTSTE | SCSRC (inferred) | School number (sequential read) | School-type contacts; phone + name shown in the SMS |
| Class List | SGMCLSL2 | SCSRC (inferred) | School number (positioned) | Classes at the school that drive the student list |
| Student-Class Registration | SSTMTML2 | SCSRC (inferred) | Class number (positioned) | Per-class student enrolments with dates and payment period |
| Payment Record | SSTPYM | SCSRC (inferred) | Student number + sequence (chained) | GIRO/payment filter (found -> student skipped) |
| Student Master | SSTMSX | SCSRC (inferred) | Student number | Student name |
| Student Contact | SSTMST | SCSRC (inferred) | Student number | Student's personal handphone |
| Household Contact | SSTHHYL1 | SCSRC (inferred) | Household number (positioned) | Household phone fallback with contact role |
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183) | Supplies the school SMS balance (field at position 103) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Session Send Log | WRKLBL / WRKLBLL1 | -- | Multi-member (member per run) | Per-recipient send-log records; dedupe key (student number) |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | Per-recipient message records (student number + segments) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Classes, Enrolments, Payment Filter, Contacts, Session Work

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SMS_TEMPLATE_MASTER {
        numeric TemplateNumber PK
        string TemplateStatus
        string TemplateText
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    SMS_SCHOOL_CONTACT {
        numeric SchoolNumber FK
        string ContactType
        string ContactPhone
        string ContactName
    }
    CLASS_LIST {
        numeric ClassNumber PK
        numeric SchoolNumber FK
        date ClassStartDate
        date ClassEndDate
    }
    STUDENT_CLASS_REG {
        numeric StudentNumber
        numeric Sequence
        numeric ClassNumber FK
        numeric HouseholdNumber
        date EnrolStart
        date EnrolEnd
        date PaymentStart
        date PaymentEnd
    }
    PAYMENT_RECORD {
        numeric StudentNumber
        numeric Sequence
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string StudentName
    }
    STUDENT_CONTACT {
        numeric StudentNumber FK
        string Handphone
        numeric HouseholdNumber
    }
    HOUSEHOLD_CONTACT {
        numeric HouseholdNumber FK
        string Handphone
        string ContactType
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SESSION_SEND_LOG {
        numeric StudentNumber
        string StudentName
        string Handphone
        numeric SchoolNumber
    }
    SESSION_MESSAGE_FILE {
        numeric StudentNumber
        string MessageSegment1
        string ContactSegment
    }
    SCHOOL_MASTER ||--o{ CLASS_LIST : "classes located at"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "contacts registered for"
    CLASS_LIST ||--o{ STUDENT_CLASS_REG : "enrolments in class"
    STUDENT_CLASS_REG ||--o| PAYMENT_RECORD : "payment checked for"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_REG : "enrolled in"
    STUDENT_MASTER ||--o| STUDENT_CONTACT : "contact record for"
    STUDENT_CONTACT }o--o{ HOUSEHOLD_CONTACT : "falls back to"
    SMS_TEMPLATE_MASTER ||--|| SESSION_MESSAGE_FILE : "frame assembled into"
    SYSTEM_OPTIONS ||--o{ SESSION_SEND_LOG : "balance checked for"
```

> **Rendering note:** the STUDENT_CLASS_REG to PAYMENT_RECORD relationship is an
> application-level chain (student number + sequence); a found record excludes the student
> from the list. STUDENT_CONTACT to HOUSEHOLD_CONTACT is an application-level fallback read
> by household number. All other relationships are application-enforced lookups, not
> database constraints.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 SMS Template Master (MKTSMT)

**Purpose:** Register of SMS message templates. Read-only; this module chains template
number 33 only. Provable fields: status (SMTSTS, must be 'A') and the template text
(SMTTXT, from which the message fragments are cut: chars 1-27 frame, 28-227 editable,
228-246 suffix, 2-23/33-39/55-213 contact block).

> **Gap:** the MKTSMT file source is not staged. Full record layout: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (chain field) | Numeric | PK (inferred) | Hardcoded 33 in this module |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active), else no send |
| Template Text | SMTTXT | Character (long) | -- | Cut into message fragments |

### 3.2 School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only; chained by the School Base to validate
the school and display the name.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | Validated as non-zero and present |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed next to the School Base field |

### 3.3 SMS School Contact (MKTSTE)

**Purpose:** Register of school SMS contacts, read positionally by school number. Only rows
with contact type 'S' are counted; exactly one auto-fills, otherwise SST862 searches.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | Position read from the school |
| Contact Type | STETYP | Character 1 | -- | Only 'S' rows counted |
| Contact Phone | STEPHN | Character 20 | -- | "Contact phone number not found" when blank |
| Contact Name | STENAM | Character 8 | -- | Becomes the "Name Appeared in SMS" |

### 3.4 Class List (SGMCLSL2)

**Purpose:** Classes by school, positioned by school number. A class is processed only if
its start date differs from its end date and its start date is not after the window end.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SCLNUM | Numeric (inferred) | PK | Key of the student-class registration read |
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | The validated school |
| Class Start Date | SCLASD | Date (YMD 8) | -- | = SCLAED or > window end -> class skipped |
| Class End Date | SCLAED | Date (YMD 8) | -- | Compared with the class start |

Full layout: Unable to determine from source code.

### 3.5 Student-Class Registration (SSTMTML2)

**Purpose:** Per-class student enrolment records, positioned by class number. Drives the
subfile rows.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (position key) | Numeric | K1 (inferred) | From the class list |
| Student Number | SSNUMB | Numeric 8,0 (inferred) | -- | Name/phone lookup key; dedupe key in session log |
| Sequence | SSPSEQ | Numeric | -- | Zero -> enrolment skipped; part of the payment key |
| Class | SSMCCL | Numeric (inferred) | -- | Carried to the subfile (hidden) and to SGM663 |
| Enrolment Start | SSMCSD | Date (YMD 8) | -- | Active-window filtering |
| Enrolment End | SSMCED | Date (YMD 8) | -- | Zero or >= window start = in window |
| Payment Period Start | SSPSDT | Numeric (YYYYMM) | -- | GIRO month must be >= this |
| Payment Period End | SSPEDT | Numeric (YYYYMM) | -- | Zero or >= GIRO month |
| Household Number | SSHHDN | Numeric (inferred) | -- | Key of the household contact fallback |

Full layout: Unable to determine from source code.

### 3.6 Payment Record (SSTPYM)

**Purpose:** Chained by (student number, sequence) to apply the GIRO/payment filter: a
found record excludes the student from the list. Business meaning: Unable to determine from
source code (file not staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric | K1 | From the enrolment record |
| Sequence | (chain field) | Numeric | K2 | From the enrolment record |

Full layout: Unable to determine from source code.

### 3.7 Student Master (SSTMSX)

**Purpose:** Student name lookup keyed by student number. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric 8,0 | PK (inferred) | From the enrolment record |
| Student Name | SSNAME | Character 25 (inferred) | -- | Displayed on the subfile row |

### 3.8 Student Contact (SSTMST)

**Purpose:** The student's personal handphone keyed by student number. Read-only. If the
record is missing, the household fallback applies (the missing-record branch no longer
marks the row not-selectable by itself; the phone blank check does).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | (chain field) | Numeric 8,0 | PK (inferred) | From the enrolment record |
| Handphone | SSPAGR | Character 10 | -- | Validated: not blank, +65 prefix, CHKMBL format |
| Household Number | SSHHDN | Numeric (inferred) | -- | Used for the household fallback (also on SSTMTML2) |

### 3.9 Household Contact (SSTHHYL1)

**Purpose:** Logical household contact list, positioned by household number. The first
contact with a valid phone is used when the student has no valid personal phone.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Household Number | (position key) | Numeric | K1 (inferred) | From the student |
| Contact Phone | SHYHPN | Character 10 (inferred) | -- | Validated: +65 prefix, CHKMBL format |
| Contact Type | SHYTYP | Character 1 | -- | F -> Father, M -> Mother, G -> Guardian |

Full layout: Unable to determine from source code.

### 3.10 System Options / SMS Balance (OPTIONE)

**Purpose:** System options file; this module reads the record for option 0183 and takes
the school SMS balance from the control field at position 103 (CTLQNV). Read-only. If the
record is missing the balance is treated as 0.

Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Selectable student count must not exceed it |

### 3.11 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Row 1 header |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 3.12 Session Work Files (WRKLBL/WRKLBLL1, WRKFIL)

**Purpose:** Multi-member work files prepared by the controller (member name from MBRGET;
members created by ADDMBR / ADDLFMBR; overridden with SHARE(*YES); zeroed with ZAPMBR on
exit).

| Business Entity | Physical File | Provable Fields | Notes |
|---|---|---|---|
| Session Send Log | WRKLBL (logical WRKLBLL1) | Student number (dedupe key), student name (WSNAME), handphone (WSADD1), school (WSPOST/WTRNUM) | One record per selected student |
| Session Message File | WRKFIL | Student number (WFKYF1), first message segment (WFDAF1), contact segment (WFDAF2) | One record per selected student |

> **Gap:** the work-file definitions are not staged: Unable to determine from source code.
> Only the fields assigned by SST576 are listed.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Master | Class List | TBLSTR -> SGMCLSL2 | One-to-many (app-level) | Confirmed | Classes are positioned by the validated school number. |
| R-002 | School Master | SMS School Contact | TBLSTR -> MKTSTE | One-to-many (app-level) | Confirmed | School-type ('S') contact rows are read for the school; exactly one auto-fills, otherwise SST862 searches. |
| R-003 | Class List | Student-Class Registration | SGMCLSL2 -> SSTMTML2 | One-to-many (app-level) | Confirmed | Enrolments are positioned by class number; active-window filtering is in the program. |
| R-004 | Student-Class Registration | Payment Record | SSTMTML2 -> SSTPYM | One-to-zero/one (app-level) | Confirmed | Chain by student + sequence; a found record excludes the student from the list (business meaning Unable to determine from source code). |
| R-005 | Student Master | Student-Class Registration | SSTMSX -> SSTMTML2 | One-to-many (app-level) | Confirmed | The student name is looked up per enrolment. |
| R-006 | Student Master | Student Contact | SSTMSX -> SSTMST | One-to-zero/one (app-level) | Confirmed | The personal handphone is looked up per student. |
| R-007 | Student Contact | Household Contact | SSTMST -> SSTHHYL1 | One-to-many fallback (app-level) | Confirmed | When the personal phone is invalid, household contacts are read by household number; the first valid one is used (labelled Father/Mother/Guardian). |
| R-008 | SMS Template Master | Session Message File | MKTSMT -> WRKFIL | Application-level assembly | Confirmed | The template text is cut into fragments and reassembled per recipient message record. |
| R-009 | Student-Class Registration | Session Send Log | SSTMTML2 -> WRKLBL | One-to-zero/one (app-level) | Confirmed | A selected student writes one send-log record; duplicate student numbers are skipped via the WRKLBLL1 chain. |
| R-010 | System Options | Session Send Log | OPTIONE -> WRKLBL | Application-level check | Confirmed | The balance (option 0183) must cover the selectable student count before the selection screen is accepted. |
| R-011 | System Control | (all screens) | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | Header/footer read at startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-heavy, session-write module | All master files are read-only; the only writes are to the per-session WRKLBL/WRKFIL members. |
| Work files are transient | The controller creates members per session, overrides the files to them, and zeroes them at the end. |
| Dedupe on student number | Before writing, the module chains the WRKLBLL1 logical by student number to avoid duplicate send-log/message records. |
| Template is a fixed number | Template 33 is hardcoded; the message frame cannot be varied from this screen. |
| Two-level phone resolution | Personal phone first; household contacts (by household number) as the fallback, with the contact role displayed. |
| Month-driven window | The GIRO month defines the processing window (month 1st to month 1st + 30 days) used for class and enrolment filtering. |
| Household master retired | The *STHHD F-spec is disabled (15122); the SSTHHYL1 logical read replaced the direct household chain. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Most file definitions not staged | SGMCLSL2, SSTMTML2, SSTPYM, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, OPTIONE layouts are absent from staging; only the fields this module touches are known. | Migration risk -- files must be recovered or rebuilt from the live system |
| SSTPYM meaning unknown | The GIRO/payment filter behaviour (found -> skip) cannot be fully explained without the file definition. | Business-rule re-implementation risk |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL layouts are absent; the send-log consumer is not staged either. | The audit/send-log chain cannot be re-implemented from staging alone |
| SMS sender not staged | SST951 (dispatcher), SST862 (contact search), CHKMBL (format check) are not in staging. | The SMS pipeline must be recovered or rebuilt |
| No database-level referential integrity | R-001 to R-011 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10, DAT507, SGM525, DAT506 are external shared programs. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: classes, enrolments, payment filter, contacts, session work (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST576 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.0 (S598) | December 2026 | Copied+adapted from S588 set (same program SST576 under two S Nos); S-No metadata updated |

---

*End of SST576 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: MENUCTL.pf*
*SGMCLSL2 / SSTMTML2 / SSTPYM / SSTMSX / SSTMST / SSTHHYL1 / MKTSMT / MKTSTE / OPTIONE /
WRK* layouts partially inferred from SST576.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*

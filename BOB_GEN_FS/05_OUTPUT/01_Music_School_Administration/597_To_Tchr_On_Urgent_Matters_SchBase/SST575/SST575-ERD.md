# To Tchr On Urgent Matters -SchBase
## Entity Relationship Diagram (Business View)

> **Module:** To Tchr On Urgent Matters -SchBase (SST575CL / SST575)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCMSTL6, MKTSMT, MKTSTE, TBLSTR, GLCNTL, OPTIONE, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL, WRKAUD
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

Ten database files are accessed by the SST575 module. Five are read-only reference or
configuration files; three are per-session work files prepared by the controller; two are
control records.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| SMS Template Master | MKTSMT | SCSRC (inferred) | Template number (33 used) | Supplies the fixed message frame (status must be 'A') |
| School Master | TBLSTR | CTLSRC/MMSRC | School number | Validates the School Base and supplies the school name |
| SMS School Contact | MKTSTE | SCSRC (inferred) | School number (sequential read) | Supplies the contact phone and the name shown in the SMS |
| Teacher Master List | STCMSTL6 | SCSRC (inferred) | Company number + school base | Source of the teacher subfile (active teachers, handphone) |
| Global Company Control | GLCNTL | SCSRC (inferred) | (single record) | Supplies the company number (first key of the teacher list) |
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183) | Supplies the school SMS balance (field at position 103) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Session Send Log | WRKLBL / WRKLBLL1 | -- | Multi-member (member per run) | Per-recipient send-log records; dedupe key (teacher number) |
| Session Message File | WRKFIL | -- | Multi-member (member per run) | Per-recipient message records (teacher number + two text segments) |
| Session Audit File | WRKAUD | -- | Multi-member (member per run) | Prepared by the controller; not used by the staged screen program |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Template, School/Contact, Teachers, Session Work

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
        string ContactPhone
        string ContactName
    }
    GLOBAL_COMPANY_CONTROL {
        numeric CompanyNumber PK
    }
    TEACHER_MASTER_LIST {
        numeric TeacherNumber PK
        numeric CompanyNumber FK
        numeric SchoolBase FK
        date JoinDate
        date QuitDate
        string TeacherName
        string Handphone
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SESSION_SEND_LOG {
        numeric TeacherNumber
        string TeacherName
        string Handphone
        numeric SchoolNumber
    }
    SESSION_MESSAGE_FILE {
        numeric TeacherNumber
        string MessageSegment1
        string MessageSegment2
    }
    SMS_TEMPLATE_MASTER ||--|| SESSION_MESSAGE_FILE : "frame assembled into"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "contacts registered for"
    SCHOOL_MASTER ||--o{ TEACHER_MASTER_LIST : "teachers located at"
    GLOBAL_COMPANY_CONTROL ||--o{ TEACHER_MASTER_LIST : "company scope for"
    TEACHER_MASTER_LIST ||--o| SESSION_SEND_LOG : "selected teacher logged in"
    TEACHER_MASTER_LIST ||--o| SESSION_MESSAGE_FILE : "message prepared for"
    SYSTEM_OPTIONS ||--o{ SESSION_SEND_LOG : "balance checked for"
```

> **Rendering note:** the TEACHER_MASTER_LIST to SESSION_* relationships are
> application-enforced lookups (positioned read by company + school, then write to the
> session work files), not database relationships. SESSION_SEND_LOG is checked for
> duplicates by teacher number against its logical file before a record is written.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 SMS Template Master (MKTSMT)

**Purpose:** Register of SMS message templates. Read-only; this module chains template
number 33 only. Provable fields: status (SMTSTS, must be 'A') and the template text
(SMTTXT, from which the message fragments are cut).

> **Gap:** the MKTSMT file source is not staged. Full record layout: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Template Number | (chain field) | Numeric | PK (inferred) | Hardcoded 33 in this module |
| Template Status | SMTSTS | Character 1 | -- | Must be 'A' (active), else no send |
| Template Text | SMTTXT | Character (long) | -- | Cut into fragments (chars 1-27, 28-227 editable, 228-246, contact fragment) |

### 3.2 School Master (TBLSTR)

**Purpose:** Register of schools/stores. Read-only; chained by the entered School Base to
validate the school and display the name.

> **Gap:** only the fields used by this module are provable.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3,0 | PK | Validated as non-zero and present |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed next to the School Base field |

### 3.3 SMS School Contact (MKTSTE)

**Purpose:** Register of school SMS contacts, read sequentially by school number. If
exactly one contact exists for the school it is auto-filled; otherwise the SST862 search
picks one.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (position key) | Numeric 3,0 | K1 (inferred) | Sequential read from the school |
| Contact Phone | STEPHN | Character 20 | -- | "Contact phone number not found" when blank |
| Contact Name | STENAM | Character (inferred) | -- | Becomes the "Name Appeared in SMS" |

### 3.4 Teacher Master List (STCMSTL6)

**Purpose:** Logical teacher list keyed by company number and school base. Read positionally
(SETLL/READE) to build the subfile. Provable fields from this module's source:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Company Number | (key field) | Numeric | K1 | From GLCNTL |
| School Base | (key field) | Numeric 3,0 | K2 | The entered/validated school |
| Teacher Number | STCNUM | Numeric (inferred) | -- | Used as the dedupe key in the session log |
| Teacher Name | STFNAM + STLNAM + STONAM | Character | -- | First + last + other name |
| Join Date | STJDAT | Date (YMD 8) | -- | Must be on or before the system date |
| Quit Date | STQDAT | Date (YMD 8) | -- | Zero or on/after the system date = active |
| Handphone | STPAGR | Character 10 | -- | Validated: not blank, +65 prefix, CHKMBL format |

> **Gap:** the full STCMSTL6 layout is Unable to determine from source code (not staged).

### 3.5 Global Company Control (GLCNTL)

**Purpose:** Supplies the company number (WCMP#) used as the first key of the teacher master
list. Read-only, first record.

> **Gap:** full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Company Number | WCMP# (read target) | Numeric (inferred) | -- | First key of the STCMSTL6 position |

### 3.6 System Options / SMS Balance (OPTIONE)

**Purpose:** System options file; this module reads the record for option 0183 and takes the
school SMS balance from the control field at position 103 (CTLQNV). Read-only. If the record
is missing the balance is treated as 0.

> **Gap:** the OPTIONE file source is not staged; the full record layout is Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Selectable teacher count must not exceed it |

### 3.7 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Row 1 header |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 3.8 Session Work Files (WRKLBL/WRKLBLL1, WRKFIL, WRKAUD)

**Purpose:** Multi-member work files prepared by the controller (member name from MBRGET;
members created by ADDMBR / ADDLFMBR; overridden with SHARE(*YES); zeroed with ZAPMBR on
exit).

| Business Entity | Physical File | Provable Fields | Notes |
|---|---|---|---|
| Session Send Log | WRKLBL (logical WRKLBLL1) | Teacher number (dedupe key), teacher name, handphone, school | One record per selected teacher |
| Session Message File | WRKFIL | Teacher number (key), first message segment, contact fragment | One record per selected teacher |
| Session Audit File | WRKAUD | (none written by the screen program) | Prepared by the controller only |

> **Gap:** the work-file definitions are not staged: Unable to determine from source code.
> Only the fields assigned by SST575 are listed.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Master | SMS School Contact | TBLSTR -> MKTSTE | One-to-many (app-level) | Confirmed | For the validated school the module reads all contact rows; exactly one auto-fills, otherwise SST862 searches. |
| R-002 | School Master | Teacher Master List | TBLSTR -> STCMSTL6 | One-to-many (app-level) | Confirmed | Teachers are positioned by company + school base; active-window filtering is in the program. |
| R-003 | Global Company Control | Teacher Master List | GLCNTL -> STCMSTL6 | One-to-many (app-level) | Confirmed | The company number from the single control record is the first key of the teacher list. |
| R-004 | SMS Template Master | Session Message File | MKTSMT -> WRKFIL | Application-level assembly | Confirmed | The template text is cut into fragments and reassembled per recipient message record. |
| R-005 | Teacher Master List | Session Send Log | STCMSTL6 -> WRKLBL | One-to-zero/one (app-level) | Confirmed | A selected teacher writes one send-log record; duplicate teacher numbers are skipped via the WRKLBLL1 chain. |
| R-006 | Teacher Master List | Session Message File | STCMSTL6 -> WRKFIL | One-to-zero/one (app-level) | Confirmed | A selected teacher writes one message record (two text segments). |
| R-007 | System Options | Session Send Log | OPTIONE -> WRKLBL | Application-level check | Confirmed | The balance (option 0183) must cover the selectable teacher count before the subfile is accepted. |
| R-008 | System Control | (all screens) | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | Header/footer read at startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-heavy, session-write module | Master files are read-only; the only writes are to the per-session WRKLBL/WRKFIL members. |
| Work files are transient | The controller creates members per session, overrides the files to them, and zeroes them at the end. |
| Dedupe on teacher number | Before writing, the module chains the WRKLBLL1 logical by teacher number to avoid duplicate send-log/message records. |
| Template is a fixed number | Template 33 is hardcoded; the message frame cannot be varied from this screen. |
| Balance gate before listing | The selectable teacher count is checked against the SMS balance before the selection screen is accepted. |
| Company scoping | The teacher list is scoped by the company number in the global control record. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Most file definitions not staged | STCMSTL6, MKTSMT, MKTSTE, OPTIONE, GLCNTL layouts are absent from staging; only the fields this module touches are known. | Migration risk -- files must be recovered or rebuilt from the live system |
| Work-file definitions not staged | WRKLBL/WRKLBLL1/WRKFIL/WRKAUD layouts are absent; WRKAUD is prepared but unused by the screen program. | The audit/send-log chain cannot be re-implemented from staging alone |
| SMS sender not staged | SST951 (dispatcher), SST862 (contact search), CHKMBL (format check) are not in staging. | The SMS pipeline must be recovered or rebuilt |
| No database-level referential integrity | R-001 to R-008 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10 and DAT507 are external shared programs. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: template, school/contact, teachers, session work files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST575 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.0 (S597) | December 2026 | Copied+adapted from S587 set (same program SST575 under two S Nos); S-No metadata updated |

---

*End of SST575 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: MENUCTL.pf*
*STCMSTL6 / MKTSMT / MKTSTE / TBLSTR / GLCNTL / OPTIONE / WRK* layouts partially inferred
from SST575.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*

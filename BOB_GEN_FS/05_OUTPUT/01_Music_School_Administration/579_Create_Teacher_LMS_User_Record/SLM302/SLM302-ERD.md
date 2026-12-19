# Create Teacher LMS User Record
## Entity Relationship Diagram (Business View)

> **Module:** Create Teacher LMS User Record (SLM302)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (assumed), BIBASSRC/CTLSRC (MENUCTL, DAT507)
> **Physical Files:** SLCLUS, STCMST, STCMSL, MENUCTL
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

Four database files are accessed by the SLM302 module. The central entity is
the **LMS User** record (SLCLUS) -- the library of user records handed to the
Learning Management System. The Teacher Master and the school LMS file are the
source data; the System Control file provides screen text.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS User | SLCLUS (logicals SLCLUSL1 by LMS email, SLCLUSL2 by user number + user type) | Sequence number (SLSSEQ) | Central -- one new record written per teacher; also searched for duplicates |
| Teacher Master | STCMST | Teacher Number | Source and validation -- name, email, join date, quit date |
| Teacher LMS Email (school LMS file) | STCMSL | Teacher Number (multiple entries per teacher) | Source of the active LMS email used on the new record |
| System Control | MENUCTL | (single control record) | Screen header text on SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

### Figure 4 -- Create Teacher LMS User Record Entity Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string LastName
        string OtherName
        string Email
        numeric JoinDate
        numeric QuitDate
        string CenterString
    }
    TEACHER_LMS_EMAIL {
        numeric TeacherNumber FK
        char LmsStatus
        string LmsEmail
    }
    LMS_USER {
        numeric SequenceNumber PK
        numeric UserNumber FK
        string UserType
        numeric CreatedDate
        numeric CreatedTime
        string GivenName
        string LastName2
        string Surname
        string SisId
        string LmsLogin
        string LmsEmail FK
        string CenterString2
        char Status
        char ResetFlag
        char TxnCode
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MASTER ||--o{ TEACHER_LMS_EMAIL : "has LMS email entries"
    TEACHER_MASTER ||--o| LMS_USER : "creates one ADD user"
    LMS_USER }o--o| TEACHER_LMS_EMAIL : "uses active LMS email"
```

> **Note:** All relationships are application-enforced only; there are no
> database-level foreign key constraints. The "one ADD user per teacher" rule
> is enforced by the duplicate check at creation time (BR-007), and the "email
> not already in use" rule by the second duplicate check (BR-008).

---

## 3. Entity Definitions

### 3.1 LMS User (SLCLUS)

**Purpose:** The library of LMS user records. Each record represents one school
user (teacher or staff) registered for the Learning Management System. SLM302
creates teacher records; the sibling module S580 (SLM303) creates staff records
into the same file with user type 'Staff'. Source: physical file definition NOT
staged; fields confirmed from SLM302.RPG usage and SLM302FM.DSPF.

| Field | Type | Business meaning |
|---|---|---|
| Sequence number (SLSSEQ) | Numeric 15,0 (PK) | Running number assigned at creation (last value + 1, computed at program start) |
| User number (SLSUSN) | Numeric 8,0 | The school user's number (the teacher number for this module) |
| User type (SLSUTY) | Character 20 | 'Teacher' for records created here (staff records carry their own type) |
| Created date (SLSCDT) | Numeric 8,0 | YYYYMMDD; set to the NEXT day, not the creation day |
| Created time (SLSCTI) | Numeric 6,0 | HHMMSS at creation |
| Given name (SLSFNM) | Character 12 | Teacher first name (STFNAM) |
| Last name (SLSLNM) | Character 16 | Teacher last name (STLNAM) |
| Surname (SLSSNM) | Character (length from staging: first + last + other) | Full name: first + last + other concatenated |
| SIS ID (SLSSID) | Character 30 | 'SGP-T' + zero-padded 5-digit teacher number |
| LMS login (SLSLOG) | Character 80 | Value Unable to determine from source code (see note) |
| LMS email (SLSEML) | Character 80 | The teacher's active LMS email from the school LMS file (STCMSL) |
| Center string (SLSVID) | Character (length of STCSTR) | Copy of the Teacher Master string field STCSTR; business meaning Unable to determine from source code |
| Status (SLSSTS) | Character 3 or more | 'ADD' for records created here |
| Reset flag (SLSRST) | Character | Blank on creation; a non-blank value means the record has been reset (by another, unstaged process) |
| Transaction code (SLSTXC) | Character | Blank on creation; purpose Unable to determine from source code |

**Key design facts:**
- Opened UF (update), externally described, keyed (K), with the A flag.
- Two keyed logical views are opened read-only: SLCLUSL1 keyed on the LMS
  email, SLCLUSL2 keyed on (user number, user type) -- both used for the
  duplicate checks.
- Only WRITER is used in this module (new records); no update or delete.
- No created-by user field exists on the record.

### 3.2 Teacher Master (STCMST)

**Purpose:** The master register of teachers. SLM302 chains it by the entered
teacher number to (a) reject unknown numbers, (b) resolve the name, email, join
date, and quit date, and (c) copy the name parts and center string into the new
LMS User record. Source: physical file definition NOT staged; fields confirmed
from SLM302.RPG usage.

| Field | Type | Business meaning |
|---|---|---|
| Teacher number (STCNUM) | Numeric 5,0 (PK) | The teacher's school number; the entry key on SCRN1 |
| First name (STFNAM) | Character 12 | Given name |
| Last name (STLNAM) | Character 16 | Family name |
| Other name (STONAM) | Character 16 | Middle/other names |
| Email (STEMIL) | Character 80 | Teacher email address; must not be blank; displayed on SCRN2 (green) |
| Join date (STJDAT) | Numeric 8,0 | YYYYMMDD; converted to day-month-year for display on SCRN2 |
| Quit date (STQDAT) | Numeric 8,0 | Non-zero means the teacher has quit; blocks creation |
| Center string (STCSTR) | Character | Copied to SLSVID; business meaning Unable to determine from source code |

### 3.3 Teacher LMS Email -- school LMS file (STCMSL)

**Purpose:** Holds one or more LMS email entries per teacher (keyed by teacher
number). SLM302 scans the teacher's entries from the first and takes the email
of the first entry with status 'A' (active). This check and file were added by
the 08/05/2026 change to the program. Source: physical file definition NOT
staged; fields confirmed from SLM302.RPG usage.

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric 5,0 (key) | Links the entry to the teacher |
| LMS status (SLTSTS) | Character 1 | 'A' = active; only active entries are usable |
| LMS email (SLTEML) | Character 80 | The LMS email of this entry; the first active one becomes the record's LMS email |

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header
and footer of SCRN1 and SCRN2. Read-only, opened and chained once at startup
(the not-found indicator is set but not tested). Source library:
BIBASSRC/CTLSRC (definition staged in _SUBPROGRAMS; fields confirmed from the
DSPF references).

| Field | Type | Business meaning |
|---|---|---|
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in the SCRN1/SCRN2 header |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed on row 21 of both screens |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are
no database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LMS User | Teacher Master | SLCLUS -> STCMST | One-to-one (per teacher, per ADD record) | Confirmed | The LMS User record's user number (SLSUSN) is the teacher number. SLM302 chains STCMST on the entry screen (ERR,2 on not found) and copies name parts, center string, join date, and email into the new record. |
| R-002 | Teacher LMS Email | Teacher Master | STCMSL -> STCMST | Many-to-one | Confirmed | Each school LMS file entry is keyed by teacher number; SLM302 does SETLL/READ STCMSL by the teacher number and takes the first active (SLTSTS = 'A') entry's email. |
| R-003 | LMS User | Teacher LMS Email | SLCLUS -> STCMSL | Many-to-one, validation | Confirmed | The new record's LMS email (SLSEML) is the active email from the school LMS file; the record is only created if such an entry exists (ERR,8 otherwise). |
| R-004 | LMS User | LMS User (email uniqueness) | SLCLUS via SLCLUSL1 | Self, uniqueness check | Confirmed | Before writing, SLM302 searches SLCLUSL1 by the LMS email; an existing record with status 'ADD' and blank reset blocks creation (ERR,7). |
| R-005 | LMS User | LMS User (teacher uniqueness) | SLCLUS via SLCLUSL2 | Self, uniqueness check | Confirmed | Before writing, SLM302 searches SLCLUSL2 by (teacher number, 'Teacher'); an existing record with status 'ADD' and blank reset blocks creation (ERR,6). |
| R-006 | (all screens) | System Control | (display) -> MENUCTL | Read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and the screen title (CTLSCR), chained once at program start. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Creation-only module | Only WRITER is used on SLCLUS; no update, reset, or delete. Reset (SLSRST) and transaction code (SLSTXC) are always written blank by this program. |
| Sequence number at start | The next SLSSEQ is computed once at program start (last value + 1, or 1 if the file is empty) and is not re-checked at write time. |
| Creation date = next day | SLSCDT is set to the value computed by the NXTDAT subroutine (today + 1 day per its name and comment); the exact algorithm depends on unstaged shared utilities (DAT505, DATCHG, DATE02). |
| No created-by field | The record stores creation date and time only; no user identity is captured (QJOBN/QUSER are read into data structures but unused). |
| LMS login value ambiguous | The original SLSLOG = teacher master email assignment is commented out in the 08/05/2026 change; a replacement staged line assigns SLSLOG = active LMS email but its staging prefix is ambiguous. The exact stored value is Unable to determine from source code. |
| Duplicate checks consider reset | A previous record only blocks creation when its status is 'ADD' and its reset field is blank; reset or other-status records do not block. |
| Multiple email entries per teacher | STCMSL can hold several entries per teacher; only the first active one is used, in file order. |
| Record locking | SLCLUS opened for update with the A flag; duplicate searches run on the read-only logicals SLCLUSL1/SLCLUSL2. |
| Shared file with S580 | The staff-creation module (SLM303) writes the same SLCLUS file with a different user type; the sequence space is shared between teacher and staff records. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLCLUS / SLCLUSL1 / SLCLUSL2 definitions not staged | Field list derived from program usage; the physical key of SLCLUS, the exact logical key structures, and any additional fields are Unable to determine from source code. | Migration mapping of the central table is partial |
| STCMST definition not staged | Only the fields used by SLM302 are confirmed (number, names, email, join date, quit date, center string). | Cross-module mapping dependency |
| STCMSL definition not staged | Only the key, status, and email fields are confirmed. | Cross-module mapping dependency |
| Center string (STCSTR / SLSVID) meaning unknown | The field is copied from the Teacher Master to the LMS User record but its business meaning is Unable to determine from source code. | Migration must confirm the field's purpose |
| LMS login (SLSLOG) value ambiguous | See Key Design Notes. | Migration must confirm the value on the live system |
| Creation date offset | Records carry the next day's date. | Data cleansing rule needed for migration |
| No created-by audit | User identity is not recorded on the record. | Audit gap in production data |
| Shared date utilities not staged | DAT508, DAT505, DATCHG, DATE02 are not staged (only DAT507 is confirmed in CTLSRC). | The next-day algorithm cannot be fully verified |
| No FK constraints at database level | All relationships are application-enforced. | Migration and integration risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | 2 (Figure 4) | Create Teacher LMS User Record entity relationship diagram (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2 -- entity names are UPPER_SNAKE business terms) |

---

*End of SLM302 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\SLM302.RPG, SLM302FM.DSPF*
*01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (System Control)*
*Business descriptions derived from SLM302FM DDS labels (SCRN1, SCRN2)*

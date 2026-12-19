# Create Staff LMS User Record
## Entity Relationship Diagram (Business View)

> **Module:** Create Staff LMS User Record (SLM303)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (assumed), BIBASSRC/CTLSRC (MENUCTL, DAT507)
> **Physical Files:** SLCLUS, SYSEMPL2, MENUCTL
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

Three database files are accessed by the SLM303 module. The central entity is
the **LMS User** record (SLCLUS) -- the library of user records handed to the
Learning Management System, shared with the teacher module S579 (SLM302). The
Staff Master is the source data; the System Control file provides screen text.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS User | SLCLUS (logicals SLCLUSL1 by LMS email, SLCLUSL2 by user number + user type) | Sequence number (SLSSEQ) | Central -- one new record created; also searched for duplicates (shared with S579) |
| Staff Master | SYSEMPL2 | Staff Number | Source and validation -- name, email, join date (6 digits + century), termination date |
| System Control | MENUCTL | (single control record) | Screen header text on SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

### Figure 4 -- Create Staff LMS User Record Entity Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STAFF_MASTER {
        numeric StaffNumber PK
        string StaffName
        string Email
        numeric JoinDate
        numeric JoinCentury
        numeric TerminationDate
        string CenterString
    }
    LMS_USER {
        numeric SequenceNumber PK
        numeric UserNumber FK
        string UserType
        numeric CreatedDate
        numeric CreatedTime
        string GivenName
        string LastName
        string Surname
        string SisId
        string LmsLogin
        string LmsEmail
        string CenterString2
        char Status
        char ResetFlag
        char TxnCode
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    STAFF_MASTER ||--o| LMS_USER : "creates one ADD user"
```

> **Note:** All relationships are application-enforced only; there are no
> database-level foreign key constraints. The "one ADD user per staff member"
> rule is enforced by the duplicate check at creation time (BR-006), and the
> "email not already in use" rule by the second duplicate check (BR-007).
> Unlike the teacher module, there is no separate LMS email file: the staff
> master email is used directly.

---

## 3. Entity Definitions

### 3.1 LMS User (SLCLUS)

**Purpose:** The library of LMS user records. Each record represents one school
user registered for the Learning Management System. SLM303 creates staff
records with user type 'HQ'; the sibling module S579 (SLM302) creates teacher
records with user type 'Teacher' into the same file. Source: physical file
definition NOT staged; fields confirmed from SLM303.RPG usage and SLM303FM.DSPF.

| Field | Type | Business meaning |
|---|---|---|
| Sequence number (SLSSEQ) | Numeric 15,0 (PK) | Running number assigned at creation (last value + 1, computed at program start; shared space with the teacher module) |
| User number (SLSUSN) | Numeric 8,0 | The school user's number (the staff number for this module) |
| User type (SLSUTY) | Character 20 | 'HQ     ' (6 characters padded) for records created here; 'Teacher' for S579 records |
| Created date (SLSCDT) | Numeric 8,0 | YYYYMMDD; set to the NEXT day, not the creation day |
| Created time (SLSCTI) | Numeric 6,0 | HHMMSS at creation |
| Given name (SLSFNM) | Character 12 | Left blank for staff records created here |
| Last name (SLSLNM) | Character 16 | Staff master name (EMPNAM) |
| Surname (SLSSNM) | Character (length from staging) | Staff master name (EMPNAM) -- same value as the last-name field |
| SIS ID (SLSSID) | Character 30 | 'SGP-H' + zero-padded 5-digit staff number |
| LMS login (SLSLOG) | Character 80 | The staff master email (EMPMAL) |
| LMS email (SLSEML) | Character 80 | The staff master email (EMPMAL) -- same value as the login |
| Center string (SLSVID) | Character (length of EMPSTR) | Copy of the staff master string field EMPSTR; business meaning Unable to determine from source code |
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

### 3.2 Staff Master (SYSEMPL2)

**Purpose:** The master register of staff members. SLM303 chains it by the
entered staff number to (a) reject unknown numbers, (b) resolve the name,
email, join date, and termination date, and (c) copy the name and center string
into the new LMS User record. Source: physical file definition NOT staged;
fields confirmed from SLM303.RPG usage.

| Field | Type | Business meaning |
|---|---|---|
| Staff number (EMPNUM) | Numeric 5,0 (PK) | The staff member's number; the entry key on SCRN1 |
| Staff name (EMPNAM) | Character 16 or 30 | Single name field; stored in both the last-name and surname fields of the record and shown on the screens |
| Email (EMPMAL) | Character 80 | Staff email address; must not be blank; used as the LMS email and LMS login |
| Join date (EMPJDT) | Numeric 6,0 | 6-digit DDMMYY join date |
| Join century (EMPJCT) | Numeric 1,0 (or similar) | Century qualifier for the join date; DAT512 reconstructs the 8-digit date |
| Termination date (EMPTDT) | Numeric 8,0 | Non-zero means the staff member has left; blocks creation |
| Center string (EMPSTR) | Character | Copied to SLSVID; business meaning Unable to determine from source code |

> Note: the exact stored lengths of the SYSEMPL2 fields (other than what the
> RPG operations imply) are Unable to determine from source code because the
> file definition is not staged.

### 3.3 System Control (MENUCTL)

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
| R-001 | LMS User | Staff Master | SLCLUS -> SYSEMPL2 | One-to-one (per staff member, per ADD record) | Confirmed | The LMS User record's user number (SLSUSN) is the staff number. SLM303 chains SYSEMPL2 on the entry screen (ERR,2 on not found) and copies the name, center string, join date, and email into the new record. |
| R-002 | LMS User | LMS User (staff uniqueness) | SLCLUS via SLCLUSL2 | Self, uniqueness check | Confirmed | Before writing, SLM303 searches SLCLUSL2 by (staff number, 'HQ'); an existing record with status 'ADD' and blank reset blocks creation (ERR,6). |
| R-003 | LMS User | LMS User (email uniqueness) | SLCLUS via SLCLUSL1 | Self, uniqueness check | Confirmed | Before writing, SLM303 searches SLCLUSL1 by the staff master email; an existing record with status 'ADD' and blank reset blocks creation (ERR,7). |
| R-004 | (all screens) | System Control | (display) -> MENUCTL | Read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and the screen title (CTLSCR), chained once at program start. |
| R-005 | LMS User | LMS User (shared sequence space) | SLCLUS (self) | Self, sequence | Confirmed | The sequence number (SLSSEQ) is a single running counter across all LMS User records, shared with the teacher module S579; the next value is computed at program start from the last record. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Creation-only module | Only WRITER is used on SLCLUS; no update, reset, or delete. Reset (SLSRST) and transaction code (SLSTXC) are always written blank by this program. |
| Shared file with S579 | The teacher-creation module (SLM302) writes the same SLCLUS file with user type 'Teacher'; the sequence space and the duplicate checks apply across both types. |
| Sequence number at start | The next SLSSEQ is computed once at program start (last value + 1, or 1 if the file is empty) and is not re-checked at write time. |
| Creation date = next day | SLSCDT is set to the value computed by the NXTDAT subroutine (today + 1 day per its name and comment); the exact algorithm depends on unstaged shared utilities (DAT505, DATCHG, DATE02). |
| No created-by field | The record stores creation date and time only; no user identity is captured (QJOBN/QUSER are read into data structures but unused). |
| Given name blank | SLSFNM is written blank for staff records; the staff master name goes to SLSLNM and SLSSNM. |
| Login equals email | Both SLSLOG and SLSEML are set to the staff master email (EMPMAL). |
| Duplicate checks consider reset | A previous record only blocks creation when its status is 'ADD' and its reset field is blank; reset or other-status records do not block. |
| Duplicate check timing | CEXIST runs when the confirmation screen is opened AND again on Cmd07 (and on every confirmation-screen re-display); the write happens only after the Cmd07-time check passes. |
| Record locking | SLCLUS opened for update with the A flag; duplicate searches run on the read-only logicals SLCLUSL1/SLCLUSL2. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLCLUS / SLCLUSL1 / SLCLUSL2 definitions not staged | Field list derived from program usage; the physical key of SLCLUS, the exact logical key structures, and any additional fields are Unable to determine from source code. | Migration mapping of the central table is partial |
| SYSEMPL2 definition not staged | Only the fields used by SLM303 are confirmed (number, name, email, join date + century, termination date, center string); exact field lengths are partially uncertain. | Cross-module mapping dependency |
| Center string (EMPSTR / SLSVID) meaning unknown | The field is copied from the staff master to the LMS User record but its business meaning is Unable to determine from source code. | Migration must confirm the field's purpose |
| Creation date offset | Records carry the next day's date. | Data cleansing rule needed for migration |
| No created-by audit | User identity is not recorded on the record. | Audit gap in production data |
| Given name blank in staff records | Downstream consumers must not expect SLSFNM to be populated for 'HQ' records. | Data mapping rule needed for migration |
| Shared date utilities not staged | DAT508, DAT512, DAT505, DATCHG, DATE02 are not staged (only DAT507 is confirmed in CTLSRC). | The next-day and join-date algorithms cannot be fully verified |
| No FK constraints at database level | All relationships are application-enforced. | Migration and integration risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | 2 (Figure 4) | Create Staff LMS User Record entity relationship diagram (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2 -- entity names are UPPER_SNAKE business terms) |

---

*End of SLM303 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\SLM303.RPG, SLM303FM.DSPF*
*01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (System Control)*
*Business descriptions derived from SLM303FM DDS labels (SCRN1, SCRN2)*

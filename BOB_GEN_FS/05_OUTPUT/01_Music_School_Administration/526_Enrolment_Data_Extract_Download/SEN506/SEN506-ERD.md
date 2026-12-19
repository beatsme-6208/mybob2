# Enrolment Data Extract & Download
## Entity Relationship Diagram (Business View)

> **Module:** Enrolment Data Extract & Download (SEN506CL / SEN506 / SEN506JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SEN506FM (DSPF), MENUCTL, MENUPRF, SENENR (not staged), SFEENR (not staged)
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

The interactive part of this module touches only control/preference files; the business data
itself is handled by the background job and its extract programs, which are not staged.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used to chain User Preference |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a school user number is retrieved (not used further in staged source) |
| System Control | MENUCTL | control key 1 | Screen header and footer text for SCRN1 |
| Enrolment Extract Source (A) | SENENR | Not found (definition not staged) | Opened with shared-access override by SEN506JQ; content Unable to determine from source code |
| Enrolment Extract Source (B) | SFEENR | Not found (definition not staged) | Opened with shared-access override by SEN506JQ; content Unable to determine from source code |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves; SENENR and SFEENR
> definitions are not staged, so their attributes are marked accordingly.

### Figure 4 -- Enrolment Data Extract & Download ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenTitleFooter
    }
    ENROLMENT_EXTRACT_SOURCE {
        string Note "SENENR definition not staged"
    }
    ENROLMENT_EXTRACT_SOURCE_B {
        string Note "SFEENR definition not staged"
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
```

> **Rendering note:** No relationships between the two extract source files (SENENR, SFEENR)
> and the preference/control entities are provable from the staged source; they are shown as
> standalone entities.

---

## 3. Entity Definitions

### 3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SEN506 reads the
profile name (SDS columns 254-263) to chain the User Preference record. No business
attributes are stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

### 3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SEN506 chains it by user profile
name at startup and retrieves a numeric value (5 digits) described in the source as the user
number. The staged source never uses this value after retrieval, so its business meaning in
this module is Unable to determine from source code. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| School User Number | Numeric 5,0 (from source usage) | Retrieved at startup; no further use visible in staged source |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained on key 1, and closed during SEN506
startup. Source library: BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char 40 (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Title Footer | Char 78 (CTLSCR) | Bottom-of-screen footer on SCRN1 |

### 3.4 Enrolment Extract Source (A) (SENENR)

**Purpose:** File overridden to shared access by the background job (SEN506JQ) before the
extract programs run. Definition not staged: fields, keys, and business content are Unable
to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (not available) | -- | Definition SENENR not found in staged source |

### 3.5 Enrolment Extract Source (B) (SFEENR)

**Purpose:** Second file overridden to shared access by SEN506JQ. Definition not staged:
fields, keys, and business content are Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (not available) | -- | Definition SFEENR not found in staged source |

---

## 4. Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SEN506 chains User Preference (MENUPRF) on the logged-on user profile name. If no record exists, the retrieved user number is set to zero (source lines 41-43). |
| R-002 | System Control | (selection screen) | MENUCTL -> SCRN1 | One-to-one, read-only | Confirmed | SEN506 chains the single System Control record and displays its centred name and footer on SCRN1. |
| R-003 | Enrolment Extract Source (A) | (extract programs) | SENENR -> SEN507C1..C4 / SST910JQ | Read (presumed) | Unable to determine | SEN506JQ opens SENENR with a SHARE(*YES) override, implying the extract programs read it. The exact records and keys used are Unable to determine from source code because the extract programs are not staged. |
| R-004 | Enrolment Extract Source (B) | (extract programs) | SFEENR -> SEN507C1..C4 / SST910JQ | Read (presumed) | Unable to determine | Same as R-003 for SFEENR. |
| R-005 | Enrolment Extract Source (A) | Enrolment Extract Source (B) | SENENR <-> SFEENR | -- | Unable to determine | No relationship between the two files is provable from the staged source. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Module is a thin front end | The staged programs contain no business tables of their own: one display file, two control/preference files. All business data handling lives in the (unstaged) extract programs. |
| Shared-access overrides are job-local | SEN506JQ overrides SENENR and SFEENR to SHARE(*YES) at start and issues DLTOVR FILE(*ALL) at end, so the overrides never leak to other jobs. |
| No locking in the interactive part | SEN506 performs no CHAIN/READ with update on any business file; the interactive program cannot conflict with other users. |
| MENUPRF chain result unused | The retrieved 5-digit user number is not referenced anywhere else in the staged SEN506 source. |
| File definitions missing from staging | SENENR, SFEENR, and MENUPRF definitions are not staged; attributes above are limited to what usage in the source proves. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Extract source files not staged | SENENR and SFEENR definitions are absent from staging, so their keys, fields, and record relationships cannot be documented. | ERD incomplete for the actual extracted data; migration planning requires these definitions |
| Extract programs not staged | SEN507C1-C4 and SST910JQ are absent; no entity they read or write can be confirmed. | ERD cannot show the data the extracts actually consume or produce |
| MENUPRF definition not staged | Only the chain usage (key = user profile; 5-digit number retrieved) is provable. | Field list above is partial by necessity |
| No database-level integrity | As with the rest of this system, any relationships are application-enforced only. | Migration must re-implement any checks in the target |

---

*End of SEN506 ERD -- Business View v2.0*
*Source confirmed from local reads of: 01_SOURCE_FILE\SEN506_Enrolment_Data_Extract_Download\SEN506.RPG, SEN506CL.CLP, SEN506JQ.CLP, SEN506FM.DSPF*

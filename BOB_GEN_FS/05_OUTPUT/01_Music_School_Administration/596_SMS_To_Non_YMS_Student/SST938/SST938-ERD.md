# SMS To Non YMS Student
## Entity Relationship Diagram (Business View)

> **Module:** SMS To Non YMS Student (SST938CL / SST938)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** OPTIONE, SCHUALL1, MENUPRF, MENUCTL, WRKLBL, WRKLBLL1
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

Five database files are accessed by the SST938 module. The module is essentially
write-light: it reads four reference/configuration files and writes a single send-log record
to the per-session work file.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| System Options (SMS Balance) | OPTIONE | SCSRC (inferred) | Option number (0183 record used) | Supplies the school SMS balance (CTLQNV field at position 103) |
| User School Mapping | SCHUALL1 | SCSRC (inferred) | Internal user number + search flag | Resolves the sending school number for the signed-in user |
| User Profile Preferences | MENUPRF | CTLSRC | User profile (MENPRF) | Resolves the signed-in profile to the internal user number |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Send Log Work File | WRKLBL | -- | Multi-member (member per run) | Per-session send log; one record written per send |
| Send Log Work Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Logical view of the work file prepared by the controller |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: User Resolution and SMS Balance

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PROFILE_PREFS {
        string UserProfile PK
        numeric InternalUserNumber
    }
    USER_SCHOOL_MAPPING {
        numeric InternalUserNumber
        string SearchFlag
        numeric SchoolNumber
    }
    SYSTEM_OPTIONS {
        numeric OptionNumber PK
        numeric SmsBalanceAtField103
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SEND_LOG_WORK {
        string DestinationHandphone
        numeric SchoolNumber
    }
    USER_PROFILE_PREFS ||--o| USER_SCHOOL_MAPPING : "resolves to"
    USER_SCHOOL_MAPPING }o--|| SYSTEM_OPTIONS : "balance checked for"
    SYSTEM_CONTROL ||--o{ SEND_LOG_WORK : "header context for"
```

> **Rendering note:** the USER_PROFILE_PREFS to USER_SCHOOL_MAPPING relationship is an
> application-level lookup (chain by internal user number plus fixed flag 'Y'), not a
> database relationship. SYSTEM_OPTIONS is a configuration file keyed by option number;
> this module reads only the record for option 0183.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 System Options / SMS Balance (OPTIONE)

**Purpose:** System options file. This module reads the record for option 0183 and takes the
school SMS balance from the control field at position 103 (CTLQNV). Read-only.

> **Gap:** the OPTIONE file source is not staged. The option number (0183), the balance
> field position (103), and its width (the read uses a 4+ digit numeric field) are provable
> from SST938.RPG usage; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | (chain field) | Numeric | PK (inferred) | 0183 record is chained |
| School SMS Balance | CTLQNV (position 103) | Numeric (width inferred) | -- | Zero or less blocks sending (BR-008); missing record blocks sending (BR-005) |

---

### 3.2 User School Mapping (SCHUALL1)

**Purpose:** Logical file mapping an internal user number (with a search flag) to a school
number. Read-only; chained once at startup with the fixed flag 'Y' to obtain the sending
school.

> **Gap:** the SCHUALL1 file source is not staged. Only the two key fields used by this
> module are provable. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Internal User Number | INUSR# (klist field) | Numeric 5,0 (inferred) | K1 | From MENUPRF resolution (0 when unknown) |
| Search Flag | XCHDFS (klist field) | Character 1 | K2 | Hardcoded 'Y' in this module |
| School Number | (result field WTRNUM) | Numeric 3,0 (inferred) | -- | Becomes the "Send Sch" parameter of the SMS sender; 0 when no row found |

---

### 3.3 User Profile Preferences (MENUPRF)

**Purpose:** Maps a user profile to the internal user number used for school resolution,
plus personal menu defaults (not used here). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The signed-in IBM i user profile |
| User Number | MENUSR | Numeric 5,0 | -- | Internal user number; 0 when the profile is unknown |
| Default Menu / Job Description / Outq / G/L Company | MENDEF / MENJBD / MENPRQ / MENUJQ / MENCMP | -- | -- | Not used by SST938 |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the screen.
Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 19) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN1 row 21 |

---

### 3.5 Send Log Work File (WRKLBL) and Logical (WRKLBLL1)

**Purpose:** Multi-member work files prepared by the controller (member name from MBRGET;
members created by ADDMBR / ADDLFMBR; files overridden with SHARE(*YES); members zeroed
with ZAPMBR on exit). The screen program writes exactly one record per successful send:
the destination handphone number (WSADD1) and the school number (WTRNUM), among other fields.

> **Gap:** the work-file definition is not staged: Unable to determine from source code.
> Only the fields assigned by SST938 are listed.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Destination Handphone | WSADD1 | Character 8 (inferred) | -- | Copy of the entered number |
| School Number | WTRNUM | Numeric 3,0 (inferred) | -- | The sending school resolved at startup |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | User Profile Preferences | User School Mapping | MENUPRF -> SCHUALL1 | One-to-one lookup | Confirmed | The internal user number (or 0) from MENUPRF plus the fixed flag 'Y' chains SCHUALL1 for the sending school; no stored relationship. |
| R-002 | User School Mapping | System Options | SCHUALL1 -> OPTIONE | Application-level check | Confirmed | The resolved school determines whether a send is allowed: the balance record (option 0183) must exist and be positive. The options file is shared by many modules. |
| R-003 | System Control | Send Log Work | MENUCTL -> (screen header) | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single-write module | The only write is one send-log record to the per-session WRKLBL member; no master data is modified. |
| Work files are transient | The controller creates a member per session, overrides the two work files to it, and zeroes the member at the end. |
| Balance is read, not written | The SMS balance is read from option 0183 and never decremented in this module. |
| Fixed option record | The balance lives in a fixed option number (0183), not in a per-school table. |
| School resolution is best-effort | A missing SCHUALL1 row leaves the sending school at 0 with no error; the downstream effect is Unable to determine from source code. |
| Date handling | The screen date comes from DAT508 (day-month-year) and is converted to year-month-day by DAT507 for internal use. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| OPTIONE / SCHUALL1 definitions not staged | Only the fields this module touches are known. | Migration risk -- files must be recovered or rebuilt from the live system |
| Work-file definitions not staged | WRKLBL / WRKLBLL1 layouts are absent from staging; the send-log consumer (whoever reads the log) is not staged either. | The audit log chain cannot be re-implemented from staging alone |
| SMS sender not staged | MKT660 is not in staging; the delivery pipeline and balance decrement are unknown. | The SMS pipeline must be recovered or rebuilt |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data integrity risk |
| Shared date utilities | DAT508 and DAT507 are external shared programs. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: user resolution, SMS balance, send log (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST938 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.0 (S596) | December 2026 | Copied+adapted from S586 set (same program SST938 under two S Nos); S-No metadata updated |

---

*End of SST938 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: MENUPRF.pf, MENUCTL.pf*
*OPTIONE / SCHUALL1 / WRKLBL layouts partially inferred from SST938.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*

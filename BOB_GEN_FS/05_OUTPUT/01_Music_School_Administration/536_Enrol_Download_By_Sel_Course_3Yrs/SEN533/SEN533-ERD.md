# Enrol Download By Sel Course(3Yrs)
## Entity Relationship Diagram (Business View)

> **Module:** Enrol Download By Sel Course(3Yrs) (SEN533CL / SEN533 / SEN533JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (staged set), BIBASSRC/CTLSRC (shared utilities)
> **Physical Files:** MENUCTL, MENUPRF, WRKERP, WRKERPL1, WORKF999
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Menu Control | MENUCTL | 1 (constant) | Screen header captions |
| School User Preference | MENUPRF | User ID | Resolves IBM i user to registered school user number |
| Work CSV Data | WRKERP | member (per run) | Holds extract rows built by SEN534/SEN535, converted to CSV |
| Work CSV List | WRKERPL1 | member (per run) | Logical view of Work CSV Data used by extractors |
| Work Message Data | WORKF999 | member (per run) | Holds message text copied to the mail stream file |

The enrolment source tables read by the extractor programs (SEN534/535/536) are not
visible from the staged source of this module.

---

## 2. ERD Diagrams

### Figure 4 -- Module Data Entities

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER_PREFERENCE ||--o| DOWNLOAD_SELECTION : "authorises"
    MENU_CONTROL ||--|| MODULE_SCREEN : "titles"
    DOWNLOAD_SELECTION ||--|| WORK_CSV_DATA : "populates"
    WORK_CSV_DATA ||--|| WORK_CSV_LIST : "viewed through"
    DOWNLOAD_SELECTION ||--|| WORK_MESSAGE_DATA : "populates"
    WORK_CSV_DATA ||--o| EMAIL_DELIVERY : "attached as"
    WORK_MESSAGE_DATA ||--o| EMAIL_DELIVERY : "copied to"

    SCHOOL_USER_PREFERENCE {
        string User_ID "IBM i user profile"
        string Registered_Number "school user number"
        string Sub_School "sub-school code"
    }
    DOWNLOAD_SELECTION {
        string As_At_Month "YYYYMM entered by user"
        string Period_From "As at month minus 35 months"
        string Period_To "equals As at month"
        string Run_At_Date "optional future date"
        string Run_At_Time "optional future time"
    }
    WORK_CSV_DATA {
        string Member "unique per run"
        string Enrol_Rows "built by extractors, converted to CSV"
    }
    WORK_CSV_LIST {
        string Member "same per-run member as Work CSV Data"
    }
    WORK_MESSAGE_DATA {
        string Member "unique per run"
        string Message_Text "copied to mail stream file"
    }
    EMAIL_DELIVERY {
        string Message_Target "menu option 200"
        string Attachment_Target "menu option 214"
        string File_Type "CSV"
    }
    MENU_CONTROL {
        string Screen_Header "menu centre caption"
        string Screen_Footer "control string"
    }
    MODULE_SCREEN {
        string Title "SCRN1 header"
    }
```

---

## 3. Entity Definitions

### 3.1 School User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | 10A (key) | IBM i user profile, taken from the job environment |
| Registered Number | 50N | Registered school user number; 0 if the user is not registered |
| Sub School | 1A (part of key) | Sub-school of the registered user |

### 3.2 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Menu Number | 3 (key, value 1) | Constant key used to chain the single control record |
| Control Centre | 40A | Header caption shown on the screen and reports |

### 3.3 Work CSV Data (WRKERP)

| Field | Type | Business meaning |
|---|---|---|
| Member | 8A | Unique member created per batch run (MBRGET); the file is overridden to this member with SHARE(*YES) |
| Extract rows | n/a | Content is written by SEN534/SEN535 and converted to CSV by DEV567; layout: Unable to determine from source code |

### 3.4 Work CSV List (WRKERPL1)

| Field | Type | Business meaning |
|---|---|---|
| Member | 8A | Logical file member added alongside the WRKERP member; provides keyed access for the extractors |

### 3.5 Work Message Data (WORKF999)

| Field | Type | Business meaning |
|---|---|---|
| Member | 8A | Unique member created per batch run; holds the message text copied (CPYTOIMPF, CRLF delimiter) to the mail stream file |

---

## 4. Relationship Descriptions

- **SCHOOL_USER_PREFERENCE ||--o| DOWNLOAD_SELECTION "authorises":** the selection
  program chains MENUPRF by the current user ID to obtain the registered number; a
  registered number of 0 is tolerated (the download itself does not restrict by school).
- **MENU_CONTROL ||--|| MODULE_SCREEN "titles":** the screen header caption is read
  from the single MENUCTL record.
- **DOWNLOAD_SELECTION ||--|| WORK_CSV_DATA "populates":** the accepted selection
  (period from/to) is passed to the batch job whose extractors fill the private
  WRKERP member.
- **WORK_CSV_DATA ||--|| WORK_CSV_LIST "viewed through":** WRKERPL1 is a logical file
  over WRKERP on the same per-run member.
- **DOWNLOAD_SELECTION ||--|| WORK_MESSAGE_DATA "populates":** the same batch run
  fills the WORKF999 member with the message text.
- **WORK_CSV_DATA ||--o| EMAIL_DELIVERY / WORK_MESSAGE_DATA ||--o| EMAIL_DELIVERY:**
  both members are copied to temporary stream files and transferred by SMLFTPC1 to the
  mail targets from menu options 200 and 214.

---

## 5. Key Design Notes

1. **Per-run isolation via member override.** All working files are overridden to a
   unique member per batch run, so concurrent downloads do not interfere. Cleanup
   (DLTOVR + ZAPMBR) runs on every exit path, including the early-exit path.
2. **The extract itself is out of scope of the staged files.** The entities actually
   consumed by SEN534/535/536 are not evidenced in this module's staged source.
3. **No user-facing tables are written.** This module is read-only with respect to all
   permanent data; it only creates and destroys temporary working members.

---

## 6. Known Gaps and Migration Notes

- SEN534, SEN535, SEN536, DEV567, DEV568, DEV584 and SMLFTPC1 are not staged; their
  table dependencies cannot be listed.
- The record layout of WRKERP / WORKF999 members is defined by the non-staged
  extractors; the physical file definitions are not in the staged set.
- Migration should replace the work-file member pattern with temporary storage that
  has automatic cleanup.

---

## Diagram File Index

| Figure | File Name | Status |
|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in this document) |

---

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD generated from staged source (S536 batch) |

# Teacher Medical Reimbursement List
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Medical Reimbursement List (STC806CL / STC806)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, MENUPRF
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

The interactive STC806 program opens only two physical files: the system control file
(MENUCTL) for screen header text and the user profile file (MENUPRF) to resolve the
internal user number. It does NOT open any medical reimbursement data file. The medical
reimbursement data behind the four reports is read by the batch job program STC807JQ, which
is **not staged** for this batch, so those source files are Unable to determine from source
code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System Control | MENUCTL | (chained on key 1) | Screen header (system name, footer) on SCRN1 |
| User Profile | MENUPRF | MENPRF (user profile) | Resolve logged-in user to internal user number |
| Medical Reimbursement Report Data | (Unknown -- batch STC807JQ not staged) | (Unknown) | Source data for the four reports; not read by the interactive program |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. This module is a
> thin report-selection screen; the interactive program only touches two reference files.
> The medical reimbursement report data lives in files used by the unstaged batch program
> STC807JQ and is therefore shown as an unresolved dependency.

### Figure 1 -- Report Selection Screen References

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentred
        string ScreenTitle
    }
    USER_PROFILE {
        string UserProfile PK
        number InternalUserNumber
    }
    SYSTEM_CONTROL ||--o{ USER_PROFILE : "screen header and user lookup"
```

> **Rendering note:** A third entity (the medical reimbursement report source data) cannot be
> named because the batch program STC807JQ that reads it was not staged. It is documented in
> Section 6 instead.

---

## 3. Entity Definitions

### 3.1 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header and footer of
SCRN1. Accessed by chain on key 1. Read-only. Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf (shared CTLSRC/SCSRC control file).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Centred name shown at the top of SCRN1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer title line shown at row 22 of SCRN1 |

### 3.2 User Profile (MENUPRF)

**Purpose:** Register that maps an IBM i user profile to an internal user number and default
settings. Chained by the logged-in IBM i user id (MENPRF) to obtain the internal user number
(MENUSR). If the user is not found, the number is set to zero. Read-only for this module.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Profile | MENPRF | Character 10 | Key -- IBM i user profile id |
| Default Menu | MENDEF | Character 6 | Default menu for the user |
| Default Job Description | MENJBD | Character 10 | Default job description |
| Override Output Queue | MENPRQ | Character 10 | User override output queue |
| Override Job Queue | MENUJQ | Character 10 | User override job queue |
| Default Company | MENCMP | Numeric 3,0 | Default general ledger company |
| Internal User Number | MENUSR | Numeric 5,0 | Internal staff/user number used by the module |

### 3.3 Medical Reimbursement Report Data (Unknown)

**Purpose:** The data behind the four reports (Reimbursement List 1, Reimbursement List 2,
Deletion List, Change List) is read by the batch job STC807JQ. The physical file names and
fields are **Unable to determine from source code** because STC807JQ was not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (Unknown) | (Unknown) | (Unknown) | Unable to determine from source code. |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints relevant to this module.

| ID | From (Business) | To (Business) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Report Selection Screen | System Control | STC806 -> MENUCTL | Read-only reference | Confirmed | SCRN1 header and footer text come from System Control (MENUCTL). Read at program start; no writes. |
| R-002 | Report Selection Screen | User Profile | STC806 -> MENUPRF | Read-only reference | Confirmed | STC806 chains User Profile (MENUPRF) on the IBM i user id to obtain the internal user number; zero if not found. |
| R-003 | Batch Report Job | Medical Reimbursement Report Data | STC807JQ -> (Unknown) | Unknown | Not found | The batch job that produces the four reports reads the medical reimbursement data. STC807JQ was not staged, so the target files are Unknown. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Thin interactive program | STC806 is a pure report-selection and validation screen. It opens no medical data file; all data extraction is delegated to the batch job STC807JQ. |
| No primary entity in scope | Because the interactive program holds no medical entity, this ERD has no central "master" entity for the module. The report data model is owned by the (unstaged) batch program. |
| System Control has no natural key | MENUCTL is accessed by position (chain on key 1). Shared across many modules for screen header display. |
| Job queue resolved at run time | The target job queue for STC807JQ is resolved from system option 8228 via MENU16 in the CL controller. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Batch program STC807JQ not staged | The job that actually reads the medical reimbursement data and builds the four reports was not staged. Its data sources, layouts, and logic are Unknown. | The complete data model for this module cannot be documented from staging. Migration is blocked on locating STC807JQ. |
| Report data model unknown | Because STC807JQ is absent, the physical files and fields behind Reimbursement List 1/2, Deletion List and Change List are Unknown. | Data migration and impact analysis for the medical reimbursement family cannot be completed for this module alone. |
| Reference files are shared | MENUCTL and MENUPRF are shared control files. They must exist in the target environment for the screen to render. | Low-risk dependency but must be present. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 | Report selection screen references (System Control, User Profile) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2, business-term entity names). |

---

*End of STC806 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of MENUCTL.pf (SGM537) and MENUPRF.pf (_SUBPROGRAMS).*
*Report data model: Unable to determine from source code (batch STC807JQ not staged).*

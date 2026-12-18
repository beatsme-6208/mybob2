# Download Medical Reimbursement Rec
## Entity Relationship Diagram (Business View)

> **Module:** Download Medical Reimbursement Rec (STC801CL / STC801 / STC801JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, MENUPRF (direct); GLCNTL, SYSEMP (via SGM670)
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

The interactive STC801 program opens only two physical files directly: the system control
file (MENUCTL) for screen header text and the user profile file (MENUPRF) to resolve the
internal user number. It additionally calls the shared email-check utility SGM670, which in
turn opens the user profile file (MENUPRF), the general ledger control file (GLCNTL), and
the employee master (SYSEMP) to determine whether the logged-in user has an email address.
The program does NOT open any medical reimbursement data file. The medical reimbursement
data behind the four downloads is read by the sub-batch programs STC811JQ/STC814JQ/
STC815JQ/STC816JQ, which are **not staged** for this batch, so those source files are
Unable to determine from source code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System Control | MENUCTL | (chained on key 1) | Screen header (system name, footer) on SCRN1 |
| User Profile | MENUPRF | MENPRF (user profile) | Resolve logged-in user to internal user number; used by SGM670 |
| General Ledger Control | GLCNTL | (chained by SGM670) | Opened by the email-check utility; specific use Unable to determine from source code |
| Employee Master | SYSEMP | (chained by SGM670) | Source of the user's email address used by the email check |
| Medical Reimbursement Download Data | (Unknown -- sub-batch programs not staged) | (Unknown) | Source data for the four downloads; not read by the interactive program |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. This module is a
> thin selection screen; the interactive program only touches reference files and performs
> an email-address lookup. The medical reimbursement download data lives in files used by
> the unstaged sub-batch programs and is therefore shown as an unresolved dependency.

### Figure 1 -- Selection Screen and Email Check References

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
    EMPLOYEE_MASTER {
        number EmployeeNumber PK
        string EmailAddress
    }
    SYSTEM_CONTROL ||--o{ USER_PROFILE : "screen header and user lookup"
    USER_PROFILE ||--o| EMPLOYEE_MASTER : "email address check"
```

> **Rendering note:** A fifth entity (the medical reimbursement download source data)
> cannot be named because the sub-batch programs STC811JQ/STC814JQ/STC815JQ/STC816JQ that
> read it were not staged. It is documented in Section 6 instead.

---

## 3. Entity Definitions

### 3.1 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header and footer
of SCRN1. Accessed by chain on key 1. Read-only.
Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf (shared control file).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Centred name shown at the top of SCRN1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer title line shown at row 22 of SCRN1 |

### 3.2 User Profile (MENUPRF)

**Purpose:** Register that maps an IBM i user profile to an internal user number and default
settings. Chained by the logged-in IBM i user id (MENPRF) to obtain the internal user number
(MENUSR); zero if not found. Also used by the email-check utility SGM670. Read-only for
this module.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Profile | MENPRF | Character 10 | Key -- IBM i user profile id |
| Default Menu | MENDEF | Character 6 | Default menu for the user |
| Default Job Description | MENJBD | Character 10 | Default job description |
| Override Output Queue | MENPRQ | Character 10 | User override output queue |
| Override Job Queue | MENUJQ | Character 10 | User override job queue |
| Default Company | MENCMP | Numeric 3,0 | Default general ledger company |
| Internal User Number | MENUSR | Numeric 5,0 | Internal staff/user number resolved by the module |

### 3.3 General Ledger Control (GLCNTL)

**Purpose:** Opened by the email-check utility SGM670. The specific fields used and the
purpose of this access are **Unable to determine from source code** (only the F-spec of the
staged SGM670.rpg was examined; the file is not staged in this batch).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (Unknown) | (Unknown) | (Unknown) | Unable to determine from source code. |

### 3.4 Employee Master (SYSEMP)

**Purpose:** Register of employee records; the source of the email address used by the
email-check utility SGM670 to decide whether the logged-in user has an email address. The
specific fields and key are **Unable to determine from source code** (SYSEMP.pf is not
staged in this batch).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Email Address | (Unknown) | (Unknown) | The attribute SGM670 tests; exact field Unable to determine from source code |

### 3.5 Medical Reimbursement Download Data (Unknown)

**Purpose:** The data behind the four downloads (Benefit List 1, Benefit List 2, Deletion
List, Changes List) is read by the sub-batch programs STC811JQ/STC814JQ/STC815JQ/STC816JQ.
The physical file names and fields are **Unable to determine from source code** because
those programs were not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (Unknown) | (Unknown) | (Unknown) | Unable to determine from source code. |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints relevant to this module.

| ID | From (Business) | To (Business) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Selection Screen | System Control | STC801 -> MENUCTL | Read-only reference | Confirmed | SCRN1 header and footer text come from System Control (MENUCTL). Read at program start; no writes. |
| R-002 | Selection Screen | User Profile | STC801 -> MENUPRF | Read-only reference | Confirmed | STC801 chains User Profile (MENUPRF) on the IBM i user id to obtain the internal user number; zero if not found. |
| R-003 | Email Check | Employee Master | SGM670 -> SYSEMP | Read-only reference | Confirmed (via SGM670 F-spec) | The email-check utility reads the employee master to find the user's email address. |
| R-004 | Email Check | User Profile / GL Control | SGM670 -> MENUPRF, GLCNTL | Read-only reference | Confirmed (via SGM670 F-spec) | The email-check utility also opens MENUPRF and GLCNTL. |
| R-005 | Sub-batch Downloads | Medical Reimbursement Download Data | STC811JQ/STC814JQ/STC815JQ/STC816JQ -> (Unknown) | Unknown | Not found | The sub-batch programs that build the four downloads read the medical reimbursement data. They were not staged, so the target files are Unknown. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Thin interactive program | STC801 is a pure selection and validation screen. It opens no medical data file; all data work is delegated to the batch job STC801JQ and its sub-batch programs. |
| No primary entity in scope | Because the interactive program holds no medical entity, this ERD has no central "master" entity for the module. The download data model is owned by the (unstaged) sub-batch programs. |
| Email check is a shared service | The email-address requirement is implemented in the shared utility SGM670 (staged), not in STC801 itself. Migration must preserve the MENUPRF, GLCNTL and SYSEMP lookups performed there. |
| System Control has no natural key | MENUCTL is accessed by position (chain on key 1). Shared across many modules for screen header display. |
| Job queue resolved at run time | The target job queue for STC801JQ is resolved from system option 8228 via MENU16 in the CL controller. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Sub-batch programs not staged | STC811JQ, STC814JQ, STC815JQ, STC816JQ (which read the medical reimbursement data and build the four downloads) were not staged. Their data sources, outputs, and logic are Unknown. | The complete data model for this module cannot be documented from staging. Migration is blocked on locating these programs. |
| Download data model unknown | Because the sub-batch programs are absent, the physical files and fields behind Benefit List 1/2, Deletion List and Changes List are Unknown. | Data migration and impact analysis for the medical reimbursement family cannot be completed for this module alone. |
| SYSEMP / GLCNTL definitions not staged | The email-check utility opens SYSEMP and GLCNTL, but their .pf definitions are not in this batch. Fields are documented to the extent possible. | Low-risk dependency but the files must exist in the target environment. |
| Reference files are shared | MENUCTL and MENUPRF are shared control files. They must exist in the target environment for the screen to render. | Low-risk dependency but must be present. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 | Selection screen and email check references (System Control, User Profile, Employee Master) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2, business-term entity names). |

---

*End of STC801 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of MENUCTL.pf (SGM537 folder), MENUPRF.pf and SGM670.rpg (_SUBPROGRAMS).*
*Download data model: Unable to determine from source code (STC811JQ/STC814JQ/STC815JQ/STC816JQ not staged).*

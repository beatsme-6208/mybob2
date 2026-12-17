# Update Customer Profile Name Only
## Business Rules Wiki

**Module:** Update Customer Profile Name Only
**Primary Program:** ECM714CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to update only the name fields of a customer profile (global membership and related records) without modifying other profile attributes. It includes e-commerce (e-shop) integration: if e-commerce is activated (MENU55 option 0185), changes are staged in work files (WRKMCM, WRKMCD) and then pushed to the e-shop via MQ messaging (ECM684, MQM810, MQM811). An audit log is written to ECMMLG.

| Program | Type | Purpose |
|---|---|---|
| ECM714CL | CL Controller | Checks e-commerce activation; creates work files; calls ECM714; calls ECM684/MQM810/MQM811 if WCMYN='Y'; clears work files |
| ECM714 | RPG OPM | Main interactive program; updates customer name across multiple files |
| ECM684 | RPG OPM | Prepares MQ messages for e-shop sync |
| MQM810 | RPG/CL | MQ message writer for e-shop (citizenship 1/2/3 only) |
| MQM811 | RPG/CL | MQ message writer for e-shop (citizenship 1/2/3 only) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | ECM714CL |

No SGM580 authentication. Access is controlled by school user terminal sign-on only.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Update Customer Name in Profile | P0 |
| US-002 | Synchronise Name Change to E-Shop | P1 |

---

## Section 4: Business Rules

### BR-001: No SGM580 Authentication
ECM714CL does not call SGM580. Access is by terminal sign-on only.

### BR-002: E-Commerce Activation Is Checked via MENU55 Option 0185
MENU55 is called with option number 0185. The result (&CTLQAL) is stored in ECMYN. If ECMYN = 'Y', e-commerce is active and work files are prepared.

### BR-003: Session Work Files Created When E-Commerce Is Active
If ECMYN = 'Y', MBRGET obtains a unique member name (&MBR), and WRKMCM and WRKMCD are created as session members via ADDMBR and OVRDBF. Previous work files WRKWCM/WRKWCD are commented out (replaced 20/12/2021 for new eshop).

### BR-004: ECM714 Is Called with ECMYN and WCMYN Parameters
ECM714 receives ECMYN (is e-commerce active) and returns WCMYN ('Y' if changes should be pushed to e-shop).

### BR-005: MQ Messaging Triggered When WCMYN = 'Y'
If ECM714 returns WCMYN = 'Y', ECM684 is called to prepare the MQ message, then MQM810 and MQM811 are called to send it. Only citizenship types 1/2/3 trigger MQ (per code comments). Previous MQ programs MQM610/MQM611 are commented out.

### BR-006: Work Files Cleaned Up After Processing
If ECMYN = 'Y', ZAPMBR clears WRKMCM and WRKMCD members after all processing.

### BR-007: Maintenance Blocked If ECMMGT Record Exists
Added 20/12/2021: If a record exists in ECMMGT for the member, maintenance is blocked.

### BR-008: ECMMBR and MKTCID Written to WRKMCM and WRKMCD
Added 20/12/2021: When e-commerce active, ECMMBR and MKTCID details are written to WRKMCM and WRKMCD as long as the citizenship code is not '5' (EMBCTZ != '5').

### BR-009: YCJ Marketing Flag Written from ECMMBX to WRKMCM
Added 25/07/2025: The YCJ marketing flag from ECMMBX is written to WRKMCM.

### BR-010: SYSEMP and SYSEMX Are No Longer Updated
Added 21/04/2026: The logic to update SYSEMP and SYSEMX has been removed.

### BR-011: Changes Are Logged in ECMMLG
The audit log file (ECMMLG) is written to record name changes.

### BR-012: Multiple Files Are Updated on Name Change
The name change updates: ARCUST, CUSINF, ECMMBR, MKTCID, MKTCIR, SSTMST, SSTMSX, STCMST, SXMCAN. The specific field-by-field logic requires full RPG source analysis.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[ECM714CL called] --> B[MENU55 option 0185 - check e-commerce]
    B --> C{ECMYN=Y}
    C -- Yes --> D[MBRGET - create WRKMCM WRKMCD session members]
    C -- No --> E[Call ECM714 with ECMYN=N]
    D --> E
    E --> F{WCMYN returned}
    F -- N --> G{ECMYN=Y}
    F -- Y --> H[Call ECM684 prepare MQ]
    H --> I[Call MQM810 MQM811 send MQ]
    I --> G
    G -- Yes --> J[ZAPMBR WRKMCM WRKMCD]
    G -- No --> K[End]
    J --> K
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Notes |
|---|---|---|
| ECMMGT | Must not have record for member | Blocks maintenance if exists (added 20/12/2021) |
| Citizenship | EMBCTZ != '5' | Only then write to WRKMCM/WRKMCD for e-shop sync |

Full validation rules require complete RPG source analysis (ERR array 15 elements x 65 characters).

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | Terminal sign-on (no SGM580 authentication) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Account Record (AR) | ARCUST | Update | Account Number |
| Customer Info | CUSINF | Update | Customer Number |
| Global Membership | ECMMBR | Update | Member Number |
| Global Membership Extension | ECMMBX | Read | Member Number |
| Member Lock | ECMLCK | Read/Write/Delete | Member Number |
| Membership Migration | ECMMGT | Read | Member Number |
| Audit Log | ECMMLG | Write | - |
| Member Cross-Reference | MKTCID | Update | Member Number |
| Member Cross-Reference Logical | MKTCIDL1 | Read | Source + Reference |
| Member Relationship | MKTCIR | Update | - |
| School User Access | SCHUAL | Read | - |
| Student Master | SSTMST | Update | Student Number |
| Student Name Xref | SSTMSX | Update | Student Number |
| Teacher Master | STCMST | Update | Teacher Number |
| Cancel Record | SXMCAN | Update | - |
| Employee Master | SYSEMP | Read only (no longer updated) | - |
| Employee Xref | SYSEMX | Read only (no longer updated) | - |
| Session Work MCM | WRKMCM | Write | Session member |
| Session Work MCD | WRKMCD | Write | Session member |
| Screen Header | MENUCTL | Read | Record 1 |
| Menu User Profile | MENUPRF | Read | User ID |

---

## Section 9: Error Messages

Full error message enumeration requires complete RPG source analysis. ERR array: 15 elements x 65 characters.

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| MENU55 | Option/config retrieval | Available |
| MBRGET | Unique member name | Not confirmed in BIBASSRC |
| ADDMBR | Work file member create | Not confirmed in BIBASSRC |
| ZAPMBR | Work file member clear | Not confirmed in BIBASSRC |
| ECM684 | MQ message preparation | Available |
| MQM810 | MQ send to e-shop | Available |
| MQM811 | MQ send to e-shop | Available |
| DATGET | Get system date | Available (CTLSRC) |
| DATCHG | Date conversion | Available (CTLSRC) |
| DATE10 | Date with century | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| No SGM580 authentication | Any terminal user can access this module |
| Full RPG validation rules require source analysis | 15-element error array not fully enumerated here |
| MBRGET / ADDMBR / ZAPMBR not confirmed in BIBASSRC | Program may fail if e-commerce active |
| MQM810/MQM811 replace earlier MQM610/MQM611 | Integration change; e-shop sync untestable without live environment |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

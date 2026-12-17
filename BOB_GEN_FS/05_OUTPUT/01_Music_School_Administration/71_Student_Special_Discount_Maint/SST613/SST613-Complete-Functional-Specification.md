# Student Special Discount Maintenance
## Complete Functional Specification

**Module:** Student Special Discount Maintenance
**Primary Program:** SST613CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## 1. Executive Summary

The Student Special Discount Maintenance module (SST613CL) allows authorised school staff to create, view, update, and delete special discount records assigned to individual students. Special discounts apply to teachers' families, staff children, and other eligible categories. The module enforces complex eligibility rules based on user role (HRD or EDU), discount code type, staff and teacher linkage, citizenship, and identity document details. It is one of the longest-running modules in the system (created 25/09/2001, last amended 25/07/2024).

---

## 2. Module Identity

| Field | Value |
|---|---|
| Module Name | Student Special Discount Maintenance |
| Primary Program | SST613CL / SST613 |
| Display File | SST613FM |
| Menu Option | Student Special Discount Maint. |
| Created By | Tay Lai Hoon Janice (TAYLH) |
| Created On | 25/09/2001 |
| Last Modified | 25/07/2024 (TAYLH -- amend logic for discount end date) |
| Program Type | OPM RPG (RPG/400, fixed-format) |
| Screen Size | 24x80 (*DS3) |
| Source Size | 2618 lines (highly complex) |

---

## 3. Source Files Inventory

| File | Type | Lines | Purpose |
|---|---|---|---|
| SST613CL.clp | CL Controller | 30 | SGM580 auth; calls SST613 |
| SST613.rpg | RPG OPM | 2618 | Main multi-screen maintenance |
| SST613FM.dspf | DDS DSPF | 600 | Multiple screens: search, subfile, detail, extension |

**AS/400 Files Downloaded This Session:** None. All source files staged in `01_SOURCE_FILE\SST613_Student_Special_Discount_Maint\`.

---

## 4. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 5 | SST613CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST613'). Terminates if CANCOD != 'OK'.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[SST613CL called] --> B[SGM580 authentication SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[Terminate]
    C -- Yes --> E[SST613 called with INNBR]
    E --> F[Open MENUCTL, get school name]
    F --> G[Display SCRN1 - student number entry]
    G --> H{Command key}
    H -- Cmd01 --> I[Exit]
    H -- Enter student# --> J[Validate student exists in SSTMST and ECMMBR]
    J --> K{Membership inactive}
    K -- Yes --> L[Error - cannot add record]
    K -- No --> M[Load discount subfile SCRN2]
    M --> N{User action}
    N -- I=View/Maintain --> O[Open detail screen SCRN4/SCRN6]
    N -- Cmd09=Add --> P[Open add screen]
    N -- Cmd05=Print --> Q[Call SST614CL - print report]
    P --> R[Enter discount fields - validate by role HRD or EDU]
    R --> S{All validations pass}
    S -- No --> R
    S -- Yes --> T[Write SSTDSH, SSTDSD, SSTDSX if code 09]
    T --> M
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Purpose |
|---|---|
| SCRN1 | Student number entry; subfile control |
| SCRN2 | Subfile rows -- list of discount records for the student |
| SCRN4 | Detail maintenance screen (HRD path) |
| SCRN5 | Subfile control for bands/levels |
| SCRN6 | Detail maintenance screen (EDU path / alternate) |

---

## 7. Business Rules

Refer to `SST613-Business-Rules-Wiki.md` for full narrative.

| Rule | Summary |
|---|---|
| BR-001 | SGM580 authentication mandatory |
| BR-002 | User role (HRD/EDU) determines available fields and validations |
| BR-003 | Student must exist and not be manually inactive (ECMMBR) |
| BR-004 | Discount code 08 (ITE) is blocked |
| BR-005 | HRD: teacher/staff number required; validated against multiple files |
| BR-006 | EDU: teacher/staff fields must be blank |
| BR-007 | Expired discounts (end date < today) flagged via *IN65 |
| BR-008 | Approved number validated via SST616 search |
| BR-009 | Max discount amount from OPTIONS code 8299 |
| BR-010 | Child discount (code 09): citizenship, IC, DOB required in SSTDSX |
| BR-011 | Discount amount field (SSDAMT) in SSTDSD -- added Jul 2012 |
| BR-012 | Full audit trail on all records |
| BR-013 | Multiple child discounts per student allowed from Sep 2023 |

---

## 8. User Stories

Refer to `SST613-User-Stories.md` for full acceptance criteria.

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Access | P0 |
| US-002 | View Student Discount Records | P0 |
| US-003 | Add New Discount Record | P0 |
| US-004 | Maintain Existing Record | P0 |
| US-005 | Delete Discount Record | P1 |
| US-006 | HRD User Validation | P0 |
| US-007 | EDU User Validation | P0 |
| US-008 | Child Discount Validation | P1 |
| US-009 | Print Report | P2 |

---

## 9. Database Entities and ERD

Refer to `SST613-ERD.md` for the full ERD diagram.

| Entity | File | Access |
|---|---|---|
| Student Discount Header | SSTDSH | Full CRUD |
| Student Discount Detail | SSTDSD | Full CRUD |
| Student Discount Extension | SSTDSX | Full CRUD |
| Student Master | SSTMST | Update (lock) |
| Membership File | ECMMBR | Read |
| Discount Master Header | SGMDSH | Read |
| Discount Master Detail | SGMDSD | Read |
| Course Unit | SGMCCU | Read |
| Class Master | SGMCLS | Read |
| Teacher Master | STCMST | Read |
| Employee File | SYSEMPL4 | Read |
| System Options | OPTIONS | Read |
| Screen Header Control | MENUCTL | Read |

**ERD Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## 10. External Dependencies

| Program / File | Availability |
|---|---|
| SGM580 | Not found in BIBASSRC |
| SST614CL | Available -- BIBASSRC/SCSRC |
| SST616 | Available -- BIBASSRC/SCSRC |
| DATE10 / DAT507 / DAT508 | Not found in BIBASSRC |
| MKTCID / MKTCIDL1 / MKTCIDL3 | Available |
| SGMTRD | Available |

---

## 11. Modification History (key amendments)

| Date | Author | Change |
|---|---|---|
| 25/09/2001 | TAYLH | Program created |
| 06/08/2004 | TAYLH | Staff dept search changed from SYSEMPL2 to SYSEMPL4 |
| 26/04/2005 | TAYLH | View/maintain by user group added |
| 09/09/2010 | TAYLH | Child discount code: added citizenship, NRIC/BC/PP, DOB -- SSTDSX extension file |
| 27/07/2012 | TAYLH | Discount amount field (SSDAMT) added to SSTDSD |
| 11/05/2022 | TAYLH | Blocked discount code 08 (ITE) |
| 29/07/2022 | TAYLH | Block add record if ECMMBR status = 'I' |
| 19/09/2023 | TAYLH | Allow more than one child discount per student |
| 25/07/2024 | TAYLH | Amended logic for discount end date |

---

## 12. Component Diagram

```mermaid
flowchart TD
    MENU[Music School Admin Menu] --> SST613CL
    SST613CL --> SGM580[SGM580 Auth]
    SST613CL --> SST613
    SST613 --> MENUCTL[(MENUCTL)]
    SST613 --> SSTDSH[(SSTDSH Discount Header)]
    SST613 --> SSTDSD[(SSTDSD Discount Detail)]
    SST613 --> SSTDSX[(SSTDSX Extension)]
    SST613 --> SSTMST[(SSTMST Student Master)]
    SST613 --> ECMMBR[(ECMMBR Membership)]
    SST613 --> OPTIONS[(OPTIONS System Options)]
    SST613 --> SST616[SST616 Approved# Search]
    SST613 --> SST614CL[SST614CL Print]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 13. Appendix A -- Dependency Availability

| Program / File | Availability |
|---|---|
| SST613CL | Available -- BIBASSRC/SCSRC |
| SST613 | Available -- BIBASSRC/SCSRC |
| SST613FM | Available -- BIBASSRC/SCSRC |
| SGM580 | Not found in BIBASSRC |
| SST614CL | Available -- BIBASSRC/SCSRC |
| SST616 | Available -- BIBASSRC/SCSRC |
| DATE10 / DAT507 / DAT508 | Not found in BIBASSRC |
| SSTDSH / SSTDSD / SSTDSX | Available |
| SSTMST | Available |
| ECMMBR | Available |
| SGMDSH / SGMDSD | Available |
| OPTIONS | Available |
| MENUCTL | Available (CTLSRC) |

# Student General Comments Entry
## Complete Functional Specification

**Module:** Student General Comments Entry
**Primary Program:** SST838CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## 1. Executive Summary

The Student General Comments Entry module (SST838CL) allows school staff to view, add, and print general comments associated with individual students. Comments are stored in a shared comments file partitioned by record type. The module uses a subfile to list all comments for a student, with links to add new comments (SST839) and view comment details (SST840). An inactive membership check (added Dec 2022) prevents access to comments for manually inactive students.

---

## 2. Module Identity

| Field | Value |
|---|---|
| Module Name | Student General Comments Entry |
| Primary Program | SST838CL / SST838 |
| Display File | SST838FM |
| Menu Option | 8 |
| Created By | Tee Chong Hong (TEECH) |
| Created On | 16/06/2008 |
| Last Modified | 05/12/2022 (TAYLH -- inactive membership check) |
| Program Type | OPM RPG (329 lines) |
| Screen Size | 24x80 (*DS3) |

---

## 3. Source Files Inventory

| File | Type | Lines | Purpose |
|---|---|---|---|
| SST838CL.clp | CL Controller | 37 | Auth; passes INNBR and student number |
| SST838.rpg | RPG OPM | 329 | Main subfile display program |
| SST838FM.dspf | DDS DSPF | 95 | SCRN1 (subfile control) + SCRN2 (subfile rows) + SCRN3 (footer) |

**AS/400 Files Downloaded This Session:** None.

---

## 4. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 8 | SST838CL |

Can also be called from other programs with a pre-set student number parameter.

---

## 5. Screen Layout

### SCRN1 -- Student Comments List (Subfile Control)

| Row | Field | Purpose |
|---|---|---|
| 1 | SST838 | Screen ID |
| 1 | CTLCTR | School name from MENUCTL |
| 1 | SCDATE | Current date (DDMMYYYY) |
| 2 | (title) | Student General Comments Entry |
| 4 | STUDN | Student number (input or protected) |
| 4 | SNAME | Student name (from SSTMSX) |
| 7 | (header) | Sel / School / Created Date / Created By / Comment |
| 8+ | SCRN2 rows | Subfile: SEL / STSHRT / CREDTE / CRENAM / CTEXT |

### SCRN3 -- Footer (Overlay)

| Row | Content |
|---|---|
| 22 | CTLSCR (screen footer from MENUCTL) |
| 23 | Cmd 01=Return, I=View Detail, Cmd 03=Student Srch |
| 24 | Cmd 05=Print Listing, Cmd 09=Add/Amend Record |

---

## 6. Command Keys

| Key | Action | Condition |
|---|---|---|
| Cmd 01 | Exit | Always |
| Cmd 02 | Reload subfile | Always |
| Cmd 03 | Student search (SST501) | *IN14 ON (editable student field) |
| Cmd 05 | Print listing (SST841CL) | *IN14 ON |
| Cmd 09 | Add new comment (SST839) | *IN14 ON and STUDN != 0 |
| Roll Up | Load next page (LDSFLE) | *IN55 OFF (more data) |
| I (option) | View detail (SST840) | Subfile row selected |

---

## 7. Business Rules

| Rule | Summary |
|---|---|
| BR-001 | SGM580 authentication mandatory |
| BR-002 | Student number required to add comment |
| BR-003 | Student must exist in SSTMSX |
| BR-004 | Inactive ECMMBR membership blocks access |
| BR-005 | Comments keyed by CTYPE='SSTMST' + STUDN + STYPE='1' |
| BR-006 | Default school from SCHUALL1 |
| BR-007 | Comment date converted YYYYMMDD to DDMMYYYY via DAT507 |
| BR-008 | Creating user name resolved from MENUPRL2 |
| BR-009 | Store short name from TBLSTR |
| BR-010 | Subfile loads 13 rows per page |
| BR-011 | Cmd 02 reloads subfile |
| BR-012 | Student name from SSTMSX |

---

## 8. User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Comments | P0 |
| US-002 | Add New Comment | P0 |
| US-003 | View Detail of Existing Comment | P1 |
| US-004 | Search for a Student | P1 |
| US-005 | Print Comment Listing | P2 |

---

## 9. Database Entities and ERD

Refer to `SST838-ERD.md`.

| Entity | File | Access |
|---|---|---|
| General Comments | SGMCOM | Read |
| Student Name Cross-Reference | SSTMSX | Read |
| Global Membership | ECMMBR | Read |
| Menu User Profile | MENUPRL2 | Read |
| Store Reference | TBLSTR | Read |
| School User Access | SCHUALL1 | Read |
| Screen Header Control | MENUCTL | Read |

**ERD Placeholder:** ![ERD](diagrams/fig_erd.jpg)

---

## 10. Component Diagram

```mermaid
flowchart TD
    MENU[Music School Admin Menu] --> SST838CL
    SST838CL --> SGM580[SGM580 Auth]
    SST838CL --> SST838
    SST838 --> MENUCTL[(MENUCTL)]
    SST838 --> SGMCOM[(SGMCOM General Comments)]
    SST838 --> SSTMSX[(SSTMSX Student Names)]
    SST838 --> ECMMBR[(ECMMBR Membership)]
    SST838 --> SCHUALL1[(SCHUALL1 User Default School)]
    SST838 --> MENUPRL2[(MENUPRL2 User Profiles)]
    SST838 --> TBLSTR[(TBLSTR Store Reference)]
    SST838 --> SST501[SST501 Student Search]
    SST838 --> SST839[SST839 Add Comment]
    SST838 --> SST840[SST840 View Detail]
    SST838 --> SST841CL[SST841CL Print]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 11. External Dependencies

| Program / File | Availability |
|---|---|
| SGM580 | Not found in BIBASSRC |
| SST839 | Available |
| SST840 | Available |
| SST841CL | Available |
| SST501 | Available |
| DAT508 / DAT507 | Not found in BIBASSRC |
| SGMCOM | Available |
| ECMMBR | Available |

---

## 12. Appendix A

| Item | Availability |
|---|---|
| SST838CL | Available |
| SST838 | Available |
| SST838FM | Available |
| SGM580 | Not found in BIBASSRC |
| DAT508 / DAT507 | Not found in BIBASSRC |
| SGMCOM / SSTMSX / ECMMBR | Available |
| SCHUALL1 / MENUPRL2 / TBLSTR | Available |
| MENUCTL | Available (CTLSRC) |

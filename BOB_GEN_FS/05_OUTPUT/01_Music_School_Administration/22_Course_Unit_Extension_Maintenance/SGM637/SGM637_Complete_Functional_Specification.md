# SGM637 - Course Unit Extension Maintenance
## Complete Functional Specification

**Module:** SGM637  
**Menu Description:** Course Unit Extension Maintenance  
**Primary Controller:** SGM637CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

Course Unit Extension Maintenance (SGM637) manages the Course Unit Extension Table (SGMCUX), which records the booking codes, SKU numbers, and enrollment report flags associated with each course unit. This is a subfile-based maintenance screen where multiple extension rows can be added for a single course unit within a single session. The program is called both directly from the menu (via SGM637CL) and automatically from SGM530 after a new course unit is created.

**Screen structure:**
- **SCRN1** (green-screen title: 'Course Unit Extension Maintenance', DDS record format: SCRN1) is the entry screen for course unit short name navigation.
- **SCRN2** (DDS record format: SCRN2) is the subfile control screen showing the extension rows.
- **SCRN3** (DDS record format: SCRN3) is the subfile page - each row is an extension record (month, booking code, SKU, report flag).

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM637 |
| Controller CLP | SGM637CL |
| Menu entry | Course Unit Extension Maintenance |
| Author | Tay Lai Hoon Janice |
| Created | 09/07/2004 |
| Last modified | 07/01/2011 (TeeCH) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~505 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM637CL | CLP | 13 | Controller - no auth, calls SGM637 directly |
| SGM637 | RPG OPM | ~505 | Course Unit Extension Maintenance |
| SGM637FM | DDS DSPF | ~180 | SCRN1 (navigation) + SCRN2/SCRN3 (subfile) |

**Note:** SGM637CL does NOT call SGM580. There is no authentication in the CLP. Access control relies on the calling context (called from SGM530 or via menu authority).

---

## 4. Program Architecture

SGM637CL passes two parameters: YGUSNM (new course unit short name) and FLAG (call-by flag). When FLAG='Y' (called from SGM530 after add), the program pre-loads the course unit and skips to SCRN2. When called standalone (FLAG not 'Y'), SCRN1 is shown for navigation.

The program uses a subfile pattern: SCRN3 (SFL) + SCRN2 (SFLCTL). Existing SGMCUX records for the course unit are loaded into the subfile on entry. On Cmd07 Accept, all subfile rows are validated then deleted from SGMCUX and re-written (full replace pattern via DELDTL subroutine).

---

## 5. Screen Flow

```
SGM637CL
  |
  +-- SGM637 (Main Program)
       |
       +-- If FLAG=Y: skip to GETREC (pre-loaded unit)
       |
       +-- SCRN1: Course Unit Short Name Entry
       |     |
       |     +-- Cmd01: Return (exit)
       |     +-- Cmd02: Search Unit Extension --> calls SGM638
       |     +-- Cmd03: Search Course Unit --> calls SGM551
       |     +-- Cmd07: Accept (validate and proceed to SCRN2/SCRN3)
       |     +-- Roll keys: Navigate SGMCCUL1
       |
       +-- SCRN2+SCRN3: Extension Subfile
             |
             +-- Cmd01: Return to SCRN1
             +-- Cmd02: Search Booking Code --> calls TBLF03 (SGUBKC table)
             +-- Cmd03: Search SKU# --> calls INV002
             +-- Cmd07: Accept (validate all rows and save)
```

---

## 6. Screen Descriptions

### SCRN1 - Course Unit Short Name Entry
(green-screen title: 'Course Unit Extension Maintenance', DDS record format: SCRN1)

Command keys: Cmd01=Return, Cmd02=Search Unit Extension (SGM638), Cmd03=Search Course Unit (SGM551), Cmd07=Accept, Roll keys=Navigate.

### SCRN2/SCRN3 - Extension Subfile
(DDS record format: SCRN2 / SCRN3)

Each subfile row (SCRN3) contains:
- Month number (WGUMTH) - 2Y0
- Booking Code (WGUBKC) - 3A
- Booking Code Description (WGUBKT) - 30A output
- SKU Number (WGUSKU) - 6Y0
- SKU Description (WGUSKT) - 23A output
- Enrollment Report Flag (FORRPT) - 1A

---

## 7. Business Rules

### BR-001: No authentication in controller
SGM637CL does not call SGM580. Access to this module relies on the calling context or IBM i menu authority.

### BR-002: Course unit must exist
The course unit short name entered on SCRN1 must correspond to an existing course unit in SGMCCU (via SGMCCUL1). Unknown units are rejected (ERR,2).

### BR-003: When called from SGM530 (FLAG=Y)
When FLAG parameter is 'Y' (called from SGM530 after creating a new course unit), the unit is pre-loaded and the program opens directly at the extension subfile screen.

### BR-004: Month number required when booking code is provided
If a booking code is supplied in a row, a month number (1-40) must also be provided (ERR,8). Month number cannot exceed 40 (ERR,4).

### BR-005: Booking code required when month is non-zero
If a month number is provided, a booking code must also be provided (ERR,6). The booking code must be valid in the SGUBKC partition of TBLFILE (ERR,5).

### BR-006: SKU number must be a valid inventory item
If a SKU number is supplied, it must exist in INVMST (Inventory Master). Invalid SKU rejected (ERR,10).

### BR-007: Duplicate booking code per month not allowed
No two rows in the subfile may share the same month-number + booking-code combination for the same course unit (checked against SGMCUX on save, ERR,7).

### BR-008: Full replace on save
When Cmd07 is accepted and all rows are valid, the program first deletes all existing SGMCUX records for the course unit (DELDTL subroutine) then writes all non-blank rows from the subfile as new records.

### BR-009: Booking code lookup via popup
Entering '?' in the booking code field (via Cmd02) triggers an interactive popup via TBLF03 to show valid SGUBKC codes.

### BR-010: SKU lookup via INV002
Cmd03 calls INV002 (inventory item search popup) to look up and return a SKU number.

---

## 8. Validation Rules

| Field | Condition | Error |
|---|---|---|
| Course unit name | Blank | ERR,1 |
| Course unit name | Not in SGMCCU | ERR,2 |
| Record lock (SGMCUX) | Locked | ERR,3 |
| Month number | > 40 | ERR,4 |
| Booking code | Invalid in SGUBKC | ERR,5 |
| Booking code | Blank when month provided | ERR,6 |
| Month + booking code | Duplicate for same unit | ERR,7 |
| Month number | Blank when booking code provided | ERR,8 |
| (reserved) | | ERR,9 |
| SKU number | Not found in INVMST | ERR,10 |

---

## 9. Database Files

| File | Type | Key | Access Mode | Description |
|---|---|---|---|---|
| SGM637FM | DSPF | -- | CF | Display file (SCRN1, SCRN2, SCRN3) |
| MENUCTL | PF | 1 | CHAIN/OPEN/CLOSE | Screen header control |
| INVMST | PF | INVSKU | CHAIN | Inventory Master (SKU validation) |
| SGMCCT | PF | SGCNUM | CHAIN | Course Master |
| SGMCCU | PF | SGUNUM | CHAIN | Course Unit Master |
| SGMCCUL1 | LF | SGUSNM | CHAIN/READ | Course Unit by Short Name |
| SGMCUX | PF | SGUNUM+SGUMTH+SGUBKC | UPDATE/WRITE/DELETE | Course Unit Extension Table |

---

## 10. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date with century (DDMMYYYY) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date format conversion |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) | Record lock handler |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) | Booking code popup (SGUBKC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) | Booking code validation |
| SGM638 | BIBASSRC/SCSRC | Available | Course Unit Extension search popup |
| SGM551 | BIBASSRC/SCSRC | Available | Course Unit search popup |
| INV002 | Unknown | Not found in BIBASSRC | Inventory item (SKU) search popup |

---

## 11. Error Messages

| Index | Message Text |
|---|---|
| ERR,1 | Course unit name required |
| ERR,2 | Course unit not found |
| ERR,3 | Record lock warning |
| ERR,4 | Month number cannot exceed 40 |
| ERR,5 | Booking code invalid |
| ERR,6 | Booking code required when month is provided |
| ERR,7 | Duplicate booking code for this month and unit |
| ERR,8 | Month number required when booking code is provided |
| ERR,10 | SKU number not found in inventory |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 09/07/2004 | TAYLH | Program created |
| 09/06/2006 | TAYLH | Add parameter for new course unit short name |
| 07/01/2011 | TeeCH | Add enrollment report printing flag field |

---

## 13. Known Gaps

- INV002 (inventory item search popup) source not found in BIBASSRC. If the inventory system is migrated separately, this link will break.
- No audit log (CHG001) is written for SGMCUX changes in this program, unlike SGM530 which logs SGMCCU changes.

---

## 14. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | Process flow for SCRN1 and subfile |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component dependency graph |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | SGM637CL to all callee programs |
| Fig 4 | diagrams/fig4_erd.jpg | Entity relationship diagram |

---

## 15. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 16. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 17. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 18. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

---

## 19. Appendix A: Dependency Availability Matrix

| Program / File | Source Location | Status |
|---|---|---|
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SGM638 | BIBASSRC/SCSRC | Available |
| SGM551 | BIBASSRC/SCSRC | Available |
| INV002 | Unknown | Not found in BIBASSRC |
| SGMCUX | BIBASSRC database | Available |
| INVMST | BIBASSRC database | Available |

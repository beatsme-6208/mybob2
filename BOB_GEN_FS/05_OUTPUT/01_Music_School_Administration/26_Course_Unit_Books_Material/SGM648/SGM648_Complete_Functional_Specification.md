# SGM648 - CourseUnit Books/Material Maintenance
## Complete Functional Specification

**Module:** SGM648  
**Menu Description:** CourseUnit Books/Material Maintain  
**Primary Controller:** SGM648CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

CourseUnit Books/Material Maintenance (SGM648) manages the Course Unit Books/Material file (SGMUBK), which records the books and materials (identified by SKU number) assigned to a course unit with their applicable start and end dates. This is a single-screen maintenance program that also allows navigation via roll keys through SGMUBK records.

**Screen structure:**
- **SCRN1** (green-screen title: 'CourseUnit Books/Material Maintain' inferred from DDS, program ID SGM648-1, DDS record format: SCRN1) is the entry, navigation, and edit screen.

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM648 |
| Controller CLP | SGM648CL |
| Menu entry | CourseUnit Books/Material Maintain |
| Author | TeeCH |
| Created | 10 April 2007 |
| Last modified | 25 April 2016 (TAYLH - allow delete) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~380 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM648CL | CLP | 32 | Controller - auth via SGM580, calls SGM648 |
| SGM648 | RPG OPM | ~380 | Books/Material Maintenance |
| SGM648FM | DDS DSPF | ~180 | SCRN1 (navigation + edit) |

---

## 4. Screen Flow

```
SGM648CL
  |
  +-- SGM580 (Authentication)
  |
  +-- SGM648 (Main Program)
       |
       +-- SCRN1: Course Unit Book Entry/Navigation
             |
             +-- Cmd01: Return
             +-- Cmd02: Search book record --> calls SGM649
             +-- Cmd03: Search Next Course Unit --> calls SGM551
             +-- Cmd04: Search SKU# --> calls INV002
             +-- Cmd05: Print --> calls SGM650 via SBMPGM
             +-- Cmd07: Accept (validate and save)
             +-- Roll keys: Navigate SGMUBK
```

---

## 5. Screen Descriptions

### SCRN1
(green-screen ID SGM648-1, DDS record format: SCRN1)

Key input fields: Course Unit Code (CUNIT, 8A), SKU Number (SKU#, 6Y0), Start Date (BKMSDT, 8Y0 DMY), End Date (BKMEDT, 8Y0 DMY optional).

Command keys: Cmd01=Return, Cmd02=Search book record (SGM649), Cmd03=Search course unit (SGM551), Cmd04=Search SKU (INV002), Cmd05=Print, Cmd07=Accept.

---

## 6. Business Rules

### BR-001: School User Authentication
Access requires a valid school user. SGM580 called with USRGRP='SCH', MINLVL=1, PRGNM='SGM648'.

### BR-002: Course Unit Required
Course unit code must be provided (ERR,1) and must exist in SGMCCU (ERR,11).

### BR-003: SKU Number Required
SKU number must be non-zero (ERR,2) and must exist in INVMST (ERR,4). The inventory item must have status 'A' (active), otherwise ERR,13.

### BR-004: Start Date Required and Valid
Start date must be non-zero (ERR,5), must be in valid DDMMYYYY format (checked via SGM525, ERR,6), and must be a business-valid date (checked via SST510; returns error message from that program if invalid).

### BR-005: Start Date Converted to YMD for Storage
The start date entered in DMY format is converted to YMD using DAT507 for storage in SGMUBK.

### BR-006: End Date Optional but Validated if Provided
If an end date is provided, it must be valid DDMMYYYY (SGM525 check) and business-valid (SST510 check). It is also converted to YMD for storage.

### BR-007: Delete Function (April 2016 amendment)
Cmd24 was added in April 2016 (TAYLH) to allow deletion of book/material records. Prior to this amendment, there was no delete function.

### BR-008: Print via Batch
Cmd05 calls SGM650 via SBMPGM to print the course unit book/material listing.

### BR-009: Search Book Record (Cmd02)
Cmd02 calls SGM649 with the course unit number, SKU number, start date (YMD), and a command key return value. If the user cancels (CMDKEY='KA'), the initial values are restored.

### BR-010: SKU Search (Cmd04)
Cmd04 calls INV002 (inventory item search popup). If the returned SKU has status not 'A', ERR,13 is shown and the SKU is rejected.

---

## 7. Validation Rules

| Field | Condition | Error |
|---|---|---|
| Course unit | Blank | ERR,1 |
| Course unit | Not in SGMCCU | ERR,11 |
| Course unit | Not in SGMCCU (double check) | ERR,3 |
| SKU number | Zero | ERR,2 |
| SKU number | Not in INVMST | ERR,4 |
| SKU number | Status not A | ERR,13 |
| Start date | Zero | ERR,5 |
| Start date | Invalid format | ERR,6 |
| Start date | Invalid business date (SST510) | SST510 error message |

---

## 8. Database Files

| File | Type | Key | Access | Description |
|---|---|---|---|---|
| SGM648FM | DSPF | -- | CF | Display file |
| MENUCTL | PF | 1 | CHAIN | Screen header |
| SCHUSR | PF | SCHUID | CHAIN | School user (audit) |
| SGMUBK | PF | UNTNUM+SKU#+SYMD | WRITE/UPDATE/DELETE | Course Unit Books/Material |
| SGMCCU | PF | SGUNUM | CHAIN | Course Unit Master |
| SGMCCUL1 | LF | SGUSNM | CHAIN | Course Unit by Short Name |
| SGMCCT | PF | SGCNUM | CHAIN | Course Master |
| INVMST | PF | INVSKU | CHAIN | Inventory Master |

---

## 9. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available | Authentication |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date conversion |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) | Batch job submission |
| SGM525 | BIBASSRC/SCSRC | Available | Date validity check |
| SST510 | BIBASSRC/SCSRC | Available | Business date validation |
| SGM649 | BIBASSRC/SCSRC | Available | Book record search popup |
| SGM551 | BIBASSRC/SCSRC | Available | Course unit search popup |
| SGM650 | BIBASSRC/SCSRC | Available | Print program (batch) |
| INV002 | Unknown | Not found in BIBASSRC | Inventory item search popup |

---

## 10. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | SCRN1 process flow |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component graph |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | Call hierarchy |
| Fig 4 | diagrams/fig4_erd.jpg | ERD |

---

## 11. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 12. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 13. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 14. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

# SGM596 - Subject Master Maintenance
## Complete Functional Specification

**Module:** SGM596  
**Menu Description:** Subject Master Maintenance  
**Primary Controller:** SGM596CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

Subject Master Maintenance (SGM596) manages the Subject Master File (SGMSUB), which defines the subjects that can be assigned to course units. Each subject has a short name, description, total hours, and hours per session. The program is a two-screen maintenance application with a standard navigation/entry screen and a detail editing screen.

**Screen structure:**
- **SCRN1** (green-screen title: 'Subject Master Maintenance', DDS record format: SCRN1) - navigation screen for subject short name entry.
- **SCRN2** (green-screen title: 'Subject Master Maintenance', DDS record format: SCRN2) - detail entry/editing screen.

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM596 |
| Controller CLP | SGM596CL |
| Menu entry | Subject Master Maintenance |
| Author | Tay Lai Hoon Janice |
| Created | 18/12/2000 |
| Last modified | 25/10/2013 (TAYLH - add param to call Subject Enquiry) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~335 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM596CL | CLP | 32 | Controller - auth via SGM580, calls SGM596 |
| SGM596 | RPG OPM | ~335 | Subject Master Maintenance |
| SGM596FM | DDS DSPF | ~170 | SCRN1 (navigation) + SCRN2 (detail) |

---

## 4. Screen Flow

```
SGM596CL
  |
  +-- SGM580 (Authentication)
  |
  +-- SGM596 (Main Program)
       |
       +-- SCRN1: Subject Short Name Entry
       |     |
       |     +-- Cmd01: Return
       |     +-- Cmd02: Search Subject --> calls SGM593
       |     +-- Cmd05: Print --> calls SGM598 via SBMPGM
       |     +-- Cmd07: Accept (validate and go to SCRN2)
       |     +-- Cmd09: Add Rec
       |     +-- Roll keys: Navigate SGMSUBL1
       |
       +-- SCRN2: Subject Detail Entry/Edit
             |
             +-- Cmd01: Return (unlock and back to SCRN1)
             +-- Cmd07: Accept (save record)
             +-- Cmd24: Delete (existing records only, N51 condition)
```

---

## 5. Screen Descriptions

### SCRN1
(green-screen title: 'Subject Master Maintenance', DDS record format: SCRN1)

Key input: WGSSNM (8A subject short name). Command keys: Cmd01, Cmd02, Cmd05, Cmd07, Cmd09, Roll keys.

### SCRN2
(green-screen title: 'Subject Master Maintenance', DDS record format: SCRN2)

Key fields: Short Name (WGSSNM), Description (WGSDSC, 40A), Subject Number (WGSNUM, 6Y0 output/auto-assigned), Duration per Subject (WGSTOT), Hours per Session (WGSSES), Updated By/Date.

Command keys: Cmd01=Return, Cmd07=Accept, Cmd24=Delete (N51 condition - only for existing records).

---

## 6. Business Rules

### BR-001: School User Authentication
Access requires a valid school user. SGM580 called with USRGRP='SCH', MINLVL=1, PRGNM='SGM596'.

### BR-002: Subject Short Name Required on SCRN1
If WGSSNM is blank on SCRN1 Accept, ERR,1 is shown.

### BR-003: Subject Short Name Must be Valid
If WGSSNM is not blank but not found in SGMSUBL1, ERR,2 is shown.

### BR-004: Short Name Mandatory on SCRN2
On SCRN2 save, short name must not be blank (ERR,4).

### BR-005: Short Name Uniqueness on SCRN2
If the short name already exists in SGMSUBL1 for a different subject number, ERR,5 is shown.

### BR-006: Description Required
Description must not be blank on SCRN2 save (ERR,3).

### BR-007: Duration per Subject Required
Total hours/duration per subject (WGSTOT) must be non-zero (ERR,6).

### BR-008: Hours per Session Required
Hours per session (WGSSES) must be non-zero (ERR,7).

### BR-009: Short Name Immutable on Change
Per amendment 07/02/2003 (TAYLH), the short name field is display-only (not input) when in change mode. It can only be set on initial creation.

### BR-010: Delete Guard - Course Subject File
Before deleting a subject, the system scans SGMCUS (Course Subject file) to check if the subject is referenced. If a match exists, deletion is blocked with ERR,9 ('Subject exist in course subject file not allow to delete').

### BR-011: Auto-Assigned Subject Number
Subject number is auto-assigned as highest existing number + 1 (GETNO subroutine, using SETGT *HIVAL / READP on SGMSUB).

### BR-012: Print via Batch
Cmd05 triggers a batch print of the subject master via SGM598 (called via SBMPGM).

### BR-013: Search Subject (Cmd02)
Calls SGM593 with the current subject number and a mode flag ('M' for maintenance, added October 2013).

---

## 7. Error Messages (verbatim from source)

| Index | Text |
|---|---|
| ERR,1 | Subject short name must be entered. |
| ERR,2 | Subject short name is not valid. |
| ERR,3 | Description must be entered. |
| ERR,4 | Short name must be entered. |
| ERR,5 | Short name already exist in other record. |
| ERR,6 | Duration per subject must be entered. |
| ERR,7 | Hours per session must be entered. |
| ERR,8 | Determine who is using subject no. before pressing Cmd 05 |
| ERR,9 | Subject exist in course subject file not allow to delete. |

---

## 8. Database Files

| File | Type | Key | Access | Description |
|---|---|---|---|---|
| SGM596FM | DSPF | -- | CF | Display file |
| MENUCTL | PF | 1 | OPEN/CHAIN/CLOSE | Screen header |
| SGMCUS | PF | -- | READ | Course Subject file (delete guard) |
| SCHUSR | PF | SCHUID | CHAIN | School user (audit) |
| SGMSUBL1 | LF | SGSSNM | CHAIN/READ | Subject by short name |
| SGMSUB | PF | SGSNUM | WRITE/UPDATE/DELETE | Subject Master |

---

## 9. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available | Authentication |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date conversion |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) | Record lock handler |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) | Batch job submission |
| SGM593 | BIBASSRC/SCSRC | Available | Subject search popup |
| SGM598 | BIBASSRC/SCSRC | Available | Subject master print program |

---

## 10. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | Process flow |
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

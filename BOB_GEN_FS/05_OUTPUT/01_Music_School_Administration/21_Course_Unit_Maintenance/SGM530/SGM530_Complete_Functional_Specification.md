# SGM530 - Course Unit Maintenance
## Complete Functional Specification

**Module:** SGM530  
**Menu Description:** Course Unit Maintenance  
**Primary Controller:** SGM530CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## Table of Contents

1. Executive Summary
2. System Context
3. Source Files Inventory
4. Program Architecture
5. Screen Flow
6. Screen Descriptions
7. Business Rules
8. Validation Rules
9. Database Files
10. External Dependencies
11. Error Messages
12. Modification History
13. Audit Trail
14. Security and Access Control
15. Batch Processing
16. Known Gaps and Limitations
17. Diagram Index
18. Process Flow Diagram
19. Component Graph Diagram
20. Call Hierarchy Diagram
21. Entity Relationship Diagram
22. Appendix A: Dependency Availability Matrix

---

## 1. Executive Summary

Course Unit Maintenance (SGM530) is a full-function maintenance program for the Course Unit Master File (SGMCCU). A course unit represents a single teachable unit within a course (e.g., Grade 1 Piano - Normal class). It carries attributes including course code, level number, class type, minimum and maximum class size, next course unit pointer, certificate type, age range, and number of lessons per month.

The program is a two-screen maintenance application:
- **SCRN1** (green-screen title: 'Course Unit Maintenance', DDS record format: SCRN1) is the entry screen for course unit short name navigation.
- **SCRN2** (green-screen title: 'Course Unit Maintenance', DDS record format: SCRN2) is the detail editing screen.

Access is controlled by SGM580 (school user authentication). The program supports create, update, copy, and delete operations, with cascade delete to the Course Unit Additional Info file (SGMCCA). A change log is written via CHG001 for all add, change, and delete operations.

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM530 |
| Controller CLP | SGM530CL |
| Menu entry | Course Unit Maintenance |
| Author | Tay Lai Hoon (Janice) |
| Created | 29/05/2000 |
| Last modified | 26/06/2025 (TAYLH) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~1,230 |
| Screen file | SGM530FM |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM530CL | CLP | 31 | Controller - auth via SGM580, calls SGM530 |
| SGM530 | RPG OPM | ~1,230 | Course Unit Master Maintenance |
| SGM530FM | DDS DSPF | ~180 | SCRN1 (navigation) + SCRN2 (detail) |

---

## 4. Program Architecture

SGM530CL calls SGM580 for school user authentication (USRGRP=SCH, MINLVL=1, PRGNM='SGM530'). If authentication returns CANCOD='OK', SGM530CL calls SGM530 passing the school user number (&INNBR) as a parameter.

SGM530 is a classic OPM RPG program driven by command keys. It opens multiple database files directly and processes them using CHAIN, READ, READE, and READP operations. The program uses an indicator-driven flow pattern: *IN51=new record flag, *IN52=copy record flag.

---

## 5. Screen Flow

```
SGM530CL
  |
  +-- SGM580 (Authentication)
  |     CANCOD = 'OK' ?
  |
  +-- SGM530 (Main Program)
        |
        +-- SCRN1: Course Unit Short Name Entry
        |     |
        |     +-- Cmd01: Return (exit)
        |     +-- Cmd03: Search Course Unit --> calls SGM551
        |     +-- Cmd04: Maintain Course Unit Extension --> calls SGM637
        |     +-- Cmd05: Print File --> calls SGM532 via SBMPGM
        |     +-- Cmd07: Accept (validate and proceed to SCRN2)
        |     +-- Cmd08: Copy Record
        |     +-- Cmd09: Add Record
        |     +-- Roll keys: Navigate SGMCCUL1
        |
        +-- SCRN2: Course Unit Detail Entry/Edit
              |
              +-- Cmd01: Return (back to SCRN1)
              +-- Cmd02: Search Next Course Unit --> calls SGM551
              +-- Cmd03: Search Course Code --> calls SGM507
              +-- Cmd07: Accept (save record)
              +-- Cmd24: Delete Record (existing records only)
```

---

## 6. Screen Descriptions

### SCRN1 - Course Unit Short Name Entry
(green-screen title: 'Course Unit Maintenance', DDS record format: SCRN1)

| Row | Col | Label | Input/Output | Notes |
|---|---|---|---|---|
| 1 | 3 | SGM530-1 | O | Program ID indicator |
| 1 | 18 | CTLCTR | O | School name from MENUCTL |
| 2 | 18 | 'Course Unit Maintenance' | O | Screen title |
| 10 | 18 | 'Course Unit Short Name :' | O | Prompt |
| 10 | 44 | WGUSNM | I/O | 8A - Course Unit Short Name |
| 22 | 3 | Cmd 01 = Return | O | |
| 22 | 35 | Cmd 07 = Accept | O | |
| 22 | 62 | Cmd 05 = Print File | O | |
| 23 | 3 | Cmd 03 = Unit Short Name | O | |
| 23 | 35 | Cmd 09 = Add Rec | O | |
| 23 | 62 | Roll keys to Page | O | |
| 24 | 3 | Cmd 04 = Mtd Crse Unit Book | O | |
| 24 | 35 | Cmd 08 = Copy Rec | O | |

### SCRN2 - Course Unit Detail Entry
(green-screen title: 'Course Unit Maintenance', DDS record format: SCRN2)

Key fields displayed: Course Unit Short Name, Course Unit Number (auto-assigned), Description, Course Code (short name), Course Description, Level Number, Class Type, Certificate Type, Maximum Size, Minimum Size, Next Course Unit, Number of Lessons/Month, Age From, Age To, Created By/Date, Updated By/Date.

Command keys: Cmd01=Return, Cmd02=Search Next Course Unit, Cmd03=Search Course Code, Cmd07=Accept, Cmd24=Delete (existing only, N51 condition).

---

## 7. Business Rules

### BR-001: School User Authentication
Access to Course Unit Maintenance requires a valid school user profile. If the user is not authorised (SGM580 returns CANCOD != 'OK'), the program terminates immediately.

### BR-002: Unique Course Unit Short Name
Each course unit must have a unique 8-character short name. Duplicate short names are rejected on SCRN2 save (ERR,16).

### BR-003: Mandatory Description
A course unit description is required on save. Blank description is rejected (ERR,2).

### BR-004: Course Code Required
A valid course code (short name) must be supplied. The course code is validated against SGMCCT via logical file SGMCCTL1. Invalid codes rejected (ERR,15 / ERR,4).

### BR-005: Level Number Limit
The level number entered must not exceed the course maximum level (SGCMLV from SGMCCT). Exceeded levels are rejected (ERR,27).

### BR-006: Class Type Required and Validated
The class type must be a valid code from the SGUTYP partition of TBLFILE (via TBLF04). The '?' entry triggers an interactive popup via TBLF03. Invalid type rejected (ERR,7).

### BR-007: Certificate Type Required and Validated
The certificate type must be a valid code from the SGUCTY partition of TBLFILE. Invalid type rejected (ERR,13).

### BR-008: Minimum Class Size Required
Minimum class size (WGUMIN) must be non-zero. If zero, ERR,9 is shown.

### BR-009: Min/Max Size Relationship
If maximum class size is non-zero, minimum must not exceed maximum. ERR,14 on violation.

### BR-010: Next Course Unit Validation
Next course unit (if specified) must exist in SGMCCU. The same unit cannot be its own next unit (ERR,11). Circular references via SGMCCV are also blocked (ERR,24). If the next unit is not found, ERR,12 is shown.

### BR-011: Delete Guard - Fee Records
A course unit with existing fee records in SGMCUF cannot be deleted (ERR,22).

### BR-012: Delete Guard - Class Master
A course unit with existing active class records in SGMCLSL3 cannot be deleted (ERR,23).

### BR-013: Delete Guard - Next Unit Reference
A course unit that is referenced as the next unit by another course unit cannot be deleted (ERR,26).

### BR-014: Age Range Validation
If age-from or age-to is provided, both must be provided together and age-from must not exceed age-to (ERR,29/30/34/35).

### BR-015: Number of Lessons Required
Number of lessons per month must be non-zero (ERR,31), must not exceed the system maximum (OPTIONS 8430, ERR,32), and must not be below the system minimum (OPTIONS 8433, ERR,33).

### BR-016: Auto-Assigned Course Unit Number
The course unit number is auto-assigned as the highest existing number + 1 (GETNO subroutine).

### BR-017: Change Log
Every add, change, and delete operation is logged via CHG001 to the change log file for the SGMCCU file (LOGFIL='SGMCCU').

### BR-018: Cascade Delete to SGMCCA
When a course unit is deleted, its record in the Course Unit Additional Info file (SGMCCA) is also deleted.

### BR-019: On-Demand Course Unit Extension
After creating a course unit that uses a type with SGCTYP='D' (On Demand), SGM577 is automatically called to allow On-Demand-specific setup.

---

## 8. Validation Rules

| Rule | Field | Trigger | Error |
|---|---|---|---|
| Course unit name required | WGUSNM | SCRN1 Accept (blank) | ERR,1 |
| Course unit not found | WGUSNM | SCRN1 Accept (not in SGMCCU) | ERR,20 |
| Description required | WGUDSC | SCRN2 Accept | ERR,2 |
| Short name required | WGUSNM | SCRN2 Accept | ERR,3 |
| Course code required | WGCSNM | SCRN2 Accept | ERR,4 |
| Level > course max | WGULVL | SCRN2 Accept | ERR,27 |
| Class type required | WGUTYP | SCRN2 Accept | ERR,6 |
| Class type invalid | WGUTYP | SCRN2 Accept | ERR,7 |
| Min size required | WGUMIN | SCRN2 Accept | ERR,9 |
| Min > max size | WGUMIN/WGUMAX | SCRN2 Accept | ERR,14 |
| Course code invalid | WGCSNM | SCRN2 Accept | ERR,15 |
| Duplicate short name | WGUSNM | SCRN2 Accept | ERR,16 |
| Next unit not found | WGUNSN | SCRN2 Accept | ERR,12 |
| Same as self | WGUNSN | SCRN2 Accept | ERR,11 |
| Next unit in cycle | WGUNSN | SCRN2 Accept | ERR,24 |
| Cert type required | WGUCTY | SCRN2 Accept | ERR,21 |
| Cert type invalid | WGUCTY | SCRN2 Accept | ERR,13 |
| Fee records exist | Delete | Cmd24 | ERR,22 |
| Class records exist | Delete | Cmd24 | ERR,23 |
| Referenced as next | Delete | Cmd24 | ERR,26 |
| Lessons required | WGALE# | SCRN2 Accept | ERR,31 |
| Lessons > max | WGALE# | SCRN2 Accept | ERR,32 |
| Lessons < min | WGALE# | SCRN2 Accept | ERR,33 |
| Age range invalid | WGAAFR/WGAATO | SCRN2 Accept | ERR,29/30 |

---

## 9. Database Files

| File | Type | Key | Access Mode | Description |
|---|---|---|---|---|
| SGM530FM | DSPF | -- | CF | Display file (SCRN1, SCRN2) |
| MENUCTL | PF | 1 | CHAIN | Screen header control |
| SCHUSR | PF | SCHUID | CHAIN | School User Master (audit name resolution) |
| OPTIONS | PF | CTLKEY | CHAIN | System Control Options |
| SGMCUF | PF | SGUNUM+SNUM+PEAKHR+FEEYMD | CHAIN | Course Unit Fee (delete guard) |
| SGMCLSL3 | LF | -- | CHAIN | Class Master L3 (delete guard, by unit) |
| SGMCCT | PF | SGCNUM | CHAIN | Course Master |
| SGMCCTL1 | LF | SGCSNM | CHAIN | Course Master by Short Name |
| SGMCCUL1 | LF | SGUSNM | CHAIN/READ | Course Unit by Short Name (primary navigation) |
| SGMCCU | PF | SGUNUM | CHAIN/WRITE/UPDATE | Course Unit Master |
| SGMCCA | PF | SGANUM | CHAIN/DELETE | Course Unit Additional Info |
| SGMCCY | PF | SGYNUM | CHAIN | Course Unit Custom Fee Term |
| SGMFTM | PF | SFTCHC | CHAIN | School Fee Term Table |
| SGMCCV | PF | -- | READ | Course Unit Conversion (circular reference check) |
| SGMCLML3 | LF | -- | READE | Class Master L3 (student count check) |
| SSTMTFL3 | LF | -- | CHAIN | Student Master T L3 |

---

## 10. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available | School user authentication |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date with century |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date format conversion |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) | Table popup (interactive) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) | Table code validation |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) | Record lock handler |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) | Batch job submission |
| CHG001 | BIBASSRC/CTLSRC | Available (CTLSRC) | Change log writer |
| SGM551 | BIBASSRC/SCSRC | Available | Course Unit search popup |
| SGM507 | BIBASSRC/SCSRC | Available | Course Code search popup |
| SGM637 | BIBASSRC/SCSRC | Available | Course Unit Extension Maintenance |
| SGM577 | BIBASSRC/SCSRC | Available | On-Demand Course Unit setup |
| SGM532 | BIBASSRC/SCSRC | Available | Course Unit print (batch via SBMPGM) |

---

## 11. Error Messages

| Index | Message Text |
|---|---|
| ERR,1 | Course unit name required |
| ERR,2 | Description required |
| ERR,3 | Short name required |
| ERR,4 | Course code required |
| ERR,6 | Class type required |
| ERR,7 | Class type code invalid |
| ERR,9 | Minimum class size required |
| ERR,11 | Next unit cannot be the same as this unit |
| ERR,12 | Next course unit not found |
| ERR,13 | Certificate type code invalid |
| ERR,14 | Minimum size cannot exceed maximum size |
| ERR,15 | Course code not found |
| ERR,16 | Course unit short name already exists |
| ERR,19 | Record lock warning (file: SGMCCU) |
| ERR,20 | Course unit not found |
| ERR,21 | Certificate type required |
| ERR,22 | Fee records exist - cannot delete |
| ERR,23 | Class records exist - cannot delete |
| ERR,24 | Next unit creates a circular conversion chain |
| ERR,25 | Record deleted successfully |
| ERR,26 | This unit is referenced as a next unit by another unit - cannot delete |
| ERR,27 | Level number exceeds course maximum level |
| ERR,29 | Age range invalid - both from and to required |
| ERR,30 | Age to cannot be less than age from |
| ERR,31 | Number of lessons per month required |
| ERR,32 | Number of lessons exceeds system maximum |
| ERR,33 | Number of lessons below system minimum |
| ERR,38 | Course fee term code not found |

---

## 12. Modification History

| Date | Author | Description |
|---|---|---|
| 29/05/2000 | TAYLH | Program created |
| 11/09/2000 | TAYLH | Initial modification |
| 18/07/2002 | TAYLH | Check class master and course unit fee before delete |
| 13/01/2004 | TAYLH | Allow level number to be zero |
| 13/07/2004 | TAYLH | Call SGM637 after add; allow SGM637 call |
| 09/06/2006 | TAYLH | Add copy function |
| 01/11/2006 | TAYLH | Next unit cannot be same as convert-to unit |
| 03/11/2006 | TAYLH | Add change log for add/delete/change operations |
| 14/05/2008 | TAYLH | Remove auto-call to other MTD programs for EDU users |
| 01/12/2009 | TeeCH | Add On-Demand course unit maintenance (SGM577 call) |
| 07/01/2010 | TeeCH | Call SGM637 only when SGMCUX record exists |
| 13/01/2011 | Janice Tay | Check course unit exists in next course unit master before delete |
| 21/10/2011 | Janice Tay | Check student class exists before allow maintenance; block if enrolment started |
| 14/11/2011 | Janice Tay | Move unit book and copy rec before class exist check |
| 20/04/2012 | Janice Tay | Allow min/max/next changes even when class exists |
| 04/07/2013 | Janice Tay | Add extension file fields (lessons, age from/to) |
| 24/01/2014 | Janice Tay | Continued extension file amendments |
| 22/04/2014 | Janice Tay | Copy: set off *IN51 if *IN52 off; remove lessons/month default |
| 09/01/2019 | TAYLH | Amend age group logic (dec values) |
| 29/11/2024 | TAYLH | Block maintenance if course unit number exists in class master/fee |
| 10/03/2025 | TAYLH | Display course term fee; allow change if different |
| 05/06/2025 | TAYLH | Show changed course term fee description |
| 26/06/2025 | TAYLH | Remove age group decimal check restriction |

---

## 13. Audit Trail

SGM530 maintains a full change log via the CHG001 utility. The log captures the file name (SGMCCU), the record key (SGUNUM), the program name (SGM530), and the operation type (*ADD, *CHG, *DEL) along with before and after field values.

---

## 14. Security and Access Control

Authentication is enforced by SGM580 with USRGRP='SCH' and MINLVL=1. Users who do not have a valid school user profile in SCHUSR are denied access and the program terminates at the CLP level before SGM530 is invoked.

---

## 15. Batch Processing

Cmd05 on SCRN1 triggers batch printing of the course unit listing by calling SGM532 via SBMPGM. The user is returned to SCRN1 immediately; the print job is submitted asynchronously.

---

## 16. Known Gaps and Limitations

- DEV500 (record lock handler) is called at GETREC but its source is available in BIBASSRC/CTLSRC.
- Level number validation checks SGCMLV from SGMCCT, but SGCMLV must be non-zero for the check to apply.
- SGMCCV circular reference check applies only to the conversion chain; a simple WGUNSN=WGUSNM check covers the immediate self-reference case.

---

## 17. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | SCRN1 and SCRN2 process flow with all command key routes |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component dependency graph by type |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | SGM530CL to all callee programs |
| Fig 4 | diagrams/fig4_erd.jpg | Entity relationship diagram |

---

## 18. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

```mermaid
flowchart TD
    A[SGM530CL] --> B[SGM580 Auth]
    B --> |CANCOD=OK| C[SGM530 Main]
    B --> |CANCOD!=OK| Z[End]
    C --> S1[SCRN1 Course Unit Name]
    S1 --> |Cmd01| Z
    S1 --> |Cmd03| SGM551[SGM551 Unit Search]
    S1 --> |Cmd04| SGM637[SGM637 Extension Maint]
    S1 --> |Cmd05| SGM532[SGM532 Print via SBMPGM]
    S1 --> |Cmd07 Accept| VAL1[Validate Name]
    S1 --> |Cmd08| COPY[Copy Record Mode]
    S1 --> |Cmd09| ADD[Add Record Mode]
    VAL1 --> S2[SCRN2 Detail Entry]
    COPY --> S2
    ADD --> S2
    S2 --> |Cmd01| S1
    S2 --> |Cmd02| SGM551
    S2 --> |Cmd03| SGM507[SGM507 Course Search]
    S2 --> |Cmd07 Accept| SAVE[Save Record]
    S2 --> |Cmd24| DEL[Delete Record]
    SAVE --> |On-Demand type| SGM577[SGM577 On-Demand Setup]
    SAVE --> S1
    DEL --> S1
```

---

## 19. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 20. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 21. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

---

## 22. Appendix A: Dependency Availability Matrix

| Program / File | Source Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| DATE10 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SBMPGM | BIBASSRC/CTLSRC | Available (CTLSRC) |
| CHG001 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) |
| SGM551 | BIBASSRC/SCSRC | Available |
| SGM507 | BIBASSRC/SCSRC | Available |
| SGM637 | BIBASSRC/SCSRC | Available |
| SGM577 | BIBASSRC/SCSRC | Available |
| SGM532 | BIBASSRC/SCSRC | Available |
| SGMCCU | BIBASSRC database | Available |
| SGMCCA | BIBASSRC database | Available |
| SGMCCT | BIBASSRC database | Available |
| OPTIONS | BIBASSRC database | Available |

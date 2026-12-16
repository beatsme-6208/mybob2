# SGM528 - Course Unit Fee Maintenance
## Complete Functional Specification

**Module:** SGM528  
**Menu Description:** Course Unit Fee Maintenance  
**Primary Controller:** SGM528CL  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

Course Unit Fee Maintenance (SGM528) manages the Course Unit Fee file (SGMCUF), which records the fees charged per course unit per store per peak-hour indicator per effective date. This is one of the most heavily amended programs in the system, with over 20 modification stamps spanning 2000-2023, reflecting ongoing adjustments to fee rounding rules, active-class validation, and end-date handling.

The program is a two-screen maintenance application:
- **SCRN1** (green-screen title: 'Maintain Course Unit Fee', DDS record format: SCRN1) is the primary navigation and entry screen.
- **SCRN3** (DDS record format: SCRN3) is the print filter screen invoked by Cmd05.
- **SCRN2** (DDS record format: SCRN2) is the detail editing screen for a specific fee record.

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM528 |
| Controller CLP | SGM528CL |
| Menu entry | Course Unit Fee Maintenance |
| Author | TEECH |
| Created | 21 June 2000 (original SGM508) |
| Last modified | 22 February 2023 (TAYLH) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~850 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM528CL | CLP | 32 | Controller - auth via SGM580, calls SGM528 |
| SGM528 | RPG OPM | ~850 | Course Unit Fee Maintenance |
| SGM528FM | DDS DSPF | ~180 | SCRN1 (navigation/entry), SCRN2 (detail), SCRN3 (print filter) |

---

## 4. Program Architecture

SGM528CL calls SGM580 for school user authentication (USRGRP=SCH, MINLVL=1, PRGNM='SGM528'). On authentication success, SGM528 is called with the school user number. The program reads INVDAT (invoice date file), OPTIONS, and MENUPRF at startup to initialise system date, GST rate (via RTRGST subroutine), and user access level.

---

## 5. Screen Flow

```
SGM528CL
  |
  +-- SGM580 (Authentication)
  |
  +-- SGM528 (Main Program)
       |
       +-- SCRN1: Course Unit Fee Entry/Navigation
       |     |
       |     +-- Cmd01: Return
       |     +-- Cmd02: Search Course Unit Fee --> calls SGM531
       |     +-- Cmd03: Search Course Unit --> calls SGM551
       |     +-- Cmd04: Search School/Store --> calls SGM526
       |     +-- Cmd05: Print Listing --> SCRN3 filter then calls SGM552
       |     +-- Cmd07: Accept (validate and go to SCRN2)
       |     +-- Cmd08: Search Suspended Unit fee --> calls SGM681
       |     +-- Roll keys: Navigate SGMCUF
       |
       +-- SCRN3: Print Filter (from Cmd05)
       |
       +-- SCRN2: Fee Detail Entry/Edit
             |
             +-- Cmd01: Return to SCRN1
             +-- Cmd07: Accept (save fee record)
             +-- Cmd24: Delete fee record
```

---

## 6. Screen Descriptions

### SCRN1 - Fee Navigation
(green-screen title: 'Maintain Course Unit Fee', DDS record format: SCRN1)

Key input fields: Course Unit Code (CUNIT, 8A), Store Number (SNUM, 3Y0), Hours Indicator (PEAKHR, 1A), Fee Start Date (FEESDT, 8Y0 in DMY format).

Command keys: Cmd01=Return, Cmd02=Search fee record, Cmd03=Search course unit, Cmd04=Search school/store, Cmd05=Print, Cmd07=Accept, Cmd08=Search suspended unit.

### SCRN2 - Fee Detail
Key fields: fee amount, effective date (YYYYMM), end date (YYYYMM), royalty percentage.

### SCRN3 - Print Filter
Filter fields: Course Unit Code, Store Number, Fee Start Date (DMY), Active/Inactive flag.

---

## 7. Business Rules

### BR-001: School User Authentication
Access requires a valid school user. SGM580 is called with USRGRP='SCH', MINLVL=1.

### BR-002: Course Unit Required
The course unit short name must be provided and must exist in SGMCCU (via SGMCCUL1). ERR,1/ERR,12 on failure.

### BR-003: Store Number Validation
If a store number is provided, it must exist in TBLSTR (store master). ERR,7 on failure.

### BR-004: Hours Indicator Required and Valid
The hours indicator (peak/off-peak type) must be provided and must be a valid code in the SOPTYP partition of TBLFILE. '?' entry triggers popup via TBLF03. ERR,8/ERR,10 on failure.

### BR-005: Fee Effective Date in YYYYMM Format
Since October 2010, effective dates and end dates must be in YYYYMM format (not DDMMYYYY). An invalid format returns ERR,13.

### BR-006: Fee Amount Odd-Cent Validation (Add mode)
When adding a new fee record, the total fee including GST must not have odd cents (1,2,3,4,6,7,8,9). This was introduced in November 2008. The check applies to add mode and change-of-amount mode (since May 2012). ERR for odd cent amounts.

### BR-007: Active Class Check Before Ending a Fee
Before an end date can be applied to a fee, the system checks for active normal-type classes (SGMCLSL4) and active student classes (SSTMTML2). If active records exist, the fee cannot be ended. This check was removed and restored six times between 2015 and 2023 for data-entry period-end windows.

### BR-008: Suspended Unit Termination on Fee End
When a fee is ended (end date set), if the course unit is suspended, SGM680 (Suspended Course Unit) is called to handle termination of suspended records for that unit.

### BR-009: GST Integration
The program retrieves the current GST rate at startup via RTRGST. The GST rate is used in the odd-cent validation calculation.

### BR-010: Print Filter (SCRN3)
Cmd05 opens SCRN3 allowing the user to filter the print by course unit, store, start date, and active/inactive flag. After filter validation (including SGM525 date format check and SST510 year range check), SGM552 (the batch report program) is called.

### BR-011: Add and Copy Removed (April 2021)
As of April 2021 (TAYLH), the Cmd09 (Add) and copy command keys were removed from SCRN1. New fee records can no longer be added from this screen.

### BR-012: Search Suspended Unit (Cmd08)
Cmd08 on SCRN1 calls SGM681 (Suspended Course Unit Enquiry) to find suspended fee records for the entered course unit and school.

---

## 8. Validation Rules

| Field | Condition | Error |
|---|---|---|
| Course unit | Blank | ERR,1 |
| Course unit | Not found | ERR,12 |
| Store number | Not in TBLSTR | ERR,7 |
| Hours indicator | Blank | ERR,8 |
| Hours indicator | Invalid code | ERR,10 |
| Fee effective date | Zero | ERR (date required) |
| Fee amount | Odd cents (add/change) | ERR |
| Active classes | Exist when ending fee | ERR (class active) |
| Print: course unit | Not found | ERR,14 |
| Print: store | Not in TBLSTR | ERR,15 |
| Print: active flag | Not Y/N/blank | ERR,16 |
| Print: start date | Invalid format | ERR,17 |

---

## 9. Database Files

| File | Type | Key | Access | Description |
|---|---|---|---|---|
| SGM528FM | DSPF | -- | CF | Display file |
| MENUCTL | PF | 1 | CHAIN | Screen header |
| MENUPRF | PF | USERID | CHAIN | Menu user profile (access level) |
| SCHUSR | PF | SCHUID | CHAIN | School user master |
| SGMCUF | PF | SGUNUM+SNUM+PEAKHR+FEEYMD | UPDATE/WRITE | Course Unit Fee |
| TBLSTR | PF | STRNUM | CHAIN | Store Master |
| SGMCCU | PF | SGUNUM | CHAIN | Course Unit Master |
| SGMCCUL1 | LF | SGUSNM | CHAIN | Course Unit by Short Name |
| SGMCCT | PF | SGCNUM | CHAIN | Course Master |
| TBLFLD | PF | TBLNAM+TBLVAL | CHAIN | Table Fields |
| INVDAT | PF | -- | READ | Invoice Date |
| OPTIONS | PF | CTLKEY | CHAIN | System Options |
| SGMCLSL4 | LF | -- | CHAIN | Class Master L4 (active class check) |
| SSTMTML2 | LF | -- | CHAIN | Student Movement T L2 (active student check) |

---

## 10. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available | Authentication |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date with century |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date format conversion |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) | Hours indicator popup |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) | Hours indicator validation |
| SGM531 | BIBASSRC/SCSRC | Available | Course Unit Fee search popup |
| SGM551 | BIBASSRC/SCSRC | Available | Course Unit search popup |
| SGM526 | BIBASSRC/SCSRC | Available | School/Store search popup |
| SGM525 | BIBASSRC/SCSRC | Available | Date validity check |
| SGM552 | BIBASSRC/SCSRC | Available | Course unit fee print (batch) |
| SGM681 | BIBASSRC/SCSRC | Available | Suspended course unit enquiry |
| SST510 | BIBASSRC/SCSRC | Available | Year range validation |
| GETGST | BIBASSRC/MMSRC | Available (MMSRC) | Current GST rate retrieval |

---

## 11. Modification History (Key Entries)

| Date | Author | Description |
|---|---|---|
| 21/06/2000 | TEECH | Program created (as SGM508) |
| 13/06/2006 | TeeCH | Add F3 copy fee function |
| 23/04/2008 | Janice Tay | Check franchisor royalty % on update |
| 10/11/2008 | TeeCH | Block odd-cent total fee on add |
| 18/08/2009 | TeeCH | Odd-cent check for add mode only |
| 08/02/2010 | TeeCH | Check active class when updating end date |
| 05/05/2010 | TeeCH | Skip active class check for On-Demand courses |
| 18/10/2010 | TeeCH | Change date format to YYYYMM |
| 21/05/2012 | Janice Tay | Odd-cent check on change; active class and student checks |
| 06/06/2012 | Janice Tay | Add suspended unit search and termination call |
| 11/07/2013 | TeeCH | Fix endless loop in file reading |
| 12/03/2014 | TeeCH | Remove franchisor percentage validation |
| 2015-2023 | TAYLH (multiple) | Active class check repeatedly toggled for maintenance windows |
| 14/04/2021 | TAYLH | Remove Add and Copy command keys |
| 22/02/2023 | TAYLH | Re-add active class check |

---

## 12. Known Gaps

- Cmd09 (Add) was removed in April 2021. New fee records cannot be added from this screen. The mechanism for adding new fee records is unknown from source alone.
- The active-class check was toggled six times between 2015 and 2023, indicating a recurring operational need to bypass it during year-end maintenance periods.

---

## 13. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | Process flow for all screens |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component dependency graph |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | SGM528CL to all callee programs |
| Fig 4 | diagrams/fig4_erd.jpg | Entity relationship diagram |

---

## 14. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 15. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 16. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 17. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

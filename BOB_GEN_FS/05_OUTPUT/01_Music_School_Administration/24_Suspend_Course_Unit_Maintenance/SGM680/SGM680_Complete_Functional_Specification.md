# SGM680 - Suspend Course Unit Maintenance
## Complete Functional Specification

**Module:** SGM680  
**Menu Description:** Suspend Course Unit Maintenance  
**Primary Controller:** None (called directly)  
**Area:** Music School Administration  
**Document Version:** 1.0  
**Generated:** December 2026 (Session 27)  
**Source:** Live IBM i - BIBASSRC/SCSRC  

---

## 1. Executive Summary

Suspend Course Unit Maintenance (SGM680) manages the Suspended Course Unit Fee file (SGMCFX), which records suspensions of a course unit fee at a specific school for a specific class hours type effective from a given date. The program has no CLP controller - it is called directly from the IBM i menu or by other programs (notably SGM528). It is a single-screen maintenance application.

**Screen structure:**
- **SCRN1** (green-screen title: 'Suspend Course Unit Maintenance', DDS record format: SCRN1) is the entry and maintenance screen.

No authentication CLP exists. Access control is by IBM i menu authority and the MENUPRF user profile file.

---

## 2. System Context

| Item | Value |
|---|---|
| Program ID | SGM680 |
| Controller CLP | None |
| Menu entry | Suspend Course Unit Maintenance |
| Author | Janice Tay |
| Created | 20 April 2012 |
| Last modified | 24 July 2012 (TAYLH) |
| Source file | BIBASSRC/SCSRC |
| Lines of source | ~400 |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM680 | RPG OPM | ~400 | Suspend Course Unit Maintenance (no CLP) |
| SGM680FM | DDS DSPF | ~200 | SCRN1 (maintenance screen) |

---

## 4. Program Architecture

SGM680 reads MENUPRF at startup to identify the current user's access level (INUSR#). It chains MENUCTL for the screen header. Date is obtained from DAT508 (DDMMYYYY format), converted with DAT507 to YMD. The program supports navigation via roll keys on SGMCFXL1 (logical by unit+school), Cmd02 search via SGM681, Cmd03 course unit search via SGM551, Cmd04 school search via SGM526, Cmd09 add new record, and Cmd10 add multi-school records via SGM686.

Indicators: *IN51=add new record mode, *IN52=copy record mode (copy was removed in later amendments).

---

## 5. Screen Flow

```
SGM680 (called directly)
  |
  +-- SCRN1: Suspend Course Unit Entry
        |
        +-- Cmd01: Return (exit)
        +-- Cmd02: Search Suspended Unit --> calls SGM681
        +-- Cmd03: Search Course Unit --> calls SGM551
        +-- Cmd04: Search School --> calls SGM526
        +-- Cmd07: Accept (validate and save)
        +-- Cmd09: Add New Record
        +-- Cmd10: Add Multi-School Records --> calls SGM686
        +-- Roll keys: Navigate SGMCFXL1
```

---

## 6. Screen Descriptions

### SCRN1 - Suspend Course Unit Entry
(green-screen title: 'Suspend Course Unit Maintenance', DDS record format: SCRN1)

Key input fields:
- Course Unit Code (WGUSNM, 8A)
- Suspend School (WFXSTR, 3Y0)
- Class Hour Type (WFXPEK, 1A)
- Suspend Effective Date (VFXEFD, 8Y0 in DMY format)

Command keys: Cmd01=Return, Cmd02=Search Suspended Unit, Cmd03=Search Course Unit, Cmd04=Search School, Cmd07=Accept, Cmd09=Add, Cmd10=Add Multi-School.

---

## 7. Business Rules

### BR-001: No CLP controller - access via IBM i menu authority
SGM680 has no CLP controller. It is called directly. Access is controlled by IBM i menu authority and the MENUPRF user profile.

### BR-002: Course unit must exist
The course unit short name must correspond to an existing course unit in SGMCCU (via SGMCCUL1). ERR,2 on failure.

### BR-003: School required
The school number must be provided (ERR,3) and must exist in TBLSTR (store master, ERR,4).

### BR-004: Class hours type required and valid
The class hours type must be a valid SOPTYP code from TBLFILE (via TBLF04). '?' entry triggers popup via TBLF03. ERR,5/ERR,6 on failure.

### BR-005: Effective date required, valid format, and valid year range
The effective date must be provided (ERR,7), in valid DDMMYYYY format (checked via SGM525, ERR,8), and within an acceptable year range (checked via DAT506, ERR message if out of range).

### BR-006: Add mode (*IN51)
Cmd09 sets *IN51 (add mode), initialises school/hour/date fields, and sets default status to 'A' (active). The user enters the details and presses Cmd07 to save.

### BR-007: Change mode
When an existing record is loaded (via search or roll keys), the user can change the status or effective date and press Cmd07 to save.

### BR-008: Status validation for change mode
In change mode, the status code must be 'I' (inactive) or '?' (from source comment, confirmed: 130812 amendment). Status 'A' is set only on new records.

### BR-009: Multi-school add via SGM686
Cmd10 calls SGM686 to add suspension records for multiple schools at once for the same course unit, hour type, and effective date.

---

## 8. Validation Rules

| Field | Condition | Error |
|---|---|---|
| Course unit | Blank | ERR,1 |
| Course unit | Not in SGMCCU | ERR,2 |
| School number | Zero | ERR,3 |
| School number | Not in TBLSTR | ERR,4 |
| Class hours type | Blank | ERR,5 |
| Class hours type | Invalid code | ERR,6 |
| Effective date | Zero | ERR,7 |
| Effective date | Invalid DDMMYYYY | ERR,8 |
| Effective date | Out of year range | ERR (DAT506) |

---

## 9. Database Files

| File | Type | Key | Access | Description |
|---|---|---|---|---|
| SGM680FM | DSPF | -- | CF | Display file |
| MENUPRF | PF | USERID | CHAIN | Menu user profile |
| MENUCTL | PF | 1 | CHAIN | Screen header |
| SCHUSR | PF | SCHUID | CHAIN | School user master |
| TBLSTR | PF | STRNUM | CHAIN | Store master |
| SGMCCU | PF | SGUNUM | CHAIN | Course Unit Master |
| SGMCCUL1 | LF | SGUSNM | CHAIN | Course Unit by Short Name |
| SGMCLSL1 | LF | -- | CHAIN | Class Master L1 (active class check) |
| SGMCUF | PF | -- | CHAIN | Course Unit Fee |
| SGMCFX | PF | -- | WRITE/UPDATE | Suspended Course Unit Fee |
| SGMCFXL1 | LF | SFXUNM+SFXSTR | READ/READP | Suspended fee by unit+school |

---

## 10. External Dependencies

| Program | Library | Status | Purpose |
|---|---|---|---|
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) | System date with century |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) | Date format conversion |
| DAT506 | BIBASSRC/CTLSRC | Available (CTLSRC) | Year range validation |
| TBLF03 | BIBASSRC/MMSRC | Available (MMSRC) | Hours type popup |
| TBLF04 | BIBASSRC/MMSRC | Available (MMSRC) | Hours type validation |
| SGM551 | BIBASSRC/SCSRC | Available | Course unit search |
| SGM526 | BIBASSRC/SCSRC | Available | School search |
| SGM525 | BIBASSRC/SCSRC | Available | Date format validation |
| SGM681 | BIBASSRC/SCSRC | Available | Suspended course unit enquiry |
| SGM686 | BIBASSRC/SCSRC | Available | Multi-school suspension add |

---

## 11. Modification History

| Date | Author | Description |
|---|---|---|
| 20/04/2012 | TAYLH | Program created |
| 30/05/2012 | TAYLH | Remove check for no active student |
| 18/06/2012 | TAYLH | Pass unit number when calling SGM681 |
| 24/07/2012 | TAYLH | Call SGM686 for multi-school add; default fields on Cmd02; remove status check on add mode; for change mode check status = I or ? |

---

## 12. Diagram Index

| Figure | Filename | Description |
|---|---|---|
| Fig 1 | diagrams/fig1_process_flow.jpg | SCRN1 process flow |
| Fig 2 | diagrams/fig2_component_graph.jpg | Component dependency graph |
| Fig 3 | diagrams/fig3_call_hierarchy.jpg | SGM680 call hierarchy |
| Fig 4 | diagrams/fig4_erd.jpg | Entity relationship diagram |

---

## 13. Process Flow Diagram

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 14. Component Graph Diagram

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 15. Call Hierarchy Diagram

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

---

## 16. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

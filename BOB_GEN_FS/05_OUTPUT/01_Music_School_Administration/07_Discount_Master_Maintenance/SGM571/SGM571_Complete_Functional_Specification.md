# SGM571 -- Discount Details Maintenance
## Complete Functional Specification

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module Number:** 07b (S No 6)
**Primary Program:** SGM571CL / SGM571
**System Area:** Music School Administration
**Output Folder:** `05_OUTPUT\01_Music_School_Administration\07_Discount_Master_Maintenance\SGM571\`

---

## Table of Contents

1. Executive Summary
2. Module Overview
3. Source File Inventory
4. Program Architecture
5. Process Flow
6. Screen Layouts
7. Data Files Used
8. Business Logic
9. Validation Rules
10. Error Handling
11. External Program Calls
12. Security and Authority
13. Modification History
14. Database Design
15. Performance Considerations
16. Known Gaps and Issues
17. Appendix A -- Dependency Availability Matrix
18. Appendix B -- Source Member Listings
19. Appendix C -- Program Call Matrix

---

## 1. Executive Summary

SGM571 is the **detail maintenance program** for the Student Discount Master. It maintains the discount band records (SGMDSD) for a given discount code header (SGMDSH). Each band defines a contiguous numeric range (Level From to Level To) and an associated Discount Rate percentage. The program enforces strict non-overlapping band validation to ensure bands within a discount code never share or overlap any numeric value. SGM571 supports both standalone invocation (via SGM571CL from the menu) and cascaded invocation (called from SGM570 immediately after a new discount header is saved).

---

## 2. Module Overview

| Attribute | Value |
|---|---|
| Module Name | Discount Details Maintenance |
| Primary CL Program | SGM571CL |
| Main RPG Program | SGM571 |
| Display File | SGM571FM |
| Source File | BIBASSRC/SCSRC |
| Created By | Tay Lai Hoon Janice (TAYLH) |
| Creation Date | 01/06/2001 |
| Last Modified | 09/09/2010 (TAYLH -- Allow Level From = 0) |
| Program Type | OPM RPG/400 (create/update/delete) |
| Screen Style | 24x80 DS3, two-screen flow (SCRN1 navigation + SCRN2 detail entry) |
| Authentication | SGM580 (School User, minimum level 1) -- standalone path only |
| Total Source Lines | CLP: 29L, RPG: 412L, DSPF: 130L |

---

## 3. Source File Inventory

### 3.1 Primary Programs

| Member | Type | Lines | Source File | Description |
|---|---|---|---|---|
| SGM571CL | CLP | 29 | BIBASSRC/SCSRC | Controller -- auth and call |
| SGM571 | RPG OPM | 412 | BIBASSRC/SCSRC | Discount Details Maintenance main program |
| SGM571FM | DSPF | 130 | BIBASSRC/SCSRC | Display file -- SCRN1 (navigation) + SCRN2 (detail entry) |

### 3.2 Database Files

| File | Type | Key | Description |
|---|---|---|---|
| SGMDSD | PF | SDSCDE (2,0) + SDSLVF (2,0) | Discount Master Detail bands (read/write/update/delete) |
| SGMDSH | PF | SDSCDE (2,0) | Discount Master Header (read-only reference) |
| SCHUSR | PF | SCHNUM (5,0) | School User Master (audit name resolution) |
| EDUUSR | PF | EDUNUM (5,0) | Education User Master (user type identification) |
| HRDUSR | PF | HRDNUM (5,0) | HRD User Master (user type identification) |
| MENUCTL | PF | Implicit (key=1) | Screen header control |

### 3.3 Sub-Programs Called

| Program | Type | Called From | Description |
|---|---|---|---|
| SGM580 | RPG OPM | SGM571CL | School user authentication (standalone path only) |
| DATE10 | RPG OPM | SGM571 | Get system date with century |
| DAT507 | RPG OPM | SGM571 | Date format conversion (YMD to DMY for display) |
| SGM572 | RPG OPM | SGM571 (Cmd02) | Discount code search popup |
| SGM573 | RPG OPM | SGM571 (Cmd03) | Discount band detail search popup |
| SGM574CL | CLP | SGM571 (Cmd05) | Batch print controller |
| DEV500 | RPG OPM | SGM571 | Record lock dialog |
| TBLF04 | RPG OPM | SGM571 | Table value lookup (student type/user group descriptions) |

---

## 4. Program Architecture

### 4.1 CL Controller (SGM571CL)

SGM571CL performs these steps:
1. Declare variables including &PRGNM='SGM571', &MINLVL=1.
2. Retrieve current user profile via RTVUSRPRF.
3. Call SGM580 for school user authentication (SCH, minimum level 1).
4. If CANCOD != 'OK', jump to END.
5. Call SGM571 with &INNBR (user number) and &DSCCDE (discount code, default 0).

**Note:** The CLP comment reads "Opening Hours Details Maintenance" -- this is a copy-paste error in the source. The program is Discount Details Maintenance.

### 4.2 RPG Main Program (SGM571)

**Entry Parameters:**
- INNUMA (5,0) -- user number from SGM571CL or SGM570
- INNUMB (2,0) -- discount code (0 if called from menu; pre-populated if cascaded from SGM570)

**Initialisation:**
- Identify user type: chain EDUUSR (*IN68), HRDUSR (*IN67), set *IN66 if both.
- Chain MENUCTL for school name and screen ID.
- Call DATE10 for system date, TIME opcode for system time.
- If INNUMB != 0: chain SGMDSH to load discount description (WDSDSC) for the passed code.
- Set WDSLVF = 0.
- Display SCRN1.

**SCRN1 Main Loop:**
- Cmd01 (KA): Return to caller.
- Cmd02 (KB): Call SGM572 search popup (filtered by user type).
- Cmd03 (KC): Call SGM573 band search popup (mode 'M' -- maintenance).
- Cmd05 (KE): Print via SGM574CL (batch job).
- Cmd07 (KG): Validate discount code, proceed to SCRN2 (GETREC).
- Cmd09 (KI): Add new band -- GETNO auto-assigns Level From.
- Roll keys: Navigate SGMDSD records for the current code.

**SCRN2 Processing:**
- Cmd01 (KA): Cancel -- if new record (*IN51 ON), delete tentative SGMDSD; return to SCRN1.
- Cmd07 (KG): Validate Level To, Discount Rate, overlap checks; save.
- Cmd24 (KY): Delete the single SGMDSD band (existing records only, N51).

---

## 5. Process Flow

![Process Flow Diagram](diagrams/fig1_process_flow.jpg)

```
SGM571CL invoked (standalone) or SGM571 called directly (cascade from SGM570)
  |
  +-> [Standalone] Auth via SGM580 (SCH, MINLVL=1)
  |     +-- CANCOD != 'OK' --> END
  |
  +-> SGM571 Init (user type, MENUCTL, DATE10, INNUMB pre-load)
  |
  +-> [SCRN1 Loop]
        |
        +-- Cmd01 --> Return
        +-- Cmd02 --> SGM572 (discount code search)
        +-- Cmd03 --> SGM573 (band search, mode M)
        +-- Cmd05 --> SGM574CL (batch print)
        +-- Cmd09 --> GETNO (auto-assign LevelFrom), GETREC, SCRN2
        +-- Cmd07 --> Validate WDSCDE, GETREC
              |
              +-> [SCRN2 Loop]
                    |
                    +-- Cmd01 --> Cancel (delete tentative if *IN51), return SCRN1
                    +-- Cmd07 --> Validate LevelTo + Rate + Overlap, UPDATR/WRITER
                    +-- Cmd24 --> Delete SGMDSD, return SCRN1
```

---

## 6. Screen Layouts

### 6.1 SCRN1 -- Discount Details Maintenance (green-screen title: 'Discount Details Maintenance', DDS record format: SCRN1)

| Field | Type | Usage | Description |
|---|---|---|---|
| WDSCDE | 2Y,0 | Input | Discount code -- primary navigation key |
| WDSDSC | 40A | Output | Discount description (resolved from SGMDSH) |
| WDSLVF | 2Y,0 | Input | Level From -- entry or populated from SGM573 |
| ERROR | 60A | Output | Error message (red, row 22) |

**Command Keys:**

| Key | Description |
|---|---|
| Cmd01 | Return to caller |
| Cmd02 | Open SGM572 discount code search popup |
| Cmd03 | Open SGM573 discount band search popup |
| Cmd05 | Submit batch print (SGM574CL) |
| Cmd07 | Accept -- validate and proceed to SCRN2 |
| Cmd09 | Add new band |
| Roll Up/Down | Browse bands for current discount code |

### 6.2 SCRN2 -- Discount Details Maintenance Detail (green-screen title: 'Discount Details Maintenance', DDS record format: SCRN2)

| Field | Type | Usage | Description |
|---|---|---|---|
| WDSCDE | 2Y,0 | Output | Discount code (read-only on SCRN2) |
| WDSDSC | 40A | Output | Discount description (read-only) |
| WDSHRT | 8A | Output | Short name (from SGMDSH) |
| WDSSTY | 1A | Output | Student type (resolved via TBLF04) |
| WDSSTT | description | Output | Student type description |
| WDSUSR | 1A | Output | User group (from SGMDSH) |
| WDSUST | description | Output | User group description |
| WDSLVF | 2Y,0 | Output | Level From (display only -- immutable) |
| WDSLVT | 2Y,0 | Input *IN23 | Level To -- mandatory entry |
| WDSRAT | 5Y,2 | Input *IN24 | Discount Rate percentage |

**Command Keys:**

| Key | Condition | Description |
|---|---|---|
| Cmd01 | Always | Cancel and return to SCRN1 |
| Cmd07 | Always | Accept and save |
| Cmd24 | N51 (existing records only) | Delete this band |

---

## 7. Data Files Used

### 7.1 SGMDSD -- Discount Master Detail

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Discount Code | SDSCDE | 2,0 | First key component -- links to SGMDSH |
| Level From | SDSLVF | 2,0 | Second key component -- immutable after creation |
| Level To | SDSLVT | 2,0 | Upper bound of discount band |
| Discount Rate | SDSRAT | 5,2 | Discount percentage (0.01 to 100.00) |
| Created Date | SDSCDT | 8,0 | Audit: creation date (YMD) |
| Created Time | SDSCTI | 6,0 | Audit: creation time |
| Created User | SDSCID | 5,0 | Audit: created by user number |
| Updated Date | SDSUDT | 8,0 | Audit: last update date |
| Updated Time | SDSUTI | 6,0 | Audit: last update time |
| Updated User | SDSUID | 5,0 | Audit: last updated by user number |

### 7.2 SGMDSH -- Discount Master Header

Read-only reference. Key: SDSCDE (2,0). Provides discount description, short name, student type, and user group for SCRN2 display.

### 7.3 SCHUSR -- School User Master

Chained by SDSUID to resolve user number to user name for audit display on SCRN2.

### 7.4 EDUUSR / HRDUSR

Used at startup to identify user type (EDU = *IN68, HRD = *IN67). Controls which discount codes are shown by SGM572.

---

## 8. Business Logic

### 8.1 Auto-Assignment of Level From (GETNO Subroutine)

When the user presses Cmd09 (Add), the GETNO subroutine calculates Level From automatically:
- SETLL SGMDSD by discount code (INNUMB).
- READE all bands: find the highest SDSLVT.
- If bands exist: WDSLVF = highest SDSLVT + 1.
- If no bands exist: WDSLVF = 0 (post-2010 amendment; previously defaulted to 1).

### 8.2 Tentative Write Pattern (GETREC Subroutine)

When a new record is accepted on SCRN1:
- Write SGMDSD immediately with SDSLVT = 0 and SDSRAT = 0 (tentative).
- Set *IN51 ON (new record flag).
- Display SCRN2 for the user to enter Level To and Rate.
- On Cmd07 (save): update with SDSLVT and SDSRAT.
- On Cmd01 (cancel): chain SGMDSD and DELETE the tentative record.

### 8.3 Non-Overlapping Band Validation

**Pass 1 -- Level From Overlap (new records only):**
Before displaying SCRN2, the program reads all existing SGMDSD bands for the code. If WDSLVF falls within any existing band's range (SDSLVF <= WDSLVF <= SDSLVT), ERR,9 is raised: "Level from will overlap with other record."

**Pass 2 -- Level To Overlap (all saves):**
On Cmd07, the program reads all SGMDSD bands for the code, skipping the current band. If WDSLVT falls within any other band's range (SDSLVF <= WDSLVT <= SDSLVT), ERR,10 is raised: "Level to is overlapping with other record."

Together, these ensure no two bands share any numeric level value.

### 8.4 Level From Immutability

Level From (SDSLVF) is part of the composite primary key. Once written, it cannot be changed. To correct a Level From value, the user must delete the band and add a new one.

### 8.5 Level From = 0 Allowed (since 09/09/2010)

A TAYLH amendment on 09/09/2010 commented out the check that previously required Level From > 0 (ERR,3 and ERR,4). Level From = 0 is now a valid business value.

### 8.6 Cascade vs Standalone

SGM571 is designed to run both ways:
- **Standalone:** Invoked via SGM571CL with an empty discount code. Auth check runs.
- **Cascade:** Called directly by SGM570 after saving a new header. Auth is bypassed (already done by SGM570CL). The discount code is pre-populated via INNUMB.

---

## 9. Validation Rules

| ID | Input | Rule | Error on Fail |
|---|---|---|---|
| V-001 | Discount Code (SCRN1) | Must be non-zero | "Discount code must be entered." |
| V-002 | Discount Code (SCRN1) | Must exist in SGMDSH | "Discount code is not valid." |
| V-003 | Level From (new) | Must not fall within any existing band | "Level from will overlap with other record." |
| V-004 | Level To (SCRN2) | Must be non-zero | "Discount level to must be entered." |
| V-005 | Level To (SCRN2) | Must be >= Level From | "Discount Level to must be >= level from." |
| V-006 | Level To (SCRN2) | Must not fall within any existing band | "Level to is overlapping with other record." |
| V-007 | Discount Rate (SCRN2) | Must be non-zero | "Discount rate must be entered." |
| V-008 | Discount Rate (SCRN2) | Must be > 0 and <= 100 | "Discount rate must be >0 and <= 100." |

---

## 10. Error Handling

### Error Message Table (ERR array)

| Index | Message Text |
|---|---|
| ERR,1 | (ERR,1 not shown -- entry reserved) |
| ERR,5 | Discount level to must be entered. |
| ERR,6 | Discount Level to must be >= level from. |
| ERR,7 | Discount rate must be entered. |
| ERR,8 | Discount rate must be >0 and <= 100. |
| ERR,9 | Level from will overlap with other record. |
| ERR,10 | Level to is overlapping with other record. |
| ERR,11 | Record locked by another user (via DEV500). |

### Record Lock Handling (DEV500)

When a CHAIN against SGMDSD returns a lock (*IN98), DEV500 is called with the lock message. The user may cancel (key 1) or retry indefinitely.

---

## 11. External Program Calls

| Program | Call Point | Key Parameters |
|---|---|---|
| SGM580 | SGM571CL startup | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &CANCOD |
| DATE10 | SGM571 startup | SCDATE (OUT) |
| DAT507 | SGM571 startup | Converts YMD to DMY for screen display |
| SGM572 | SCRN1 Cmd02 | XDSCDE (IN/OUT), ZUSRTY (user type filter) |
| SGM573 | SCRN1 Cmd03 | XDSCDE, XDSLVF, OUTCD1; mode 'M' |
| SGM574CL | SCRN1 Cmd05 | Batch print for the discount code |
| DEV500 | GETREC/RETRY | Record lock dialog |
| TBLF04 | SCRN2 load | Resolves SDSSTY (student type) and SDSUSR (user group) descriptions |

---

## 12. Security and Authority

- Authentication via SGM580 on standalone path only. Cascade path from SGM570 is pre-authenticated.
- User type segmentation via EDUUSR/HRDUSR controls which discount codes appear in the SGM572 search popup.
- Object authority: AUT(*EXCLUDE) recommended; access via menu path only.

---

## 13. Modification History

| Date | Author | Change |
|---|---|---|
| 01/06/2001 | TAYLH | Initial creation |
| 09/09/2010 | TAYLH | Allow Level From = 0; remove mandatory > 0 check (ERR,3 and ERR,4 commented out at lines 218-220) |

---

## 14. Database Design

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

| Relationship | Type | Key |
|---|---|---|
| SGMDSH to SGMDSD | One-to-many | SDSCDE (discount code) |
| SGMDSH to SCHUSR | Reference only | SDSUID to SCHNUM (audit display) |
| EDUUSR / HRDUSR | Reference only | At startup user type identification |

---

## 15. Performance Considerations

- Non-overlapping band validation reads all SGMDSD bands for a code twice per save (once for Level From check, once for Level To check). For typical discount codes with a small number of bands (< 20), this is negligible.
- TBLF04 is called for each SCRN2 load to resolve student type and user group codes.

---

## 16. Known Gaps and Issues

| # | Description | Severity |
|---|---|---|
| 1 | SGM574CL depends on GETQJ, MENU16, and MSGJOBQ -- all missing from BIBASSRC. Cmd05 (Print) will fail at runtime. | High |
| 2 | CLP comment says "Opening Hours Details Maintenance" -- copy-paste error; no runtime impact. | Low |
| 3 | Tentative SGMDSD (SDSLVT=0, SDSRAT=0) persists on job crash. SGM570 orphan guard may not detect tentative rows correctly. | Medium |

---

## 17. Appendix A -- Dependency Availability Matrix

| Program / File | Type | Availability | Location |
|---|---|---|---|
| SGM580 | RPG OPM | Available | BIBASSRC/SCSRC |
| DATE10 | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DAT507 | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DEV500 | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SGM572 | RPG OPM | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGM573 | RPG OPM | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGM574CL | CLP | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| TBLF04 | RPG OPM | Available (MMSRC) | BIBASSRC/MMSRC (staged in _SUBPROGRAMS\) |
| SGMDSD | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGMDSH | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SCHUSR | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| EDUUSR | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| HRDUSR | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| MENUCTL | PF | Available (CTLSRC) | BIBASSRC/CTLSRC (staged in _SUBPROGRAMS\) |
| GETQJ | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC -- required by SGM574CL |
| MENU16 | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC -- required by SGM574CL |
| MSGJOBQ | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC -- required by SGM574CL |

---

## 18. Appendix B -- Source Member Summary

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM571CL | CLP | 29 | Controller: auth (SGM580 SCH MINLVL=1) + CALL SGM571 |
| SGM571 | RPG OPM | 412 | Main program: SCRN1 navigation + SCRN2 detail entry |
| SGM571FM | DSPF | 130 | SCRN1 (Cmd01/02/03/05/07/09 + Roll) + SCRN2 (Cmd01/07/N51 Cmd24) |

---

## 19. Appendix C -- Program Call Matrix

| Caller | Called | Call Point | Purpose |
|---|---|---|---|
| SGM571CL | SGM580 | Startup | Authentication |
| SGM571CL | SGM571 | After auth | Main program |
| SGM571 | DATE10 | Startup | System date with century |
| SGM571 | DAT507 | Startup | Date format conversion |
| SGM571 | SGM572 | SCRN1 Cmd02 | Discount code search |
| SGM571 | SGM573 | SCRN1 Cmd03 | Band search (mode M) |
| SGM571 | SGM574CL | SCRN1 Cmd05 | Batch print |
| SGM571 | DEV500 | GETREC lock | Record lock dialog |
| SGM571 | TBLF04 | SCRN2 load | Student type/user group description |

---

*End of SGM571 Complete Functional Specification*
*Generated: December 2026*

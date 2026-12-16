# SGM581 -- Age Group Table Maintenance
## Complete Functional Specification

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module Number:** 09 (S No 8)
**Primary Program:** SGM581CL / SGM581
**System Area:** Music School Administration
**Output Folder:** `05_OUTPUT\01_Music_School_Administration\09_Age_Group_Table\SGM581\`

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
18. Appendix B -- Source Member Summary
19. Appendix C -- Program Call Matrix

---

## 1. Executive Summary

SGM581 maintains the Age Group Table (SGMAGE), which classifies student age bands by a system-assigned numeric code. Each record defines a description, short name, lower age limit, and upper age limit. The age group codes are referenced by other modules including course scheduling, fee determination, and eligibility checking. The delete function was permanently removed in April 2007. Age group codes are auto-assigned as the next sequential integer. The module uses a two-level flow: SGM581 handles navigation and batch print; SGM597 handles all detail entry and validation.

---

## 2. Module Overview

| Attribute | Value |
|---|---|
| Module Name | Age Group Table Maintenance |
| Primary CL Program | SGM581CL |
| Navigation RPG | SGM581 |
| Detail RPG | SGM597 |
| Search RPG | SGM583 |
| Print RPG | SGM584 |
| Source File | BIBASSRC/SCSRC |
| Created By | Janice Tay (Tay Lai Hoon) |
| Authentication | SGM580 (School User, minimum level 1) |
| Total Source Lines | SGM581: 122L, SGM597: 214L, SGM583: 144L, SGM584: 104L |

---

## 3. Source File Inventory

### 3.1 Primary Programs

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM581CL | CLP | 31 | Controller -- auth (SGM580) + CALL SGM581 |
| SGM581 | RPG OPM | 122 | Navigation: SCRN1 (code entry), roll keys, batch print, calls SGM597 |
| SGM581FM | DSPF | 61 | SCRN1: AGENUM input, DESC output, Cmd01/03/05/07/09, Roll keys |
| SGM597 | RPG OPM | 214 | Detail maintenance: SCRN1 (all 5 fields), audit trail, auto-assign |
| SGM597FM | DSPF | 93 | SCRN1: Cmd01/07, 5 input fields, audit display section |
| SGM583CL | CLP | 9 | Standalone search controller (INCDE=999 = enquiry-only) |
| SGM583 | RPG OPM | 144 | Age group search subfile -- NEWOPT/LDSFLE subroutines |
| SGM583FM | DSPF | 81 | Search subfile display |
| SGM584 | RPG OPM | 104 | Batch print -- 15 lines per page |
| SGM584RP | PRTF | 131 | Printer file -- HEADER/DETAIL/FOOTER, 132 col |

### 3.2 Database Files

| File | Type | Key | Description |
|---|---|---|---|
| SGMAGE | PF | SMAGCD (3,0) UNIQUE | Age Group Table -- primary maintenance file |
| SCHUSR | PF | SCHNUM (5,0) | School User Master (audit name resolution) |
| MENUCTL | PF | Key=1 | Screen header control |

### 3.3 Sub-Programs Called

| Program | Called From | Description |
|---|---|---|
| SGM580 | SGM581CL | School user authentication |
| DATE10 | SGM581 | Get system date with century |
| DAT507 | SGM597 | Date format conversion YMD/DMY |
| SBMPGM | SGM581 (Cmd05) | Batch job submission |
| SGM597 | SGM581 (Cmd07) | Age group detail maintenance |
| SEN517 | SGM581 (Cmd03) | Age group search popup (NOTE: SGM581 calls SEN517, not SGM583 directly) |

**Note:** SGM581 calls SEN517 (not SGM583) for the interactive search popup. SGM583CL/SGM583 is the standalone search entry point.

---

## 4. Program Architecture

### 4.1 CL Controller (SGM581CL)

SGM581CL calls SGM580 with 'SCH', MINLVL=1, PRGNM='SGM581'. On successful auth, calls SGM581 with &INNBR (user number).

### 4.2 SGM581 Navigation Program

**Entry Parameter:** INNUMB (5,0) -- user number

**Main Loop:**
- Chain MENUCTL (key=1) for school name.
- Call DATE10 for system date.
- Display SCRN1.
- Cmd01 (KA): End.
- Cmd03 (KC): Call SEN517 search popup (returns YGENUM). If non-zero, set AGENUM = YGENUM.
- Cmd05 (KE): Call SBMPGM with 'SGM584' for batch print.
- Cmd07 (KG -- via implicit NKG): Call SGM597 with AGENUM and INNUMB.
- Cmd09 (KI): Set *IN33 ON (add mode), zero all fields, go to SGM597 directly.
- Roll Up (88): READ SGMAGE forward with wrap at EOF.
- Roll Down (89): READP SGMAGE backward with wrap at BOF.
- Validation: AGENUM = 0 → ERR,1; AGENUM not in SGMAGE → ERR,2.

### 4.3 SGM597 Detail Program

**Entry Parameters:** AGENUM (3,0), INNUMB (5,0), *IN33 (add mode flag)

**Key Logic:**
- If add mode (*IN33 ON): all fields blank/zero; auto-assign SMAGCD from SETGT *HIVAL + READP.
- Display SCRN1: Cmd01 (return), Cmd07 (validate + save), Cmd24 (deleted/commented out April 2007).
- Validation: Description, Short Name, Lower Limit, Upper Limit all mandatory; Upper >= Lower.
- Audit: create triplet (SMACDT, SMACTI, SMACID) set on new record; update triplet (SMAUDT, SMAUTI, SMAUID) set on every save.
- Dates displayed in DMY format (converted from YMD stored format via DAT507).

---

## 5. Process Flow

![Process Flow Diagram](diagrams/fig1_process_flow.jpg)

```
SGM581CL --> SGM580 auth (SCH MINLVL=1)
  +-- CANCOD != OK --> END
  +-- SGM581 (INNUMB)
        |
        +-> Init (MENUCTL, DATE10)
        +-> SCRN1 Loop
              |
              +-- Cmd01 --> LR+RETRN
              +-- Cmd03 --> SEN517 search --> populate AGENUM
              +-- Cmd05 --> SBMPGM (SGM584 batch print)
              +-- Roll Up --> READ SGMAGE (wrap at EOF)
              +-- Roll Down --> READP SGMAGE (wrap at BOF)
              +-- Cmd07 --> Validate AGENUM --> SGM597 (edit mode)
              +-- Cmd09 --> *IN33 ON --> SGM597 (add mode)
                                |
                                +-> SCRN1 (SGM597FM)
                                      |
                                      +-- Cmd01 --> return to SGM581
                                      +-- Cmd07 --> Validate all 5 fields
                                            +-> Auto-assign SMAGCD if add
                                            +-> WRITER or UPDATR SGMAGE
                                            +-> Audit stamps
                                      +-- Cmd24 --> REMOVED (April 2007)
```

---

## 6. Screen Layouts

### 6.1 SGM581 SCRN1 -- Age Group Navigation (DDS record format: SCRN1 of SGM581FM)

| Field | Type | Usage | Description |
|---|---|---|---|
| AGENUM | 3Y,0 | Input (turquoise) | Age group code -- entry or populated from search |
| DESC | 40A | Output (blue) | Description (read-only on this screen) |
| ERROR | 60A | Output (red) | Error message |

**Command Keys:** Cmd01 Return, Cmd03 Search, Cmd05 Print, Cmd07 Accept, Cmd09 Add, Roll Up/Down

### 6.2 SGM597 SCRN1 -- Age Group Detail (DDS record format: SCRN1 of SGM597FM)

| Field | Type | Usage | Description |
|---|---|---|---|
| AGENUM | 3Y,0 | Output (*IN33 non-display in add mode) | Age group code |
| DESC | 40A | Input *IN22 | Description |
| AGESHT | 8A | Input *IN23 | Short name |
| AGELWR | 5Y,2 | Input *IN24 | Lower age limit |
| AGEUPP | 5Y,2 | Input *IN25 | Upper age limit |
| ERROR | 60A | Output (red) | Error message |

**Command Keys:** Cmd01 Return, Cmd07 Accept

---

## 7. Data Files Used

### 7.1 SGMAGE -- Age Group Table

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Age Group Code | SMAGCD | 3,0 | Primary key (UNIQUE, auto-assigned) |
| Description | SMADSC | 40A | Full description |
| Short Name | SMASHT | 8A | Short code |
| Lower Age Limit | SMAMIN | 5,2 | Minimum age in years (decimal) |
| Upper Age Limit | SMAMAX | 5,2 | Maximum age in years (decimal) |
| Created Date | SMACDT | 8,0 | Audit: creation date (YMD) |
| Created Time | SMACTI | 6,0 | Audit: creation time |
| Created By | SMACID | 5,0 | Audit: created by user number |
| Updated Date | SMAUDT | 8,0 | Audit: last update date |
| Updated Time | SMAUTI | 6,0 | Audit: last update time |
| Updated By | SMAUID | 5,0 | Audit: last updated by user number |

**Note:** The DDS source contains a typo in the TEXT keyword: 'Age Graoup Table File' (verbatim). This has no runtime impact.

### 7.2 SCHUSR

Chained by SMACID and SMAUID (indicator 88/89) to resolve user numbers to names for audit display on SGM597 SCRN1.

---

## 8. Business Logic

### 8.1 Auto-Assignment of Age Group Code

SGM597 uses SETGT *HIVAL on SGMAGE then READP to find the highest existing code. The new code = highest + 1. If no records exist (indicator 95 on READP), new code = 1. The user cannot specify a new code manually.

### 8.2 Delete Permanently Removed (April 2007)

The original Cmd24/KY block in SGM597 (lines 68-72) is fully commented out using the `-` column 7 convention. No delete function is available. The SGM597FM display file has no CF24 keyword. Age group records are immutable with respect to deletion.

### 8.3 Enquiry-Only Mode (SGM583)

When SGM583 is called from SGM583CL (standalone), INCDE=999 is passed. SGM583 sets *IN11=ON when INCDEX=999, disabling the selection return feature. The search popup shows all age groups but the user cannot select one to return to a caller.

### 8.4 Dual Audit Trail

Both create and update audit triplets are written on every save. The create triplet is populated on the first write (WRITER); on subsequent saves (UPDATR), the update triplet is refreshed. The create triplet is not changed after the first write.

### 8.5 Batch Report

SGM584 prints all SGMAGE records. LINENO counter increments per DETAIL record write; OVRFLW subroutine triggers a new header when LINENO > 15.

---

## 9. Validation Rules

| ID | Input | Rule | Error on Fail |
|---|---|---|---|
| V-001 | AGENUM (SGM581) | Must be non-zero | ERR,1 "Age Group Code cannot be zero !" |
| V-002 | AGENUM (SGM581) | Must exist in SGMAGE | ERR,2 "Age Group Code not exist, please check !" |
| V-003 | Description (SGM597) | Must not be blank | ERR,2 "Description must not be blank !" |
| V-004 | Short Name (SGM597) | Must not be blank | ERR,3 "Age Group Short name must not be blank !" |
| V-005 | Lower Age Limit (SGM597) | Must be non-zero | ERR,4 "Age Group Lower Limit must not be zero !" |
| V-006 | Upper Age Limit (SGM597) | Must be non-zero | ERR,5 "Age Group Upper Limit must not be zero !" |
| V-007 | Upper vs Lower (SGM597) | Upper must be >= Lower | ERR,6 "Age Upper Limit must not be smaller than Lower Limit !" |

---

## 10. Error Handling

| Index | Message Text (Verbatim) |
|---|---|
| ERR,1 | Age Group Code cannot be zero ! |
| ERR,2 | Age Group Code not exist, please check ! (SGM581); Description must not be blank ! (SGM597) |
| ERR,3 | Age Group Short name must not be blank ! |
| ERR,4 | Age Group Lower Limit must not be zero ! |
| ERR,5 | Age Group Upper Limit must not be zero ! |
| ERR,6 | Age Upper Limit must not be smaller than Lower Limit ! |

---

## 11. External Program Calls

| Program | Call Point | Key Parameters |
|---|---|---|
| SGM580 | SGM581CL startup | 'SCH', &ASUSR, MINLVL=1, &INNBR, &CANCOD |
| DATE10 | SGM581 startup | SCDATE (OUT) |
| SEN517 | SGM581 Cmd03 | YGENUM (IN/OUT) -- search popup |
| SBMPGM | SGM581 Cmd05 | 'SGM584' -- batch print |
| SGM597 | SGM581 Cmd07/Cmd09 | AGENUM (3,0), INNUMB (5,0) |
| DAT507 | SGM597 | YMD/DMY conversion for display and storage |

---

## 12. Security and Authority

Authentication via SGM580 with 'SCH' group and minimum level 1. Any school user with level >= 1 can access Age Group Maintenance. No school-specific restriction is applied.

---

## 13. Modification History

| Date | Author | Change |
|---|---|---|
| (original) | TAYLH | Initial creation |
| April 2007 | TeeCH | Cmd24 (Delete) permanently commented out in SGM597 lines 68-72 |
| Nov 2007 | TAYLH | SGM581FM and SEN515FM last timestamp (DDS source change) |

---

## 14. Database Design

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

SGMAGE has a single-table design. SCHUSR is referenced for display purposes only. SGMAGE codes are externally referenced by SGMCCA (Course Unit Additional Info) in module KSC502.

---

## 15. Performance Considerations

SGMAGE is a small reference table (expected < 100 records). All operations are trivially fast. The SETGT *HIVAL + READP pattern for auto-assignment reads at most one record.

---

## 16. Known Gaps and Issues

| # | Description | Severity |
|---|---|---|
| 1 | Delete function permanently removed. If an incorrect age group code is created, it cannot be removed through the UI. | Medium |
| 2 | SGMAGE has a typo in its DDS TEXT: 'Age Graoup Table File'. No runtime impact. | Low |
| 3 | SGM581 calls SEN517 for search, not SGM583. This is an inconsistency -- SGM583 is the documented search program for age groups but is not called from the navigation screen. | Low |
| 4 | SGMAGE is externally referenced by SGMCCA in KSC502 for age range validation. Any changes to SGMAGE codes require checking for downstream impact on KSC502 uploads. | Medium |

---

## 17. Appendix A -- Dependency Availability Matrix

| Program / File | Availability | Location |
|---|---|---|
| SGM580 | Available | BIBASSRC/SCSRC |
| DATE10 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DAT507 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SBMPGM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| MENUCTL | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SGM597 | Available | BIBASSRC/SCSRC |
| SGM583 | Available | BIBASSRC/SCSRC |
| SGM584 | Available | BIBASSRC/SCSRC |
| SEN517 | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGMAGE | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SCHUSR | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |

**Zero missing dependencies.** All programs and files required by SGM581 are available in BIBASSRC.

---

## 18. Appendix B -- Source Member Summary

| Member | Type | Lines | Description |
|---|---|---|---|
| SGM581CL | CLP | 31 | Controller: auth SGM580 SCH MINLVL=1 |
| SGM581 | RPG OPM | 122 | Navigation: Cmd01/03/05/07/09 + Roll keys |
| SGM581FM | DSPF | 61 | SCRN1 navigation screen |
| SGM597 | RPG OPM | 214 | Detail: auto-assign, all 5 fields, audit |
| SGM597FM | DSPF | 93 | SCRN1 detail screen |
| SGM583CL | CLP | 9 | Standalone search (INCDE=999) |
| SGM583 | RPG OPM | 144 | Search subfile |
| SGM584 | RPG OPM | 104 | Batch print |
| SGM584RP | PRTF | 131 | Printer file |

---

## 19. Appendix C -- Program Call Matrix

| Caller | Called | Call Point | Purpose |
|---|---|---|---|
| SGM581CL | SGM580 | Startup | Authentication |
| SGM581CL | SGM581 | After auth | Navigation |
| SGM581 | DATE10 | Startup | System date |
| SGM581 | SEN517 | Cmd03 | Search popup |
| SGM581 | SBMPGM | Cmd05 | Print submission |
| SGM581 | SGM597 | Cmd07/Cmd09 | Detail maintenance |
| SGM597 | DAT507 | Date display/store | Format conversion |

---

*End of SGM581 Complete Functional Specification*
*Generated: December 2026*

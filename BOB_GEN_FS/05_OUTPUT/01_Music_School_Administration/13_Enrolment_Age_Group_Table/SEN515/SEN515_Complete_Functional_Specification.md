# SEN515 -- Enrolment Age Group Table Maintenance
## Complete Functional Specification

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module Number:** 13 (S No 9)
**Primary Program:** SEN515CL / SEN515
**System Area:** Music School Administration
**Output Folder:** `05_OUTPUT\01_Music_School_Administration\13_Enrolment_Age_Group_Table\SEN515\`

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

SEN515 is a maintenance program for the **Enrolment Age Group Table** (SENAGT). It allows school staff to create, view, and update age group records used by the student enrolment process. Each record defines an age group code (auto-assigned), a description, a short name, a lower age limit, and an upper age limit. The delete function is commented out in the source code (similar to SGM581/SGM597). SEN515 closely mirrors the SGM581 architecture but uses a **two-screen layout** -- navigation and detail entry are both handled within the same SEN515 program, rather than delegating to a separate SGM597.

**Key observation:** SEN515CL incorrectly declares &PRGNM = 'SGM581' (copied from SGM581CL). This is a copy-paste error in the source. The program name passed to SGM580 for audit purposes is wrong; the actual program is SEN515.

---

## 2. Module Overview

| Attribute | Value |
|---|---|
| Module Name | Enrolment Age Group Table Maintenance |
| Primary CL Program | SEN515CL |
| Main RPG Program | SEN515 |
| Display File | SEN515FM |
| Source File | BIBASSRC/SCSRC |
| Created By | Janice Tay (Tay Lai Hoon) |
| Last Modified | 01/11/2007 (TAYLH -- DDS source change per timestamp) |
| Program Type | OPM RPG/400 (create/update; delete commented out) |
| Screen Style | 24x80 DS3, two-screen flow (SCRN1 navigation + SCRN2 detail) |
| Authentication | SGM580 (School User, minimum level 1) |
| Total Source Lines | CLP: 25L, RPG: 214L, DSPF: 118L |
| Database File | SENAGT (Enrolment Age Group Table) |

---

## 3. Source File Inventory

### 3.1 Primary Programs

| Member | Type | Lines | Source File | Description |
|---|---|---|---|---|
| SEN515CL | CLP | 25 | BIBASSRC/SCSRC | Controller -- auth (SGM580) + CALL SEN515 |
| SEN515 | RPG OPM | 214 | BIBASSRC/SCSRC | Enrolment Age Group Maintenance |
| SEN515FM | DSPF | 118 | BIBASSRC/SCSRC | SCRN1 (navigation) + SCRN2 (detail entry) |

### 3.2 Database Files

| File | Type | Key | Description |
|---|---|---|---|
| SENAGT | PF | SENGCD (3,0) UNIQUE | Enrolment Age Group Table -- primary maintenance file |
| MENUCTL | PF | Key=1 | Screen header control |

### 3.3 Sub-Programs Called

| Program | Called From | Description |
|---|---|---|
| SGM580 | SEN515CL | School user authentication |
| DATE10 | SEN515 startup | Get system date with century |
| SEN517 | SEN515 (Cmd03) | Age group search popup |
| SBMPGM | SEN515 (Cmd05) | Batch job submission |
| SEN516 | SEN515 via SBMPGM (Cmd05) | Batch print program for SENAGT |

---

## 4. Program Architecture

### 4.1 CL Controller (SEN515CL)

SEN515CL calls SGM580 with 'SCH', MINLVL=1, &PRGNM='SGM581' (copy-paste error -- should be 'SEN515'). On successful auth, calls SEN515 with &INNBR (user number).

### 4.2 RPG Main Program (SEN515)

**Entry Parameter:** INNUMB (5,0) -- user number

**F-Specs:**
- SEN515FM -- CF WORKSTN (combined display file)
- MENUCTL -- IF DISK (input, opened with UC -- unlock)
- SENAGT -- UF keyed DISK with A (auto-lock)

**E-Spec:** ERR array, 1 element, 15 slots, 60-character messages.

**Program Data Structure (SDS):**
- QPROG (program name), QPARMS (parameter count), QJOBN (job name, positions 244-253), QUSER (user, 254-263)

**Initialisation:**
1. Chain MENUCTL key=1 for school name (CTLCTR).
2. Call DATE10 for screen date (SCDATE), TIME opcode for TTIME.

**SCRN1 Main Loop (navigation):**

| Command | Action |
|---|---|
| Cmd01 (KA) | END tag: LR + return |
| Cmd03 (KC) | Call SEN517 search popup (YGENUM). If non-zero, set AGENUM = YGENUM. |
| Cmd05 (KE) | Call SBMPGM with 'SEN516' for batch print. |
| Cmd09 (KI) | Add mode: set *IN33, zero all fields, go to SCR02. |
| Roll Up (88) | READ SENAGT forward; if EOF, SETLL + READ for wrap. |
| Roll Down (89) | READP SENAGT backward; if BOF, SETGT *HIVAL + READP for wrap. |
| Cmd07 (implicit) | Validate AGENUM: 0 → ERR,1; not found → ERR,2. If valid: load fields, go to SCR02 (unless NKG). |

**SCRN2 Detail Loop (SCR02 tag):**

| Command | Action |
|---|---|
| Cmd01 (KA) | GOTO START (back to SCRN1) |
| Cmd24 (KY, commented) | Was: delete SENAGT record. Currently commented out with `*` in col 7 |
| Cmd07 (KG) | Validate 5 fields, then save |

**Save Logic (Cmd07 on SCRN2):**
- If NOT add mode (N33 and N10 path): CHAIN SENAGT; if found (N10), UPDATR.
- If add mode (10 and 33 path): SETGT *HIVAL, READP to find highest; new SENGCD = highest + 1 (or 1 if none exist). WRITER SENAGT.
- Clear *IN33, GOTO START.

---

## 5. Process Flow

![Process Flow Diagram](diagrams/fig1_process_flow.jpg)

```
SEN515CL --> SGM580 auth (SCH MINLVL=1, PRGNM='SGM581' [copy-paste error])
  +-- CANCOD != OK --> END
  +-- SEN515 (INNUMB)
        |
        +-> Init (MENUCTL, DATE10)
        +-> START: Display SCRN1
              |
              +-- Cmd01 --> LR+RETRN
              +-- Cmd03 --> SEN517 search --> populate AGENUM
              +-- Cmd05 --> SBMPGM (SEN516 batch print)
              +-- Roll Up --> READ SENAGT (wrap at EOF)
              +-- Roll Down --> READP SENAGT (wrap at BOF)
              +-- Cmd09 --> *IN33 ON, zero fields --> SCR02
              +-- Cmd07 --> Validate AGENUM --> load fields --> SCR02
                                |
                                +-> SCR02: Display SCRN2
                                      |
                                      +-- Cmd01 --> GOTO START
                                      +-- Cmd07 --> Validate 5 fields
                                            +-> Update if exists
                                            +-> Auto-assign + Write if add
                                            +-> Clear *IN33, GOTO START
                                      +-- Cmd24 --> COMMENTED OUT
```

---

## 6. Screen Layouts

### 6.1 SCRN1 -- Enrolment Age Group Navigation (green-screen title: 'Maintain Enrolment Age Group Table', DDS record format: SCRN1)

| Field | Type | Usage | Row/Col | Description |
|---|---|---|---|---|
| CTLCTR | Ref | Output | 1/18 | School name (reverse image, white) |
| SCDATE | 8Y,0 | Output | 1/71 | System date DDMMYYYY (yellow, high intensity) |
| AGENUM | 3Y,0 | Input/Output | 10/29 | Age group code (turquoise, edit code Z) |
| DESC | 40A | Output | 10/33 | Description (blue, output only on SCRN1) |
| ERROR | 60A | Output | 20/11 | Error message (red) |
| CTLSCR | Ref | Output | 21/2 | Screen identifier (white, underline) |

**Command Keys / Bottom Row Labels:**
- Row 22: Cmd01=Return (white), Cmd07=Accept (pink), Cmd05=Print (white)
- Row 23: Cmd03=Search Age Group (white), Cmd09=Add Record (white), Roll Keys to Page (green)

### 6.2 SCRN2 -- Enrolment Age Group Detail (green-screen title: 'Maintain Enrolment Age Group Table', DDS record format: SCRN2)

| Field | Type | Usage | Row/Col | Description |
|---|---|---|---|---|
| CTLCTR | Ref | Output | 1/18 | School name |
| SCDATE | 8Y,0 | Output | 1/71 | System date |
| AGENUM | 3Y,0 | Output | 4/31 | Age group code (green, non-display in add mode via *IN33) |
| DESC | 40A | Input *IN22 | 6/31 | Age description (turquoise; RI+PC on error) |
| AGESHT | 8A | Input *IN23 | 8/31 | Short name (turquoise; RI+PC on error) |
| AGELWR | 5Y,2 | Input *IN24 | 10/31 | Lower age limit (turquoise, edit code 3; RI+PC on error) |
| AGEUPP | 5Y,2 | Input *IN25 | 12/31 | Upper age limit (turquoise, edit code 3; RI+PC on error) |
| ERROR | 60A | Output | 20/11 | Error message (red) |

**Screen Labels (row/col):**
- 4/10: 'Age Group Number...:'
- 6/10: 'Age Description....:'
- 8/10: 'Age Short Name.....:'
- 10/10: 'Age Lower Limit....:'
- 12/10: 'Age Upper Limit....:'

**Command Keys:** Cmd01 Return, Cmd07 Accept (shown at row 22)

---

## 7. Data Files Used

### 7.1 SENAGT -- Enrolment Age Group Table

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Age Group Code | SENGCD | 3,0 | Primary key (UNIQUE, auto-assigned) |
| Description | SENDSC | 40A | Full description |
| Short Name | SENSNM | 8A | Short code |
| Lower Age Limit | SENMIN | 5,2 | Minimum age in decimal years |
| Upper Age Limit | SENMAX | 5,2 | Maximum age in decimal years |

**Note:** SENAGT does not include audit fields (created/updated date/time/user). This is a simpler structure than SGMAGE.

### 7.2 MENUCTL

Chained at startup (key=1) for school name (CTLCTR) and screen ID (CTLSCR).

---

## 8. Business Logic

### 8.1 Auto-Assignment of Age Group Code

On add mode (Cmd09), the program executes SETGT *HIVAL on SENAGT, then READP to find the highest existing code. New code = highest + 1. If no records exist (indicator 95), new code = 1. User cannot specify a code.

### 8.2 Two-Screen Within One Program

Unlike SGM581/SGM597 (which uses two programs), SEN515 handles both SCRN1 (navigation) and SCRN2 (detail) within the same RPG program. The SCR02 TAG marks the entry point for the detail screen. The GETREC TAG is used to load existing record fields before displaying SCRN2.

### 8.3 Delete Commented Out

The Cmd24 (KY) block at lines 133-137 is commented out using `*` in column 7 on the outer indicator line and `C*` on the inner lines. The KY indicator check is never executed. No delete function is available.

### 8.4 Validation Block Uses Dash-Block Style

Validation code (lines 141-175) uses the dash-block visual style (`-C` / `| C`) for block structure -- this is a visual convention only and does not affect RPG syntax. All six validation checks are structured as separate IF/ENDIF blocks with GOTO SCR02 on fail.

### 8.5 No Audit Fields in SENAGT

Unlike SGMAGE, the SENAGT physical file does not include created/updated date, time, or user fields. There is no audit trail for changes to enrolment age group records.

---

## 9. Validation Rules

| ID | Input | Rule | Error on Fail |
|---|---|---|---|
| V-001 | AGENUM (SCRN1) | Must be non-zero | ERR,1 "Age Group Number must not be zero !" |
| V-002 | AGENUM (SCRN1) | Must exist in SENAGT | ERR,2 "Description must not be blank !" (Note: same message text as V-003 -- see Section 10) |
| V-003 | DESC (SCRN2) | Must not be blank | ERR,2 "Description must not be blank !" |
| V-004 | AGESHT (SCRN2) | Must not be blank | ERR,3 "Age Group Short Name must not be blank !" |
| V-005 | AGELWR (SCRN2) | Must be non-zero | ERR,4 "Age Group Lower Limit must not be zero !" |
| V-006 | AGEUPP (SCRN2) | Must be non-zero | ERR,5 "Age Group Upper Limit must not be zero !" |
| V-007 | AGEUPP vs AGELWR | AGEUPP must be >= AGELWR | ERR,6 "Age Upper Limit must not be smaller than Lower Limit !" |

**Important Note:** V-002 (AGENUM not found) and V-003 (description blank) share the same error message text "Description must not be blank !" in the ERR array. This appears to be a copy-paste error in the error table. The first ERR,2 is used for the not-found case; the second ERR,2 appears at the description validation on SCRN2. Both display the same text.

---

## 10. Error Handling

### Error Message Table (ERR array, verbatim from source)

| Index | Message Text |
|---|---|
| ERR,1 | Age Group Number must not be zero ! |
| ERR,2 | Description must not be blank ! |
| ERR,3 | Age Group Short Name must not be blank ! |
| ERR,4 | Age Group Lower Limit must not be zero ! |
| ERR,5 | Age Group Upper Limit must not be zero ! |
| ERR,6 | Age Upper Limit must not be smaller than Lower Limit ! |

**Note on ERR,2:** The message "Description must not be blank !" is used for BOTH the case where AGENUM is not found in SENAGT AND the case where DESC is blank on SCRN2. This is a source code defect -- the AGENUM not-found condition should display a message such as "Age Group Code not found" rather than the description-blank message. At runtime, the behaviour is correct (indicator *IN21 and SCRN1 error display for not-found; indicator *IN22 and SCRN2 for blank description), but the error text is misleading for the not-found case.

---

## 11. External Program Calls

| Program | Call Point | Key Parameters |
|---|---|---|
| SGM580 | SEN515CL startup | 'SCH', &ASUSR, MINLVL=1, &INNBR, &CANCOD; &PRGNM='SGM581' (copy-paste error) |
| DATE10 | SEN515 startup | SCDATE (OUT) |
| SEN517 | SCRN1 Cmd03 | YGENUM (IN/OUT) -- search popup; WGENUM return |
| SBMPGM | SCRN1 Cmd05 | 'SEN516' -- batch print program |

---

## 12. Security and Authority

Authentication via SGM580 with 'SCH' group and minimum level 1. Any school user with level >= 1 can access Enrolment Age Group Maintenance. No school-specific restriction is applied. Note: the program name registered in SGM580 audit is 'SGM581' (copy-paste error) instead of 'SEN515'.

---

## 13. Modification History

| Date | Author | Change |
|---|---|---|
| (original) | TAYLH | Initial creation |
| 01/11/2007 | TAYLH | DDS source change per file timestamp (SEN515FM) |

---

## 14. Database Design

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

SENAGT is a standalone single-table file. It has no DDS UNIQUE constraint defined in the source (only the application-level SETGT *HIVAL auto-assignment enforces uniqueness). There are no audit fields. SCHUSR is not referenced.

---

## 15. Performance Considerations

SENAGT is a small reference table. All navigation and validation operations are trivial. The auto-assignment SETGT + READP pattern reads at most one record.

---

## 16. Known Gaps and Issues

| # | Description | Severity |
|---|---|---|
| 1 | SEN515CL passes &PRGNM='SGM581' to SGM580 instead of 'SEN515'. Authentication audit log will show SGM581 as the calling program instead of SEN515. | Medium |
| 2 | ERR,2 is used for two different error conditions (AGENUM not found on SCRN1 and DESC blank on SCRN2). The not-found message is misleading. | Low |
| 3 | SENAGT has no audit fields (no created/updated date/time/user). No change history is recorded. | Medium |
| 4 | SENAGT has no UNIQUE keyword in its DDS source. The application-level auto-assign logic prevents duplicates in normal use, but direct SQL inserts could bypass this. | Medium |
| 5 | The delete function (Cmd24/KY block) is commented out. No deletion is possible through the UI. | Medium |

---

## 17. Appendix A -- Dependency Availability Matrix

| Program / File | Availability | Location |
|---|---|---|
| SGM580 | Available | BIBASSRC/SCSRC |
| DATE10 | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SEN517 | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SBMPGM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SEN516 | Not confirmed staged | BIBASSRC/SCSRC (needs verification) |
| SENAGT | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| MENUCTL | Available (CTLSRC) | BIBASSRC/CTLSRC (staged in _SUBPROGRAMS\) |

---

## 18. Appendix B -- Source Member Listings

### B.1 SEN515CL.clp (verbatim, 25 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SGM581')  <-- copy-paste error
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*  Retrieve Education User ID  */
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))

             CALL       PGM(SEN515) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SENAGT.pf -- Field Summary

| Field | Type | Description |
|---|---|---|
| SENGCD | 3,0 | Age Group Code (key) |
| SENDSC | 40A | Description |
| SENSNM | 8A | Short Name |
| SENMIN | 5,2 | Lower Age Limit |
| SENMAX | 5,2 | Upper Age Limit |

No audit fields. No UNIQUE keyword in DDS source.

---

## 19. Appendix C -- Program Call Matrix

| Caller | Called | Call Point | Purpose |
|---|---|---|---|
| SEN515CL | SGM580 | Startup | Authentication (note: &PRGNM='SGM581') |
| SEN515CL | SEN515 | After auth | Main program |
| SEN515 | DATE10 | Startup | System date |
| SEN515 | SEN517 | SCRN1 Cmd03 | Search popup |
| SEN515 | SBMPGM | SCRN1 Cmd05 | Print submission |
| SBMPGM | SEN516 | Print | Batch age group report |

---

**AS400 Files Downloaded:** No new downloads required. SENAGT.pf and SEN517.rpg/SEN517FM.dspf were already staged in `01_SOURCE_FILE\_SUBPROGRAMS\`. SEN515CL.clp, SEN515.rpg, and SEN515FM.dspf were already staged in `01_SOURCE_FILE\SEN_Enrolment_Age_Group\`.

---

*End of SEN515 Complete Functional Specification*
*Generated: December 2026*

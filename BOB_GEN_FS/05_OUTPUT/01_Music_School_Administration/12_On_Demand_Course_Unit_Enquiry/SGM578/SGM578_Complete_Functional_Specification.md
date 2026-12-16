# SGM578 -- On Demand Course Unit Enquiry
## Complete Functional Specification

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module Number:** 12
**Primary Program:** SGM578CL / SGM578
**System Area:** Music School Administration
**Output Folder:** `05_OUTPUT\01_Music_School_Administration\12_On_Demand_Course_Unit_Enquiry\SGM578\`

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

SGM578 is a **read-only enquiry program** that allows school staff to browse the list of active On Demand course units available in the system. Users may navigate directly to a known course unit short name, or use the SGM551 search popup to locate a course unit interactively. For each course unit, the screen displays the unit description, valid period (in months), number of lessons, and lesson duration (in hours). No data is created, modified, or deleted by this program.

The module is invoked from the music school administration menu. Authentication is enforced via SGM580 before the main program is called.

---

## 2. Module Overview

| Attribute | Value |
|---|---|
| Module Name | On Demand Course Unit Enquiry |
| Primary CL Program | SGM578CL |
| Main RPG Program | SGM578 |
| Display File | SGM578FM |
| Source File | BIBASSRC/SCSRC |
| Created By | Tee Chong Hong (TeeCH) |
| Creation Date | 02/12/2009 |
| Last Modified | 13/09/2011 (TAYLH -- remove blank short-name check) |
| Program Type | OPM RPG/400 (enquiry only -- no writes) |
| Screen Style | 24x80 DS3, subfile (SFL), 15 records per page |
| Authentication | SGM580 (School User, minimum level 1) |
| Total Source Lines | CLP: 29L, RPG: 158L, DSPF: 87L |

---

## 3. Source File Inventory

### 3.1 Primary Programs

| Member | Type | Lines | Source File | Description |
|---|---|---|---|---|
| SGM578CL | CLP | 29 | BIBASSRC/SCSRC | Controller -- auth and call |
| SGM578 | RPG OPM | 158 | BIBASSRC/SCSRC | On Demand Course Unit Enquiry main program |
| SGM578FM | DSPF | 87 | BIBASSRC/SCSRC | Display file -- SCRN2 (SFL) + SCRN1 (SFLCTL) + SCRN3 (footer) |

### 3.2 Database Files

| File | Type | Key | Description |
|---|---|---|---|
| SGMCCU | PF | SGUNUM (6,0) | Course Unit Master |
| SGMCCUL1 | LF | SGUSNM (8A) UNIQUE | Logical on SGMCCU, keyed by short name |
| SGMCUE | PF | SGENUM (6,0) | On Demand Course Unit Table (period/lessons/duration) |
| MENUCTL | PF | Implicit (key=1) | Screen header control (school name, screen ID) |

### 3.3 Sub-Programs Called

| Program | Type | Called From | Description |
|---|---|---|---|
| SGM580 | RPG OPM | SGM578CL | School user authentication |
| DAT508 | RPG OPM | SGM578 | Get system date with century (8-digit DDMMYYYY) |
| DAT507 | RPG OPM | SGM578 | Date format conversion (DMY to YMD) |
| SGM551 | RPG OPM | SGM578 | Course unit search popup |

---

## 4. Program Architecture

### 4.1 CL Controller (SGM578CL)

SGM578CL performs these steps in sequence:

1. Declare local variables including &PRGNM='SGM578', &MINLVL=1, &INNBR=0.
2. Retrieve the current user profile and group profile via RTVUSRPRF.
3. Call SGM580 to authenticate the user against the school user master (user group='SCH', minimum level=1).
4. If SGM580 returns CANCOD != 'OK', jump to END label and exit without calling SGM578.
5. Call SGM578 with two parameters: &CRSU (8A, course unit short name, initially blank) and &INNBR (5,0 user number).

### 4.2 RPG Main Program (SGM578)

SGM578 is structured as follows:

**Entry Parameters:**
- INCDE (8A) -- course unit short name passed in from SGM578CL (initially blank)
- INNUMB (5,0) -- user number

**Initialisation:**
- Set SCRNSZ = 15 (page size for subfile)
- Open MENUCTL, chain key=1 for school name (CTLCTR) and screen ID (CTLSCR)
- Call DAT508 to get current date with century (SCDATE, 8-digit DDMMYYYY)
- Call DAT507 to convert SCDATE from DMY to YMD format (stored as CURDTE)
- Execute NEWOPT subroutine to load initial subfile data
- Branch to START tag for main display loop

**Main Loop (START tag):**
- Reset SFSTRT to position 1
- Write SCRN3 (footer with Cmd labels)
- Display SCRN1 (subfile control -- also triggers subfile display)
- Clear indicators 21-26 and ERROR field
- Route based on command key:
  - Cmd01 (KA): Jump to END tag -- set LR and return
  - Cmd03 (KC): Call SGM551 search popup, reload subfile with result
  - Indicator 02: User changed INCDE field -- reload NEWOPT
  - Indicator 03: Roll key pressed -- execute LDSFLE (load next page)
  - N51 (no subfile records): Loop back to START
  - Otherwise: Loop through SCRN2 SFL records (CHAINSCRN2) -- currently no action body

**Subroutine NEWOPT:**
- Chain INCDE to SGMCCUL1 (by short name): if found, copy SGUDSC to CRSDSC and SGUNUM to UNIT#; if not found, blank them.
- Position SGMCCUL1 with SETLL on INCDE.
- Initialise RRN=0, SAVRRN=0, set indicator 50 (SFLCLR).
- Write SCRN1 (triggers subfile clear via *IN50).
- Clear indicators 50, 51, 55.
- Execute LDSFLE subroutine.

**Subroutine LDSFLE:**
- Starting from SAVRRN, loop up to SCRNSZ (15) times:
  - Read next SGMCCUL1 record; if EOF (*IN55 ON), execute LDBLK and exit inner loop.
  - For each SGMCCU record read: move SGUSNM to XGUSNM, SGUNUM to XGUNUM, SGUDSC to CRSNAM.
  - SETLL SGMCUE by XGUNUM, then READE SGMCUE to get the matching On Demand course unit row.
  - For each SGMCUE row found: set *IN51 (N51 = new subfile entry flag), increment RRN, write SCRN2 SFL record.
  - Continue reading SGMCUE until EOF (*IN98).
  - Read next SGMCCUL1 record.
- After loop: set SFSTRT = RRN, SAVRRN = RRN.

**Subroutine LDBLK:**
- Zero out SGUNUM, SGENUM, SGEVPR, SGEDUR (blank fill for empty subfile rows).

---

## 5. Process Flow

![Process Flow Diagram](diagrams/fig1_process_flow.jpg)

```
SGM578CL invoked by menu
  |
  +-> RTVUSRPRF (get user profile)
  |
  +-> CALL SGM580 (auth: SCH, MINLVL=1)
  |     |
  |     +-- CANCOD != 'OK' --> END (no program call)
  |
  +-> CALL SGM578 (INCDE='', INNUMB=user#)
        |
        +-> Initialise (MENUCTL, DAT508, DAT507)
        |
        +-> NEWOPT (position SGMCCUL1, clear SFL, load page via LDSFLE)
        |
        +-> [START loop]
              |
              +-> Display SCRN1 (subfile + header)
              |
              +-- Cmd01 --> LR + RETRN
              |
              +-- Cmd03 --> CALL SGM551 (search popup)
              |               |
              |               +-> user selects course unit
              |               +-> INCDE updated, NEWOPT reloaded
              |               +-> back to START
              |
              +-- Change (02) --> NEWOPT, back to START
              |
              +-- Roll keys (03) --> LDSFLE (load next page), back to START
              |
              +-- (N51) no data --> back to START
```

### 5.1 Subfile Loading Logic (LDSFLE)

The LDSFLE subroutine joins SGMCCUL1 (course unit master by short name) with SGMCUE (on demand course unit detail) to build each subfile page:

1. For each SGMCCU record (read sequentially from SGMCCUL1 by short name order):
   - Fetch course unit short name, number, and description.
   - Use SGUNUM to SETLL+READE SGMCUE to find the matching On Demand record.
   - If a SGMCUE match exists: write the combined row to the subfile.
   - If no match: skip that course unit (it has no On Demand record).
2. Load at most 15 rows per page (SCRNSZ=15, SFLSIZ=16, SFLPAG=15).
3. EOF on SGMCCUL1 sets *IN55, terminating the page load.

This means the display only shows course units that exist in **both** SGMCCU and SGMCUE, effectively filtering for On Demand course units only.

---

## 6. Screen Layouts

### 6.1 SCRN1 -- On Demand Course Unit Enquiry (green-screen title: 'On Demand Course Unit Enquiry', DDS record format: SCRN1)

```
SGM578        [School Name - reverse image]        Date: DD/MM/YYYY
              On Demand Course Unit Enquiry         Time: HH:MM:SS
  Start at:
  Course Unit Code: [INCDE      ]     [UNIT#]  [CRSDSC                            ]

  Course Unit                       ValidPeriod  NoOfLessons  LessonDuration
  [XGUSNM ] [CRSNAM                           ] [ nnn mths]  [nnn]        [n.nn hrs]
  ...
  (up to 15 subfile rows)

  [CTLSCR - screen ID line]
  Cmd 01 = Return              Cmd 03 = Srch Course Unit            Roll Keys to Page
  [ERROR message in RED at row 22]
```

**Field Descriptions (SCRN1 control header):**

| Field | DDS Name | Type | Usage | Description |
|---|---|---|---|---|
| Course Unit Code | INCDE | 8A | Input | Course unit short name -- entry or populated from SGM551 |
| Unit# (auto) | UNIT# | 6Y,0 | Output | Resolved unit number (from SGMCCU chain) |
| Course Description | CRSDSC | 35A | Output | Resolved course description (pink) |
| Date | SCDATE | 8Y,0 | Output | System date DD/MM/YYYY (yellow, high intensity) |
| School Name | CTLCTR | Ref | Output | From MENUCTL (reverse image, white) |
| Error | ERROR | 60A | Output | Error message in red at row 22 |

**Subfile columns (SCRN2 SFL record format, displayed within SCRN1):**

| Column | DDS Name | Type | Description |
|---|---|---|---|
| Course Unit (name) | XGUSNM | 8A | Short name (red) |
| Course Name | CRSNAM | 33A | Full description |
| Valid Period | SGEVPR | 3Y,0 | Period in months (edit word: 'nnn mths') |
| No of Lessons | SGELEN | 3Y,0 | Number of lessons per course unit |
| Lesson Duration | SGEDUR | 5Y,2 | Duration per lesson in hours (edit word: 'n.nn hrs') |
| (hidden) | XGUNUM | 6S,0 | Hidden unit number |
| (hidden) | SCFSDT | 8S,0 | Hidden start date |

**Command Keys (SCRN1):**

| Key | Indicator | Description |
|---|---|---|
| CF01 | KA | Return to previous menu |
| CF03 | KC | Open course unit search popup (SGM551) |
| ROLLUP | 03 | Page forward through subfile |
| ROLLDOWN | 03 | Page backward through subfile |
| CHANGE | 02 | Triggered when INCDE is changed |
| N55 | (guard) | ROLLUP disabled when subfile is at EOF |

### 6.2 SCRN3 -- Footer (DDS record format: SCRN3)

Row 23: CTLSCR field (screen identifier from MENUCTL)
Row 24: Command labels -- 'Cmd 01 = Return', 'Cmd 03 = Srch Course Unit', 'Roll Keys to Page'

---

## 7. Data Files Used

### 7.1 SGMCCU -- Course Unit Master

| Field | DDS Name | Type | Description |
|---|---|---|---|
| Course Unit Number | SGUNUM | 6,0 | Primary key |
| Course Number | SGCNUM | 6,0 | Parent course reference |
| Level Number | SGULVL | 2,0 | Course level |
| Class Type | SGUTYP | 1A | Type code |
| Description | SGUDSC | 40A | Full description |
| Short Name | SGUSNM | 8A | Short code (key of SGMCCUL1) |
| Next Course Unit | SGUNCU | 6,0 | Next unit in sequence |
| Certificate Type | SGUCTY | 1A | Certificate type code |
| Maximum Size | SGUMAX | 3,0 | Max class size |
| Minimum Size | SGUMIN | 3,0 | Min class size |
| Created Date | SGUCDT | 8,0 | Audit: creation date |
| Created By | SGUCID | 5,0 | Audit: created by |
| Updated Date | SGUUDT | 8,0 | Audit: last update date |
| Updated By | SGUUID | 5,0 | Audit: last updated by |

**Access pattern in SGM578:** Via SGMCCUL1 (sequential read by SGUSNM).

### 7.2 SGMCCUL1 -- Logical File on SGMCCU (keyed by SGUSNM)

| Attribute | Value |
|---|---|
| Based on | SGMCCU |
| Key | SGUSNM (8A) |
| Unique | Yes |
| Access | Sequential READE + SETLL for positioned browsing |

Used as the primary browse file. All course units are read in short-name alphabetical order. The input field INCDE positions the read to the nearest matching short name.

### 7.3 SGMCUE -- On Demand Course Unit Table

| Field | DDS Name | Type | Description |
|---|---|---|---|
| Course Unit Number | SGENUM | 6,0 | Primary key (matches SGUNUM) |
| Valid Period (months) | SGEVPR | 3,0 | Number of months the course unit is valid |
| Number of Lessons | SGELEN | 3,0 | Number of lessons per course unit |
| Lesson Duration (hrs) | SGEDUR | 5,2 | Duration per lesson in decimal hours |
| Created Date | SGECDT | 8,0 | Audit: creation date |
| Created Time | SGECTI | 6,0 | Audit: creation time |
| Created By | SGECID | 5,0 | Audit: created by |
| Updated Date | SGEUDT | 8,0 | Audit: last update date |
| Updated Time | SGEUTI | 6,0 | Audit: last update time |
| Updated By | SGEUID | 5,0 | Audit: last updated by |

**Access pattern in SGM578:** Keyed SETLL+READE by SGUNUM. Only course units with a matching SGMCUE record are shown.

### 7.4 MENUCTL -- Screen Header Control

Chained at startup with key=1 to retrieve:
- CTLCTR: School name displayed in reverse image on row 1 of SCRN1.
- CTLSCR: Screen identifier displayed at row 23 of SCRN3.

---

## 8. Business Logic

### 8.1 Course Unit Filtering

SGM578 displays **only** course units that have a corresponding record in SGMCUE (the On Demand Course Unit Table). Course units in SGMCCU that have no SGMCUE row are silently skipped during the LDSFLE subfile load loop. This is the core business rule distinguishing On Demand course units from standard course units.

### 8.2 Positional Browsing

The user may type a course unit short name in the 'Course Unit Code' field (INCDE) and press Enter. The screen repositions the subfile to show all On Demand course units whose short name is >= the entered value (using SETLL on SGMCCUL1). This provides efficient alpha-keyed navigation without scrolling through every record from the beginning.

### 8.3 Search Popup (SGM551)

Pressing Cmd03 opens the SGM551 course unit search popup. When the user selects a record from SGM551:
- XGUSNM (selected short name) is moved to INCDE.
- XGUNUM (selected unit number) is moved to UNIT#.
- NEWOPT is re-executed to reload the subfile from the selected position.
If the user cancels SGM551 without selecting (XGUSNM returns blank), the screen returns without any change.

### 8.4 Read-Only Operation

SGM578 performs no WRITE, UPDATE, or DELETE operations against any database file. The only files opened for output are the display file (SGM578FM -- WORKSTN combined) and the subfile itself (SFL records within SGM578FM). No physical or logical file is opened for update.

### 8.5 Modification History Note (13/09/2011 -- TAYLH)

The modification on 13 September 2011 by TAYLH removed a check that previously required the course unit short name (INCDE) to be non-blank before proceeding with the subfile load. After this change, an empty INCDE is valid: the program will SETLL to the beginning of SGMCCUL1 and display all On Demand course units from the first record.

---

## 9. Validation Rules

SGM578 is a read-only enquiry. The only input field is INCDE (Course Unit Code). The validation applied is:

| Input | Validation | On Fail |
|---|---|---|
| INCDE (Course Unit Code) | CHAIN to SGMCCUL1 by entered value. If found, CRSDSC and UNIT# are populated. If not found, they are blanked/zeroed. | No error message -- screen repositions to nearest match; header fields show blank/zero if no exact match. |
| INCDE (blank) | Allowed (post Sept 2011 amendment). SETLL to *LOVAL equivalent -- shows all records from start. | N/A |

There is a 1-entry error table (ERR array, 1 x 20 x 70) defined in the E-spec but no ERR array entries are populated in the source. No error messages are displayed for any input condition in the current implementation.

---

## 10. Error Handling

SGM578 defines:
- An ERROR field (60A, output at row 22, red) in the display file for displaying error messages.
- An ERR compile-time array (1 element, 20-character name, 70-character message text).

However, the RPG source contains no code that sets the ERROR field or indexes the ERR array. The error display infrastructure is present but unused in the current implementation. This is consistent with the read-only nature of the program -- there are no write failures or validation rejections to report.

---

## 11. External Program Calls

### 11.1 SGM580 -- School User Authentication (called from SGM578CL)

| Parameter | Direction | Type | Description |
|---|---|---|---|
| User group | IN | 'SCH' | School user group |
| &ASUSR | IN | *CHAR 10 | Current user profile name |
| &MINLVL | IN | *DEC 1,0 | Minimum access level (1) |
| &INNBR | IN/OUT | *DEC 5,0 | User number (returned by SGM580) |
| &USRLVL | OUT | *DEC 1,0 | User access level |
| &PRGNM | IN | 'SGM578' | Program name for audit |
| &CANCOD | OUT | *CHAR 2 | 'OK' if authorised, other if denied |
| &STRNUM | OUT | *DEC 3,0 | Store number |
| &SPELVL | OUT | *DEC 1,0 | Special level |

### 11.2 DAT508 -- Get System Date with Century (called from SGM578)

| Parameter | Direction | Description |
|---|---|---|
| SCDATE | OUT | Returns current date in 8-digit DDMMYYYY format with century |

### 11.3 DAT507 -- Date Format Conversion (called from SGM578)

| Parameter | Direction | Description |
|---|---|---|
| SCDATE | IN | Input date (8-digit) |
| INFORM | IN | Input format: 'DMY' |
| OTFORM | IN | Output format: 'YMD' |
| OTDATE | OUT | Converted date in YMD format (stored in CURDTE) |

### 11.4 SGM551 -- Course Unit Search Popup (called from SGM578 on Cmd03)

| Parameter | Direction | Description |
|---|---|---|
| XGUNUM | IN/OUT | 6,0: selected course unit number (returned on selection) |
| XGUSNM | IN/OUT | 8A: initial short name passed in; selected short name returned |

SGM551 provides an interactive subfile search over SGMCCU (course unit master). On selection, it returns the selected unit number and short name to SGM578.

---

## 12. Security and Authority

### 12.1 Authentication

SGM578CL calls SGM580 with user group 'SCH' and minimum level 1 (the lowest access level). This means any school user registered in SCHUSR with an active record and level >= 1 can access the On Demand Course Unit Enquiry. If SGM580 denies access (CANCOD != 'OK'), SGM578CL exits at the END label without calling SGM578.

### 12.2 Object Authority

The program object (SGM578) should be created with AUT(*EXCLUDE) and access granted only to the menu call path and authorised user profiles. No direct access to the program is intended outside the menu structure.

### 12.3 Read-Only Posture

SGM578 opens all database files in input-only mode (IF). There is no risk of accidental data modification. The program cannot be used to modify any data.

---

## 13. Modification History

| Date | Author | Change |
|---|---|---|
| 02/12/2009 | TeeCH (Tee Chong Hong) | Initial creation |
| 13/09/2011 | TAYLH | Remove check for non-blank course unit short name -- INCDE blank is now a valid entry that shows all records from the start |

---

## 14. Database Design

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

### 14.1 Key Relationships

- **SGMCCU to SGMCUE:** One-to-one (a course unit may have zero or one On Demand record). SGM578 only shows course units where both records exist.
- **SGMCCUL1 to SGMCCU:** Logical view providing alphabetical access by short name (SGUSNM). UNIQUE key ensures no duplicate short names appear.
- **SGMCCU to MENUCTL:** Indirect relationship -- MENUCTL provides the school name header; not a data relationship.

### 14.2 Access Pattern Summary

| File | Open Mode | Access Method | Used For |
|---|---|---|---|
| SGMCCUL1 | IF keyed | CHAIN (by INCDE) + SETLL + READE | Browse course units alphabetically by short name |
| SGMCUE | IF keyed | SETLL + READE (by SGUNUM) | Fetch On Demand details for each course unit |
| MENUCTL | IF | OPEN + CHAIN (key=1) + CLOSE | Retrieve school name for screen header |
| SGM578FM | WORKSTN CF | EXFMT + WRITE + CHAIN | Display and input |

---

## 15. Performance Considerations

1. **Small file, low volume:** SGMCUE and SGMCCU are master files. For a typical school the number of On Demand course units is expected to be in the tens to low hundreds. Performance is not a concern.
2. **Positional SETLL:** The SETLL + READE pattern on SGMCCUL1 ensures only the required portion of the file is scanned per page load. The subfile loads 15 records per page.
3. **No lock contention:** All files opened input-only. No lock risk.
4. **DAT508/DAT507:** Dynamic calls for date retrieval/conversion are made once at startup only.

---

## 16. Known Gaps and Issues

| # | Description | Severity |
|---|---|---|
| 1 | Error display infrastructure (ERROR field, ERR array) is defined but never used. | Low |
| 2 | SCFSDT (start date) is defined as a hidden field (H) in the SCRN2 SFL but is never populated in the RPG source. Its intended purpose is unclear. | Low |
| 3 | CURDTE (system date in YMD) is computed at startup but only used internally; it is not displayed on screen (SCDATE is shown instead). | Informational |
| 4 | The subfile loop at lines 80-85 chains SCRN2 SFL records but the body of the IFEQ block at line 82-83 is empty -- no action is taken on subfile selections. This is consistent with read-only enquiry but means scroll position is tracked without purpose. | Low |
| 5 | DAT508 source not in BIBASSRC (confirmed CTLSRC -- Available). | Informational |
| 6 | DAT507 source not in BIBASSRC (confirmed CTLSRC -- Available). | Informational |

---

## 17. Appendix A -- Dependency Availability Matrix

| Program / File | Type | Availability | Location |
|---|---|---|---|
| SGM580 | RPG OPM | Available | BIBASSRC/SCSRC |
| DAT508 | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| DAT507 | RPG OPM | Available (CTLSRC) | BIBASSRC/CTLSRC |
| SGM551 | RPG OPM | Available | BIBASSRC/SCSRC (staged in SGM551_Course_Unit_Search\) |
| SGMCCU | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGMCCUL1 | LF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| SGMCUE | PF | Available | BIBASSRC/SCSRC (staged in _SUBPROGRAMS\) |
| MENUCTL | PF | Available (CTLSRC) | BIBASSRC/CTLSRC (staged in _SUBPROGRAMS\) |

**Zero missing dependencies.** All programs and files required by SGM578 are available in BIBASSRC.

---

## 18. Appendix B -- Source Member Listings

### B.1 SGM578CL.clp (verbatim, 29 lines)

```
/*===================================================================*/
             PGM
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SGM578')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&GRP) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CRSU) TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR) GRPPRF(&GRP)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))

/*===================================================================*/
/*   Call program                                                    */
/*===================================================================*/
             CALL       PGM(SGM578) PARM(&CRSU &INNBR)

 END:        ENDPGM
```

### B.2 SGM578FM.dspf -- Record Formats Summary

| Record Format | Type | Description |
|---|---|---|
| SCRN2 | SFL | Subfile record -- one row per On Demand course unit |
| SCRN1 | SFLCTL | Subfile control -- header, input field INCDE, CF01/CF03/Roll keys |
| SCRN3 | Regular | Footer -- command key labels, screen ID |

### B.3 SGM578.rpg -- Subroutine Summary

| Subroutine | Lines | Purpose |
|---|---|---|
| NEWOPT | 93-114 | Position file by INCDE, clear SFL, call LDSFLE |
| LDSFLE | 116-150 | Load up to 15 subfile rows from SGMCCUL1 + SGMCUE |
| LDBLK | 152-157 | Zero-fill blank row (EOF filler) |

---

## 19. Appendix C -- Program Call Matrix

| Caller | Called Program | Call Point | Parameters |
|---|---|---|---|
| SGM578CL | SGM580 | Startup authentication | 'SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL |
| SGM578CL | SGM578 | After successful auth | &CRSU (8A), &INNBR (5,0) |
| SGM578 | DAT508 | Startup -- get system date | SCDATE (OUT) |
| SGM578 | DAT507 | Startup -- convert date | SCDATE (IN), 'DMY', 'YMD', OTDATE (OUT) |
| SGM578 | SGM551 | Cmd03 -- course unit search | XGUNUM (6,0 IN/OUT), XGUSNM (8A IN/OUT) |

---

*End of SGM578 Complete Functional Specification*
*Generated: December 2026*

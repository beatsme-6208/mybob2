# On Demand Course Registration
## Complete Functional Specification

**Module:** On Demand Course Registration
**Primary Program:** SST853CL
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

This document provides the complete functional specification for the On Demand Course Registration module (SST853CL). It describes authentication, the interactive registration screen, all validations, the class and invoice creation process, and the background batch job submission.

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST853CL (CL controller) + SST853 (RPG OPM) |
| Module Type | Transactional -- creates On Demand class registrations |
| Authentication | SGM580 (SCH, min level 1, PRGNM='SST853') |
| Created | 28/10/2009 by Janice Tay |
| Last Amended | 05/01/2022 by TAYLH (recompile due to ECM615CL changes) |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

On Demand courses are private one-to-one lessons. This module creates the booking: a new class master record (SGMCLM, type 'D'), writes the enrolment to a work file (WRKSST), creates an invoice, and submits a background job (SEN501JQ) for further enrolment processing. The CLP loops to allow multiple consecutive registrations.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu] --> B[SST853CL]
    B --> C[SGM580 Authentication]
    B --> D[MBRGET Work file member name]
    B --> E[ADDMBR Create WRKSST member]
    C --> F[SST853 RPG Registration Screen]
    F --> G[TBLSTR Store Reference]
    F --> H[SGMCCUL1 Course Unit]
    F --> I[SGMCCT Course Master]
    F --> J[SGMCUE Course Unit Extension]
    F --> K[SGMCUF Course Unit Fee]
    F --> L[SSTMST Student Master]
    F --> M[MKTCIDL1 Customer ID]
    F --> N[ECMMBR Member Profile]
    F --> O[SSTLCK Student Lock]
    F --> P[ECMLCK Member Lock]
    F --> Q[SGMCLM On Demand Class - Write]
    F --> R[WRKSST Work File - Write]
    F --> S[SPM037CL Invoice Creation]
    B --> T[MENU16 Job Queue Lookup]
    B --> U[SEN501JQ Background Job]
    B --> V[SST739CL Card Printing]
    B --> W[SPM050CL Confirmation Slip]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST853CL | CL | Controller. Auth. Work file management. Submits SEN501JQ. Calls SST739CL/SPM050CL. |
| SST853 | RPG OPM | Main registration screen. Validation, class/invoice creation. |
| SGM580 | RPG | Authentication (Available) |
| MBRGET | Program | Work file member name generation (Not confirmed in BIBASSRC) |
| ADDMBR | Program | Add work file member (Not confirmed in BIBASSRC) |
| ZAPMBR | Program | Clear work file member (Not confirmed in BIBASSRC) |
| SEN501JQ | Program | Background enrolment processing (Available) |
| SST739CL | CL | Card printing (Available) |
| SPM050CL | CL | Registration confirmation slip (Available) |
| SPM037CL | CL | Invoice creation called from SST853 (Available) |
| ECM615CL | CL | E-commerce profile reactivation on student rejoin (Available) |
| SGM527 | RPG | School authority check (Available) |
| SGM526 | RPG | School search (Available) |
| SGM662 | RPG | Course unit search (Available) |
| ECM611 | RPG | Member/student search (Available) |
| SST500 | RPG | Add/enquire student master (Available) |
| ARR004 | RPG | Name formatting (Available) |
| MENU16 | RPG | Job queue lookup (Available) |
| GETALP | RPG | Numeric to alpha (Available) |
| DAT507 / DAT508 | Utility | Date utilities (Available, CTLSRC) |

---

## Section 6: Parameters (CLP level)

| Parameter | Direction | Type | Description |
|---|---|---|---|
| STU# | In/Out | Numeric (8,0) | Student number |
| CLASS# | In/Out | Numeric (8,0) | Class number |
| CARD | Out | Character (1) | Card print flag Y/N |
| STRDT | In | Numeric (8,0) | Start date |
| RUNQ | Internal | Character (8) | Job queue name from MENU16 option 9325 |
| CTLQS-CTLQAL | Internal | Various | Job queue control parameters from MENU16 |

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST853CL invoked] --> B[SGM580 auth SCH min level 1]
    B --> C{CANCOD}
    C -- not OK --> D[End]
    C -- OK --> E[SCREEN1: MBRGET, ADDMBR, OVRDBF WRKSST]
    E --> F[Call SST853 INNBR STRNUM CLASS# STU# STRDT CARD KEY1]
    F --> G{KEY1}
    G -- KA --> H[DLTOVR, ZAPMBR WRKSST, End]
    G -- OK Registered --> I[MENU16 get RUNQ option 9325]
    I --> J[SBMJOB SEN501JQ MBR1 to RUNQ]
    J --> K{CARD='Y'}
    K -- Yes --> L[SST739CL STU# CLASS# STRDT]
    L --> M[SPM050CL STU# CLASS#]
    K -- No --> M
    M --> E
```

```mermaid
flowchart TD
    A[SST853 invoked] --> B[Resolve user# MENUPRF, school# SCHUALL1]
    B --> C[Get system date DAT508 and DAT507]
    C --> D[Display SCR01 registration screen]
    D --> E{User action}
    E -- KA Exit --> F[Set KEY1=KA, return]
    E -- KB Search School SGM526 --> D
    E -- KC Search Course SGM662 --> D
    E -- KD Search Student ECM611 SST500 --> D
    E -- Enter all fields --> G[Validate school TBLSTR SGM527]
    G --> H[Validate course SGMCCUL1 SGMCCT type D SGMCUE SGMCUF fee]
    H --> I[Validate student SSTMST MKTCIDL1 ECMMBR activity]
    I --> J[LCKSCL lock student SSTLCK ECMLCK]
    J --> K[ADDHDR write SGMCLM status W]
    K --> L[ADDSST write WRKSST]
    L --> M[UPSMST if student rejoin ECM615CL]
    M --> N[CRTINV SPM037CL invoice]
    N --> O{Invoice OK}
    O -- No --> P[Error 18, RLSCLK]
    O -- Yes --> Q[UPDCLM SGMCLM status A]
    Q --> R[RLSCLK release locks]
    R --> S[Set KEY1=OK, return]
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST853CL-Business-Rules-Wiki.md`](SST853CL-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required |
| BR-002 | Work file created per session via MBRGET/ADDMBR |
| BR-003 | School must be valid and user authorised (SGM527) |
| BR-004 | Course unit must be type 'D' (Demand) |
| BR-005 | Course unit must have fee record (SGMCUF) |
| BR-006 | Lesson count from SGMCUE |
| BR-007 | Student must be active member (not terminated, not inactive) |
| BR-008 | Student locking via SSTLCK and ECMLCK |
| BR-009 | SGMCLM class record written (type 'D', status 'W') |
| BR-010 | WRKSST work file record written |
| BR-011 | Student Master updated if rejoin; ECM615CL called |
| BR-012 | Invoice created via SPM037CL (source code 60) |
| BR-013 | SGMCLM updated to status 'A' after invoice |
| BR-014 | SEN501JQ background job submitted via MENU16 option 9325 |
| BR-015 | Card printing via SST739CL if CARD='Y' |
| BR-016 | Confirmation slip via SPM050CL (always) |
| BR-017 | CLP loops for multiple registrations in one session |
| BR-018 | Validity date must be >= system date |
| BR-019 | Amendment 09/03/2010: ECM615 changed to ECM615CL |

---

## Section 9: User Stories

For full user story details see [`SST853CL-User-Stories.md`](SST853CL-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Register a Student for an On Demand Course | P0 |
| US-002 | Search and Select School, Course Unit, and Student | P1 |
| US-003 | Print Registration Card and Confirmation Slip | P2 |
| US-004 | Handle Multiple Registrations in One Session | P3 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 (SST853FM SCRN1) | Registration screen: school, course unit, validity date, student, card flag |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| On Demand Class | SGMCLM | Write / Update | New class record (type 'D') |
| Student Master | SSTMST | Update | Student validation; rejoin handling |
| Work File | WRKSST | Write / Delete | Enrolment queue for SEN501JQ |
| Student Lock | SSTLCK | Write / Delete | Concurrency lock |
| Member Lock | ECMLCK | Write / Delete | Member concurrency lock |
| Course Unit L1 | SGMCCUL1 | Read | Course unit by short name |
| Course Master | SGMCCT | Read | Course code validation |
| Course Unit Extension | SGMCUE | Read | Lesson count and validity |
| Course Unit Fee | SGMCUF | Read | Fee validation |
| Member Profile | ECMMBR | Read | Member activity check |
| Customer ID | MKTCIDL1 | Read | Maps student to member |
| Options | OPTIONS | Read | Receipt sequence (key 8241) |
| School-User Allocation | SCHUALL1 | Read | User school |
| Store Reference | TBLSTR | Read | School name |
| Screen Control | MENUCTL | Read | Screen header |
| User Profile | MENUPRF | Read | User ID |

---

## Section 12: Validation Rules

| Field | Rule |
|---|---|
| School Number | Required; must exist in TBLSTR; user must be authorised (SGM527) |
| Course Unit Short Name | Required; must exist in SGMCCUL1; course type must be 'D'; fee must exist |
| Validity Date | Required; DDMMYYYY format; must be >= system date |
| Student Number | Required; must exist in SSTMST; must not be terminated; member must be active |
| Card Print Flag | Must be 'Y' or 'N' (error 17) |
| Student Lock | Student and member must not be locked by another terminal |

---

## Section 13: Error Handling

ERR 01-21 (see Business Rules Wiki Section 9 for full error message text).

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication Program | SGM580 |
| User Group | SCH (School) |
| Minimum Level | 1 |
| Program Reference | SST853 |
| School Authority | SGM527 |
| Action on Auth Failure | Terminate immediately |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| Authentication | SGM580 | Available | Called by CLP |
| Work File Management | MBRGET / ADDMBR / ZAPMBR | Not confirmed | Library unknown |
| Background Processing | SEN501JQ | Available | Submitted to job queue from MENU16 option 9325 |
| Card Printing | SST739CL | Available | Called if CARD='Y' |
| Confirmation Slip | SPM050CL | Available | Called after every registration |
| Invoice Creation | SPM037CL | Available | Called from SST853 (source code 60) |
| Profile Reactivation | ECM615CL | Available | Called on student rejoin |
| School Authority | SGM527 | Available | Called from SST853 |
| School Search | SGM526 | Available | Cmd02 |
| Course Unit Search | SGM662 | Available | Cmd03 |
| Student Search | ECM611 | Available | Cmd04 |
| Student Add | SST500 | Available | Called from ECM611 flow |
| Job Queue Control | MENU16 | Available | Option 9325 |
| Date Utilities | DAT507 / DAT508 | Available (CTLSRC) | Date retrieval and conversion |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 28/10/2009 | Janice Tay (TAYLH) | Program created |
| 09/03/2010 | TAYLH | Changed call ECM615 to ECM615CL |
| 05/01/2022 | TAYLH | Recompile due to ECM615CL changes |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| MBRGET / ADDMBR / ZAPMBR not confirmed in BIBASSRC | Session work file management may fail if these are not in the library list |
| Full RPG source analysis incomplete | Not all processing paths beyond line 920 were traced |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| On Demand Student Enquiry | SPM049CL | View On Demand student records |
| On Demand Lesson Enquiry | SST961 | View lesson records for On Demand students |

---

## Section 19: Assumptions

- SGMCLM (On Demand Class Master) is a separate file from SGMCLS (regular class master).
- Background job SEN501JQ processes WRKSST member records to complete the enrolment workflow.
- SPM037CL with source code 60 creates the On Demand registration invoice.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST853CL | BIBASSRC/SCSRC | Available |
| SST853 | BIBASSRC/SCSRC | Available |
| SGM580 | BIBASSRC/SCSRC | Available |
| MBRGET | UNKNOWN | Not confirmed |
| ADDMBR | UNKNOWN | Not confirmed |
| ZAPMBR | UNKNOWN | Not confirmed |
| SEN501JQ | BIBASSRC/SCSRC | Available |
| SST739CL | BIBASSRC/SCSRC | Available |
| SPM050CL | BIBASSRC/SCSRC | Available |
| SPM037CL | BIBASSRC/SCSRC | Available |
| ECM615CL | BIBASSRC/SCSRC | Available |
| SGM527 | BIBASSRC/SCSRC | Available |
| SGM526 | BIBASSRC/SCSRC | Available |
| SGM662 | BIBASSRC/SCSRC | Available |
| ECM611 | BIBASSRC/SCSRC | Available |
| SST500 | BIBASSRC/SCSRC | Available |
| MENU16 | BIBASSRC/SCSRC | Available |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SGMCLM | BIBASSRC | Available |
| SSTMST | BIBASSRC | Available |
| WRKSST | BIBASSRC | Available |
| SSTLCK | BIBASSRC | Available |
| ECMLCK | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

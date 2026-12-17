# Class Master Maintenance
## Complete Functional Specification

**Module:** Class Master Maintenance
**Primary Program:** SGM600CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## 1. Executive Summary

The Class Master Maintenance module (SGM600CL) is the central maintenance program for class records. A class is a scheduled instance of a course unit, taught by a specific teacher at a specific school. This is one of the largest programs in the system (3751 lines, 23 years of amendments). It manages class headers, subject schedule details, teacher assignments, student count constraints, class postponement, and comprehensive audit logging.

---

## 2. Module Identity

| Field | Value |
|---|---|
| Module Name | Class Master Maintenance |
| Primary Program | SGM600CL / SGM600 |
| Display File | SGM600FM |
| Menu Option | 7 |
| Created By | Tay Lai Hoon Janice (TAYLH) |
| Created On | 11/06/2001 |
| Last Modified | 2008+ (multiple amendments) |
| Program Type | OPM RPG (3751 lines) |
| Screen Size | 24x80 (*DS3) |

---

## 3. Source Files Inventory

| File | Type | Lines | Purpose |
|---|---|---|---|
| SGM600CL.clp | CL Controller | 108 | Auth; work file management; screen call; batch submission |
| SGM600.rpg | RPG OPM | 3751 | Main multi-screen class maintenance |
| SGM600FM.dspf | DDS DSPF | 614 | Multiple screens for class header and schedule details |

**AS/400 Files Downloaded This Session:** None.

---

## 4. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 7 | SGM600CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SGM600').

---

## 5. Process Flow

```mermaid
flowchart TD
    A[SGM600CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> D[Terminate]
    C -- Yes --> E[MBRGET + ADDMBR WRKSST WRKSCH]
    E --> F[OVRDBF work files]
    F --> G[Call SGM600 INNBR STRNUM CLNUM MTDFLG KEY1]
    G --> H{KEY1}
    H -- KA --> I[DLTOVR + ZAPMBR all work files]
    I --> J[Terminate]
    H -- KG --> K[Alloc WRKMPY WRKPAY WRKDBT work files]
    K --> L[MENU16 get job queue option 9325]
    L --> M[SBMJOB backend batch job]
    M --> N[ZAPMBR all work files]
    N --> E
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Business Rules

| Rule | Summary |
|---|---|
| BR-001 | SGM580 authentication mandatory |
| BR-002 | Work file isolation via MBRGET per session |
| BR-003 | Class status controls available operations |
| BR-004 | Course unit fee check (*IN64, *IN74) |
| BR-005 | New schedule start YM must be after teacher payroll YM |
| BR-006 | Max class size defaults from course unit; overridable by school/branch heads |
| BR-007 | Postpone only available from direct call (not from other programs) |
| BR-008 | Timing clash check on schedule changes (*IN71) |
| BR-009 | Deleted classes are logged (*IN83) |
| BR-010 | Student count blocks changes when enrolled (*IN66) |
| BR-011 | Operation hours validation (*IN86) |
| BR-012 | Schedule end date restriction (*IN82) |
| BR-013 | Schedule day/start date restriction (*IN85) |

---

## 7. User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Access | P0 |
| US-002 | Search and Select a Class | P0 |
| US-003 | Create New Class | P0 |
| US-004 | Maintain Existing Class | P0 |
| US-005 | Manage Schedule Details | P0 |
| US-006 | Assign/Change Teacher | P0 |
| US-007 | Postpone Class | P1 |
| US-008 | Delete Class | P1 |
| US-009 | View Age/Capacity Limits | P2 |

---

## 8. Component Diagram

```mermaid
flowchart TD
    MENU[Music School Admin Menu] --> SGM600CL
    SGM600CL --> SGM580[SGM580 Auth]
    SGM600CL --> SGM600
    SGM600CL --> MENU16[MENU16 Job Queue]
    SGM600CL --> BATCHJOB[Backend Batch Job]
    SGM600 --> MENUCTL[(MENUCTL)]
    SGM600 --> SGMCLS[(SGMCLS Class Master)]
    SGM600 --> SGMCCT[(SGMCCT Course Unit)]
    SGM600 --> SGMCCA[(SGMCCA Age Info)]
    SGM600 --> SGMCUF[(SGMCUF Course Fee)]
    SGM600 --> STCMST[(STCMST Teacher Master)]
    SGM600 --> WRKSST[(WRKSST Work File)]
    SGM600 --> WRKSCH[(WRKSCH Work File)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 9. External Dependencies

| Program / File | Availability |
|---|---|
| SGM580 | Not found in BIBASSRC |
| MENU16 | Available (CTLSRC) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Not confirmed |
| DATE10 / DAT507 / DAT508 | Not found in BIBASSRC |
| DEV500 | Available (CTLSRC) |

---

## 10. Appendix A -- Dependency Availability

| Item | Availability |
|---|---|
| SGM600CL | Available |
| SGM600 | Available |
| SGM600FM | Available |
| SGM580 | Not found in BIBASSRC |
| SGMCLS | Available |
| SGMCCT / SGMCCA / SGMCUF | Available |
| STCMST | Available |
| MENUCTL | Available (CTLSRC) |
| DATE10 / DAT507 / DAT508 | Not found in BIBASSRC |

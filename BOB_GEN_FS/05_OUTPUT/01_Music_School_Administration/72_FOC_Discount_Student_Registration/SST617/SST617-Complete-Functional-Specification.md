# FOC/Discount Student Registration
## Complete Functional Specification

**Module:** FOC/Discount Student Registration
**Primary Program:** SST617CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## 1. Executive Summary

The FOC/Discount Student Registration module (SST617CL) allows authenticated school administrators to register students for free-of-charge (FOC) or discounted courses. The process is split between an interactive screen (SST617, 2067 lines) and a background batch job (SEN501JQ) that performs the actual enrolment processing. Work file isolation using MBRGET/ADDMBR ensures concurrent users do not interfere with each other.

---

## 2. Module Identity

| Field | Value |
|---|---|
| Module Name | FOC/Discount Student Registration |
| Primary Program | SST617CL / SST617 |
| Menu Option | 6 |
| Authentication | SGM580 (SCH, min level 1, program ref 'SST617') |
| Program Type | OPM RPG (2067 lines) |
| Batch Program | SEN501JQ |

---

## 3. Source Files Inventory

| File | Type | Lines | Purpose |
|---|---|---|---|
| SST617CL.clp | CL Controller | 69 | Auth; work file management; screen call; batch submission |
| SST617.rpg | RPG OPM | 2067 | Main registration screen |
| SST617FM.dspf | DDS DSPF | 217 | Display file for SST617 |

**AS/400 Files Downloaded This Session:** None.

---

## 4. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 6 | SST617CL |

---

## 5. Process Flow

```mermaid
flowchart TD
    A[SST617CL] --> B[SGM580 auth]
    B --> C{OK}
    C -- No --> D[Terminate]
    C -- Yes --> E[MBRGET - unique member name]
    E --> F[ADDMBR WRKSST + OVRDBF]
    F --> G[Call SST617 INNBR STRNUM KEY1]
    G --> H{KEY1}
    H -- KA --> I[DLTOVR + ZAPMBR + Terminate]
    H -- KG --> J[MENU16 get job queue option 9325]
    J --> K[SBMJOB SEN501JQ to job queue]
    K --> L[ZAPMBR WRKSST]
    L --> E
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Business Rules

| Rule | Summary |
|---|---|
| BR-001 | SGM580 authentication mandatory |
| BR-002 | Work file isolation via MBRGET per session |
| BR-003 | SST617 interactive screen collects registration data |
| BR-004 | Cmd 01 clears work file and terminates |
| BR-005 | Cmd 07 submits SEN501JQ to job queue (option 9325) |
| BR-006 | After batch submission, loop back for next registration |

---

## 7. User Stories

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Access | P0 |
| US-002 | Register for FOC/Discount Course | P0 |
| US-003 | Submit for Background Processing | P0 |
| US-004 | Cancel and Clear Work File | P1 |

---

## 8. Component Diagram

```mermaid
flowchart TD
    MENU[Music School Admin Menu] --> SST617CL
    SST617CL --> SGM580[SGM580 Auth]
    SST617CL --> SST617
    SST617CL --> MENU16[MENU16 Job Queue Lookup]
    SST617CL --> SEN501JQ[SEN501JQ Batch Processing]
    SST617 --> MENUCTL[(MENUCTL)]
    SST617 --> WRKSST[(WRKSST Work File)]
    SST617 --> SSTMST[(SSTMST Student Master)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 9. External Dependencies

| Program / File | Availability |
|---|---|
| SGM580 | Not found in BIBASSRC |
| SEN501JQ | Available -- BIBASSRC/SCSRC |
| MENU16 | Available -- BIBASSRC/CTLSRC |
| MBRGET / ADDMBR / ZAPMBR | Not confirmed in BIBASSRC |

---

## 10. Appendix A -- Dependency Availability

| Item | Availability |
|---|---|
| SST617CL | Available |
| SST617 | Available |
| SST617FM | Available |
| SGM580 | Not found in BIBASSRC |
| SEN501JQ | Available |
| MENU16 | Available (CTLSRC) |
| MBRGET / ADDMBR / ZAPMBR | Not confirmed |

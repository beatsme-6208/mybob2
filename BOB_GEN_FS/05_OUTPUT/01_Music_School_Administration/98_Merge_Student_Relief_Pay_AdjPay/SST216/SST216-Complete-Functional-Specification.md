# Merge Student Relief Pay To AdjPay
## Complete Functional Specification

**Module:** Merge Student Relief Pay To AdjPay
**Primary Program:** SST216
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

Complete functional specification for the Merge Student Relief Pay To AdjPay module (SST216). This is the final step in the Student Leave Application family (SST205-SST216).

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | SST216 (RPG OPM, direct call, no CLP) |
| Module Type | Transactional -- merges authorised leave records into payroll adjustment batch |
| Authentication | None (no SGM580). User identity from MENUPRF |
| Created | 12/01/2026 by TAYLH |
| Last Amended | 07/04/2026 by TAYLH (changed logic file lookup field) |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

SST216 is the final step in the student medical leave workflow. After the School Head authorises relief payment (SST214/SST215, status 'S'), this module merges all authorised leave records into a Teacher Payroll Adjustment batch of type '6' (Student Leave Relief). The payroll system then processes the batch to pay teachers who provided relief lessons. The actual merge is performed by SST217.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu or Caller] --> B[SST216 RPG direct]
    B --> C[MENUPRF User Profile]
    B --> D[SCHUALL1 SCHUAL School-User Allocation]
    B --> E[SGMTRD Payroll Date]
    B --> F[STCPRH STCPRHL1 Payroll Batch]
    B --> G[SSTLVDL2 Leave Detail - Read]
    B --> H[STC543 Create Batch]
    B --> I[STC544 Search Batch]
    B --> J[SST217 Merge Execution]
    B --> K[MENUCTL Screen Control]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| SST216 | RPG OPM | Main merge controller; validates batch, calls SST217 |
| SST217 | RPG | Performs merge of leave records into payroll batch |
| STC543 | RPG | Creates new adjustment batch header (Cmd09) |
| STC544 | RPG | Searches existing batches (Cmd03) |
| DAT508 | Utility | Date with century (Available, CTLSRC) |
| DAT507 | Utility | Date format conversion (Available, CTLSRC) |

---

## Section 6: Parameters

No CLP -- called directly. No formal input parameters.

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[SST216 invoked directly] --> B[Resolve user# and school# MENUPRF SCHUALL1]
    B --> C[Get system date DAT508 and DAT507]
    C --> D[Get payroll date SGMTRD, compute PYYMM]
    D --> E[Pre-select batch from STCPRHL1 if exists]
    E --> F[Display SCR01]
    F --> G{User action}
    G -- KA Exit --> H[End]
    G -- KC Search Batch STC544 --> F
    G -- KI Create Batch STC543 --> I{Cmd returned KG}
    I -- No --> J[Error 13 cancelled]
    I -- Yes --> K[Display SCR02 batch header STCPRH]
    K --> L[Validate batch type status month school]
    L --> M[Check S records exist SSTLVDL2]
    M --> N[Call SST217 PYYMM PBTH#]
    N --> F
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`SST216-Business-Rules-Wiki.md`](SST216-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | User identity from MENUPRF + SCHUALL1 |
| BR-002 | Processing month from SGMTRD payroll date |
| BR-003 | Existing batch pre-selected from STCPRHL1 |
| BR-004 | PYYMM displayed; user can change |
| BR-005 | Cmd03 searches existing batches (STC544) |
| BR-006 | Cmd09 creates new batch type '6' (STC543) |
| BR-007 | Batch validations: exists, status 'N', correct month, type '6' |
| BR-008 | School authority check via SCHUAL |
| BR-009 | At least one 'S' leave record must exist for school |
| BR-010 | Merge performed by SST217 |
| BR-011 | Amendment 07/04/2026: KPRH key field changed from CURYM to PYYMM |

---

## Section 9: User Stories

For full user story details see [`SST216-User-Stories.md`](SST216-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Merge Authorised Relief Records into Payroll Batch | P0 |
| US-002 | Create a New Adjustment Payroll Batch | P1 |
| US-003 | Search for an Existing Payroll Batch | P2 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 | Main screen: payroll year/month and batch number entry |
| SCR02 | Batch header confirmation screen (from STCPRH) |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Authorised records to merge |
| Payroll Batch Header | STCPRH | Read | Target batch validation |
| Payroll Batch Header L1 | STCPRHL1 | Read | Pre-select existing batch |
| Teacher Payroll Date | SGMTRD | Read | Processing day for current month |
| School-User Allocation | SCHUAL / SCHUALL1 | Read | User + school mapping |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Section 12: Validation Rules

| Field | Rule |
|---|---|
| Payroll Year/Month | Must exist in SGMTRD (error 11) |
| Batch Number | Must not be zero (error 03); must exist in STCPRH (error 06) |
| Batch Status | Must be 'N' (New) (error 07) |
| Batch Month | Must match PYYMM (error 09) |
| Batch Type | Must be '6' (Student Leave Relief) (error 10) |
| School Authority | SCHUAL must confirm user has access (error 08) |
| Leave Records | At least one 'S' record for school must exist (error 12) |

---

## Section 13: Error Handling

| Error | Message |
|---|---|
| ERR 01 | Payroll Year/Mth must not be blank. |
| ERR 02 | Leave Application# is not exist, please check. |
| ERR 03 | Payroll Batch# must not be BLANK. |
| ERR 04 | Student General Payment record not exist, please check. |
| ERR 05 | Pls check who is accessing student before pressing Cmd 05. |
| ERR 06 | Payroll Batch# is not EXIST, please check. |
| ERR 07 | Batch# is not 'NEW Adjustment Batch', access not allowed. |
| ERR 08 | You have no authority to access the Payroll Batch. |
| ERR 09 | Payroll Batch selected is not for current Payroll period. |
| ERR 10 | Payroll Batch is NOT for Student leave relief payment. |
| ERR 11 | Payroll payment date for current month not found. |
| ERR 12 | Student leave record waiting for payment request not found. |
| ERR 13 | Payroll Batch# is creation is cancelled. |
| ERR 14 | Payroll Batch# created by you and zero amt exist. |

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication | None (no CLP, no SGM580) |
| User Identity | MENUPRF |
| School Authority | SCHUAL (keyed by user# + school#) |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| SST217 | Merge execution | Available | Called with PYYMM and PBTH# |
| STC543 | Create adjustment batch | Available | Cmd09 |
| STC544 | Search batches | Available | Cmd03 |
| DAT508 / DAT507 | Date utilities | Available (CTLSRC) | Date retrieval and conversion |
| SGMTRD | Teacher Payroll Date | Available | Payroll processing day |
| STCPRH | Payroll Batch Header | Available | Target batch |
| SSTLVDL2 | Student Leave Detail L2 | Available | Authorised records |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 12/01/2026 | TAYLH | Program created |
| 07/04/2026 | TAYLH | Changed logic file lookup field (KPRH key: CURYM replaced by PYYMM) |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| SST217 source not analysed | Exact merge logic and fields updated not documented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| SH Authorise Payment Req/Confirm | SST214 | Previous step (creates 'S' records) |
| Teacher Adjustment | STC542CL | Payroll adjustment batch management |

---

## Section 19: Assumptions

- SCHUAL is the base school-user allocation file; SCHUALL1 is the logical with default school flag key.
- Batch type '6' is the designated code for Student Leave Relief in the payroll batch type table.
- Year rollover: when PYYMM month part > 12, adding 88 rolls over to the next year (e.g., 202612 + 1 = 202613; +88 = 202701).

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| SST216 | BIBASSRC/SCSRC | Available |
| SST217 | BIBASSRC/SCSRC | Available |
| STC543 | BIBASSRC/SCSRC | Available |
| STC544 | BIBASSRC/SCSRC | Available |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| SGMTRD | BIBASSRC | Available |
| STCPRH | BIBASSRC | Available |
| STCPRHL1 | BIBASSRC | Available |
| SSTLVDL2 | BIBASSRC | Available |
| SCHUAL | BIBASSRC | Available |
| SCHUALL1 | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

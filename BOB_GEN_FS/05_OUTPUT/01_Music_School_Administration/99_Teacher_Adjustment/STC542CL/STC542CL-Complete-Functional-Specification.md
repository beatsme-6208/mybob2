# Teacher Adjustment
## Complete Functional Specification

**Module:** Teacher Adjustment
**Primary Program:** STC542CL
**Menu Area:** Music School Administration
**Document Version:** 1.0
**Generated:** December 2026

---

## Section 1: Document Purpose

This document provides the complete functional specification for the Teacher Adjustment module (STC542CL). It describes authentication, batch creation/search, amendment, approval, and the multi-screen interaction pattern for managing teacher pay/royalty adjustment batches.

---

## Section 2: Module Overview

| Attribute | Value |
|---|---|
| Primary Program | STC542CL (CL controller) + STC542 (RPG OPM) |
| Module Type | Transactional -- teacher pay/royalty adjustment batch management |
| Authentication | SGM580 (SCH, min level 1, PRGNM='STC542') |
| Created | 02/07/2001 by TEECH |
| Last Amended | 14/04/2026 by TAYLH (Type 7 Grade Incentive added) |
| AS/400 Library | BIBASSRC / SCSRC |

---

## Section 3: Business Context

This module manages teacher payroll adjustment batches across 7 types: Class Relief (1), Adjustment (2), Examiner Fee (3), Incentive (4), Token Payment (5), Student Leave Relief (6), and Grade Incentive (7). It supports a 3-screen workflow: search/create on screen 1, batch header on screen 2, and batch detail managed by called programs (STC545, STC861, STC739). The module enforces a two-tier access control: create vs approve via SCHPAL.

---

## Section 4: System Architecture

```mermaid
graph TD
    A[Menu] --> B[STC542CL]
    B --> C[SGM580 Authentication]
    C --> D[STC542 RPG]
    D --> E[SGMTRD Payroll Date]
    D --> F[STCPRH Batch Header]
    D --> G[STCPRD Batch Detail]
    D --> H[SCHUSR School User]
    D --> I[SCHUALL1 School-User Allocation]
    D --> J[SCHPAL Access Level]
    D --> K[TBLSTR Store Reference]
    D --> L[TBLFLD Field Description]
    D --> M[SGM527 School Authority]
    D --> N[STC543 Create Batch]
    D --> O[STC544 Search Batches]
    D --> P[STC545 Amend Detail]
    D --> Q[STC546CL Print]
    D --> R[STC739 View Detail]
    D --> S[STC861 EDU Amend Detail]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 5: Program Components

| Program | Type | Role |
|---|---|---|
| STC542CL | CL | Controller. SGM580 auth. Calls STC542 with INNBR. |
| STC542 | RPG OPM | Main 3-screen adjustment batch controller |
| STC543 | RPG | Create new adjustment batch header + detail |
| STC544 | RPG | Search existing batches (Cmd03) |
| STC545 | RPG | View/amend batch detail (non-EDU schools) |
| STC546CL | CL | Print batch listing (Cmd05) |
| STC739 | RPG | View batch details (Cmd04) |
| STC861 | RPG | View/amend batch detail (EDU school 150 only) |
| SGM527 | RPG | School authority check |
| DAT507 / DAT508 | Utility | Date utilities (Available, CTLSRC) |

---

## Section 6: Parameters

| Parameter | Direction | Type | Description |
|---|---|---|---|
| INNBR | In | Numeric (5) | User's school number (from SGM580 via CLP) |

---

## Section 7: Process Flow

```mermaid
flowchart TD
    A[STC542CL invoked] --> B[SGM580 auth SCH min level 1]
    B --> C{CANCOD}
    C -- not OK --> D[End]
    C -- OK --> E[STC542 START screen 1]
    E --> F{User action}
    F -- KA Exit --> D
    F -- KC Search STC544 --> G[CHKACC SGM527 + SCHPAL check]
    G --> H[RTRBTH batch header STCPRH]
    H --> I[Display screen 2]
    F -- KI Create STC543 ADJUST=2 --> J{KG returned}
    J -- No --> E
    J -- Yes --> H
    I --> K{User action screen 2}
    K -- KA Back --> E
    K -- KB Amend ALLOWA=Y --> L[STC545 or STC861 amend]
    L --> H
    K -- KC View STC545 or STC861 --> M[View details]
    M --> H
    K -- KD Print STC739 --> H
    K -- KE Print STC546CL --> H
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 8: Business Rules

For full narrative see [`STC542CL-Business-Rules-Wiki.md`](STC542CL-Business-Rules-Wiki.md).

| Rule ID | Summary |
|---|---|
| BR-001 | SGM580 authentication required |
| BR-002 | Processing month from SGMTRD payroll date |
| BR-003 | Cmd03 searches batches via STC544 |
| BR-004 | Cmd09 creates new type '2' batch via STC543 |
| BR-005 | SGM527 school authority check |
| BR-006 | SCHPAL access level (create vs supervisor) |
| BR-007 | Types 1,3,4,5,6,7 not modifiable; only type 2 (Adjustment) |
| BR-008 | Past month batches not modifiable |
| BR-009 | Cmd02 amend batch detail (STC545 / STC861 for school 150) |
| BR-010 | Cmd03 view batch details with approval |
| BR-011 | Cmd04 print detail via STC739 |
| BR-012 | Cmd05 print listing via STC546CL |
| BR-013 | EDU school 150 uses STC861 |
| BR-014 | Batch type labels (1=ClsRelf, 2=Adjment, 3=ExrFee, 4=Inctive, 5=Token, 6=StdRelf, 7=GrdInct) |
| BR-015 | Approval status control via APPOK/APPFLG flags |

---

## Section 9: User Stories

For full user story details see [`STC542CL-User-Stories.md`](STC542CL-User-Stories.md).

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Search for an Existing Adjustment Batch | P0 |
| US-002 | Create a New Adjustment Batch | P1 |
| US-003 | Amend an Existing Adjustment Batch | P2 |
| US-004 | Approve an Adjustment Batch | P3 |
| US-005 | Print Adjustment Batch Listing | P4 |

---

## Section 10: Screen Descriptions

| Screen | Purpose |
|---|---|
| SCR01 (STC542FM SCRN1) | Search/create batch. Enter batch number or use Cmd03 search / Cmd09 create |
| SCR02 (STC542FM SCRN2) | Batch header screen. Displays batch type, status, month, amounts, creator, approver |

---

## Section 11: Data Entities

| Entity | Source File | Access | Purpose |
|---|---|---|---|
| Payroll Batch Header | STCPRH | Read | Batch search, display, validation |
| Payroll Batch Detail | STCPRD | Read | Detail total computation |
| School User | SCHUSR | Read | Creator/approver name resolution |
| School-User Allocation | SCHUALL1 | Read | User default school |
| School Access Level | SCHPAL | Read | 'STC542' access level control |
| Store Reference | TBLSTR | Read | School name |
| Field Description | TBLFLD | Read | Status description lookup |
| Teacher Payroll Date | SGMTRD | Read | Processing day |
| Screen Control | MENUCTL | Read | Screen header |

---

## Section 12: Validation Rules

| Field / Action | Rule |
|---|---|
| Authentication | SGM580, SCH, level 1 |
| Batch access | SGM527 school authority (error 07) |
| Access level | SCHPAL create/supervisor (errors 08, 09, 11) |
| Batch type | Only type '2' allows amendment (error 13 for others) |
| Payroll month | Must be current PYYMM to amend (error 12) |
| Approval period | Batch month >= WYYMM (error 15, added 18/09/2025) |

---

## Section 13: Error Handling

ERR 01-15 (see Business Rules Wiki Section 9 for full messages).

---

## Section 14: Security

| Aspect | Detail |
|---|---|
| Authentication Program | SGM580 |
| User Group | SCH (School) |
| Minimum Level | 1 |
| School Authority | SGM527 |
| Access Level | SCHPAL program 'STC542' (create vs approve) |

---

## Section 15: External Dependencies

| Dependency | Program / File | Availability | Notes |
|---|---|---|---|
| Authentication | SGM580 | Available | Called by CLP |
| School Authority | SGM527 | Available | CHKACC subroutine |
| Create Batch | STC543 | Available | Cmd09 |
| Search Batches | STC544 | Available | Cmd03 |
| Amend Detail (non-EDU) | STC545 | Available | Cmd02 screen 2 |
| Print Listing | STC546CL | Available | Cmd05 |
| View Detail | STC739 | Available | Cmd04 |
| Amend Detail (EDU 150) | STC861 | Available | Added 19/11/2019 |
| Date Utilities | DAT507 / DAT508 | Available (CTLSRC) | Date retrieval and conversion |

---

## Section 16: Modification History

| Date | Author | Change |
|---|---|---|
| 02/07/2001 | TEECH | Program created |
| 21/04/2003 | TEECH | Allow return to previous/quit with F1 |
| 05/07/2004 | TEECH | Added authorisation for adjustment |
| 02/08/2005 | TEECH | Retrieve payroll date from SGMTRD (not Option 8231) |
| 19/10/2011 | TEECH | Approval only allowed for current month |
| 08/11/2011 | TEECH | Move date retrieval to beginning of program |
| 29/02/2012 | Janice Tay | Include check for sales team/staff file for user access stores |
| 21/03/2013 | TEECH | Allow approval of Teacher Medical Class Relief batch but not amendment |
| 02/07/2013 | TEECH | Added ADJUST parameter (1=ClassRelief, 2=Adjustment) |
| 28/10/2014 | TAYLH | Changed call STC739 parameter to Batch# and user# |
| 20/11/2015 | TAYLH | Add Examiner fee adj batch type; allow all types to view details |
| 22/11/2019 | TAYLH | Changed STC739 parameter again |
| 19/11/2019 | TAYLH | EDU school 150 calls STC861 instead of STC545 |
| 24/03/2021 | TAYLH | Add Header Txn Type for Teacher Incentives (type 4); not allow amend |
| 07/08/2024 | TAYLH | Add Header Txn Type for Token Payment (type 5); not allow amend |
| 18/09/2025 | TAYLH | Added error 15 for past approval period |
| 15/01/2026 | TAYLH | Add Header Txn Type for Student Leave Relief (type 6) |
| 14/04/2026 | TAYLH | Add Type 7 (Teacher Exam Grade Incentive) |

---

## Section 17: Known Gaps

| Gap | Risk |
|---|---|
| Screen 2 and screen 3 logic not fully analysed | Detailed display fields and amendment flows not fully documented |

---

## Section 18: Related Modules

| Module | Program | Relationship |
|---|---|---|
| Merge Student Relief Pay To AdjPay | SST216 | Creates type '6' batches that appear in STC542 |

---

## Section 19: Assumptions

- Batch type '2' (Adjustment) is the only type that allows manual detail amendment.
- ALLOWA='Y' means amendment allowed; 'N' means read-only for the batch type.
- APPFLG='A' means user has supervisor-level authority for the batch.

---

## Section 20: Appendix A -- Dependency Availability

| Program / File | Library | Availability |
|---|---|---|
| STC542CL | BIBASSRC/SCSRC | Available |
| STC542 | BIBASSRC/SCSRC | Available |
| SGM580 | BIBASSRC/SCSRC | Available |
| SGM527 | BIBASSRC/SCSRC | Available |
| STC543 | BIBASSRC/SCSRC | Available |
| STC544 | BIBASSRC/SCSRC | Available |
| STC545 | BIBASSRC/SCSRC | Available |
| STC546CL | BIBASSRC/SCSRC | Available |
| STC739 | BIBASSRC/SCSRC | Available |
| STC861 | BIBASSRC/SCSRC | Available |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| STCPRH | BIBASSRC | Available |
| STCPRD | BIBASSRC | Available |
| SGMTRD | BIBASSRC | Available |
| SCHPAL | BIBASSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

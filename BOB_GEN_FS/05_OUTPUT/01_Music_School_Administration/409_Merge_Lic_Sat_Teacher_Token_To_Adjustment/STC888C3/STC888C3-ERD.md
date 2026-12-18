# Merge Lic/Sat Tchr Token To Adj
## Entity Relationship Diagram (Business View)

> **Module:** Merge Lic/Sat Tchr Token To Adj (STC888C3CL / shared RPG STC888)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCPRH, STCPRD, STCTPH, STCTPD, MENUPRF, SGMTRD (same as S407)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

STC888C3 uses exactly the same data entities as the S407 module because it calls the same
shared RPG (STC888) with the parameter GRP='LIC'. The data model is reproduced here for
completeness; field-level detail is in STC888-ERD.md (S407).

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number + Store Number | The NEW batch receiving the merged Lic/Sat token payments |
| Adjustment Detail | STCPRD | SCSRC | Batch + sequence (inferred) | Adjustment detail lines (merge writes happen in STC889) |
| Token Payment Header | STCTPH | SCSRC | School/Year/Month (inferred) | Proves a token payment run exists for the process month |
| Token Payment Detail | STCTPD | SCSRC | Batch/School/Sequence (inferred) | Scanned for the unprocessed summary line that identifies the merge target |
| Menu User Profile | MENUPRF | SCSRC | User (inferred) | Provides the internal user number (INUSR# = MENUSR) |
| Payroll Processing Day | SGMTRD | SCSRC | School/period key (inferred) | Provides PDAY for the process-month rollover |

---

## 2. ERD Diagrams

### Figure 4 -- Core Structure: Adjustment Batch and Token Payment Sources

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber PK
        numeric PayrollMonth
        numeric BatchAmount
        string TransactionType
        string TransactionStatus
        string PayrollGroup
    }
    ADJUSTMENT_DETAIL {
        numeric BatchNumber FK
        numeric StoreNumber FK
        numeric Sequence
        numeric Amount
    }
    TOKEN_PAYMENT_HEADER {
        numeric SchoolNumber
        numeric Year
        numeric Month
    }
    TOKEN_PAYMENT_DETAIL {
        numeric SchoolNumber
        numeric Sequence
        numeric Amount
        numeric PayMonth
    }
    MENU_USER_PROFILE {
        numeric InternalUserNumber
        string MenuUser
    }
    PAYROLL_PROCESSING_DAY {
        numeric ProcessingDay
    }
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    TOKEN_PAYMENT_DETAIL }o--|| TOKEN_PAYMENT_HEADER : "detail lines of run"
    ADJUSTMENT_BATCH_HEADER ||--o{ TOKEN_PAYMENT_DETAIL : "merge target identified by"
    MENU_USER_PROFILE ||--o{ ADJUSTMENT_BATCH_HEADER : "user checks access to"
```

---

## 3. Entity Definitions

Field tables are identical to the S407 ERD (same shared RPG, same files) and are reproduced
there in full: STC888-ERD.md sections 3.1-3.6. Summary:

| Entity | Source of definition | Key fields used by this module |
|---|---|---|
| STCPRH | Staged (_SUBPROGRAMS\STCPRH.pf) | STPNUM, STRNUM (key); STPMTH, STPTYP, STPSTS, payroll group field (validation) |
| STCPRD | Staged (_SUBPROGRAMS\STCPRD.pf) | Detail lines of the batch |
| STCTPH | Not staged -- full layout: Unable to determine from source code. | School/year/month chain key (inferred) |
| STCTPD | Not staged -- full layout: Unable to determine from source code. | STDBTH=0, STDBSQ=0, STDETA<>0 summary line; school/year/month -> merge target |
| MENUPRF | Staged (_SUBPROGRAMS\MENUPRF.pf) | MENUSR -> INUSR# |
| SGMTRD | Staged (_SUBPROGRAMS\SGMTRD.pf) | PDAY |

---

## 4. Relationship Descriptions

Identical to S407 (R-001 through R-005): detail-to-header, token-detail-to-token-header,
batch-to-token-target identification, user access check, processing-day decision. All
application-enforced; no database-level constraints.

---

## 5. Key Design Notes

- The only variant difference is the WGRP='LIC' parameter: the shared RPG's LIC branch
  validates the batch payroll group against the Licence/Satellite group values (LIC/SAT)
  only.
- The merge writes (into STCPRD/STCPRH) are performed by STC889, not by this module:
  Unable to determine from source code (not staged).

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCTPH/STCTPD definitions not staged | Layouts inferred from usage only. | Migration risk |
| STC889 not staged | Merge semantics undocumented. | Re-implementation risk |
| Staging discrepancy vs instructions | STC888C3.CLP was marked "NOT STAGED" in the batch instructions but is staged locally; the CLP was verified by line-by-line comparison with STC888CL.CLP. | Inventory correction needed |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Adjustment batch and token payment sources (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for STC888C3 (S409); data model shared with S407 |

---

*End of STC888C3 ERD -- Business View v2.0*
*Document standard: Business View v2 | December 2026*
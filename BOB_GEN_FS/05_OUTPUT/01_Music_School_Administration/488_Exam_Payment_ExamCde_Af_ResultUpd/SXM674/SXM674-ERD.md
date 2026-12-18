# Exam Payment-ExamCde(Af ResultUpd)
## Entity Relationship Diagram (Business View)

> **Module:** Exam Payment-ExamCde(Af ResultUpd) (SXM674CL / SXM674 + batch chain SXM675JQ / SXM675 / SXM676 / SXM677)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMEPR, SXMSDH, SXMSDDL2, SXMEAP, SPMPYHL3, SPMPYD, SGMGRD, WRKPAY, MENUCTL (none staged except MENUCTL usage)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#6-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Payment Record | SXMEPR | Unable to determine from source code | Period + Facility Id (+ others per OPNQRYF usage) | Run driver: selects which periods/facilities generate collections |
| Exam Schedule Batch Header | SXMSDH | Unable to determine from source code | Schedule Batch Number (SXPEBH, chained) | Confirms the payment record's schedule batch exists |
| Exam Schedule Detail | SXMSDDL2 | Unable to determine from source code | Schedule Batch + Grade Code (SETLL/READE) | Supplies confirmed (status 'C') detail rows with application number and grade |
| Exam Application | SXMEAP | Unable to determine from source code | Application Number (SXDAP#, chained) | Confirms the candidate application (status 'C') |
| Payment Header | SPMPYHL3 | Unable to determine from source code | Payment Reference (SXPREC, chained) | Double-collection guard; supplies status '3' / CDO = 0 gate and student/term context |
| Payment Detail | SPMPYD | Unable to determine from source code | Payment Term + Number (SETLL/READE) | Source of the exam fee amount (type 'E'), refund, and GST |
| Exam Grade Master | SGMGRD | Unable to determine from source code | Grade (SXDGRD, chained) | Resolves the grade number used in the collection row's period key |
| Exam Fee Collection Work File | WRKPAY | Unable to determine from source code | Keyed; two report view key orders provable | The ONLY written file: collection rows per qualifying candidate |
| System Control | MENUCTL | Unable to determine from source code | Control number | Screen header text; control 8228 supplies the batch job queue |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attributes shown are only those confirmed from usage in
> the staged programs; full layouts are not staged.

---

### Figure 4 -- Core Structure: Collection Generation Trace

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_RECORD {
        numeric ExamPeriod "SXPPER"
        numeric FacilityId "SXPFID, 0=YMS 100+=satellite"
        numeric CentreNumber "SXPSTR"
        numeric ExamCount "SXPESC, selection requires gt 0"
        string Status "SXPSTS, V excluded"
        numeric ScheduleBatch "SXPEBH"
        string GradeCode "SXPGRC"
        numeric SubBatch "SXSBCH"
        numeric PaymentReference "SXPREC"
    }
    EXAM_SCHEDULE_BATCH_HEADER {
        numeric ScheduleBatch "key, chained on SXPEBH"
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBatch "part of key"
        string GradeCode "part of key"
        string DetailStatus "SXDSTS, C processed"
        numeric ApplicationNumber "SXDAP#"
        numeric DetailGrade "SXDGRD"
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber "key, chained on SXDAP#"
        string ApplicationStatus "SXESTS, C processed"
    }
    PAYMENT_HEADER {
        numeric PaymentReference "key, chained on SXPREC"
        string PaymentStatus "SPTSTS, 3 required"
        numeric CdoField "SPHCDO, 0 required"
        string StudentType "STTYPE"
        numeric StudentNumber "STNUMB"
        numeric StudentTermName "STNNUM"
        string PaymentTerm "SPHTRM"
        numeric PaymentNumber "SPHNUM"
        numeric PaymentDate "SPHDAT"
    }
    PAYMENT_DETAIL {
        string PaymentTerm "part of key"
        numeric PaymentNumber "part of key"
        string DetailType "SPDTYP, E = exam"
        numeric DetailNumber "SPDNUM, equals detail grade"
        numeric DetailAmount "SPDAMT, minus refund"
        numeric DetailGst "SPDGST, minus refund gst"
        numeric RefundAmount "SPRFAM"
        numeric RefundGst "SPRFGS"
    }
    EXAM_GRADE_MASTER {
        numeric Grade "key, chained on SXDGRD"
        numeric GradeNumber "SXMNUM, used in period key"
    }
    FEE_COLLECTION_ROW {
        numeric PeriodKey "KPAIYM, from grade number"
        string StudentType "KTTYPE"
        numeric StudentNumber "KTRNUM"
        numeric FacilityId "KPARAT"
        string PaymentTerm "KPATRM"
        numeric PaymentNumber "KPAPNM"
        numeric PaymentDate "KPACSD"
        numeric SubBatch "KPAINM"
        numeric ApplicationNumber "KCLNUM"
        numeric GradeNumber "KPANUM"
        numeric CentreNumber "KPAQTY"
        numeric CollectedAmount "KPATUT"
        numeric CollectedGst "KPAGST"
    }
    EXAM_PAYMENT_RECORD }o--|| EXAM_SCHEDULE_BATCH_HEADER : "batch number chains header"
    EXAM_SCHEDULE_BATCH_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "batch has details by grade code"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "application number confirms candidate"
    EXAM_PAYMENT_RECORD }o--|| PAYMENT_HEADER : "payment reference guards double collection"
    PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "term and number hold fee details"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_GRADE_MASTER : "detail grade resolves grade number"
    PAYMENT_HEADER ||--o| FEE_COLLECTION_ROW : "qualifying candidate writes one row"
    PAYMENT_DETAIL ||--o| FEE_COLLECTION_ROW : "exam fee detail supplies the amount"
```

> **Rendering note:** relationship lines reflect CHAIN/SETLL-READE/READ usage confirmed in
> SXM675.RPG and the WRKPAY view key lists in SXM675JQ.CLP. All entity contents beyond the
> listed fields are Unable to determine from source code.

---

## 3. Entity Definitions

### 3.1 Exam Payment Record (SXMEPR)

**Purpose:** Drives the generation run. Read-only, via OPNQRYF overlay filtered by period,
facility scope, SXPESC > 0, and SXPSTS <> 'V'. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Exam Period | SXPPER | Numeric (6) | Year/month selection key |
| Facility Id | SXPFID | Numeric (3) | 0 = YMS, >= 100 = satellite (selection + row field KPARAT) |
| Centre Number | SXPSTR | Numeric | Copied to row field KPAQTY |
| Exam Count | SXPESC | Numeric | Selection requires > 0 |
| Status | SXPSTS | Character (1) | 'V' = void, excluded from selection |
| Schedule Batch | SXPEBH | Numeric | Chains the schedule batch header |
| Grade Code | SXPGRC | Character | Schedule detail key part |
| Sub-Batch | SXSBCH | Numeric | Copied to row field KPAINM |
| Payment Reference | SXPREC | Numeric | Chains the payment header (guard) |

### 3.2 Exam Schedule Batch Header (SXMSDH) / Schedule Detail (SXMSDDL2)

**Purpose:** Provide the confirmed schedule context. Detail status 'C' is processed; the
detail carries the application number and grade used downstream. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Detail Status | SXDSTS | Character (1) | 'C' = confirmed, only these processed |
| Application Number | SXDAP# | Numeric | Chains the exam application; row field KCLNUM |
| Detail Grade | SXDGRD | Numeric | Matches payment detail number; chains grade master; row field KPANUM |

### 3.3 Exam Application (SXMEAP)

**Purpose:** Confirms the candidate application (status 'C'). Not staged.

### 3.4 Payment Header (SPMPYHL3) / Payment Detail (SPMPYD)

**Purpose:** Guard + money source. Header chained on the payment reference: existing row =
skip; otherwise status '3' and CDO = 0 required. Detail: first type 'E' row whose number
equals the detail grade; collected amount = amount - refund; collected GST = GST - refund
GST. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Payment Status | SPTSTS | Character (1) | '3' required to proceed |
| CDO Field | SPHCDO | Numeric | 0 required to proceed |
| Student Type | STTYPE | Character | Row field KTTYPE |
| Student Number | STNUMB | Numeric | Row field KTNUMB/KTRNUM usage per mapping |
| Student Term/Name Number | STNNUM | Numeric | Row field KTRNUM |
| Payment Term / Number | SPHTRM / SPHNUM | Numeric | Row fields KPATRM / KPAPNM |
| Payment Date | SPHDAT | Numeric | Row field KPACSD |
| Detail Type | SPDTYP | Character (1) | 'E' = exam fee detail |
| Detail Amount / Refund | SPDAMT / SPRFAM | Numeric | Collected amount = difference |
| Detail GST / Refund GST | SPDGST / SPRFGS | Numeric | Collected GST = difference |

(Field semantics are inferred from usage; layouts are Unable to determine from source code.)

### 3.5 Exam Grade Master (SGMGRD)

**Purpose:** Chains on the schedule detail's grade; the grade number (SXMNUM) becomes the
collection row's period key (KPAIYM); a chain miss stores 0. Not staged.

### 3.6 Exam Fee Collection Work File (WRKPAY)

**Purpose:** The only file written in this module. SXM675 writes one keyed row per
qualifying candidate into a private member; SXM676 and SXM677 (not staged) read it through
two OPNQRYF views. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Period Key | KPAIYM | Numeric | From the grade master's grade number (or 0) |
| Student Type | KTTYPE | Character | From the payment header |
| Student Number | KTNUMB | Numeric | From the payment header |
| Facility Id | KPARAT | Numeric | From the payment record |
| Payment Term / Number | KPATRM / KPAPNM | Numeric | From the payment header |
| Payment Date | KPACSD | Numeric | From the payment header |
| Sub-Batch | KPAINM | Numeric | From the payment record |
| Application Number | KCLNUM | Numeric | From the schedule detail |
| Grade Number | KPANUM | Numeric | From the schedule detail |
| Centre Number | KPAQTY | Numeric | From the payment record |
| Collected Amount | KPATUT | Numeric | Fee detail amount minus refund |
| Collected GST | KPAGST | Numeric | Detail GST minus refund GST |

Provable report view key orders: view 1 = (KPAIYM, KTRNUM, KPAQTY, KPAINM) for SXM676;
view 2 = (KPAIYM, KPARAT, KPAQTY, KTRNUM, KPAINM) for SXM677.

### 3.7 System Control (MENUCTL)

**Purpose:** Screen header text; control 8228 holds the batch job queue name (read by the
controller via MENU16). File definition not staged.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Record | Exam Schedule Batch Header | SXMEPR -> SXMSDH | Many-to-one | Confirmed (usage) | Chain on the payment record's schedule batch number; miss skips the record. |
| R-002 | Exam Schedule Batch Header | Exam Schedule Detail | SXMSDH -> SXMSDDL2 | One-to-many | Confirmed (usage) | SETLL/READE by batch + grade code. |
| R-003 | Exam Schedule Detail | Exam Application | SXMSDDL2 -> SXMEAP | Many-to-one | Confirmed (usage) | Chain on the application number; status 'C' required. |
| R-004 | Exam Payment Record | Payment Header | SXMEPR -> SPMPYHL3 | Many-to-one | Confirmed (usage) | Chain on the payment reference; existence = skip (double-collection guard). |
| R-005 | Payment Header | Payment Detail | SPMPYHL3 -> SPMPYD | One-to-many | Confirmed (usage) | SETLL/READE by term + number; first type 'E' detail matching the grade is used. |
| R-006 | Exam Schedule Detail | Exam Grade Master | SXMSDDL2 -> SGMGRD | Many-to-one | Confirmed (usage) | Chain on the detail grade; grade number feeds the row's period key. |
| R-007 | Fee Collection Work File | (reports) | WRKPAY -> SXM676 / SXM677 | One-to-many views | Confirmed (key order only) | Two OPNQRYF views feed the two report programs; report content Unable to determine from source code. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Private work member | Every run mints a unique WRKPAY member (MBRGET/ADDMBR/OVRDBF) and deletes it at the end (ZAPMBR); DLTOVR *ALL runs at the job end label even on the failure path, but ZAPMBR is skipped if the job abends earlier -- orphan members possible. |
| Guard-before-write | Double collection is prevented by chaining the payment header on the payment reference before any write. |
| Status gates | Four status gates in sequence: record not 'V', detail 'C', application 'C', payment status '3' with CDO = 0. |
| Net-of-refund amounts | Collected amount and GST are stored net of refunds at generation time. |
| Only written file | WRKPAY is the sole database write in the module; all other access is read/chain. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Report programs not staged | SXM676 and SXM677 are absent; only their WRKPAY view key orders are provable. | Half the module's output cannot be modelled. |
| All file definitions not staged | SXMEPR, SXMSDH, SXMSDDL2, SXMEAP, SPMPYHL3, SPMPYD, SGMGRD, WRKPAY, MENUCTL. | Layouts, keys, and status-code domains must be recovered from the live system. |
| Field semantics inferred | Meanings of SXPESC, SXPSTS 'V', SPTSTS '3', SPHCDO, SPDAMT/SPRFAM etc. are inferred from usage patterns. | Confirm against live definitions before re-implementation. |
| Orphan members on failure | No error handler in SXM675JQ. | Operational cleanup procedure needed. |
| Job queue dependency | Control 8228 content is environment data, not source. | Migration must carry the control table value. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Collection generation trace and work file (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM674 from staged source (Business View v2) |

---

*End of SXM674 ERD -- Business View v2.0*
*Confirmed from local staged sources: SXM674.RPG, SXM674CL.CLP, SXM675.RPG, SXM675JQ.CLP*
*Document standard: Business View v2 | December 2026*
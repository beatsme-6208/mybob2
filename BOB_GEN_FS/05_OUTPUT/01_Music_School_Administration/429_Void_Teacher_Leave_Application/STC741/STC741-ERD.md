# Void Teacher Leave Application
## Entity Relationship Diagram (Business View)

> **Module:** Void Teacher Leave Application (STC741CL / STC741)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, STCREL, STCETL, STCMST, SCHUSR, STCLVT, MENUCTL (BLFLD commented out)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

STC741 is a write-through module: it reads the application family and the
entitlement, then updates all three on acceptance. The write side is fully
evidenced in the staged source.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Leave Application | STCAPL | Application Number | Header load; gates; on void: status 'V' + cancel stamps (UPDATE) |
| Leave Application Detail | STCREL | Application Number | All-'Waiting' scan; on void: status 'V', pay-relief 'V', update + void stamps (UPDATE) |
| Leave Entitlement | STCETL | Teacher Number + Leave Type (+ period) | Period-coverage scan; on void: pending-hours reduction + update stamps (UPDATE) |
| Teacher | STCMST | Teacher Number | Name parts for SST508 assembly (read) |
| School User | SCHUSR | User Number | Creator name resolution (read) |
| Leave Type | STCLVT | Leave Type (2A) | Leave description (read) |
| System Control | MENUCTL | positional | Screen header text (read) |
| BLFLD | (commented out) | -- | Legacy table file, removed by 07098 |

---

## 2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

### Figure 4 -- Void Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        number Hours
        char Status
        number CancelUserNumber
        number CancelDate
        number CancelTime
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        number SequenceNumber PK
        char Status
        char PayReliefStatus
        number UpdateUserNumber
        number UpdateDate
        number UpdateTime
        number VoidUserNumber
        number VoidDate
        number VoidTime
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM PK
        number PeriodToYM
        number PendingHours
        number UpdateDate
        number UpdateTime
        number UpdateUserNumber
    }
    TEACHER {
        number TeacherNumber PK
        string NameParts
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
    }
    SCHOOL_USER {
        number UserNumber PK
        string UserName
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER ||--o{ LEAVE_APPLICATION : "created by"
```

### Figure 4b -- Void Write Targets

> **Figure 4b -- ERD (write side)**
> Rendered image (to be created separately): `diagrams/fig4b_erd_void_writes.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION ||--|| VOID_HEADER_STAMP : "status V and cancel stamps"
    LEAVE_APPLICATION_DETAIL ||--|| VOID_DETAIL_STAMP : "status V, pay-relief V, void stamps"
    LEAVE_ENTITLEMENT ||--|| PENDING_HOURS_RELEASE : "pending reduced by application hours"
    ACTING_USER ||--o{ VOID_HEADER_STAMP : "cancel user"
    ACTING_USER ||--o{ VOID_DETAIL_STAMP : "update and void user"
    ACTING_USER ||--o{ PENDING_HOURS_RELEASE : "update user"
    ACTING_USER {
        number UserNumber
    }
    VOID_HEADER_STAMP {
        char Status
        number CancelUserNumber
        number CancelDate
        number CancelTime
    }
    VOID_DETAIL_STAMP {
        char Status
        char PayReliefStatus
        number UpdateUserNumber
        number UpdateDate
        number UpdateTime
        number VoidUserNumber
        number VoidDate
        number VoidTime
    }
    PENDING_HOURS_RELEASE {
        number PendingHoursAfter
        number UpdateDate
        number UpdateTime
        number UpdateUserNumber
    }
```

The void writes three files: the application header (cancel stamps), every
detail row (status/pay-relief/void stamps), and the covering entitlement row
(pending-hours reduction, floored at zero, stamped with the acting user and
current date/time).

---

## 3. Entity Definitions

Field lists below are limited to what the staged program sources prove.

### 3.1 Leave Application (STCAPL)

Opened UPDATE with key. Chained by Application Number. Fields used: SAPTC#
(teacher), SAPLVT (leave type), SAPSDT/SAPEDT (period), SAPTHR (application
hours), SAPSTS (status: 'V' rejected, set to 'V' on void), SAPRMK (remarks),
SAPCDT/SAPCTI/SAPCSM (creation date/time/user), SAPCCM/SAPCCD/SAPCCT
(cancellation user/date/time -- written on void). Definition not staged --
full layout "Unable to determine from source code".

### 3.2 Leave Application Detail (STCREL)

Opened UPDATE with key. SETLL/READE by Application Number. Fields used:
SCRSTS (detail status: 'W' Waiting required for the void; set to 'V' on
void), SCRPST (pay-relief status: set to 'V' on void per 270121), SCPUID /
SCPUDT / SCPUTI (update user/date/time -- written on void), SCPVID / SCPVDT /
SCPVIT (void user/date/time -- written on void per 040914). Definition not
staged.

### 3.3 Leave Entitlement (STCETL)

Opened UPDATE with key. Key list CHKLVL = Teacher Number + Leave Type; scan
key list UPDETL adds the period start year-month (WTESYM). Fields used:
STESYM/STEEYM (period coverage against the leave start year-month), STEPST
(pending hours -- reduced by SAPTHR, floored at zero, on void), STELUD /
STELUT / STELUB (update date/time/user -- written on void). Definition not
staged.

### 3.4 Teacher (STCMST)

Chained by Teacher Number; fields STFNAM/STLNAM/STONAM feed the SST508 name
assembly. A definition is staged under the SST930 folder.

### 3.5 School User (SCHUSR)

Chained by the application's creation user number (SAPCSM); field SCHNAM
displayed as creator name. Definition staged: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

### 3.6 Leave Type (STCLVT)

Chained by leave type; field SLVDSC (description), shown since the 07098
amendment replaced the BLFLD/TBLF03-TBLF04 'TCLEVE' lookup. Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

### 3.7 System Control (MENUCTL)

Chained at startup for the screen header (family boilerplate
`1 CHAINMENUCTL 99`). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed | The all-'Waiting' gate scans every detail row; the void updates every detail row. |
| R-002 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed | The application's teacher drives the name display and the entitlement scan key. |
| R-003 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per type/period) | Confirmed | CHKLVL scan on teacher + type; a period must cover the leave start year-month; that row's Pending is reduced. |
| R-004 | Leave Type | Leave Application / Entitlement | STCLVT -> STCAPL, STCETL | Reference | Confirmed | Description display; type key part. |
| R-005 | School User | Leave Application | SCHUSR -> STCAPL | Reference | Confirmed | Creator name from SAPCSM. |
| R-006 | Acting User | All three written files | SGM580 output -> STCAPL, STCREL, STCETL | Audit | Confirmed | The acting user number (INNUMB) is stamped on every voided/updated record with the current date and time. |
| R-007 | Leave Application Hours | Leave Entitlement Pending | STCAPL.SAPTHR -> STCETL.STEPST | Computed | Confirmed | Pending is reduced by the application hours, floored at zero. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Write-through single program | All three updates happen inside STC741 after Cmd 07; no chain, no working files, no rollback evidence in the source. |
| Gate order | Existence -> not-voided -> entitlement period coverage -> all-detail-'Waiting'. A failure at any gate stops the refresh with an error; no writes occur. |
| Entitlement period selection | The leave START year-month (SAPSDT / 100) selects the covering entitlement period -- unlike the add-exceptional module, which derives a July-June year-month from the end date. |
| Zero floor on pending | Pending reduction never goes negative; if Pending < application hours the difference is silently discarded. |
| Full stamp trail | Cancel stamps on the header; update + void stamps on each detail row; update stamps on the entitlement row. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Core file definitions missing from staging | STCAPL, STCREL and STCETL definitions are absent. | Full field-level migration requires retrieving them; layouts above are inferred from program usage only. |
| Popups not staged | STC720 (application search) and STC742 (detail view) are not staged. | Their screens/behaviour are Unable to determine from source code. |
| Status value set inferred | 'V' (voided) and 'W' (Waiting) are observed in code, not in a table definition. | A complete lifecycle cannot be proven from staged source. |
| No rollback evidence | The three UPDATEs are sequential with no explicit transaction handling in the source. | Recovery behaviour on a mid-void failure is Unable to determine from source code. |
| 270121 stamp | A future-dated stamp ID ("Update 'Pay relief sts' ==> 'V'") appears in the header; cited as-is. | Review during re-implementation. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 (Section 2) | Void relationships (to be rendered separately) |
| `diagrams\fig4b_erd_void_writes.jpg` | Figure 4b (Section 2) | Void write targets and audit stamps (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD (Business View v2; business-term entity names per batch mandate) |

---

*End of STC741 ERD -- Business View v2.0*
*Field usage confirmed from local reads of STC741.RPG (all 345 lines), STC741CL.CLP, STC741FM.DSPF*
*STCAPL / STCREL / STCETL definitions not staged -- full layouts Unable to determine from source code*

# School AP Re-application -- ERD

**Module:** School AP Re-application Request
**Primary Program:** SPM630CL / SPM630

---

## 1. Entity Relationship Diagram

```mermaid
erDiagram
    Student ||--o{ AdvancePaymentRecord : "has"
    Student ||--o{ StudentClassEnrolment : "enrolled in"
    Student ||--o{ StudentLock : "locked by"
    Student ||--o{ DepositInvoiceHeader : "has"
    StudentClassEnrolment }o--|| CourseUnit : "references"
    CourseUnit ||--o{ CourseUnitFee : "has fee schedule"
    AdvancePaymentRecord }o--|| SchoolAuthorisation : "authorised by"
    StudentClassEnrolment ||--o{ GIROOutstandingDetail : "has"
    GIROOutstandingDetail }o--|| GIROBatchHeader : "belongs to"
    DepositInvoiceHeader ||--o{ DepositInvoiceDetail : "contains"
    Student }o--|| SystemControlOptions : "generates lock seq via"

    Student {
        numeric StudentNumber PK
        string StudentName
        string Status
    }

    AdvancePaymentRecord {
        numeric StudentNumber FK
        string School
        string RefundStatus
        numeric RefundApplied
        numeric RefundPaid
        numeric RefundDeducted
        string PostedStatus
        numeric PostingSchool
    }

    StudentClassEnrolment {
        numeric StudentNumber FK
        numeric ClassNumber FK
        numeric StartDate
        numeric EndDate
        numeric LastPaymentMonth
        numeric DiscountApproval
        string ClassSchool
    }

    CourseUnit {
        numeric CourseUnitNumber PK
        string CourseShortName
        numeric School
    }

    CourseUnitFee {
        numeric CourseUnitNumber FK
        numeric School
        string PeakPeriod
        numeric EffectiveStartDate
        numeric EffectiveEndDate
        numeric TuitionFee
        numeric FacilityFee
        numeric MiscFee
        numeric AdminSurchargeFee
    }

    SchoolAuthorisation {
        numeric SchoolNumber PK
        numeric ProgramAccessLevel
    }

    StudentLock {
        numeric StudentNumber FK
        numeric SequenceNumber
        string TerminalID
        string LockingProgram
        numeric LockDate
        numeric LockTime
        numeric LockedBy
    }

    DepositInvoiceHeader {
        numeric InvoiceNumber PK
        numeric StudentNumber FK
        numeric StartDate
        string Status
    }

    DepositInvoiceDetail {
        numeric InvoiceNumber FK
        string LineType
        string Status
        numeric Balance
        numeric BillingGoodSince
        numeric BillingMonth
    }

    GIROOutstandingDetail {
        numeric StudentNumber FK
        numeric ClassNumber FK
        numeric StartDate
        string TransactionCode
        numeric BatchNumber FK
        string Status
    }

    GIROBatchHeader {
        numeric BatchNumber PK
        string BatchStatus
    }

    SystemControlOptions {
        numeric OptionKey PK
        numeric SequenceCounter
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in SPM630 |
|---|---|---|
| Student | SSTMSX | Validated on entry; name retrieved; record locked before acceptance |
| Advance Payment Record | SPMRPHL1 (logical) | Scanned to compute total available AP balance |
| Student Class Enrolment | SSTMTM | Validated to confirm class is active; end date and billing month retrieved |
| Course Unit | SGMCLS, SGMCCU | Class to course unit mapping; course short name displayed |
| Course Unit Fee | SGMCUF | Fee schedule read to compute monthly fee for the billing month |
| School Authorisation | SCHUAL | Checked at startup for program access; also checked for cross-school AP posting |
| Student Lock | SSTLCK | Written when user accepts; deleted on cancel or exit; prevents concurrent updates |
| Deposit Invoice Header | SPMIVHL1 (logical) | Scanned to find active outstanding deposit for section 2 application |
| Deposit Invoice Detail | SPMIVD | Detail lines read to identify deposit (D), RegFee (R), AdminFee (A), GIRO (G) types |
| GIRO Outstanding Detail | SPMGODL4 (logical) | Scanned to detect Waiting-status GIRO deductions that block re-application |
| GIRO Batch Header | SPMGOH | Chained to verify GIRO batch has not already been submitted |
| System Control Options | OPTIONS | Sequence counter read and incremented to generate unique lock sequence number |
| Re-application Header | SPMRAH | Used (from Oct 2015 change) to retrieve original posting school for cross-school AP |
| Re-application Detail | SPMRADL1 (logical) | Used with SPMRAH to verify re-application posting authority |
| Audit Payment Record | SPMAUDL4 (logical) | Read to compute previously paid AP amounts per component (tuition, facility, misc, admin) |
| Menu Control | MENUCTL | Company number retrieved for employee name lookup on lock conflict |
| Customer ID Map | MKTCIDL1 (logical) | Maps student number to CRM membership number for record lock operations |
| Employee Master | SYSEMP | Name of locking user retrieved for display in lock conflict message |
| GL Control | GLCNTL | Company number read to qualify employee lookup |
| Student Master | SSTMST | Locked exclusively during acceptance to prevent concurrent modification |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| Student -- Advance Payment Record | One-to-many | A student may have multiple AP records across different schools and application rounds |
| Student -- Student Class Enrolment | One-to-many | A student may be enrolled in multiple classes; each enrolment has its own billing period |
| Student Class Enrolment -- Course Unit Fee | Many-to-one | Each enrolment references one course unit; fees are looked up by unit, school, and effective date |
| Student -- Deposit Invoice | One-to-many | A student may have multiple deposit invoice headers; only active-status detail lines are considered |
| Student Class Enrolment -- GIRO Outstanding Detail | One-to-many | A class enrolment may have pending GIRO deductions; Waiting-status entries block re-application |
| Advance Payment Record -- School Authorisation | Many-to-one | Each AP record is authorised by a school; cross-school postings are verified against SCHUAL |

---

## 4. Database Design Findings

| # | Finding | Impact |
|---|---|---|
| 1 | No foreign key constraints | Student number is not enforced by the database; application-level CHAIN validates existence |
| 2 | Logical files used for AP and GIRO access | SPMRPHL1, SPMGODL4, SPMAUDL4, SPMIVHL1 are logical views; underlying physical file field definitions must be verified against the PF source |
| 3 | Deposit invoice detail uses type codes (D/R/A/G) | The type field (SIDTYP) distinguishes deposit, RegFee, AdminFee, and GIRO surcharge -- no reference table enforces valid values |
| 4 | GIRO batch status is a single character (W/C/S) | No status table enforces valid values; application code must handle unexpected status gracefully |
| 5 | Lock record uses OPTIONS sequence counter | The lock sequence number is generated by incrementing a counter in OPTIONS (key 8241); concurrent access to this row is not explicitly serialised beyond the UC (unlock on close) file open |
| 6 | Cross-school AP logic added October 2015 | The SPMRAH / SPMRADL1 lookup path was added in modification 271015 (TAYLH); original records pre-dating this change may not have SPMRAH entries |

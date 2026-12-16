# Course Master Maintenance
## Entity Relationship Document (ERD)

**Module:** Course Master Maintenance
**Primary Program:** SGM506CL / SGM506
**CSV S No:** 18
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

The Course Master (physical file: SGMCCT) is the central entity. Its 4-level classification is validated against Course Base Classification (SGMBSE). The fee term is validated against School Fee Term Table (SGMFTM). Course type, payment type, and MOE flag are validated against the Reference Table Fields (TBLFLD). An optional royalty vendor is validated against AP Supplier (APSUPP).

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    CourseMaster {
        int CourseNumber PK
        string CourseShortName
        string CourseDescription
        int BaseNumber FK
        int SubBaseNumber FK
        int CategoryNumber FK
        int SubCategoryNumber FK
        string PaymentType FK
        int FeeTermCode FK
        int MaximumLevel
        string CourseType FK
        string MOEFlag FK
        int RoyaltyVendorNumber FK
    }

    CourseBaseClassification {
        int BaseNumber PK
        int SubBaseNumber PK
        int CategoryNumber PK
        int SubCategoryNumber PK
        string ClassificationName
    }

    SchoolFeeTermTable {
        int FeeTermCode PK
        string Description
        int NumberOfMonths
    }

    ReferenceTableFields {
        string TableName PK
        string Code PK
        string Description
    }

    APSupplier {
        int VendorNumber PK
        string VendorName
    }

    CourseMaster }o--|| CourseBaseClassification : classified
    CourseMaster }o--|| SchoolFeeTermTable : feeTermCode
    CourseMaster }o--|| ReferenceTableFields : paymentType
    CourseMaster }o--|| ReferenceTableFields : courseType
    CourseMaster }o--|| ReferenceTableFields : MOEFlag
    CourseMaster }o--o| APSupplier : royaltyVendor
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Course Master with classification, fee term, reference types, and royalty vendor.*

---

## 3. Entity Descriptions

### 3.1 Course Master (physical file: SGMCCT)

**Business Purpose:** The master record for each course, defining its classification, billing model, and regulatory attributes.

| Business Name | Type | Notes |
|---|---|---|
| Course Number | 6-digit number | Primary key; auto-assigned sequentially |
| Course Short Name | 8 characters | Business key (unique via SGMCCTL1 logical) |
| Course Description | 40 characters | Full course name |
| Base/Sub-Base/Category/Sub-Category | Numbers | 4-level classification (all must be non-zero and valid) |
| Payment Type | 1 character | M=Monthly, T=Term (from TBLFLD SGCPTY) |
| Fee Term Code | 2-digit number | References School Fee Term Table |
| Maximum Level | 2-digit number | Maximum lesson/grade level for this course |
| Course Type | 2 characters | YMES or NON-YMES type (from TBLFLD SGCTYP) |
| MOE Registered Flag | 1 character | Ministry of Education registration status (from TBLFLD SGCREG) |
| Royalty Vendor Number | 6-digit number | Optional; AP supplier for royalty payments |
| Audit fields | Date/Time/User | Created and updated |

---

### 3.2 Course Base Classification (physical file: SGMBSE)

**Business Purpose:** Defines the valid combinations of the 4-level course classification hierarchy. Each combination is validated via SGM533 before a course is saved.

**Key:** Base + Sub-Base + Category + Sub-Category (composite, 4 levels)

---

### 3.3 School Fee Term Table (physical file: SGMFTM)

**Business Purpose:** Defines valid fee term codes and their month coverage. The month count is used to validate compatibility with the payment type (monthly vs term).

---

### 3.4 Reference Table Fields (physical file: TBLFLD)

**Business Purpose:** A generic reference table providing valid codes for multiple types. Partitioned by table name:
- SGCPTY -- Course Payment Types
- SGCTYP -- Course Types
- SGCREG -- MOE Registration Flags

---

### 3.5 AP Supplier (physical file: APSUPP)

**Business Purpose:** Accounts payable supplier records. Used to validate and name the royalty vendor associated with a course.

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| CourseMaster to CourseBaseClassification | Many-to-one | Each course must have a valid 4-level classification combination |
| CourseMaster to SchoolFeeTermTable | Many-to-one | Each course references one fee term code |
| CourseMaster to ReferenceTableFields | Many-to-one | Three separate references: payment type, course type, MOE flag |
| CourseMaster to APSupplier | Many-to-zero-or-one | Royalty vendor is optional |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The SGMCCT auto-increment pattern (SETGT *HIVAL then READP) is not safe under concurrent inserts. If two users add a course simultaneously, they may both read the same last number and attempt to write duplicate keys. |
| F-002 | Short name uniqueness is enforced via SGMCCTL1 (a logical file keyed on SGCSNM). No UNIQUE keyword is on the logical, so the constraint is application-side only. |
| F-003 | The 4-level classification validation requires SGM533 to be called, which in turn chains SGMBSE. If SGMBSE or SGM533 is unavailable, the classification validation silently fails (RESP = 'N' blocks the save). |
| F-004 | The delete function was permanently removed in April 2014. Any course units linked to a course master that has been superseded must be managed separately; there is no cascade management visible in this source. |
| F-005 | ERR,11 'Fee Term Code must be blank !' has an incorrect message text. The condition checks FEETRM == 0 (zero, not blank). The message should read 'Fee Term Code must not be zero !' |

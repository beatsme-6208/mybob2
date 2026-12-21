# School Debit Note Creation
## Entity Relationship Diagram (Business View)

> **Module:** School Debit Note Creation (SPM865CL / SPM865)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMSPR, SPMDNH (SPMDNHL1), SPMDND (SPMDNDL1), SPMPAY, SPMPAX (SPMPAXL1), ARCUST, MKTCIDL1, SPMIVHL1, SPMIVD, SSTEST, SGMCLS, SGMCCU, SCHUALL1, MENUPRF, TBLFLD, MENUCTL, SPM865FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Corporate Sponsor Batch | SPMSPR | Batch number | Input: batch to bill; supplies payer customer, students, classes |
| Debit Note Header | SPMDNH (lookup SPMDNHL1) | Debit note number | Output: one header per debit note; source of duplicate-batch check |
| Debit Note Detail | SPMDND (lookup SPMDNDL1) | Debit note number + line sequence | Output: one line per billed item; source of already-billed check |
| Organization Payer | SPMPAY | Payer number | Output: payer master created on first billing |
| Payer AR Link | SPMPAX (lookup SPMPAXL1) | Payer number | Output: links payer to customer and membership |
| Customer | ARCUST | Customer number | Payer master data (names, business name, phone) |
| Membership | MKTCIDL1 | Customer number | Payer membership record and active status |
| Income Header | SPMIVHL1 | Student number + income type | Source: outstanding headers scanned per student |
| Income Detail | SPMIVD | Invoice number + detail sequence | Source: outstanding amounts, GST, invoice references |
| Student Master | SSTEST | Student number | Student name lookup |
| Class Master | SGMCLS | Class number + school | Batch class validation; class name |
| Course Unit | SGMCCU | Course unit code | Class/course unit display name |
| School User Authority | SCHUALL1 | User + flag | User's school resolution (all-school or default) |
| Menu User | MENUPRF | User | First-use user registration |
| Type Code | TBLFLD | Group code + type code | Charge type description (group 'SPGTYP') |
| Menu Control | MENUCTL | Control key | Screen centre/title control text |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SPONSOR_BATCH ||--o| DEBIT_NOTE_HEADER : "billed as"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "contains"
    SPONSOR_BATCH }o--|| CUSTOMER : "names its payer"
    DEBIT_NOTE_HEADER }o--|| CUSTOMER : "invoiced to"
    CUSTOMER ||--o| ORGANIZATION_PAYER : "set up as"
    CUSTOMER ||--o| PAYER_AR_LINK : "linked by"
    PAYER_AR_LINK ||--|| ORGANIZATION_PAYER : "points to"
    PAYER_AR_LINK }o--o| MEMBERSHIP : "references"
    SPONSOR_BATCH }o--|| STUDENT_MASTER : "lists"
    SPONSOR_BATCH }o--|| CLASS_MASTER : "lists"
    CLASS_MASTER }o--|| COURSE_UNIT : "delivers"
    INCOME_HEADER ||--o{ INCOME_DETAIL : "has lines"
    INCOME_DETAIL ||--o| DEBIT_NOTE_DETAIL : "billed into"
    INCOME_DETAIL }o--o| TYPE_CODE : "typed by"

    SPONSOR_BATCH {
        numeric BatchNumber
        numeric CustomerNumber
        numeric StudentNumber
        numeric ClassNumber
    }
    DEBIT_NOTE_HEADER {
        numeric DebitNoteNumber
        numeric CustomerNumber
        numeric BatchNumber
        string SchoolNumber
        string CurrencyCode
        numeric ExchangeRate
        numeric StudentCount
        numeric TotalNetAmount
        numeric TotalGST
        string Status
        numeric PrintCount
        date CreationDate
        string CreationTime
        string CreateUser
    }
    DEBIT_NOTE_DETAIL {
        numeric DebitNoteNumber
        numeric LineSequence
        numeric StudentNumber
        numeric ClassNumber
        date InvoiceDate
        string DetailStatus
        numeric InvoiceNumber
        numeric InvoiceSequence
        numeric NetAmount
        numeric GSTAmount
    }
    ORGANIZATION_PAYER {
        numeric PayerNumber
        string FirstName
        string LastName
        string MaidenName
        string PhoneNumber
        string Brand
        string CreatedBy
        date CreatedDate
        string UpdatedBy
        date UpdatedDate
    }
    PAYER_AR_LINK {
        numeric PayerNumber
        numeric CustomerNumber
        string CustomerName
        numeric MembershipNumber
    }
    CUSTOMER {
        numeric CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
        string PhoneNumber
    }
    MEMBERSHIP {
        numeric CustomerNumber
        numeric MembershipNumber
        string MembershipStatus
    }
    INCOME_HEADER {
        numeric StudentNumber
        string IncomeType
        numeric ClassNumber
        numeric InvoiceNumber
        string CurrencyCode
        numeric ExchangeRate
    }
    INCOME_DETAIL {
        numeric InvoiceNumber
        numeric DetailSequence
        numeric Balance
        numeric GSTComponent
        string DetailStatus
        string DetailType
        date InvoiceDate
    }
    STUDENT_MASTER {
        numeric StudentNumber
        string GivenName
        string FamilyName
        string OtherName
    }
    CLASS_MASTER {
        numeric ClassNumber
        string SchoolNumber
        string CourseUnitCode
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    TYPE_CODE {
        string GroupCode
        string TypeCode
        string Description
    }
```

Support entities (School User Authority, Menu User, Menu Control) are single-lookup
files used for session setup only and are intentionally left out of the diagram to keep
the billing relationships readable; their definitions are in section 3.

## 3. Entity Definitions

Field lists below are inferred from field usage in the staged RPG. Physical file DDS is
not staged for this module, so field lengths and full key structures are
"Unable to determine from source code."

### 3.1 Corporate Sponsor Batch (SPMSPR)

| Field | Type | Business meaning |
|---|---|---|
| BatchNumber | numeric | Sponsor batch number (entry and roll key) |
| CustomerNumber | numeric | Payer customer of the batch (drives all customer checks) |
| StudentNumber | numeric | Student enrolled in the batch (one line per student/class) |
| ClassNumber | numeric | Class of the student in the batch |

### 3.2 Debit Note Header (SPMDNH, lookup SPMDNHL1)

| Field | Type | Business meaning |
|---|---|---|
| DebitNoteNumber | numeric | Sequential debit note number (highest + 1) |
| CustomerNumber | numeric | Payer customer |
| BatchNumber | numeric | Sponsor batch the note was created for (duplicate check) |
| SchoolNumber | string | School of the note (user's resolved school) |
| CurrencyCode | string | Currency captured from the first income header |
| ExchangeRate | numeric | Rate captured from the first income header |
| StudentCount | numeric | Number of distinct students on the note |
| TotalNetAmount | numeric | Sum of net outstanding amounts |
| TotalGST | numeric | Sum of GST components |
| Status | string | 'C' Created (duplicate check treats 'V' as void) |
| PrintCount | numeric | Print counter, initialised to zero |
| CreationDate | date | Session date at creation |
| CreationTime | string | Time at creation |
| CreateUser | string | User who created the note |

### 3.3 Debit Note Detail (SPMDND, lookup SPMDNDL1)

| Field | Type | Business meaning |
|---|---|---|
| DebitNoteNumber | numeric | Parent debit note number |
| LineSequence | numeric | Sequential line number within the note |
| StudentNumber | numeric | Student the item belongs to |
| ClassNumber | numeric | Class / charge reference of the item (zero for non-class) |
| InvoiceDate | date | Date of the original income item |
| DetailStatus | string | 'C' Created |
| InvoiceNumber | numeric | Original income invoice number (already-billed check) |
| InvoiceSequence | numeric | Original income detail sequence (already-billed check) |
| NetAmount | numeric | Item balance charged |
| GSTAmount | numeric | Item GST component charged |

### 3.4 Organization Payer (SPMPAY)

| Field | Type | Business meaning |
|---|---|---|
| PayerNumber | numeric | Sequential payer number (highest + 1) |
| FirstName | string | Payer given name (from customer) |
| LastName | string | Payer family name (from customer) |
| MaidenName | string | Payer maiden name (from customer) |
| PhoneNumber | string | Payer phone (from customer) |
| Brand | string | Brand field, initialised blank |
| CreatedBy / CreatedDate / CreatedTime | string/date | Creation audit |
| UpdatedBy / UpdatedDate / UpdatedTime | string/date | Update audit (set to creation values) |

### 3.5 Payer AR Link (SPMPAX, lookup SPMPAXL1)

| Field | Type | Business meaning |
|---|---|---|
| PayerNumber | numeric | Payer master number |
| CustomerNumber | numeric | AR customer number linked to the payer |
| CustomerName | string | Customer business name |
| MembershipNumber | numeric | Membership number of the customer |
| Created / Updated audit | string/date | Creation and update date-time-user |

### 3.6 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| CustomerNumber | numeric | AR customer number |
| BusinessName | string | Business name (preferred display name) |
| FirstName | string | Given name |
| LastName | string | Family name |
| MaidenName | string | Maiden name |
| PhoneNumber | string | Phone number copied to the payer |

### 3.7 Membership (MKTCIDL1)

| Field | Type | Business meaning |
|---|---|---|
| CustomerNumber | numeric | Customer number (lookup key) |
| MembershipNumber | numeric | Membership number (copied to the AR link) |
| MembershipStatus | string | Status; must be 'A' (active) for billing |

### 3.8 Income Header (SPMIVHL1)

| Field | Type | Business meaning |
|---|---|---|
| StudentNumber | numeric | Student the income belongs to (scan key) |
| IncomeType | string | Income / outstanding type (scan key) |
| ClassNumber | numeric | Class number of the income header; a non-zero value is skipped by the non-class scan (zero-class gate) |
| InvoiceNumber | numeric | Income invoice number |
| CurrencyCode | string | Currency of the income record |
| ExchangeRate | numeric | Exchange rate of the income record |

### 3.9 Income Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| InvoiceNumber | numeric | Parent income invoice number |
| DetailSequence | numeric | Detail sequence within the invoice |
| Balance | numeric | Outstanding balance (must be greater than zero) |
| GSTComponent | numeric | GST part of the item (added to the charged total) |
| DetailStatus | string | Status; must be 'A' (active) |
| DetailType | string | Charge type; 'C' (class) is billed by the class-based scan, any other type by the non-class scan |
| InvoiceDate | date | Item date carried onto the debit note line |

### 3.10 Student Master (SSTEST)

| Field | Type | Business meaning |
|---|---|---|
| StudentNumber | numeric | Student number (lookup key) |
| GivenName | string | Student given name (display name build) |
| FamilyName | string | Student family name (display name build) |
| OtherName | string | Student other name (display name build) |

### 3.11 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| ClassNumber | numeric | Class number |
| SchoolNumber | string | School of the class |
| CourseUnitCode | string | Course unit the class delivers |

### 3.12 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| CourseUnitCode | string | Course unit code (lookup key) |
| CourseUnitName | string | Course unit name shown on the review screen |

### 3.13 School User Authority (SCHUALL1)

| Field | Type | Business meaning |
|---|---|---|
| User | string | Signed-in user (lookup key) |
| Flag | string | Active flag (set to 'Y' in the lookup key) |
| SchoolNumber | string | School associated with the user |

### 3.14 Menu User (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User | string | Signed-in user (lookup key) |
| UsedFlag | string | Flag set when the user record is added |

### 3.15 Type Code (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| GroupCode | string | Table group (used value 'SPGTYP') |
| TypeCode | string | Charge type code from the income detail |
| Description | string | Charge type description shown on the review screen |

## 4. Relationship Descriptions

- **SPONSOR_BATCH -> DEBIT_NOTE_HEADER ("billed as"):** One sponsor batch produces at
  most one debit note header (business rule: one debit note per batch, enforced on the
  no-outstanding path). The header carries the batch number for the duplicate check.
- **DEBIT_NOTE_HEADER -> DEBIT_NOTE_DETAIL ("contains"):** One header owns many detail
  lines, numbered sequentially from 1 per note.
- **SPONSOR_BATCH -> CUSTOMER ("names its payer"):** Every batch record carries the
  payer customer number; the customer is validated (exists, membership exists,
  membership active) before any billing.
- **DEBIT_NOTE_HEADER -> CUSTOMER ("invoiced to"):** The note header stores the payer
  customer it is invoiced to.
- **CUSTOMER -> ORGANIZATION_PAYER / PAYER_AR_LINK:** Created only when the customer has
  no existing AR link. The payer master holds the payable identity (names, phone) and
  the AR link ties the payer to the customer and membership number.
- **INCOME_HEADER -> INCOME_DETAIL -> DEBIT_NOTE_DETAIL ("billed into"):** Each eligible
  income detail (positive, active, not already billed; class type 'C' via the class-based
  scan, any other type via the non-class scan) becomes one debit note detail line. The
  original invoice number and sequence are copied so the mapping is traceable, and so
  the same item can never be billed twice.
- **SPONSOR_BATCH -> STUDENT_MASTER / CLASS_MASTER:** Batch lines resolve student names
  (student master) and class/course unit names (class master then course unit) for
  display.
- **INCOME_DETAIL -> TYPE_CODE ("typed by"):** The detail type code is translated to a
  business description via the type code table (group 'SPGTYP') for the review screen.
- **SUPPORT LOOKUPS:** School User Authority, Menu User and Menu Control are session
  lookups with no billing relationship.

## 5. Key Design Notes

- The module is a **create-only** billing entry point: it writes debit note header and
  detail, and (on first use) the payer master and AR link; it never updates existing
  debit note records.
- Currency code and exchange rate are captured from the **first** accepted income item
  and are assumed uniform across the batch. As coded, the class-based scan skips an
  item whose currency code or rate differs from the captured values, while the
  non-class scan does not skip on a currency mismatch.
- The "student count" on the header is a count of **distinct** students seen across the
  line items, not the number of line items.
- The duplicate-batch guard uses the header status ('V' = void is allowed through), so a
  voided debit note does not block a new one (on the path where the check runs).
- Number allocation (debit note number, payer number) is by read-to-end-of-file plus
  one, which is not concurrency-safe.

## 6. Known Gaps and Migration Notes

- No physical file DDS is staged; all field lists are inferred from the staged RPG.
  Field lengths, additional fields, and full key structures are "Unable to determine
  from source code."
- The debit note print program (SPM869CL) is not staged; any print-side data updates are
  "Unable to determine from source code."
- Both billing loops in the staged source are active (byte-verified: column 7 is blank
  on lines 342-389; the '|'/'--' marks in columns 4-6 are change/continuation markers,
  not comments), so the billable scope is class and non-class items. As coded, a
  class-type detail under a header whose class does not appear on the student's batch
  lines, and a non-class-type detail under a header with a non-zero class number, are
  not picked up by either scan; the intended complete billing scope should be
  confirmed.
- Migration: the header + detail structure maps cleanly to a modern invoice head/line
  model; the payer master + AR link maps to a customer/billing-party model; the
  income-detail-to-debit-detail mapping (invoice number + sequence) should be preserved
  as a traceability field in any target design.

## Diagram File Index

| Figure | File | Location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 (mermaid source inline) |

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec) |

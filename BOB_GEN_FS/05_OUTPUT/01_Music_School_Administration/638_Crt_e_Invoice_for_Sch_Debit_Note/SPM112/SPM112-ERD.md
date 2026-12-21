# Crt e-Invoice for Sch Debit Note
## Entity Relationship Diagram (Business View)
> **Module:** Crt e-Invoice for Sch Debit Note (SPM112, no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMDNH, SPMDND, SPMIVD, ARGHDR, ARGDTL, ARGSBR, ARGSBU, ARCRDT, CUSINF, SGMCCU, SSTMSX, TBLSTR, MENUPRF, OPTIONS, MENUCTL, SPM112FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Debit Note Header | SPMDNH | Debit note number | The debit note to be e-Invoiced; must be Complete |
| School Debit Note Detail | SPMDND | Debit note number + sequence | Debit note lines; source of invoice lines and amounts |
| e-Invoice Line Status | SPMIVD | Invoice number + sequence | Per-line outstanding/void amounts, item type, course code, year/month |
| e-Invoice Header | ARGHDR | Document type + document number | Created on Confirm; one per debit note (type '4') |
| e-Invoice Detail | ARGDTL | Document type + document number + sequence | Created on Confirm; one per debit note line |
| e-Invoice Customer Registration | ARGSBR | Customer number (+ sub-bu code) | Customer/sub-bu eligibility checks |
| Sub-BU Code Master | ARGSBU | Sub-bu code | Existence, active status and description of the sub-bu code |
| Customer Credit Terms | ARCRDT | Customer number | Credit term days for the invoice credit term |
| Customer Master | CUSINF | Customer number | Customer business name shown on the summary screen |
| Course Unit | SGMCCU | Course code | Course unit description in the item description |
| Student Master | SSTMSX | Student number | Student name in the item description |
| School Store Master | TBLSTR | School (store) number | School/store name shown on the summary screen |
| Menu User Profile | MENUPRF | Signed-in user profile | Internal user number for the auth check and audit stamp |
| System Options | OPTIONS | Option key (9333) | GST registration number stamped on invoices |
| Menu Control | MENUCTL | Control record key 1 | Control values loaded at start-up |

## 2. ERD Diagram

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_STORE_MASTER ||--o{ SCHOOL_DEBIT_NOTE_HEADER : "issues"
    CUSTOMER_MASTER ||--o{ SCHOOL_DEBIT_NOTE_HEADER : "debtor on"
    SCHOOL_DEBIT_NOTE_HEADER ||--o{ SCHOOL_DEBIT_NOTE_DETAIL : "has lines"
    SCHOOL_DEBIT_NOTE_DETAIL ||--o| E_INVOICE_LINE_STATUS : "tracked by"
    SCHOOL_DEBIT_NOTE_HEADER ||--o| E_INVOICE_HEADER : "invoiced as"
    E_INVOICE_HEADER ||--o{ E_INVOICE_DETAIL : "contains"
    E_INVOICE_DETAIL }o--o| STUDENT_MASTER : "names"
    E_INVOICE_DETAIL }o--o| COURSE_UNIT : "describes"
    E_INVOICE_HEADER }o--|| E_INVOICE_CUSTOMER_REG : "registered for"
    E_INVOICE_CUSTOMER_REG }o--|| SUB_BU_MASTER : "sub-bu of"
    E_INVOICE_CUSTOMER_REG }o--|| CUSTOMER_MASTER : "for customer"
    CUSTOMER_MASTER ||--o| CREDIT_TERMS : "terms in"
    MENU_USER_PROFILE ||--o| E_INVOICE_HEADER : "records created by"
    SYSTEM_OPTIONS ||--o| E_INVOICE_HEADER : "stamps GST registration number"

    SCHOOL_DEBIT_NOTE_HEADER {
        number DebitNoteNumber
        string Status
        number CustomerNumber
        number SchoolNumber
        number BatchNumber
        date DebitNoteDate
        number StudentCount
        decimal TotalAmount
        decimal GSTAmount
        decimal GSTRate
    }
    SCHOOL_DEBIT_NOTE_DETAIL {
        number DebitNoteNumber
        number Sequence
        number StudentNumber
        decimal Amount
        decimal GST
        number InvoiceNumber
        number InvoiceSequence
    }
    E_INVOICE_LINE_STATUS {
        number InvoiceNumber
        number Sequence
        decimal OutstandingBalance
        decimal OutstandingGST
        decimal VoidAmount
        decimal VoidGST
        string ItemType
        string CourseCode
        string YearMonth
    }
    E_INVOICE_HEADER {
        string DocumentType
        number DocumentNumber
        number CustomerNumber
        date InvoiceDate
        string SubBUCode
        string Currency
        decimal GSTAmount
        decimal GrossAmount
        string AttentionTo
        string Description
        string CreditTerms
        string GSTApplied
        string GSTRegistrationNumber
        decimal GSTRate
        string RecordStatus
        number UpdatedBy
    }
    E_INVOICE_DETAIL {
        string DocumentType
        number DocumentNumber
        number Sequence
        decimal UnitPrice
        number Quantity
        decimal GST
        decimal ExtendedAmount
        string ItemDescription
    }
    E_INVOICE_CUSTOMER_REG {
        number CustomerNumber
        string SubBUCode
        string RegistrationStatus
    }
    SUB_BU_MASTER {
        string SubBUCode
        string SubBUDescription
        string Status
    }
    CREDIT_TERMS {
        number CustomerNumber
        number TermDays
    }
    CUSTOMER_MASTER {
        number CustomerNumber
        string CustomerBusinessName
    }
    COURSE_UNIT {
        string CourseCode
        string CourseUnitDescription
    }
    STUDENT_MASTER {
        number StudentNumber
        string StudentName
    }
    SCHOOL_STORE_MASTER {
        number SchoolNumber
        string SchoolName
    }
    MENU_USER_PROFILE {
        string UserProfile
        number InternalUserNumber
    }
    SYSTEM_OPTIONS {
        number OptionKey
        string OptionValue
    }
    MENU_CONTROL {
        string ControlKey
        string ControlValues
    }
```

## 3. Entity Definitions

Field names below are the physical names referenced by the staged program; entity and
relationship names are business terms per the Business View v2 standard.

### 3.1 School Debit Note Header (SPMDNH)

| Field | Type | Business meaning |
|---|---|---|
| WPDNUM (debit note number) | Numeric | Key of the debit note being e-Invoiced |
| SPDSTS | Char 1 | Debit note status; must be 'C' (Complete) |
| SPDCSM | Numeric | Customer (debtor) number on the debit note |
| SPDSTR | Numeric | School (store) number; target of the SGM527 authorisation check |
| SPDBCH | Numeric | Batch number (shown on the summary screen) |
| SPDCDT | Numeric (YYMMDD) | Debit note date; becomes the invoice date |
| SPDSCN | Numeric | Number of students (shown on the summary screen) |
| SPDTAM | Decimal | Debit note total amount (with GST added for the gross) |
| SPDTGS | Decimal | Debit note GST amount |
| SPDRAT | Decimal | Debit note GST rate |

### 3.2 School Debit Note Detail (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number | Numeric | Debit note the line belongs to (key part 1) |
| Sequence | Numeric | Line sequence (key part 2) |
| SPDSTN | Numeric | Student number on the line (feeds the item description) |
| SPDAMT | Decimal | Line amount (unit price on the invoice line) |
| SPDGST | Decimal | Line GST |
| SPDINV | Numeric | Invoice number (key part 1 of the e-Invoice line status lookup) |
| SPDISQ | Numeric | Invoice sequence (key part 2 of the e-Invoice line status lookup) |

### 3.3 e-Invoice Line Status (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| SPDINV + SPDISQ | Numeric | Invoice number + sequence (key) |
| SIDBAL | Decimal | Outstanding balance on the line |
| SIDBGS | Decimal | Outstanding GST on the line |
| SIDVOD | Decimal | Void amount on the line |
| SIDVGS | Decimal | Void GST on the line |
| SIDTYP | Char 1 | Item type: 'C' = course, 'R' = registration fee |
| SIDCOD | Char | Course code (looks up the course unit description) |
| SIDYMN | Char 6 | Year/month of the invoice line item |

### 3.4 e-Invoice Header (ARGHDR) -- written

| Field | Type | Business meaning |
|---|---|---|
| WDOCTY + WPDNUM | Char/Numeric | Document type '4' + debit note number (key; duplicate check) |
| AGHCUS | Numeric | Customer number (from the debit note) |
| AGHDAT | Numeric (YYMMDD) | Invoice date (debit note date) |
| AGHOTY | Char | Source/organisation type '5' (fixed) |
| AGHONO + AGHOTP | Numeric/Char | Source document = debit note number, flagged type 'D' |
| AGHSBU | Char 5 | Sub-bu code (validated) |
| AGHPON / AGHPOD | Char/Numeric | PO reference (blank) and PO date (zero) |
| AGHRIV | Numeric | Related D/I number (zero) |
| AGHCUR | Char 3 | Currency, fixed 'SGD' |
| AGHFGT | Decimal | Freight, fixed zero |
| AGHGSA | Decimal | GST amount (debit note GST) |
| AGHTOT | Decimal | Gross amount with GST (debit note amount + GST) |
| AGHATT | Char 20 | Attention To (entered, mandatory) |
| AGHDES | Char 17 | Document description, fixed text "Your ref.:" |
| AGHTRM | Char | Credit terms: days + 'D' (e.g. 30D) or '00' |
| AGHGST | Char 1 | GST applied, fixed 'Y' |
| AGHREG | Char 12 | GST registration number (system option 9333) |
| AGHRAT | Decimal | GST rate (from the debit note header) |
| AGHSTS | Char 1 | Record status 'N' (new) |
| AGHUID / AGHUDT / AGHUTI | Numeric | Updated by (internal user no), date, time |
| AGHAID/AGHADT/AGHATI, AGHSID/AGHSDT/AGHSTI, AGHCID/AGHCDT/AGHCTI | Numeric | Approve / submit / acknowledge fields (left empty) |

### 3.5 e-Invoice Detail (ARGDTL) -- written

| Field | Type | Business meaning |
|---|---|---|
| AGDTYP + AGDNUM + AGDSEQ | Char/Numeric | Document type '4' + debit note number + sequence (key) |
| AGDPRI | Decimal | Unit price (debit note line amount) |
| AGDQTY | Numeric | Quantity, fixed 1 |
| AGDGST | Decimal | GST (debit note line GST) |
| AGDTOT | Decimal | Extended amount with GST (line amount + line GST) |
| AGDDSC | Char | Item description ("Student:<name> Course:<desc> Yr/Mth:<yrmth>" or "Student:<name> REG FEE Yr/Mth:<yrmth>") |

### 3.6 e-Invoice Customer Registration (ARGSBR)

| Field | Type | Business meaning |
|---|---|---|
| SPDCSM (+ WBUCOD) | Numeric/Char | Customer number (+ sub-bu code) |
| AGRSTS | Char 1 | Registration status; 'A' = active |

### 3.7 Sub-BU Code Master (ARGSBU)

| Field | Type | Business meaning |
|---|---|---|
| WBUCOD | Char 5 | Sub-bu code (key) |
| AGBSBD | Char 40 | Sub-bu code description (shown on the summary screen) |
| AGBSTS | Char 1 | Status; must be 'A' (active) |

### 3.8 Customer Credit Terms (ARCRDT)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Customer (key) |
| CRTERM | Numeric | Total credit term days (converted to alphabetic + 'D' on the invoice; zero/absent gives '00') |

### 3.9 Customer Master (CUSINF)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Customer (key) |
| CUBUSN | Char 40 | Customer business name (shown on the summary screen) |

### 3.10 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SIDCOD (course code) | Char | Course code (key) |
| SGUDSC | Char | Course unit description used in the item description |

### 3.11 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SPDSTN (student number) | Numeric | Student (key) |
| SSNAME | Char 44 | Student name used in the item description |

### 3.12 School Store Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| SPDSTR (school/store number) | Numeric | School (key) |
| STRNAM | Char 30 | School/store name shown on the summary screen (screen label reads "Store") |

### 3.13 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User profile (USERID) | Char | Signed-in user profile (key) |
| MENUSR | Numeric | Internal user number (zero if no record) |

### 3.14 System Options (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option key 9333 | Numeric | GST registration number option (key) |
| CTLQDS | Char | Option value; first 12 characters become the GST registration number on invoices |

### 3.15 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control record key 1 | Char | Control record (key) |
| Control values | Mixed | Loaded at start-up; specific control values used by this module are not individually traceable in the staged source |

## 4. Relationship Descriptions

- **SCHOOL_STORE_MASTER -- SCHOOL_DEBIT_NOTE_HEADER:** each debit note is issued at a
  school/store; the school number drives the SGM527 authorisation check and the store
  name shown on the summary screen.
- **CUSTOMER_MASTER -- SCHOOL_DEBIT_NOTE_HEADER:** the debit note names the customer
  (debtor); the customer drives the registration checks and the credit terms.
- **SCHOOL_DEBIT_NOTE_HEADER -- SCHOOL_DEBIT_NOTE_DETAIL:** a debit note has one or
  more lines; each line produces one e-Invoice detail line on Confirm.
- **SCHOOL_DEBIT_NOTE_DETAIL -- E_INVOICE_LINE_STATUS:** each debit note line carries
  an invoice number and sequence that locate the line's e-Invoice status record,
  which holds the outstanding/void amounts used for the "fully paid" check and the
  item type, course code and year/month used for the item description.
- **SCHOOL_DEBIT_NOTE_HEADER -- E_INVOICE_HEADER:** on Confirm the debit note becomes
  an e-Invoice header (document type '4', document number = debit note number); the
  header duplicate check enforces one e-Invoice per debit note.
- **E_INVOICE_HEADER -- E_INVOICE_DETAIL:** one detail line per debit note line,
  sequenced, with fixed quantity 1 and extended amount = amount + GST.
- **E_INVOICE_DETAIL -- STUDENT_MASTER / COURSE_UNIT:** the item description names
  the student from the debit note line and the course unit from the line status
  course code (course items only).
- **E_INVOICE_HEADER -- E_INVOICE_CUSTOMER_REG -- SUB_BU_MASTER:** the e-Invoice
  header's sub-bu code and customer must both exist in the e-Invoice customer
  registration (customer registered, combination registered, at least one active
  registration), and the sub-bu code must exist and be active in the sub-bu master.
- **CUSTOMER_MASTER -- CREDIT_TERMS:** the customer's credit term days are converted
  to the invoice credit term (days + 'D'), or '00' when absent/zero.
- **MENU_USER_PROFILE -- E_INVOICE_HEADER:** the internal user number from the
  signed-in profile is written as the updated-by stamp on created headers.
- **SYSTEM_OPTIONS -- E_INVOICE_HEADER:** option 9333 supplies the GST registration
  number stamped on every created header (blank when the option is absent).

## 5. Key Design Notes

- The module is read-only against all master and debit note files; the only writes
  are the e-Invoice header (one record) and e-Invoice detail (one record per debit
  note line) files.
- Entity names in the diagram are business terms; physical file and field names
  appear in the overview table and definitions only, per the Business View v2
  standard.
- The e-Invoice line status file (SPMIVD) is the join point between the debit note
  lines and the downstream e-Invoice process: it is the source of the outstanding
  balance ("fully paid" guard) and of the item description parts.
- The e-Invoice header record is created with status 'N' (new) and empty approve,
  submit and acknowledge fields; its lifecycle after creation is outside this module.
- A guarantee/warranty card overlay (GUAWAR) is defined in the program but is not
  used anywhere in the visible code (legacy definition).
- The "System Options" and "Menu Control" entities are configuration stores; the
  option 9333 value (GST registration number) is the only option value with a traced
  effect in this module.

## 6. Known Gaps and Migration Notes

- Physical file definitions for SPMDNH, SPMDND, SPMIVD, ARGHDR, ARGDTL, ARGSBR,
  ARGSBU, ARCRDT, CUSINF, SGMCCU, SSTMSX, TBLSTR, MENUPRF and OPTIONS are not staged
  in this module folder; layouts are documented from the fields referenced by the
  staged program only.
- The business meaning of system option 9333 (GST registration number) is not
  documented in the staged source.
- The specific menu control values consumed from the control record at start-up are
  not individually traceable in the staged source.
- The downstream lifecycle of e-Invoice header records (status changes, approve,
  submit, acknowledge) is handled by other modules and is "Unable to determine from
  source code." in this folder.

## 7. Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | Entity Relationship Diagram | section 2 | diagrams/fig4_erd.jpg |

No rendered image is produced by this build (placeholder mermaid source only).

## 8. Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for module S638 (SPM112), Business View v2 standard |

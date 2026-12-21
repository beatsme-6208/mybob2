# Credit Note Enquiry By Customer
## Entity Relationship Diagram (Business View)
> **Module:** Credit Note Enquiry By Customer (SPM882CL / SPM882)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMCNHL1, SPMCND, ARCUST, TBLSTR, SPCSTS (table), MENUPRF, MENUCTL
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
| Credit Note Header | SPMCNHL1 | Customer number (plus credit note number; full key not staged) | The credit notes being listed: note number, store, status, amount, GST |
| Credit Note Detail | SPMCND | Credit note number | Related debit note number per credit note |
| Customer Master | ARCUST | Customer number | Customer name resolution (business name or composed name) |
| Store Master | TBLSTR | Store number | Store short name per credit note row |
| Record Status Table | SPCSTS (lookup table) | Status value | Valid record status values for the filter (via TBLF03/TBLF04) |
| Menu User Preference | MENUPRF | User ID | Created for the signed-in user if missing |
| Menu Control | MENUCTL | Control key 1 | Chained at start-up; result not used |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER_MASTER ||--o{ CREDIT_NOTE_HEADER : "has credit notes"
    CREDIT_NOTE_HEADER ||--o| CREDIT_NOTE_DETAIL : "detailed by"
    CREDIT_NOTE_HEADER }o--|| STORE_MASTER : "issued by store"
    RECORD_STATUS_TABLE ||--o{ CREDIT_NOTE_HEADER : "validates status of"
    MENU_USER_PREFERENCE ||--o{ MENU_CONTROL : "session setup reads"

    CUSTOMER_MASTER {
        string CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    CREDIT_NOTE_HEADER {
        string CustomerNumber
        string CreditNoteNumber
        string StoreNumber
        string RecordStatus
        decimal CreditAmount
        decimal GSTAmount
    }
    CREDIT_NOTE_DETAIL {
        string CreditNoteNumber
        string DebitNoteNumber
    }
    STORE_MASTER {
        string StoreNumber
        string StoreShortName
    }
    RECORD_STATUS_TABLE {
        string StatusValue
    }
    MENU_USER_PREFERENCE {
        string UserID
        string UserPreferenceFields
    }
    MENU_CONTROL {
        string ControlKey
    }
```

## 3. Entity Definitions

### 3.1 Credit Note Header (SPMCNHL1)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric 9 | The customer the credit note belongs to (used for the SETLL/chain position; part of the key -- full key not staged) |
| Credit note number | Numeric 8 | The credit note being listed (shown as "Note #") |
| Store number | Numeric 3 | Issuing store (shown as "Store"); key for the store master lookup |
| Record status | Char 1 | Status of the credit note (the filterable value) |
| Credit amount | Packed 5,2 | The credit note amount |
| GST amount | Packed 5,2 | GST on the credit note; credit amount + GST is the displayed amount and feeds the customer total |

### 3.2 Credit Note Detail (SPMCND)

| Field | Type | Business meaning |
|---|---|---|
| Credit note number | Numeric 8 | Credit note (key) |
| Debit note number | Numeric 8 | Related debit note number (shown as "Debit Note #"; blank when no detail record exists) |

### 3.3 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric 9 | Customer (key; also the search key in ARR830) |
| Business name | Char | Shown as the customer name when present |
| First / last / maiden name | Char | Used to compose the customer name (via the name-compression utility) when there is no business name |

### 3.4 Store Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| Store number | Numeric 3 | Store (key) |
| Store short name | Char 8 | Shown in the "Store" name column of the list (blank when the store is not found) |

### 3.5 Record Status Table (SPCSTS)

| Field | Type | Business meaning |
|---|---|---|
| Status value | Char | A valid record status; '?' auto-fills the first value (TBLF03), other values are validated against the table (TBLF04). Table contents not staged. |

### 3.6 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | Char | The signed-in user (key) |
| User preference fields | Char | Initialised to zero when the record is created for a new user; not read back in this module |

### 3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Standard control record; chained at start-up, the result is not used in this module |

## 4. Relationship Descriptions

- **CUSTOMER_MASTER -- CREDIT_NOTE_HEADER:** a customer has zero or many
  credit notes. The customer number positions the list load (SETLL) and is the
  chain key; a customer with no credit notes produces an empty list and
  triggers the customer name resolution.
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_DETAIL:** each credit note has at most
  one detail record carrying the related debit note number; when the detail
  record is missing the debit note number is shown blank.
- **CREDIT_NOTE_HEADER -- STORE_MASTER:** each credit note references the
  store that issued it; the store short name is resolved per row (blank when
  the store number is not found).
- **RECORD_STATUS_TABLE -- CREDIT_NOTE_HEADER:** the record status shown per
  credit note must be one of the table values for it to be selectable as a
  filter; blank status values bypass the table and are always listed when the
  filter is blank.
- **MENU_USER_PREFERENCE / MENU_CONTROL:** session-setup entities. The user
  preference record is created for the signed-in user if missing; the menu
  control record is chained at start-up and its result is unused in this
  module. No credit note data hangs off these entities.

## 5. Key Design Notes

- The module is read-only against every credit note, customer, store and
  table entity; the only write is the one-time creation of a menu user
  preference record.
- The credit note list shown on screen is a derived, in-session subfile
  (display file record format SCRN2, 9 rows / 8 per page), not a stored
  entity.
- The displayed amount is a computed value (credit amount + GST), and the
  customer total is a running computed sum, not a stored field.
- Entity names in the diagram are business terms; physical file names appear
  in the overview table and definitions only, per the Business View v2
  standard.

## 6. Known Gaps and Migration Notes

- The physical file definitions (key structures, full field lists) of
  SPMCNHL1, SPMCND, ARCUST, TBLSTR, MENUPRF and MENUCTL are not staged; the
  field tables above document only the fields referenced by the staged RPG.
- The exact key of SPMCNHL1 (whether it is customer number alone or customer
  number + credit note number) is "Unable to determine from source code"; the
  list load reads sequentially to end of file from the customer position, so
  the customer boundary of the list depends on that key.
- The SPCSTS table contents (which status codes exist) are not staged.
- The credit note detail enquiry target program SPM873 is not staged; the
  entity it shows is "Unable to determine from source code."

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM882CL.CLP, SPM882.RPG, SPM882FM.DSPF |

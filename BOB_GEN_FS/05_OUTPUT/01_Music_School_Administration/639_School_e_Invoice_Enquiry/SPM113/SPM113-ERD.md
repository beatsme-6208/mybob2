# School e-Invoice Enquiry

## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S639 | Called program SPM113 | Version 2.0 | December 2026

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
| E-Invoice Document Header | ARGHDR (logical view ARGHDRL1; not staged) | Document number (+ sequence) | The listed records; only document type 4 is shown |
| Customer Information | CUSINF (not staged) | Customer number | Customer name looked up per document row |
| Document Status Table | system code table AGHSTS (via TBLF03/TBLF04) | Status code | Valid status values, descriptions, validity flag |
| Menu Control | MENUCTL (CTLSRC) | Control function key 1 | Standard screen control values |

Note: the module is read-only; it writes no records and creates no derived
entities. The list itself is an in-session subfile of the display file, not a
stored entity.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER_INFO ||--o{ E_INVOICE_DOC_HEADER : "invoiced by"
    DOC_STATUS_TABLE ||--o{ E_INVOICE_DOC_HEADER : "status coded by"
    MENU_CONTROL ||--o{ E_INVOICE_DOC_HEADER : "none, control only"

    E_INVOICE_DOC_HEADER {
        string DocumentNumber
        string SequenceNumber
        string DocumentType
        string OrderType
        string InvoiceType
        string BusinessUnitCode
        string PurchaseOrderReference
        date PurchaseOrderDate
        date DocumentDate
        date SubmitDate
        string AttentionTo
        string GstAmount
        string TotalAmountWithGst
        string Status
        string CustomerNumber
    }
    CUSTOMER_INFO {
        string CustomerNumber
        string CustomerName
    }
    DOC_STATUS_TABLE {
        string StatusCode
        string StatusDescription
        string ValidFlag
    }
    MENU_CONTROL {
        string ControlFunctionKey
        string ControlValues
    }
```

## 3. Entity Definitions

### 3.1 E-Invoice Document Header (ARGHDR, logical view ARGHDRL1)

The shared document header file holding e-Invoice debit note / credit note
headers. Only records with document type 4 are listed by this module. Field
layout documented from usage in the staged RPG (file definition not staged).

| Field (physical) | Type (as used) | Business meaning |
|---|---|---|
| AGHNUM | Numeric (8, 0) | Document number (debit note / credit note number) -- the detail lookup key |
| AGHCSQ | Numeric (3, 0) | Sequence number of the document |
| AGHTYP | Char 1 | Document type; only '4' is listed (e-Invoice type) |
| AGHOTP | Char 1 | Order type shown on the row |
| AGHOTY | Char 1 | Invoice type shown on the row |
| AGHSBU | Char 5 | Business unit (SBU) code |
| AGHPON | Char 17 | Purchase order reference |
| AGHPOD | Packed date | Purchase order date (zero = not shown) |
| AGHDAT | Packed date | Document date (zero = not shown) |
| AGHSDT | Packed date (YMD) | Submit date (always converted to display format) |
| AGHATT | Char 20 | Attention-to name |
| AGHGSA | Numeric (8, 2) | GST amount |
| AGHTOT | Numeric (9, 2) | Total amount including GST |
| AGHSTS | Char 1 | Document status (validated against the status table) |
| AGHCUS | Char (key) | Customer number (key to the customer master) |

### 3.2 Customer Information (CUSINF)

| Field (physical) | Type (as used) | Business meaning |
|---|---|---|
| Customer number (AGHCUS as key) | Char | Customer (key) |
| CUNAME | Char 39 | Customer name shown on the list row |

### 3.3 Document Status Table (AGHSTS code table, via TBLF03/TBLF04)

| Field | Business meaning |
|---|---|
| Status code | The one-character status values allowed on a document header |
| Status description | Shown on screen next to the entered status |
| Valid flag ('Y'/other) | Used to reject unlisted status entries ("Invalid status.") |

The table is maintained in the system table facility and accessed only through
the lookup programs TBLF03 (lookup / wildcard resolution) and TBLF04
(validation with description and valid flag).

### 3.4 Menu Control (MENUCTL)

| Field | Business meaning |
|---|---|
| Control function key (1) | Control record chained at start-up |
| Control values | Standard screen control fields (control functions) displayed on the screens |

## 4. Relationship Descriptions

- **CUSTOMER_INFO -- E_INVOICE_DOC_HEADER:** each document header carries a
  customer number; the module chains the customer master with it to display
  the customer name. One customer can have many document headers. When no
  customer record exists, the name is shown blank and the relationship is
  simply absent on screen.
- **DOC_STATUS_TABLE -- E_INVOICE_DOC_HEADER:** each document header carries a
  one-character status that must be a value in the AGHSTS code table. The
  table also supplies the description shown on the entry screen and the
  validity flag used to reject invalid entries.
- **MENU_CONTROL -- screens:** the menu control record is chained once at
  start-up to feed the standard control-function fields; it has no business
  relationship to the listed documents.

## 5. Key Design Notes

- The module is strictly read-only: every file is opened for read (or display)
  access; no entity is ever written.
- The list key embeds the document type marker '4', so the subfile and the
  search can only return type 4 records.
- Entity names in the diagram are business terms; physical file names appear
  in the overview and definitions only, per the Business View v2 standard.
- The list subfile is a display-file structure (in-session), not a stored
  entity, and is therefore not shown in the diagram.
- No per-school entity (school master) is referenced in the staged source;
  scoping of visible documents, if any, would come from the unstaged logical
  file definition.

## 6. Known Gaps and Migration Notes

- ARGHDR / ARGHDRL1 and CUSINF file definitions are not staged; field layouts
  above are reconstructed from usage in SPM113.RPG. Additional fields and the
  logical file's selection conditions are "Unable to determine from source
  code."
- The AGHSTS code table content is not staged; only its access pattern
  (TBLF03/TBLF04) is known.
- The detail program SPM867 (target of the inquiry option) is not staged; any
  entities it reads are outside this module's documented scope.

## Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | Entity relationship diagram | section 2 | diagrams/fig4_erd.jpg |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec) |

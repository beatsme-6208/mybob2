# Write-off Bad Debt

## Entity Relationship Diagram (Business View)

> **Module:** Write-off Bad Debt (SPM698CL / SPM698)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTMTM, SPMPAY, SGMRSN, SPMIVH, SPMIVHL1 (keyed view
> over SPMIVH), SPMIVD, SGMCCU, SGMCCT, TBLSTR (all read); SCHAUD, SPMAUD,
> SPMIVX (created); MENUCTL (control record); SPM698FM (display file, not
> an entity)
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
| STUDENT | SSTMTM | student number | student existence check, name parts for display, class end-date records that gate the write-off |
| PAYER | SPMPAY | payer number | non-student payer existence check and name parts |
| WRITE_OFF_REASON | SGMRSN | reason table name + reason code | reason catalogue for the write-off; description echoed on screen, code stored on detail and log |
| INVOICE_HEADER | SPMIVH (keyed view SPMIVHL1) | invoice number; view accessed by debtor number + debtor type | the debtor's invoices: balances, GST balance, amount, status, store, class; updated by the write-off |
| INVOICE_DETAIL | SPMIVD | invoice number + detail sequence | outstanding items: balances, void amounts, fee components, status; updated by the write-off |
| COURSE_UNIT | SGMCCU | item code | item description and course number for detail items |
| COURSE_TYPE | SGMCCT | course number | chained for class-type items; fetched values are not carried into posted values |
| STORE | TBLSTR | store number | store description and location for the school transaction record |
| SCHOOL_TRANSACTION_LOG | SCHAUD | created record | output: one BD/AR transaction record per written-off item |
| PAYMENT_TRANSACTION_LOG | SPMAUD | created record | output: one write-off payment transaction record per written-off item |
| WRITE_OFF_DETAIL_LOG | SPMIVX | invoice number + detail sequence + log sequence | output: one write-off log record per written-off item |
| MENU_CONTROL | MENUCTL | control key | control record chained once at start |
| DEBTOR_TYPE_TABLE | shared table 'STTYPE' via TBLF03/TBLF04 | type value | default and validation of the debtor type ('1' student, '0' non-student payer) |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STUDENT ||--o{ INVOICE_HEADER : "the student debtor holds invoices"
    PAYER ||--o{ INVOICE_HEADER : "the payer debtor holds invoices"
    INVOICE_HEADER ||--o{ INVOICE_DETAIL : "contains invoice details"
    INVOICE_DETAIL }o--|| COURSE_UNIT : "item code identifies the course unit"
    COURSE_UNIT }o--|| COURSE_TYPE : "unit belongs to a course type"
    WRITE_OFF_REASON ||--o{ INVOICE_DETAIL : "reason stored on written-off details"
    INVOICE_DETAIL ||--o{ WRITE_OFF_DETAIL_LOG : "each write-off posts one log record"
    WRITE_OFF_REASON ||--o{ WRITE_OFF_DETAIL_LOG : "reason carried on the log record"
    INVOICE_HEADER ||--o{ SCHOOL_TRANSACTION_LOG : "header invoice number heads the transaction record"
    INVOICE_HEADER ||--o{ PAYMENT_TRANSACTION_LOG : "invoice number referenced by the payment record"
    STORE ||--o{ SCHOOL_TRANSACTION_LOG : "store from the invoice header"
    DEBTOR_TYPE_TABLE ||--o{ INVOICE_HEADER : "type value governs the debtor key of the header view"
    MENU_CONTROL ||--o{ WRITE_OFF_DETAIL_LOG : "control record read once per session"

    STUDENT {
        numeric StudentNumber "student number, first key part, matched against the debtor key"
        string FirstName "SSFNAM, name part for display"
        string LastName "SSLNAM, name part for display"
        string OtherName "SSONAM, name part for display"
        date ClassEndDate "SSMCED, zero means the class is still active and blocks the write-off"
    }

    PAYER {
        numeric PayerNumber "payer number, first key part, matched against the debtor key"
        string FirstName "SPFRSM, name part for display"
        string LastName "SPLASM, name part for display"
        string OtherName "SPMMIM, name part for display"
    }

    WRITE_OFF_REASON {
        string ReasonTable "WRSNAM, reason table name, fixed 'SWFRSN' in this module"
        numeric ReasonCode "WWFRSN 3 0, second key part"
        string ReasonDescription "SRSDSC 35A, echoed on the screens"
    }

    INVOICE_HEADER {
        numeric InvoiceNumber "SIHNUM, invoice number, first key part"
        numeric ClassNumber "SCLNUM, class of the invoice, shown on the list"
        numeric Balance "SIHBAL, outstanding ex-GST balance, reduced by write-offs"
        numeric GstBalance "SIHBGS, outstanding GST balance, reduced by write-offs"
        numeric Amount "SIHAMT, original invoice amount"
        char Status "SIHSTS, set to F written-off or C closed by this module"
        numeric StoreNumber "SIHSTR, store of the invoice, used in the transaction records"
        numeric CustomerCode "SIHCSD, customer or school code carried to the payment record"
        numeric Rate "SIHRAT, rate carried to the payment record"
        char GradeCode "SIHGCD, grade code carried to the payment record"
        date LastUpdateDate "SIHADT, stamped by the write-off"
        time LastUpdateTime "SIHATI, stamped by the write-off"
        numeric LastUpdateUser "SIHAID, internal user number stamped by the write-off"
    }

    INVOICE_DETAIL {
        numeric InvoiceNumber "SIHNUM, first key part"
        numeric DetailSequence "SIDSEQ, second key part"
        numeric Balance "SIDBAL, outstanding ex-GST balance, reduced by write-offs"
        numeric GstBalance "SIDBGS, outstanding GST balance, reduced by write-offs"
        numeric VoidAmount "SIDVOD, accumulated void amount, blocks further write-off"
        numeric VoidGstAmount "SIDVGS, accumulated void GST amount"
        numeric ReasonCode "SIDVRS, write-off reason stored by this module"
        char Status "SIDSTS, set to F when balance and GST balance are exactly cleared"
        date VoidDate "SIDVDT, stamped by the write-off"
        time VoidTime "SIDVTI, stamped by the write-off"
        numeric VoidUser "SIDVID, internal user number stamped by the write-off"
        numeric Quantity "SIDQTY, units of the item"
        numeric YearMonth "SIDYMN, year and month of the item"
        numeric ItemCode "SIDCOD, course unit item code"
        char ItemType "SIDTYP, item type, C chains the course unit master"
        numeric TuitionAmount "SIDTUT, unit tuition"
        numeric FacilityAmount "SIDFAC, unit facility fee"
        numeric MiscAmount "SIDMSC, unit miscellaneous fee"
        numeric AdditionalAmount "SIDASF, unit additional fee"
        numeric DiscountAmount "SIDDSC, unit discount"
        numeric GstAmount "SIDGST, unit GST"
    }

    COURSE_UNIT {
        numeric ItemCode "item code, chained by the detail item code"
        string ItemDescription "SGUDSC, description shown on the list"
        numeric CourseNumber "SGCNUM, chained onward to the course type master"
    }

    COURSE_TYPE {
        numeric CourseNumber "SGCNUM, chained by the course unit; fetched values are not used in posted records"
    }

    STORE {
        numeric StoreNumber "WTRNUM 3 0, store number from the invoice header"
        string StoreDescription "STRHDO, store head description used for the transaction location"
    }

    SCHOOL_TRANSACTION_LOG {
        string Description "TXNDSC 40A, 'INV #' plus the invoice number"
        string TransactionId "TRMID, carries the invoice number"
        numeric TransactionType "STXTYP, fixed 50 for this module, BD/AR class"
        numeric ItemCode "STITEM, the written-off item"
        numeric CostAmount "STRCST, negative write-off amount ex-GST"
        numeric ReturnAmount "STRRET, negative write-off amount ex-GST"
        numeric DiscountAmount "STDAMT, negative discount part"
        char CenturyFlag "STRCEN, 1 when the system date is year 2000 or later"
        date TransactionDate "STXDAT, system date"
        numeric Quantity "STRQTY, fixed 1"
        string Reference "STRREF, the debtor number"
        numeric PostedBy "STSTNM, internal user number"
    }

    PAYMENT_TRANSACTION_LOG {
        numeric SourceCode "SPASRC, fixed 52 write-off of outstanding"
        numeric GeneralLedger "SPAGLN, carries transaction type 50"
        numeric ItemNumber "SPANUM, the written-off item code"
        numeric ClassNumber "SCLNUM, class of the invoice"
        char GeneralLedgerFlag "SPAGLI, X when the item year-month is not after the current system year-month"
        numeric TuitionAmount "SPATUT, negative ex-GST tuition part"
        numeric FacilityAmount "SPAFAC, negative facility part"
        numeric MiscAmount "SPAMSC, negative miscellaneous part"
        numeric AdditionalAmount "SPAASF, negative additional part"
        numeric DiscountAmount "SPADSC, negative discount part"
        numeric GstAmount "SPAGST, negative GST part"
        numeric InvoiceReference "SPAINM, the invoice number"
        numeric StoreNumber "STRNUM, store of the invoice header"
        numeric Rate "SPARAT, rate from the invoice header"
        char GradeCode "SPAGCD, grade code from the invoice header"
        date CreatedDate "SPACDT, system date"
        time CreatedTime "SPACTI, system time"
        numeric CreatedBy "SPACID, internal user number"
        date AuditedDate "SPAUDT, system date"
        time AuditedTime "SPAUTI, system time"
        numeric AuditedBy "SPAUID, internal user number"
    }

    WRITE_OFF_DETAIL_LOG {
        numeric InvoiceNumber "SIXNUM, invoice of the written-off detail"
        numeric DetailSequence "SIXSEQ, detail sequence"
        numeric LogSequence "SIXDSQ 30, next free suffix for the invoice and detail pair"
        numeric SourceCode "SIXSRC, fixed 52 write-off"
        numeric Amount "SIXAMT, ex-GST part of the allocation"
        numeric GstAmount "SIXGST, GST part of the allocation"
        numeric ReasonCode "SIXRSN, write-off reason"
        char Status "SIXSTS, fixed F written-off"
        date CreatedDate "SIXCDT, system date"
        time CreatedTime "SIXCTI, system time"
        numeric CreatedBy "SIXCID, internal user number"
    }

    MENU_CONTROL {
        string ControlKey "CTLCTR 40A, chained once at start, miss not tested"
    }

    DEBTOR_TYPE_TABLE {
        char TypeValue "STTYPE table value, 1 student or 0 non-student payer"
        string TypeDescription "description fetched by the table utility and echoed on screen"
    }
```

## 3. Entity Definitions

### 3.1 Student (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student Number (WTNUMB / SSTMTM key) | numeric 8 0 | the debtor key for type '1'; verified against this master; also the reference on the transaction record |
| First / Last / Other Name (SSFNAM, SSLNAM, SSONAM) | text | name parts concatenated by the shared utility into the 40-character display name |
| Class End Date (SSMCED) | date | read across the student's class records; a zero value means the class is still active and blocks the write-off |

Note: the file layout is not staged; the program reads this file both by
single chain (existence and name) and by set-get/read loop over all
records with the student number (class check). The exact record structure
is Unable to determine from source code.

### 3.2 Payer (SPMPAY)

| Field | Type | Business meaning |
|---|---|---|
| Payer Number (WTNUMB / SPMPAY key) | numeric 8 0 | the debtor key for type '0'; verified against this master |
| First / Last / Other Name (SPFRSM, SPLASM, SPMMIM) | text | name parts concatenated into the display name |

### 3.3 Write-off Reason (SGMRSN)

| Field | Type | Business meaning |
|---|---|---|
| Reason Table Name (WRSNAM) | text 6 | reason table selector; fixed 'SWFRSN' in this module |
| Reason Code (WWFRSN) | numeric 3 0 | the chosen reason; mandatory and must exist in this master |
| Reason Description (SRSDSC) | text 35 | echoed on both screens after selection or validation |

### 3.4 Invoice Header (SPMIVH, keyed view SPMIVHL1)

| Field | Type | Business meaning |
|---|---|---|
| Invoice Number (SIHNUM / WIHNUM) | numeric 8 0 | invoice identity; heads both transaction records; written on the log record |
| Class Number (SCLNUM / WCLNUM) | numeric 8 0 | class of the invoice; shown on the list and carried to the payment record |
| Balance (SIHBAL) | numeric | outstanding ex-GST balance; reduced by the write-off totals of its details |
| GST Balance (SIHBGS) | numeric | outstanding GST balance; reduced likewise |
| Amount (SIHAMT) | numeric | original amount; compared with the ex-GST written-off total to decide status F |
| Status (SIHSTS) | char 1 | 'F' when the whole header amount was written off, else 'C' when both balances reach zero |
| Store Number (SIHSTR) | numeric | store of the invoice; source of the store number in the posted records (since the 2004 change) |
| Customer Code (SIHCSD), Rate (SIHRAT), Grade Code (SIHGCD) | mixed | carried unchanged to the payment transaction record and list display |
| Last Update Date/Time/User (SIHADT, SIHATI, SIHAID) | date, time, numeric | stamped on every header update |

Note: the keyed view SPMIVHL1 is accessed by debtor number plus debtor
type; the physical key field names of the view are Unable to determine
from source code (layout not staged).

### 3.5 Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice Number + Detail Sequence (SIHNUM, SIDSEQ) | numeric | record identity; the write-off allocates per detail |
| Balance (SIDBAL), GST Balance (SIDBGS) | numeric | outstanding amounts; both must equal the allocation for status F; reduced by the allocation |
| Void Amount (SIDVOD), Void GST Amount (SIDVGS) | numeric | accumulated void amounts; a positive void amount flags the row as void and blocks allocation |
| Reason Code (SIDVRS) | numeric | the write-off reason stored on the detail |
| Status (SIDSTS) | char 1 | 'F' written-off when the allocation exactly cleared balance and GST balance |
| Void Date/Time/User (SIDVDT, SIDVTI, SIDVID) | date, time, numeric | stamped with the write-off date, time and user |
| Quantity (SIDQTY), Year/Month (SIDYMN) | numeric | item units and period; year/month drives the general-ledger flag on the payment record |
| Item Code (SIDCOD), Item Type (SIDTYP) | numeric, char | course unit identity; type 'C' chains the course unit master |
| Unit components (SIDTUT tuition, SIDFAC facility, SIDMSC miscellaneous, SIDASF additional, SIDDSC discount, SIDGST GST) | numeric | fee components; the allocation is split across them by pro-rating |

### 3.6 Course Unit (SGMCCU) and Course Type (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| Item Code (SGMCCU key) | numeric | chained by the detail item code |
| Item Description (SGUDSC) | text | shown on the outstanding item list |
| Course Number (SGCNUM) | numeric | chained onward to SGMCCT; the fetched values are not carried into posted records as far as the source shows |

### 3.7 Store (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| Store Number (WTRNUM / STRNUM) | numeric 3 0 | store of the invoice header; location on the transaction record |
| Store Head Description (STRHDO) | text | copied to the transaction location when the store exists |

### 3.8 School Transaction Log (SCHAUD) -- created record

| Field | Type | Business meaning |
|---|---|---|
| Transaction Type (STXTYP) | numeric | fixed 50, the BD/AR class for write-offs |
| Description (TXNDSC / STRDSC) | text 40 | "INV #" plus the invoice number |
| Transaction Id (TRMID) | text | carries the invoice number |
| Cost / Return (STRCST, STRRET) | numeric | negative write-off amount ex-GST |
| Discount (STDAMT) | numeric | negative discount part |
| Century Flag (STRCEN) | numeric | 1 when the system date is 2000 or later |
| Date / Quantity / Reference (STXDAT, STRQTY, STRREF) | date, numeric, text | system date; fixed 1; the debtor number |
| Posted By (STSTNM) | text | internal user number from the access check |

### 3.9 Payment Transaction Log (SPMAUD) -- created record

| Field | Type | Business meaning |
|---|---|---|
| Source Code (SPASRC) | numeric | fixed 52, "52-Write Off O/S" |
| General Ledger (SPAGLN) | numeric | carries transaction type 50 |
| Item / Class / Customer code (SPANUM, SCLNUM, SPACSD) | numeric | identity carried from the detail and header |
| Component amounts (SPATUT, SPAFAC, SPAMSC, SPAASF, SPADSC, SPAGST) | numeric | negative split of the allocation across tuition, facility, miscellaneous, additional, discount, GST |
| General Ledger Flag (SPAGLI) | char 1 | 'X' when the item year/month is not after the current system year/month |
| Invoice Reference (SPAINM), Store (STRNUM), Rate (SPARAT), Grade (SPAGCD) | numeric, char | identity from the invoice header |
| Created and Audited Date/Time/User (SPACDT, SPACTI, SPACID, SPAUDT, SPAUTI, SPAUID) | date, time, numeric | double stamping with date, time and user |

### 3.10 Write-off Detail Log (SPMIVX) -- created record

| Field | Type | Business meaning |
|---|---|---|
| Invoice Number + Detail Sequence + Log Sequence (SIXNUM, SIXSEQ, SIXDSQ) | numeric | identity; the log sequence is the next free suffix for the invoice/detail pair, searched through this file |
| Source Code (SIXSRC) | numeric | fixed 52 |
| Amount + GST Amount (SIXAMT, SIXGST) | numeric | ex-GST and GST parts of the allocation |
| Reason Code (SIXRSN) | numeric | the write-off reason |
| Status (SIXSTS) | char 1 | fixed 'F', written-off |
| Created Date/Time/User (SIXCDT, SIXCTI, SIXCID) | date, time, numeric | stamping |

### 3.11 Menu Control (MENUCTL) and Debtor Type Table (STTYPE)

| Field | Type | Business meaning |
|---|---|---|
| Control Key (CTLCTR) | text 40 | chained once at start; a miss is not tested, so it is not a gate |
| Type Value + Description (STTYPE via TBLF03/TBLF04) | char, text | '1' student, '0' non-student payer; supplies the default for '?' and the validity/description shown on screen |

## 4. Relationship Descriptions

1. STUDENT to INVOICE_HEADER: one student debtor owns many invoices; the
   invoice header keyed view is read by debtor number plus type, so the
   view must carry the debtor number and type on the header records.
2. PAYER to INVOICE_HEADER: same relationship for non-student payers; the
   debtor type field keeps students and payers apart inside the same view.
3. INVOICE_HEADER to INVOICE_DETAIL: one invoice contains many details;
   the list load reads details per header by invoice number.
4. INVOICE_DETAIL to COURSE_UNIT: the item code of a detail identifies the
   course unit whose description is displayed; for type 'C' items the
   course number is chained onward to COURSE_TYPE.
5. WRITE_OFF_REASON to INVOICE_DETAIL and WRITE_OFF_DETAIL_LOG: the chosen
   reason code is stored on the written-off detail and on the log record.
6. INVOICE_DETAIL to WRITE_OFF_DETAIL_LOG: each written-off detail
   generates exactly one log record (source 52, status F), sequenced per
   invoice/detail pair.
7. INVOICE_HEADER to SCHOOL_TRANSACTION_LOG and PAYMENT_TRANSACTION_LOG:
   each written-off item generates one record in each log; the invoice
   number heads both records and the store number comes from the header.
8. MENU_CONTROL: read once per session; not a gate and not related to any
   posted record beyond session context.

## 5. Key Design Notes

1. The debtor key is the pair (number, type): the same numeric space can
   hold a student and a payer, and the type field keeps the two apart
   everywhere -- list load, transaction reference and log.
2. Void amounts and write-off amounts share fields on the detail
   (SIDVOD/SIDVGS accumulate both, per the 2004 change note); the void
   flag on a detail blocks further allocation, which is how previously
   voided records are protected.
3. Status transitions: detail status becomes 'F' only on an exact
   full clear of balance and GST balance; header status becomes 'F' when
   the whole header amount was written off, else 'C' when both balances
   reach zero.
4. All posted amounts are negative (cost/return/components multiplied by
   -1), so the transaction files carry write-offs as credit entries.
5. The general-ledger flag on the payment record marks items whose
   year/month is not after the current system year/month.
6. The log sequence on the write-off detail log is derived at runtime by
   searching existing log records for the invoice/detail pair (position
   sentinel 999, else next suffix, else 1) -- the file is its own
   sequence allocator.

## 6. Known Gaps and Migration Notes

1. SSTMTM, SPMPAY, SPMIVH/SPMIVHL1, SPMIVD, SGMCCU, SGMCCT, TBLSTR,
   SCHAUD, SPMAUD and SPMIVX layouts are not staged; field names above are
   the ones the program actually references. Anything beyond that is
   Unable to determine from source code.
2. The physical key fields of the SPMIVHL1 view are Unable to determine
   from source code.
3. SGMCCT chained values (course number result) are not used in posted
   records as far as the source shows; the business meaning of that step
   is Unable to determine from source code.
4. Migration: any replacement of the write-off posting must reproduce the
   negative-amount convention, the shared void/write-off accumulation
   fields, and the exact-clear status rules, or the invoice status
   lifecycle will diverge.

## Diagram File Index

| Figure | File | Source block |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | section 2 of this document |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | initial Business View v2 ERD from staged SPM698 sources (module S713) |

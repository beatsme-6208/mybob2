# School Credit Note Creation
## Entity Relationship Diagram (Business View)
> **Module:** School Credit Note Creation (SPM871CL / SPM871)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMDNH, SPMDND, SPMCNDL1, SPMIVD, ARCUST, SSTMST, SGMCLS, SGMCCU, SPMCNH, SPMCND, SPMCNM, MENUPRF, MENUCTL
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
| Debit Note Header | SPMDNH | Debit note number | The debit note being credited (read; school, customer, batch, totals, currency) |
| Debit Note Detail | SPMDND | Debit note number + line sequence | Lines of the debit note (read; student, course, invoice) |
| Credit Note Detail Lookup | SPMCNDL1 | Debit note number + line sequence | Marks debit note lines that are creditable (read) |
| Invoice Void | SPMIVD | Invoice number + invoice sequence | Void amount and void GST per invoice line (read) |
| Customer | ARCUST | Customer number | Customer name resolution (read) |
| Student | SSTMST | Student number | Student name per line (read) |
| Course Master | SGMCLS | Course line | Course to course unit mapping (read) |
| Course Unit | SGMCCU | Course unit | Course unit code/name shown per line (read) |
| Credit Note Header | SPMCNH | Credit note number | Created: credit note master (status W/C) |
| Credit Note Detail | SPMCND | Credit note number + line sequence | Created: one line per voided debit note line |
| Credit Note Comment | SPMCNM | Credit note number + comment sequence | Created: free-text comment lines |
| Menu User Preference | MENUPRF | User profile | Internal user number for the signed-on profile (read) |
| Menu Control | MENUCTL | Control key 1 | Control record (read) |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ DEBIT_NOTE_HEADER : "billed on"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "has lines"
    DEBIT_NOTE_DETAIL }o--o| STUDENT : "for student"
    DEBIT_NOTE_DETAIL }o--o| COURSE_MASTER : "course of"
    COURSE_MASTER }o--|| COURSE_UNIT : "unit of"
    DEBIT_NOTE_DETAIL ||--o| CREDIT_NOTE_DETAIL_LOOKUP : "marked creditable by"
    DEBIT_NOTE_DETAIL ||--o| INVOICE_VOID : "voided via"
    DEBIT_NOTE_HEADER ||--o| CREDIT_NOTE_HEADER : "credited by"
    CREDIT_NOTE_HEADER ||--o{ CREDIT_NOTE_DETAIL : "has lines"
    CREDIT_NOTE_HEADER ||--o{ CREDIT_NOTE_COMMENT : "commented with"
    CREDIT_NOTE_DETAIL }o--|| DEBIT_NOTE_DETAIL : "covers line"
    CREDIT_NOTE_HEADER }o--|| CUSTOMER : "for customer"

    DEBIT_NOTE_HEADER {
        string DebitNoteNumber
        string SchoolCode
        string CustomerNumber
        string BatchNumber
        amount DebitNoteAmount
        amount DebitNoteGST
        string CurrencyDescription
        amount CurrencyRate
    }
    DEBIT_NOTE_DETAIL {
        string DebitNoteNumber
        string LineSequence
        string StudentNumber
        string CourseLine
        string InvoiceNumber
        string InvoiceSequence
        date LineStartDate
    }
    CREDIT_NOTE_DETAIL_LOOKUP {
        string DebitNoteNumber
        string LineSequence
    }
    INVOICE_VOID {
        string InvoiceNumber
        string InvoiceSequence
        amount VoidAmount
        amount VoidGST
        string ItemYearMonth
    }
    CUSTOMER {
        string CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    STUDENT {
        string StudentNumber
        string FirstName
        string LastName
        string OtherName
    }
    COURSE_MASTER {
        string CourseLine
        string CourseUnit
    }
    COURSE_UNIT {
        string CourseUnit
        string CourseUnitName
    }
    CREDIT_NOTE_HEADER {
        string CreditNoteNumber
        string SchoolCode
        string RelatedDebitNoteNumber
        string CustomerNumber
        amount TotalAmount
        amount TotalGST
        string CurrencyDescription
        amount CurrencyRate
        string PrintFlag
        string Status
        date CreationDate
        time CreationTime
        string CreatedByUser
    }
    CREDIT_NOTE_DETAIL {
        string CreditNoteNumber
        string LineSequence
        string RelatedDebitNoteNumber
        string DebitLineSequence
        amount Amount
        amount GST
    }
    CREDIT_NOTE_COMMENT {
        string CreditNoteNumber
        string CommentSequence
        string CommentText
    }
```

## 3. Entity Definitions

Field meanings are documented from call-site usage in the staged RPG; physical file
definitions (DDS) are not staged for these files.

### 3.1 Debit Note Header (SPMDNH)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number | Numeric | Debit note (key); also the browse key for rollup/rolldown |
| School code | Char | School that owns the debit note (used for the SGM527 check) |
| Customer number | Numeric | Customer billed by this debit note |
| Batch number | Numeric | Batch displayed on the confirmation screen |
| Debit note amount | Amount | Net amount of the debit note |
| Debit note GST | Amount | GST on the debit note; amount + GST is shown as the debit note amount |
| Currency description | Char | Currency text copied to the credit note header |
| Currency rate | Amount | Currency rate copied to the credit note header |

### 3.2 Debit Note Detail (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number + line sequence | Numeric | Detail line (key) |
| Student number | Numeric | Student the line belongs to |
| Course line | Char | Course key into the course master |
| Invoice number + invoice sequence | Numeric | Invoice the line was raised from (key into the invoice void file) |
| Line start date | Date | Start date shown on the list line |

### 3.3 Credit Note Detail Lookup (SPMCNDL1)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number + line sequence | Numeric | Key; presence of a record marks the debit note line as creditable |

### 3.4 Invoice Void (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number + invoice sequence | Numeric | Key (matched from the debit note detail line) |
| Void amount | Amount | Net voided amount; non-zero required for the line to be listed |
| Void GST | Amount | GST portion of the void; added to the void amount for the line credit amount |
| Item year-month | Numeric | Item year-month shown on the list line |

### 3.5 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Customer (key) |
| Business name | Char | Used as the customer name when present |
| First / Last / Maiden name | Char | Assembled into the full name by ARR004 when no business name exists |

### 3.6 Student (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| First / Last / Other name | Char | Assembled into the student name by ARR004 for display |

### 3.7 Course Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Course line | Char | Course (key, matched from the debit note detail line) |
| Course unit | Char | Course unit code (key into the course unit file) |

### 3.8 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit | Char | Course unit (key) |
| Course unit name | Char | Course unit code/name shown on the list line |

### 3.9 Credit Note Header (SPMCNH) -- created

| Field | Type | Business meaning |
|---|---|---|
| Credit note number | Numeric | Auto-assigned as highest existing + 1 (key) |
| School code | Char | Copied from the debit note header |
| Related debit note number | Numeric | The debit note being credited |
| Customer number | Numeric | Copied from the debit note header |
| Total amount | Amount | Sum of the line void amounts |
| Total GST | Amount | Sum of the line void GST |
| Currency description | Char | Copied from the debit note header |
| Currency rate | Amount | Copied from the debit note header |
| Print flag | Numeric | Initialised to zero at creation |
| Status | Char | 'W' (waiting) or 'C' (confirmed); see BR-015 of the wiki |
| Creation date | Date | System date (day-month-year form) at creation |
| Creation time | Time | System time at creation |
| Created by user | Numeric | The user's internal number |

### 3.10 Credit Note Detail (SPMCND) -- created

| Field | Type | Business meaning |
|---|---|---|
| Credit note number + line sequence | Numeric | Detail line (key); sequence increments per line |
| Related debit note number | Numeric | Debit note the line came from |
| Debit line sequence | Numeric | Sequence of the covered debit note detail line |
| Amount | Amount | Void amount of the covered line |
| GST | Amount | Void GST of the covered line |

### 3.11 Credit Note Comment (SPMCNM) -- created

| Field | Type | Business meaning |
|---|---|---|
| Credit note number + comment sequence | Numeric | Comment record (key); sequence taken from the comment line number |
| Comment text | Char | The entered comment line (up to 75 characters per the display file) |

### 3.12 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User profile | Char | Signed-on user profile (key) |
| Internal user number | Numeric | Taken into the user number when the profile is found; zero when not found |

### 3.13 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key); chained at start-up |

## 4. Relationship Descriptions

- **CUSTOMER -- DEBIT_NOTE_HEADER:** a customer has many debit notes; the debit note
  header carries the customer number and the totals, school, batch and currency that
  the credit note copies.
- **DEBIT_NOTE_HEADER -- DEBIT_NOTE_DETAIL:** a debit note has many detail lines, each
  identifying a student, a course line and the invoice it was raised from.
- **DEBIT_NOTE_DETAIL -- STUDENT / COURSE_MASTER -- COURSE_UNIT:** each line resolves
  its student name (student master, via ARR004) and its course unit code/name (course
  master to course unit master); failures leave the fields blank.
- **DEBIT_NOTE_DETAIL -- CREDIT_NOTE_DETAIL_LOOKUP:** the lookup file, keyed by debit
  note number + line sequence, marks which debit note lines are creditable.
- **DEBIT_NOTE_DETAIL -- INVOICE_VOID:** each line's invoice number + invoice
  sequence is chained to the invoice void file; only lines with a void record and a
  non-zero void amount are listed and credited.
- **DEBIT_NOTE_HEADER -- CREDIT_NOTE_HEADER:** a debit note is credited by at most
  one credit note in this module (one credit note per run; the header records the
  related debit note number).
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_DETAIL -- DEBIT_NOTE_DETAIL:** each credit note
  detail line covers exactly one debit note detail line and carries its void amount
  and void GST back to the credit note.
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_COMMENT:** a credit note may carry zero or more
  comment lines; re-entering comments replaces the existing set.

## 5. Key Design Notes

- Writes are limited to the three credit note files (header, detail, comment); all
  debit note, invoice, customer, student and course files are read-only.
- The credit note detail lookup file (SPMCNDL1) is the eligibility gate together with
  the invoice void file; its maintenance program is not staged, so the rule that
  creates lookup records is "Unable to determine from source code."
- The voided-line list is a derived, in-session subfile (display file SCRN4), not a
  stored entity.
- The credit note header and detail use the same numeric key style; detail sequences
  restart at 1 per credit note and increment per line.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.

## 6. Known Gaps and Migration Notes

- Physical file definitions (DDS) are not staged for any of the files listed; field
  types above are inferred from usage (numeric/char/amount/date).
- Who writes the credit note detail lookup records (SPMCNDL1) is "Unable to determine
  from source code." (maintenance program not staged).
- The print program SPM870CL (called with the credit note number) is not staged;
  whether it updates the header print flag is unknown.

## 7. Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 | diagrams/fig4_erd.jpg |

## 8. Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial business-view ERD from staged source (S601-S765 batch spec) |

# Re-print School Debit Note
## Entity Relationship Diagram (Business View)
> **Module:** Re-print School Debit Note (SPM876CL / SPM876)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMDNH, SPMDND, SPMIVD, TBLSTR, ARCUST, SSTMST, SGMCLS, SGMCCU, MENUPRF, MENUCTL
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
| Debit Note Header | SPMDNH | Debit note number | The document being re-printed; status, counts, audit stamp (updated on confirmation) |
| Debit Note Line | SPMDND | Debit note number + line sequence | Per-line student, class, invoice reference, item amount and GST (read + totalled) |
| Invoice Line | SPMIVD | Invoice number + invoice sequence | Per-line lookup fills the year/month reference, outstanding and void amounts (subfile row and totals) |
| School Master | TBLSTR | School code | School name for the loaded debit note |
| Customer Master | ARCUST | Customer number | Customer business name / name parts for the loaded debit note |
| Student Detail | SSTMST | Student number | Student name parts per detail line |
| Class Master | SGMCLS | Class number | Class -> course unit per detail line |
| Course Unit Master | SGMCCU | Course unit | Course unit name per detail line |
| Menu User | MENUPRF | Signed-in user ID | Source of the acting internal user number (audit stamp) |
| Menu Control | MENUCTL | Control key | Control reference shown on the screen |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ DEBIT_NOTE_HEADER : "owns debit notes"
    CUSTOMER_MASTER ||--o{ DEBIT_NOTE_HEADER : "billed on"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_LINE : "has lines"
    DEBIT_NOTE_LINE }o--o| INVOICE_LINE : "charges against"
    DEBIT_NOTE_LINE }o--|| STUDENT_DETAIL : "for student"
    DEBIT_NOTE_LINE }o--|| CLASS_MASTER : "for class"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "belongs to"
    MENU_USER ||--o{ DEBIT_NOTE_HEADER : "stamps re-print on"

    SCHOOL_MASTER {
        string SchoolCode
        string SchoolName
    }
    CUSTOMER_MASTER {
        string CustomerNumber
        string BusinessName
        string Surname
        string FirstName
        string MiddleName
    }
    DEBIT_NOTE_HEADER {
        string DebitNoteNumber
        string BatchNumber
        string SchoolCode
        string CustomerNumber
        string StudentCount
        string Status
        string ReprintCount
        date UpdateDate
        time UpdateTime
        string UpdatedByUser
    }
    DEBIT_NOTE_LINE {
        string DebitNoteNumber
        string LineSequence
        string StudentNumber
        string ClassNumber
        string DestinationFlag
        string InvoiceNumber
        string InvoiceSequence
        decimal ItemAmount
        decimal GstAmount
    }
    INVOICE_LINE {
        string InvoiceNumber
        string InvoiceSequence
        string YearMonthRef
        decimal Balance
        decimal GstBalance
        decimal VoidAmount
        decimal GstVoidAmount
    }
    STUDENT_DETAIL {
        string StudentNumber
        string StudentSurname
        string StudentFirstName
        string StudentMiddleName
    }
    CLASS_MASTER {
        string ClassNumber
        string CourseUnit
    }
    COURSE_UNIT_MASTER {
        string CourseUnit
        string CourseUnitName
    }
    MENU_USER {
        string SignedInUserId
        string InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlReference
    }
```

## 3. Entity Definitions

### 3.1 Debit Note Header (SPMDNH)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number (SPDNUM) | Numeric | The debit note being re-printed (key) |
| Batch number (SPDBCH) | Numeric | Billing batch the debit note belongs to (shown on screen) |
| School code (SPDSTR) | Numeric | School that owns the debit note; drives the SGM527 authority check and school name lookup |
| Customer number (SPDCSM) | Numeric | Customer the debit note is billed to; drives the customer name lookup |
| Student count (SPDCSN) | Numeric | Number of students on the debit note (shown as "No. of students") |
| Status (SPDSTS) | Char 1 | Debit note status; 'C' = "Created" (set by SPM865 at creation); only 'C' allows re-print |
| Reprint count (SPDRPT) | Numeric | Number of re-prints issued so far; incremented by 1 on confirmation |
| Update date (SPDUDT) | Date | Stamped with the current date on confirmation |
| Update time (SPDUTI) | Time | Stamped with the current time on confirmation |
| Updated-by user (SPDUID) | Numeric | Acting user number stamped on confirmation |

### 3.2 Debit Note Line (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number (SPDNUM) | Numeric | Parent debit note (key, part 1) |
| Line sequence (SPDNSQ) | Numeric | Line sequence within the debit note (key, part 2) |
| Student number (SPDSTN) | Numeric | Student charged on the line; drives student name lookup |
| Class number (SPDCLN) | Numeric | Class the line relates to; drives course unit lookup |
| Destination flag (SPDDST) | Char 1 | Line destination/status flag (displayed in the "Sts" column) |
| Invoice number (SPDINV) | Numeric | Source invoice (key for the invoice line lookup) |
| Invoice sequence (SPDISQ) | Numeric | Source invoice line sequence (key for the invoice line lookup) |
| Item amount (SPDAMT) | Decimal | Line item amount |
| GST amount (SPDGST) | Decimal | GST on the line; added to the item amount in the running total |

### 3.3 Invoice Line (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number (SPDINV) | Numeric | Invoice (key, part 1) |
| Invoice sequence (SPDISQ) | Numeric | Invoice line (key, part 2) |
| Year/month reference (SIDYMN) | Numeric | Year/month the invoice belongs to; copied to the subfile row when the invoice line is found |
| Balance (SIDBAL) | Decimal | Invoice balance; added with its GST to the row's outstanding amount and to the on-screen outstanding total |
| GST balance (SIDBGS) | Decimal | GST on the invoice balance; added to the row's outstanding amount and the on-screen total |
| Void amount (SIDVOD) | Decimal | Void amount on the invoice; added with its GST to the row's void amount and to the on-screen void total |
| GST void amount (SIDVGS) | Decimal | GST on the void amount; added to the row's void amount and the on-screen total |

### 3.4 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School code | Numeric | School (key) |
| School name (STRNAM) | Char | School name shown on the screen for the loaded debit note |

### 3.5 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Customer (key) |
| Business name (CSBUSN) | Char | Business name; used when present, otherwise the name parts are used |
| First name (CSFRST) | Char | Customer name part 1 (inferred from field name); passed to the name-build utility |
| Last name (CSLAST) | Char | Customer name part 2 (inferred from field name); passed to the name-build utility |
| Middle name (CSMAID) | Char | Customer name part 3 (inferred from field name); passed to the name-build utility |

### 3.6 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| Student first name (SSFNAM) | Char | Student name part (inferred from field name); passed to the name-build utility |
| Student last name (SSLNAM) | Char | Student name part (inferred from field name); passed to the name-build utility |
| Student other name (SSONAM) | Char | Student name part (inferred from field name); passed to the name-build utility |

### 3.7 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class (key) |
| Course unit (SGUNUM) | Char | Course unit the class belongs to; drives the course unit name lookup |

### 3.8 Course Unit Master (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit (SGUNUM) | Char | Course unit (key) |
| Course unit name (SGUSNM) | Char | Course unit name shown in the subfile row (looked up per line) |

### 3.9 Menu User (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Signed-in user ID | Char | IBM i user profile of the signed-in user (key for the lookup) |
| Internal user number (MENUSR) | Numeric/Char | Internal user number taken when the record is found; zero when not found |

### 3.10 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record key (key) |
| Control reference (CTLCTR) | Char | Control reference value shown on the screen |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- DEBIT_NOTE_HEADER:** a school owns many debit notes. The header's
  school code is used for the SGM527 authority check (a user must be authorised for
  this school) and for the school name shown on screen.
- **CUSTOMER_MASTER -- DEBIT_NOTE_HEADER:** a debit note is billed to one customer.
  The customer's business name is used when present; otherwise the customer's name
  parts are combined by the name-build utility (ARR004) into the displayed name.
- **DEBIT_NOTE_HEADER -- DEBIT_NOTE_LINE:** a debit note has one or more lines. The
  lines are read in sequence for the loaded debit note; each line's item amount plus
  GST is accumulated into the on-screen debit note total.
- **DEBIT_NOTE_LINE -- INVOICE_LINE:** each line references a source invoice line
  (invoice number + sequence). The lookup runs per line in the active code and fills
  the row's year/month reference, outstanding and void amounts (and adds them to the
  on-screen totals) when the invoice line is found; a line without a matching
  invoice line shows zero in those columns.
- **DEBIT_NOTE_LINE -- STUDENT_DETAIL:** each line charges one student; the student's
  name parts are combined into the displayed student name.
- **DEBIT_NOTE_LINE -- CLASS_MASTER -- COURSE_UNIT_MASTER:** each line relates to a
  class, which belongs to a course unit; the course unit name is looked up for the
  subfile row (per line).
- **MENU_USER -- DEBIT_NOTE_HEADER:** the acting user (resolved from the signed-in
  user ID) is stamped, together with the date and time, onto the debit note header
  each time a re-print is confirmed, giving a per-re-print audit trail.

## 5. Key Design Notes

- The module updates exactly one entity: DEBIT_NOTE_HEADER (reprint count increment
  plus date/time/user audit stamp). All other entities are read-only.
- DEBIT_NOTE_LINE is read, totalled and displayed: each line is written to the
  on-screen subfile, and the subfile is shown once the detail-loaded flag is set
  (at least one line found).
- INVOICE_LINE is keyed (invoice number + sequence) and chained per line in the
  active code; it feeds the row's year/month, outstanding and void columns and the
  on-screen outstanding/void totals when the invoice line is found.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The displayed customer and student names are derived (via the name-build utility)
  rather than stored as single display fields on those files.

## 6. Known Gaps and Migration Notes

- The full layouts of SPMDNH, SPMDND, SPMIVD, ARCUST, SSTMST and the master files are
  not staged; field sizes and types are inferred from C-spec usage and the display
  file. Where a field's exact width could not be confirmed it is noted generically.
- The debit note status 'C' = "Created" is set by the debit note creation program
  (SPM865, module S631, staged); statuses a debit note may carry after creation are
  not defined in this module's source.
- The invoice-line (SPMIVD) lookup and the per-line subfile display are active in
  the staged code; the year/month, outstanding and void columns and the line
  subfile are populated for a loaded debit note. A line whose invoice number +
  sequence is not found in SPMIVD shows zero in those columns.
- The name-build utility (ARR004) is a shared FASRC program; its exact name-assembly
  order is "Unable to determine from source code." (not staged in this module folder,
  staged in _SUBPROGRAMS).

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM876CL.CLP, SPM876.RPG, SPM876FM.DSPF |
| 2.1 | December 2026 | Fix: column-7 comment misreading corrected -- the SPMIVD per-line lookup and the per-line subfile write are active code (column-4 change marker, column 7 blank) |

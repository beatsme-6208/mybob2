# Re-print School Credit Note
## Entity Relationship Diagram (Business View)
> **Module:** Re-print School Credit Note (SPM877CL / SPM877)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMCNH, SPMCND, SPMDND, SPMIVD, ARCUST, SSTMST, SGMCLS, SGMCCU, TBLSTR, MENUCTL, MENUPRF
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
| Credit Note Header | SPMCNH | Credit note number | The note being reviewed/re-printed; status 'C' gates re-print; re-print stamp is the module's only write |
| Credit Note Line | SPMCND | Credit note number + line sequence | Lines of the note; source of debit note reference, invoice reference, credit amount and GST |
| Debit Note Line | SPMDND | Debit note number + sequence | Original debit note line reversed by a credit line; student, amount, GST, class for display |
| Invoice Detail | SPMIVD | Invoice number + sequence | Item year-month shown in the line list |
| Customer | ARCUST | Customer number | Credited customer; business name or personal name for the header |
| Store Master | TBLSTR | Store (school) code | Store name for the header |
| Student Master | SSTMST | Student number | Student name in the line list |
| Class Master | SGMCLS | Class number | Class in the line list; carries the course unit |
| Course Unit | SGMCCU | Course unit number | Course unit name in the line list |
| Menu User Preference | MENUPRF | User ID | Carries the internal user number used in the school authority check |
| Menu Control | MENUCTL | Control key 1 | Control number displayed on the screen |
| Line Detail List | (in-session subfile) | -- | Derived, not stored: the displayed line list for the selected note |

## 2. ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ CREDIT_NOTE_HEADER : "issues notes for"
    CREDIT_NOTE_HEADER }o--o| CUSTOMER : "credits"
    CREDIT_NOTE_HEADER ||--o{ CREDIT_NOTE_LINE : "comprises"
    CREDIT_NOTE_LINE }o--o| DEBIT_NOTE_LINE : "reverses"
    CREDIT_NOTE_LINE }o--o| INVOICE_DETAIL : "references"
    DEBIT_NOTE_LINE }o--o| STUDENT_MASTER : "billed to"
    DEBIT_NOTE_LINE }o--o| CLASS_MASTER : "charged in"
    DEBIT_NOTE_LINE }o--o| INVOICE_DETAIL : "invoiced as"
    CLASS_MASTER }o--o| COURSE_UNIT : "runs course unit"

    CREDIT_NOTE_HEADER {
        number CreditNoteNumber
        number StoreCode
        number CustomerNumber
        char Status
        number RePrintCount
        date UpdateDate
        time UpdateTime
        number UpdatedByUserNumber
    }
    CREDIT_NOTE_LINE {
        number CreditNoteNumber
        number LineSequence
        number DebitNoteNumber
        number DebitLineSequence
        number InvoiceNumber
        number InvoiceSequence
        number CreditAmount
        number GstAmount
    }
    DEBIT_NOTE_LINE {
        number DebitNoteNumber
        number DebitLineSequence
        number InvoiceNumber
        number InvoiceSequence
        number StudentNumber
        number LineAmount
        number GstAmount
        number ClassNumber
    }
    INVOICE_DETAIL {
        number InvoiceNumber
        number InvoiceSequence
        number ItemYearMonth
    }
    CUSTOMER {
        number CustomerNumber
        char BusinessName
        char Surname
        char FirstName
        char MiddleName
    }
    STORE_MASTER {
        number StoreCode
        char StoreName
    }
    STUDENT_MASTER {
        number StudentNumber
        char Surname
        char FirstName
        char MiddleName
    }
    CLASS_MASTER {
        number ClassNumber
        number CourseUnitNumber
    }
    COURSE_UNIT {
        number CourseUnitNumber
        char CourseUnitName
    }
    MENU_USER_PREFERENCE {
        char UserId
        number MenuUserNumber
    }
    MENU_CONTROL {
        char ControlKey
        number ControlNumber
    }
```

## 3. Entity Definitions

### 3.1 Credit Note Header (SPMCNH)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Credit note number | SPCNUM | Key of the note; the number entered/searched by the user |
| Store (school) code | SPCSTR | School that owns the note; used in the authority check and store display |
| Customer number | SPCCSM | Credited customer; resolved to a name for display |
| Status | SPCSTS | Note status; only 'C' may be re-printed |
| Re-print count | SPCRPT | Number of times the note has been (re-)printed; incremented on each confirmed re-print |
| Update date | SPCUDT | Date of the last update (set on re-print) |
| Update time | SPCUTI | Time of the last update (set on re-print) |
| Updated-by user number | SPCUID | Internal user number of the last update (set on re-print) |

### 3.2 Credit Note Line (SPMCND)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Credit note number | SPCNUM | Parent note (key part 1) |
| Line sequence | SPCNSQ | Sequence of the line within the note (key part 2); shown as Seq |
| Debit note number | SPCDNM | Debit note reversed by this line; key to the debit note line |
| Debit line sequence | SPCDNS | Debit line sequence; key to the debit note line |
| Invoice number | SPDINV | Invoice the original charge was raised on; key to invoice detail |
| Invoice sequence | SPDISQ | Invoice line sequence; key to invoice detail |
| Credit amount | SPCAMT | Credit amount for this line (shown with GST) |
| GST amount | SPCGST | GST on the credit amount |

### 3.3 Debit Note Line (SPMDND)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Debit note number | SPDNUM (key part 1) | Original debit note |
| Debit line sequence | (key part 2) | Line within the debit note |
| Invoice number | SPDINV | Invoice of the original charge |
| Invoice sequence | SPDISQ | Invoice line of the original charge |
| Student number | SPDSTN | Student the charge was for; resolved to a name |
| Line amount | SPDAMT | Original line amount (shown with GST) |
| GST amount | SPDGST | GST on the original line amount |
| Class number | SPDCLN | Class the charge was for; resolved to a course unit |

### 3.4 Invoice Detail (SPMIVD)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Invoice number | SIDINV (key part 1) | Invoice |
| Invoice sequence | (key part 2) | Invoice line |
| Item year-month | SIDYMN | Year-month of the invoiced item (shown as ItemYM) |

### 3.5 Customer (ARCUST)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Customer number | CSNUMB (key) | Customer credited by the note |
| Business name | CSBUSN | Used for display when present |
| Surname / first / middle name | CSLAST / CSFRST / CSMAID | Formatted into the display name when no business name exists |

### 3.6 Store Master (TBLSTR)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Store (school) code | STRNUM (key) | Store/school of the note |
| Store name | STRNAM | Displayed next to the store code |

### 3.7 Student Master (SSTMST)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Student number | SSNUMB (key) | Student of the original charge |
| Surname / first / middle name | SSLNAM / SSFNAM / SSONAM | Formatted into the student name shown in the line list |

### 3.8 Class Master (SGMCLS)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Class number | SCLNUM (key) | Class of the original charge |
| Course unit number | SGUNUM | Resolved to the course unit name |

### 3.9 Course Unit (SGMCCU)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Course unit number | SGUNUM (key) | Course unit of the class |
| Course unit name | SGUSNM | Displayed in the line list |

### 3.10 Menu User Preference (MENUPRF)

| Field (business) | Physical field | Meaning |
|---|---|---|
| User ID | (key) | Signed-in user |
| Menu user number | MENUSR | Internal user number carried into the authority check |

### 3.11 Menu Control (MENUCTL)

| Field (business) | Physical field | Meaning |
|---|---|---|
| Control key | (key = 1) | System control record |
| Control number | CTLCTR | Displayed in the top line of the screen |

## 4. Relationship Descriptions

- **STORE_MASTER -- CREDIT_NOTE_HEADER:** a store (school) issues many credit notes;
  the store code on the note drives the cross-school authority check and the store name
  display.
- **CREDIT_NOTE_HEADER -- CUSTOMER:** a note credits one customer; the customer number
  is resolved to a business or personal name for the header.
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_LINE:** a note has one or more lines, each
  carrying the debit note reference, the invoice reference and the credit amount with
  GST.
- **CREDIT_NOTE_LINE -- DEBIT_NOTE_LINE:** each credit line points to the original
  debit note line it reverses (debit note number + sequence); the debit line supplies
  the student, class, amount and GST for display.
- **DEBIT_NOTE_LINE -- STUDENT_MASTER:** the debit line's student number resolves to
  the student name shown in the list.
- **DEBIT_NOTE_LINE -- CLASS_MASTER -- COURSE_UNIT:** the debit line's class number
  resolves to the class, and the class's course unit resolves to the course unit name
  shown in the list.
- **CREDIT_NOTE_LINE / DEBIT_NOTE_LINE -- INVOICE_DETAIL:** the invoice number and
  sequence resolve to the item year-month shown in the list.
- **MENU_USER_PREFERENCE:** supplies the internal user number used in the SGM527
  cross-school authority check.
- **MENU_CONTROL:** supplies the control number displayed on the screen.

## 5. Key Design Notes

- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The module is read-only against every entity except CREDIT_NOTE_HEADER, where the
  re-print stamp (count, date, time, user) is written on a confirmed re-print of a
  status-'C' note.
- The Line Detail List is a derived, in-session subfile (display file SCRN2), not a
  stored entity.
- Several lookup relationships are best-effort: when the debit line, student, class,
  course unit or invoice detail cannot be found, the row is still displayed with the
  missing part blank.

## 6. Known Gaps and Migration Notes

- The credit note print program (SPM870CL) and the comment program (SPM874) are not
  staged; any entities they touch beyond the note are "Unable to determine from source
  code."
- The meaning of credit note status 'C' is not defined in this module's source.
- The internal user number derivation from MENU_USER_PREFERENCE is coded irregularly
  (both branches end at zero/default); the effective key used in the authority check
  may be zero.

## 7. Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 | diagrams/fig4_erd.jpg |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial business-view ERD from staged source (Business View v2) |

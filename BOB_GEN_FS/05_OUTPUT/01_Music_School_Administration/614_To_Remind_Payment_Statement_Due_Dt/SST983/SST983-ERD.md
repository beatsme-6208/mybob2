# To Remind Payment Statement Due Dt
## Entity Relationship Diagram (Business View)
> **Module:** To Remind Payment Statement Due Dt (SST983CL / SST983)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, MKTSTE, MKTSMT, SGMPTB, SGMACT, SPMPSTL3, SPMIVHL1, SSTMTM, SSTMSX, SSTMST, SSTHHYL1, *STHHD (retired), MENUCTL, OPTIONE, OPTIONS, WRKPAY, WRKLBL, WRKLBLL1, WRKFIL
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
| School Master | TBLSTR | School number | School existence and name |
| School Contact | MKTSTE | School + contact type | Type 'S' contacts for selection/auto-default; type 'D' contact for initial display |
| SMS Template | MKTSMT | Template number (35 fixed) | Message wording (shared with SST979) |
| Statement Generation Control | SGMPTB | Program ('SPM649') + month | Monthly statement generation day -- gates the run |
| Monthly Activity | SGMACT | Month (next month) | Activity amount, basis of the reminded amount (with GST) |
| School Payment Statement | SPMPSTL3 | School number | Statement rows -- basis of the student list (student, payment-by, account, statement type) |
| Student Invoice | SPMIVHL1 | Student number | Invoice existence -- O/S check |
| Student Class Master | SSTMTM | Student number | Class start/end dates and paid-up month -- O/S check |
| Student Master | SSTMSX | Student number | Student name for the message and list |
| Student Detail | SSTMST | Student number | Student phone, household number, birth date |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| Household Master | *STHHD | Household number | Not opened (F-spec commented out); replaced by SSTHHYL1 on 28/11/2022 |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 8220 / 7503 | Balance switch; age limit (under-age phone rule); GST code |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS balance value |
| Student Payment Flag | WRKPAY | Student number | Per-student in-session flag (O/S membership / deduplication) |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SCHOOL_MASTER ||--o{ SCHOOL_PAYMENT_STATEMENT : "statement rows for"
    SCHOOL_MASTER ||--o| STATEMENT_GENERATION_CONTROL : "gated by month"
    SCHOOL_PAYMENT_STATEMENT }o--|| STUDENT_MASTER : "covers student"
    STATEMENT_GENERATION_CONTROL }o--o| MONTHLY_ACTIVITY : "statement month"
    MONTHLY_ACTIVITY ||--o{ SMS_BATCH_TEXT : "amount inserted in"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_INVOICE }o--|| STUDENT_MASTER : "billed to"
    STUDENT_CLASS_MASTER }o--|| STUDENT_MASTER : "enrols"
    STUDENT_CLASS_MASTER }o--o{ SCHOOL_PAYMENT_STATEMENT : "statement basis"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    STUDENT_PAYMENT_FLAG ||--|| STUDENT_MASTER : "flags O/S for"
    STUDENT_PAYMENT_FLAG ||--o{ SMS_BATCH_LIST : "feeds"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"

    SCHOOL_MASTER {
        string SchoolName
        string SchoolNumber
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
    }
    STATEMENT_GENERATION_CONTROL {
        string ControlProgram
        string Month
        string GenerationDay
    }
    MONTHLY_ACTIVITY {
        string Month
        number ActivityAmount
    }
    SCHOOL_PAYMENT_STATEMENT {
        string SchoolNumber
        string StudentNumber
        string PaymentBy
        string Account
        string StatementType
    }
    STUDENT_INVOICE {
        string StudentNumber
    }
    STUDENT_CLASS_MASTER {
        string StudentNumber
        date ClassStartDate
        date ClassEndDate
        string ClassPaidUpMonth
    }
    STUDENT_MASTER {
        string StudentNumber
        string StudentName
    }
    STUDENT_DETAIL {
        string StudentNumber
        date BirthDate
        string StudentPhone
        string HouseholdNumber
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    STUDENT_PAYMENT_FLAG {
        string StudentNumber
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string SchoolNumber
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePrefix
        string MessageSuffix
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
    }
```

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| School name | Char | Displayed once a valid school is entered |

### 3.2 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| Contact type + school number | Char/Numeric | Key; 'S' = school SMS contact (selection/auto-default), 'D' = initial display default |
| Contact phone | Char | Appears in the SMS (mandatory before sending) |
| Contact name | Char | Sender name in the SMS (mandatory before sending) |

### 3.3 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | The module hardcodes 35, shared with SST979 (key) |
| Message text | Char | Split into parts (lead-in, middle, amount slot, tail, suffix) in the program |

### 3.4 Statement Generation Control (SGMPTB)

| Field | Type | Business meaning |
|---|---|---|
| Control program + month | Char/Numeric | Key; the program chains 'SPM649' (payment statement program) + current YYYYMM |
| Generation day | Numeric | Day of month the payment statement is generated; the run is blocked while it is after today |

### 3.5 Monthly Activity (SGMACT)

| Field | Type | Business meaning |
|---|---|---|
| Month (YYYYMM) | Numeric | Key; the module chains the next month |
| Activity amount | Numeric | Basis of the reminded amount; GST is applied before display |

### 3.6 School Payment Statement (SPMPSTL3)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | Statement rows for the selected school (key) |
| Student number | Numeric | Student on the statement |
| Payment-by field | Char | Must not be blank for the row to be considered |
| Account field | Char | Must be blank for the row to be considered |
| Statement type | Char | ADV, COV, DEP rows are excluded |

### 3.7 Student Invoice (SPMIVHL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key; a found invoice record marks the student as having O/S |

### 3.8 Student Class Master (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Class records per student (key) |
| Class start date | Date | Used in the O/S inclusion tests (on/before or on/after today) |
| Class end date | Date | Open (zero) end is treated as open-ended; closed (dated) end classes qualify only while the paid-up month is before the end month (31/12/2024 rule) |
| Class paid-up month | Numeric | Must be on/before the system month for inclusion; exact business semantics "Unable to determine from source code." |

### 3.9 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| Student name | Char | Shown on the list and inserted into the per-student message |

### 3.10 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Student (key) |
| Birth date | Date | Age calculation (SST509); drives the under-age household-number rule (BR-012) |
| Student phone | Char | Must start with +65 to be usable (prefix stripped before use) |
| Household number | Char | Links to household phones |

### 3.11 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household number | Char | Household (key) |
| Household phone | Char | Must start with +65 to be usable (prefix stripped before use) |
| Relationship | Char | F = Father, M = Mother, G = Guardian (labelled in the list) |

### 3.12 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | If the record exists, the SMS balance is treated as zero |
| Option 8220 (OPTIONS) | Char | Age limit -- read at start-up and applied: a student below the limit is reminded via the household number (BR-012) |
| Option 7503 (OPTIONS) | Char | GST code used for the rate lookup for the reminded amount |

### 3.13 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Control value | Numeric | Value used as the SMS balance count when system option 0183 is absent |

### 3.14 Student Payment Flag (WRKPAY)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Per-student flag written while the list is built; deduplicates the walk and records session O/S membership |

### 3.15 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Per-student record (key) |
| Student name | Char | Student name |
| Phone used | Char | Mobile number used for this student |
| School number | Numeric | School of the run |

### 3.16 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Char | Per-student key |
| Message prefix | Char | Per-student text (template lead-in, student name part, middle part, amount part, tail) |
| Message suffix | Char | Trailing part with the contact name and phone number |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's contact records of type 'S' are the
  candidates for the sender name/number in the SMS; a type 'D' record (if present)
  provides the initial display at start-up.
- **SCHOOL_MASTER -- SCHOOL_PAYMENT_STATEMENT:** the selected school's statement rows
  (student, payment-by, account, statement type) are the basis of the student list.
- **SCHOOL_MASTER -- STATEMENT_GENERATION_CONTROL:** the monthly control record for the
  payment statement program ('SPM649') and the current month gates the whole run via
  its generation day.
- **STATEMENT_GENERATION_CONTROL -- MONTHLY_ACTIVITY:** the statement month drives the
  next-month activity lookup that supplies the reminded amount.
- **SCHOOL_PAYMENT_STATEMENT -- STUDENT_MASTER:** each statement row references a
  student master record.
- **STUDENT_INVOICE / STUDENT_CLASS_MASTER -- STUDENT_MASTER:** both are walked per
  student to decide whether the student still has O/S (invoice found, or a qualifying
  class start/end/paid-up-month combination).
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** a student detail record carries a household
  number; the household phone file holds one or more numbers with a relationship type;
  the first valid one is used as the fallback message number.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 35 supplies the fixed wording of every
  per-student message; the next-month activity amount (with GST) and the school contact
  name/number are inserted.
- **STUDENT_PAYMENT_FLAG -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** the in-session flag
  file drives the list build; on acceptance each selected student produces one batch
  detail record and one message text record, paired by student number; the controller
  passes both work files to the SMS sender.
- **SYSTEM_CONTROL -- SMS_BATCH_LIST:** the menu control value (zeroed when option
  0183 exists) is the SMS balance the batch must fit.

## 5. Key Design Notes

- The module is read-only against all master files; the only writes are the session
  work files (student payment flag, batch list, batch text) that carry the accepted
  batch to the SMS sender.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD) on
  28/11/2022; the old file is no longer opened (its F-spec is commented out) and its
  direct read is commented out.
- The student list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The age limit option (8220) and its dependent rule (under-age student forces the
  household number) are active in the staged source (BR-012).
- The per-student message splits into a prefix (per student, in WRKFIL) and a shared
  suffix (contact details); the sender program is expected to recombine them.

## 6. Known Gaps and Migration Notes

- The SMS sender program SST895 and its target files are not staged; the destination of
  the work files after acceptance is "Unable to determine from source code."
- The business meaning of the SPMPSTL3 row filter fields (payment-by, account,
  statement type values ADV/COV/DEP) and of the student class "paid-up month" field is
  "Unable to determine from source code." beyond the conditions applied here.
- Files *STHHD (retired), and the internal layouts of WRKPAY/WRKLBL/WRKFIL beyond the
  fields referenced in the staged RPG, are not fully documented.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST983CL.CLP, SST983.RPG, SST983FM.DSPF |

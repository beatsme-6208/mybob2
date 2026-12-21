# To Inform GIRO Deduction Fail
## Entity Relationship Diagram (Business View)
> **Module:** To Inform GIRO Deduction Fail (SST955CL / SST955)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMGOH, SPMGOHL2, SPMGSU, SPMGSWL1, SPMGODL3, SPMIVD, SSTMSX, SSTMST, SSTMTM, SSTHHYL1, MKTSMT, MKTSTE, TBLSTR, SGMACT, INVDAT, MENUCTL, OPTIONE, OPTIONS, WRKLBL, WRKLBLL1, WRKFIL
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
| GIRO Submission Header | SPMGOH (lookup SPMGOHL2) | Submission key (bank submission date used for the latest) | Latest bank GIRO submission drives the run; provides bank deduction (value) date |
| GIRO Submission Detail | SPMGSU | Submission date + student | Per-student rows of the submission; source of the list |
| GIRO Submission Waiting List | SPMGSWL1 | Submission key + student | Match target for the "I - GIRO Submitted" mark (SPM929) |
| Outstanding Detail | SPMGODL3 | Submission detail key | An outstanding must exist for a student to be listed |
| Invoice Detail | SPMIVD | Invoice detail key | Must have status 'A' (active) for the student to be listed |
| Student Master | SSTMSX | Student number | Student name shown and inserted into the message |
| Student Detail | SSTMST | Student number | Student phone, household number, birth date (age for the under-age household route) |
| Student Class Schedule | SSTMTM | Student + class + start date | Class start/end dates shown on the list |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (24 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| School Master | TBLSTR | School number | School existence and school name |
| School Annual Master | SGMACT | School + system year | School GIRO administration charge amount |
| Invoice Date Control | INVDAT | Control key | GST query date and century |
| Menu Control | MENUCTL | Control key 1 | SMS balance value and default GST code |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 7503 / 8220 | Balance switch; GST code; household age limit |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_ANNUAL_MASTER : "charge per year"
    SCHOOL_MASTER ||--o{ GIRO_SUBMISSION_DETAIL : "students submitted"
    GIRO_SUBMISSION_HEADER ||--o{ GIRO_SUBMISSION_DETAIL : "contains"
    GIRO_SUBMISSION_DETAIL ||--o| OUTSTANDING_DETAIL : "has outstanding"
    OUTSTANDING_DETAIL }o--|| INVOICE_DETAIL : "against invoice"
    GIRO_SUBMISSION_DETAIL ||--o{ GIRO_SUBMISSION_WAITING : "waiting to be submitted"
    GIRO_SUBMISSION_DETAIL }o--|| STUDENT_MASTER : "for student"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_SCHEDULE : "scheduled in"
    STUDENT_CLASS_SCHEDULE }o--|| SCHOOL_MASTER : "at school"
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    GIRO_SUBMISSION_HEADER ||--o{ SMS_BATCH_LIST : "deduction date of"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"
    SCHOOL_ANNUAL_MASTER ||--o{ SMS_BATCH_TEXT : "charge in message"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    SCHOOL_ANNUAL_MASTER {
        string SchoolNumber
        string SystemYear
        string GiroAdminCharge
    }
    GIRO_SUBMISSION_HEADER {
        date BankSubmissionDate
        date BankValueDate
    }
    GIRO_SUBMISSION_DETAIL {
        date SubmissionDate
        string SchoolNumber
        string StudentNumber
        string ClassNumber
        date ScheduleDate
        string SubmissionStatus
    }
    GIRO_SUBMISSION_WAITING {
        date SubmissionDate
        date BankSubmissionDate
        string StudentNumber
        string ClassNumber
        date ClassStartDate
    }
    OUTSTANDING_DETAIL {
        date SubmissionDate
        string StudentNumber
        string ClassNumber
    }
    INVOICE_DETAIL {
        string InvoiceDetailKey
        string Status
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
    STUDENT_CLASS_SCHEDULE {
        string StudentNumber
        string ClassNumber
        date ClassStartDate
        date ClassEndDate
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string SchoolNumber
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePart1
        string MessagePart2
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
        string GstCode
    }
```

## 3. Entity Definitions

### 3.1 GIRO Submission Header (SPMGOH, lookup SPMGOHL2)

| Field | Type | Business meaning |
|---|---|---|
| Bank submission date | Date | The latest record (highest date) drives the run (key for the lookup used) |
| SGSVDT | Date | Bank value date -- displayed as the "Bank Deduction Date"; its month name and year are inserted into the message |
| Submission date | Date | Links to the submission detail rows |

### 3.2 GIRO Submission Detail (SPMGSU)

| Field | Type | Business meaning |
|---|---|---|
| Submission date | Date | Links to the header (key with the other fields) |
| School number | Numeric | Only rows for the selected school are listed |
| Student number | Numeric | Student of the submission |
| Class number | Numeric | Class of the submission |
| Schedule date | Date | Schedule date of the submission |
| SSTXSC (status) | Char 1 | Submission status; only '1' rows are listed |

### 3.3 GIRO Submission Waiting List (SPMGSWL1)

| Field | Type | Business meaning |
|---|---|---|
| Submission date | Date | Match field for the "I" mark |
| Bank submission date | Date | Match field for the "I" mark |
| Student number | Numeric | Match field for the "I" mark |
| Class number | Numeric | Match field for the "I" mark |
| Class start date | Date | Match field for the "I" mark (then program SPM929 is called) |

### 3.4 Outstanding Detail (SPMGODL3)

| Field | Type | Business meaning |
|---|---|---|
| Submission date | Date | Match field for the outstanding check |
| Start date / student / class | Char/Numeric | Match fields for the outstanding check |
| Schedule date | Date | Match field for the outstanding check |

### 3.5 Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice detail key | Char | The invoice line referenced by the outstanding (key) |
| Status | Char 1 | Must be 'A' (active) for the student to be listed |

### 3.6 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name shown on the list and inserted into the message |

### 3.7 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (age calculation per the 18/12/2024 change, active) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable) |
| SSHHDN | Char | Household number (links to household phones) |

### 3.8 Student Class Schedule (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student + class + start date | Numeric/Date | Schedule rows for a student and class (key) |
| SSSCSD | Date | Class start date shown on the list (day/month/year) |
| Class end date | Date | Chained to the start-date row; shown on the list (day/month/year) |

### 3.9 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

### 3.10 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 24 (key) |
| SMTTXT | Char | Message text (split into two parts in the program; school contact name and phone placeholders in part 2) |

### 3.11 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Contact type | Char | 'S' = school SMS contact (the auto-default counts these) |
| Contact phone | Char | Contact phone number (appears in the SMS; mandatory) |
| Contact name | Char | Contact/store name (appears in the SMS; mandatory) |

### 3.12 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key); must exist |
| TSNAM | Char | School name displayed once found |
| School phone | Char | Fallback school phone carried into the message |

### 3.13 School Annual Master (SGMACT)

| Field | Type | Business meaning |
|---|---|---|
| School + system year | Numeric/Char | Annual charge record (key by the current system year) |
| SACACA | Numeric | School GIRO administration charge amount (GST applied before use) |

### 3.14 Invoice Date Control (INVDAT)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Invoice date control record (key) |
| Query date / century | Date/Char | Used with the GST code for the GST rate lookup (GETGST) |

### 3.15 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLQNV | Numeric | Value used as the SMS balance count when system option 0183 is absent |
| Alphabetic value | Char | Default GST code when system option 7503 is absent |

### 3.16 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | If the record exists, the SMS balance is treated as zero |
| Option 7503 (OPTIONS) | Char | GST code for the administration charge |
| Option 8220 (OPTIONS) | Char | Household age limit (active; under-age students are texted via parent/guardian) |

### 3.17 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | One record per selected student (key) |
| Student name | Char | Student name |
| Phone used | Char | Phone number used for this student |
| School number | Numeric | The selected school |

### 3.18 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message part 1 (template part 1 with student name, month, year and admin charge inserted) |
| WFDAF2 | Char | Message part 2 (template part 2 with school contact name and phone inserted) |

## 4. Relationship Descriptions

- **GIRO_SUBMISSION_HEADER -- GIRO_SUBMISSION_DETAIL:** the header with the latest
  bank submission date defines the run; its detail rows (matched by submission date)
  are the raw list before filtering.
- **GIRO_SUBMISSION_DETAIL -- OUTSTANDING_DETAIL -- INVOICE_DETAIL:** a detail row is
  listed only if a matching outstanding exists and the referenced invoice detail is
  active ('A').
- **GIRO_SUBMISSION_DETAIL -- GIRO_SUBMISSION_WAITING:** the waiting list holds
  submission rows not yet marked GIRO submitted; the "I" mark matches here (by
  submission date, bank submission date, student, class and class start date) before
  SPM929 is called.
- **GIRO_SUBMISSION_DETAIL -- STUDENT_MASTER -- STUDENT_DETAIL:** each listed row
  references the student master (name) and the student detail (phone, household).
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** the household number on the student detail
  links to household phone rows; the first row with a valid '+65' number is used as
  the fallback message number, labelled by relationship.
- **STUDENT_CLASS_SCHEDULE -- SCHOOL_MASTER:** the class schedule row (by student,
  class and start date) supplies the class start/end dates shown on the list.
- **SCHOOL_MASTER -- SCHOOL_ANNUAL_MASTER:** the annual master carries the GIRO
  administration charge per system year, inserted into the message.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS; a unique one is auto-filled.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 24 supplies the fixed wording of every
  per-student message (split into two parts).
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each
  selected student produces one batch detail record and one message text record,
  paired by student number; the controller passes both work files to the SMS sender
  (SST895).

## 5. Key Design Notes

- The module is read-only against all master and GIRO files; the only writes are the
  two work files (batch list and batch text) that carry the accepted batch to the SMS
  sender, plus the status updates performed through programs SPM929 (mark "I") and
  SPM938 (mark "S").
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD) on
  07/12/2022; the old file is retired in this module.
- The student list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The age limit option (8220) and its dependent rule (under-age student is sent to
  the parent/guardian number) are ACTIVE in the staged source (byte-verified,
  18/12/2024 change); the household fallback also applies to every student without a
  usable own number.

## 6. Known Gaps and Migration Notes

- The SMS sender program SST895 and the files it writes are not staged; the
  destination of the work files after acceptance is "Unable to determine from source
  code."
- The internal layouts of SPMGSWL1, SPMGODL3 and SPMIVD beyond the fields referenced
  by the calls in this module are not documented in the staged source.
- Files *STHHD (retired) and OPTIONE/OPTIONS details beyond the keys used are not
  fully documented in the staged source.
- The internal layouts of WRKLBL/WRKFIL beyond the fields written by this module are
  not fully documented in the staged source.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST955CL.CLP, SST955.RPG, SST955FM.DSPF |
| 2.0r | December 2026 | Age-limit rule corrected: byte-verified ACTIVE in the staged source (sequence-area change markers are not comment markers; only column 7 decides) |
| 2.0s | December 2026 | Audit: all col-7 comment claims re-verified against staged source (all genuine); *STHHD retirement date corrected to 07/12/2022 per source change note 071222 |

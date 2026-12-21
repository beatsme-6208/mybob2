# To Remind O/S Payment
## Entity Relationship Diagram (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S613 | Primary Program: SST900 | Controller: SST900CL

---

## About This Document

Business-view entity model for the **To Remind O/S Payment** module, derived strictly
from the staged source (SST900CL.CLP, SST900.RPG, SST900FM.DSPF). Entity names are
UPPER_SNAKE business terms; physical file names are shown in the overview table and
definitions only, per the Business View v2 standard.

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School number | School name; school must exist (BR-006) |
| Student Master | SSTMSX | Student number | Student must exist; name shown (BR-005) |
| Student Detail | SSTMST | Student number | Birth date, own mobile, household number (BR-013) |
| Household Phone | SSTHHYL1 | Household number | Parent/guardian fallback recipient numbers |
| Outstanding Invoice | SPMIVHL2 | Student number (+ type) | Student's O/S invoices; status, balance, GST, school (BR-008 to BR-011) |
| Outstanding Invoice Detail | SPMIVD | Invoice number | Line amounts for the review list (BR-016) |
| Class Master | SGMCLM | Class number | Class to course unit for the review list |
| Course Unit | SGMCCU | Course unit code | Course unit name shown on the review list |
| Fee Type Table | TBLFLD | Type code + field | Item type descriptions on the review list |
| SMS Template | MKTSMT | Template number (17 fixed) | Message wording (BR-004, BR-014) |
| School Contact | MKTSTE | School number | Sender contact phone and name (BR-012) |
| Menu Control | MENUCTL | Control key 1 | Control record opened at start-up |
| System Option | OPTIONE / OPTIONS | Option key 0183 / 8220 | SMS balance switch; household age limit |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | One batch record written on acceptance |
| SMS Batch Text | WRKFIL | Student number | One message text record written on acceptance |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ OUTSTANDING_INVOICE : "invoices at"
    STUDENT_MASTER ||--o{ OUTSTANDING_INVOICE : "owes"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    OUTSTANDING_INVOICE ||--o{ OUTSTANDING_INVOICE_DETAIL : "has lines"
    OUTSTANDING_INVOICE_DETAIL }o--o| FEE_TYPE_TABLE : "item type from"
    OUTSTANDING_INVOICE }o--o| CLASS_MASTER : "class of"
    CLASS_MASTER ||--o| COURSE_UNIT : "belongs to"
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o| SMS_BATCH_LIST : "receives"
    STUDENT_DETAIL ||--o| SMS_BATCH_LIST : "phone resolved from"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_OPTION ||--o{ SMS_BATCH_LIST : "gates the send"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    STUDENT_MASTER {
        string StudentNumber
        string StudentName
    }
    STUDENT_DETAIL {
        string StudentNumber
        date BirthDate
        string StudentMobile
        string HouseholdNumber
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    OUTSTANDING_INVOICE {
        string StudentNumber
        string SchoolNumber
        string InvoiceStatus
        decimal Balance
        decimal GST
        date IssueDate
        date PaymentDueDate
        string InvoiceType
        string ClassNumber
    }
    OUTSTANDING_INVOICE_DETAIL {
        string InvoiceNumber
        string ItemStatus
        string ItemType
        string BillingMonth
        decimal LineBalance
        decimal LineGST
        integer Quantity
    }
    CLASS_MASTER {
        string ClassNumber
        string CourseUnitNumber
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    FEE_TYPE_TABLE {
        string TypeCode
        string TypeDescription
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
        string Status
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SYSTEM_OPTION {
        string OptionKey
        string OptionValue
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string RecipientMobile
        string SchoolNumber
        time AcceptTime
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePart1
        string MessagePart2
    }
```

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric 3 | School (key); the entered school must exist here |
| School name | Char 30 | Shown on screen; cleared when the school is changed |

### 3.2 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric 8 | Student (key); must resolve for the run to proceed |
| Student name | Char 44 | Shown on screen and stored on the batch record |

### 3.3 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric 8 | Student (key) |
| Birth date | Date | Age calculation (SST509) for the age-limit routing |
| Student mobile | Char | Student's own mobile; must start with +, +65 stripped, CHKMBL valid |
| Household number | Char | Links to the household phone records |

### 3.4 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household number | Char | Household (key) |
| Household phone | Char | Must start with +; +65 stripped; CHKMBL valid to be usable |
| Relationship | Char | F = Father, M = Mother, G = Guardian (labels the recipient) |

Note: the retired household file *STHHD is still opened by the file specification but
is not read in active code (superseded by this file on 28/11/2022).

### 3.5 Outstanding Invoice (SPMIVHL2)

| Field | Type | Business meaning |
|---|---|---|
| Student number (+ student type) | Numeric / Char | Scan key for the student's invoices (type fixed to '1') |
| School number | Numeric 3 | Invoice school; must match the entered school and be user-authorised |
| Invoice status | Char | 'A' = active (summed into the message amount); 'W' = pending for payment (blocks the send); 'W' rows also appear in the review list |
| Balance / GST | Numeric | Summed per status into the outstanding and pending totals |
| Issue date | Date | Shown on the review list (DMY) |
| Payment due date | Date | Shown on the review list (DMY) |
| Invoice type | Char | Shown on the review list |
| Class number | Numeric | Looked up in the class master for the course unit name |

### 3.6 Outstanding Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number | Numeric | Links to the invoice header (key) |
| Item balance / GST | Numeric | Line amount components |
| Quantity | Numeric | Multiplies the line amount (balance + GST) x quantity |
| Item status / type | Char | Shown on the list; type description from the fee type table when the type is not 'C' |
| Billing month | Numeric 6 | Shown on the list |

Only lines with a balance greater than zero are listed; their amounts accumulate into
the displayed total outstanding.

### 3.7 Class Master (SGMCLM)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Invoice class (key) |
| Course unit number | Numeric | Resolves to the course unit name on the list |

### 3.8 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course unit code | Char | Unit (key) |
| Course unit name | Char 8 | Shown in the "Unit" column of the review list |

### 3.9 Fee Type Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| Type code ('SPGTYP' + item type) | Char 6 | Key used to look up the description |
| Type description | Char | Shown in the "Item" column of the review list |

### 3.10 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | The module hardcodes 17 (key) |
| Message text | Char 252 | Split into fixed segments: opening (chars 1-5), middle (chars 50-153), amount slot (chars 154-160, holds the formatted amount), closing (chars 161-248); long-form view chars 1-77 supply the contact introduction, and chars 79-86 / 88-95 are overwritten with the contact name and phone |
| Status | Char | Must be 'A' (active) to send |

### 3.11 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Contact type | Char | 'S' = school SMS contact |
| Contact phone | Char 20 | Appears in the message; required |
| Contact name | Char 8 | Appears in the message; required; auto-defaulted when the school has one 'S' contact |

### 3.12 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record chained at start-up (value used by other modules; the SMS balance comes from the system option when present, else zero) |

### 3.13 System Option (OPTIONE / OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char key | If present, its value is the SMS balance count; if absent the balance is zero and no send is possible |
| Option 8220 (OPTIONS) | Char key | If present, its value is the household age limit; if absent the limit is zero |

### 3.14 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Batch record key (one record per run) |
| Student name | Char | Student named on the record |
| Recipient mobile | Char 10 | The mobile number the SMS will be sent to |
| School number | Numeric 3 | The validated school |
| Accept time | Time | Time captured at acceptance |

### 3.15 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Student number key | Char | Message record key (one record per run) |
| Message part 1 | Char 256 | Opening template + student name (first character) + middle template + formatted amount + closing template |
| Message part 2 | Char 203 | Contact introduction + contact name + contact number |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- OUTSTANDING_INVOICE:** a school holds many outstanding invoices;
  the invoice's school must equal the school entered by the user, and the user must be
  authorised for it.
- **STUDENT_MASTER -- OUTSTANDING_INVOICE:** a student can have many outstanding
  invoices; the module scans all of them by student number (and student type '1').
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** the student detail carries a household number;
  the household phone file holds the parent/guardian numbers walked in sequence when the
  student's own number cannot be used or the age limit routes the student to the
  household.
- **OUTSTANDING_INVOICE -- OUTSTANDING_INVOICE_DETAIL:** each invoice has detail lines;
  positive-balance lines are listed and summed into the displayed total.
- **OUTSTANDING_INVOICE -- CLASS_MASTER -- COURSE_UNIT:** the invoice's class number
  resolves to a course unit, whose name is shown on the review list.
- **OUTSTANDING_INVOICE_DETAIL -- FEE_TYPE_TABLE:** non-'C' item types are translated to
  a description for the review list.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** the school's 'S'-type contacts are the candidates
  for the sender name/number in the message.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 17 supplies the fixed wording of the
  message (both parts).
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, one batch
  record and one message text record are written, paired by student number, and handed
  to the SMS sender by the controller.
- **SYSTEM_OPTION -- SMS_BATCH_LIST:** option 0183 gates the send (balance), option
  8220 drives the age-limit recipient routing.

## 5. Key Design Notes

- The module is read-only against all master files; the only writes are the two session
  work files (batch list and batch text) that carry the accepted message to the SMS
  sender.
- One run produces at most one recipient and one message (per-student scope), unlike
  the class-broadcast sibling modules.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone file (SSTHHYL1) replaced the older household file (*STHHD) on
  28/11/2022; *STHHD remains in the open list but is never read.
- The review list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The outstanding invoice entity serves two roles: the status-'A' rows determine the
  amount quoted in the SMS, while the status-'W' rows are a hard block on sending.

## 6. Known Gaps and Migration Notes

- Physical file definitions for the master files are not staged in this folder; layouts
  are documented only where fields are referenced in the staged RPG.
- The work files WRKLBL/WRKFIL have no staged DDS; their field list is documented from
  the write statements in SST900.RPG.
- The retired *STHHD file specification should be removed during modernisation.
- The template segment layout (character positions inside the 252-char template text)
  is an implementation detail carried over from a 06/12/2024 rework; migrating to a
  placeholder-based template would remove this fragility.

## Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 | diagrams/fig4_erd.jpg |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

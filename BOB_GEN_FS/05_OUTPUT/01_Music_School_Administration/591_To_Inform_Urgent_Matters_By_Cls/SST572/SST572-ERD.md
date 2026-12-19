# To Inform Urgent Matters - By Cls
## Entity Relationship Diagram (Business View)

> **Module:** To Inform Urgent Matters - By Cls (SST572)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MKTSMT, MKTSTE, TBLSTR, SGMCLS, SGMCLJ, SSTMTML2, SSTMST,
> SSTHHYL1, OPTIONE, WRKLBL, WRKFIL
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

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School | TBLSTR | store number | Validity and name of the class school |
| Class | SGMCLS (+ SGMCLJ, SGMCCU) | class number | The single class targeted by the run |
| Student Class Enrolment | SSTMTML2 | class, student | Eligible-student source (dates, phone) |
| Student | SSTMST / SSTMSX | student number | Name, own mobile phone |
| Household Phone | SSTHHYL1 | household number | Fallback mobile with F/M/G type |
| Store SMS Contact | MKTSTE | store number, phone | Contact phone/name shown in the SMS |
| SMS Message Template | MKTSMT | template number | Fixed template #33 text |
| SMS Balance | OPTIONE | user, option 0183 | Balance gate for sending |
| Staged Student List | WRKLBL (L1) | run member | Per-run selected students (write) |
| Staged Message File | WRKFIL | run member, student | Per-run per-student message (write) |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    SCHOOL ||--o{ CLASS : "hosts"
    CLASS ||--o{ STUDENT_CLASS_ENROLMENT : "has enrolments"
    STUDENT ||--o{ STUDENT_CLASS_ENROLMENT : "enrolled in"
    STUDENT ||--o{ HOUSEHOLD_PHONE : "member of household"
    SCHOOL ||--o{ STORE_SMS_CONTACT : "contacted by"
    STORE_SMS_CONTACT ||--o{ STAGED_MESSAGE : "quoted in"
    SMS_MESSAGE_TEMPLATE ||--o{ STAGED_MESSAGE : "provides fixed text"
    STUDENT_CLASS_ENROLMENT ||--o{ STAGED_STUDENT_LIST : "selected into"
    STAGED_STUDENT_LIST ||--|| STAGED_MESSAGE : "one message each"
```

---

## 3. Entity Definitions

### School (TBLSTR)
| Field | Type | Description |
|---|---|---|
| Store number | numeric(3) | School key; chained to validate the class school |
| School name | alpha(30) | Displayed next to the school number |

### Class (SGMCLS)
| Field | Type | Description |
|---|---|---|
| Class number | alpha(8) | Target class entered on the class screen |
| School number | numeric(3) | Class school, compared with default school for authority check |

Class schedule (SGMCLJ/SGMCLJL1) and class-unit (SGMCCU) supply teacher and
meeting-time details written to the staged list.

### Student Class Enrolment (SSTMTML2)
| Field | Type | Description |
|---|---|---|
| Class number | alpha(8) | Key (first part) |
| Student number | numeric(8) | Key (second part) |
| Course start date | date(8) | Used for eligibility (finished-course skip) |
| Course end date | date(8) | Used for eligibility (expired-course skip) |
| Student phone | alpha(20) | Student own mobile (SSPAGR) |

### Student (SSTMST / SSTMSX)
| Field | Type | Description |
|---|---|---|
| Student number | numeric(8) | Key |
| Student name | alpha(40) | Shown in the list |
| Mobile phone | alpha(20) | '+65' prefix + CHKMBL validated |
| Household number | alpha(10) | Link to household phones (fallback) |

### Household Phone (SSTHHYL1)
| Field | Type | Description |
|---|---|---|
| Household number | alpha(10) | Key |
| Phone | alpha(20) | Fallback mobile, '+65' + CHKMBL validated |
| Type | alpha(1) | F = Father, M = Mother, G = Guardian |

### Store SMS Contact (MKTSTE)
| Field | Type | Description |
|---|---|---|
| Store number | numeric(3) | Key (first part) |
| Phone | alpha(20) | Key (second part); SMS contact number |
| Name | alpha(8) | "Name appeared in SMS" |
| Type | alpha(1) | 'S' = SMS contact (filtered) |

### SMS Message Template (MKTSMT)
| Field | Type | Description |
|---|---|---|
| Template number | numeric | Key; #33 hard-coded for this module |
| Template text | alpha | Split into MSG01 / MSG02 / MSG03 |
| Status | alpha(1) | 'A' = active (required) |

### SMS Balance (OPTIONE)
| Field | Type | Description |
|---|---|---|
| User number | numeric(5) | Internal user number from SGM580 |
| Option 0183 | numeric(10,3) | Remaining SMS balance for the user |

### Staged Student List (WRKLBL)
Per-run member. One row per selected student: student, name, phone, class,
school, teacher, meeting times.

### Staged Message File (WRKFIL)
Per-run member keyed by student. Message part 1 = full SMS text; message part
2 = contact block (contact phone + contact name).

---

## 4. Relationship Descriptions

- **School hosts Class:** one school owns many classes; the run targets exactly
  one class, and its school drives the authority check and contact resolution.
- **Class has enrolments:** SSTMTML2 rows under the class number are the
  candidate set; date filters remove finished courses.
- **Student enrolled in Class:** each enrolment row references one student
  master record for name, phone and household.
- **Student member of Household:** when the student's own phone is unusable,
  the household phone list is scanned for the first valid '+65' number; the
  household type (F/M/G) sets the phone-source code.
- **School contacted by Store SMS Contact:** MKTSTE type 'S' rows; exactly one
  row is required for automatic resolution, otherwise the user picks via the
  SST862 popup.
- **Template provides fixed text:** template #33 text is prepended to the user
  entered text and written to every staged message row.
- **Enrolment selected into Staged Student List:** rows marked 'X' are copied
  to WRKLBL on accept.
- **One message each:** every staged student row has exactly one WRKFIL message
  row for the sending program.

---

## 5. Key Design Notes

- The write side is deliberately ephemeral: WRKLBL/WRKLBLL1/WRKFIL use
  per-run members allocated by MBRGET and zapped after the send hand-off, so
  the module leaves no permanent audit trail of its own.
- Phone resolution is a two-level cascade (student own, then household) with a
  Singapore mobile rule ('+65' prefix, CHKMBL check); the source code of CHKMBL
  is not staged.
- Household phone reading follows amendment 15122 (SSTHHYL1); the older
  *STHHD household file reference is commented out.
- The age-limit filter (OPTIONS 8220) exists only as commented-out code
  (16074C) and is not part of current behaviour.

---

## 6. Known Gaps and Migration Notes

- SST951, SST862, SGM601, SGM602, CHKMBL, SST509 definitions are not staged;
  their internal structure is "Unable to determine from source code."
- WRKLBL/WRKLBLL1/WRKFIL physical definitions are not staged; field layout is
  inferred from the write statements in SST572.RPG.
- The household linkage field name (student to household number) is inferred
  from the SETLL key usage in the GETHHY subroutine.
- Template #33 content is runtime data in MKTSMT and not recoverable from
  source.

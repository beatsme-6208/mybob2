# Exam Result Update
## Entity Relationship Diagram (Business View)
> **Module:** Exam Result Update (S479; SXM554CL / SXM554) -- copy+adapt of the S439 set
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMEAP, SXMSDH, SXMSDD, SXMECA, SGMEXM, SXMENR, SSTMST, SXMCAN, TCMST, SXMTCH, GMGRD, SGMBSE, SPMPYHL3, TBLSTR, TBLSTX, SCHUALL1, SCHPAL, SCHUAL, MENUCTL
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
| Exam Application | SXMEAP | Application number | Entry point; status and payment gate |
| Exam Schedule Header | SXMSDH | Schedule batch number | Batch validation; the only record this module updates (auto-completion) |
| Exam Schedule Detail | SXMSDD (logical SXMSDDL1) | Batch + sequence (+ application) | Browse list of candidates; delegated to SXM557 for the actual update |
| Exam Category | SXMECA | Exam category number | "Take all subjects" gate for batch updates |
| Examination Master | SGMEXM | Exam code | Exam name and centre resolution |
| Examiner | SXMENR | Examiner number | Examiner 1 display (type teacher / non-teacher) |
| Student Master | SSTMST | Student number | Name for type '1' candidates |
| Non-Student Candidate | SXMCAN | Candidate number | Name for type '0' candidates |
| Teacher Master / Examiner Master | TCMST / SXMTCH | Teacher / examiner number | Examiner name resolution |
| Grade | GMGRD | Grade code | Grade name on the browse row |
| Institution Basic | SGMBSE | Instance + base + category | Instrument/institution name on the browse row |
| Payment History | SPMPYHL3 | Receipt + term/number | YMS payment gate |
| School Tables | TBLSTR, TBLSTX | School / school ext | School name; YMS flag |
| Authority Files | SCHUALL1, SCHPAL, SCHUAL | User / program | Special-authority derivation; disabled centre check |
| Menu Control | MENUCTL | Control record | Screen header/footer |

## 2. ERD Diagrams

### Figure 4 -- Exam Result Update (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION ||--o{ EXAM_SCHEDULE_DETAIL : "scheduled in"
    EXAM_SCHEDULE_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "groups"
    EXAM_CATEGORY ||--o{ EXAM_APPLICATION : "classifies"
    EXAMINATION_MASTER ||--o{ EXAM_SCHEDULE_HEADER : "held at centre"
    EXAM_SCHEDULE_DETAIL }o--|| CANDIDATE_RECORD : "belongs to"
    CANDIDATE_RECORD ||--o{ PAYMENT_RECEIPT : "pays for"
    EXAM_SCHEDULE_HEADER {
        string ScheduleBatchNumber "batch key, updated to completed"
        string HeaderStatus "S scheduled, C completed, V void"
        date UpdateDate "set on auto-completion"
        time UpdateTime "set on auto-completion"
        string UpdatedByUser "set on auto-completion"
        string School "centre school"
        date ExamDate "must not be in future"
    }
    EXAM_SCHEDULE_DETAIL {
        string ScheduleBatchNumber "batch key"
        string DetailSequence "row key"
        string ApplicationNumber "link to application"
        string CandidateNumber "candidate id"
        string DetailStatus "S, C or V skipped"
        string GradeCode "resolved to grade name"
    }
    EXAM_APPLICATION {
        string ApplicationNumber "entry key"
        string ApplicationStatus "S or C gate"
        string ExamCategoryNumber "category link"
        string PaymentReceipt "YMS payment gate"
        string ExamType "1 student, 0 non-student"
        string CandidateNumber "candidate id"
    }
    EXAM_CATEGORY {
        string CategoryNumber "key"
        string TakeAllSubjectsFlag "must be Y for batch updates"
    }
    EXAMINATION_MASTER {
        string ExamCode "key"
        string ExamName "shown"
        string ExamCentre "shown"
    }
    CANDIDATE_RECORD {
        string CandidateNumber "key"
        string CandidateType "1 student, 0 non-student"
        string NameParts "joined for display"
    }
    PAYMENT_RECEIPT {
        string ReceiptNumber "YMS gate"
        string PaymentStatus "must be payable"
    }
```

## 3. Entity Definitions

### 3.1 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| Application number | Numeric (8) | Entry key; must exist (error 01) |
| Application status | Char | 'S' scheduled / 'C' completed gate; 'C' needs special authority |
| Exam school | Numeric | School for authority/name resolution |
| Exam type | Char | '1' student, '0' non-student candidate |
| Candidate number | Numeric | Joined to student or candidate master for the name |
| Exam category number | Numeric | Link to the category "take all subjects" gate |
| Payment receipt | Char/numeric | YMS payment-receipt gate key |

### 3.2 Exam Schedule Header (SXMSDH)

| Field | Type | Business meaning |
|---|---|---|
| Schedule batch number | Numeric | Key; validated on the batch route |
| Header status | Char | 'V' rejected (error 10); non-'S' needs special authority (error 07); set to 'C' on auto-completion |
| Exam school | Numeric | Centre school; used in the (disabled) authority check and school-name lookup |
| Exam date | Numeric date | Must not be later than the system date (error 09) |
| Exam code / examiner number | Numeric | Resolved for the screen 2 header display |
| Update date / time / user | Numeric | Stamped when the header is auto-completed |

### 3.3 Exam Schedule Detail (SXMSDD, logical SXMSDDL1)

| Field | Type | Business meaning |
|---|---|---|
| Schedule batch number | Numeric | Read key; lists the batch's candidates |
| Detail sequence | Numeric | Row sequence within the batch |
| Application number | Numeric | Link to the exam application; SETLL key on the logical |
| Candidate number / type | Numeric / Char | Name resolution per row |
| Detail status | Char | 'S' updatable, 'C' only with special authority, 'V' skipped everywhere |
| Grade | Char | Resolved to a grade name via GMGRD |

### 3.4 Exam Category (SXMECA)

| Field | Type | Business meaning |
|---|---|---|
| Category number | Numeric | Chained from the application's category |
| Take-all-subjects flag | Char | 'Y' required for batch-route updates (error 16) |

### 3.5 Supporting Display Entities

| Entity | File | Business meaning |
|---|---|---|
| Examination master | SGMEXM | Exam name and centre name for the screen header |
| Examiner | SXMENR + TCMST/SXMTCH | Examiner 1: type '1' resolves through the teacher master, otherwise through the examiner master; names joined via ARR004 |
| Grade | GMGRD | Grade name per detail row |
| Institution basic | SGMBSE | Instrument/institution name (instance + base + category key) |
| School tables | TBLSTR / TBLSTX | School name; YMS flag controlling the payment gate |
| Payment history | SPMPYHL3 | Receipt status gate for YMS schools |
| Authority files | SCHUALL1 / SCHPAL / SCHUAL | User level vs 'SXM557' program level -> special authority |

## 4. Relationship Descriptions

- An **Exam Application** appears in at most one **Exam Schedule Detail**; details are grouped
  under an **Exam Schedule Header** (batch).
- Each **Exam Schedule Detail** belongs to one **Candidate Record** (student or non-student).
- A YMS **Exam Application** requires a payable **Payment Receipt**.
- The **Exam Category** classifies applications and gates the batch route.
- The **Examination Master** identifies the exam held at a centre (school).

## 5. Key Design Notes

- SXMSDH is the only file opened as an update file (UF); all other access is read-only. The
  module delegates every detail-level change to SXM557.
- Header auto-completion re-scans the batch's details after updates, skipping 'V' records;
  'V' records do not block completion.
- The special-authority flag is derived once at start-up from SCHUALL1 vs SCHPAL('SXM557').

## 6. Known Gaps and Migration Notes

- SXMSDD, SXMEAP, SXMSDH and the other SX*/SGM* physical definitions are not staged; field
  meanings are inferred from RPG/DSPF usage. Full layouts: "Unable to determine from source
  code."
- SXM557 and SXM536 are not staged; the update and application-search behaviours are unknown (SXM558 schedule-batch search is now staged).
- Status-code semantics ('S', 'C', 'V') are inferred from error texts and comments.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources |
| 2.1 | December 2026 | Copy+adapt of the S439 set for module S479; SXM558 availability updated (now staged) |
---
## Provenance

Copy+adapt of the S439 Exam Result Update document set (05_OUTPUT\01_Music_School_Administration\439_Exam_Result_Update\SXM554\), reissued for module S479 -- same program (SXM554CL / SXM554 / SXM554FM). Spot-check against 01_SOURCE_FILE\SXM554_Exam_Result_Update\ confirmed the auth section, file names and business-rule set are current. One stale item corrected: SXM558 (Cmd 03 schedule-batch search popup) is now staged under 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry and is marked Available in this set.

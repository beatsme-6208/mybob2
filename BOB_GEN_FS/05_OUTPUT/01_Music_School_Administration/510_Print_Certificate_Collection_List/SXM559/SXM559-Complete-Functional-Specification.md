# SXM559 -- Print Certificate Collection List
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. Interfaces and Dependencies
15. Reports and Outputs
16. Security and Authorisation
17. Error Handling
18. Modification History
19. Call Hierarchy
20. Component Graph
21. Technical Observations
22. Appendix A -- Dependency Availability

---

## 1. Executive Summary

The Print Certificate Collection List module (S510) allows school staff to
produce, for a school, examination period and exam code, the certificate
collection listing for candidates whose results have been updated. The screen
program SXM559 validates the parameters (including that results are actually
being updated for the period) and the controller submits the report program
SXM560 as a batch job. SXM560 scans the exam application records, keeps only
those with status 'C' and a non-blank result, resolves the candidate name
(student master or candidate file) and teacher (YMS or external), derives the
certificate number (period year + application number) and prints the
"Examination Certificate Collection-Listing" (SXM560RP) with a signature
column. Access is controlled by the central authorisation program SGM580.

---

## 2. Program Overview

| Item | Value |
|---|---|
| Controller | SXM559CL (CL) |
| Program | SXM559 (OPM RPG) |
| Display file | SXM559FM (single screen) |
| Report program | SXM560 (OPM RPG, run as batch job) |
| Report file | SXM560RP ("Examination Certificate Collection-Listing", SCS 132, signature column) |
| Input files (screen) | SXMEAPL2, SGMEXML1, TBLSTR, MENUCTL |
| Files (report, SXM560) | SXMEAPL2, SGMGRD, SSTMST, SST508, SXMCAN, STCMST, SXMTCH |
| Output files | SXM560RP (print) |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Store, Cmd 03 Srch Exam Code, Cmd 07 Accept |

---

## 3. Functional Specification

### 3.1 Screen fields (SXM559FM)

| Field | Input / Output | Notes |
|---|---|---|
| Date / Time | O | system date and time header |
| To Print Listing For | O | panel label |
| School / Store | I | centre (SGM526 search via Cmd 02) |
| Examination Period (YYYYMM) | I | period of the listing |
| Examination Code | I | exam code (SXM505 search via Cmd 03) |

### 3.2 Commands

| Cmd | Function | Behaviour |
|---|---|---|
| 01 | Return | leave the screen, no action |
| 02 | Srch Store | call SGM526 store search |
| 03 | Srch Exam Code | call SXM505 exam search |
| 07 | Accept | validate; controller submits SXM560 |

### 3.3 Controller (SXM559CL)

1. RTVUSRPRF + SGM580 ('SCH', user, menu authority, user level, program
   'SXM559', cancel code, school, special level); end unless 'OK'.
2. CALL SXM559 (screen program); on a valid accept the selection is returned.
3. MENU16 (query 8228) resolves the report output queue.
4. SBMJOB SXM560 to that queue.

### 3.4 Report program (SXM560)

1. SETLL SXMEAPL2 to the school + period + exam position.
2. For each application record:
   - Chain the exam grade to SGMGRD; if the grade does not match the exam,
     skip the record.
   - Keep only records with status 'C' (result updated) and a non-blank
     result (SXEORS).
   - Derive the certificate number: period year (YY) + application number.
   - Resolve the name: enrolled student via SSTMST + SST508, otherwise via
     SXMCAN.
   - Resolve the teacher: SXETTY '0' via SXMTCH, otherwise via STCMST.
   - Write the listing line to SXM560RP (signature column included; result
     column removed by change 281223).

---

## 4. Logical Application Structure

1. **Authorisation block (CLP):** RTVUSRPRF, CALL SGM580, cancel-code gate.
2. **Search block:** SGM526 (store), SXM505 (exam).
3. **Validation block:** errors 1 to 9 (Section 10), including the results-
   updated scan (ERR5 / ERR7).
4. **Submission block (CLP):** MENU16 (8228) + SBMJOB SXM560.
5. **Report block (SXM560):** scan, gates, name / teacher resolution,
   certificate number derivation, print.

---

## 5. Process Flow

### 5.1 Narrative

The controller authorises via SGM580 and ends if the cancel code is not 'OK'.
SXM559 displays the screen. The user enters the school, period and exam code,
optionally using Cmd 02 / Cmd 03 searches. On Cmd 07 the validation matrix
runs: school required / existing, period required / valid, and a scan of
SXMEAPL2 for the period -- no records at all gives ERR5, and no record with
the result-updated status 'C' gives ERR7 ("results not being updated yet").
On success the controller resolves the report queue (MENU16, 8228) and
submits SXM560. The report program scans the application records, applies the
grade and result gates, resolves names and teachers, derives certificate
numbers and prints the collection listing with a signature column.

### 5.2 Process flow diagram (mermaid source)

```mermaid
flowchart TD
    A[Start SXM559CL] --> B[Read user profile RTVUSRPRF]
    B --> C[Call SGM580 with SCH and SXM559]
    C --> D{Cancel code is OK}
    D -- no --> E[End - return to menu]
    D -- yes --> F[Display SXM559FM screen]
    F --> G[Cmd 02 Srch Store via SGM526]
    G --> F
    F --> H[Cmd 03 Srch Exam via SXM505]
    H --> F
    F --> I[Cmd 07 Accept]
    I --> J[Validate ERR1 to ERR9]
    J -- invalid --> F
    J --> K[Scan SXMEAPL2 for school and period]
    K --> L{Any records}
    L -- no --> M[ERR5 no records, stay on screen]
    M --> F
    L -- yes --> N{Any record with status C}
    N -- no --> O[ERR7 results not being updated yet]
    O --> F
    N -- yes --> P[MENU16 query 8228 for report queue]
    P --> Q[SBMJOB SXM560]
    Q --> R[SETLL SXMEAPL2 for school, period, exam]
    R --> S[Read next application record]
    S --> T{Grade matches exam in SGMGRD}
    T -- no --> S
    T -- yes --> U{Status is C and result not blank}
    U -- no --> S
    U -- yes --> V[Derive certificate no YY plus app no]
    V --> W[Resolve name: SSTMST and SST508 or SXMCAN]
    W --> X[Resolve teacher: SXMTCH if type 0 else STCMST]
    X --> Y[Write line to SXM560RP with signature column]
    Y --> S
    S --> Z[End of records, report complete]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authorised? | SGM580 cancel code = 'OK' | continue, else end |
| School valid? | present + exists in SGMEXML1 | else ERR1 / ERR2 |
| Period valid? | present + SGM525 validity | else ERR3 / ERR4 |
| Records exist? | SXMEAPL2 has records for school + period | else ERR5 |
| Results updated? | at least one record with status 'C' | else ERR7 |
| Record listed? | grade matches exam AND status 'C' AND result not blank | else skipped |
| Name source | enrolled student vs non-student | SSTMST/SST508 vs SXMCAN |
| Teacher source | SXETTY = '0' or not | SXMTCH vs STCMST |

---

## 7. State Transitions

No state transitions occur: the module only reads master and application
data and prints. The status fields (SXESTS, SST508) are read, never written,
by this module.

---

## 8. Business Rules

Full business rule set (identical to the Business Rules Wiki for this module).

### 8.1 Access and Authorisation

| ID | Rule |
|---|---|
| AU-1 | Before the screen is displayed, SXM559CL retrieves the user profile (RTVUSRPRF) and calls SGM580 with environment 'SCH', the user, menu authority, program name 'SXM559', school number and special level. |
| AU-2 | If the cancel code from SGM580 is not 'OK', the controller ends immediately and the user is returned to the calling menu. |
| AU-3 | The program name passed to SGM580 is 'SXM559', so authorisation is maintained per program. |

### 8.2 Screen Entry and Searches

| ID | Rule |
|---|---|
| SC-1 | Screen asks "To Print Listing For:" with School / Store, Examination Period (YYYYMM), Examination Code. |
| SC-2 | Cmd 02 calls SGM526 store search. |
| SC-3 | Cmd 03 calls SXM505 exam search. |
| SC-4 | Cmd 07 validates and submits the report job. |

### 8.3 Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | School / Store required. |
| V-2 | ERR2 | School / Store must exist in the store master. |
| V-3 | ERR3 / ERR4 | Examination period required and valid per SGM525. |
| V-4 | ERR5 | SXMEAPL2 must contain records for the school + period; otherwise the listing cannot be produced. |
| V-5 | ERR7 | At least one record must carry the result-updated status 'C'; otherwise "results not being updated yet". |
| V-6 | ERR1-9 | Remaining matrix codes (including exam code checks) as displayed on screen; individual meanings beyond the evidenced codes not preserved in staged RPG text. |

### 8.4 Report Production (SXM560 + SXM560RP)

| ID | Rule |
|---|---|
| RP-1 | The controller submits SXM560 as a batch job to the report queue resolved via MENU16 (query 8228). |
| RP-2 | SXM560 sets the start position in SXMEAPL2 (SETLL) for school + period + exam and processes each record. |
| RP-3 | Grade match rule: the exam grade is chained to SGMGRD; mismatch with the exam causes the record to be skipped. |
| RP-4 | Result gate: only records with status 'C' and a non-blank result (SXEORS) are listed. |
| RP-5 | Certificate number rule: certificate number = period year (YY) + application number (APP#). |
| RP-6 | Name rule: enrolled student via SSTMST + SST508, otherwise SXMCAN. |
| RP-7 | Teacher rule: SXETTY '0' via SXMTCH, otherwise STCMST. |
| RP-8 | The report is the "Examination Certificate Collection-Listing" (SXM560RP, SCS 132) with a signature column; the result column was removed in change 281223. |

---

## 9. User Stories

Full user story set (identical to the User Stories document for this module).

### Theme A -- Access and Authorisation

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S510-01 | As school staff I want to be checked for authorisation before I can open the module, so that only authorised users can produce collection listings. | High | AU-1, AU-2 |
| US-S510-02 | As school staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | High | AU-1, AU-3 |

### Theme B -- Selecting the Listing Scope

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S510-03 | As school staff I want to search for the school and the exam code, so that I do not have to type codes from memory. | Medium | SC-2, SC-3 |
| US-S510-04 | As school staff I want the system to reject a non-existent school or period, so that the job never runs on invalid parameters. | High | V-1, V-2, V-3 |
| US-S510-05 | As school staff I want the system to tell me when there are no applications for the period, so that I do not submit an empty job. | High | V-4 |
| US-S510-06 | As school staff I want the system to stop me until the exam results have been updated, so that I never print a collection list with missing results. | High | V-5 |

### Theme C -- Producing the Collection Listing

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S510-07 | As school staff I want the listing to contain only candidates who actually have a result, so that the collection list matches who receives a certificate. | High | RP-3, RP-4 |
| US-S510-08 | As school staff I want each line to carry a certificate number, so that certificates can be issued and tracked. | High | RP-5 |
| US-S510-09 | As school staff I want the candidate name to be correct whether or not the candidate is an enrolled student, so that the list is usable for collection. | High | RP-6 |
| US-S510-10 | As school staff I want the responsible teacher on each line, so that the school can route the collection. | Medium | RP-7 |
| US-S510-11 | As school staff I want a signature column on the listing, so that collection of each certificate can be signed off. | High | RP-8 |
| US-S510-12 | As school staff I want the listing to run as a batch job, so that the screen is not blocked. | High | RP-1 |
| US-S510-13 | As school staff I want to return to the menu without printing, so that I can abandon the operation safely. | Medium | -- |

---

## 9A. Embedded ERD (Business View)

Full ERD content (identical to the ERD document for this module).

**Entities (screen phase):** Store Master (SGMEXML1), Exam Application
(SXMEAPL2), Menu Control (MENUCTL), Table String (TBLSTR). **Entities
(report phase):** Grade Master (SGMGRD), Student Master (SSTMST), Student
Status (SST508), Candidate (SXMCAN), YMS Teacher (STCMST), External Teacher
(SXMTCH). The listing (SXM560RP) is a print output, not a stored entity.

### 9A.1 ERD diagram (mermaid source)

```mermaid
erDiagram
    STORE_MASTER ||--o{ EXAM_APPLICATION : "applications at school"
    GRADE_MASTER ||--o{ EXAM_APPLICATION : "exam grade"
    EXAM_APPLICATION ||--o| COLLECTING_LISTING_LINE : "listed when result present"
    STUDENT_MASTER ||--o{ EXAM_APPLICATION : "student name"
    CANDIDATE ||--o{ EXAM_APPLICATION : "non-student name"
    YMS_TEACHER ||--o{ EXAM_APPLICATION : "YMS teacher"
    EXTERNAL_TEACHER ||--o{ EXAM_APPLICATION : "external teacher"
```

### 9A.2 Key entity attributes (as evidenced in staged source)

| Entity | Evidence-backed attributes |
|---|---|
| Exam Application | school + period (+ exam) keys; SXESTS status ('C' = result updated); SXEORS result (non-blank gate); SXETTY teacher type ('0' = external); application number (certificate number = YY + APP#) |
| Grade Master | exam grade (match gate) |
| Student Master / Status | student number; candidate name for enrolled students |
| Candidate | candidate identifier; name for non-students |
| YMS / External Teacher | teacher number; joined per SXETTY |

### 9A.3 Relationships

1. Store Master 1..n Exam Application -- applications per school; scan keyed by school + period.
2. Grade Master 1..n Exam Application -- grade per application; mismatch skipped.
3. Exam Application 1..0..1 Collecting Listing Line -- only status 'C' + non-blank result records are listed.
4. Student / Candidate 1..n Exam Application -- exactly one name source per application.
5. YMS / External Teacher 1..n Exam Application -- teacher file chosen by SXETTY.

### 9A.4 Gaps

SGM526 / SXM505 not staged (search behaviour: unable to determine from source
code); orphaned error-3 check after the commented-out SCHUAL chain (change
08032C); dead 15111C result-printing block after change 281223; physical key
fields of SXMEAPL2 to be confirmed against DDS.

---

## 10. Validation Rules

| Code | Field | Rule | Action on failure |
|---|---|---|---|
| ERR1 | School / Store | required | on-screen error |
| ERR2 | School / Store | must exist in SGMEXML1 | on-screen error |
| ERR3 / ERR4 | Examination Period | required; valid per SGM525 | on-screen error |
| ERR5 | Applications | records exist for school + period | on-screen error |
| ERR7 | Application status | at least one record with status 'C' | on-screen error ("results not being updated yet") |
| (ERR1-9 matrix) | Exam Code and other fields | as displayed on screen | on-screen error |

Exact message texts are displayed by the display file and are not reproduced
here (not preserved in staged RPG text). An orphaned error-3 check (SCHUAL
chain commented out, change 08032C) also exists in the source; see Technical
Observations.

---

## 11. Business Objects

| Object | Description |
|---|---|
| Listing Scope | one school + examination period + exam code combination |
| Exam Application | application record with status (SXESTS), result (SXEORS), teacher type (SXETTY) and application number |
| Certificate Number | derived number: period year (YY) + application number |
| Collecting Listing Line | one printed line: certificate number, name, teacher, signature |
| Result-updated status | status 'C' -- results for the period have been updated |

---

## 12. Database Analysis

### 12.1 Screen phase (SXM559)

| File | Access | Use |
|---|---|---|
| SXMEAPL2 | IF E K (read, keyed) | period scan (ERR5 / ERR7) |
| SGMEXML1 | IF E K (read, keyed) | school / exam validation |
| TBLSTR | IF E K (read, keyed) | reference lookups |
| MENUCTL | IF E (read, update-capable) | session control |

### 12.2 Report phase (SXM560)

| File | Access | Use |
|---|---|---|
| SXMEAPL2 | IF (read, sequential from SETLL) | listing source |
| SGMGRD | IF (read, chained) | grade match gate |
| SSTMST / SST508 | IF (read) | student name |
| SXMCAN | IF (read) | non-student name |
| STCMST / SXMTCH | IF (read) | teacher name per SXETTY |
| SXM560RP | O (print) | the collection listing |

No work file and no output database file are used by this module.

---

## 13. Data Flow

Screen input (school, period, exam code) -> validation + period scan ->
MENU16 queue -> SBMJOB SXM560 -> SETLL / scan of SXMEAPL2 -> per record:
SGMGRD chain, status / result gates, name and teacher resolution,
certificate number derivation -> SXM560RP print.

---

## 14. Interfaces and Dependencies

| Dependency | Kind | Availability |
|---|---|---|
| SGM580 | authorisation call | Available |
| MENU16 | output queue resolution | Available |
| SGM525 | period validity | Available |
| TBLSTR | reference lookup | Available |
| SXM560 | report program | Available (staged in this module folder) |
| SXM560RP | report file | Available (staged in this module folder) |
| SGM526 | store search | Available (SCSRC path per staged placeholder header; staging file is a placeholder) |
| SXM505 | exam search | Not found |

---

## 15. Reports and Outputs

- **Examination Certificate Collection-Listing** (SXM560RP, SCS 132 form):
  certificate number, candidate name, teacher, signature column. The result
  column was removed in change 281223 ("Remove 'Result' from listing").

---

## 16. Security and Authorisation

Standard S500-series pattern: RTVUSRPRF in the CLP, SGM580 call with
environment 'SCH', program name 'SXM559', user, menu authority, school number
and special level; hard stop unless cancel code 'OK'. No further in-program
security checks are active in the staged source (the SCHUAL chain is
commented out; see Section 21).

---

## 17. Error Handling

All user-facing errors are input-validation errors raised on Cmd 07 and
displayed on the screen (Section 10). The report program performs no error
reporting of its own: records failing the gates are silently skipped. No log
or audit write is performed by this module.

---

## 18. Modification History

- Change code 08032C: SCHUAL chain and SGM527 call commented out in
  SXM559.RPG (lines 148-160); the error-3 check remains in the source.
  Runtime effect of the orphaned check: unable to determine from source
  code.
- Change code 281223 (headers 15111C / 28123C): SXEORS result calculation
  and the call to SXE695 removed from SXM560.RPG ("Remove 'Result' from
  listing"); the result value is now always blank and the 15111C printing
  block never fires.
- No further change-log entries beyond the staged source headers were recorded
  in this documentation pass.

---

## 19. Call Hierarchy (mermaid source)

```mermaid
flowchart TD
    SXM559CL[SXM559CL controller] --> SGM580[SGM580 authorisation]
    SXM559CL --> SXM559[SXM559 screen program]
    SXM559CL --> MENU16[MENU16 queue query 8228]
    SXM559CL --> SXM560[SBMJOB SXM560 report]
    SXM559 --> SGM526[SGM526 store search]
    SXM559 --> SXM505[SXM505 exam search]
    SXM559 --> SGM525[SGM525 period validity]
    SXM559 --> TBLSTR[TBLSTR lookup]
    SXM560 --> SGMGRD[SGMGRD grade master]
    SXM560 --> SSTMST[SSTMST student master]
    SXM560 --> SST508[SST508 student status]
    SXM560 --> SXMCAN[SXMCAN candidate]
    SXM560 --> STCMST[STCMST YMS teacher]
    SXM560 --> SXMTCH[SXMTCH external teacher]
```

---

## 20. Component Graph (mermaid source)

```mermaid
flowchart TD
    subgraph Screen Layer
        SXM559FM[SXM559FM display file]
        SXM559[SXM559 RPG]
    end
    subgraph Screen Data
        SXMEAPL2[SXMEAPL2 applications]
        SGMEXML1[SGMEXML1 store and exam]
        TBLSTR[TBLSTR reference]
        MENUCTL[MENUCTL control]
    end
    subgraph Report Layer
        SXM560[SXM560 report program]
        SXM560RP[SXM560RP listing form]
    end
    subgraph Report Data
        SGMGRD[SGMGRD grade master]
        SSTMST[SSTMST student master]
        SST508[SST508 student status]
        SXMCAN[SXMCAN candidate]
        STCMST[STCMST YMS teacher]
        SXMTCH[SXMTCH external teacher]
    end
    SXM559FM -- bound to --> SXM559
    SXM559 -- reads --> SXMEAPL2
    SXM559 -- reads --> SGMEXML1
    SXM559 -- reads --> TBLSTR
    SXM559 -- reads --> MENUCTL
    SXM560 -- reads --> SXMEAPL2
    SXM560 -- reads --> SGMGRD
    SXM560 -- reads --> SSTMST
    SXM560 -- reads --> SST508
    SXM560 -- reads --> SXMCAN
    SXM560 -- reads --> STCMST
    SXM560 -- reads --> SXMTCH
    SXM560 -- prints --> SXM560RP
```

---

## 21. Technical Observations

- Orphaned error-3 check: the SCHUAL chain and SGM527 call are commented out
  (change 08032C, lines 148-160) but the error-3 check remains in SXM559.RPG.
  Flagged for review: runtime effect cannot be determined from source code.
- Dead result-printing block: after change 281223 removed the SXEORS
  calculation and the SXE695 call, the result field is always blank in
  SXM560, so the 15111C block that would print it never fires.
- The same SXESTS status value ('C') gates both the screen accept (ERR7) and
  the per-line inclusion (RP-4); if the two checks ever diverge, the listing
  could be empty even though the accept succeeded.
- No work file: the report is produced in a single sequential pass over
  SXMEAPL2.

---

## 22. Appendix A -- Dependency Availability

| Dependency | Availability |
|---|---|
| SGM580 | Available |
| MENU16 | Available |
| SGM525 | Available |
| TBLSTR | Available |
| SXM560 | Available (staged, this module) |
| SXM560RP | Available (staged, this module) |
| SGM526 | Available (SCSRC path per placeholder header) |
| SXM505 | Not found |

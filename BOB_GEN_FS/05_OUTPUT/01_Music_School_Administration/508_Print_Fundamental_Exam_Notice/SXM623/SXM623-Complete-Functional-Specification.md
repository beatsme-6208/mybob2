# SXM623 -- Print Fundamental Exam Notice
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

The Print Fundamental Exam Notice module (S508) allows examination staff to
enter the examination date, code, centre, grade and reporting time for a
Fundamental exam, validate all parameters, stage the eligible applications in
a work file, and submit a batch job (SXM618JQ) that prints one exam notice per
application (SXM618, form SXM618IP duplex). A post-print email report is
requested via DEV583CL. Access is controlled by the central authorisation
program SGM580.

The design is: screen validation + work-file staging + submitted batch job +
cleanup. The screen program never prints directly.

---

## 2. Program Overview

| Item | Value |
|---|---|
| Controller | SXM623CL (CL) |
| Program | SXM623 (OPM RPG) |
| Display file | SXM623FM (single screen) |
| Batch job | SXM618JQ (CL) |
| Batch program | SXM618 (OPM RPG) |
| Notice form | SXM618IP (PRTF, duplex, overlay SXM596A) |
| Input files (screen) | SGMEXML1, SGMGRDL1, SXMEAPL4, TBLSTR, MENUCTL |
| Output files (screen) | WRKEXM (work file) |
| Files (batch, SXM618) | WRKEXM, SXMSDDL1, SXMSDH, SSTMST, SST508, MKTCIDL1, ECMMBR, SXMCAN, SXMESJL2, SXMMSJ, SXMSTD, TBLF04 |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Exam Store, Cmd 04 Srch Exam, Cmd 05 Print Notice |
| Called programs | SGM580, SGM526, SXM505, SGM525, SST510, TBLSTR, MENU16, MBRGET, ADDMBR, SXM618, DEV583CL, ZAPMBR, GETALP, TBLF04 |

---

## 3. Functional Specification

### 3.1 Screen fields (SXM623FM)

| Field | Input / Output | Notes |
|---|---|---|
| Date / Time | O | system date and time header |
| Examination Date | I | date of the Fundamental exam |
| Examination Code | I | exam code; must be base 104 (Fundamental) |
| Examination Centre | I | school / store code (SGM526 search via Cmd 02) |
| Examination Grade | I | grade code GCODE (must match the exam) |
| Reporting Time (in minutes) | I | 1 to 60 |

### 3.2 Commands

| Cmd | Function | Behaviour |
|---|---|---|
| 01 | Return | leave the screen, no action |
| 02 | Srch Exam Store | call SGM526 store search |
| 04 | Srch Exam | call SXM505 exam search |
| 05 | Print Notice | validate, stage WRKEXM, controller submits SXM618JQ |

### 3.3 Batch job (SXM618JQ)

1. MENU16 sets the output queue for the job.
2. OVRPRTF SXM618IP -- duplex printing, back-of-page overlay SXM596A.
3. CALL SXM618 -- print one notice per application in WRKEXM.
4. DLYJOB 15 -- wait 15 seconds (let the spool settle).
5. CALL DEV583CL -- email report.
6. ZAPMBR cleanup of the work file members.

### 3.4 Batch program (SXM618) per application

1. Read the next application from WRKEXM (WXEAP#).
2. Schedule gate: skip if the candidate has no schedule record of detail
   status 'S' on the exam date (SXMSDDL1 / SXMSDH).
3. Resolve name and address: student (SSTMST + SST508, membership address via
   MKTCIDL1 / ECMMBR where applicable) or non-student (SXMCAN).
4. Compress the address (SHIFTL).
5. Build the subject list (SXMESJL2 / SXMMSJ / SXMSTD).
6. Obtain the candidate number (GETALP).
7. Look up the state text (TBLF04).
8. Write the notice record to SXM618IP.

---

## 4. Logical Application Structure

1. **Authorisation block (CLP):** RTVUSRPRF, CALL SGM580, cancel-code gate.
2. **Search block:** SGM526 (store), SXM505 (exam).
3. **Validation block:** ERR1-4, ERR7-8, ERR29, ERR30-32, ERR33-34
   (Section 10).
4. **Staging block:** keyed read of SXMEAPL4 (school + period + grade), filter
   SXESTS = 'S', write WXEAP# to WRKEXM.
5. **Submission block (CLP):** MBRGET / ADDMBR for the work file, SBMJOB
   SXM618JQ.
6. **Batch block (SXM618JQ + SXM618):** as per Section 3.3 / 3.4.

---

## 5. Process Flow

### 5.1 Narrative

The controller authorises via SGM580 and ends if the cancel code is not 'OK'.
SXM623 displays the single entry screen. The user enters the exam date, code,
centre, grade and reporting time, optionally using Cmd 02 / Cmd 04 searches.
On Cmd 05 all validations run. On success the eligible applications are
staged in WRKEXM and the controller submits SXM618JQ. The job routes the
output (MENU16), overrides the print file to duplex SXM618IP with the SXM596A
overlay, runs SXM618 which prints one notice per staged application (skipping
any application that is not scheduled on the exam date), waits 15 seconds,
requests the email report (DEV583CL) and cleans up the work file.

### 5.2 Process flow diagram (mermaid source)

```mermaid
flowchart TD
    A[Start SXM623CL] --> B[Read user profile RTVUSRPRF]
    B --> C[Call SGM580 with SCH and SXM623]
    C --> D{Cancel code is OK}
    D -- no --> E[End - return to menu]
    D -- yes --> F[Display SXM623FM screen]
    F --> G[Cmd 02 Srch Store via SGM526]
    G --> F
    F --> H[Cmd 04 Srch Exam via SXM505]
    H --> F
    F --> I[Cmd 05 Print Notice]
    I --> J[Validate ERR1 to ERR8 ERR29 ERR30 to ERR34]
    J -- invalid --> F
    J -- valid --> K[Stage SXMEAPL4 records with status S into WRKEXM]
    K --> L[CLP MBRGET ADDMBR WRKEXM]
    L --> M[SBMJOB SXM618JQ]
    M --> N[Job MENU16 outq, OVRPRTF SXM618IP duplex overlay SXM596A]
    N --> O[CALL SXM618 print per application]
    O --> P{Candidate scheduled on exam date, detail status S}
    P -- no --> R[Skip application]
    P -- yes --> Q[Resolve address, subjects, candidate no, state; write SXM618IP]
    R --> O
    Q --> O
    O --> S[DLYJOB 15]
    S --> T[CALL DEV583CL email report]
    T --> U[ZAPMBR cleanup work file]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authorised? | SGM580 cancel code = 'OK' | continue, else end |
| Centre valid? | present + exists in SGMEXML1 | else ERR1 / ERR2 |
| Date valid? | present + format + SGM525 / SST510 | else ERR3 / ERR4 |
| Exam valid? | present + exists + base = 104 | else ERR7 / ERR8 / ERR29 |
| Grade valid? | GCODE in SGMGRDL1 + matches exam | else ERR30 / ERR31 / ERR32 |
| Reporting time valid? | present + 1 to 60 | else ERR33 / ERR34 |
| Application staged? | SXESTS = 'S' for school + period + grade | else not staged |
| Notice printed? | schedule detail status 'S' on exam date | else skipped |
| Address source | student vs non-student; membership address where applicable | SSTMST/SST508/RTRMEM vs SXMCAN |

---

## 7. State Transitions

No master-data state transitions occur. The work file WRKEXM is created,
populated, consumed and deleted within one run. Application status (SXESTS)
and schedule status are read, never written, by this module.

---

## 8. Business Rules

Full business rule set (identical to the Business Rules Wiki for this module).

### 8.1 Access and Authorisation

| ID | Rule |
|---|---|
| AU-1 | Before the screen is displayed, SXM623CL retrieves the user profile (RTVUSRPRF) and calls SGM580 with environment 'SCH', the user, menu authority, program name 'SXM623', school number and special level. |
| AU-2 | If the cancel code from SGM580 is not 'OK', the controller ends the program immediately and the user is returned to the calling menu. |
| AU-3 | The program name passed to SGM580 is 'SXM623', so authorisation is maintained per program. |

### 8.2 Screen Entry and Searches

| ID | Rule |
|---|---|
| SC-1 | Single entry panel: Examination Date, Code, Centre, Grade, Reporting Time in minutes. |
| SC-2 | Cmd 02 calls SGM526 store search. |
| SC-3 | Cmd 04 calls SXM505 exam search. |
| SC-4 | Cmd 05 performs validation and starts the print process. |

### 8.3 Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | Examination centre required. |
| V-2 | ERR2 | Centre must exist in the store master. |
| V-3 | ERR3 | Examination date required, valid format. |
| V-4 | ERR4 | Date valid per SGM525 / SST510. |
| V-5 | ERR7 | Examination code required. |
| V-6 | ERR8 | Examination code must exist. |
| V-7 | ERR30 | Grade (GCODE) entered and found in SGMGRDL1. |
| V-8 | ERR31 | Grade must match the exam. |
| V-9 | ERR32 | Second grade / exam consistency check per source. |
| V-10 | ERR29 | Exam base number must be 104 (Fundamental); other bases rejected. |
| V-11 | ERR33 | Reporting time required. |
| V-12 | ERR34 | Reporting time must be 1 to 60 minutes. |

### 8.4 Staging Applications in the Work File

| ID | Rule |
|---|---|
| ST-1 | On successful validation, SXM623 reads SXMEAPL4 keyed by school + period + grade and writes WXEAP# for each record with SXESTS = 'S' into WRKEXM. |
| ST-2 | WRKEXM is the hand-off between screen and batch job. |
| ST-3 | Applications whose status is not 'S' are not staged and receive no notice from this run. |

### 8.5 Batch Job and Batch Program

| ID | Rule |
|---|---|
| BJ-1 | The controller uses MBRGET / ADDMBR to share WRKEXM with the batch job, then submits SXM618JQ. |
| BJ-2 | SXM618JQ: MENU16 outq; OVRPRTF SXM618IP duplex with SXM596A overlay; CALL SXM618; DLYJOB 15; CALL DEV583CL. |
| BJ-3 | SXM596A (overlay) and DEV583CL (email report) are not staged: unable to determine from source code. |
| BJ-4 | SXM618JQ cleans up the work file members (ZAPMBR) after the run. |
| BP-1 | SXM618 prints one notice per application; applications without a schedule record of detail status 'S' on the exam date (SXMSDDL1 / SXMSDH) are skipped. |
| BP-2 | Address rule: students take name/address from SSTMST + SST508 with membership address via MKTCIDL1 / ECMMBR where applicable; non-students take them from SXMCAN. |
| BP-3 | Address is compressed via SHIFTL before printing. |
| BP-4 | Subjects come from SXMESJL2 / SXMMSJ / SXMSTD. |
| BP-5 | Candidate number via GETALP. |
| BP-6 | State (region) via TBLF04 from the address. |
| BP-7 | Notice form SXM618IP is duplex; layout as defined in the staged form. |

---

## 9. User Stories

Full user story set (identical to the User Stories document for this module).

### Theme A -- Access and Authorisation

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S508-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can start exam notice runs. | High | AU-1, AU-2 |
| US-S508-02 | As examination staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | High | AU-1, AU-3 |

### Theme B -- Entering the Examination Run

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S508-03 | As examination staff I want to search for the examination centre, so that I do not have to type store codes from memory. | Medium | SC-2 |
| US-S508-04 | As examination staff I want to search for valid examination codes, so that I select the right exam. | Medium | SC-3 |
| US-S508-05 | As examination staff I want the system to reject a non-existent examination centre, so that notices are never staged for an invalid school. | High | V-1, V-2 |
| US-S508-06 | As examination staff I want the examination date to be validated, so that notices cannot be staged for an impossible exam date. | High | V-3, V-4 |
| US-S508-07 | As examination staff I want the system to accept only Fundamental exams, so that this screen cannot be misused for other exam families. | High | V-5, V-6, V-10 |
| US-S508-08 | As examination staff I want the examination grade to be validated against the exam, so that notices go out under the correct grade. | High | V-7, V-8, V-9 |
| US-S508-09 | As examination staff I want to set the reporting time in minutes before printing, so that the notice carries the right reporting window. | High | V-11, V-12 |

### Theme C -- Staging and Printing the Notices

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S508-10 | As examination staff I want only valid applications to receive notices, so that no notice is produced for cancelled or incomplete applications. | High | ST-1, ST-3 |
| US-S508-11 | As examination staff I want the notice run to happen in a batch job, so that the screen is not blocked and a large run can be produced. | High | BJ-1, BJ-2 |
| US-S508-12 | As a candidate I want my notice to show my correct name and address, whether I am an enrolled student or not. | High | BP-2 |
| US-S508-13 | As a candidate I want my notice to list the exam subjects I am sitting, so that I know what to prepare. | High | BP-4 |
| US-S508-14 | As a candidate I want my notice to show a clear candidate number, so that I can identify myself on exam day. | Medium | BP-5 |
| US-S508-15 | As a candidate I want my notice only if I am actually scheduled on the exam date, so that I am not asked to attend an exam I am not entered for. | High | BP-1 |
| US-S508-16 | As the school I want a notice report by email after the run, so that I get confirmation without checking the spool. | Medium | BJ-2, BJ-3 |
| US-S508-17 | As examination staff I want to return to the menu without printing, so that I can abandon the operation safely. | Medium | -- |

---

## 9A. Embedded ERD (Business View)

Full ERD content (identical to the ERD document for this module).

**Entities (screen phase):** Store Master (SGMEXML1), Grade Master (SGMGRDL1),
Exam Application (SXMEAPL4), Work Exam (WRKEXM), Menu Control (MENUCTL),
Table String (TBLSTR). **Entities (batch phase):** Schedule Header (SXMSDH),
Schedule Line (SXMSDDL1), Student Master (SSTMST), Student Status (SST508),
Marketing Profile (MKTCIDL1), Membership (ECMMBR), Candidate (SXMCAN), Exam
Subject (SXMESJL2 / SXMMSJ / SXMSTD), State Reference (TBLF04).

### 9A.1 ERD diagram (mermaid source)

```mermaid
erDiagram
    STORE_MASTER ||--o{ EXAM_APPLICATION : "applications at school"
    GRADE_MASTER ||--o{ EXAM_APPLICATION : "grade level"
    EXAM_APPLICATION ||--o| WORK_EXAM : "staged when status is S"
    EXAM_APPLICATION ||--o| SCHEDULE_LINE : "candidate scheduled on exam date"
    STUDENT_MASTER ||--o{ EXAM_APPLICATION : "student name and address"
    CANDIDATE ||--o{ EXAM_APPLICATION : "non-student name and address"
    MARKETING_PROFILE ||--o| STUDENT_MASTER : "membership mailing address"
    EXAM_SUBJECT ||--o{ EXAM_APPLICATION : "subjects sat"
```

### 9A.2 Key entity attributes (as evidenced in staged source)

| Entity | Evidence-backed attributes |
|---|---|
| Exam Application | key school (STRNO) + period (YYMM) + grade (GRDNO); SXESTS application status ('S' = active, staged) |
| Work Exam | WXEAP# application number; transient per-run hand-off |
| Schedule Line | candidate / exam / date keys; detail status 'S' gates printing |
| Student Master | student number; name and home address |
| Candidate | candidate identifier; name and address for non-students |
| Marketing Profile | RTRMEM membership record pointer |

### 9A.3 Relationships

1. Store Master 1..n Exam Application -- applications exist per school.
2. Grade Master 1..n Exam Application -- grade validity and exam match (ERR30-32).
3. Exam Application 1..0..1 Work Exam -- only status 'S' applications are staged.
4. Exam Application 1..0..1 Schedule Line -- printable only if scheduled on the exam date.
5. Student / Candidate 1..n Exam Application -- exactly one name/address source per application.
6. Marketing Profile 1..0..1 Student Master -- optional membership mailing address.
7. Exam Subject 1..n Exam Application -- subject list on the notice.

### 9A.4 Gaps

SXM596A overlay and DEV583CL not staged; orphaned error-27 check after the
commented-out SCHUAL chain (change 09032C); physical key fields of batch-phase
files to be confirmed against DDS.

---

## 10. Validation Rules

| Code | Field | Rule | Action on failure |
|---|---|---|---|
| ERR1 | Centre | required | on-screen error |
| ERR2 | Centre | must exist in SGMEXML1 | on-screen error |
| ERR3 | Exam Date | required, valid format | on-screen error |
| ERR4 | Exam Date | valid per SGM525 / SST510 | on-screen error |
| ERR7 | Exam Code | required | on-screen error |
| ERR8 | Exam Code | must exist | on-screen error |
| ERR29 | Exam Base | must be 104 (Fundamental) | on-screen error |
| ERR30 | Grade | required, found in SGMGRDL1 | on-screen error |
| ERR31 | Grade | must match the exam | on-screen error |
| ERR32 | Grade | second consistency check | on-screen error |
| ERR33 | Reporting Time | required | on-screen error |
| ERR34 | Reporting Time | 1 to 60 minutes | on-screen error |

An error-27 check on the OUTCDA indicator also exists in the source but its
chain is commented out; see Technical Observations.

---

## 11. Business Objects

| Object | Description |
|---|---|
| Examination Run | one date + code + centre + grade + reporting time combination entered on the screen |
| Examination Centre | school / store that hosts the exam |
| Exam Base Number | numeric class of the exam; 104 = Fundamental on this screen |
| Exam Grade | GCODE that must agree with the exam |
| Exam Application | an application record for a school, period and grade (status SXESTS) |
| Work Exam Entry | one staged application (WXEAP#) awaiting batch printing |
| Reporting Time | window in minutes, 1 to 60, printed on the notice |
| Candidate Number | identifier printed on the notice, from GETALP |

---

## 12. Database Analysis

### 12.1 Screen phase (SXM623)

| File | Access | Use |
|---|---|---|
| SGMEXML1 | IF E K (read, keyed) | centre validation (ERR2) |
| SGMGRDL1 | IF E K (read, keyed) | grade validation (ERR30-32) |
| SXMEAPL4 | IF E K (read, keyed) | application staging source |
| WRKEXM | O E K (output) | work file for the batch job |
| TBLSTR | IF E K (read, keyed) | reference lookups |
| MENUCTL | IF E (read, update-capable) | session control |

### 12.2 Batch phase (SXM618)

| File | Access | Use |
|---|---|---|
| WRKEXM | IF (read) | list of applications to print |
| SXMSDDL1 | IF (read) | schedule line per candidate on exam date |
| SXMSDH | IF (read) | schedule header existence |
| SSTMST | IF (read) | student name / address |
| SST508 | IF (read) | student status |
| MKTCIDL1 | IF (read) | membership pointer (RTRMEM) |
| ECMMBR | IF (read) | membership mailing address |
| SXMCAN | IF (read) | non-student name / address |
| SXMESJL2 / SXMMSJ / SXMSTD | IF (read) | subject list |
| TBLF04 | IF (read) | state text |
| SXM618IP | O (print) | the notice |

---

## 13. Data Flow

Screen input (date, code, centre, grade, reporting time) -> validation ->
SXMEAPL4 read (status 'S') -> WRKEXM write -> MBRGET / ADDMBR -> SBMJOB
SXM618JQ -> SXM618 reads WRKEXM and, per application, joins schedule, student
/ candidate, membership, subject and state data -> SXM618IP notice -> DEV583CL
email report -> ZAPMBR cleanup.

---

## 14. Interfaces and Dependencies

| Dependency | Kind | Availability |
|---|---|---|
| SGM580 | authorisation call | Available |
| SGM526 | store search | Available (SCSRC path per staged placeholder header; staging file is a placeholder) |
| SXM505 | exam search | Not found |
| SGM525 | date validity | Available |
| SST510 | date validity | Available |
| TBLSTR | reference lookup | Available |
| MENU16 | output queue | Available |
| MBRGET | member utility | Available |
| ADDMBR | member utility | Available |
| ZAPMBR | member utility | Available |
| SXM618 | batch program | Available (staged in this module folder) |
| SXM618IP | notice form | Available (staged in this module folder) |
| SXM596A | overlay form | Not found |
| DEV583CL | email report | Not found |
| GETALP | candidate number lookup | Available |
| TBLF04 | state lookup | Available |

---

## 15. Reports and Outputs

- **Exam notice (per application)** -- SXM618IP, duplex, back-of-page overlay
  SXM596A (overlay not staged).
- **Email report** -- requested via DEV583CL after the print run (program not
  staged: content unable to determine from source code).
- **Work file WRKEXM** -- transient internal output, deleted after the job.

---

## 16. Security and Authorisation

Standard S500-series pattern: RTVUSRPRF in the CLP, SGM580 call with
environment 'SCH', program name 'SXM623', user, menu authority, school number
and special level; hard stop unless cancel code 'OK'. No further in-program
security checks are evident in the staged source.

---

## 17. Error Handling

All user-facing errors are input-validation errors raised on Cmd 05 and
displayed on the screen (Section 10). Batch-phase failures (missing schedule,
missing address) result in the application being skipped rather than an error
message. No log or audit write is performed by this module.

---

## 18. Modification History

- Change code 09032C: SCHUAL chain and SGM527 call commented out in
  SXM623.RPG (lines 131-143); the error-27 check on the OUTCDA indicator
  remains in the source. Recorded per the modification policy; runtime effect
  of the orphaned check: unable to determine from source code.
- No further change-log entries beyond the staged source headers were recorded
  in this documentation pass.

---

## 19. Call Hierarchy (mermaid source)

```mermaid
flowchart TD
    SXM623CL[SXM623CL controller] --> SGM580[SGM580 authorisation]
    SXM623CL --> SXM623[SXM623 screen program]
    SXM623CL --> MBRGET[MBRGET member utility]
    SXM623CL --> ADDMBR[ADDMBR member utility]
    SXM623CL --> SXM618JQ[SBMJOB SXM618JQ]
    SXM623 --> SGM526[SGM526 store search]
    SXM623 --> SXM505[SXM505 exam search]
    SXM623 --> SGM525[SGM525 date validity]
    SXM623 --> SST510[SST510 date validity]
    SXM623 --> TBLSTR[TBLSTR lookup]
    SXM618JQ --> MENU16[MENU16 output queue]
    SXM618JQ --> SXM618[SXM618 batch program]
    SXM618JQ --> DEV583CL[DEV583CL email report]
    SXM618JQ --> ZAPMBR[ZAPMBR cleanup]
    SXM618 --> GETALP[GETALP candidate number]
    SXM618 --> TBLF04[TBLF04 state lookup]
```

---

## 20. Component Graph (mermaid source)

```mermaid
flowchart TD
    subgraph Screen Layer
        SXM623FM[SXM623FM display file]
        SXM623[SXM623 RPG]
    end
    subgraph Screen Data
        SGMEXML1[SGMEXML1 store master]
        SGMGRDL1[SGMGRDL1 grade master]
        SXMEAPL4[SXMEAPL4 applications]
        WRKEXM[WRKEXM work file]
    end
    subgraph Batch Layer
        SXM618JQ[SXM618JQ job]
        SXM618[SXM618 batch program]
        SXM618IP[SXM618IP notice form]
    end
    subgraph Batch Data
        SXMSDDL1[SXMSDDL1 schedule line]
        SXMSDH[SXMSDH schedule header]
        SSTMST[SSTMST student master]
        SST508[SST508 student status]
        MKTCIDL1[MKTCIDL1 marketing]
        ECMMBR[ECMMBR membership]
        SXMCAN[SXMCAN candidate]
        SUBJECTS[SXMESJL2 / SXMMSJ / SXMSTD subjects]
        TBLF04[TBLF04 state reference]
    end
    SXM623FM -- bound to --> SXM623
    SXM623 -- reads --> SGMEXML1
    SXM623 -- reads --> SGMGRDL1
    SXM623 -- reads --> SXMEAPL4
    SXM623 -- writes --> WRKEXM
    SXM618JQ -- starts --> SXM618
    SXM618 -- reads --> WRKEXM
    SXM618 -- prints --> SXM618IP
    SXM618 -- reads --> SXMSDDL1
    SXM618 -- reads --> SXMSDH
    SXM618 -- reads --> SSTMST
    SXM618 -- reads --> SST508
    SXM618 -- reads --> MKTCIDL1
    SXM618 -- reads --> ECMMBR
    SXM618 -- reads --> SXMCAN
    SXM618 -- reads --> SUBJECTS
    SXM618 -- reads --> TBLF04
```

---

## 21. Technical Observations

- Orphaned error-27 check (OUTCDA IFNE 'Y') left active after the SCHUAL
  chain and SGM527 call were commented out (change 09032C). Flagged for
  review: the runtime effect cannot be determined from source code because the
  chain that would load the indicator is inactive.
- The screen program writes no print output itself; all printing happens in
  the submitted batch job.
- DLYJOB 15 in SXM618JQ is a fixed settle delay before the email report; its
  business necessity is not documented in source.

---

## 22. Appendix A -- Dependency Availability

| Dependency | Availability |
|---|---|
| SGM580 | Available |
| SGM526 | Available (SCSRC path per placeholder header) |
| SGM525 | Available |
| SST510 | Available |
| TBLSTR | Available |
| MENU16 | Available |
| MBRGET | Available |
| ADDMBR | Available |
| ZAPMBR | Available |
| GETALP | Available |
| TBLF04 | Available |
| SXM618 | Available (staged, this module) |
| SXM618IP | Available (staged, this module) |
| SXM505 | Not found |
| SXM596A | Not found |
| DEV583CL | Not found |

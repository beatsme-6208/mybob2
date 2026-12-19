# SXM561 -- Exam Result Analysis Report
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

The Exam Result Analysis Report module (S509) allows examination staff to
select a school, examination period, exam code and an optional teaching
teacher (YMS or non-YMS) or examiner, choose the analysis view, and submit a
batch job that prints one of four result analysis reports: by exam grade
(SXM562), by teaching teacher (SXM569), by examiner (SXM573), or by all
examiners with all grades broken by exam date (SXM570). Each batch job runs
on a private work file so concurrent runs do not interfere. Access is
controlled by SGM580 plus an active school authorisation check (SCHUAL).

---

## 2. Program Overview

| Item | Value |
|---|---|
| Controller | SXM561CL (CL) |
| Program | SXM561 (OPM RPG) |
| Display file | SXM561FM (single screen) |
| Batch job | SXM561JQ (CL) |
| Report programs | SXM562 (RTYPE '1'), SXM569 (RTYPE '2'), SXM573 (RTYPE '3'), SXM570 (RTYPE '4') |
| Print files | SXM562RP, SXM569RP, SXM573RP, SXM570RP |
| Work files | WRKEAN (base), WRKEANL1 / WRKEANL2 / WRKEANL3 (linked members) |
| Input files (screen) | SCHUAL, SXMEAPL2, SGMEXML1, SGMGRD, STCMST, SXMTCH, SXMENR, TBLSTR, TBLFLD, MENUCTL |
| Output files | WRKEAN (written by the report programs in the batch job) |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Store, Cmd 03 Srch Exam, Cmd 04 Srch YMS Tchr, Cmd 05 Srch NonYMS Tchr, Cmd 06 Srch Examiner, Cmd 07 Accept Print |

---

## 3. Functional Specification

### 3.1 Screen fields (SXM561FM)

| Field | Input / Output | Notes |
|---|---|---|
| Date / Time | O | system date and time header |
| School / Store | I | centre (SGM526 search via Cmd 02) |
| Examination Period (YYYYMM) | I | period of the analysis |
| Examination Code | I | exam code (SXM505 search via Cmd 03) |
| Teaching Teacher# | I | YMS (Cmd 04) or non-YMS (Cmd 05) teacher |
| Teacher Type | I/O | '1' = YMS, '0' = non-YMS |
| Examiner# | I | examiner (Cmd 06 search) |
| Analysis To Be Printed By | I | default "All The Exam Grades"; options for by teaching teacher (BYTCH), by examiner (BYENR), by all examiners (BYALLE) |

### 3.2 Commands

| Cmd | Function | Behaviour |
|---|---|---|
| 01 | Return | leave the screen, no action |
| 02 | Srch Store | call SGM526 store search |
| 03 | Srch Exam | call SXM505 exam search |
| 04 | Srch YMS Tchr | call STC501; teacher type set to '1' (STCMST) |
| 05 | Srch NonYMS Tchr | call STC621; teacher type set to '0' (SXMTCH) |
| 06 | Srch Examiner | call SXM543CL; examiner resolved via SXMENR |
| 07 | Accept Print | validate; return report type to the controller |

### 3.3 Controller (SXM561CL)

1. RTVUSRPRF + SGM580 ('SCH', user, min level 1, institution, user level,
   program 'SXM561', cancel code, school, special level); end unless 'OK'.
2. CALL SXM561 with (institution, school, exam number, period, teacher,
   teacher type, examiner, report type, key flag) -- the screen program
   returns the selected values and the derived report type.
3. If key flag = 'KA' (user cancelled) end without submitting.
4. MENU16 with query 8228 to obtain the report output queue.
5. SBMJOB SXM561JQ (JOB SXM561JQ) to that queue with the full parameter set.
6. CALL MSGJOBQ 'SXM561JQ' to post the submission confirmation.

### 3.4 Batch job (SXM561JQ)

1. MBRGET -> unique member name &MBR.
2. ADDMBR WRKEAN &MBR; OVRDBF WRKEAN.
3. ADDLFMBR WRKEANL1 / L2 / L3 from WRKEAN &MBR; OVRDBF each.
4. Run exactly one report program: RTYPE '1' -> SXM562, '2' -> SXM569,
   '3' -> SXM573, '4' -> SXM570 (parameters: institution, school, exam code,
   period, teacher, teacher type, examiner).
5. ZAPMBR WRKEANL1, WRKEANL2, WRKEANL3, WRKEAN.
6. DLTOVR *ALL.

### 3.5 Report programs

| RTYPE | Program | Report title | Work member | Print file |
|---|---|---|---|---|
| 1 | SXM562 | Examination Result Analysis - By Grades | WRKEAN | SXM562RP ("Exam Result Analysis Report-By Grades") |
| 2 | SXM569 | Examination Result Analysis - By Teaching Teachers | WRKEANL1 | SXM569RP ("Exam Result Analysis Report-By Teaching Teachers") |
| 3 | SXM573 | Examination Result Analysis - By Examiner | WRKEANL2 | SXM573RP |
| 4 | SXM570 | Examination Result Analysis By All Examiner - all Grades break by Exam Date | WRKEANL3 | SXM570RP |

Each report program: SETLL/READ loop over its work member and the exam
application / result files, chain, update, write; aggregates counts (result
updates, candidates) and drives the page layout of its print file.

---

## 4. Logical Application Structure

1. **Authorisation block (CLP + screen):** SGM580 in the CLP; SCHUAL
   school authorisation check (error 3) in SXM561.
2. **Search block:** SGM526 (store), SXM505 (exam), STC501 (YMS teacher),
   STC621 (non-YMS teacher), SXM543CL (examiner).
3. **Validation block:** errors 1 to 21 matrix (Section 10).
4. **Report type derivation:** RT-1 (Section 8.4).
5. **Submission block (CLP):** MENU16 (8228) + SBMJOB + MSGJOBQ.
6. **Batch block (SXM561JQ + report program):** work-file private members,
   one report program, cleanup.

---

## 5. Process Flow

### 5.1 Narrative

The controller authorises via SGM580 and ends if the cancel code is not 'OK'.
SXM561 displays the screen. The user selects school, period, exam, an
optional teacher or examiner (using the search commands) and the analysis
option. On Cmd 07 the validation matrix runs, including the SCHUAL school
authorisation check and the teacher/examiner mutual exclusion. On success the
report type is returned; if the user cancels ('KA') the controller ends.
Otherwise the controller resolves the report output queue (MENU16, 8228),
submits SXM561JQ and posts the confirmation. The job creates private
WRKEAN / WRKEANL1 / L2 / L3 members, runs the single matching report program
which aggregates the result data and prints the report, then deletes the
members and removes all overrides.

### 5.2 Process flow diagram (mermaid source)

```mermaid
flowchart TD
    A[Start SXM561CL] --> B[Read user profile RTVUSRPRF]
    B --> C[Call SGM580 with SCH and SXM561]
    C --> D{Cancel code is OK}
    D -- no --> E[End - return to menu]
    D -- yes --> F[Display SXM561FM screen]
    F --> G[Cmd 02 Srch Store via SGM526]
    G --> F
    F --> H[Cmd 03 Srch Exam via SXM505]
    H --> F
    F --> I[Cmd 04 STC501 YMS teacher, type 1]
    I --> F
    F --> J[Cmd 05 STC621 non-YMS teacher, type 0]
    J --> F
    F --> K[Cmd 06 SXM543CL examiner via SXMENR]
    K --> F
    F --> L[Cmd 07 Accept Print]
    L --> M[Validation matrix ERR1 to ERR21 incl ERR3 SCHUAL and ERR17 teacher vs examiner]
    M -- invalid --> F
    M -- valid --> N[Derive report type 1 to 4]
    N --> O{Key flag KA}
    O -- yes --> E
    O -- no --> P[MENU16 query 8228 for report queue]
    P --> Q[SBMJOB SXM561JQ, MSGJOBQ confirm]
    Q --> R[Job MBRGET, ADDMBR WRKEAN, ADDLFMBR L1 L2 L3, OVRDBF each]
    R --> S{Report type}
    S -- 1 --> T1[SXM562 by exam grade to SXM562RP]
    S -- 2 --> T2[SXM569 by teaching teacher to SXM569RP]
    S -- 3 --> T3[SXM573 by examiner to SXM573RP]
    S -- 4 --> T4[SXM570 all examiners by exam date to SXM570RP]
    T1 --> U[ZAPMBR work members, DLTOVR all]
    T2 --> U
    T3 --> U
    T4 --> U
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authorised? | SGM580 cancel code = 'OK' | continue, else end |
| School authorised? | SCHUAL chain for user + school | else error 3 |
| Teacher and examiner both set? | both present | else error 17 |
| Other field checks | validation matrix 1 to 21 | on-screen errors |
| Report type | BYTCH / BYENR / BYALLE / neither | '2' / '3' / '4' / '1' |
| Submit? | key flag not 'KA' | else end without job |
| Report program | RTYPE value | SXM562 / SXM569 / SXM573 / SXM570 |

---

## 7. State Transitions

No master-data state transitions occur. The work file WRKEAN is created,
populated by the report program and deleted within one job. All source files
are read-only for this module.

---

## 8. Business Rules

Full business rule set (identical to the Business Rules Wiki for this module).

### 8.1 Access and Authorisation

| ID | Rule |
|---|---|
| AU-1 | Before the screen is displayed, SXM561CL retrieves the user profile (RTVUSRPRF) and calls SGM580 with environment 'SCH', the user, menu authority level 1, program name 'SXM561', school number and special level. |
| AU-2 | If the cancel code from SGM580 is not 'OK', the controller ends immediately and the user is returned to the calling menu. |
| AU-3 | SXM561 additionally checks the school authorisation file (SCHUAL): the selected school must be authorised for the user; otherwise error 3. This check is ACTIVE in this module. |
| AU-4 | The program name passed to SGM580 is 'SXM561', so authorisation is maintained per program. |

### 8.2 Screen Entry and Searches

| ID | Rule |
|---|---|
| SC-1 | Single entry panel: School / Store, Examination Period, Examination Code, Teaching Teacher#, Teacher Type, Examiner#, Analysis To Be Printed By. |
| SC-2 | Cmd 02 calls SGM526 store search. |
| SC-3 | Cmd 03 calls SXM505 exam search. |
| SC-4 | Cmd 04 calls STC501 (YMS teacher); teacher type '1'; resolved against STCMST. |
| SC-5 | Cmd 05 calls STC621 (non-YMS teacher); teacher type '0'; resolved against SXMTCH. |
| SC-6 | Cmd 06 calls SXM543CL (examiner); resolved against SXMENR. |
| SC-7 | Cmd 07 validates and returns the report type to the controller. |

### 8.3 Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR3 | School authorisation via SCHUAL; unauthorised school refused. |
| V-2 | ERR17 | Teaching teacher and examiner must not both be selected. |
| V-3 | ERR1-21 | Remaining matrix codes cover required / existence checks for school, period, exam code, teacher number / type, examiner number; individual meanings follow the display-file messages and are not preserved in the staged RPG text. |

### 8.4 Report Type Derivation

| ID | Rule |
|---|---|
| RT-1 | RTYPE: neither analysis option -> '1' (by exam grade, "All The Exam Grades"); BYTCH -> '2'; BYENR -> '3'; BYALLE -> '4'. |
| RT-2 | RTYPE is returned to the controller and passed to the batch job; exactly one report program runs per RTYPE. |
| RT-3 | If the accept is cancelled (key flag 'KA'), the controller ends without submitting a job. |

### 8.5 Batch Job and Report Programs

| ID | Rule |
|---|---|
| BJ-1 | Controller: MENU16 query 8228 for the report queue; SBMJOB SXM561JQ with full parameters; MSGJOBQ confirmation. |
| BJ-2 | Job: MBRGET unique member; ADDMBR + OVRDBF WRKEAN; ADDLFMBR + OVRDBF WRKEANL1 / L2 / L3 -- private per job. |
| BJ-3 | Job runs exactly one report program by RTYPE: '1' SXM562, '2' SXM569, '3' SXM573, '4' SXM570. |
| BJ-4 | Job cleanup: ZAPMBR WRKEANL1 / L2 / L3 / WRKEAN; DLTOVR *ALL. |
| RP-1 | RTYPE '1' / SXM562 -- by exam grade; works on WRKEAN base + SXMEAPL2 / SXMEAPL3; prints SXM562RP "Exam Result Analysis Report-By Grades". |
| RP-2 | RTYPE '2' / SXM569 -- by teaching teacher; works on WRKEANL1; prints SXM569RP "Exam Result Analysis Report-By Teaching Teachers". |
| RP-3 | RTYPE '3' / SXM573 -- by examiner; works on WRKEANL2; prints SXM573RP. |
| RP-4 | RTYPE '4' / SXM570 -- by all examiners, all grades, break by exam date; works on WRKEANL3; prints SXM570RP. |
| RP-5 | Report programs aggregate into their work member (update / write) and drive the page layout of their staged print file. |

---

## 9. User Stories

Full user story set (identical to the User Stories document for this module).

### Theme A -- Access and Authorisation

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S509-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can run result analysis. | High | AU-1, AU-2 |
| US-S509-02 | As examination staff I want to run the analysis only for schools I am authorised for, so that I cannot read other schools' results. | High | AU-3 |

### Theme B -- Selecting the Analysis Scope

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S509-03 | As examination staff I want to search for the school, exam code, teachers and examiner, so that I do not have to type numbers from memory. | Medium | SC-2 to SC-6 |
| US-S509-04 | As examination staff I want the system to know whether my teacher is a YMS or non-YMS teacher, so that the analysis joins the right teacher file. | High | SC-4, SC-5 |
| US-S509-05 | As examination staff I want the system to prevent me combining a teacher and an examiner in one run, so that the report is not ambiguous. | High | V-2 |
| US-S509-06 | As examination staff I want the other required fields validated before the run is accepted, so that the batch job never fails on missing data. | High | V-3 |

### Theme C -- Choosing the Analysis View

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S509-07 | As examination staff I want the default report to show results by exam grade, so that I get the standard "All The Exam Grades" analysis without extra selection. | High | RT-1, RT-2 |
| US-S509-08 | As examination staff I want to see how results break down by teaching teacher, so that I can compare teacher outcomes. | High | RT-1, RT-2 |
| US-S509-09 | As examination staff I want to see how results break down by examiner, so that I can compare examiner outcomes. | High | RT-1, RT-2 |
| US-S509-10 | As examination staff I want a combined view of all examiners across all grades broken by exam date, so that I can review the whole cycle. | Medium | RT-1, RT-2 |

### Theme D -- Running and Receiving the Report

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S509-11 | As examination staff I want the analysis to run in a batch job, so that the screen is not blocked by a long run. | High | BJ-1 |
| US-S509-12 | As examination staff I want to run two analyses at the same time without corrupting each other, so that I am not blocked by another user's run. | High | BJ-2 |
| US-S509-13 | As examination staff I want the work files cleaned up after the run, so that stale data does not affect the next run. | Medium | BJ-4 |
| US-S509-14 | As examination staff I want to cancel the accept without running anything, so that I can abandon the operation safely. | Medium | RT-3 |

---

## 9A. Embedded ERD (Business View)

Full ERD content (identical to the ERD document for this module).

**Entities (screen phase):** School Authorisation (SCHUAL), Exam Application
(SXMEAPL2), Exam Code (SGMEXML1), Grade Master (SGMGRD), YMS Teacher
(STCMST), External Teacher (SXMTCH), Examiner Register (SXMENR), Table Field
/ Table String (TBLFLD / TBLSTR), Menu Control (MENUCTL). **Entities (batch
phase):** Result Analysis Work (WRKEAN + WRKEANL1 / L2 / L3), Exam
Application (SXMEAPL2), Exam Application level 3 (SXMEAPL3).

### 9A.1 ERD diagram (mermaid source)

```mermaid
erDiagram
    EXAM_CODE ||--o{ EXAM_APPLICATION : "applications in period"
    GRADE_MASTER ||--o{ EXAM_APPLICATION : "exam grade"
    YMS_TEACHER ||--o{ EXAM_APPLICATION : "teaches"
    EXTERNAL_TEACHER ||--o{ EXAM_APPLICATION : "teaches"
    EXAMINER_REGISTER ||--o{ EXAM_APPLICATION : "examines"
    EXAM_APPLICATION ||--o{ RESULT_ANALYSIS_WORK : "aggregated per run"
```

### 9A.2 Key entity attributes (as evidenced in staged source)

| Entity | Evidence-backed attributes |
|---|---|
| School Authorisation | user + school key; OUTCDA outcome indicator (error 3) |
| Exam Application | school + period + exam keys; exam grade SXGRDN; result fields aggregated |
| YMS / External Teacher | teacher number; joined per type '1' / '0' |
| Examiner Register | examiner number |
| Result Analysis Work | transient aggregated lines; private member per job; WRKEANL1/2/3 map to RTYPE 2/3/4 |

### 9A.3 Relationships

1. Exam Code 1..n Exam Application -- applications per exam and period.
2. Grade Master 1..n Exam Application -- exam grade per application; by-grade aggregation key.
3. YMS / External Teacher 1..n Exam Application -- teaching teacher per application; file chosen by type flag.
4. Examiner Register 1..n Exam Application -- examiner per application; by-examiner aggregation key.
5. Exam Application 1..n Result Analysis Work -- aggregated into the private work file per run; work file deleted after the job.

### 9A.4 Gaps

Search programs not staged (SGM526, SXM505, STC501, STC621, SXM543CL);
physical key fields of WRKEAN / SXMEAPL2 / SXMEAPL3 to be confirmed against
DDS; validation codes other than 3 and 17 not individually preserved.

---

## 10. Validation Rules

| Code | Field | Rule | Action on failure |
|---|---|---|---|
| ERR1-21 | all screen fields | validation matrix on Cmd 07 | on-screen error per field |
| ERR3 | School | authorised in SCHUAL for the user | on-screen error |
| ERR17 | Teacher / Examiner | not both selected | on-screen error |

Exact message texts are displayed by the display file and are not reproduced
here (not preserved in staged RPG text).

---

## 11. Business Objects

| Object | Description |
|---|---|
| Analysis Run | one school + period + exam + optional teacher / examiner + analysis option combination |
| Teacher Type | '1' YMS teacher (STCMST) or '0' non-YMS teacher (SXMTCH) |
| Report Type | '1' by exam grade, '2' by teaching teacher, '3' by examiner, '4' by all examiners (all grades, break by exam date) |
| Result Analysis Work File | transient per-job aggregation store (WRKEAN + level members) |
| Report Output Queue | resolved via MENU16 query 8228 |

---

## 12. Database Analysis

### 12.1 Screen phase (SXM561)

| File | Access | Use |
|---|---|---|
| SCHUAL | IF E K (read, keyed) | school authorisation (error 3) |
| SXMEAPL2 | IF E K (read, keyed) | application / result validation |
| SGMEXML1 | IF E K (read, keyed) | exam code validation |
| SGMGRD | IF E K (read, keyed) | grade reference |
| STCMST | IF E K (read, keyed) | YMS teacher resolution (type '1') |
| SXMTCH | IF E K (read, keyed) | non-YMS teacher resolution (type '0') |
| SXMENR | IF E K (read, keyed) | examiner resolution |
| TBLSTR / TBLFLD | IF E K (read, keyed) | reference lookups |
| MENUCTL | IF E (read, update-capable) | session control |

### 12.2 Batch phase (SXM561JQ + report programs)

| File | Access | Use |
|---|---|---|
| WRKEAN | O / UF (written by report program) | base aggregation member (RTYPE 1) |
| WRKEANL1 | UF (written by SXM569) | by teaching teacher member |
| WRKEANL2 | UF (written by SXM573) | by examiner member |
| WRKEANL3 | UF (written by SXM570) | all examiners member |
| SXMEAPL2 / SXMEAPL3 | IF (read) | application / result source data |
| SXM562RP / SXM569RP / SXM570RP / SXM573RP | O (print) | the reports |

---

## 13. Data Flow

Screen input (school, period, exam, teacher / type, examiner, analysis
option) -> validation + RTYPE -> CLP (MENU16 queue, SBMJOB, MSGJOBQ) ->
SXM561JQ (private WRKEAN members) -> report program reads SXMEAPL2 / 3 and
source references, aggregates into its work member -> print file -> ZAPMBR +
DLTOVR cleanup.

---

## 14. Interfaces and Dependencies

| Dependency | Kind | Availability |
|---|---|---|
| SGM580 | authorisation call | Available |
| MENU16 | output queue resolution | Available |
| MSGJOBQ | job submission message | Available |
| MBRGET | member utility | Available |
| ADDMBR | member utility | Available |
| ADDLFMBR | linked-member utility | Available |
| ZAPMBR | member utility | Available |
| SGM526 | store search | Available (SCSRC path per staged placeholder header; staging file is a placeholder) |
| SXM505 | exam search | Not found |
| STC501 | YMS teacher search | Not found |
| STC621 | non-YMS teacher search | Not found |
| SXM543CL | examiner search controller | Not found |
| SXM562 / SXM569 / SXM570 / SXM573 | report programs | Available (staged in this module folder) |
| SXM562RP / SXM569RP / SXM570RP / SXM573RP | print files | Available (staged in this module folder) |

---

## 15. Reports and Outputs

- **SXM562RP** -- Exam Result Analysis Report - By Grades (RTYPE '1').
- **SXM569RP** -- Exam Result Analysis Report - By Teaching Teachers (RTYPE
  '2').
- **SXM570RP** -- all examiners, all grades, break by exam date (RTYPE '4').
- **SXM573RP** -- by examiner (RTYPE '3').
- Submission confirmation message via MSGJOBQ to the user's message queue.

Layouts are as defined in the staged PRTF files.

---

## 16. Security and Authorisation

Standard S500-series pattern (RTVUSRPRF + SGM580, environment 'SCH', program
name 'SXM561', hard stop unless cancel code 'OK') plus the active SCHUAL
school-authorisation check in SXM561 (error 3). No further in-program
security checks are evident in the staged source.

---

## 17. Error Handling

User-facing errors are the validation matrix (Section 10) raised on Cmd 07
and displayed on screen. Batch-phase failures leave the work file members in
place only if the job abnormally ends before cleanup; the normal path always
zaps the members and removes overrides. No log or audit write is performed by
this module.

---

## 18. Modification History

- 05/03/2004 (TeeCH): SXM573 modified to allow printing of the analysis by
  all examiners.
- 18 Feb 2011 (TeeCH): SXM569 / SXM570 / SXM573 recompiled due to SXMTCH
  address fields changing from 30 to 40 characters.
- 30 Oct 2012 (TeeCH): SXM570 added printing logic for the second examiner
  scenario.
- 260924 (TAYLH): result update count for LG exam changed in the report
  programs (SXM562 / SXM569 headers).
- No commented-out code requiring record was identified in SXM561.RPG during
  this trace pass.

---

## 19. Call Hierarchy (mermaid source)

```mermaid
flowchart TD
    SXM561CL[SXM561CL controller] --> SGM580[SGM580 authorisation]
    SXM561CL --> SXM561[SXM561 screen program]
    SXM561CL --> MENU16[MENU16 queue query 8228]
    SXM561CL --> SXM561JQ[SBMJOB SXM561JQ]
    SXM561CL --> MSGJOBQ[MSGJOBQ confirmation]
    SXM561 --> SGM526[SGM526 store search]
    SXM561 --> SXM505[SXM505 exam search]
    SXM561 --> STC501[STC501 YMS teacher search]
    SXM561 --> STC621[STC621 non-YMS teacher search]
    SXM561 --> SXM543CL[SXM543CL examiner search]
    SXM561JQ --> MBRGET[MBRGET]
    SXM561JQ --> ADDMBR[ADDMBR WRKEAN]
    SXM561JQ --> ADDLFMBR[ADDLFMBR L1 L2 L3]
    SXM561JQ --> SXM562[SXM562 RTYPE 1]
    SXM561JQ --> SXM569[SXM569 RTYPE 2]
    SXM561JQ --> SXM573[SXM573 RTYPE 3]
    SXM561JQ --> SXM570[SXM570 RTYPE 4]
    SXM561JQ --> ZAPMBR[ZAPMBR cleanup]
```

---

## 20. Component Graph (mermaid source)

```mermaid
flowchart TD
    subgraph Screen Layer
        SXM561FM[SXM561FM display file]
        SXM561[SXM561 RPG]
    end
    subgraph Screen Data
        SCHUAL[SCHUAL school authorisation]
        SXMEAPL2[SXMEAPL2 applications]
        SGMEXML1[SGMEXML1 exam code]
        SGMGRD[SGMGRD grade master]
        STCMST[STCMST YMS teacher]
        SXMTCH[SXMTCH external teacher]
        SXMENR[SXMENR examiner register]
    end
    subgraph Batch Layer
        SXM561JQ[SXM561JQ job]
        SXM562[SXM562 by grade]
        SXM569[SXM569 by teacher]
        SXM573[SXM573 by examiner]
        SXM570[SXM570 all examiners]
    end
    subgraph Batch Data
        WRKEAN[WRKEAN work file + L1 L2 L3]
        SXMEAPL3[SXMEAPL3 result detail]
        PRTF[SXM562RP / SXM569RP / SXM570RP / SXM573RP]
    end
    SXM561FM -- bound to --> SXM561
    SXM561 -- reads --> SCHUAL
    SXM561 -- reads --> SXMEAPL2
    SXM561 -- reads --> SGMEXML1
    SXM561 -- reads --> SGMGRD
    SXM561 -- reads --> STCMST
    SXM561 -- reads --> SXMTCH
    SXM561 -- reads --> SXMENR
    SXM561JQ -- starts --> SXM562
    SXM561JQ -- starts --> SXM569
    SXM561JQ -- starts --> SXM573
    SXM561JQ -- starts --> SXM570
    SXM562 -- works on --> WRKEAN
    SXM569 -- works on --> WRKEAN
    SXM573 -- works on --> WRKEAN
    SXM570 -- works on --> WRKEAN
    SXM562 -- reads --> SXMEAPL3
    SXM562 -- prints --> PRTF
    SXM569 -- prints --> PRTF
    SXM573 -- prints --> PRTF
    SXM570 -- prints --> PRTF
```

---

## 21. Technical Observations

- The SCHUAL school authorisation check is ACTIVE in SXM561 (error 3); the
  same check is commented out in SXM623 (S508). The two modules are
  inconsistent on this control -- flagged for review.
- The per-job private work-file member pattern (MBRGET + ADDMBR + ADDLFMBR +
  OVRDBF) is the concurrency mechanism; no locks are used.
- SXM570 has the most modification history of the four report programs
  (2011 recompile, 2012 second-examiner printing logic).
- The screen program opens both teacher files and the examiner register even
  though only the selected reference type is used per run.

---

## 22. Appendix A -- Dependency Availability

| Dependency | Availability |
|---|---|
| SGM580 | Available |
| MENU16 | Available |
| MSGJOBQ | Available |
| MBRGET | Available |
| ADDMBR | Available |
| ADDLFMBR | Available |
| ZAPMBR | Available |
| SGM526 | Available (SCSRC path per placeholder header) |
| SXM562 / SXM569 / SXM570 / SXM573 | Available (staged, this module) |
| SXM562RP / SXM569RP / SXM570RP / SXM573RP | Available (staged, this module) |
| SXM505 | Not found |
| STC501 | Not found |
| STC621 | Not found |
| SXM543CL | Not found |

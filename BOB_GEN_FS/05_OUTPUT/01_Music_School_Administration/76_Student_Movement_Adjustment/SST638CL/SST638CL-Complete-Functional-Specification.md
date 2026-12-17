# Student Movement Adjustment
## Complete Functional Specification

**Module:** Student Movement Adjustment
**Primary Program:** SST638CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Status:** Draft

---

## Table of Contents

1. Executive Summary
2. Scope
3. Business Context
4. User Roles and Permissions
5. System Architecture
6. Program Inventory
7. Screen Descriptions
8. Business Rules
9. User Stories
10. Process Flow
11. Component Architecture
12. Data Model
13. Validation Rules
14. Error Messages
15. External Dependencies
16. Security
17. Performance Considerations
18. Modification History
19. Known Gaps and Risks
20. Appendix A - Dependency Table

---

## Section 1: Executive Summary

Student Movement Adjustment (SST638CL) enables authorised school staff to process adjustments to student movement records. The module uses session-specific work files to stage movement data, calls the interactive RPG program (SST638) for user interaction, then passes confirmed adjustments to the backend processor SST995. A background audit job (SPM522JQ) is submitted to a configured job queue after each successful adjustment. The process loops to allow multiple adjustments per session.

---

## Section 2: Scope

**In scope:**
- Authentication and school-level access control
- Interactive selection of a student movement for adjustment
- Lesson-based adjustment calculation with date cutoff rules
- Backend processing via SST995
- Background audit trail submission via SPM522JQ

**Out of scope:**
- Creating new student movement records
- Reversing fully cancelled movements
- Credit card payment adjustments

---

## Section 3: Business Context

Student movement adjustments are required when a student's class attendance or lesson dates need to be corrected. The adjustment recalculates fees and updates the movement record. Because adjustments affect payment records, the backend processor SST995 handles all financial reconciliation. An audit file is then created in the background by SPM522JQ for financial reporting.

---

## Section 4: User Roles and Permissions

| Role | Access |
|---|---|
| School Administrator | Minimum level 1 (SGM580 SCH group) |

---

## Section 5: System Architecture

SST638CL is a CL controller program. It manages authentication, session work file lifecycle, calls the interactive RPG, the backend processor, and submits the audit background job. All work files are session-isolated using unique member names from MBRGET.

---

## Section 6: Program Inventory

| Program | Type | Description |
|---|---|---|
| SST638CL | CL | Controller: auth, work files, calls, cleanup |
| SST638 | RPG OPM | 1,642-line interactive movement adjustment |
| SST995 | RPG OPM | Backend adjustment processor |
| SPM522JQ | RPG/CL | Background audit file creation |
| MENU16 | RPG/CL | Retrieve option/job queue configuration |

---

## Section 7: Screen Descriptions

The interactive screens are defined in SST638FM. The main program SST638 uses SCRN3 (subfile). Full screen field descriptions require additional analysis of the display file and RPG source.

(green-screen title: 'STUDENT MOVEMENT ADJUSTMENT')

---

## Section 8: Business Rules

| Rule | Description | Reference |
|---|---|---|
| BR-001 | SGM580 authentication mandatory | SST638CL-Business-Rules-Wiki.md |
| BR-002 | Session work files created per transaction via MBRGET | SST638CL-Business-Rules-Wiki.md |
| BR-003 | Extended work files created for backend (Cmd 07) | SST638CL-Business-Rules-Wiki.md |
| BR-004 | Backend processor SST995 replaced *ST608 (19/06/2021) | SST638CL-Business-Rules-Wiki.md |
| BR-005 | KEY2=NK from SST995 ends processing without submitting job | SST638CL-Business-Rules-Wiki.md |
| BR-006 | Background job submitted to queue from MENU16 option 9325 | SST638CL-Business-Rules-Wiki.md |
| BR-007 | All work files cleared (ZAPMBR) before next loop | SST638CL-Business-Rules-Wiki.md |
| BR-008 | Adjustment transaction type hardcoded as 29 | SST638CL-Business-Rules-Wiki.md |
| BR-009 | Credit card payments cannot be adjusted | SST638CL-Business-Rules-Wiki.md |
| BR-010 | Lesson-based adjustment with date cutoff rules | SST638CL-Business-Rules-Wiki.md |
| BR-011 | Backward movement controlled by option 8258 | SST638CL-Business-Rules-Wiki.md |
| BR-012 | Loop returns to START after each successful cycle | SST638CL-Business-Rules-Wiki.md |

---

## Section 9: User Stories

| Story | Title | Reference |
|---|---|---|
| US-001 | Authenticate and Select a Student Movement Record | SST638CL-User-Stories.md |
| US-002 | Process a Student Movement Adjustment | SST638CL-User-Stories.md |
| US-003 | Confirm Adjustment and Submit Background Job | SST638CL-User-Stories.md |

---

## Section 10: Process Flow

```mermaid
flowchart TD
    A[SST638CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{CANCOD=OK}
    C -- No --> Z[End]
    C -- Yes --> D[START: MBRGET unique member]
    D --> E[ADDMBR WRKSST OVRDBF]
    E --> F[Call SST638 interactive]
    F --> G{KEY1}
    G -- KA=Exit --> H[Cleanup WRKSST - End]
    G -- KG=Proceed --> I[Create WRKMPY WRKPAY WRKSCH WRKDBT members]
    I --> J[Call SST995 backend]
    J --> K{KEY2}
    K -- NK=Fail --> L[DLTOVR - End]
    K -- OK --> M[MENU16 option 9325 get job queue]
    M --> N[SBMJOB SPM522JQ]
    N --> O[ZAPMBR all work files]
    O --> D
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 11: Component Architecture

```mermaid
flowchart LR
    SST638CL --> SGM580
    SST638CL --> MBRGET
    SST638CL --> ADDMBR
    SST638CL --> ADDLFMBR
    SST638CL --> ZAPMBR
    SST638CL --> SST638[SST638 RPG]
    SST638CL --> SST995
    SST638CL --> MENU16
    SST638CL --> SPM522JQ
    SST638 --> SSTMST[(Student Master)]
    SST638 --> SSTMTM[(Movement Master)]
    SST638 --> SGMCLS[(Class Master)]
    SST638 --> SPMPYH[(Payment Header)]
    SST638 --> ARTENDL6[(Attendance Record)]
```

**Diagram Placeholder:**
![Component Graph](diagrams/fig2_component_graph.jpg)

---

## Section 12: Data Model

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read | Student Number |
| Movement Master | SSTMTM | Read | Student + Class + Date |
| Class Master | SGMCLS | Read | Class Number |
| Payment Header | SPMPYH | Read | Invoice Number |
| Attendance Record | ARTENDL6 | Read | Student + Class + Date |
| Invoice Header | SPMIVHL2 / SPMIVD | Read | Invoice Number |
| Store Reference | TBLSTR | Read | Store Number |
| Session Work Files | WRKSST / WRKMPY / WRKPAY / WRKSCH / WRKDBT | Read/Update | Session member |

---

## Section 13: Validation Rules

Full validation rule enumeration requires complete source analysis of SST638.rpg (1,642 lines). Key known rules: credit card payment block; lesson-based date cutoff; backward movement option control; class and student existence checks.

---

## Section 14: Error Messages

ERR array defined as 40 elements x 68 characters. Full error message list requires complete source analysis. Known error message categories: class errors, early/late transaction errors, transaction type errors.

---

## Section 15: External Dependencies

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| MBRGET | Unique member name generator | Not confirmed in BIBASSRC |
| ADDMBR | Work file member creator | Not confirmed in BIBASSRC |
| ADDLFMBR | Logical member creator | Not confirmed in BIBASSRC |
| ZAPMBR | Work file member cleaner | Not confirmed in BIBASSRC |
| SST995 | Backend adjustment processor | Available |
| SPM522JQ | Background audit job | Available |
| MENU16 | Option/job queue config retrieval | Available |
| SSTMST | Student master | Available |
| SSTMTM | Movement master | Available |
| SGMCLS | Class master | Available |
| SPMPYH | Payment header | Available |
| ARTENDL6 | Attendance record | Available |

---

## Section 16: Security

SGM580 authentication with SCH group, minimum level 1. School number returned in &STRNUM and passed to SST638.

---

## Section 17: Performance Considerations

Session work files are created and destroyed per transaction cycle, ensuring no cross-session data contamination. ZAPMBR must succeed before reuse; failure would leave stale data.

---

## Section 18: Modification History

| Date | Author | Description |
|---|---|---|
| 27/11/2002 | Janice Tay | Program created |
| 27/11/2003 | TAYLH | Show reserved quantity in SCRN02 |
| 15/07/2004 | TAYLH | Option 8258 for backward movement control |
| 12/03/2007 | TAYLH | Prompt for lesson dates (8th, 15th, 22nd, last) |
| 09/07/2007 | TAYLH | Recompile - ARTEND new field |
| 04/03/2008 | TAYLH | Adjustment by lesson; end date >= 3rd lesson |
| 26/11/2008 | TAYLH | Adj by lesson <= sys month except 15th; receipt cancel check |
| 27/11/2008 | TAYLH | Recompile - invoice header new field Str# |
| 02/07/2009 | TAYLH | Add WRKPAYL1 for SPM844; WRKDBTL7 for SPM023 |
| 04/02/2014 | TAYLH | Adj by lesson for total lessons/mth not 4 |
| 28/05/2020 | TAYLH | Block credit card payment adjustment |
| 14/10/2020 | TAYLH | Amend lesson computation |
| 14/06/2021 | TAYLH | Amend lesson computation logic |
| 18/06/2021 | TAYLH | 3rd lesson end date changed to 25th |
| 19/06/2021 | TAYLH | CLP: change backend from *ST608 to SST995 |
| 29/06/2021 | TAYLH | Block new credit card payment type |
| 24/01/2022 | TAYLH | Allow end date month > sys month if end day > 25 |
| 19/11/2024 | TAYLH | Restore 3 lessons/mth check end >= 15 |
| 21/04/2026 | TAYLH | 4-lesson dates: 8th, 15th, 26th, last |
| 29/04/2026 | TAYLH | Allow start > 25 if start date = end date |

---

## Section 19: Known Gaps and Risks

| Gap | Risk |
|---|---|
| MBRGET / ADDMBR / ZAPMBR not confirmed in BIBASSRC | Program fails at startup |
| Full validation rules not enumerated | 1,642-line RPG requires full analysis |
| Lesson computation changed 10+ times | Historical adjustments may not match current rules |

---

## Appendix A: Dependency Table

| Program | Description | Location | Availability |
|---|---|---|---|
| SGM580 | Authentication | BIBASSRC/SCSRC | Available |
| MBRGET | Member name generator | BIBASSRC | Not confirmed |
| ADDMBR | Work file member create | BIBASSRC | Not confirmed |
| ADDLFMBR | Logical member create | BIBASSRC | Not confirmed |
| ZAPMBR | Work file member clear | BIBASSRC | Not confirmed |
| SST995 | Backend processor | BIBASSRC/SCSRC | Available |
| SPM522JQ | Audit background job | BIBASSRC/SCSRC | Available |
| MENU16 | Option config retrieval | BIBASSRC/SCSRC | Available |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**

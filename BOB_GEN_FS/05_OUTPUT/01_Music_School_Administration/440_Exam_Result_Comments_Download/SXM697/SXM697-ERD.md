# Exam Result/Comments Download
## Entity Relationship Diagram (Business View)
> **Module:** Exam Result/Comments Download (SXM697CL / SXM697)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMEXM (via SGMEXML1), WRKDPT, MENUCTL, MENUPRF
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
| Examination Master | SGMEXM (logical SGMEXML1) | Exam code | Validation of the entered exam code; exam number and name |
| Download Selection | WRKDPT (session member) | Exam number | Records the exam code selected for download; handed to job SXM698JQ |
| Menu Control | MENUCTL | Control record | Screen header/footer text |
| Menu Profile | MENUPRF | User id | Signed-on user number (resolved but unused for checks) |

## 2. ERD Diagrams

### Figure 4 -- Exam Result/Comments Download (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINATION_MASTER ||--o| DOWNLOAD_SELECTION : "selected for download"
    MENU_PROFILE ||--|| SCREEN_SESSION : "session user resolved"
    EXAMINATION_MASTER {
        string ExamCode "entered code, validated"
        string ExamNumber "written to selection"
        string ExamName "shown on screen"
    }
    DOWNLOAD_SELECTION {
        string ExamNumber "key, written once per code"
        string SelectionFlag "Y when a code was selected"
        string DeptFields "zeroed, purpose undocumented"
    }
    MENU_PROFILE {
        string UserId "signed-on user"
        string UserNumber "resolved, unused"
    }
    SCREEN_SESSION {
        date ExamPeriod "YYYYMM, validated"
        date RunDate "optional schedule date"
        time RunTime "optional schedule time"
        string ReturnCode "CANCEL or ACCEPT"
    }
```

## 3. Entity Definitions

### 3.1 Examination Master (SGMEXM via SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| Exam code | Char (8) | Entered value; chained for existence validation |
| Exam number | Numeric | Written to the download selection on Accept |
| Exam name | Char (40) | Shown beside the code field |

### 3.2 Download Selection (WRKDPT)

| Field | Type | Business meaning |
|---|---|---|
| Exam number | Numeric | Key; a row is written only when not already present |
| Selection flag | Char | 'Y' when a single code was selected, 'N' when blank (all) |
| Department / sub-department / class fields | Numeric | Written as zero; intended purpose unable to be determined from source code |
| Member name | (override) | One private member per session; zapped on Cancel |

### 3.3 Menu Control (MENUCTL) / Menu Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Controller / screen text | Char | Screen strip and footer |
| User id / user number | Char / Numeric | Signed-on user resolution; no check uses it in this module |

## 4. Relationship Descriptions

- Each selected **Exam Code** from the **Examination Master** produces at most one
  **Download Selection** row (chain-before-write on the exam number).
- The **Download Selection** member is consumed by the submitted job SXM698JQ (not staged);
  the hand-off is by member name passed as a parameter.
- The **Menu Profile** user is resolved at start-up but no relationship beyond resolution is
  exercised.

## 5. Key Design Notes

- WRKDPT is the only update file, and it is overridden to a session-private member created
  by the CLP (MBRGET / ADDMBR / OVRDBF); Cancel zaps it (ZAPMBR).
- The program is a pure selection/submission front-end: it writes no exam data itself.
- Multi-exam mode (flag 'Y' returned by SXM566) bypasses the local work-file write entirely.

## 6. Known Gaps and Migration Notes

- SGMEXM, WRKDPT, MENUCTL and MENUPRF physical definitions are not staged; field meanings are
  inferred from usage. Full layouts: "Unable to determine from source code."
- SXM698JQ and SXM566 are not staged; the download job and multi-select search are
  undocumented.
- MBRGET / ADDMBR / ZAPMBR are placeholder-staged and classified Not found per batch rules.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources |
# Extract 6/12 Months Teaching Hours
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Extract 6/12 Months Teaching Hours module (STC664CL / STC664) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

STC664 is the interactive SELECTION screen of a batch reporting pair. The user defines
the scope of a teaching-hours extract (school base, course base, report month as at,
and a 6-month vs 12-month option) and optionally a scheduled run date/time. On accept,
the controller submits the batch job STC665JQ to a job queue chosen interactively; the
actual extraction happens in that batch job, whose source was not found locally. The
module is structurally a sibling of STC673 (Extract Teacher Info & 6 Mths Tching Avg)
with the date-range filters replaced by the 6/12-month option.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the staged source does not prove the behaviour.

---

## 1. Module Summary

| Item | Value |
|---|---|
| Screen title | 'Extract 6/12 Months Teaching Hours' (compile-time title record) |
| Programs | STC664CL (controller), STC664 (selection screen) |
| Created | Janice Tay, 24 Jul 2006; stamps 060312 TAYLH (school-authority check) and 281112 TAYLH (6/12-month option) |
| Interactive screen | STC664FM SCRN1 (single screen, no subfile) |
| Batch job submitted | STC665JQ (not found locally) via SBMJOB, optionally scheduled |
| Work files | WRKDPT (course-base selections), WRKDLC (school selections) -- multi-member, per-run member |
| Job queue selection | MENU16 option 9322 returns the job queue name |
| Authentication | NONE in the staged controller -- see section 7 and FS Technical Observations |

---

## 2. Source Files Reviewed

| File | Type | Lines | Notes |
|---|---|---|---|
| STC664CL.CLP | CLP | 74 | Work-member setup, call STC664, submit STC665JQ; no auth call present |
| STC664.RPG | OPM RPG | 483 | Selection screen, validation, work-file writes; staged capture ends inside ERR table (message 12 of 14 slots) |
| STC664FM.DSPF | DDS DSPF | 105 | SCRN1; includes the Option field (1 = 6 Months, 2 = 12 Months); DDS TEXT still reads 'Event performance reporting selection screen' (reused screen) |

---

## 3. Work Members, Submission, and Cancellation

| Rule | Description | Source |
|---|---|---|
| BR-001 | The staged controller performs NO user authentication: it goes straight from program start to work-member setup. (Project notes record an SGM580 auth quirk for this family with PRGNM 'SWS556', but no SGM580 call exists in the staged STC664CL.CLP.) | STC664CL.CLP lines 30-37 |
| BR-002 | Each run gets its own work member: MBRGET generates a member name; ADDMBR creates members in both work files (WRKDPT, WRKDLC); both files are overridden to that member for the interactive session. | STC664CL.CLP lines 30-34 |
| BR-003 | If the user cancels (F3), the controller zaps (clears) both work members before ending -- no partial selections survive a cancelled run. | STC664CL.CLP lines 39-41, 72-74 |
| BR-004 | On accept, all overrides are deleted and the batch job STC665JQ is submitted with the month-as-at, school flag, base flag, the 6/12-month option, and the work member name. | STC664CL.CLP lines 47-70 |
| BR-005 | If a Run at Date was given, the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted to run immediately. Either way MSGJOBQ confirms the submission. | STC664CL.CLP lines 57-70 |
| BR-006 | The job queue is chosen interactively: MENU16 is called with option value 9322 and the returned queue name is used for SBMJOB. | STC664CL.CLP lines 48-52 |

---

## 4. Selection Screen Rules

### 4.1 Scope Fields

| Rule | Description | Source |
|---|---|---|
| BR-007 | School Base: blank means all authorised schools (screen description 'Blank = all authorised schools'). An entered school number must exist in the school directory (ERR,1 "School selected does not exist.") and the user must be authorised for it (SGM527 check; ERR,10 "You are not authorised to access this school."). Note: the SCHUAL file definition and the authority-check lines carry change-tracking/comment markers in the staged source (see section 7). | STC664.RPG lines 372-405 |
| BR-008 | Course Base: blank means all (screen description 'Blank = all'). An entered course base number must exist in the base master (ERR,9 "Course Base selected does not exist."). | STC664.RPG lines 409-424 |
| BR-009 | Report Month As At (YYYYMM) is pre-filled with the current system year-month at startup; it must not be blank (ERR,6), must be a valid month (ERR,7), and must not be later than the current system month (ERR,8). | STC664.RPG lines 455-461, 116-159 |
| BR-010 | Option (added by stamp 281112): must be '1' (6 Months Teaching Hours) or '2' (12 Months Teaching Hours); anything else gives ERR,12 "Pls enter 1 or 2 for your option." | STC664.RPG lines 160-166; STC664FM lines 98-105 |

### 4.2 Multi-Selection

| Rule | Description | Source |
|---|---|---|
| BR-011 | Cmd 03 (Multi School) opens the school multi-selection subfile (SST632), which writes the chosen schools straight into the run's WRKDLC member; the single-entry school field is then write-protected and shows 'Multi-selected'. | STC664.RPG lines 79-93 |
| BR-012 | Cmd 04 (Multi Course Base) opens the course-base multi-selection (SST681), which writes the chosen bases into the run's WRKDPT member; the single-entry course-base field is write-protected and shows 'Multi-selected'. | STC664.RPG lines 95-110 |
| BR-013 | Single school selection: the school is written to WRKDLC only if not already present; the school flag becomes 'Y'. A blank school now sets the flag to 'N' (a 2024 change replaced the earlier 'A' = all-schools behaviour, which is commented out). | STC664.RPG lines 294-327 |
| BR-014 | Single course-base selection: the base is written to WRKDPT (with department/class sub-fields zeroed) only if not already present; the flag becomes 'Y'. Blank sets the flag to 'N' (same 2024 change as BR-013). | STC664.RPG lines 329-367 |

### 4.3 Scheduling

| Rule | Description | Source |
|---|---|---|
| BR-015 | Run at Date and Run at Time may both be blank (run immediately). If the date is given: it must be valid (ERR,2), within the valid year range, and cannot be before the current date (ERR,3 "Run at Date cannot be before Current Date."). | STC664.RPG lines 172-237 |
| BR-016 | Run at Time: required whenever the run is scheduled (ERR,4 "Run at Time can only be 0 if the Run at Date is blank."); must be a valid HH:MM:SS value (ERR,5); if the run is scheduled for today, the time must be later than the current system time (ERR,5). | STC664.RPG lines 239-276 |

### 4.4 Identity and Exit

| Rule | Description | Source |
|---|---|---|
| BR-017 | The acting user's number comes from the job's user profile mapped through MENUPRF; unmapped profiles get zero (which fails school-authority checks). | STC664.RPG lines 60-62 |
| BR-018 | F3 (Cancel) returns 'CANCEL  ' to the controller; Cmd 07 (Accept) with all validations passing writes the work-file selections and returns 'ACCEPT  '. | STC664.RPG lines 73-76, 280-285 |
| BR-019 | Message ERR,11 "At least one report must be selected." is defined but never referenced in the staged STC664 logic. Unable to determine from source code where it is used. | STC664.RPG line 482 |

---

## 5. Process Flow (Summary)

```mermaid
flowchart TD
    A[Menu option selected] --> B[Create run work members and override files]
    B --> C[Selection screen, month prefilled with current month]
    C --> D{User action}
    D -- Cmd 03 --> E[Multi school selection writes WRKDLC]
    E --> C
    D -- Cmd 04 --> F[Multi course base selection writes WRKDPT]
    F --> C
    D -- Cmd 01 --> G[Cancel, zap work members]
    G --> H[End]
    D -- Cmd 07 --> I{Validate school, base, month, option, run at}
    I -- error --> C
    I -- ok --> J[Write single selections to work members]
    J --> K[Choose job queue and submit STC665JQ]
    K --> H
```

---

## 6. Validation Rules Summary

| ID | Field | Rule | Message |
|---|---|---|---|
| V-001 | School Base | Must exist in school directory | ERR,1 |
| V-002 | School Base | User must be authorised (SGM527) | ERR,10 |
| V-003 | Course Base | Must exist in base master | ERR,9 |
| V-004 | Month As At | Must not be blank | ERR,6 |
| V-005 | Month As At | Must be valid YYYYMM | ERR,7 |
| V-006 | Month As At | Must not exceed system month | ERR,8 |
| V-007 | Option | Must be 1 or 2 | ERR,12 |
| V-008 | Run at Date | Invalid date | ERR,2 |
| V-009 | Run at Date | Not before current date | ERR,3 |
| V-010 | Run at Time | Required when date given | ERR,4 |
| V-011 | Run at Time | Valid HH:MM:SS; future if today | ERR,5 |

ERR array has 14 slots; the staged capture shows messages 01-12 only. Unable to
determine from source code whether messages 13-14 exist in the live source.

---

## 7. Known Gaps and Notes

| Item | Note |
|---|---|
| No authentication in staged controller | STC664CL.CLP contains no RTVUSRPRF/SGM580 call, unlike every sibling module. Project notes (AGENTS.md) mention an SGM664CL auth quirk passing PRGNM 'SWS556' to SGM580, which does NOT match the staged source. The live controller should be re-read to confirm whether auth exists there. |
| Batch job not staged | STC665JQ (the actual extraction/report program) was not found in local staging. The extraction logic, the 6-vs-12-month computation, and output are NOT documented here. |
| Authority-check ambiguity | Change-tracking artifacts surround the SCHUAL chain and the SGM527 school-authority check (stamps 060312 / 06032C / 24076C; the SCHUAL file definition line is commented out). The SGM527 call and ERR,10 appear to be intended active, but the exact state cannot be fully resolved from the fixed-format capture. Unable to determine from source code for the residual lines. |
| Truncated ERR table | ERR array declares 14 slots; the staged capture ends after message 12 and the file has no closing records. |
| Reused screen text | The DDS TEXT attribute still reads 'Event performance reporting selection screen' -- reused display file; the compile-time title record supplies the real title. |
| 'A' (all) behaviour removed | The 24076 change replaced flag 'A' (all schools / all bases when blank) with 'N'; the old blocks are commented out, not removed. |
| MBRGET / ADDMBR / ZAPMBR | Library UNKNOWN per the batch rules -- marked "Not found" until confirmed. |
| IDATE | Called as a program for date validation; not found in staging or the shared inventory. |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business Rules Wiki from local staged sources (Business View v2) |

---

*End of Extract 6/12 Months Teaching Hours -- Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\*

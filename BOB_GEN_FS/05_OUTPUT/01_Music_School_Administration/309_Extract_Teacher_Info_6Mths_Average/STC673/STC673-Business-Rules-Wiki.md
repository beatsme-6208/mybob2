# Extract Teacher Info & 6 Mths Tching Avg
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Extract Teacher Info & 6 Mths Tching Avg module (STC673CL / STC673) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

STC673 is the interactive SELECTION screen of a batch reporting pair. The user defines
the scope of a teacher-information / 6-month teaching-hours average extract (school
base, course base, report month as at, teacher joined/terminated date filters) and
optionally a scheduled run date/time. On accept, the controller submits the batch job
STC674JQ to a job queue chosen interactively; the actual extraction happens in that
batch job, whose source was not found locally.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the staged source does not prove the behaviour.

---

## 1. Module Summary

| Item | Value |
|---|---|
| Screen title | 'Extract Teacher Info & 6 Mths Tching Avg' (compile-time title record) |
| Programs | STC673CL (controller), STC673 (selection screen) |
| Created | Janice Tay, 16 Aug 2007; stamp 060312 TAYLH (school-authority check addition) |
| Interactive screen | STC673FM SCRN1 (single screen, no subfile) |
| Batch job submitted | STC674JQ (not found locally) via SBMJOB, optionally scheduled |
| Work files | WRKDPT (course-base selections), WRKDLC (school selections) -- multi-member, per-run member |
| Job queue selection | MENU16 option 9322 returns the job queue name |
| Data written by STC673 | Selected school / course base rows into WRKDLC / WRKDPT work members |

---

## 2. Source Files Reviewed

| File | Type | Lines | Notes |
|---|---|---|---|
| STC673CL.CLP | CLP | 101 | Auth, work-member setup, call STC673, submit STC674JQ |
| STC673.RPG | OPM RPG | 554 | Selection screen, validation, work-file writes |
| STC673FM.DSPF | DDS DSPF | 114 | SCRN1; DDS TEXT still reads 'Event performance reporting selection screen' (reused screen) |

---

## 3. Authentication, Work Members, and Cancellation

| Rule | Description | Source |
|---|---|---|
| BR-001 | School User authentication required: SGM580 with area 'SCH', the IBM i profile, minimum access level 1, program name 'STC673'. Non-'OK' cancel code ends the controller silently. | STC673CL.CLP lines 46-50 |
| BR-002 | Each run gets its own work member: MBRGET generates a member name; ADDMBR creates members in both work files (WRKDPT, WRKDLC); both files are overridden to that member for the interactive session. | STC673CL.CLP lines 55-59 |
| BR-003 | If the user cancels (F3), the controller zaps (clears) both work members before ending -- no partial selections survive a cancelled run. | STC673CL.CLP lines 64-66, 99-101 |
| BR-004 | On accept, all overrides are deleted and the batch job STC674JQ is submitted with the month-as-at, joined date, terminated date, school flag, course-base flag, and the work member name. | STC673CL.CLP lines 72-97 |
| BR-005 | If a Run at Date was given, the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted to run immediately. Either way MSGJOBQ confirms the submission. | STC673CL.CLP lines 84-97 |
| BR-006 | The job queue is chosen interactively: MENU16 is called with option value 9322 and the returned queue name is used for SBMJOB. | STC673CL.CLP lines 73-77 |

---

## 4. Selection Screen Rules

### 4.1 Scope Fields

| Rule | Description | Source |
|---|---|---|
| BR-007 | School Base: blank means all authorised schools (screen description 'Blank = all authorised schools'). An entered school number must exist in the school directory (ERR,1 "School selected does not exist.") and the user must be authorised for it (SGM527 check; ERR,10 "You are not authorised to access this school."). Note: the SCHUAL file definition and the authority-check lines carry change-tracking/comment markers in the staged source (see section 7). | STC673.RPG lines 440-473; STC673FM lines 536-538 |
| BR-008 | Course Base: blank means all (screen description 'Blank = all'). An entered course base number must exist in the base master (ERR,9 "Course Base selected does not exist."). | STC673.RPG lines 477-492 |
| BR-009 | Report Month As At (YYYYMM) is pre-filled with the current system year-month at startup; it must not be blank (ERR,6), must be a valid month (ERR,7), and must not be later than the current system month (ERR,8). | STC673.RPG lines 523-529, 116-159 |
| BR-010 | Teachers Joined After/on date is mandatory (ERR,12), must be DDMMYYYY (ERR,13), within the valid year range, and is converted to YYYYMMDD for the batch job. | STC673.RPG lines 163-196 |
| BR-011 | Teachers Terminated Before/on date is mandatory (ERR,14), must be DDMMYYYY (ERR,15), within the valid year range, and is converted to YYYYMMDD for the batch job. | STC673.RPG lines 201-234 |

### 4.2 Multi-Selection

| Rule | Description | Source |
|---|---|---|
| BR-012 | Cmd 03 (Multi School) opens the school multi-selection subfile (SST632), which writes the chosen schools straight into the run's WRKDLC member; the single-entry school field is then write-protected and shows 'Multi-selected'. | STC673.RPG lines 79-93 |
| BR-013 | Cmd 04 (Multi Course Base) opens the course-base multi-selection (SST681), which writes the chosen bases into the run's WRKDPT member; the single-entry course-base field is write-protected and shows 'Multi-selected'. | STC673.RPG lines 95-110 |
| BR-014 | Single school selection: the school is written to WRKDLC only if not already present; the school flag becomes 'Y'. A blank school now sets the flag to 'N' (a 2024 change replaced the earlier 'A' = all-schools behaviour, which is commented out). | STC673.RPG lines 362-395 |
| BR-015 | Single course-base selection: the base is written to WRKDPT (with department/class sub-fields zeroed) only if not already present; the flag becomes 'Y'. Blank sets the flag to 'N' (same 2024 change as BR-014). | STC673.RPG lines 397-435 |

### 4.3 Scheduling

| Rule | Description | Source |
|---|---|---|
| BR-016 | Run at Date and Run at Time may both be blank (run immediately). If the date is given: it must be valid (ERR,2), within the year range, and cannot be before the current date (ERR,3 "Run at Date cannot be before Current Date."). | STC673.RPG lines 236-305 |
| BR-017 | Run at Time: required whenever the run is scheduled (ERR,4 "Run at Time can only be 0 if the Run at Date is blank."); must be a valid HH:MM:SS value (ERR,5); if the run is scheduled for today, the time must be later than the current system time (ERR,5). | STC673.RPG lines 307-344 |

### 4.4 Identity and Exit

| Rule | Description | Source |
|---|---|---|
| BR-018 | The acting user's number comes from the job's user profile mapped through MENUPRF; unmapped profiles get zero (which fails school-authority checks). | STC673.RPG lines 60-62 |
| BR-019 | F3 (Cancel) returns 'CANCEL  ' to the controller; Cmd 07 (Accept) with all validations passing writes the work-file selections and returns 'ACCEPT  '. | STC673.RPG lines 73-76, 348-353 |
| BR-020 | Message ERR,11 "At least one report must be selected." is defined but never referenced in the staged STC673 logic. Unable to determine from source code where it is used. | STC673.RPG lines 349, 550 |

---

## 5. Process Flow (Summary)

```mermaid
flowchart TD
    A[Menu option selected] --> B{School user auth min level 1}
    B -- fail --> Z[Silent exit]
    B -- pass --> C[Create run work members and override files]
    C --> D[Selection screen, month prefilled with current month]
    D --> E{User action}
    E -- Cmd 03 --> F[Multi school selection writes WRKDLC]
    F --> D
    E -- Cmd 04 --> G[Multi course base selection writes WRKDPT]
    G --> D
    E -- Cmd 01 --> H[Cancel, zap work members]
    H --> Z
    E -- Cmd 07 --> I{Validate all fields}
    I -- error --> D
    I -- ok --> J[Write single selections to work members]
    J --> K[Choose job queue and submit STC674JQ]
    K --> Z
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
| V-007 | Joined date | Mandatory | ERR,12 |
| V-008 | Joined date | DDMMYYYY format | ERR,13 |
| V-009 | Terminated date | Mandatory | ERR,14 |
| V-010 | Terminated date | DDMMYYYY format | ERR,15 |
| V-011 | Run at Date | Invalid date | ERR,2 |
| V-012 | Run at Date | Not before current date | ERR,3 |
| V-013 | Run at Time | Required when date given | ERR,4 |
| V-014 | Run at Time | Valid HH:MM:SS; future if today | ERR,5 |

---

## 7. Known Gaps and Notes

| Item | Note |
|---|---|
| Batch job not staged | STC674JQ (the actual extraction/report program) was not found in local staging. The extraction logic, output, and any further validation inside the job are NOT documented here. |
| Authority-check ambiguity | The staged RPG carries change-tracking artifacts around the SCHUAL chain and the SGM527 school-authority check (stamp markers 060312 / 06032C / 24076C; the SCHUAL file definition line is commented out). The SGM527 call and ERR,10 appear to be active, but the exact active/commented state of each line cannot be fully resolved from the fixed-format capture. Unable to determine from source code for the residual lines. |
| Reused screen text | The DDS TEXT attribute still reads 'Event performance reporting selection screen' -- the display file was reused from another program; the compile-time title record supplies the real title. |
| 'A' (all) behaviour removed | The 24076 change replaced flag 'A' (all schools / all bases when blank) with 'N'; the old blocks are commented out. Blank now means "not selected" at the work-file level; "all authorised schools" remains the screen-description semantics for a blank school field. |
| MBRGET / ADDMBR / ZAPMBR | Library UNKNOWN per the batch rules -- marked "Not found" until confirmed. |
| IDATE | Called as a program for date validation; not found in staging or the shared inventory. |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business Rules Wiki from local staged sources (Business View v2) |

---

*End of Extract Teacher Info & 6 Mths Tching Avg -- Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC673_Extract_Teacher_Info_6Mths_Avg\*

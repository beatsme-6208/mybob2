# Studio UI To SI Adjustment Listing

## Entity Relationship Diagram (Business View)

> **Module:** Studio UI To SI Adjustment Listing (SPM122CL / SPM122)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SPM122CL_Studio_UI_To_SI_Adjustment_Listing)
> **Physical Files:** WRKDLC, TBLSTR, MENUPRF, MENUCTL, OPTIONS (via MENU16); SGM527 reads SCHUAL on the panel's behalf; SPM122FM is a display file (not an entity)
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
| USER | MENUPRF | User profile | Supplies the internal user number (MENUSR); silent 0 when the profile is not registered |
| USER_SCHOOL_LIST | TBLSTR | Internal user no + school no | The schools this user belongs to / may select |
| SCHOOL_AUTHORITY | SCHUAL (checked inside SGM527) | User no + school no | Y/N authority decision for an entered or picked school |
| PENDING_JOB_MEMBER | WRKDLC (member &MBR1 created per invocation) | School number | One record per selected school; the hand-off to the batch job |
| MENU_CONTROL | MENUCTL (record 1) | Control record no | Screen header/footer caption text |
| SYSTEM_OPTION | OPTIONS (read via MENU16, option 8228) | Option number | Names the job queue the report job is submitted to |
| REPORT_JOB_REQUEST | (no physical file -- parameter set + member name handed to SPM123JQ) | n/a | Month, report flags, school-mode flag, member name, schedule |

Note: this module writes only WRKDLC (the school records of the run's member).
The listing itself is produced by SPM123JQ, whose data access is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_SCHOOL_LIST : "school list rows for this user"
    USER ||--o{ SCHOOL_AUTHORITY : "authority decisions Y or N"
    USER_SCHOOL_LIST ||--o| SCHOOL_AUTHORITY : "school no checked by SGM527"
    USER ||--o{ PENDING_JOB_MEMBER : "registers picked schools per run"
    REPORT_JOB_REQUEST ||--o{ PENDING_JOB_MEMBER : "batch job reads the member named in the request"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    MENU_CONTROL ||--o| REPORT_JOB_REQUEST : "caption lines shown on the selection panel"

    USER {
        string USER_PROFILE "signed-on profile (SDS)"
        numeric MENUSR "internal user number"
    }

    USER_SCHOOL_LIST {
        numeric INUSR "internal user number"
        numeric STRNUM "school number"
        string STRNAM "school name"
    }

    SCHOOL_AUTHORITY {
        numeric QNUSR "internal user number"
        numeric QTRNUM "school number"
        string OUTCDA "Y ok N error"
    }

    PENDING_JOB_MEMBER {
        string MEMBER_NAME "member name from MBRGET"
        numeric STRNUM "selected school number"
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as character"
        string REPORT_1_FLAG "detail report"
        string REPORT_2_FLAG "summary report"
        string MULTI_FLAG "Y picked schools N all authorised"
        string SCHEDULE_DATE "6-digit system format"
        string SCHEDULE_TIME "HHMMSS"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "target job queue"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption"
        string CONTROL_LINE_2 "footer caption"
    }
```

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

The signed-on profile, chained at program start (SPM122.RPG lines 39-41). The
internal user number MENUSR drives every school check. Not-found is handled by
setting user number 0 rather than by an error message (see Known Gaps).

### 3.2 USER_SCHOOL_LIST (TBLSTR)

Keyed by (internal user number, school number); each row means "this school is
selectable by this user" and carries the school name (STRNAM) used for the
screen. Single-school validation chains here (BR-06); the SST632 picker lists
these rows as its candidates.

### 3.3 SCHOOL_AUTHORITY (SCHUAL via SGM527)

The authority decision table. This module never reads SCHUAL directly; SGM527
returns 'Y'/'N' for (user number, school number). (In the staged copy of
SST632 the direct SCHUAL chain is superseded by the SGM527 call -- change
marks 12012/18022-18023.)

### 3.4 PENDING_JOB_MEMBER (WRKDLC)

A multi-member work file. The controller creates member &MBR1 (MBRGET/ADDMBR)
and overrides WRKDLC to it; SST632 and SPM122 write one record per selected
school (the record layout carries many legacy report-flag areas, but only the
school number is maintained here -- SST632 comment: "only store field is
used"). Cancel deletes the member (ZAPMBR); accept leaves it for SPM123JQ.

### 3.5 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the panel (BR-13). Layout
maintenance happens outside this module.

### 3.6 SYSTEM_OPTION (OPTIONS via MENU16)

Option 8228 resolves to the job-queue name used for SBMJOB. The option's
storage semantics belong to MENU16/OPTIONS, not to this module.

### 3.7 REPORT_JOB_REQUEST (logical)

The parameter set SPM122CL submits with SPM123JQ: month (character), two
report flags, the school-mode flag, the member name, plus the schedule
(SCDDATE/SCDTIME) when one was entered.

## 4. Relationship Descriptions

- USER owns USER_SCHOOL_LIST rows; an entered school must match one of them
  and must also pass SCHOOL_AUTHORITY.
- A REPORT_JOB_REQUEST is bound to exactly one WRKDLC member; in single and
  multi mode that member contains the picked schools (1..n
  PENDING_JOB_MEMBER rows); in all-schools mode the member is empty and the
  mode flag is 'N'.
- SYSTEM_OPTION supplies the queue for every submission; MENU_CONTROL supplies
  the panel captions.

## 5. Key Design Notes

1. The member name is the join key between this module and SPM123JQ -- no
   other state passes between them.
2. The module writes school rows only; it never touches the business files
   behind the listing itself.
3. WRKDLC's record layout is shared by a whole family of menu-driven report
   controllers; SPM122/SST632 only maintain the school number (see file
   layout in the functional specification, section 12).

## 6. Known Gaps and Migration Notes

- SPM123JQ (unstaged) defines how PENDING_JOB_MEMBER and the flags are
  consumed and when the member is finally deleted -- "Unable to determine
  from source code."
- MENUPRF-not-found silently yields user number 0; in a rebuild this should
  be a hard error (BR-04).
- The legacy report-flag areas of WRKDLC are dead space for this module and
  can be dropped when the work file is retired.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources; first draft (register-scan semantics) discarded and rebuilt after full source re-read the same day. |
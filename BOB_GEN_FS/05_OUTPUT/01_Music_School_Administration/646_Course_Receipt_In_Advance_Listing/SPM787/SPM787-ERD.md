# Course Receipt In Advance Listing

## Entity Relationship Diagram (Business View)

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Document date | 2026-12-20 |

### Entity summary

| Entity | Source file / object | Role in this module |
|---|---|---|
| USER | Job user id (system descriptor space, not a table) | Identifies the running user; key into the user preference record |
| USER_PREFERENCE | MENUPRF | Per-user menu preference record; chained on user id at start, created if missing; supplies the user number used in the school validation key |
| SCHOOL | TBLSTR | School (store) table; existence lookup for the school number with key = user number + school number; source of the school name displayed on screen |
| SELECTED_SCHOOL | WRKDLC (per-run workfile, one member per run) | Accumulates the school numbers the accepted run must cover; one row per school; written by this program for single-school entry and consumed by the batch report |
| REPORT_RUN | Parameter handoff (not a table) | The accepted run: report date as at (YYYYMMDD), report 1 flag, report 2 flag, multiple-school flag, workfile member name; carried by parameters from SPM787 to SPM787CL to SPM788JQ as job RA_RPT |

Relationships (as evidenced in the staged source):
- USER_PREFERENCE is keyed 1:1 on USER (chain on user id; record added when
  missing).
- The SCHOOL existence lookup in this module uses the composite key
  (user number from USER_PREFERENCE, school number); each user number can
  therefore relate to many SCHOOL rows.
- SELECTED_SCHOOL holds one row per school number written for a run; each row
  references a SCHOOL row by school number.
- REPORT_RUN references the SELECTED_SCHOOL set via the workfile member name
  it carries, and is handed to the batch report job RA_RPT.

Note: SCHUAL (sales team / staff file) belongs to the disabled authorization
design (SGM527 call commented out) and is not an active entity of this
module; see Business Rules wiki BR-03 / S8.

### Mermaid ER diagram

```mermaid
erDiagram
    USER {
        char user_id "job user id from system descriptor space"
    }
    USER_PREFERENCE {
        char user_id "key"
        char user_number "used in school chain key"
    }
    SCHOOL {
        numeric school_number "school / store number"
        char school_name "displayed on screen"
        char user_number "chain key part"
    }
    SELECTED_SCHOOL {
        numeric school_number "one row per school for this run"
        char workfile_member "per-run WRKDLC member"
    }
    REPORT_RUN {
        numeric report_date_as_at "YYYYMMDD numeric"
        char report_1_flag "X or blank"
        char report_2_flag "X or blank"
        char multiple_school_flag "Y specific set, N all"
        char workfile_member "member name passed to job"
    }

    USER_PREFERENCE }o--|| USER : "keyed on user id"
    USER_PREFERENCE ||--o{ SCHOOL : "lookup key user number plus school number"
    SCHOOL ||--o{ SELECTED_SCHOOL : "school number recorded for run"
    REPORT_RUN ||--o{ SELECTED_SCHOOL : "run reads school set by member name"
```

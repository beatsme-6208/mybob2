# Unearned Income Listing -- Entity Relationship Diagram

Module S645 | Program SPM781 with controller SPM781CL | v2 Business View

Entities are derived from the files declared by SPM781, its controller, and the staged authorization/selection utilities (SGM527, SST632) that this module calls. File names in brackets are the IBM i source file names; attribute names follow the source.

## Entities

### USER_PROFILE
The signed-on user, taken from the job descriptor (user id). All per-user records in this module are keyed by it.

- user_id (PK)

### MENUPRF
Per-user menu preference file. One record per user id. Its user number field is the value used as the user number for the shared school-authorization check (SGM527); absence results in a zero user number, which fails the check for every specific school.

- user_id (PK)
- user_number (5-digit user number; source of the user number passed to SGM527)

### MENUCTL
Menu control file, treated as a single control record in this module. Supplies the screen centre title, control string, and the screen text literals (screen title, school hints, error messages).

- centre_title
- control_string
- text_literals (screen title, school hints, error messages)

### SCHOOL
School (store) table (file TBLSTR). Rows are keyed by school number only. Provides the school name shown on the screen. The user number is not part of this key; it is passed separately to the shared authorization check.

- school_no (PK)
- school_name

### SCL_AUTH
School-user authorization file (file \*SCHUAL). Explicit user-to-school grants. Declared by SPM781 but, in the current source, all access code for it is commented out; the file is still consulted by the shared authorization check SGM527.

- user_no (PK, part 1)
- school_no (PK, part 2)

### SALES_TEAM
Sales team/staff file (file MKTSLP, used by SGM527). One row per user per sales team/staff entry, with an authority type. Only the chain type ("C") is active in the current SGM527 source; region, district and store type checks are commented out.

- user_no (PK, part 1)
- team_no (PK, part 2)
- authority_type (C, R, D, S)

### SCHOOL_XREF
School cross-reference file (file TBLSTX, used by SGM527 and SST632). Carries the flag that marks a school as accessible/selectable for chain-authority users.

- school_no (PK)
- accessible_flag (Y/N)

### WORK_DLC
Temporary work file holding the schools selected for the current run. One private member per user session, created by the controller and named by the MBRGET counter. The batch job reads this member.

- school_no (PK, per member)
- member (session-private member name)

### BATCH_JOB
The submitted batch report job (job name UI_RPT, program SPM782JQ). Not a database file; modelled here because the module's output is the parameter hand-off to it.

- report_date_as_at (YYYYMMDD)
- report_flag_1 (X or blank)
- report_flag_2 (X or blank)
- scope_flag (blank not set / N all / Y selected)
- work_member (member of WORK_DLC)

## Relationships

1. USER_PROFILE 1 to 0..1 MENUPRF -- a user may or may not have a preference record.
2. USER_PROFILE 1 to M SCHOOL (logical) -- the user number from the user profile is passed with each school number to the shared authorization check (SGM527); the school rows themselves are keyed by school number.
3. USER_PROFILE M to M SCL_AUTH -- explicit per-user, per-school grants.
4. SCHOOL 1 to 0..1 SCHOOL_XREF -- each school has at most one cross-reference record.
5. USER_PROFILE 1 to M SALES_TEAM -- a user can appear in several sales team/staff entries.
6. SALES_TEAM M to M SCHOOL_XREF -- a chain-type entry authorises every school whose cross-reference flag is accessible.
7. USER_PROFILE 1 to M WORK_DLC -- the user's selection rows in his session member.
8. SCHOOL 1 to M WORK_DLC -- each selected school contributes one row.
9. WORK_DLC M to 1 BATCH_JOB -- the submitted job references the work file member.
10. MENUCTL supplies the screen titles and control text; it has no key relationship to the other entities.

## Diagram

```mermaid
erDiagram
    USER_PROFILE {
        char user_id PK
    }
    MENUPRF {
        char user_id PK
        int user_number "user number used for SGM527"
    }
    MENUCTL {
        char centre_title
        char control_string
        char text_literals
    }
    SCHOOL {
        char school_no PK
        char school_name
    }
    SCL_AUTH {
        char user_no PK
        char school_no PK
    }
    SALES_TEAM {
        char user_no PK
        char team_no PK
        char authority_type
    }
    SCHOOL_XREF {
        char school_no PK
        char accessible_flag
    }
    WORK_DLC {
        char school_no PK
        char member
    }
    BATCH_JOB {
        char report_date_as_at
        char report_flag_1
        char report_flag_2
        char scope_flag
        char work_member
    }

    USER_PROFILE ||--o| MENUPRF : "optional per-user preference"
    USER_PROFILE ||--o{ SCHOOL : "user number passed with school to authorization check"
    USER_PROFILE }o--o{ SCL_AUTH : "explicit school grants"
    SCHOOL ||--o| SCHOOL_XREF : "by school number"
    SCHOOL ||--o{ SCL_AUTH : "by school number"
    USER_PROFILE ||--o{ SALES_TEAM : "sales team and staff entries"
    SALES_TEAM }o--o{ SCHOOL_XREF : "chain authority lookup"
    USER_PROFILE ||--o{ WORK_DLC : "selected schools for run"
    SCHOOL ||--o{ WORK_DLC : "rows per selected school"
    WORK_DLC ||--o| BATCH_JOB : "work member passed to job"
```

## Notes

- SPM782JQ (the batch program) and its report tables are not staged; the data it reads cannot be modelled. Unable to determine from source code.
- SCL_AUTH is still declared by SPM781 but no active statement in the current SPM781 source references it; it is shown because the shared authorization check (SGM527) and the change history both concern it.
- WORK_DLC is a keyed work file; its member is private to the user session (created by the controller with a unique name).

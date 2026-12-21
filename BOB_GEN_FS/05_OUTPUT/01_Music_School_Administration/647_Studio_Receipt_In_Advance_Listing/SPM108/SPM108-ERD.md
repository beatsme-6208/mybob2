# Studio Receipt In Advance Listing -- ERD

**Module:** S647 -- Studio Receipt In Advance Listing
**Primary Program:** SPM108CL / SPM108

---

## 1. Entity Relationship Diagram

> Placeholder diagram only -- no image is rendered in this markdown build.

```mermaid
erDiagram
    SCHOOL ||--o| BATCH_WORK_FILE : "selected into on accept"
    MENU_PREFERENCE ||--o| SCHOOL : "home school of user"
    SCHOOL ||--o{ SCHOOL_AUTHORIZATION : "grants user access"
    SCHOOL_AUTHORIZATION }o--o| MENU_PREFERENCE : "checked for user"

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
    }

    MENU_PREFERENCE {
        string USER_ID PK
        numeric HOME_SCHOOL
    }

    SCHOOL_AUTHORIZATION {
        numeric SCHOOL_NUMBER FK
        string USER_REFERENCE
    }

    BATCH_WORK_FILE {
        numeric SCHOOL_NUMBER PK
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in S647 |
|---|---|---|
| SCHOOL | TBLSTR | Keyed by school number. Chained when a single school number is entered to confirm existence and to display the school name. |
| MENU_PREFERENCE | MENUPRF | Chained by user ID at start-up. Supplies the user's home school reference passed to the authorisation check; zero when the user has no menu preference record. |
| SCHOOL_AUTHORIZATION | SCHUAL (file not visible in staged source) | Referenced by the user-to-school authorisation service SGM527, and by a now-disabled legacy chain in the selection program. Layout cannot be determined from this module's source. |
| BATCH_WORK_FILE | WRKDLC | Temporary member created by the control program before the screen opens. The selected single school number is written here on acceptance; the member name is passed to the batch report job and the member is deleted on cancel. |
| SCREEN_CONTROL | MENUCTL | Chained at start-up for the screen header and description texts. |
| SYSTEM_CONTROL_OPTION | file not visible in staged source | Control option 8228 read via MENU16; value is the job queue name used for batch submission. |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| SCHOOL -- BATCH_WORK_FILE | One-to-zero-or-one | At most one school (the single-school case) is recorded in the temporary work-file member for a given run |
| MENU_PREFERENCE -- SCHOOL | Many-to-one | Each user's menu preference record points at a home school reference |
| SCHOOL -- SCHOOL_AUTHORIZATION | One-to-many | A school may grant access to multiple user references; the check is performed by SGM527 |
| SCHOOL_AUTHORIZATION -- MENU_PREFERENCE | Many-to-zero-or-one | The authorisation check evaluates the home school reference of the user making the selection |

---

## 4. Database Design Findings

1. **Only the work-file is written.** No master file is updated by this
   module; the sole write is the school row into the temporary WRKDLC member.
2. **WRKDLC record layout is not visible.** The file definition is not staged;
   the record is inferred to be keyed by school number from the chain/write
   usage.
3. **Temporary member lifecycle is in the CLP.** The member is added
   (ADDMBR), the file overridden to it (OVRDBF), and deleted on cancel
   (ZAPMBR). If the job is submitted, the member remains for the report job to
   consume.
4. **SCHUAL only appears in disabled code and inside SGM527.** Its record
   layout cannot be determined from source code available in this module.
5. **No foreign-key enforcement anywhere.** All cross-file consistency
   (school exists, user authorised for school) is enforced in application code.
6. **Control option 8228 value is external.** The job queue target for the
   batch run is maintained outside this module's source.

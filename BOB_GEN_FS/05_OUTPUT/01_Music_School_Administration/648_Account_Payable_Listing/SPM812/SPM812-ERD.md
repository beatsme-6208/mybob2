# Account Payable Reports As At -- ERD

**Module:** S648 -- Account Payable Listing
**Primary Program:** SPM812CL / SPM812

---

## 1. Entity Relationship Diagram

> Placeholder diagram only -- no image is rendered in this markdown build.

```mermaid
erDiagram
    SCHOOL ||--o| SELECTION_WORK_FILE : "selected into on accept"
    SCHOOL ||--o{ SCHOOL_AUTHORIZATION : "grants user access"
    USER_PROFILE_PREFERENCE ||--o{ SCHOOL_AUTHORIZATION : "checked for user"
    SCHOOL ||--|| SCHOOL_STATUS : "carries active status"
    SCHOOL ||--o{ SALES_STAFF_AREA : "assigned in sales area"
    USER_PROFILE_PREFERENCE ||--o| EMPLOYEE : "resolves staff record"
    COMPANY ||--o{ EMPLOYEE : "employs"

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
    }

    USER_PROFILE_PREFERENCE {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    SCREEN_CONTROL {
        numeric CONTROL_KEY PK
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    SCHOOL_AUTHORIZATION {
        numeric INTERNAL_USER_NO PK
        numeric SCHOOL_NUMBER PK
        string ACCESS_LEVEL
    }

    SALES_STAFF_AREA {
        string USER_REFERENCE PK
        numeric SCHOOL_NUMBER FK
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NUMBER PK
        string ACTIVE_FLAG
    }

    SELECTION_WORK_FILE {
        numeric SCHOOL_NUMBER PK
    }

    EMPLOYEE {
        numeric STAFF_NO PK
        string EMAIL_ADDRESS
    }

    COMPANY {
        numeric COMPANY_NO PK
    }

    MEMBER_ROLL {
        string MEMBER_NAME PK
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in S648 |
|---|---|---|
| SCHOOL | TBLSTR | Keyed by school number. Chained when a single school number is entered to confirm existence and to display the school name. Staged in _SUBPROGRAMS. |
| USER_PROFILE_PREFERENCE | MENUPRF | Chained by user ID at start-up. Supplies the user's internal user number passed to the school authority check; the internal user number is 0 when the user has no record. Staged in _SUBPROGRAMS. |
| SCHOOL_AUTHORIZATION | SCHUAL | Direct user-to-school access level, read by the shared authority program SGM527. In SPM812 itself the F-spec and the chain are commented-out legacy residue. Staged in _SUBPROGRAMS. |
| SALES_STAFF_AREA | MKTSLP | Sales team / staff area assignment used by SGM527 when no direct SCHUAL row exists. Definition not staged: Unable to determine from source code. |
| SCHOOL_STATUS | TBLSTX | School-active flag checked by SGM527 and by the multi-school picker (SST632). Definition not staged: Unable to determine from source code. |
| SELECTION_WORK_FILE | WRKDLC | Temporary member created by the controller before the screen opens. The multi-school picker and the Accept path write selected school numbers here; the member name is passed to the batch report job and the member is deleted on cancel. Legacy file (DDS named "Delivery Charge Work File"); only the store field is used by this module. Staged in _SUBPROGRAMS. |
| SCREEN_CONTROL | MENUCTL | Chained at start-up for the screen header and footer texts (single control record). Staged in _SUBPROGRAMS. |
| SYSTEM_OPTION | OPTIONS | System options table read via MENU16; option 8228 supplies the job queue name for the batch submission. The meaning of option 8228 is Unable to determine from source code. |
| EMPLOYEE | SYSEMP | Employee master; e-mail address checked by SGM670 for the Excel download flag. Definition not staged: Unable to determine from source code. |
| COMPANY | GLCNTL | Company control; the first record supplies the company number used by SGM670. Staged in _SUBPROGRAMS. |
| MEMBER_ROLL | MBRROLL | Work-file member counter used by MBRGET to build the next member name. Definition not staged: Unable to determine from source code. |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| SCHOOL -- SELECTION_WORK_FILE | One-to-zero-or-one | At most one school (the single-school case) is recorded in the temporary work-file member on Accept; multi-school selections are written by the picker into the same member |
| USER_PROFILE_PREFERENCE -- SCHOOL_AUTHORIZATION | One-to-many | Each registered user's internal user number may appear on several school authorisation rows; the check is performed by SGM527 |
| SCHOOL -- SCHOOL_AUTHORIZATION | One-to-many | A school may grant access to several user numbers |
| SCHOOL -- SCHOOL_STATUS | One-to-one | Each school carries an active-status flag |
| SCHOOL -- SALES_STAFF_AREA | One-to-many | A school may appear in several staff area assignments used as the fallback authority path |
| USER_PROFILE_PREFERENCE -- EMPLOYEE | One-to-zero-or-one | The user's staff reference resolves to an employee record for the e-mail check (SGM670) |
| COMPANY -- EMPLOYEE | One-to-many | The company control record scopes the employee master lookup |

---

## 4. Database Design Findings

1. **Only the work file is written.** No master file is updated by this
   module; the sole writes are school rows into the temporary WRKDLC
   member (by the multi-school picker or the Accept path).
2. **WRKDLC is a repurposed file.** Its DDS is named "Delivery Charge
   Work File" and carries charge fields from another purpose; only the
   store field is used here.
3. **Temporary member lifecycle is in the CLP.** The member name comes
   from MBRGET (via the MBRROLL counter), the member is added
   (ADDMBR), the file is overridden to it (OVRDBF), and it is deleted
   on cancel (ZAPMBR). If the job is submitted, the member remains for
   the report job to consume.
4. **SCHUAL appears only in disabled code inside SPM812 and actively
   inside SGM527.** The direct authority row is checked first by
   SGM527; the fallback path uses SALES_STAFF_AREA and SCHOOL_STATUS.
5. **MKTSLP, TBLSTX, SYSEMP and MBRROLL are not staged.** Their record
   layouts cannot be determined from source code available in this
   module.
6. **Job queue target is external configuration.** The value of system
   option 8228 (read via MENU16) determines the batch job queue; it is
   maintained outside this module's source.
7. **No foreign-key enforcement anywhere.** All cross-file consistency
   (school exists, user authorised for school, e-mail present) is
   enforced in application code.

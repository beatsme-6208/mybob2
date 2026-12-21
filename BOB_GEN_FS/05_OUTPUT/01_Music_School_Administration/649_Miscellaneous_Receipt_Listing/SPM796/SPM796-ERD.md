# Miscellaneous Receipt Listing -- ERD

**Module:** S649 -- Miscellaneous Receipt Listing
**Primary Program:** SPM796CL / SPM796

---

## 1. Entity Relationship Diagram

> Placeholder diagram only -- no image is rendered in this markdown build.

```mermaid
erDiagram
    SCHOOL ||--o| SCHOOL_SELECTION_WORK_FILE : "keyed or authorised schools recorded on accept"
    SCHOOL ||--o{ SCHOOL_AUTHORIZATION : "grants user access via SGM527"
    USER ||--o{ SCHOOL_AUTHORIZATION : "checked for user"
    MISC_CHARGE_CODE ||--o| MISC_CODE_SELECTION_WORK_FILE : "keyed code recorded on accept"
    EXAM_GRADE ||--o| MISC_CODE_SELECTION_WORK_FILE : "exam grade number recorded on accept"
    SCHOOL_GL_RELATION ||--o{ EXAM_MASTER : "exam charge groups reference general ledger number"
    EXAM_MASTER ||--o{ EXAM_GRADE : "grades under exam"
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
    }

    MISC_CHARGE_CODE {
        numeric MISC_CODE PK
        string MISC_DESCRIPTION
    }

    EXAM_GRADE {
        numeric GRADE_NUMBER PK
        string GRADE_DESCRIPTION
    }

    EXAM_MASTER {
        numeric EXAM_NUMBER PK
        numeric GL_NUMBER FK
    }

    SCHOOL_GL_RELATION {
        numeric RELATION_NUMBER PK
        numeric GL_NUMBER
        numeric CHARGE_TYPE
        numeric DIMENSION_CODE
        numeric CENTER_CODE
    }

    SCHOOL_SELECTION_WORK_FILE {
        numeric SCHOOL_NUMBER PK
        string SELECTION_FLAG
    }

    MISC_CODE_SELECTION_WORK_FILE {
        numeric ITEM_NUMBER PK
        numeric CLASS_CODE
    }

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    SCHOOL_AUTHORIZATION {
        numeric INTERNAL_USER_NO PK
        numeric SCHOOL_NUMBER FK
    }

    SALES_STAFF_AREA {
        string USER_REFERENCE PK
        numeric SCHOOL_NUMBER FK
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NUMBER PK
        string ACTIVE_FLAG
    }

    MENU_CONTROL {
        numeric CONTROL_KEY PK
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    MEMBER_ROLL {
        string MEMBER_NAME PK
        numeric NEXT_NUMBER
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in S649 |
|---|---|---|
| SCHOOL | TBLSTR | Keyed by school number. Chained when a single school number is entered to confirm existence and to display the school name; read sequentially when the school field is blank, with each school tested against the user's authority before being recorded. File definition staged (TBLSTR.pf in _SUBPROGRAMS). |
| MISC_CHARGE_CODE | SGMMSH | Misc charge code master (code and description). Chained when a misc code is entered to confirm existence and display the description; read sequentially when the code field is blank so every code is recorded for the listing. Definition not staged: Unable to determine from source code. |
| EXAM_GRADE | SGMGRDL2 | Exam grade detail (grade number and description). Read under each exam number; used to accept an entered exam grade number as a misc charge receipt (description shown) and to load every exam grade number when the code field is blank (change of 11/11/2014). Definition not staged: Unable to determine from source code. |
| EXAM_MASTER | SGMEXML2 | Exam master keyed by general ledger number. Read for each general ledger number taken from the exam charge groups; supplies the exam numbers whose grades are listed. Definition not staged: Unable to determine from source code. |
| SCHOOL_GL_RELATION | SCHGLRL1 | School general ledger relation. Scanned for exam charge rows (charge type 2) whose dimension code or centre code is 671; those rows supply the general ledger numbers that drive the exam grade load (change of 11/11/2014). Definition not staged: Unable to determine from source code. |
| SCHOOL_SELECTION_WORK_FILE | WRKDLC | Private per-user member created by the controller (MBRGET/ADDMBR/OVRDBF). On Accept the keyed school, or the full list of the user's authorised schools, is written here (multi-selected schools are written by the school selector itself). Deleted by the controller on Return; retained for the batch job on Accept. |
| MISC_CODE_SELECTION_WORK_FILE | WRKDPT | Private per-user member, same lifecycle. On Accept the keyed misc code or exam grade number is written here with a class code (34 = ordinary misc code, 32 = exam grade number); when the code field is blank, every misc code plus every exam grade number is written. Multi-selected codes are written by the misc code selector itself. |
| USER | (resolved by SGM580) | The signed-in AS/400 user, resolved at entry by the access check SGM580 (user group 'SCH', minimum level 1, program name 'SPM796') into an internal user number, a user level, and a school number. The internal user number drives all school-authority checks and is passed to the batch job. |
| SCHOOL_AUTHORIZATION | SCHUAL | Direct user-to-school access rows, read by the shared authority program SGM527 (staged). In SPM796 itself the legacy F-spec and chains to this file exist only as commented-out code (11/01/2012 change, since disabled). File definition staged (SCHUAL.pf in _SUBPROGRAMS). |
| SALES_STAFF_AREA | MKTSLP | Sales team / staff area assignment; the fallback authority path inside SGM527 when no direct row exists (per the staged SGM527 source). Definition not staged: Unable to determine from source code. |
| SCHOOL_STATUS | TBLSTX | School-active flag; read by SGM527 on the fallback path (per the staged SGM527 source). Definition not staged: Unable to determine from source code. |
| MENU_CONTROL | MENUCTL | Menu control file; chained at entry by the selection program. No MENUCTL field is referenced anywhere in the staged code, so its contribution is Unable to determine from source code. Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS). |
| SYSTEM_OPTION | OPTIONS | System options table read via MENU16 (staged in the SST930 module folder); option 8228 supplies the print job queue name for the batch submission. File definition staged (OPTIONS.pf in _SUBPROGRAMS). The meaning of option 8228 is maintained outside this module's source. |
| MEMBER_ROLL | MBRROLL | Work-file member counter used by MBRGET (staged) to build the next private member name for WRKDLC and WRKDPT. Definition not staged: Unable to determine from source code. |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| SCHOOL -- SCHOOL_SELECTION_WORK_FILE | One-to-many | The single keyed school, or every school the user is authorised for (full school-master scan filtered by SGM527), is recorded in the temporary member on Accept; multi-selected schools are recorded by the selector |
| MISC_CHARGE_CODE -- MISC_CODE_SELECTION_WORK_FILE | One-to-many | The keyed misc code, or every misc code on the all-codes path, is recorded with class code 34 |
| EXAM_GRADE -- MISC_CODE_SELECTION_WORK_FILE | One-to-many | The keyed exam grade number, or every exam grade number reachable through the exam charge groups, is recorded with class code 32 |
| USER -- SCHOOL_AUTHORIZATION | One-to-many | Each user's internal number may appear on several school authorisation rows; the check is performed by SGM527 |
| SCHOOL -- SCHOOL_AUTHORIZATION | One-to-many | A school may grant access to several user numbers |
| SCHOOL -- SALES_STAFF_AREA | One-to-many | A school may appear in several staff area assignments used as the fallback authority path inside SGM527 |
| SCHOOL -- SCHOOL_STATUS | One-to-one | Each school carries an active-status flag read by SGM527 |
| SCHOOL_GL_RELATION -- EXAM_MASTER | One-to-many | Exam charge groups (charge type 2, dimension or centre code 671) reference a general ledger number that identifies an exam master record |
| EXAM_MASTER -- EXAM_GRADE | One-to-many | Each exam master record carries the exam numbers under which exam grade detail records are held |

---

## 4. Database Design Findings

1. **Only the work files are written.** No master file is updated by this module;
   the sole writes are school rows into the private WRKDLC member and item rows
   (misc codes / exam grade numbers with class code) into the private WRKDPT
   member.
2. **Temporary member lifecycle is in the CLP.** The member name comes from
   MBRGET (via the MBRROLL counter), the members are added (ADDMBR) to WRKDLC and
   WRKDPT, the files are overridden to them (OVRDBF); on Return they are deleted
   (ZAPMBR) and the overrides removed (DLTOVR). On Accept the members are kept
   for the batch job SPM797JQ, which receives the member name as a parameter.
3. **WRKDPT carries a class code.** Class 34 marks ordinary misc charge codes and
   class 32 marks exam grade numbers (the exam-grade part was added 11/11/2014);
   the batch job uses this to tell the two kinds of list item apart.
4. **Exam grade inclusion is a three-level nested scan.** Exam charge groups in
   SCHGLRL1 (charge type 2, dimension or centre code 671) point to general ledger
   numbers, which key the exam master (SGMEXML2), which in turn keys the exam
   grade detail (SGMGRDL2) whose grade numbers are recorded.
5. **SCHUAL appears only in disabled code inside SPM796 and actively inside
   SGM527.** The live school-authority check for this module is the SGM527 call;
   the 11/01/2012 direct sales-team/staff check was commented out afterwards.
6. **Several master file definitions are not staged.** SGMMSH, SCHGLRL1,
   SGMEXML2, SGMGRDL2, TBLSTX, MKTSLP and MBRROLL definitions are unavailable in
   staging; their record layouts are inferred from usage only where a field is
   referenced, and are otherwise Unable to determine from source code.
7. **The staged SPM796.RPG is missing its working-storage field definitions.**
   The input specification section that defines the program's local fields is not
   present in the staged copy; field formats that matter to behaviour are flagged
   Unable to determine in the Business Rules Wiki.
8. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source.
9. **No foreign-key enforcement anywhere.** All cross-file consistency (school
   exists, user authorised for school, misc code or exam grade exists) is
   enforced in application code.

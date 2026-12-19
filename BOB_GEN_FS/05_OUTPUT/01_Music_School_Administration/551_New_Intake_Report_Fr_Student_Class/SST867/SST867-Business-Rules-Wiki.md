# New Intake Report Fr Student Class
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **New Intake Report Fr Student Class**
module (module S551, primary program SST867). It is written in plain business language
for functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of the
Functional Specification.

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The New Intake Report Fr Student Class module lets a school administration user request
the "new intake" report for a span of student start months (year-month range). The user
optionally limits the scope to one or more schools (single entry or multi-select) and
one or more course units (single entry or multi-select), and may optionally schedule the
run for a future date and time on the same day. On Accept, the selection scope is staged
into per-job work files and a single background job (SST868JQ, job name NWI_RPT) is
submitted to the run queue resolved through the menu control table. The batch job
extracts the student class records whose commencement date falls in the requested month
span (and which are not terminated as at commencement), enriches them with class,
course unit and course master data, and drives the report programs SST871 (details) and
SST870 (summary). No report content is shown on the panel screen.

## 2. How to Access This Module

- Menu name: **New Intake Report Fr Student Class** (module S551).
- The staged controller SST867CL contains **no authentication program call** (no SGM580
  and no GETUSR); access is enforced by the calling menu and IBM i object authority.
- Screen title line: "New Intake Generate from Student Class".
- Operator keys: Cmd01 = Return, Cmd02 = Multi School, Cmd04 = Multi Course Unit,
  Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SST867-User-Stories.md`):

1. US-001 -- Request the new intake report for a start-month span
2. US-002 -- Limit the report to selected schools and course units
3. US-003 -- Get immediate feedback for an invalid selection
4. US-004 -- Optionally schedule the report run for a later time today

## 4. Business Rules

### BR-001: The report runs as one background job on a centrally resolved run queue
On Accept the controller submits a single batch job (job name NWI_RPT) that calls the
batch wrapper SST868JQ, on the job queue resolved by the menu control utility (MENU16,
queue reference 9322). A job-queue notification (MSGJOBQ, key NWI_INTAKE) is posted so
the requesting user is informed that the job has been scheduled.
Source: SST867CL.CLP lines 44-71 (MENU16 9322, SBMJOB, MSGJOBQ 'NWI_INTAKE').

### BR-002: Student Start Month From is mandatory and must be a valid YYYYMM
The from-month is rejected when zero ("Month from must not be blank !"), when it does
not form a valid calendar date in first-day-of-month form (SGM525 check -- "Month from
must be in YYYYMM format."), or when the year is outside the accepted range (DAT506
check, validator's own error text).
Source: SST867.RPG lines 96-133 and error table lines 508-509.

### BR-003: Student Start Month To is mandatory, valid, and not before the from-month
The to-month undergoes the same three checks (blank, format, year range). In addition
the to-month must be greater than or equal to the from-month
("Month to must be >= Month from.").
Source: SST867.RPG lines 135-178 and error table lines 515-517.

### BR-004: The month span is capped at twelve months
The difference between the two YYYYMM values is computed; when the raw difference
exceeds 12 the constant 88 is subtracted before the final comparison, and a resulting
difference of 12 or more is rejected with "Months difference must not be greater than
12 months." With valid year-month values this in practice limits the request to spans
whose raw YYYYMM difference is below the 12-month boundary (for example, a span within
a single calendar year).
Source: SST867.RPG lines 180-190 (MDIFF SUB/IFGT 12/SUB 88/IFGE 12) and error table
line 513.

### BR-005: Optional run date and time must be consistent and not in the future
Both run fields are either zero (immediate run) or both populated. When populated: the
run date must be a valid date (century via DAT505, calendar check via IDATE, year range
via DAT506) and must not be later than the current system date; the run time must be in
the range 000000-235959 with minutes and seconds each at most 59, and when the run
date is today the run time must be at or after the current system time.
Source: SST867.RPG lines 192-303 (validation block ending at the SKIP tag) and error
table lines 504-507.

### BR-006: School scope is single, multi, or all
The user may enter one school number, invoke the multi-school selector (Cmd02, program
SST632) to pick one or many schools, or leave the field blank. A multi-selection puts
the field into write-protected mode showing "Multi-selected". A single entered school
must exist in the store master (TBLSTR); the 29022 amendment (TAYLH) commented out the
user store-authorization check (SGM527) that the sibling panels (SST567, SST965) still
apply, so a single school is existence-checked only. A blank school expands at accept
time to ALL stores in the store master, also without an authorization filter.
Source: SST867.RPG lines 60-76 (Cmd02), 398-432 (CHKSTR with the SGM527/SCHUAL check
commented out at lines 416-429), 332-353 (blank school expands to full TBLSTR read) and
modification history lines 8-11.

### BR-007: Course unit scope is single, multi, or all
The user may enter one course unit code, invoke the multi course-unit selector (Cmd04,
program SST633), or leave the field blank. A single code must exist in the course unit
listing (SGMCCUL1); a multi-selection write-protects the field showing
"Multi-selected"; a blank expands at accept time to all course units in the course unit
listing.
Source: SST867.RPG lines 77-91 (Cmd04), 436-450 (CHKCRU), 358-393 (WRTDTA unit scope).

### BR-008: On accept the scope is staged into per-job work file members
Before submission the controller creates a unique work file member (MBRGET), adds it to
the scope work files WRKDLC (schools) and WRKDPT (course units), and overrides them. On
Accept the panel writes one row per in-scope school into WRKDLC and one row per
in-scope course unit into WRKDPT. The batch job re-binds the same member and removes it
on completion (ZAPMBR). A Cancel (Cmd01) removes the member immediately.
Source: SST867CL.CLP lines 29-33, 73-76; SST867.RPG WRTDTA lines 319-394;
SST868JQ.CLP lines 34-39, 88-92.

### BR-009: Only not-yet-ended student class records in the month span are extracted
The batch wrapper builds an OPNQRYF view over the student movement transaction master
(SSTMTM) selecting records whose current start date is on or after the first day of the
from-month and on or before the last day of the to-month, and whose current start date
is not equal to the current end date (records that started and ended on the same day
are excluded).
Source: SST868JQ.CLP lines 48-57 (SELCON condition) and 59-61 (OPNQRYF).

### BR-010: Each extracted record is enriched with class, course unit and course master data
The staged extractor SST868 reads the student extract work file (WRKSST) and, for each
record, reads the student movement records for that student (logical SSTMTML1 keyed on
student number) whose start date equals the end date or starts on/after the class start
date; it then resolves the class master (SGMCLS, by class number) for the school, the
course unit master (SGMCCU, by unit number) for the unit short name, and the course
master (SGMCCT, by course number) for the course base number, sub-subject, category and
course short name. The enriched row (student number, school, class number, unit,
course, start/end dates, last paid month, entry/exit transaction codes) is written to
the report work file WRKSSN.
Source: SST868.RPG main loop lines 33-80 and GETCLS subroutine lines 88-119.

### BR-011: The report is produced by two report programs on sorted work files
After enrichment, the batch wrapper builds a course-level work file (WRKSCN) via
SST869, opens it sorted by school, course base, course short name and commencement
month (WRKSCN1) and calls SST871 (details report) with the from/to months; it then
opens the student work file (WRKSSN) sorted by school, course base, commencement month,
course short name, unit short name, class number and student number (WRKSSN1) and calls
SST870 (summary report) with the from/to months. Both report programs and their printer
files are Not found in staging; report layout: Unable to determine from source code.
Source: SST868JQ.CLP lines 72-85.

### BR-012: All temporary work is cleaned up after the run
At the end of the batch job all file overrides are removed and the per-run work file
members WRKDLC, WRKDPT, WRKSST, WRKSSN and WRKSCN are deleted (ZAPMBR).
Source: SST868JQ.CLP lines 87-92; SST867CL.CLP lines 73-76.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SST867 via controller SST867CL] --> B[Enter school, course unit, month span, optional run date/time]
    B --> C{User command}
    C -->|Cmd01| Z[End; work member removed]
    C -->|Cmd02| M1[Multi-school selector SST632]
    C -->|Cmd04| M2[Multi course-unit selector SST633]
    M1 --> B
    M2 --> B
    C -->|Cmd07 Accept| D{Validations}
    D -->|school/unit/school auth check| B
    D -->|month from or to invalid| B
    D -->|span over 12 months| B
    D -->|run date/time invalid| B
    D -->|valid| E[Write scope rows to WRKDLC and WRKDPT]
    E --> F{Run date supplied}
    F -->|yes| G[Schedule job NWI_RPT with SCDDATE and SCDTIME]
    F -->|no| H[Submit job NWI_RPT now]
    G --> I[Notify user via MSGJOBQ NWI_INTAKE]
    H --> I
    I --> J[Batch SST868JQ: OPNQRYF view on SSTMTM start date range, start not equal end]
    J --> K[SST872 extracts to WRKSST]
    K --> L[SST868 enriches and writes WRKSSN]
    L --> M[SST869 builds WRKSCN]
    M --> N[SST871 details report on sorted WRKSCN]
    M --> O[SST870 summary report on sorted WRKSSN]
    N --> P[Cleanup: DLTOVR and ZAPMBR all work members]
    O --> P
    P --> Z
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | School | If a single number is entered, it must exist in the store master | "School selected does not exist." (error 1), school field flagged, restart |
| V-02 | School | User store authorization (SGM527) | Present in source but commented out by the 29022 amendment -- no authorization error in this program version |
| V-03 | Course Unit | If a single code is entered, it must exist in the course unit listing | "Course unit selected does not exist." (error 2), unit field flagged, restart |
| V-04 | Month From | Not blank; valid YYYYMM (SGM525); year range (DAT506) | Errors 9 / 10 or validator text, from field flagged, restart |
| V-05 | Month To | Not blank; valid YYYYMM; year range; >= Month From | Errors 16 / 17 / 18, to field flagged, restart |
| V-06 | Month span | Adjusted month difference (SUB 88 when over 12) must be below 12 | "Months difference must not be greater than 12 months." (error 14), both month fields flagged, restart |
| V-07 | Run at Date | Optional; if present must be a valid date, in year range, not later than today | Errors 5 or 6, run date field flagged, restart |
| V-08 | Run at Time | Optional; must be set when the run date is set; range 000000-235959; if run date is today, not before current time | Errors 7 or 8, run time field flagged, restart |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Store Master | TBLSTR | Read -- school validation, school name, blank-school expansion |
| Course Unit Listing | SGMCCUL1 | Read -- unit validation, blank-unit expansion |
| Student Movement Transaction Master | SSTMTM | Read via OPNQRYF view -- source of the intake extraction |
| Student Movement Transaction Listing | SSTMTML1 | Read by SST868 -- per-student movement records (layout: Unable to determine from source code) |
| Class Master | SGMCLS | Read by SST868 -- school of the class |
| Course Unit Master | SGMCCU | Read by SST868 -- unit short name |
| Course Master | SGMCCT | Read by SST868 -- course base, sub-subject, category, short name |
| Scope work file: schools | WRKDLC | Write (panel) / Read (batch) -- per-run member |
| Scope work file: course units | WRKDPT | Write (panel) / Read (batch) -- per-run member |
| Student extract work file | WRKSST | Written by SST872, read by SST868 -- per-run member |
| Student report work file | WRKSSN | Written by SST868, sorted and read by SST870 -- per-run member |
| Course report work file | WRKSCN | Written by SST869, sorted and read by SST871 -- per-run member |
| User Authorised School | SCHUAL | Declared in file specs; the check that uses it is commented out (see Known Gaps) |
| System Control | MENUCTL | Read (chain key 1) -- screen header/footer |
| User Preference | MENUPRF | Read (chain by user id) -- resolving the user number |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SST867CL | MBRGET | Unique work member name | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST867CL | ADDMBR | Add work file members | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST867CL | SST867 | Selection panel | Available (staged, same folder) |
| SST867CL | MENU16 | Resolve run queue for reference 9322 | Available (CTLSRC) |
| SST867CL | SST868JQ (SBMJOB) | Batch job wrapper (job NWI_RPT) | Available (staged, same folder) |
| SST867CL | MSGJOBQ | Notify user the job was scheduled | Available (CTLSRC) |
| SST867CL / SST868JQ | ZAPMBR | Remove work members | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST867 | SST632 | Multi-school selector | Available (staged in _SUBPROGRAMS) |
| SST867 | SST633 | Multi course-unit selector | Available (staged in _SUBPROGRAMS) |
| SST867 | SGM525, DAT506, DAT505, IDATE, DATGET, DATCHG, DATE10, DAT507 | Date validation/conversion/display | Available (staged _SUBPROGRAMS / CTLSRC) |
| SST867 | SGM527 | User store authorization | Available (staged _SUBPROGRAMS) -- call commented out in SST867 |
| SST868JQ | SST872 | Student extract into WRKSST | Not found |
| SST868JQ | SST868 | Enrichment into WRKSSN | Available (staged, same folder) |
| SST868JQ | SST869 | Course work file WRKSCN builder | Not found |
| SST868JQ | SST871 | Details report (from/to months) | Not found |
| SST868JQ | SST870 | Summary report (from/to months) | Not found |

### Database Files Used

Panel: TBLSTR, SGMCCUL1 (read), WRKDLC, WRKDPT (write), MENUCTL, MENUPRF (read),
SCHUAL (declared, unused in active code).
Batch: SSTMTM (read via OPNQRYF), WRKSST / WRKSSN / WRKSCN (per-run members),
SSTMTML1, SGMCLS, SGMCCU, SGMCCT (read). Report output files of SST870/SST871:
Unable to determine from source code.

## 9. Security and Authorization

The controller SST867CL performs no authentication program call: rule applied,
"No CLP wrapper auth -- no SGM580/GETUSR call exists in the staged entry point;
access is enforced by the calling menu and IBM i object authority."
The panel resolves the user number from the user preference file (MENUPRF) and
historically checked the user's authorized stores via SGM527 (school master access
check, result into OUTCDA) for both the single-school entry and the blank-school
expansion. In the staged source, dated 29022 (TAYLH, "Include check for sales
team/staff file for user access stores"), both SGM527 calls and the SCHUAL chain are
commented out; the active behaviour is existence-check only, and a blank school
expands to every store in the store master without filtering. The batch job runs
under the submitting profile's authority.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | School selected does not exist. | Single school number not in store master |
| 2 | Course unit selected does not exist. | Single course unit code not in course unit listing |
| 3 | At least one report must be selected. | Defined in the error table; the panel has no report-selection field in this version (see Technical Observations) |
| 4 | Please use 'X' only | Defined in the error table; no 'X' selection field exists in this version (see Technical Observations) |
| 5 | Invalid Run at Date entered. | Run date zero while time set, or IDATE fails |
| 6 | Run at Date cannot be before Current Date. | Run date later than the system date |
| 7 | Run at Time can only be 0 if the Run at Date is blank. | Run time zero while date set |
| 8 | Invalid Run at Time entered. | Time out of 000000-235959, minutes/seconds over 59, or today with a past time |
| 9 | Month from must not be blank ! | From-month zero on Accept |
| 10 | Month from must be in YYYYMM format. | SGM525 format check fails for from-month |
| 11 | Month from must not be blank ! | (Second copy in the error table; to-month blank uses #16) |
| 12 | Month from must be in YYYYMM format. | (Second copy in the error table; to-month format uses #17) |
| 13 | Month from must be greater than month to. | Defined in the error table; the actual check uses #18 (see Technical Observations) |
| 14 | Months difference must not be greater than 12 months. | Adjusted month difference 12 or more |
| 15 | You are not authorised to access this school. | Defined in the error table; SGM527 check commented out -- not raised in this version |
| 16 | Month to must not be blank. | To-month zero on Accept |
| 17 | Month to must be in YYYYMM format. | SGM525 format check fails for to-month |
| 18 | Month to must be >= Month from. | To-month less than from-month |
| (DAT506) | Text supplied by the year-range validator | From/to month or run date year outside accepted range |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Report programs not staged | SST872 (extractor), SST869 (course work file), SST870 (summary report) and SST871 (details report) are called by SST868JQ but not present in staging. Their selection, grouping and report layout: Unable to determine from source code. |
| Printer files not staged | The printer files used by SST870/SST871 are not in staging; report page layouts: Unable to determine from source code. |
| Store authorization removed | The 29022 amendment commented out the SGM527/SCHUAL store-authorization checks; a user can request the report for any store (single or all) that exists in the store master. Data exposure depends entirely on menu and object authority. |
| Work-file member cleanup on cancel | If the batch job abnormally terminates, per-run members WRKSST/WRKSSN/WRKSCN may remain (they are added by the batch job and zapped at its end); the panel-side WRKDLC/WRKDPT members are cleaned on Cancel. |
| No completion feedback | The panel returns to the menu after MSGJOBQ; there is no on-screen confirmation that the reports printed. |
| File layouts not staged | SSTMTML1, WRKSSN and WRKSCN definitions are not in staging; fields are documented from RPG usage only. |

## 12. Considerations for Modernisation

- Re-enable or replace the user store-authorization filter (SGM527/SCHUAL) that the
  29022 amendment disabled; centralize store scoping in a service.
- The MBRGET/ADDMBR/OVRDBF per-run work member pattern and OPNQRYF views repeat across
  the SST intake report family; a table-valued function or view-based extraction would
  simplify migration.
- Hard-coded values: queue reference 9322, job name NWI_RPT, MSGJOBQ key NWI_INTAKE,
  the SUB 88 month-span adjustment.
- Staging the missing report programs (SST870/SST871/SST869/SST872) is required to
  complete the report layout documentation.

---

*End of SST867 Business Rules Wiki -- Business View v2.0, module S551.*
*Sources: 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ (SST867CL.CLP, SST867.RPG, SST867FM.DSPF, SST868.RPG, SST868JQ.CLP).*

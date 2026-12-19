# Intake Rpt By StudentCls Comm.Mth
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Intake Rpt By StudentCls Comm.Mth**
module (module S553, primary program SST965). It is written in plain business
language for functional readers; program identifiers appear only where they are the
evidence source. Every rule is traceable to the staged source files listed in
Appendix B of the Functional Specification.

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

The Intake Rpt By StudentCls Comm.Mth module lets a school administration user
request the intake report by student class commencement month: a from-month and a
to-month in YYYYMM (both required, no span cap). The user selects which of the two
report forms to include (at least one), limits the scope to one or more schools and
one or more course units (with user store authorisation), and may optionally schedule
the run for a later time on the same day. On Accept, the scope is staged into per-job
work file members and the batch job (SST966JQ) is submitted to the run queue resolved
through the menu control table; a job-queue notification (key SST966JQ) informs the
user. The batch job derives first/last day dates from the YYYYMM values, builds an
OPNQRYF view over the class master for classes whose class start date falls in the
span, and for each class extracts the student movement records of the relevant entry
types, enriches them (SST968), and prints report form 1 (SST967RP, 180 lines CPI 12)
and/or form 2 (SST967R2, 132 lines CPI 10) via the report program SST967. The screen
notes that the report covers only new registered students (NWI, RJN and COV entry
types).

## 2. How to Access This Module

- Menu name: **Intake Rpt By StudentCls Comm.Mth** (module S553).
- The staged controller SST965CL contains **no authentication program call** (no
  SGM580 and no GETUSR); access is enforced by the calling menu and IBM i object
  authority.
- Operator keys: Cmd01 = Return, Cmd02 = Multi School, Cmd04 = Multi Course Unit,
  Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SST965-User-Stories.md`):

1. US-001 -- Request the intake report by commencement month span
2. US-002 -- Choose which report form(s) to include
3. US-003 -- Limit the report to selected schools and course units
4. US-004 -- Optionally schedule the report run for a later time today

## 4. Business Rules

### BR-001: The report runs as one background job on a centrally resolved run queue
On Accept the controller submits a single batch job named SST966JQ that calls the
batch wrapper SST966JQ, on the job queue resolved by the menu control utility (MENU16,
queue reference 9322). A job-queue notification (MSGJOBQ, key SST966JQ) is posted so
the requesting user is informed that the job has been scheduled.
Source: SST965CL.CLP (MENU16 9322, SBMJOB job SST966JQ, MSGJOBQ 'SST966JQ').

### BR-002: Commencement Month From and To are both mandatory
Both month fields must be non-zero on Accept ("Month must not be blank." -- error 13
family text applied per field). Either field that fails the blank, format (SGM525) or
year-range (DAT506) checks is flagged and the panel restarts with entries retained.
Source: SST965.RPG month validation block.

### BR-003: The to-month must be at or after the from-month
When the to-month is less than the from-month the panel rejects the selection
("Month to must be >= Month from." -- error 13). Unlike the sibling module S551
(SST867), there is NO twelve-month span cap in this module.
Source: SST965.RPG month-range check and error table.

### BR-004: At least one report form must be selected
The panel offers two report-inclusion flags (REP1, REP2). At least one must be marked
'X' ("At least one report must be selected." -- error 3); the REP1 flag drives the
SST967RP override (180 lines, CPI 12) and REP2 drives SST967R2 (132 lines, CPI 10)
in the batch wrapper.
Source: SST965.RPG report validation; SST966JQ.CLP OVRPRTF.

### BR-005: School scope is single, multi, or all, with user store authorization
The user may enter one school number, invoke the multi-school selector (Cmd02,
SST632), or leave the field blank. A single entered school must exist in the store
master (TBLSTR) and the user must be authorised for it (SGM527; the unauthorised
school error in this panel is error 14). A blank school expands at accept time to the
stores the user is authorised for. A multi-selection write-protects the field showing
"Multi-selected".
Source: SST965.RPG CHKSTR (SGM527 active; error 14) and WRTDTA.

### BR-006: Course unit scope is single, multi, or all
The user may enter one course unit code, invoke the multi course-unit selector
(Cmd04, SST633), or leave the field blank. A single code must exist in the course
unit listing (SGMCCUL1); a multi-selection write-protects the field; a blank expands
at accept time to all course units in the course unit listing.
Source: SST965.RPG CHKCRU and WRTDTA.

### BR-007: On accept the scope is staged into per-job work file members
Before submission the controller creates a unique work file member (MBRGET), adds it
to WRKDLC (schools) and WRKDPT (course units), and overrides them. On Accept the
panel writes one row per in-scope school into WRKDLC and one row per in-scope course
unit into WRKDPT. The batch job re-binds the same member and removes it on completion
(ZAPMBR). A Cancel (Cmd01) removes the member immediately.
Source: SST965CL.CLP, SST965.RPG WRTDTA, SST966JQ.CLP.

### BR-008: Classes in the month span are selected from the class master
The batch wrapper derives the span dates as first day of the from-month
(FRYM * 100 + 01) and last day of the to-month (TOYM * 100 + 31) and builds an
OPNQRYF view over the class master (SGMCLS) selecting classes whose class start date
(SCLASD) is on or after the span start and on or before the span end.
Source: SST966JQ.CLP (date derivation and OPNQRYF SELCON).

### BR-009: For each class, the in-scope student movements of the relevant entry types are extracted
For each class row in the view, the extract step SST966 checks the class against the
per-run scope (course units via WRKDPT, schools via WRKDLC), performs SETLL at the
class number on the student movement listing SSTMTML2 (keyed by class, student, start
date), and keeps only the student movement records whose entry transaction code is
one of the intake entry types 11, 12 or 22 (the screen notes this as "Only New
Registered Students, NWI, RJN & COV Stud"); other records are skipped.
Source: SST966.RPG extract loop; SST965FM.DSPF note.

### BR-010: Enrichment and dual-form printing
The enrichment step SST968 (Not found in staging) processes the extracted rows. The
batch wrapper directs the report to SST967RP (180 lines, CPI 12) when REP1 is 'X' and
to SST967R2 (132 lines, CPI 10) when REP2 is 'X', and calls the report program
SST967 (Not found in staging). Report layout: Unable to determine from source code.
Source: SST966JQ.CLP OVRPRTF and CALL.

### BR-011: Optional run date and time must be consistent and not in the future
Both run fields are either zero (immediate run) or both populated. When populated: the
run date must be a valid date (century via DAT505, calendar check via IDATE, year
range via DAT506) and must not be later than the current system date; the run time
must be in the range 000000-235959 with minutes and seconds each at most 59, and when
the run date is today the run time must be at or after the current system time.
Source: SST965.RPG run-at validation block.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SST965 via controller SST965CL] --> B[Enter school, unit, commencement month from/to, report forms, optional run date/time]
    B --> C{User command}
    C -->|Cmd01| Z[End; work member removed]
    C -->|Cmd02| M1[Multi-school selector SST632]
    C -->|Cmd04| M2[Multi course-unit selector SST633]
    M1 --> B
    M2 --> B
    C -->|Cmd07 Accept| D{Validations}
    D -->|school or unit invalid| B
    D -->|month from or to invalid| B
    D -->|to before from| B
    D -->|no report form selected| B
    D -->|valid| E[Write scope rows to WRKDLC and WRKDPT]
    E --> F{Run date supplied}
    F -->|yes| G[Schedule job SST966JQ with SCDDATE and SCDTIME]
    F -->|no| H[Submit job SST966JQ now]
    G --> I[Notify user via MSGJOBQ SST966JQ]
    H --> I
    I --> J[Batch: derive span dates, OPNQRYF on SGMCLS class start date range]
    J --> K[SST966: per class, scope check, SETLL SSTMTML2, keep entry types 11/12/22]
    K --> L[SST968 enriches rows]
    L --> M{Report forms}
    M -->|REP1| N[OVRPRTF SST967RP 180 CPI 12]
    M -->|REP2| O[OVRPRTF SST967R2 132 CPI 10]
    N --> P[SST967 prints]
    O --> P
    P --> Q[Cleanup: DLTOVR and ZAPMBR all work members]
    Q --> Z
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | School | If a single number is entered, it must exist in the store master and the user must be authorised for it (SGM527) | School existence error or error 14 "not authorised" text, field flagged, restart |
| V-02 | Course Unit | If a single code is entered, it must exist in the course unit listing | Course unit error, field flagged, restart |
| V-03 | Commencement Month From | Not blank; valid YYYYMM (SGM525); year range (DAT506) | Month error, field flagged, restart |
| V-04 | Commencement Month To | Not blank; valid YYYYMM; year range; at least the from-month | Month error / error 13, field flagged, restart |
| V-05 | Report forms | At least one of REP1/REP2 marked 'X' | "At least one report must be selected." (error 3) |
| V-06 | Run at Date | Optional; if present must be a valid date, in year range, not later than today | Run date errors, field flagged, restart |
| V-07 | Run at Time | Optional; must be set when the run date is set; range 000000-235959; if run date is today, not before current time | Run time errors, field flagged, restart |

Note: unlike module S551, no twelve-month span limit applies to the commencement
month span.

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Store Master | TBLSTR | Read -- school validation, school name, blank-school expansion |
| Course Unit Listing | SGMCCUL1 | Read -- unit validation, blank-unit expansion |
| Class Master | SGMCLS | Read via OPNQRYF -- classes by class start date in the month span |
| Student Movement Transaction Listing | SSTMTML2 | Read (SETLL by class number) -- student movements per class |
| Student Movement Transaction Master | SSTMTM | Parent file of SSTMTML2 (layout staged) |
| Scope work file: schools | WRKDLC | Write (panel) / Read (batch) -- per-run member |
| Scope work file: course units | WRKDPT | Write (panel) / Read (batch) -- per-run member |
| Class intake extract | Per-run work file (written by SST966) | Read by SST968 |
| Enriched report data | Per-run work file (written by SST968, Not found) | Read by SST967 report |
| Printer: Report form 1 | SST967RP | 180 lines, CPI 12 (OVRPRTF when REP1 = 'X') |
| Printer: Report form 2 | SST967R2 | 132 lines, CPI 10 (OVRPRTF when REP2 = 'X') |
| Menu Control | MENUCTL | Read (chain key 1) -- screen header/footer |
| User Preference | MENUPRF | Read (chain by user id) -- resolving the user number |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SST965CL | MBRGET | Unique work member name | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST965CL | ADDMBR | Add work file members | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST965CL | SST965 | Selection panel | Available (staged, same folder) |
| SST965CL | MENU16 | Resolve run queue for reference 9322 | Available (CTLSRC) |
| SST965CL | SST966JQ (SBMJOB) | Batch job wrapper (job SST966JQ) | Available (staged, same folder) |
| SST965CL | MSGJOBQ | Notify user the job was scheduled | Available (CTLSRC) |
| SST965CL / SST966JQ | ZAPMBR | Remove work members | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST965 | SST632 | Multi-school selector | Available (staged in _SUBPROGRAMS) |
| SST965 | SST633 | Multi course-unit selector | Available (staged in _SUBPROGRAMS) |
| SST965 | SGM527 | User store authorization (active) | Available (staged in _SUBPROGRAMS) |
| SST965 | SGM525, DAT506, DAT505, IDATE, DATGET, DATCHG, DATE10, DAT507, DAT508 | Date validation/conversion/display | Available (staged _SUBPROGRAMS / CTLSRC) |
| SST966JQ | SST966 | Per-class extraction | Available (staged, same folder) |
| SST966JQ | SST968 | Enrichment | Not found |
| SST966JQ | SST967 | Report | Not found |

### Database Files Used

Panel: TBLSTR, SGMCCUL1 (read), WRKDLC, WRKDPT (write), MENUCTL, MENUPRF (read).
Batch: SGMCLS (read via OPNQRYF), SSTMTML2 (read), scope work members WRKDLC/WRKDPT
(read), printer files SST967RP / SST967R2 (OVRPRTF). Extract/enriched work file
layouts: Unable to determine from source code (SST968 Not found).

## 9. Security and Authorization

The controller SST965CL performs no authentication program call:
"No CLP wrapper auth -- no SGM580/GETUSR call exists in the staged entry point;
access is enforced by the calling menu and IBM i object authority."
The user store authorisation (SGM527) check is ACTIVE in this panel (a single school
entry is rejected with the unauthorised-school error, error 14 in this panel's
table, when the user is not authorised; the blank-school expansion is bounded by the
user's authorised stores). The batch job runs under the submitting profile's
authority.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| (1) | School selected does not exist. | Single school number not in store master |
| (2) | Course unit selected does not exist. | Single course unit code not in course unit listing |
| 3 | At least one report must be selected. | Neither REP1 nor REP2 marked 'X' on Accept |
| (date) | Run at Date/Time errors | Same family rules as SST867 (see Section 6) |
| 13 | Month range message (to-month before from-month / blank month wording) | Commencement month span invalid |
| 14 | You are not authorised to access this school. | SGM527 store authorisation fails for a single school (active in this panel; note this panel numbers the authorisation error 14, unlike SST867 where it is 15) |
| (month) | Month format / blank messages from the SGM525/DAT506 validators | Invalid YYYYMM month values |

Exact error numbers and texts as recorded in the staged SST965.RPG error table.

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| No span cap | Unlike S551, the commencement month span has no twelve-month limit; a very wide span drives a full class-master scan and a per-class movement scan. |
| Enrichment and report programs not staged | SST968 and SST967 are Not found in staging; report layouts: Unable to determine from source code. |
| Printer files not staged | SST967RP / SST967R2 DDS not staged; only OVRPRTF parameters (180 CPI 12 / 132 CPI 10) are evidenced. |
| Entry-type hard-coding | The extraction keeps entry transaction codes 11/12/22 only; the mapping to the screen note "NWI, RJN & COV" is per the screen annotation, and the code-to-label mapping itself: Unable to determine from source code beyond the staged files. |
| No completion feedback | The panel returns to the menu after MSGJOBQ; there is no on-screen confirmation that the reports printed. |

## 12. Considerations for Modernisation

- Add a span sanity limit or server-side pagination for wide month ranges.
- The MBRGET/ADDMBR/OVRDBF per-run work member pattern and the OPNQRYF + per-class
  SETLL walk repeat across the SST intake report family; a table-valued function or
  indexed query would simplify migration.
- Hard-coded values: queue reference 9322, job name SST966JQ, MSGJOBQ key, entry
  transaction codes 11/12/22, printer geometry in OVRPRTF.
- Staging SST967/SST968 is required to complete the report layout documentation.

---

*End of SST965 Business Rules Wiki -- Business View v2.0, module S553.*
*Sources: 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ (SST965CL.CLP, SST965.RPG, SST965FM.DSPF, SST966.RPG, SST966JQ.CLP).*

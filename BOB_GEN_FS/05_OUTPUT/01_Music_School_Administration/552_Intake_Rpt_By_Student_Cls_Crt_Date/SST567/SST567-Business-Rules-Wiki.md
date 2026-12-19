# Intake Rpt By Student Cls Crt Date
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Intake Rpt By Student Cls Crt Date**
module (module S552, primary program SST567). It is written in plain business language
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

The Intake Rpt By Student Cls Crt Date module lets a school administration user
request the intake report for student classes created within a creation-date span. The
user additionally enters a student class start date range, marks which student entry
statuses to include (at least one of six: NEW, NWI, RJN, COV, ADV, TFR), limits the
scope to one or more schools and one or more course units, and optionally schedules
the run for a future date and time. On Accept, the selection scope is staged into
per-job work file members and a background job is submitted to the run queue resolved
through the menu control table (MSGJOBQ notification key INTAKE_RPT). The batch job
reads the student movement transaction listing in creation-date order from the
from-date, extracts the in-scope records into a work file, enriches them, and prints
the report (printer file SST570RP, 180 lines at CPI 12). Note that, as a result of the
271117 amendment (TAYLH), most of the batch-level filters (creation-date upper bound,
start-date range, entry-status matching) are commented out in the staged source; the
batch writes matching rows without those filters (see Technical Observations in the
Functional Specification).

## 2. How to Access This Module

- Menu name: **Intake Rpt By Student Cls Crt Date** (module S552).
- The staged controller SST567CL contains **no authentication program call** (no
  SGM580 and no GETUSR); access is enforced by the calling menu and IBM i object
  authority.
- Operator keys: Cmd01 = Return, Cmd02 = Multi School, Cmd04 = Multi Course Unit,
  Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SST567-User-Stories.md`):

1. US-001 -- Request the intake report by student class creation date span
2. US-002 -- Choose which entry statuses to include
3. US-003 -- Limit the report to selected schools and course units
4. US-004 -- Optionally schedule the report run for a later time today

## 4. Business Rules

### BR-001: The report runs as one background job on a centrally resolved run queue
On Accept the controller submits a single batch job that calls the batch wrapper
SST568JQ, on the job queue resolved by the menu control utility (MENU16, queue
reference 9322). A job-queue notification (MSGJOBQ, key INTAKE_RPT) is posted so the
requesting user is informed that the job has been scheduled.
Source: SST567CL.CLP (MENU16 9322, SBMJOB, MSGJOBQ 'INTAKE_RPT').

### BR-002: Student class creation dates define the extraction span
The panel collects a creation date from and a creation date to (screen format
DDMMYYYY, converted to YYYYMMDD for processing). The batch extraction starts the read
of the creation-date-ordered student movement listing at the from-date (SETLL), so
the report covers classes created from that date onward. After the 271117 amendment
the creation-date upper-bound break in the batch extract is commented out (see
Technical Observations).
Source: SST567.RPG date conversion; SST568.RPG SETLL WFRDT on SSTMTML5.

### BR-003: Student class start dates are collected as a secondary range
The panel also collects a student class start date from and to (DDMMYYYY). These
values are staged for the batch job; the batch-level start-date range filter (record
start date between the two values) is commented out in the staged source as of 271117,
so the start-date range no longer restricts the extraction in this version.
Source: SST567.RPG; SST568.RPG commented filter block (lines marked 27117C).

### BR-004: At least one entry status must be selected, and only 'X' is accepted
Six entry statuses are offered: NEW, NWI, RJN, COV, ADV, TFR. At least one must be
marked 'X' ("At least one entry status must be selected." -- error 3); any other
character in a status field is rejected ("Please use 'X' only" -- error 4). The
batch-level matching of the selected statuses against the record entry transaction
code is commented out in the staged source as of 271117 (see Technical Observations),
so in this version the selection is collected and staged but does not filter the
batch rows.
Source: SST567.RPG status validation; SST568.RPG commented SMTETX matching.

### BR-005: Report inclusion selection
The panel carries report-inclusion fields (REP1, REP2). The REP1 flag is honoured by
the batch job: when REP1 is 'X' the report is directed to the printer file SST570RP
(180 lines, CPI 12). The REP2 path (duplex printer file SST570R2) and the "at least
one report must be selected" check (error 21) were commented out by the 271117
amendment; only REP1 remains active in the staged source.
Source: SST567.RPG / SST567FM.DSPF (REP2 and error 21 commented); SST568JQ.CLP
(OVRPRTF SST570RP when REP1 = 'X').

### BR-006: School scope is single, multi, or all, with user store authorization
The user may enter one school number, invoke the multi-school selector (Cmd02, program
SST632), or leave the field blank. A single entered school must exist in the store
master (TBLSTR) and the user must be authorised for it (SGM527 check, "You are not
authorised to access this school." -- error 14/15 family message). A blank school
expands at accept time to the stores the user is authorised for, per the user store
authorisation (SGM527 user-store authorisation read). A multi-selection write-protects
the field showing "Multi-selected".
Source: SST567.RPG CHKSTR and WRTDTA (SGM527 call active in this panel).

### BR-007: Course unit scope is single, multi, or all
The user may enter one course unit code, invoke the multi course-unit selector
(Cmd04, program SST633), or leave the field blank. A single code must exist in the
course unit listing (SGMCCUL1); a multi-selection write-protects the field; a blank
expands at accept time to all course units in the course unit listing.
Source: SST567.RPG CHKCRU and WRTDTA unit scope.

### BR-008: On accept the scope is staged into per-job work file members
Before submission the controller creates a unique work file member (MBRGET), adds it
to the scope work files WRKDLC (schools) and WRKDPT (course units), and overrides
them. On Accept the panel writes one row per in-scope school into WRKDLC and one row
per in-scope course unit into WRKDPT. The batch job re-binds the same member and
removes it on completion (ZAPMBR). A Cancel (Cmd01) removes the member immediately.
Source: SST567CL.CLP, SST567.RPG WRTDTA, SST568JQ.CLP.

### BR-009: The batch extraction walks the creation-date listing from the from-date
The batch step SST568 first clears the per-run extract member, then performs SETLL at
the from-date on the student movement transaction listing SSTMTML5 (keyed in
creation-date order) and reads forward from that point, writing the selected rows to
the extract work file. In the staged source the loop-level filters (creation-date
upper bound, start-date range, entry-status match) are commented out (271117); rows
carry the extract type flag (SWTYPE) as written.
Source: SST568.RPG lines 62-90 region (27117C markers).

### BR-010: Enrichment and printing
The enrichment step SST569 (Not found in staging) processes the extract rows; the
batch wrapper then directs the report to printer file SST570RP (180 lines, CPI 12)
when REP1 is 'X' and calls the report program SST570 (Not found in staging). Report
layout: Unable to determine from source code.
Source: SST568JQ.CLP (OVRPRTF, CALL SST569/SST570).

### BR-011: Optional run date and time must be consistent and not in the future
Both run fields are either zero (immediate run) or both populated. When populated: the
run date must be a valid date (century via DAT505, calendar check via IDATE, year
range via DAT506) and must not be later than the current system date; the run time
must be in the range 000000-235959 with minutes and seconds each at most 59, and when
the run date is today the run time must be at or after the current system time.
Source: SST567.RPG run-at validation block (same family pattern as SST867).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SST567 via controller SST567CL] --> B[Enter school, unit, creation date span, start date span, entry statuses, optional run date/time]
    B --> C{User command}
    C -->|Cmd01| Z[End; work member removed]
    C -->|Cmd02| M1[Multi-school selector SST632]
    C -->|Cmd04| M2[Multi course-unit selector SST633]
    M1 --> B
    M2 --> B
    C -->|Cmd07 Accept| D{Validations}
    D -->|school or unit invalid| B
    D -->|date span invalid| B
    D -->|no entry status selected| B
    D -->|valid| E[Write scope rows to WRKDLC and WRKDPT]
    E --> F{Run date supplied}
    F -->|yes| G[Schedule job with SCDDATE and SCDTIME]
    F -->|no| H[Submit job now]
    G --> I[Notify user via MSGJOBQ INTAKE_RPT]
    H --> I
    I --> J[Batch SST568JQ: SST568 reads SSTMTML5 from creation-date SETLL point]
    J --> K[SST569 enriches extract rows]
    K --> L{REP1 equals X}
    L -->|yes| M[OVRPRTF SST570RP 180 lines CPI 12]
    L -->|no| N[No report override]
    M --> O[SST570 prints report]
    N --> O
    O --> P[Cleanup: DLTOVR and ZAPMBR all work members]
    P --> Z
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | School | If a single number is entered, it must exist in the store master and the user must be authorised for it (SGM527) | School error (existence) or "You are not authorised to access this school.", field flagged, restart |
| V-02 | Course Unit | If a single code is entered, it must exist in the course unit listing | Course unit error, field flagged, restart |
| V-03 | Creation date From/To | Valid dates in DDMMYYYY form; the span is staged for the batch SETLL point | Date error, field flagged, restart (details per family pattern) |
| V-04 | Start date From/To | Collected and staged; batch-level filtering of this range is commented out as of 271117 | Date error where applicable; no batch effect in this version |
| V-05 | Entry statuses | At least one of NEW/NWI/RJN/COV/ADV/TFR marked 'X' | "At least one entry status must be selected." (error 3) |
| V-06 | Entry status characters | Only 'X' accepted in status fields | "Please use 'X' only" (error 4) |
| V-07 | Run at Date | Optional; if present must be a valid date, in year range, not later than today | Run date errors, field flagged, restart |
| V-08 | Run at Time | Optional; must be set when the run date is set; range 000000-235959; if run date is today, not before current time | Run time errors, field flagged, restart |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Store Master | TBLSTR | Read -- school validation, school name, blank-school expansion |
| Course Unit Listing | SGMCCUL1 | Read -- unit validation, blank-unit expansion |
| Student Movement Transaction Listing | SSTMTML5 | Read (creation-date ordered) -- source of the batch extraction |
| Student Movement Transaction Master | SSTMTM | Parent physical file of SSTMTML5 (layout staged) |
| Scope work file: schools | WRKDLC | Write (panel) / Read (batch) -- per-run member |
| Scope work file: course units | WRKDPT | Write (panel) / Read (batch) -- per-run member |
| Intake extract work file | WRKSST (family pattern) | Cleared, written (SST568), read (SST569) -- per-run member |
| Enriched report data | Physical name: Unable to determine from source code (written by SST569, Not found) | Read by SST570 report |
| Printer file: main report | SST570RP | 180 lines, CPI 12 (OVRPRTF) |
| Printer file: duplex report | SST570R2 | Referenced by commented-out REP2 path (271117) |
| Menu Control | MENUCTL | Read (chain key 1) -- screen header/footer |
| User Preference | MENUPRF | Read (chain by user id) -- resolving the user number |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SST567CL | MBRGET | Unique work member name | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST567CL | ADDMBR | Add work file members | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST567CL | SST567 | Selection panel | Available (staged, same folder) |
| SST567CL | MENU16 | Resolve run queue for reference 9322 | Available (CTLSRC) |
| SST567CL | SST568JQ (SBMJOB) | Batch job wrapper | Available (staged, same folder) |
| SST567CL | MSGJOBQ | Notify user the job was scheduled | Available (CTLSRC) |
| SST567CL / SST568JQ | ZAPMBR | Remove work members | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST567 | SST632 | Multi-school selector | Available (staged in _SUBPROGRAMS) |
| SST567 | SST633 | Multi course-unit selector | Available (staged in _SUBPROGRAMS) |
| SST567 | SGM527 | User store authorization (active) | Available (staged in _SUBPROGRAMS) |
| SST567 | SGM525, DAT506, DAT505, IDATE, DATGET, DATCHG, DATE10, DAT507, DAT508 | Date validation/conversion/display | Available (staged _SUBPROGRAMS / CTLSRC) |
| SST568JQ | SST568 | Creation-date extraction | Available (staged, same folder) |
| SST568JQ | SST569 | Enrichment | Not found |
| SST568JQ | SST570 | Report | Not found |

### Database Files Used

Panel: TBLSTR, SGMCCUL1 (read), WRKDLC, WRKDPT (write), MENUCTL, MENUPRF (read).
Batch: SSTMTML5 (read), WRKSST (per-run member), printer SST570RP (OVRPRTF when
REP1='X'). Enriched work file and SST570 report output details: Unable to determine
from source code.

## 9. Security and Authorization

The controller SST567CL performs no authentication program call:
"No CLP wrapper auth -- no SGM580/GETUSR call exists in the staged entry point;
access is enforced by the calling menu and IBM i object authority."
Unlike the sibling panel SST867, the user store authorisation (SGM527) check is
ACTIVE in SST567: a single school entry is rejected when the user is not authorised
for the store, and the blank-school expansion is bounded by the user's authorised
stores. The batch job runs under the submitting profile's authority.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| (1) | School selected does not exist. | Single school number not in store master |
| (2) | Course unit selected does not exist. | Single course unit code not in course unit listing |
| 3 | At least one entry status must be selected. | No status marked 'X' on Accept |
| 4 | Please use 'X' only | A status field holds a character other than 'X' |
| (date) | Date errors from the date validators | Invalid/invalid-range creation or start dates (family pattern) |
| 14/15 | You are not authorised to access this school. | SGM527 store authorisation fails for a single school (active in this panel) |
| run | Run at Date/Time errors | Same family rules as SST867 (see Section 6) |
| 21 | At least one report must be selected. | Commented out (271117) -- not raised in this version |

Exact error numbers and texts as recorded in the staged SST567.RPG error table; where
the table entry is a family-pattern message, the wording above is the family text.

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Batch filters disabled (271117) | The creation-date upper bound, the start-date range and the entry-status matching in SST568 are commented out; the extraction walks the listing from the SETLL point and the staged status selection does not filter batch rows. Business users selecting statuses may receive a broader report than the selection implies. |
| Report inclusion partially disabled | REP2 and the "at least one report" check are commented out; only the REP1 printer override (SST570RP) remains. |
| Enrichment and report programs not staged | SST569 and SST570 are Not found in staging; enriched layout and report layout: Unable to determine from source code. |
| Printer files not staged | SST570RP / SST570R2 DDS not staged; only OVRPRTF parameters (180 lines CPI 12; duplex) are evidenced. |
| No completion feedback | The panel returns to the menu after MSGJOBQ; there is no on-screen confirmation that the report printed. |

## 12. Considerations for Modernisation

- Reconcile the 271117 batch-side disablement with the panel: either restore the
  creation-date upper bound / start-date / status filters in the batch step or remove
  the corresponding panel fields, so the selection and the output agree.
- The MBRGET/ADDMBR/OVRDBF per-run work member pattern and the creation-date SETLL
  walk repeat across the SST intake report family; a keyed query or table-valued
  function would simplify migration.
- Hard-coded values: queue reference 9322, MSGJOBQ key INTAKE_RPT, printer geometry
  in OVRPRTF.
- Staging SST569 and SST570 is required to complete the report layout documentation.

---

*End of SST567 Business Rules Wiki -- Business View v2.0, module S552.*
*Sources: 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ (SST567CL.CLP, SST567.RPG, SST567FM.DSPF, SST568.RPG, SST568JQ.CLP).*

# Print Teacher Token Rate Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Print
Teacher Token Rate Listing module (STC905, a batch print program) in plain business
language. It is intended for business stakeholders, system analysts, testers, and
anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**Provenance:** copied+adapted from the S415 set
(415_Print_Teacher_Token_Rate_Listing). S-No metadata updated S415 -> S602 and the
entry-point difference noted (batch rule 10.2). All rules are unchanged and were
re-verified against the same staged source.

STC905 prints the **Teacher Token Incentive Rate List**: a complete listing of every
record in the YMS Teacher Token Pay Rate table (STCTPX), with effective date, end
date, description, working hours from/to, and the incentive rate percentage. It is a
batch-type job with no interactive screens. For module S602 the menu calls STC905
directly (no CLP wrapper, no SBMPGM driver). The same program is also documented
under S415, where the Teacher Token Rate Maintenance module (STC904, S411) submits it
via Cmd05, which calls SBMPGM with program name 'STC905'. The selection and report
logic is identical on both entry paths.

**Print file references:** HEADER / DETAIL / FOOTER record formats on a 132-column
sensitive printer file -- confirmed from local read of
01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\STC905RP.PRTF (note: the
RPG declares the printer file as STC905RPO while the staged PRTF member is named
STC905RP -- see Known Gaps).

---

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
13. [Version History](#13-version-history)

---

## 1. System Overview

STC905 is a batch report program ("Printing of Teacher Token Incentive List", created
2/09/2026 by Janice Tay). It reads the ENTIRE rate table from the lowest key and
writes one detail line per band to the printer file, with paginated headers and a
final footer. There is no filtering, no selection, and no interactive component.

Key behaviours:

- **Full-table print:** SETLL *LOVAL then sequential READ to end-of-file -- every
  record prints, open and closed bands alike.
- **Page headers:** a header (program id 'STC905', centred system name from MENUCTL,
  submitter user id, report title "Teacher Token Incentive Rate List", date/time/page,
  and column headings) is written on the first line and again after each page overflow.
- **Detail lines:** Effective Date, End Date, Description (60 chars), From Hours, To
  Hours, Incentive Rate % -- dates converted from stored YYYYMMDD to DD/MM/YYYY via
  DAT507.
- **Footer:** "**** END OF REPORT ****" after the last record; the footer is also
  re-issued after any page overflow at end of data.

| Property | Value |
|---|---|
| Module Name | Print Teacher Token Rate Listing (S602) |
| Primary Program | STC905 (batch-type, no interactive screen) |
| Entry (S602) | Menu calls STC905 directly -- no CLP wrapper, no SBMPGM driver |
| Alternate entry (S415) | SBMPGM (batch program submission utility), parameter 'STC905' |
| Alternate trigger (S415) | STC904 (Teacher Token Rate Maintenance, S411) Cmd05 |
| Controller | None of its own |
| Printer File | Declared STC905RPO in the RPG; staged PRTF member named STC905RP (mismatch -- see Known Gaps) |
| Primary Database File | STCTPX -- YMS Teacher Token Pay Table (read-only, full scan) |
| Related Files | MENUCTL (System Control, report header text) |
| Business Area | Music School Administration -- Teacher Payroll / Token Incentive (YMS) |
| Created | Janice Tay, 2/09/2026 |

---

## 2. How to Access This Module

**Primary entry (S602):** the menu item "Print Teacher Token Rate Listing" calls
STC905 directly. There is no CLP wrapper and no SBMPGM driver on this path:

| Step | Action |
|---|---|
| 1 | A user selects S602 "Print Teacher Token Rate Listing" from the menu |
| 2 | The menu calls STC905 directly |
| 3 | STC905 reads the full rate table and writes the Teacher Token Incentive Rate List to the output queue / printer |

**Alternate entry (S415):** the same program is submitted as a **batch job via
SBMPGM**:

| Step | Action |
|---|---|
| 1 | A user opens Teacher Token Rate Maintenance (STC904, module S411) |
| 2 | The user presses Cmd05 (Print) on the browse screen |
| 3 | STC904 calls SBMPGM with parameter 'STC905' |
| 4 | SBMPGM submits STC905 as a batch job |
| 5 | STC905 runs with the identical selection/report logic |

Both entries run the same program with no parameters: full-table print either way.
The SBMPGM interface (parameter 1 = program name to submit) is documented from the
STC904 call site; SBMPGM itself is Available (CTLSRC) but not staged, so its internal
queue/output-queue selection cannot be described from source code.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC905-User-Stories.md.

- **US-001:** Print the full Teacher Token Incentive Rate List on demand
- **US-002:** Identify who requested the print and when (report header)
- **US-003:** Receive paginated output with a clear end-of-report marker

---

## 4. Business Rules

### BR-001: Batch-Type Program -- No Interactive Component; Two Documented Entry Paths

**Rule:** STC905 contains no display file and no operator interaction. For module
S602 the menu calls STC905 directly (no CLP wrapper, no SBMPGM driver). For module
S415 the program is submitted as a batch job (SBMPGM, parameter 'STC905') from the
STC904 Cmd05 action. The selection and report logic is identical on both paths.

Source: STC905.RPG (no WORKSTN file declared; only MENUCTL, STCTPX, printer file);
S602 menu row in Menu and Programs CSV (Called Program = STC905, direct call);
STC904.RPG lines 479-482 (CALL 'SBMPGM' PARM 'STC905').

---

### BR-002: Full-Table Print -- No Filtering

**Rule:** The program positions at the lowest key (SETLL *LOVAL) and reads every
record of the rate table to end-of-file. Every band prints -- there is no date-range,
status, or category filter.

Source: STC905.RPG lines 63-99 (PRTDTA: SETLL *LOVAL; READ loop with indicator 55).

---

### BR-003: Report Header Carries Submitter, Date, Time, and Page

**Rule:** The HEADER record shows: program id 'STC905', the submitting user's profile
(read from the job's SDS, positions 254-263), the centred system name from System
Control (MENUCTL), the report title "Teacher Token Incentive Rate List", the run date
(from DATE10), the run time, and the page number. The header is written at start
(indicator 01 on) and re-written after every page overflow.

Source: STC905.RPG lines 11-13 (USERID from SDS 254-263), 40-46 (MENUCTL + DATE10),
20-21 (SETON 01), 52-59 (OVRFLW: header when indicator 01 on); STC905RP.PRTF lines
6-70 (HEADER format).

---

### BR-004: Detail Line Layout

**Rule:** Each band prints as one detail line: Effective Date (DD/MM/YYYY), End Date
(DD/MM/YYYY), Description (up to 60 characters on the line although the file field is
40), Working Hrs From, Working Hrs To, and Incentive Rate % (with a % suffix). Stored
dates are converted from YYYYMMDD via DAT507.

Source: STC905.RPG lines 69-94 (field moves + DAT507 conversions + WRITEDETAIL);
STC905RP.PRTF lines 80-96 (DETAIL format, 132-column page).

---

### BR-005: Page Overflow Handling

**Rule:** Before each detail line the program checks the overflow indicator (01). When
the printer signals a page end, the header is re-written on the new page (indicator 01
reset). At end of data, if a page just overflowed, the header is re-written once more
before the footer.

Source: STC905.RPG lines 26-27 (N10 -> OVRFLW then WRITEFOOTER), 93-94 (EXSR OVRFLW
before WRITEDETAIL).

---

### BR-006: End-of-Report Footer

**Rule:** After the last record, the FOOTER record "**** END OF REPORT ****" is
printed (centred at column 55).

Source: STC905.RPG line 27 (WRITEFOOTER); STC905RP.PRTF lines 101-109 (FOOTER format).

---

### BR-007: No Authorisation of Its Own

**Rule:** STC905 performs no authorisation check, and no SGM580/GETUSR call exists in
the staged entry point. The S602 menu entry (direct call, no CLP wrapper) and the
S415 entry (STC904 Cmd05 -> SBMPGM) carry no authorisation check either; access
control relies on the calling menu and IBM i object authority, plus whatever
output-queue controls SBMPGM applies on the S415 path (Unable to determine from
source code -- SBMPGM is not staged).

Source: STC905.RPG (no SGM580 or user-authorisation calls; USERID is read only for
the report header).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[S602 menu entry] --> C[Batch job STC905 starts]
    A2[STC904 Cmd05 S415 entry] --> B[CALL SBMPGM with STC905]
    B --> C
    C --> D[INIT: read MENUCTL header and DATE10 date]
    D --> E[Set page-start indicator and EXSR PRTDTA]
    E --> F[SETLL lowest key of STCTPX]
    F --> G[READ record loop until EOF]
    G --> H[Convert dates via DAT507 and move fields]
    H --> I{Page overflow indicator}
    I -->|on| J[WRITEHEADER new page]
    I -->|off| K[WRITEDETAIL]
    J --> K
    K --> G
    G -->|EOF| L{Overflow pending}
    L -->|yes| J
    L -->|no| M[WRITEFOOTER end of report]
    J --> M
    M --> N[End job]
```

---

## 6. Validation Rules

| # | Field / Action | Rule | Error Shown |
|---|---|---|---|
| -- | (none) | The program performs no data validation; every record read is printed as-is | n/a |

Note: A zero End Date prints as the converted zero date via DAT507; how DAT507 renders
a zero input cannot be determined from the staged sources (DAT507 itself is staged --
the conversion behaviour for zero is a utility concern).

---

## 7. Data Entities

- **Teacher Token Pay Rate band** (STCTPX) -- read-only full scan; the printed data
  source. Definition NOT staged (see Known Gaps).
- **System Control** (MENUCTL) -- report header centred name (CTLCTR).
- **Printer file** (STC905RPO / STC905RP) -- HEADER / DETAIL / FOOTER formats, 132
  columns.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Run date with century for the report header | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD -> DMY) | Available (CTLSRC) |

### Entries to This Module

| Entry (S No) | Caller | Mechanism | Purpose |
|---|---|---|---|
| S602 | Menu "Print Teacher Token Rate Listing" | Calls STC905 directly -- no CLP wrapper, no SBMPGM driver | Print the rate listing |
| S415 | STC904 (S411) Cmd05 | CALL 'SBMPGM' PARM 'STC905' | Batch submission of the rate listing |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STCTPX | Read (full sequential scan) | Rate bands to print |
| MENUCTL | Read | Report header text |

---

## 9. Security and Authorization

- No authorisation logic in STC905 (the USERID from SDS is for the report header
  only); no SGM580/GETUSR call exists in the staged entry point.
- The S602 entry (menu calls STC905 directly, no CLP wrapper) has no
  application-level check; access is enforced by the calling menu and IBM i object
  authority.
- The S415 submitting path (STC904 Cmd05 -> SBMPGM) also carries no authorisation
  check; control additionally relies on any output-queue controls SBMPGM applies
  (Unable to determine from source code -- SBMPGM not staged).

---

## 10. Error Messages

None. The program defines no error table and has no interactive error handling. A job
failure (e.g. file authority) would surface only in the batch job log.

---

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Detail |
|---|---|---|
| G1 | Printer file name mismatch | The RPG F-spec declares printer file **STC905RPO**; the staged PRTF member is named **STC905RP** (created as BIDEVPGM/STC905RP, text 'Teacher Token Incentive List'). Either a differently-named printer object exists in the target library, or the staged member is not the one actually compiled against. Unable to determine from source code. |
| G2 | STCTPX definition not staged | Field names/types inferred from RPG usage; physical key layout unconfirmed. |
| G3 | Folder name vs content | The staged folder is named "STC905_Print_New_Fee_Req_Payment_OS_List_YMS" (inherited from a sibling template), but the program's own header and printer text say "Printing of Teacher Token Incentive List" / 'Teacher Token Incentive List'. The program content is authoritative. |
| G4 | SBMPGM internals unknown | Not staged; queue/output-queue selection and job parameters cannot be described. Affects only the S415 entry path -- the S602 menu entry calls STC905 directly and does not use SBMPGM. |
| G5 | No filtering or parameters | The listing always prints the entire table; there is no way to print a subset (no parameters are defined). |
| G6 | Zero end date rendering | Open bands (zero End Date) are passed through DAT507; the exact printed rendering of a zero date cannot be determined from the staged sources. |

---

## 12. Considerations for Modernisation

- Simple batch report: one full scan, one detail line per record. Straightforward to
  re-implement as a spooled file query or modern report.
- Resolve the STC905RPO / STC905RP printer-object name discrepancy before re-hosting.
- Consider adding optional date-range parameters so users can print subsets.
- Only two shared utilities are used (DATE10, DAT507).

---

## 13. Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial Business Rules Wiki for STC905 from staged source (S415 set) |
| 2.0 | December 2026 | Copied+adapted from S415 set for S602: S-No metadata S415 -> S602; S602 documented as the direct-menu entry (no CLP, no SBMPGM); S415 SBMPGM path retained as the alternate entry; entry-point difference noted per batch rule 10.2; key facts re-verified against the staged source |

---

*End of STC905 Business Rules Wiki -- Business View v2.0*
*Sources: 01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\STC905.RPG, STC905RP.PRTF; submission path per 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904.RPG; shared utilities per 01_SOURCE_FILE\_SUBPROGRAMS\*
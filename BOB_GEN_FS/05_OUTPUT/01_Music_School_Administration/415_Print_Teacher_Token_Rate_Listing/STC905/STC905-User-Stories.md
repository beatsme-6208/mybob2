# Print Teacher Token Rate Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories for the Print Teacher Token Rate Listing
module (STC905, batch program submitted via SBMPGM). Each story is traced to the
staged source code (01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\
STC905.RPG and STC905RP.PRTF). Roles are expressed in plain business terms:
"school administration user" (the person who presses Cmd05 in the maintenance module)
and "batch operations" (whoever retrieves the printed output).

---

## Metadata

| Property | Value |
|---|---|
| Module | Print Teacher Token Rate Listing |
| Primary Program | STC905 (batch) |
| Submission | SBMPGM (parameter 'STC905'), triggered by STC904 Cmd05 |
| Menu | None direct -- invoked from Teacher Token Rate Maintenance (S411) |
| Access Level | No application-level check; menu access + IBM i object authority |
| Source Files | STC905.RPG (100 lines), STC905RP.PRTF (122 lines) |

---

## Story Map Overview

| Epic | Theme | Stories |
|---|---|---|
| Epic 1 | On-demand listing | US-001 |
| Epic 2 | Report identity and pagination | US-002, US-003 |

---

## How to Access This Module

The module has no menu entry of its own. It runs when a user presses Cmd05 (Print) on
the Teacher Token Rate Maintenance browse screen (STC904); STC904 calls SBMPGM with
program name 'STC905', which submits the batch job.

---

## Epic 1: On-Demand Listing

### US-001 | Print the full Teacher Token Incentive Rate List on demand

**As a** school administration user
**I want to** produce a printed listing of the entire token incentive rate table from
the maintenance screen
**So that** I have an archival or audit copy of the current rate structure.

**Acceptance Criteria:**
- [ ] Cmd05 on the STC904 browse screen submits the batch job (SBMPGM, 'STC905');
      no interactive printing occurs in the maintenance screen.
- [ ] The batch job reads every record of the rate table from the first to the last
      (no filtering or parameters exist).
- [ ] Each band prints one detail line: Effective Date, End Date, Description, From
      Hours, To Hours, Incentive Rate % (dates DD/MM/YYYY).

Source: STC904.RPG lines 479-482 (PRINT subroutine); STC905.RPG lines 63-99 (PRTDTA
full scan + WRITEDETAIL); STC905RP.PRTF lines 80-96 (DETAIL layout).

---

## Epic 2: Report Identity and Pagination

### US-002 | Identify who requested the print and when

**As a** batch operations reviewer
**I want** the report header to show the submitter, date, time, and page number
**So that** I can trace each print run.

**Acceptance Criteria:**
- [ ] The header line shows: 'STC905', the submitting user's profile (from the job's
      SDS), the centred system name (MENUCTL), the title "Teacher Token Incentive
      Rate List", 'Date:', 'Time:', 'Page:' fields.
- [ ] The date comes from DATE10 at run time; the time and page number from the
      printer file's built-in fields.

Source: STC905.RPG lines 11-13, 40-46; STC905RP.PRTF lines 6-39.

---

### US-003 | Receive paginated output with a clear end-of-report marker

**As a** batch operations reviewer
**I want** repeated headers on each page and an explicit end marker
**So that** I can assemble multi-page output correctly.

**Acceptance Criteria:**
- [ ] A header is written at the start and again after each page overflow.
- [ ] Column headings (Effective Date / End Date / Description / From Hours / To
      Hours / Incentive Rate %) repeat with each header.
- [ ] After the last record, "**** END OF REPORT ****" prints centred.
- [ ] If a page overflow is pending at end of data, one more header is written before
      the footer.

Source: STC905.RPG lines 20-27, 52-59, 93-94; STC905RP.PRTF lines 41-70 (column
headings), 101-109 (FOOTER).

---

## Known Gaps and Business Risks

- **Printer file name mismatch:** RPG declares STC905RPO; staged PRTF member is
  STC905RP (G1 -- Unable to determine from source code which object is live).
- **No filtering:** the whole table always prints; no subset option exists (G5).
- **SBMPGM internals unknown:** queue selection cannot be described from staging (G4).
- **Zero end date rendering** of open bands is a DAT507 behaviour not provable here
  (G6).

---

## Considerations for Modernisation

- Add optional date-range / status parameters for subset printing.
- Resolve the printer-object name discrepancy before re-hosting.
- Re-implement DATE10 / DAT507 dependencies.

---

*End of STC905 User Stories -- Business View v2.0*
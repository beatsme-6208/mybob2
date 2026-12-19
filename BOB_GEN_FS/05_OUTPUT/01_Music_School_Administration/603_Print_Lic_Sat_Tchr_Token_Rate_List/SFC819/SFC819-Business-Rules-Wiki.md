# Print Lic/Sat Tchr Token Rate List
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Print
Lic/Sat Tchr Token Rate List module (S-No S603; program SFC819, called directly from
the print menu -- no CLP wrapper and no batch submission utility) in plain business
language. It is intended for business stakeholders, system analysts, testers, and
anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a print job that runs in the current (menu) job: it lists every
Licence/Satellite (LIC/SAT) teacher token incentive pay rate record held in the rate
file (SFCTPX) on a 132-column report titled "Licensee/Satellite Teacher Token
Incentive Rate List". There is no interactive screen.

**Entry-point note (S603):** this menu entry calls SFC819 directly. A sister entry
(S418, "Print Lic/Sat Tchr Token Rate List") submits the very same report program
through the shared batch print utility SBMPGM (background job, GETQJ queue
resolution, MSGJOBQ confirmation message). The selection and report logic of SFC819
are identical under both entries; only the entry point differs.

**Provenance:** this S603 document set was copied+adapted from the S418 document set;
the report-logic content is unchanged and the entry-point description was updated
for the direct menu call.

**Printer file references:** SFC819RP (HEADER / DETAIL / FOOTER records) -- confirmed
from local read of
01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819RP.PRTF.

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

---

## 1. System Overview

The Print Lic/Sat Tchr Token Rate List module produces a printed listing of all LIC/SAT
teacher token incentive pay rates. The menu option (S603) calls the report program
SFC819 directly in the current job: there is no CLP wrapper and no batch submission
utility, so no SBMPGM/GETQJ/MSGJOBQ involvement exists in this entry path. (The
sister entry S418 submits the same program through the shared batch print utility
SBMPGM; the report logic is identical under both entries.)

SFC819 itself takes no parameters, reads the rate file (SFCTPX) from the beginning to
the end, and writes one report detail line per rate record: effective date, end date,
description, from-hours, to-hours, and incentive rate %. The report header carries the
system name (from the System Control file), the run date and time, the page number, and
the user's profile name (the job running SFC819 is the current menu job); the footer
prints "**** END OF REPORT ****".

The module is read-only with respect to databases: it only reads SFCTPX and MENUCTL.

| Property | Value |
|---|---|
| Module Name | Print Lic/Sat Tchr Token Rate List |
| S No. | S603 (sister entry S418 uses the same program via SBMPGM) |
| Primary Program | SFC819 (report program, called directly) |
| Controller | None -- the menu calls SFC819 directly in the current job (no CLP, no batch wrapper) |
| Printer File | SFC819RP (HEADER / DETAIL / FOOTER; 132-column SCS) |
| Database Files Read | SFCTPX (LIC/SAT token pay rate records), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |

---

## 2. How to Access This Module

The module is reached from the print menu option "Print Lic/Sat Tchr Token Rate List"
(S-No S603). The exact menu option number was not confirmed from source code.

The menu calls SFC819 directly in the current job. There is no CLP wrapper, no batch
submission, and no confirmation message in this entry path; the report spools to the
current job's output queue. (The S418 entry instead calls SBMPGM with Parameter 1 =
'SFC819', which resolves queues via GETQJ and submits the same report as a background
job with an MSGJOBQ confirmation.)

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Print Lic/Sat Tchr Token Rate List |
| 3 | Select the option; the menu calls SFC819 directly |
| 4 | SFC819 runs in the current job |
| 5 | The report prints to the current job's output queue |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SFC819-User-Stories.md.

- **US-001:** Print the full LIC/SAT token incentive rate list on demand
- **US-002:** Identify on the report who ran it, when, and on which page
- **US-003:** Run the report in the current job without a background submission

---

## 4. Business Rules

### BR-001: The Menu Calls the Report Program Directly (No CLP, No Batch Utility)

**Rule:** The S603 menu entry calls SFC819 directly in the current job. There is no
CLP wrapper and no batch submission utility in this entry path: SBMPGM, GETQJ, and
MSGJOBQ are not involved, and no SGM580/GETUSR or other authorisation call exists in
the staged entry point. Access is enforced by the calling menu and IBM i object
authority. The sister entry S418 submits the same program through SBMPGM (background
job, queue resolution via GETQJ, confirmation via MSGJOBQ); SFC819's selection and
report logic are identical under both entries.

Source: S603 menu manifest row (Called Program = SFC819, no Parameter 1 wrapper);
SFC819.RPG (no *ENTRY PLIST, no CALL to any wrapper or authority program).

### BR-002: SFC819 Takes No Parameters and Runs Headless

**Rule:** The report program has no parameter list and no display file. It runs to
completion in one pass: initialise, print all data, print the footer, end.

Source: SFC819.RPG lines 16-31 (EXSR INIT; SETON 01; SETOF 10; EXSR PRTDTA; N10 ->
OVRFLW; WRITE FOOTER; SETON LR; RETRN); no *ENTRY PLIST.

### BR-003: Every Rate Record Is Printed -- No Filtering

**Rule:** The program positions the rate file at its lowest value and reads it
sequentially to the end. There is no date filter, no school filter, and no status
filter: every SFCTPX record produces one detail line, including records whose end date
is zero (open-ended validity).

Source: SFC819.RPG lines 65-97 (*LOVAL SETLL SFCTPX; READ SFCTPX loop DOWEQ on
end-of-file indicator 55; no conditional skip).

### BR-004: Detail Line Content

**Rule:** Each detail line shows: effective date and end date (both converted from
year-month-day to day-month-year for printing), description (60 characters), from-hours
and to-hours (working hours band), and the incentive rate % (printed with a % sign).

Source: SFC819.RPG lines 69-94 (DAT507 conversions for SFPSDT/SFPEDT; moves of
SFPFRH/SFPTOH/SFPRAT/SFPDSC into work fields); SFC819RP.PRTF DETAIL record (WFPSDT,
WFPEDT, WFPDSC, WFPFRH, WFPTOH, WFPRAT with EDTWRD '%').

### BR-005: Report Header and Footer Content

**Rule:** The header (written at job start and at every page overflow) shows: the
program name 'SFC819', the centred system name from System Control, the run date (from
DATE10, with century) and time, the page number, the submitting user's profile name
(read from the job's SDS area), and the title "Licensee/Satellite Teacher Token
Incentive Rate List" with column headings. The footer prints "**** END OF REPORT ****".

Source: SFC819.RPG lines 11-13 (SDS USERID), 40-46 (MENUCTL chain; DATE10), 52-59
(OVRFLW writes HEADER when indicator 01 is on); SFC819RP.PRTF HEADER and FOOTER
records.

### BR-006: Page Overflow Handling

**Rule:** Indicator 01 is turned on at program start and turned off after each header
write. Before every detail line the program checks for overflow; when the printer
signals overflow (indicator 01 still on), a new header is written and the flag reset.
After all data, if a header is still pending (indicator 01 on -- e.g. zero records), it
is written before the footer.

Source: SFC819.RPG lines 20-27 (SETON 01; SETOF 10; N10 -> OVRFLW; WRITE FOOTER),
52-59, 93 (EXSR OVRFLW inside the read loop).

### BR-007: The Module Never Writes Database Records

**Rule:** Both database files are opened for input only. The only output is the
printer file. There is no maintenance, no update, and no delete anywhere in the program.

Source: SFC819.RPG lines 7-9 (MENUCTL IF; SFCTPX IF; SFC819RPO E PRINTER).

### BR-008: No Authority Check Inside the Report Program

**Rule:** SFC819 performs no user authority check of its own. The user identity seen on
the report header is the profile of the job that ran it (the submitting user for a
batch job, or the current user in INTERACT mode). Access is governed by the menu and
IBM i object authority.

Source: SFC819.RPG lines 11-13 (SDS USERID read only); no CALL to any authority
program.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Print menu option, S603] --> B[CALL SFC819 directly in current job]
    B --> G[SFC819 init: MENUCTL chain, DATE10 run date]
    G --> H[Position SFCTPX at lowest value]
    H --> I[Read each rate record]
    I --> J[Convert dates, move hours, rate, description]
    J --> K{Page overflow?}
    K -- yes --> L[Write report header, reset flag]
    K -- no --> M[Write detail line]
    L --> M
    M --> N{More records?}
    N -- yes --> I
    N -- no --> O[Write pending header if any, then END OF REPORT footer]
    O --> P[Job ends]
```

(S418 entry variant, for reference: menu -> SBMPGM -> GETQJ resolves jobq/jobd/outq;
if jobd is 'INTERACT' then CALL SFC819 in the current job, else SBMJOB 'CALL SFC819'
with MSGJOBQ confirmation; from there the flow is identical.)

Narrative:

1. The menu calls SFC819 directly; the report runs in the current (menu) job.
2. SFC819 initialises (system name, run date) and reads the rate file from the
   beginning.
3. Each record becomes one detail line with converted dates, hours band, rate, and
   description; page overflows trigger a fresh header.
4. After the last record the footer is written and the job ends.

---

## 6. Validation Rules

None. The program accepts no input and performs no validation; it prints every record
in the file.

---

## 7. Data Entities

### LIC/SAT Token Pay Rate Record (SFCTPX)

**Purpose:** The data being printed. Each record is one effective-dated pay rate for
the LIC/SAT teacher token incentive scheme. Fields used by SFC819 (by name only; the
SFCTPX file definition is not staged): effective date, end date, description, from
hours, to hours, token/incentive rate %. Full record layout: Unable to determine from
source code.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name printed on the report header. Read-only.

### Report Output (SFC819RP)

**Purpose:** The spooled report definition (HEADER / DETAIL / FOOTER). Not a database
entity; documented in the ERD as the output of the run.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Run date with century for the report header | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD -> DMY) | Available (CTLSRC) |

Note: SBMPGM, GETQJ, and MSGJOBQ (all Available (CTLSRC)) belong to the S418 batch
entry only and are NOT called from the S603 direct-entry path.

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SFCTPX | Read (sequential, lowest value to end) | Primary entity |
| MENUCTL | Read (chain key 1) | Header system name |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None inside the module. The menu calls SFC819 directly; no SGM580/GETUSR or other authorisation call exists in the staged entry point. Access is governed by the calling menu and IBM i object authority. |
| User identity on report | Read from the job's SDS area (the profile of the current job that runs SFC819 -- the user who selected the menu option); no check is performed on it |
| Write authority | None -- databases are input-only; the only output is the printer file |
| Batch fallback | Not applicable in this entry: S603 always runs SFC819 in the current job. (The 'INTERACT' job-description fallback belonged to the S418 SBMPGM path.) |

---

## 10. Error Messages

None. The program has no message handling, and the S603 direct entry posts no
confirmation message. Spoolfile or printer errors surface only as standard IBM i job
messages -- Unable to determine from source code.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Rate file definition missing | The SFCTPX physical file source is not staged; field meanings are inferred from field names and report column labels. | BR-003, BR-004 |
| Whole-file print, no filter | Every record prints on every run -- including historical/expired rates and open-ended rates. There is no way to limit the output from the menu. | BR-003 |
| Open-ended end dates | Records with end date zero print as-is; the printed representation of a zero end date depends on the DAT507 conversion at run time and is not provable from this source alone. | BR-004 |
| Folder/template naming mismatch | The staged folder is named "Print_New_Fee_Req_Payment_OS_List_LIC_SAT" (a reused template name); the actual report title is "Licensee/Satellite Teacher Token Incentive Rate List". Cosmetic, but confusing during migration. | BR-005 |
| No authority gate | Anyone with menu access can run the listing; the report contains all rates for all periods. | BR-001, BR-008 |

---

## 12. Considerations for Modernisation

1. **Add selection criteria.** A modernised version should accept a date range or
   school filter instead of always printing the whole file.
2. **Add an authorisation gate** if the full rate listing is sensitive.
3. **Replace shared date utilities** (DATE10, DAT507) with native date handling.
4. **Keep the two entries aligned on migration.** S603 calls SFC819 directly while the
   S418 entry uses the shared SBMPGM wrapper (LDA job-queue override and GETQJ
   dependencies); document both paths before migration.
5. **Rename/re-home the report** to match its business purpose (the current file name
   reflects a reused "New Fee Req Payment" template).

---

*End of SFC819 Business Rules Wiki (Business View v2.0)*
*Provenance: copied+adapted from the S418 document set for S-No S603; entry point updated to direct menu call (same selection and report logic as the S418 SBMPGM entry)*
*Printer references confirmed from local read of 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819RP.PRTF*
*Business rules traced to local staged source: SFC819.RPG, SFC819RP.PRTF (SBMPGM.CLP applies to the S418 entry only)*
*Document standard: Business View v2 | December 2026*
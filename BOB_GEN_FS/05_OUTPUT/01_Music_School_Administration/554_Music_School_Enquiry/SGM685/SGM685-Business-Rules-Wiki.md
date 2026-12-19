# Music School Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Music School Enquiry** module
(module S554, primary program SGM685). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of
the Functional Specification.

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

The Music School Enquiry module is an interactive enquiry panel. The user optionally
enters a starting school (store) number, and a subfile lists the stores from that
point onward, limited to stores that carry the music-school flag in the store
extension master (TBLSTX field STBSCI = 'Y'). Each subfile row shows the store
number, store name, short name, region number, district and contact phone. The user
marks a row with 'I' (View Details) to display the full store detail screen: store
number and name, address lines 1-3, postal code, country code, telephone, manager
name, short name, store bank account, warehouse, district, region number, and the
store opening date (retrieved from the scene/scene-date fields via the date utility
DAT512 and formatted from YYYYMMDD to DD/MM/YYYY via DAT507). Cmd 01 (Return) ends
the program. There is no background job, no report and no data update in this module.

## 2. How to Access This Module

- Menu name: **Music School Enquiry** (module S554).
- **No controller (CLP) is staged for this module.** The staged entry point is the
  panel program SGM685 itself, which contains **no authentication program call**
  (no SGM580 and no GETUSR); access is enforced by the calling menu and IBM i object
  authority.
- Screen title line: "School Enquiry -" (screen panel SGM685-1).
- Operator key: Cmd 01 = Return (end). Line selection: 'I' = View Details.

## 3. User Stories

Short list (full text in `SGM685-User-Stories.md`):

1. US-001 -- List music schools from a starting school number
2. US-002 -- View the full details of a music school
3. US-003 -- End the enquiry

## 4. Business Rules

### BR-001: Only stores flagged as music schools appear in the list
The subfile is built by a forward read of the store master (TBLSTR); for each store
the store extension master (TBLSTX) is chained by store number, and the row is
displayed only when the extension flag STBSCI equals 'Y'. All other stores are
skipped. The flag is the music-school indicator for this module; the flag label
itself is not defined in the staged source (TBLSTX DDS not staged).
Source: SGM685.RPG LDSFLE subroutine (CHAIN TBLSTX, STBSCI ANDEQ 'Y' guard).

### BR-002: The list starts at the entered school number
When a starting school number is entered, the store master is positioned by chain if
the store exists (the store name is echoed on the header), and the read starts with
SETLL at that number; otherwise the read starts from the beginning of the file. The
subfile shows 13 rows per page of a 14-row area, filling the page by continuing the
forward read.
Source: SGM685.RPG NEWOPT (CHAIN/SETLL TBLSTR) and LDSFLE (page fill, SFLSIZ 14 /
SFLPAG 13 in SGM685FM.DSPF).

### BR-003: A listed row can be opened for detail with 'I'
Marking a subfile row with 'I' (View Details) causes the store to be re-chained in
the store master by its store number; the detail screen then displays the store's
name, short name, address lines 1-3, postal code, country code, telephone, manager
name, store bank account, warehouse number, district, region number, and the store
opening date.
Source: SGM685.RPG detail block (SEL IFEQ 'I', CHAINTBLSTR) and SCRN4 fields in
SGM685FM.DSPF.

### BR-004: The store opening date is retrieved through the date utility
For the detail screen, the program calls the date utility DAT512 passing the store's
scene identifier (STSCEN) and scene date (STSDAT), returning the opening date into
the working date field; the date is then converted from YYYYMMDD to DD/MM/YYYY by
DAT507 for display.
Source: SGM685.RPG detail block (CALL DAT512 with STSCEN/STSDAT; CALL DAT507
YMD-to-DMY into VTSDAT).

### BR-005: No background work, no updates
The module performs reads only: there are no output files, no batch submission and
no update/delete operations anywhere in the staged source.
Source: SGM685.RPG (read-only operations throughout).

### BR-006: Cmd 01 ends the program
The only operator key is Cmd 01 (Return), which sets the return indicator and ends
the program.
Source: SGM685.RPG END tag; SGM685FM.DSPF SCRN3 "Cmd 01 = Return".

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SGM685] --> B[MENUCTL header, system date via DATE10]
    B --> C[Enter optional starting school number]
    C --> D[NEWOPT: chain store master at start number, SETLL, load subfile page]
    D --> E[LDSFLE: forward read store master; keep rows with TBLSTX STBSCI flag Y]
    E --> F{User action}
    F -->|Cmd 01 Return| Z[End program]
    F -->|New start number| C
    F -->|Mark row I View Details| G[Chain store master by store number]
    G --> H[DAT512 retrieve opening date from scene fields]
    H --> I[DAT507 format date YYYYMMDD to DDMMYYYY]
    I --> J[Show store detail screen SCRN4]
    J --> F
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Line selection | 'I' (View Details) is the only accepted line mark; any other character is cleared | Row mark cleared, no action (no specific message defined in the staged source) |
| V-02 | Starting school number | Optional; a number that does not exist simply does not position the list (read starts at the top) | No error; store name header left blank |

No other validation exists in the staged source (no error message table is defined
in SGM685.RPG or SGM685FM.DSPF).

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Store Master | TBLSTR | Read -- list source, detail source (chain by store number) |
| Store Extension | TBLSTX | Read (chain by store number) -- STBSCI music-school flag |
| Menu Control | MENUCTL | Read (chain key 1) -- screen header/footer |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SGM685 | DATE10 | System date with century for the header | Available (CTLSRC) |
| SGM685 | DAT512 | Store opening date from scene fields | Available (staged in _SUBPROGRAMS) |
| SGM685 | DAT507 | Date format conversion YYYYMMDD to DD/MM/YYYY | Available (staged _SUBPROGRAMS / CTLSRC) |

### Database Files Used

TBLSTR (read, keyed), TBLSTX (read, keyed by store number), MENUCTL (read). No other
files. TBLSTX DDS is Not found in staging; its layout is documented from usage only.

## 9. Security and Authorization

No controller (CLP) is staged for this module, and the staged entry point SGM685
contains no authentication program call: "No CLP wrapper auth -- no SGM580/GETUSR
call exists in the staged entry point; access is enforced by the calling menu and
IBM i object authority." The module is read-only and exposes store master data
including manager name and store bank account to any user who can reach the menu
entry; data exposure is bounded by menu and object authority only.

## 10. Error Messages

No error message table is defined in the staged SGM685.RPG and no error message
texts are defined in SGM685FM.DSPF (the line selection field carries a CHECK(ER)
attribute; the message line is positioned by MSGLOC). Therefore: no module-specific
error messages -- Unable to determine from source code beyond what is stated here.

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| No controller staged | The calling chain (menu option to SGM685) is not in staging; how the panel is invoked and any parameter passing: Unable to determine from source code. |
| Store extension layout not staged | TBLSTX DDS is Not found; the meaning of STBSCI is documented only as the list-include flag for this music school enquiry. |
| DAT512 semantics | DAT512 is staged but its internal mapping from scene fields (STSCEN/STSDAT) to the opening date is outside this module's staged files; behaviour documented from the call site only. |
| No paging key active | The screen legend shows "Roll Keys to Page" but no ROLLUP handling exists in the staged RPG for SGM685 (contrast with SFC667, which implements ROLLUP(03)); page navigation beyond the 13-row page in this version: Unable to determine from source code. |
| Sensitive data on screen | The detail screen shows the store bank account (STBACT) and manager name to any user reaching the module; protection depends on menu and object authority. |

## 12. Considerations for Modernisation

- Add an explicit authorisation check (or rely on a centralised menu authority model)
  given the bank-account and manager exposure on the detail screen.
- Replace the forward-read-with-flag-filter subfile loading with a single query on
  the store master joined to the store extension for STBSCI = 'Y'.
- Reconcile the "Roll Keys to Page" legend with the missing ROLLUP handling.
- The DATE10/DAT512/DAT507 utility-call pattern for date display repeats across
  panels; a shared date-formatting service would simplify migration.

---

*End of SGM685 Business Rules Wiki -- Business View v2.0, module S554.*
*Sources: 01_SOURCE_FILE\SGM685_Music_School_Enquiry\ (SGM685.RPG, SGM685FM.DSPF). No CLP staged for this module.*

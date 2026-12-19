# Admin. Charge Generation Date Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern
the **Admin. Charge Generation Date Enquiry** module (S562). The module lists
the administrative charge items (by month, with day and charge amount) and lets
the user mark one item with "X" to select its item month, which is returned to
the caller.

The program header in the staged source calls the same program "Admin. Charge
Table Search"; the screen itself is labelled "Search For Admin. Charge".

## Table of Contents
1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The system keeps an administrative charge table: one line per charge item
month (item month in YYYYMM form, a day, a charge amount in dollars, and a
remark). This module is a subfile enquiry into that table. The user can:

- change the "Start at Item Month" search field (YYYYMM) and re-display;
- roll to the next page (14 lines per page);
- mark a line with "X" to select its item month, which the program returns as
  its result.

The screen header shows the system name (from the system control table) and the
system date and time.

## 2. How to Access This Module

- From the menu: select **Admin. Charge Generation Date Enq** (S562). The menu
  runs SGM609CL, which passes the sentinel month 999999 to SGM609.
- The CLP does NOT perform a program-level user-authority check; access is
  controlled by the calling menu and by IBM i object authority.
- A calling program may also run SGM609 directly with a specific item month to
  position the enquiry at that month (see BR-003).

## 3. User Stories

Short list -- full stories in `SGM609-User-Stories.md`:

1. US-001 View admin charge items
2. US-002 Search from a specific item month
3. US-003 Page through the admin charge list
4. US-004 Select an admin charge item month
5. US-005 Position the enquiry at a caller-specified month

## 4. Business Rules

### BR-001: No program-level authority check
The entry CLP (SGM609CL) contains no call to an authority program (no SGM580,
no GETUSR). It only declares the month parameter (999999) and calls SGM609.
Access is enforced by the calling menu and by IBM i object authority.
Source: SGM609CL (whole file).

### BR-002: Menu entry runs in "menu mode" with the sentinel month
SGM609CL always passes 999999 as the item month. A month other than 999999
tells the program it was started by a calling program, and the program raises a
"caller mode" indicator that changes the display attributes of the select
column (colours/underline) to distinguish the two modes.
Source: SGM609CL line 3; SGM609.RPG lines 33-35; SGM609FM.DSPF lines 15-18.

### BR-003: Caller mode positions the search at the passed month
When a specific item month (other than 999999 and non-zero) is passed, the
search starts at that month. The 06/10/2006 change ("Allow user to call enquiry
from menu and disable sel if only view record") introduced the caller-mode
indicator; in the staged source the RPG selection test itself does not check the
indicator, so the "X" selection is still processed (see BR-005) -- the staged
evidence only proves the visual mode distinction, not a hard disable.
Source: SGM609.RPG lines 33-35, 90-93.

### BR-004: Default search month is the beginning of the list
The search-start month field is computed as system date / 100 after the system
date variable is zeroed, i.e. the search starts at month 0 (the first record of
the table). A change dated 13/06/2012 ("Get system YM as item YM") replaced the
earlier logic that derived the start month from the actual system date
(conversion of the header date via the date utility); in the current staged
code the start month resolves to 0.
Source: SGM609.RPG lines 45-51 (dated 13062 changes; the DAT507 conversion of the header date is superseded).

### BR-005: Selection returns the item month to the caller
When the user marks a subfile line with "X" and confirms, the program copies
the selected line's item month into its (output) month parameter and ends. The
menu call discards the value; a calling program can use it as the chosen charge
item month.
Source: SGM609.RPG lines 90-93 (SEL = 'X' test; Z-ADD of the line's month to the parameter).

### BR-006: Display of amount and date
Each line shows: item month (YYYYMM), day (2 digits), charge amount (dollar
format, 7 digits with 2 decimals) and a 40-character remark. The subfile has no
date conversion calls; the "Date" in the header is the system date obtained
with century (DATE10) and shown DDMMYYYY.
Source: SGM609FM.DSPF (SCRN2 fields); SGM609.RPG DATE10 call.

### BR-007: Screen page size is 14 lines
The subfile holds 15 records and displays 14 per page; CHG re-runs the search
with the new "Start at Item Month", the roll key reads the next page, and Cmd
01 ends the program.
Source: SGM609FM.DSPF (SFLSIZ(0015) / SFLPAG(0014)); SGM609.RPG main loop.

### BR-008: Read-only access to the admin charge table
The module performs only keyed positioning and relative reads on the admin
charge table; no write, update or delete exists in the staged source.
Source: SGM609.RPG (file specs IF E, SETLL, READ only).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Admin. Charge Generation Date Enq S562] --> B[SGM609CL: month parameter 999999]
    B --> C[SGM609 entry: fetch system date with century]
    C --> D[Menu mode: default search month 0, caller-mode indicator off]
    D --> E[Fetch system name from MENUCTL]
    E --> F[Search admin charge table from month 0]
    F --> G[Load one page of 14 lines: month, day, amount, remark]
    G --> H{User action}
    H -- CHG: new item month --> F
    H -- Roll key --> I[Load next page]
    I --> H
    H -- X on a line then confirm --> J[Return selected item month to caller]
    J --> K[End]
    H -- Cmd 01 --> K
```

## 6. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | Month 999999 is the reserved "menu mode" sentinel; any other non-zero value is a literal start month and raises the caller-mode indicator. | SGM609.RPG lines 33-35 |
| V-2 | "Start at Item Month" is a 6-digit numeric entry (YYYYMM); no further format validation exists in the staged source. | SGM609FM.DSPF (XACIYM 6 numeric) |
| V-3 | Only characters allowed by the select field (X/E) are accepted in the select column; other characters are overwritten on re-display. | SGM609FM.DSPF (SEL CHECK(ER)); SGM609.RPG LDSFLE (SEL reset to blank per line) |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Admin charge item | SGMACT | Read-only subfile source; keyed by item month |
| System control | MENUCTL | Read-only; supplies the system name shown in the header and command line |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM609 | Main subfile enquiry program (called by SGM609CL) | Available (staged in this module's folder) |
| DATE10 | Returns the current system date with century (header display) | Available (CTLSRC) |

### Database Files Used

| File | Access |
|---|---|
| SGMACT | SETLL by item month; relative READ for paging |
| MENUCTL | CHAIN (key 1) then CLOSE |

## 9. Security and Authorization

- The CLP performs NO authority check (no SGM580, no GETUSR). See BR-001.
- The MENUCTL table is opened in update-capable mode (UC) but only read.
- SGMACT is opened input-only; the module is strictly read-only.
- Access control therefore relies on the calling menu and IBM i object authority.

## 10. Error Messages

No error message table is defined in the staged source for this module (the
display file has no ERR message text). A search that matches nothing produces an
empty subfile; no error is raised.

## 11. Known Gaps and Business Risks

- **SGMACT definition not staged**: the physical file definition is not in the
  staging area; the field behaviour is inferred from the RPG and DSPF. Marked
  "Not found" in Appendix A of the Functional Specification.
- **Stale header comment**: the 13/06/2012 change note says "Get system YM as
  item YM", but the current staged code resolves the start month to 0 (beginning
  of the list), not to the current system month. The behaviour documented here
  follows the code, not the comment.
- **Caller mode does not hard-disable selection in code**: the 06/10/2006 change
  note says selection should be disabled when a caller positions the enquiry for
  view only; the staged RPG only changes the select column's display attributes
  via the caller-mode indicator. The actual disable (if any) is not provable
  from the staged source.
- **No user authority check**: reliance on menu and object authority only.

## 12. Considerations for Modernisation

- Replace the sentinel-month/caller-mode indicator pattern with an explicit
  mode parameter and a real view-only mode (disable the select column
  programmatically, matching the documented 06/10/2006 intent).
- Add an explicit authority check or document the menu-authority reliance.
- The admin charge table maps directly to a relational table keyed by item
  month; the amount and remark fields are already business-shaped.
- The fixed 14-line subfile can become a paged grid with a month range filter.

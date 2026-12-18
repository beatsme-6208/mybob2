# YMS Teacher Token Pay Rate Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the YMS
Teacher Token Pay Rate Enquiry module (STC894, with pass-through CLP STC894CL) in
plain business language. It is intended for business stakeholders, system analysts,
testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

STC894 is a **dual-purpose enquiry** over the YMS Teacher Token Pay Rate table
(STCTPX):

1. **Enquiry mode ('I')** -- the menu can call it directly: browse rate bands from a
   default start date, mark rows with 'I' to see a full display-only detail screen
   (SCRN4) with the last-updated audit information.
2. **Maintenance-assist mode ('M')** -- called by the token rate maintenance module
   (STC904, S411): the user marks a row with 'X' to pick it, and the picked band's
   effective date and working hours from are returned to the caller.

**DDS screen references:** SCRN1 (control: "YMS Teacher Token Incentive Pay Rate Enq",
"Start at Effective Date" input, subfile headers), SCRN2 (subfile rows with Sel
checkbox), SCRN3 (error line + footer with mode-dependent Sel legend), SCRN4
(display-only detail "Teacher Token Incentive Pay Rate- Enq") -- confirmed from local
read of 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894FM.DSPF.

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

The module lists teacher token incentive pay rate bands from a chosen start date
onward (one page of 15 rows). Each row shows: Sel checkbox, Effective Date, End Date,
Description, Working Hrs From, Working Hrs To, and Token %. Two row actions exist:

- **'I' (Enquire)** on any row -- opens the display-only detail screen (SCRN4) showing
  all band fields plus Last Updated By (number + name resolved from the School User
  Master), Last Updated Date and Time.
- **'X' (Select Rec)** -- only honoured when the program was called in maintenance
  mode ('M' by STC904); the row's hidden effective date and working hours from are
  returned to the caller and the program ends.

On open, if the caller passed no start date, the program scans the rate table from the
first record and picks the **first band that is open (zero end date) or not yet ended**
(end date on/after the system date) as the default start date; if no such band exists,
it falls back to the last record's start date.

| Property | Value |
|---|---|
| Module Name | YMS Teacher Token Pay Rate Enq |
| Primary Program | STC894 |
| Controller | STC894CL (pass-through CLP -- no authorisation logic) |
| Screen File | STC894FM |
| DDS Record Formats | SCRN1 (control), SCRN2 (subfile detail, SFL), SCRN3 (error/footer), SCRN4 (detail overlay) |
| Primary Database File | STCTPX -- YMS Teacher Token Pay Table (read-only) |
| Related Files | MENUCTL (System Control), SCHUSR (School User Master, name resolution) |
| Business Area | Music School Administration -- Teacher Payroll / Token Incentive (YMS) |
| Callers | Menu (via STC894CL, mode 'I'); STC904 (mode 'M', Cmd03 search) |
| Created | Janice Tay, 19/09/2024; modified 18/08/2026 ("Add Sel in browse list"), 02/09/2026 ("Add display details") |

---

## 2. How to Access This Module

Two access paths:

1. **Direct (enquiry):** from the Music School Administration menu via CLP STC894CL,
   which calls STC894 with an empty mode defaulting to 'I' (enquiry only).
2. **Embedded (maintenance assist):** from STC904 (Teacher Token Rate Maintenance),
   Cmd03 calls STC894 directly with mode 'M'.

**The CLP contains no authorisation logic** -- no SGM580 or other check. Authorisation
is enforced by the calling menu and IBM i object authority.

| Step (direct path) | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers the YMS Teacher Token Pay Rate Enq option |
| 3 | Select the option; STC894CL calls STC894 with the default mode 'I' |
| 4 | The program reads the header from System Control, the system date, and scans for a default start date |
| 5 | The rate enquiry screen opens with the subfile pre-loaded from the default date |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC894-User-Stories.md.

- **US-001:** Browse token rate bands from a default or chosen start date
- **US-002:** Display the full detail of a rate band (Sel 'I')
- **US-003:** See who last updated a band and when (detail screen audit block)
- **US-004:** Pick a band to feed the maintenance module (Sel 'X', mode 'M' only)
- **US-005:** Exit the enquiry (Cmd01)

---

## 4. Business Rules

### BR-001: CLP Is a Pass-Through -- No Authorisation

**Rule:** STC894CL declares three parameters (start date, hours from, mode defaulting
to 'I') and calls STC894. It contains no authorisation logic (no SGM580, no user
checks). Note: &TPSDT and &TPFRH are declared WITHOUT VALUE (no explicit initial
value), while &MTDEQ defaults to 'I'.

Source: STC894CL.CLP (12 lines, complete listing staged).

---

### BR-002: Mode Is Passed In and Controls the Sel Legend and 'X' Handling

**Rule:** The third parameter (mode) is 'I' (enquiry) or 'M' (maintenance assist,
passed by STC904). In mode 'M' the footer legend reads "Sel: X-Sel Rec   I-Enq"; in
mode 'I' it reads "Sel: I-Enq". A Sel 'X' only returns a selection in mode 'M'; in
mode 'I' an 'X' is treated as invalid and is silently cleared.

Source: STC894.RPG lines 51-54 (mode -> indicator 61); STC894FM.DSPF lines 95-96
(legend per indicator 61); lines 144-162 (X honoured only when JMTDEQ = 'M'; other
non-blank Sel values are cleared).

---

### BR-003: Default Start Date -- First Open or Future Band, Else Last Record

**Rule:** When the caller passes a zero start date, the program scans the rate table
from the first record and selects as default start date the first record whose End
Date is zero (open band) OR whose End Date is on/after the system date. If no such
record exists, the last scanned record's start date is used as the fallback.

Source: STC894.RPG lines 56-72 (scan loop: STPEDT = 0 or >= WSYSDT -> take STPSDT;
else remember XTPSDT/XTPEDT and continue; fallback WTPSDT = XTPSDT).

---

### BR-004: Listing Is Positioned at the Start Date and Read Forward to End-of-File

**Rule:** The program positions (SETLL) in the rate table at the start date and reads
forward until end-of-file, loading up to 15 rows (SFLSIZ 16 / SFLPAG 15, KEEP) onto
the subfile. Row dates are converted YMD -> DMY for display; hidden fields carry the
raw stored dates for the detail chain and the X pick return.

Source: STC894.RPG lines 177-233 (NEWOPT / LDSFLE).

---

### BR-005: Start Date Input Is Validated on Change

**Rule:** When the "Start at Effective Date" field (CHANGE field, indicator 02) is
changed, the entered date is converted DMY -> YMD and checked: invalid DDMMYYYY
format -> error "Invalid date entered." (ERR,1, error indicator 21); out of allowed
year range -> the DAT506 utility's own error text. After validation the subfile is
reloaded from the new date.

Source: STC894.RPG lines 94-132 (VTPSDT validation, SGM525 -> ERR,1, DAT506 -> ERROR
text, reload via NEWOPT on indicator 02).

---

### BR-006: Sel 'I' Opens the Display-Only Detail Screen

**Rule:** Marking a row 'I' chains the rate table on the hidden three-part key
(start date + end date + hours from). If found, the SCRN4 detail screen is displayed
(read-only) showing Description, Effective Date, End Date, Working Hrs From/To,
Token %, and Last Updated By/Date/Time; CF01 returns to the list. The Sel field is
then cleared. If the chain does not find the record, nothing is displayed (silent).

Source: STC894.RPG lines 151-157, 237-280 (DSPDTL: KLIST KTPX = ZTPSDT/ZTPEDT/
YTPFRH; CHAIN STCTPX 91; DO loop EXFMT SCR4 while not found-failed).

---

### BR-007: Sel 'X' Returns the Pick Only in Maintenance Mode

**Rule:** In mode 'M', marking a row 'X' copies the row's hidden raw start date and
working hours from into the return parameters and ENDS the program (returning control
to STC904). In mode 'I', 'X' is silently cleared (BR-002).

Source: STC894.RPG lines 144-149 (SEL = 'X' AND JMTDEQ = 'M' -> ZTPSDT -> JTPSDT,
YTPFRH -> JTPFRH, GOTO END).

---

### BR-008: Sel Field Rejects Non-I/X Input Silently

**Rule:** The Sel field is a CHECK(ER) field. Any value other than 'X' or 'I' (or
blank) is cleared from the row with no message.

Source: STC894FM.DSPF lines 14-17 (CHECK(ER)); STC894.RPG lines 159-162 (SEL non-
blank and unmatched -> MOVE *BLANK, UPDATSCRN2).

---

### BR-009: Detail Screen Audit Block -- Updater Name from School User Master

**Rule:** The detail screen's "Last Updated By" shows the stored update-user number
plus the name resolved from SCHUSR; if the name lookup fails, only the number shows.
The Last Updated Date is converted to DD/MM/YYYY.

Source: STC894.RPG lines 264-274 (QTPDUT/DUD moved; STPDUI chained to SCHUSR, N92 ->
SCHNAM to QTPDUN).

---

### BR-010: Read-Only -- No Data Is Changed by This Module

**Rule:** STC894 performs no WRITE, UPDATE, or DELETE on any file. It is an enquiry
and picker only.

Source: STC894.RPG (only READ and CHAIN operations on STCTPX; no file-affecting
operations elsewhere).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC894CL or STC904] --> B[STC894 open with params]
    B --> C[Read MENUCTL header and system date]
    C --> D{Start date passed}
    D -->|zero| E[Scan from first record for first open or future band]
    D -->|given| F[Use passed date]
    E --> G[Default start date chosen]
    F --> G
    G --> H[Load subfile from start date forward up to 15 rows]
    H --> I[Display list screen]
    I --> J{User action}
    J -->|Change start date| K[Validate date via SGM525 and DAT506]
    K -->|invalid| L[Show Invalid date entered] --> I
    K -->|valid| H
    J -->|Sel I on a row| M[Chain detail key and show SCRN4 read-only]
    M --> N[CF01 back to list] --> I
    J -->|Sel X in mode M| O[Return start date and hours to caller] --> P[End program]
    J -->|Cmd01| P
```

---

## 6. Validation Rules

| # | Field / Action | Rule | Error Shown |
|---|---|---|---|
| V1 | Start at Effective Date (on change) | Valid DDMMYYYY (SGM525) | "Invalid date entered." (ERR,1) |
| V2 | Start at Effective Date (on change) | Within allowed year range (DAT506) | Utility-supplied message |
| V3 | Sel field | Only 'X' (mode M) or 'I' honoured; anything else cleared | None (silent clear) |

Note: The module defines exactly one error message (ERR,1). The error line sits on
SCRN3 (row 22) with the footer record.

---

## 7. Data Entities

- **Teacher Token Pay Rate band** (STCTPX) -- central read-only table; one record per
  rate band. Definition NOT staged (see Known Gaps).
- **System Control** (MENUCTL) -- screen header/footer text.
- **School User Master** (SCHUSR) -- updater name resolution for the detail screen.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Screen system date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (CTLSRC) |
| SGM525 | DDMMYYYY date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validity check | Available (staged in _SUBPROGRAMS) |

### Programs That Call This Module

| Caller | Mode | Purpose |
|---|---|---|
| Menu via STC894CL | 'I' (default) | Direct enquiry |
| STC904 (S411) Cmd03 | 'M' | Search and pick a band for maintenance |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STCTPX | Read (keyed positioning, sequential read, chain) | Rate bands |
| MENUCTL | Read | Screen header/footer text |
| SCHUSR | Read | Updater name resolution |

---

## 9. Security and Authorization

- **CLP STC894CL is a pass-through** -- no authorisation logic of any kind.
- **No SGM580 (or any other) authorisation call** exists in STC894CL or STC894.
- Access control relies on menu configuration and IBM i object authority.
- The module is read-only, so the exposure is informational only.

---

## 10. Error Messages

Verbatim from the STC894 error table (STC894.RPG line 283):

| Ref | Message (verbatim) | Trigger |
|---|---|---|
| ERR,1 | Invalid date entered. | Start date fails the SGM525 DDMMYYYY check |

The DAT506 year-range failure shows the utility's own message text in the error field.
Invalid Sel values are cleared silently (no message).

---

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Detail |
|---|---|---|
| G1 | STCTPX definition not staged | Field names/types inferred from RPG usage; the three-part chain key (start date + end date + hours from) suggests the physical key includes the End Date, but this is unconfirmed. |
| G2 | CLP parameters have no initial value | &TPSDT/&TPFRH are declared without VALUE; when the menu calls STC894CL directly, the passed date/hours depend on CL variable initialisation semantics. Unable to determine the exact runtime value from source code. |
| G3 | Silent invalid Sel handling | Typing anything other than X/I gives no feedback (field is cleared). |
| G4 | Silent detail chain failure | If the 'I' row's hidden key no longer matches the file (concurrent change), the detail screen simply does not open, with no message. |
| G5 | No paging | Only the first 15 records from the start date load; no page-down key exists. |
| G6 | No application-level authorisation | Informational exposure only; access relies on menu configuration. |

---

## 12. Considerations for Modernisation

- One program serves two purposes (enquiry + picker); a modern replacement should
  separate the picker contract (return key parts) from the enquiry UI.
- The three-part detail chain (start + end + hours) implies physical-key dependence;
  recover the STCTPX definition before re-hosting.
- Add feedback for invalid Sel input and failed detail lookups.
- Only four shared utilities are used (DAT508, DAT507, SGM525, DAT506).

---

*End of STC894 Business Rules Wiki -- Business View v2.0*
*Sources: 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894.RPG, STC894CL.CLP, STC894FM.DSPF; shared utilities per 01_SOURCE_FILE\_SUBPROGRAMS\*
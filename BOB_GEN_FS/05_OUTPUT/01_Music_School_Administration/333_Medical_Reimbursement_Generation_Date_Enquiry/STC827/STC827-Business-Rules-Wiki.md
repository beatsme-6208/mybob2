# Medical Reimbursement Gen Date Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Medical
Reimbursement Generation Date Enquiry module (STC827) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning migration
or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module is a **read-only enquiry** over the Teacher Medical Reimbursement Table
(STCMRT), which holds one record per generated medical reimbursement round: the generation
year/month, generation day, the entitlement period, the teaching-hours period, the teacher
quit-date cutoff, and the last-updated audit fields. The companion module STC826
(Medical Reimbursement Generation Date Maintenance, staged as a sibling folder) is where
these records are created and updated; STC827 never writes to the table.

**DDS screen references:** SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (overlay
messages), SCRN4 (detail) -- confirmed from local read of
01_SOURCE_FILE\STC827_Medical_Reimbursement_Gen_Date_Enquiry\STC827FM.dspf.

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

The Medical Reimbursement Generation Date Enquiry module shows a list of all teacher
medical reimbursement generation rounds (one record per generation month) and lets the user
view the full detail of any single round.

Each generation round record shows, at list level:

| # | Column | Meaning |
|---|---|---|
| 1 | Select | "X" or "I" marker entered by the user (temporary, not saved to the table) |
| 2 | Generation Yr/Month | The year/month of the round (YYYY/MM) |
| 3 | Generation Day | The day of the generation run |
| 4 | Entitlement From | Start date of the entitlement period |
| 5 | Entitlement To | End date of the entitlement period |
| 6 | Teaching Hrs From | Start month of the teaching-hours period |
| 7 | Teaching Hrs To | End month of the teaching-hours period |
| 8 | Cutoff Date | The teacher quit-date cutoff for the round |
| 9 | Updated By | Internal user number of the last person to update the record |

Selecting "I" on a row opens a detail screen (SCRN4) showing the same values plus the last
updated user's name, the update time, and the update date.

The module is read-only. It supports an optional "start at" generation month to position
the list, and the list can be re-displayed after changing it.

| Property | Value |
|---|---|
| Module Name | Medical Reimbursement Gen Date Enq |
| Primary Program | STC827 |
| Controller | STC827CL |
| Screen File | STC827FM |
| DDS Record Formats | SCRN1 (subfile control), SCRN2 (subfile, 15 lines / 14 per page), SCRN3 (overlay), SCRN4 (detail) |
| Data Files | STCMRT (Teacher Medical Reimbursement Table -- read only), SCHUSR (School User Master -- read only), MENUCTL (screen header -- read only) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
exact menu option number was not confirmed from source code.

The CL controller (STC827CL) does **not** call the school-user authority gate (SGM580).
Access is enforced by the calling menu and by IBM i object authority, not by a School User
register check inside this module.

The controller always calls the program with a fixed sentinel month (999999), which tells
STC827 it is in enquiry-only mode: the "X" select marker is hidden and selecting a row does
not return a month to any caller. (When another program calls STC827 directly with a real
month value, the "X - Select Rec" option appears and choosing "X" returns the selected
generation month to that caller.)

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher menu |
| 3 | Select the Medical Reimbursement Generation Date Enquiry option |
| 4 | The list screen (SCRN1) opens, positioned at the "Start at Generate Month" value |

---

## 3. User Stories

- **US-001: List the Generation Rounds** -- see all medical reimbursement generation rounds in one list.
- **US-002: Position the List at a Month** -- choose a start generation month so the list begins at a specific round.
- **US-003: View the Detail of a Round** -- open the full detail of any generation round, including who last updated it.
- **US-004: Let Another Program Pick a Round** (internal use) -- when called by a different program, select a generation month and return it.

Full stories, acceptance criteria, and user-interface notes are in the
`STC827-User-Stories.md` document.

---

## 4. Business Rules

### BR-001: The Module Is Read-Only

**Rule:** STC827 does not create, change, or delete anything in the Teacher Medical
Reimbursement Table. The only records it modifies are temporary in-screen select markers
(X/I) that are cleared when processed; no update is ever written to the data file.

Source: STC827.RPG F-spec -- STCMRT opened with IF E (inquiry) K (keyed) DISK; the only
UPDATE is UPDAT SCR N2 on the in-memory subfile, never on STCMRT.

### BR-002: The List Is Positioned at a Start Generation Month

**Rule:** When the list is (re)displayed, the file is positioned at the first record whose
generation month is greater than or equal to the "Start at Generate Month" value. If no
record meets that condition, the list is displayed empty.

Source: STC827.RPG -- NEWOPT: SETLL STCMRT on WMTPYM.

### BR-003: The Start Month Has No Format Validation

**Rule:** The "Start at Generate Month" input is a 6-digit numeric (YYYYMM) edit-coded
field. The program performs no explicit validation of it: if the value does not match any
stored generation month, the SETLL simply fails and an empty list is shown. No error
message is produced.

Source: STC827.RPG -- no ERR array, no format checks on WMTPYM; SETLL failure leads to an
empty subfile.

### BR-004: The List Shows Records From the Start Month to the End of the Table

**Rule:** After positioning, every generation round from the start position to the last
record in the table is loaded into the subfile for display. The subfile is defined as 15
lines with 14 lines per page; the load loop reads records until the file end is reached and
there is no explicit per-page record-count check in the RPG (the DDS subfile sizing
governs display).

Source: STC827.RPG -- LDSFLE reads STCMRT until indicator 55 (end of file); STC827FM --
SFLSIZ(0015) SFLPAG(0014).

### BR-005: Dates Are Stored as Numeric Values and Converted for Display

**Rule:** The entitlement dates, quit-date cutoff, and last-updated date are held as
8-digit numeric values (YYYYMMDD) in the table and are converted to display format
(DD/MM/YYYY) for the screens. The teaching-hours months are held as 6-digit numeric values
(YYYYMM) and displayed as YYYY/MM.

Source: STC827.RPG -- LDSFLE calls DAT507 (YMD to DMY) for SMTESD, SMTEED, SMTCTD, SMTUDT.

### BR-006: "I" Opens the Detail Screen and Clears the Marker

**Rule:** When the user marks a row with "I" (View Detail) and the list is re-submitted,
the program opens the detail screen for that row and clears the "I" marker on the subfile.

Source: STC827.RPG -- mainline: SEL IFEQ 'I' -> MOVEL *BLANK SEL; UPDAT SCR N2; EXSR DSPDTL.

### BR-007: The Detail Screen Shows the Update User's Name

**Rule:** On the detail screen, the internal user number that last updated the record is
looked up in the School User Master to display the user's name. If no matching school user
is found, the name is shown blank.

Source: STC827.RPG -- DSPDTL: CHAIN SCHUSR on ZMTUID; N97 -> MOVEL *BLANK ZMTUIT.

### BR-008: "X" Is Only Active When Called by Another Program

**Rule:** In enquiry mode (called by STC827CL, month sentinel 999999), the "X - Select Rec"
option is not shown and an "X" marker (if present) is simply cleared without action. When
STC827 is called by another program with a specific month, the "X" option is shown; marking
a row "X" returns that row's generation month to the calling program and ends the session.

Source: STC827.RPG -- SETON 61 only when XMTPYM NE 999999; SEL='X' branch: if *IN61,
Z-ADD ZMTPYM XMTPYM and GOTO END, else clear SEL and UPDAT; SCRN3 shows 'X - Select Rec'
only under indicator 61.

### BR-009: No School-User Authority Check in the Controller

**Rule:** STC827CL does not call SGM580 (or any other school-user authority gate). The
module relies on the calling menu and IBM i object authority to restrict who can reach it.

Source: STC827CL.CLP -- CALL STC827 PARM(999999) only; no SGM580 call.

### BR-010: The Interactive Program Reads Only Reference and Table Data

**Rule:** STC827 opens three files: the screen control file (MENUCTL) for header text, the
School User Master (SCHUSR) for the update-user name, and the Teacher Medical Reimbursement
Table (STCMRT) for the list/detail content. No other files are accessed.

Source: STC827.RPG F-spec -- STC827FM, MENUCTL, SCHUSR, STCMRT only.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC827CL starts] --> B[CALL STC827 with sentinel month 999999]
    B --> C[Enquiry-only mode, no X option]
    C --> D[Read MENUCTL header, get system date via DAT508]
    D --> E[Position STCMRT at Start at Generate Month via SETLL]
    E --> F[Load subfile records until end of file]
    F --> G[Display SCRN1 list]
    G --> H{Cmd 01 End?}
    H -- Yes --> I[Exit and return to menu]
    H -- No --> J{Cmd 02 Change start month?}
    J -- Yes --> K[Re-position and reload subfile]
    K --> G
    J -- No --> L{Any I marked on a row?}
    L -- Yes --> M[Clear the marker, open detail screen SCRN4]
    M --> N[Look up update user name in SCHUSR]
    N --> O{Cmd 01 on detail?}
    O -- Yes --> G
    O -- No --> O
    L -- No --> P{Any X marked and called with a real month?}
    P -- Yes --> Q[Return the selected generation month to the caller and end]
    P -- No --> G
```

1. The user selects the enquiry option. STC827CL calls STC827 with the sentinel month
   999999 (enquiry-only mode).
2. STC827 reads the header text from MENUCTL and gets the system date (DAT508).
3. The list is positioned at the "Start at Generate Month" value and the subfile is loaded.
4. **Cmd01 (End):** the program exits.
5. **Cmd02 (Change):** the subfile is re-displayed so the user can change the start month;
   the next submission re-positions and reloads the list.
6. **Subfile keys (Roll/Back/Change):** the user pages the list.
7. Marking a row "I" and re-submitting opens the detail screen (SCRN4) for that row; the
   marker is cleared. Cmd01 on the detail screen returns to the list.
8. Marking a row "X" (only when called by another program with a real month) returns that
   row's generation month to the caller and ends the session.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Start at Generate Month | None -- no explicit validation in the program | If the month matches no record, an empty list is shown (no error message) |

This module defines no error messages of its own (no ERR array in STC827).

---

## 7. Data Entities

### Teacher Medical Reimbursement Table (STCMRT)

**Purpose:** One record per teacher medical reimbursement generation round. Read-only for
this module; maintained by the sibling module STC826.

| Business Field Name | Description |
|---|---|
| Generation Year/Month | The year/month of the round (YYYYMM) -- the table key; used to position the list |
| Generation Day | The day of the generation run |
| Entitlement From Date | Start date of the entitlement period (stored YYYYMMDD) |
| Entitlement To Date | End date of the entitlement period (stored YYYYMMDD) |
| Teaching Hrs From Month | Start month of the teaching-hours period (stored YYYYMM) |
| Teaching Hrs To Month | End month of the teaching-hours period (stored YYYYMM) |
| Quit Date Cutoff | The teacher quit-date cutoff for the round (stored YYYYMMDD) |
| Last Updated By (User Number) | Internal user number of the last person to update the record |
| Last Updated Time | Time of the last update |
| Last Updated Date | Date of the last update (stored YYYYMMDD) |

### School User Master (SCHUSR)

**Purpose:** Register of internal user numbers and names. Read-only. Chained by the
"Last Updated By" number to display the update user's name on the detail screen.

| Business Field Name | Description |
|---|---|
| User Number | Key -- internal user number (5 digits) |
| User Name | The user's name (30 characters); shown blank if no match is found |

### System Control (MENUCTL)

**Purpose:** Supplies the centred system name and the screen footer title. Read-only.

| Business Field Name | Description |
|---|---|
| System Name Centred | Shown at the top of SCRN1/SCRN4 |
| Screen Title | Shown in the SCRN3/SCRN4 footer (row 22) |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Retrieve the system date with century (displayed top-right) | Available (staged) |
| DAT507 | Date format conversion YMD to DMY for the four date columns | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCMRT | Read (keyed) | Teacher Medical Reimbursement Table; the subject of the enquiry |
| SCHUSR | Read (chained) | Resolve the update user's name on the detail screen |
| MENUCTL | Read | Screen header (system name, footer) |

### Related Module (not called by this module)

| Module | Role |
|---|---|
| STC826 (Medical Reimbursement Generation Date Maintenance, staged as a sibling folder) | Creates and updates STCMRT records. STC827 is the read-only enquiry counterpart. |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None inside the module -- STC827CL does NOT call SGM580 |
| Access control | Relies on the calling menu option and IBM i object authority (see BR-009) |
| Record locking | None -- all file access is read-only inquiry |
| Write protection | Enforced structurally: STCMRT is opened inquiry-only by this program |

---

## 10. Error Messages

This module defines no user-facing error messages. STC827 contains no ERR message array;
the only on-screen text is the column headers and the function-key prompts ('Cmd 01 = End',
'Roll Keys to Page', 'I - View Detail', and -- only when called by another program --
'X - Select Rec').

Invalid or unmatched "Start at Generate Month" values produce an empty list, not an error.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No input validation | The start month is not validated; a mistyped month silently shows an empty list, which a user may misread as "no records exist". | BR-003 |
| No in-module authority check | STC827CL does not call SGM580. Access depends on the menu and object authority. | BR-009 |
| Subfile sizing vs load loop | The subfile is defined as 15 lines / 14 per page, but the RPG load loop reads to end-of-file with no explicit 15-record limit. For a small table (one row per generation month) this is not a practical issue today; if the table ever exceeds 15 records from the start position, display behaviour would depend on subfile overflow handling. | BR-004 |
| Table definition not staged | STCMRT.pf is not in this batch. Field lengths are evidenced from the RPG and DSPF; the formal file definition and key definition were not confirmed from a staged .pf. | BR-005 |
| Detail screen shows audit only | The detail screen repeats list values and adds who/when the record was last updated; there is no drill-down to the teachers in a round (that is the purpose of the sibling STC818 enquiry). | BR-006, BR-007 |

---

## 12. Considerations for Modernisation

1. **Add start-month validation.** Validate the YYYYMM field and show a message when no
   round matches, instead of a silent empty list.

2. **Add an explicit authority gate.** Consider calling a School User / role check in the
   controller so access is enforced at the module level, not only by the menu.

3. **Stage or confirm the table definition.** STCMRT.pf should be added to the source
   inventory so the table can be documented and migrated with full confidence.

4. **Unify enquiry and selection modes.** The dual-mode "sentinel month 999999" design
   (enquiry vs return-a-month-to-caller) is implicit and undocumented; a modern design
   would expose these as two distinct functions.

5. **Use native date types.** The table stores dates as 8-digit numerics; a modern
   implementation would use date data types and remove the DAT507 conversions.

---

*End of STC827 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC827_Medical_Reimbursement_Gen_Date_Enquiry\STC827FM.dspf*
*Business rules traced to local source: STC827.RPG, STC827CL.CLP*
*Document standard: Business View v2 | December 2026*

# Fixed Pay Tchr Incentive Rate Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Fixed Pay
Teacher Incentive Rate Enquiry module (STC906CL / STC906) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The Fixed Pay Teacher Incentive Rate Enquiry module is the READ-ONLY enquiry view of the
teacher incentive rate table (the same Fixed Pay Teacher Incentive Allowance file, STCFIA,
that the maintenance module STC907 writes). It lists rate records in a subfile starting at
a chosen Effective Month, lets the user view the full detail of any record (including its
last-updated audit trail), and -- when launched from the maintenance module in selection
mode -- lets the user pick a record whose key is returned to the caller.

The module runs in two modes controlled by the 'Mtd/Enq' parameter:
- **Enquiry mode ('I')** -- launched from the menu via STC906CL. The subfile selection
  column accepts only 'I' (view detail). No record can be picked.
- **Selection mode ('M')** -- launched from the maintenance module STC907 (Cmd03). The
  selection column accepts 'X' (pick this record: its Effective Month and LA Hours From
  are returned to the caller and the program ends) or 'I' (view detail).

**DDS screen references:** SCRN1 (subfile control with 'Start at Effective Month' field),
SCRN2 (subfile rows), SCRN3 (overlay: error line, footer, command line with the selection
hint), SCRN4 (record detail overlay) -- confirmed from local read of
01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906FM.DSPF.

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

The module browses the incentive rate table: each row shows Effective Month, End Month,
Description, LA Hours From, LA Hours To and Allowance %. A starting Effective Month can be
typed; if left zero, the program automatically starts at the first record that is still
active (End Month zero = open-ended, or End Month at/after the current system month), or
at the last record if none is active.

The subfile is loaded in one shot: all rate records from the start position to the end of
the file are written into a subfile sized for 15 data rows (16 slots). There is NO
roll-key paging and NO page-cap logic in the program (see Known Gaps).

Selection behaviour depends on mode:
- 'I' on any row opens the detail overlay (SCRN4): months, description, hours band,
  allowance %, and the Last Updated By (name resolved from the School User master), Date
  and Time. Cmd01 closes it.
- 'X' on any row (selection mode only) returns that record's Effective Month and LA Hours
  From to the calling program and ends this program.
- Any other character in the selection column is silently cleared.

| Property | Value |
|---|---|
| Module Name | Fixed Pay Tchr Incentive Rate Enq |
| Primary Program | STC906 |
| Controller | STC906CL |
| Screen File | STC906FM |
| DDS Record Formats | SCRN1 (subfile control), SCRN2 (subfile rows), SCRN3 (overlay), SCRN4 (detail overlay) |
| Primary Database File | STCFIA -- Fixed Pay Teacher Incentive Allowance (read-only) |
| Related Files | MENUCTL (System Control), SCHUSR (School User Master) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |

---

## 2. How to Access This Module

Two access routes:

1. **From the menu (enquiry mode):** the menu calls STC906CL, which calls STC906 with a
   zero start month, zero start hours and mode 'I'. There is NO authentication in the CL
   (no SGM580 call); protection relies on menu visibility and IBM i object authority.
2. **From the maintenance module (selection mode):** STC907 Cmd03 (Search Incentive Rate)
   calls STC906 directly with the current key pointers and mode 'M'.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Fixed Pay Teacher Incentive Pay Rate Enq |
| 3 | Select the option -- STC906CL calls STC906 with mode 'I' |
| 4 | The subfile opens positioned at the first active rate record |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC906-User-Stories.md.

- **US-001:** Open the rate enquiry (menu route, no application-level auth gate)
- **US-002:** Browse rate records from a chosen start month
- **US-003:** View the full detail and audit trail of a rate record (Sel 'I')
- **US-004:** Pick a record for the maintenance module (Sel 'X', selection mode only)
- **US-005:** Re-point the enquiry at a different start month

---

## 4. Business Rules

### BR-001: No Authentication in the Controller

**Rule:** STC906CL performs no security check -- it declares three parameters (start
Effective Month defaulting to 0, start Hours From defaulting to 0, mode defaulting to 'I')
and calls STC906. Protection relies on the calling menu and IBM i object authority.

Source: STC906CL.CLP lines 4-10 (DCL &TFFYM 6 0, &TFFRH 5 2, &MTDEQ = 'I'; CALL STC906).

### BR-002: Default Start Position Is the First Active Rate Record

**Rule:** When no start month is supplied (zero -- the menu route), the program scans the
rate file from the beginning for the first record that is still ACTIVE: End Month = 0
(open-ended) OR End Month >= the current system month. That record's Effective Month
becomes the start month. If NO record is active, the start month becomes the Effective
Month of the LAST record in the file.

**Business Impact:** users normally land on the currently applicable rates without typing
a month; when all rates have expired they land on the most recent (expired) rate.

Source: STC906.RPG lines 49-65 (JTFFYM zero branch: *LOVAL SETLL + READ loop, test
"STFTYM = 0 OR STFTYM >= WSYSYM", fallback XTFFYM = last record's Effective Month).

### BR-003: The Subfile Lists Every Rate Record from the Start Position to End of File

**Rule:** The load routine positions the file at the start month and reads to the END OF
FILE, writing every record into the subfile. The subfile is sized for 15 data rows
(SFLSIZ 16 / SFLPAG 15). There is no page cap, no roll-key paging, and no next-page
command in the program.

**Business Impact:** if more than 15 rate records exist from the start month onward, the
subfile write will overflow the display file's capacity (a runtime error). The rate table
must be kept at or below 15 records per start position, or the program must be fixed.

Source: STC906.RPG subroutine LDSFLE lines 182-211 (READ loop to end-of-file indicator
55, WRITESCRN2 per record, no counter check); STC906FM.DSPF lines 34-35 (SFLSIZ(0016)
SFLPAG(0015)); SCRN1 has no ROLLUP keyword.

### BR-004: Start Month Input Is Validated on Every Entry

**Rule:** When the user types a Start Effective Month, it must be non-zero-or-valid: a
non-zero value is converted to a date (day 01 of the month), checked for calendar validity
(SGM525) and year range (DAT506). A zero value skips validation (the subfile simply
reloads from position zero).

**Business Impact:** invalid month -> "Invalid date entered." or the DAT506 range message;
the subfile is not reloaded.

Source: STC906.RPG lines 81-113 (DAT507 conversion, SGM525 -> ERR,1, DAT506 -> ERROR
field), line 120 (CHANGE indicator 02 reload).

### BR-005: Selection Column Behaviour Depends on Mode

**Rule:** The 'Sel' column accepts:
- **'I'** in both modes: opens the detail overlay for that row (subroutine DSPDTL).
- **'X'** ONLY in selection mode (parameter 'M'): copies the row's hidden Effective Month
  (ZTFFYM) and LA Hours From (YTFFRH) into the program parameters and ENDS the program --
  returning the key to the caller (STC907) via the passed parameter fields.
- **Any other non-blank character:** silently cleared from the subfile row.

In enquiry mode ('I'), pressing 'X' does nothing (the condition requires mode 'M'); the
character is then cleared by the general non-blank rule.

The command-line hint reflects the mode: 'Sel: I-Enq' in enquiry mode; 'Sel: X-Sel Rec
I-Enq' in selection mode.

Source: STC906.RPG lines 135-153 (SEL handlers), lines 44-47 (indicator 61 from mode
'M'), STC906FM.DSPF lines 90-91 (hint labels).

### BR-006: Detail View Shows the Record with Its Audit Trail

**Rule:** When 'I' is pressed, the program chains the rate file on the row's hidden key
(Effective Month + End Month + LA Hours From). If found, it copies the record to the
detail fields, converts the Last Updated Date (year-month-day to day/month/year via
DAT507), resolves the Last Updated By number to a name via the School User master
(missing user leaves the name blank), and displays the SCRN4 overlay. If the record is
not found, nothing is displayed and the selection is silently cleared.

Source: STC906.RPG subroutine DSPDTL lines 215-250 (KFIA chain, field copies, DAT507,
SCHUSR chain, EXFMT SCRN4).

### BR-007: The Rate File Is Read-Only Here

**Rule:** STCFIA is opened INPUT-ONLY (IF) in this program. No record is ever written,
updated or deleted by the enquiry.

Source: STC906.RPG line 13 (FSTCFIA IF E K DISK).

### BR-008: Selection Mode Returns the Picked Key to the Caller

**Rule:** In selection mode, picking a record ('X') writes the row's Effective Month and
LA Hours From into the program's parameter fields and returns. Because OPM parameters are
passed by reference, the caller (STC907 Cmd03) sees the picked key and loads that record.
If the user cancels (Cmd01), the parameters stay at the values passed in (zero pointers
from STC907), and the caller treats zero as "cancel".

Source: STC906.RPG lines 135-140 (Z-ADD ZTFFYM -> JTFFYM; Z-ADD YTFFRH -> JTFFRH; GOTO
END), lines 160-162 (END: SETON LR, RETRN).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A1[Menu calls STC906CL, no auth check] --> B[STC906 starts in mode I]
    A2[STC907 Cmd03 calls STC906 in mode M with key pointers] --> C
    B --> C{Start month supplied?}
    C -- yes, non-zero --> D[Use supplied month as start]
    C -- no, zero --> E[Scan file for first active record, End Month zero or at or after system month]
    E --> F{Active record found?}
    F -- yes --> G[Start at that record, Effective Month]
    F -- no --> H[Start at last record, Effective Month]
    D --> I[Load subfile: every rate record from start to end of file]
    G --> I
    H --> I
    I --> J[SCRN1 subfile display with Sel column]
    J --> K{User action}
    K -- Cmd01 Return --> L[End program, return to caller or menu]
    K -- Enter with new start month --> M{Month valid date and year range?}
    M -- no --> N[Error: Invalid date entered or range message] --> J
    M -- yes --> I
    K -- Sel I on a row --> O[Chain rate file on row key]
    O --> P{Record found?}
    P -- yes --> Q[SCRN4 detail overlay with audit trail] --> R[Cmd01 closes overlay] --> J
    P -- no --> S[Silently clear selection] --> J
    K -- Sel X on a row --> T{Mode is M?}
    T -- no --> S
    T -- yes --> U[Return row key to caller and end program]
    K -- other Sel char --> S
```

Narrative:

1. The controller (or STC907) starts STC906 with a start month (or zero) and a mode.
2. With a zero start month the program finds the first ACTIVE rate record (or the last
   record if none is active).
3. The subfile loads every record from the start position to end of file (max 15 rows
   displayed; see BR-003 risk).
4. The user views details ('I'), picks a record in selection mode ('X'), re-points the
   start month, or returns.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Start at Effective Month | Non-zero values must be a valid date (SGM525) | "Invalid date entered." (ERR,1) |
| V-002 | SCRN1 | Start at Effective Month | Must be within the allowed year range (DAT506) | DAT506 dynamic message |
| V-003 | SCRN1 | Start month = 0 | Skips validation | Subfile reloads from position zero |
| V-004 | SCRN2 | Sel 'X' | Only honoured when mode = 'M' | Ignored and cleared in enquiry mode |
| V-005 | SCRN2 | Sel 'I' | Row key must chain to an existing record | Silent no-op, selection cleared |
| V-006 | SCRN2 | Any other Sel character | -- | Silently cleared |

---

## 7. Data Entities

### Fixed Pay Teacher Incentive Allowance (STCFIA)

**Purpose:** The central entity -- the rate table (same file the maintenance module STC907
writes). Read-only here. Fields used: Effective Month, End Month, LA Hours From, LA Hours
To, Allowance %, Description, Last Updated By/Date/Time. The physical file definition is
NOT staged; the field list is inferred from RPG usage.

### School User Master (SCHUSR)

**Purpose:** Resolves the Last Updated By user number to a name for the detail overlay.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text (opened, chained, closed at startup).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check with message | Available (staged in _SUBPROGRAMS) |

### Programs That Call This Module

| Program | Mode | Purpose |
|---|---|---|
| STC906CL | 'I' | Menu entry point (enquiry) |
| STC907 (Cmd03) | 'M' | Rate search/pick delegate for the maintenance module |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCFIA | Read (IF, keyed + sequential) | The rate table; layout NOT staged |
| MENUCTL | Read | Screen header/footer |
| SCHUSR | Read (keyed chain) | Updater name resolution |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the CL controller performs no check; menu visibility + IBM i object authority only |
| Mode control | The 'M' selection mode is only reachable by calling STC907 internally; the CL always passes 'I' |
| Write authority | None -- the rate file is opened read-only |
| Selection return | In selection mode the picked key is returned by reference to the caller |
| Failure behaviour | Validation errors shown on screen; no silent exits |

---

## 10. Error Messages

The program declares a compile-time error table of 5 elements (60 characters each), but
the staged source file ends after the FIRST entry; entries 2-5 are not visible in staging
(see Known Gaps).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Invalid date entered." | Start month fails the SGM525 date-validity check |
| (DAT506) | Dynamic range message written straight to the ERROR field | Start month outside the allowed year range |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Subfile overflow risk | The load routine writes EVERY record from the start month to end of file into a 15-row subfile with no page cap and no roll paging. More than 15 matching records causes a display-file overflow at runtime. | BR-003 |
| No authentication | Neither the CL nor the program checks user authority; protection is menu visibility + object authority. | BR-001 |
| Staged source appears truncated | STC906.RPG ends at line 253, right after the first error-table entry; entries 2-5 of the message table are not in the staged copy. The live member may contain more messages. | Errors |
| Selection-mode key return is by-reference | The 'X' pick relies on OPM parameter pass-by-reference; any modernisation must preserve the return contract with STC907. | BR-008 |
| DSPF label quirk | The detail overlay labels the Allowance % field 'Token %' (copy-paste residue from the token-rate sibling) and duplicates the 'Working Hrs From:' label. Cosmetic only. | UI |
| Physical file not staged | STCFIA layout inferred from RPG usage (shared with STC907). | Data entities |
| Silent not-found on detail | If the chained record vanishes between subfile load and selection, the detail overlay silently does not open. | BR-006 |

---

## 12. Considerations for Modernisation

1. **Add real paging.** Either cap the load at the subfile page size and add roll-key
   paging (as the sibling enquiry modules STC873/STC875 do), or increase the subfile and
   keep the one-shot load with an explicit guard.
2. **Add an authentication gate** (school-user check in the CL) consistent with other
   maintenance modules.
3. **Fix the SCRN4 labels** ('Token %' -> 'Allowance %'; remove the duplicated
   'Working Hrs From:').
4. **Recover the full STC906.RPG member and the STCFIA DDL** before migration.
5. **Make the selection return explicit** (a return code plus output parameters) instead
   of relying on by-reference parameter side effects.

---

*End of STC906 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906FM.DSPF*
*Business rules traced to local staged source: STC906CL.CLP, STC906.RPG (253 lines)*
*Document standard: Business View v2 | December 2026*
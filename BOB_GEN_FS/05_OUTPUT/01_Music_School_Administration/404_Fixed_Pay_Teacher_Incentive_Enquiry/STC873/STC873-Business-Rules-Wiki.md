# Fixed Pay Teacher Incentive Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Fixed Pay
Teacher Incentive Enquiry module (STC873CL / STC873) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The Fixed Pay Teacher Incentive Enquiry module answers one question: **for a given payment
month, which teachers have incentive payments, and how were they computed?** It browses the
Fixed Pay Teacher Incentive Detail file (STCFID) for one payment month, joining each
incentive record to the Teacher Master (name), and computes the Payable-Paid column by
summing the applicable manual adjustment amounts from the Payment Detail file (STCPRD).
Cmd02 hands off to the by-teacher enquiry (STC875), and Sel 'I' opens the per-teacher
detail screen (STC874).

**DDS screen references:** SCRN1 (subfile control, 'Payment Month' input), SCRN2 (subfile
rows), SCRN3 (overlay: command line, footer, error line) -- confirmed from local read of
01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873FM.DSPF.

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

The module browses incentive-payment rows for one payment month: Teacher number and name,
the Incentive month, LA Hours From/To, Fixed Pay, Commission Pay and the computed
Payable-Paid amount. Each row's Payable-Paid is not stored on the incentive record -- the
program computes it live by chaining the Payment Detail file (STCPRD) for the incentive
record's Batch#/Seq# and adding the amount of every detail line whose payment code is
'M' (manual adjustment).

The listing is loaded in one shot (all incentive records for the month, into a 13-row
subfile page) with roll-key paging (Cmd03 page-up / 04 page-down via the display file's
ROLLUP/ROLLDOWN). Sel 'I' on a row opens the per-teacher incentive detail (STC874, not
staged). Cmd02 launches the by-teacher enquiry STC875 for the entered month.

| Property | Value |
|---|---|
| Module Name | Fixed Pay Teacher Incentive Enquiry |
| Primary Program | STC873 |
| Controller | STC873CL |
| Screen File | STC873FM |
| DDS Record Formats | SCRN1 (subfile control), SCRN2 (subfile rows), SCRN3 (overlay) |
| Primary Database File | STCFID -- Fixed Pay Teacher Incentive Detail (read-only) |
| Related Files | STCMST (Teacher Master), STCPRD (Payment Detail), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |

---

## 2. How to Access This Module

The menu calls STC873CL, which declares a Teacher Number parameter (no default), a
Payment Month parameter (default 999999) and a derived Incentive Month parameter, then
calls STC873. There is NO authentication in the CL (no SGM580 call); protection relies on
menu visibility and IBM i object authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Fixed Pay Teacher Incentive Enquiry |
| 3 | Select the option -- STC873CL calls STC873 with a 999999 payment month |
| 4 | Type a Payment Month (YYYY/MM) and press Enter to load the listing |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC873-User-Stories.md.

- **US-001:** Open the enquiry (menu route, no application-level auth gate)
- **US-002:** Browse all incentive payments for one month (Sel 'I' for detail, roll keys to page)
- **US-003:** Understand the Payable-Paid figure (manual adjustments summed live)
- **US-004:** Hand off to the by-teacher enquiry for a specific teacher (Cmd02)
- **US-005:** View a teacher's incentive detail for the month (Sel 'I' -> STC874)

---

## 4. Business Rules

### BR-001: No Authentication in the Controller

**Rule:** STC873CL performs no security check -- it declares three parameters (Teacher
Number, no value; Payment Month defaulting to 999999; Incentive Month) and calls STC873.
Protection relies on the calling menu and IBM i object authority.

Source: STC873CL.CLP (12 lines: DCL &TCHR# 5 0 no value, &WPYMN = 999999, &WIYMN; CALL
PGM(STC873) PARM three values).

### BR-002: Payment Month Defaults to "Highest" and Drives the Default Listing

**Rule:** When no payment month is supplied (the CL passes 999999 -- higher than any real
month), the program zeroes its payment month and positions the incentive file at the
HIGHEST payment month present in the file, reading backward (READP) to take that month for
both the payment month and (for the first record) the incentive month. The listing then
loads for that month.

**Business Impact:** users who just press Enter normally land on the most recent payment
month in the system.

Source: STC873.RPG lines ~40-58 (WTFPYM = 999999 branch: zero WTFPYM, SETGT *HIVAL +
READP STCFIH to take the highest record's WTFPYM/WTFIYM). NOTE: the staged RPG source is
truncated in this area of interest -- the exact statement order after the initial parameter
test is reconstructed from the surviving statements; see Known Gaps.

### BR-003: Payment Month Is Validated on Every Entry

**Rule:** A typed payment month must be non-zero-or-valid: a non-zero value is checked for
calendar validity (SGM525, day forced to 01) with the message "Payment month must be in
YYYYMM format." and then for year range (DAT506). A blank/zero month skips validation and
re-triggers the highest-month default (BR-002).

Source: STC873.RPG main loop validation block (DAT507 conversion -> SGM525 -> ERR,1;
DAT506 range).

### BR-004: The Listing Loads One Month at a Time, Paged 13 Rows

**Rule:** The load routine positions the incentive file (via logical STCFIDL2 -- an
enquiry-oriented view over STCFID) at the payment month and reads forward, writing one
subfile row per incentive record, up to the 13-row page (SFLPAG 13, SFLSIZ 14). Roll keys
(03 page-up / 02 change / 04 page-down semantics via ROLLUP/ROLLDOWN and CHANGE(02))
reposition the file rather than paging the subfile.

Source: STC873.RPG NEWOPT/LDSFLE subroutines (SETLL STCFIDL2 on WTCNUM+WTFPYM key; READE/
READP with the end-of-file test; RRN/SAVRRN tracking); STC873FM.DSPF lines ~34-35
(SFLSIZ(0014) SFLPAG(0013) ROLLUP(03) N55 CHANGE(02)).

### BR-005: Each Row Shows Teacher Name from the Teacher Master

**Rule:** For every incentive record, the program chains the Teacher Master (STCMST) on
the teacher number. If found, the first/last/maiden name parts are assembled into the
display name via the shared name-formatting program ARR004. If the teacher is not found,
the name stays blank (no error).

Source: STC873.RPG LDSFLE (CHAIN STCMST -> on-indicator ARR004 call with STFNAM/STLNAM/
STONAM -> TNAME1 copied to YTCNAM).

### BR-006: Payable-Paid Is Computed Live from Manual Payment Details

**Rule:** The Payable-Paid column is NOT stored on the incentive record. For each row the
program: (1) zeroes the accumulator; (2) chains the Payment Detail file (STCPRD) on the
incentive record's Batch# + Seq#; (3) for each payment detail line with payment code 'M'
(manual), ADDS its amount to the accumulator; (4) displays the accumulator.

**Business Impact:** Payable-Paid always reflects the current manual adjustments; there is
no snapshot. If the batch/seq number is missing or no 'M' lines exist, the column shows
zero.

Source: STC873.RPG LDSFLE (YTFPAD = 0; SETLL/READ STCPRD by KPRD(STFBTH, STFBSQ); test
STPPCF = 'M'; YTFPAD += STPAMT).

### BR-007: Sel 'I' Opens the Per-Teacher Detail (STC874)

**Rule:** Typing 'I' in the Sel column of a row and pressing Enter clears the listing,
redisplays the subfile with the selection applied, and calls STC874 with the row's Teacher
Number, Payment Month and Incentive Month. Any other non-blank character is silently
cleared. STC874 source is NOT staged -- its behaviour is Unable to determine from source
code.

Source: STC873.RPG main loop Sel handlers (SEL = 'I' -> UPDATSCRN2 + CALL 'STC874' PARM
YTFTCH/YTFPYM/YTFIYM; other non-blank -> clear + UPDAT).

### BR-008: Cmd02 Launches the By-Teacher Enquiry (STC875)

**Rule:** Cmd02 calls STC875 with the constant 99999 as the teacher number and the current
payment month and incentive month. Because STC875 treats 99999 as "no teacher given", the
handed-off screen opens in browse-all-teachers mode for that month.

Source: STC873.RPG KB handler (CALL 'STC875' PARM literal 99999, QTCNUM... per staged
source; the 99999 constant marks "all teachers").

### BR-009: All Database Access Is Read-Only

**Rule:** STCFID, STCMST and STCPRD are all opened INPUT-ONLY. The module never writes the
database.

Source: STC873.RPG file specs (F...IF E K DISK for every database file).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls STC873CL, no auth, month 999999] --> B[STC873 startup]
    B --> C{Payment month supplied non-zero?}
    C -- no, 999999 --> D[Zero month, position at highest month in file, READP]
    C -- yes --> E[Use supplied month]
    D --> F[NEWOPT: position incentive file, reset subfile]
    E --> F
    F --> G[LDSFLE: read incentive records for the month]
    G --> H[Per record: chain teacher master, ARR004 name, compute Payable-Paid from manual payment details]
    H --> I[SCRN1 subfile: up to 13 rows per page, roll keys page]
    I --> J{User action}
    J -- Cmd01 Return --> K[End program]
    J -- Enter with new month --> L{Month valid?}
    L -- no --> M[Error: Payment month must be in YYYYMM format or range message] --> I
    L -- yes --> F
    J -- Roll 03 or 04 --> N[Reposition file, reload page] --> I
    J -- Sel I --> O[Call STC874 with teacher, payment month, incentive month, Not found in staging] --> I
    J -- Cmd02 --> P[Call STC875 with 99999 teacher, browse all for the month] --> I
    J -- other Sel char --> Q[Silently clear] --> I
```

Narrative:

1. The controller starts the program with a 999999 (highest) payment month.
2. Startup either uses the supplied month or finds the highest month present.
3. The listing loads for one month; roll keys reposition; Sel 'I' and Cmd02 hand off.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Payment Month (non-zero) | Valid calendar date (SGM525) | "Payment month must be in YYYYMM format." (ERR,1) |
| V-002 | SCRN1 | Payment Month (non-zero) | Year range (DAT506) | DAT506 dynamic message |
| V-003 | SCRN1 | Payment Month = 0/blank | Skips validation | Highest-month default re-applied |
| V-004 | SCRN2 | Sel 'I' | Row must carry a valid teacher/month | STC874 called with the row values |
| V-005 | SCRN2 | Other Sel characters | -- | Silently cleared |

---

## 7. Data Entities

### Fixed Pay Teacher Incentive Detail (STCFID, via logical STCFIDL2)

**Purpose:** The central entity -- one row per teacher per incentive batch. Read-only.
Fields used: Teacher Number, Payment Month, Incentive Month, Batch#/Seq#, LA Hours
From/To, Fixed Pay, Commission Pay, Computed Pay. Layout inferred from RPG usage (no .pf
staged).

### Teacher Master (STCMST)

**Purpose:** Resolves the teacher number to a display name via ARR004. Staged at
01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf (the only staged copy).

### Payment Detail (STCPRD)

**Purpose:** Supplies the manual ('M') adjustment amounts summed into Payable-Paid.
Chained on Batch# + Seq#. Layout inferred from RPG usage.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check with message | Available (staged in _SUBPROGRAMS) |
| ARR004 | Name assembly (first/last/maiden -> display name) | Available (staged in _SUBPROGRAMS, 5709 bytes -- real source) |
| STC874 | Per-teacher incentive detail (Sel 'I') | **Not found** (not staged) |
| STC875 | By-teacher enquiry (Cmd02; module S405) | Available (staged in its own module folder) |

### Programs That Call This Module

| Program | Purpose |
|---|---|
| STC873CL | Menu entry point (month 999999 default) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCFID (via STCFIDL2) | Read (IF, keyed + sequential) | The incentive detail rows; layout NOT staged |
| STCMST | Read (IF, keyed chain) | Teacher Master; layout staged (SST930 folder) |
| STCPRD | Read (IF, keyed chain) | Payment Detail; layout NOT staged |
| MENUCTL | Read | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the CL controller performs no check; menu visibility + IBM i object authority only |
| Write authority | None -- every database file is opened read-only |
| Hand-offs | Sel 'I' -> STC874 (Not found); Cmd02 -> STC875 (99999 = all-teachers mode) |
| Failure behaviour | Validation errors shown on screen; unknown selections silently cleared |

---

## 10. Error Messages

The program declares a compile-time error table of 5 elements (60 characters each), but
the staged source is truncated after the first entry; entries 2-5 are not visible in
staging (see Known Gaps).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Payment month must be in YYYYMM format." | Payment month fails the SGM525 date-validity check |
| (DAT506) | Dynamic range message written to the ERROR field | Payment month outside the allowed year range |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Staged source appears truncated | STC873.RPG staged copy ends after the first error-table entry and within the load logic; the live member may contain more messages and logic. All statements above are traced to surviving staged text only. | All |
| STC874 not staged | The Sel 'I' hand-off target is Unknown/Not found -- its screen and behaviour cannot be documented. | BR-007 |
| STCFID / STCPRD layouts not staged | Field names/types inferred from RPG usage. | Data entities |
| Payable-Paid depends on batch/seq integrity | Rows with a missing batch/seq or without 'M' detail lines show 0.00 -- this is by design, but users may misread it as "no payment". | BR-006 |
| No authentication | Neither the CL nor the program checks user authority. | BR-001 |
| Highest-month default | The 999999 sentinel means an empty incentive file leaves the month at zero and the listing stays empty. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Recover the full STC873.RPG member** and the STCFID/STCPRD/STCFIDL2 DDL before
   migration.
2. **Document or recover STC874** -- the per-teacher detail hand-off is a core user path
   that currently has no specification.
3. **Add an authentication gate** (school-user check in the CL) consistent with other
   modules.
4. **Materialise Payable-Paid** (or cache the computation) if the manual-adjustment
   summation becomes a performance issue.
5. **Make the hand-offs explicit** (pass-by-parameter contracts documented in an interface
   spec) instead of literal sentinels like 99999.

---

*End of STC873 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873FM.DSPF*
*Business rules traced to local staged source: STC873CL.CLP, STC873.RPG (truncated staging), STC873FM.DSPF, STCMST.pf*
*Document standard: Business View v2 | December 2026*
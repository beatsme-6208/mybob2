# Fixed Pay Teacher Incentive-ByTchr
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Fixed Pay
Teacher Incentive-ByTchr enquiry module (STC875CL / STC875) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The Fixed Pay Teacher Incentive-ByTchr module answers one question: **for one teacher (or
for ALL teachers), what incentive batches exist in a payment month, and what are the
school and pay figures?** It browses the Fixed Pay Teacher Incentive Detail file
(STCFID) filtered by TEACHER (via logical STCFIDL2, read forward from the teacher number),
joins the Teacher Master for the header name, resolves the school short name (via the
school table when the batch's school id is 0, or via the school cross-reference for named
schools), and computes the Payable-Paid amount live from the Payment Detail file's manual
('M') adjustment lines.

This module is reached in two ways: from the menu via STC875CL (teacher number optional --
blank means ALL teachers), and as the Cmd02 hand-off from the month enquiry STC873 (which
passes 99999 = "no teacher", landing in browse-all mode).

**DDS screen references:** SCRN1 (subfile control with Teacher Number and Payment Month
inputs), SCRN2 (subfile rows), SCRN3 (overlay: command line, footer, error line) --
confirmed from local read of
01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875FM.DSPF.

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

The listing shows, per incentive batch row: Payment Month, Incentive Month, school
(short name or school number), Batch#/Seq#, the teacher's birth-date batch/seq reference,
School Pay, and Payable-Paid. Roll keys page through the teacher's (or all teachers')
rows for the month.

| Property | Value |
|---|---|
| Module Name | Fixed Pay Tchr Details Enquiry-By-Tchr# |
| Primary Program | STC875 |
| Controller | STC875CL |
| Screen File | STC875FM |
| DDS Record Formats | SCRN1 (subfile control), SCRN2 (subfile rows), SCRN3 (overlay) |
| Primary Database File | STCFID (via logical STCFIDL2, read forward from the teacher number) |
| Related Files | STCMST (Teacher Master), TBLSTR + SFCSTR (school name), STCPRD (Payment Detail), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |

---

## 2. How to Access This Module

Two access routes:

1. **From the menu:** STC875CL declares a Teacher Number parameter (no default) and a
   Payment Month parameter (no default) and calls STC875. A blank teacher number means
   ALL teachers. NO authentication in the CL (no SGM580 call).
2. **From the month enquiry:** STC873 Cmd02 calls STC875 with the constant 99999 as the
   teacher number -- the program's convention for "no teacher given" -- and the current
   months, so the screen opens in browse-all mode with the month pre-set.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Fixed Pay Tchr Details Enquiry-By-Tchr# |
| 3 | (Optional) Enter a teacher number; leave blank for all teachers |
| 4 | Enter a Payment Month (YYYY/MM) and press Enter |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC875-User-Stories.md.

- **US-001:** Open the by-teacher enquiry (menu or Cmd02 hand-off, no auth gate)
- **US-002:** Browse one teacher's incentive batches for a month
- **US-003:** Browse ALL teachers' batches for a month (blank / 99999)
- **US-004:** Validate teacher number and payment month on entry
- **US-005:** Understand the School Pay and Payable-Paid columns

---

## 4. Business Rules

### BR-001: No Authentication in the Controller

**Rule:** STC875CL performs no security check -- it declares Teacher Number and Payment
Month parameters (no defaults) and calls STC875. Protection relies on the calling menu and
IBM i object authority.

Source: STC875CL.CLP (11-15 lines: DCL &TCHR# VALUE(99999)... per staged header, CALL
PGM(STC875) PARM two values; no SGM580, no RTVUSRPRF).

### BR-002: Teacher Number 99999 (or Blank) Means "All Teachers"

**Rule:** When the passed teacher number is 99999 (the CL/hand-off convention for "none
given"), the program zeroes its teacher number and positions the incentive file at the
HIGHEST payment month present, reading backward, to take that month as the default. When
the teacher number is a real value, it chains the Teacher Master and resolves the header
name (via the shared SST508 name-split -- NOTE: SST508 is a 3-line placeholder in staging,
so its internal behaviour is Unable to determine from source code).

**Business Impact:** the same screen serves "one teacher's batches" and "the whole month's
batches" depending only on the teacher number.

Source: STC875.RPG startup block (WTCNUM <> 99999 branch: SETON 61 + chain STCMST +
CALL SST508 + NEWOPT; else zero WTCNUM + SETGT *HIVAL/READP STCFID for the default
month). Indicator 61 also protects the teacher-number field on the display when a specific
teacher was passed.

### BR-003: Teacher Number Is Validated on Every Entry

**Rule:** On Enter, a non-blank teacher number is checked: blank (zero) -> "Teacher
Number must not be blank." (ERR,2) when the program expects one in its current mode; a
non-zero number that does not chain the Teacher Master -> "Teacher Number is not valid.
Please check." (ERR,3). The payment month is validated the same way as the sibling month
enquiry ("Payment month must be in YYYYMM format." ERR,1 + DAT506 range).

Source: STC875.RPG main loop validation block.

### BR-004: The Listing Reads Forward from the Teacher Number for One Month

**Rule:** NEWOPT positions STCFIDL2 with SETLL on (Teacher Number, Payment Month) and
LDSFLE reads FORWARD (READE) while the teacher number matches, loading every incentive
batch row for that teacher (or for all teachers when the number is zero -- in which case
the leading key filter effectively covers the whole month). Roll keys reposition and
reload; the subfile holds 12 rows (SFLSIZ 13 / SFLPAG 12).

Source: STC875.RPG NEWOPT/LDSFLE; STC875FM.DSPF SCRN1 keywords (SFLSIZ 13 SFLPAG 12).

### BR-005: The School Name Comes from Two Paths

**Rule:** For each row, the program looks up the school display text:
- If the row's School Id is 0: chain the school table (TBLSTR) on the row's School Number
  and take the school short name (STSHRT).
- Else: chain the school cross-reference (SFCSTR) on (School Id, School Number) and take
  the school short name (SFLOSN).
The batch number/sequence and the birth-date batch/seq reference fields are shown as
Batch#/Seq# and Batch#/Seq# columns.

Source: STC875.RPG LDSFLE (test STFLID = 0 -> TBLSTR else SFCSTR; copies STFSTR/SFLOSN/
STSHRT to YTFSTR/YTSHRT).

### BR-006: Payable-Paid Is Computed Live from Manual Payment Details

**Rule:** For each row: zero the accumulator; chain the Payment Detail file (STCPRD) on
the row's Batch# + Seq# (the record's birth-date batch/seq fields STFBTH/STFBSQ); for
each payment detail line with payment code 'M' (manual), ADD its amount (STPAMT); display
the accumulator. School Pay (STFSFP) is displayed as stored; Payable-Paid is never stored
on the incentive row.

Source: STC875.RPG LDSFLE (chain STCPRD by KPRD(STFBTH,STFBSQ); STPPCF = 'M' test;
YTFPAD += STPAMT).

### BR-007: Pure Browse -- No Selection Column

**Rule:** SCRN2 has NO Sel field. There is no drill-down from this listing; the only
commands are Return (Cmd01), roll keys, and field entry. (This distinguishes STC875 from
its sibling month enquiry STC873, which honours Sel 'I' -> STC874.)

Source: STC875FM.DSPF SCRN2 (no SEL position); STC875.RPG main loop (no Sel scan).

### BR-008: All Database Access Is Read-Only

**Rule:** STCFID/STCFIDL2, STCMST, TBLSTR, SFCSTR, STCPRD and MENUCTL are all opened
INPUT-ONLY (STCFIDL2 with READE forward reads). The module never writes the database.

Source: STC875.RPG file specs.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A1[Menu calls STC875CL, no auth] --> B[STC875 startup]
    A2[STC873 Cmd02 calls STC875 with teacher 99999] --> B
    B --> C{Teacher number given, not 99999?}
    C -- yes --> D[Set indicator 61, chain teacher master, SST508 name split, NEWOPT]
    C -- no --> E[Zero teacher number, default month from highest month in file]
    E --> F
    D --> F[NEWOPT: position incentive file at teacher and month, reset subfile]
    F --> G[LDSFLE: read forward while teacher matches]
    G --> H[Per row: school name via school table or cross-reference, School Pay from row, Payable-Paid summed from M-code payment details]
    H --> I[SCRN1 subfile: 12 rows per page, roll keys reposition]
    I --> J{User action}
    J -- Cmd01 Return --> K[End program]
    J -- Enter --> L{Teacher number valid? Month valid?}
    L -- no --> M[Error: Teacher Number must not be blank or not valid, or month format/range message] --> I
    L -- yes --> F
    J -- Roll keys --> N[Reposition file, reload page] --> I
```

Narrative:

1. The controller (or STC873 Cmd02) starts the program with a teacher number (or the
   99999/blank "all teachers" convention) and a payment month.
2. A given teacher gets header name resolution and field protection; "all" mode defaults
   the month to the highest present.
3. The listing reads forward for the teacher/month, resolving school names and summing
   manual payment details per row.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number | Non-blank when required | "Teacher Number must not be blank." (ERR,2) |
| V-002 | SCRN1 | Teacher Number | Must chain the Teacher Master | "Teacher Number is not valid. Please check." (ERR,3) |
| V-003 | SCRN1 | Payment Month (non-zero) | Valid calendar date (SGM525) | "Payment month must be in YYYYMM format." (ERR,1) |
| V-004 | SCRN1 | Payment Month (non-zero) | Year range (DAT506) | DAT506 dynamic message |
| V-005 | SCRN1 | Payment Month = 0/blank | Skips validation | Highest-month default applies |
| V-006 | rows | School Id = 0 | TBLSTR chain | Name blank if school not found |
| V-007 | rows | School Id <> 0 | SFCSTR chain | Name blank if cross-reference missing |

---

## 7. Data Entities

### Fixed Pay Teacher Incentive Detail (STCFID, via logical STCFIDL2)

**Purpose:** The central entity -- one row per teacher per incentive batch. Read-only,
READE forward from the (teacher, month) position. Fields used: Teacher Number, Payment
Month, Incentive Month, School Id, School Number, Batch#/Seq#, Birth-date Batch#/Seq#,
School Pay, (Payable-Paid is computed). Layout inferred from RPG usage.

### Teacher Master (STCMST)

**Purpose:** Header name resolution for a given teacher number (name parts via SST508).
Staged at 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

### School Table (TBLSTR) and School Cross-Reference (SFCSTR)

**Purpose:** Display the school short name per row: TBLSTR when the row's school id is 0
(keyed on school number), else SFCSTR keyed on (school id, school number). Layouts
inferred (not staged).

### Payment Detail (STCPRD)

**Purpose:** Manual ('M') adjustment amounts summed into Payable-Paid, chained on the
row's birth-date Batch#/Seq#. Layout inferred (not staged).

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
| SST508 | Name split for the header display | **Stub only** (3-line placeholder staged; real source on IBM i at BIBASSRC/SCSRC/SST508.RPG) |

### Programs That Call This Module

| Program | Teacher Number Passed | Purpose |
|---|---|---|
| STC875CL | (as typed by the user) | Menu entry point |
| STC873 (Cmd02) | 99999 (literal) | By-teacher hand-off from the month enquiry -- opens browse-all mode |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCFID (via STCFIDL2) | Read (IF, SETLL + READE forward) | The incentive rows; layout NOT staged |
| STCMST | Read (IF, keyed chain) | Teacher Master; layout staged (SST930 folder) |
| TBLSTR | Read (IF, keyed chain) | School table (school id 0 path); NOT staged |
| SFCSTR | Read (IF, keyed chain) | School cross-reference (named-school path); NOT staged |
| STCPRD | Read (IF, keyed chain) | Payment Detail; NOT staged |
| MENUCTL | Read | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the CL controller performs no check; menu visibility + IBM i object authority only |
| Field protection | Indicator 61 protects the Teacher Number field when a specific teacher was passed (blue/protected); editable in browse-all mode ('(Blank for all)' hint) |
| Write authority | None -- every database file is opened read-only |
| Failure behaviour | Validation errors shown on screen; missing school/user references degrade silently |

---

## 10. Error Messages

The program declares a compile-time error table; the staged source is truncated after
entry 03, so entries 4+ are not visible in staging (see Known Gaps).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Payment month must be in YYYYMM format." | Payment month fails the SGM525 date-validity check |
| ERR,2 | "Teacher Number must not be blank." | Teacher number blank where the program requires one |
| ERR,3 | "Teacher Number is not valid. Please check." | Teacher number does not chain the Teacher Master |
| (DAT506) | Dynamic range message | Payment month outside the allowed year range |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Staged source appears truncated | STC875.RPG staged copy ends after error-table entry 03; the live member may contain more messages/logic. All rules above trace to surviving staged text. | All |
| SST508 is a placeholder | The name-split program is a 3-line stub in staging; its internal behaviour is Unable to determine from source code. | BR-002 |
| School/payment layouts not staged | TBLSTR, SFCSTR, STCPRD, STCFID/STCFIDL2 field names/types inferred from usage. | Data entities |
| Browse-all mode reads the whole month | With teacher number zero the READE-forward loop can read a very large row set; the 12-row page mitigates display size but the file position logic still walks the month. | BR-004 |
| No authentication | Neither the CL nor the program checks user authority. | BR-001 |
| 99999 sentinel | The "all teachers" convention is a magic number shared with STC873 Cmd02. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Recover the full STC875.RPG member**, SST508 source, and the STCFID/STCFIDL2/TBLSTR/
   SFCSTR/STCPRD DDLs before migration.
2. **Add an authentication gate** (school-user check in the CL) consistent with other
   modules.
3. **Replace the 99999 sentinel** with an explicit "all teachers" flag in the interface.
4. **Guard the browse-all read path** (row cap or key-set strategy) for months with large
   row counts.
5. **Materialise Payable-Paid** if the live manual-adjustment summation becomes slow.

---

*End of STC875 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875FM.DSPF*
*Business rules traced to local staged source: STC875CL.CLP, STC875.RPG (truncated staging), STC875FM.DSPF, STCMST.pf*
*Document standard: Business View v2 | December 2026*
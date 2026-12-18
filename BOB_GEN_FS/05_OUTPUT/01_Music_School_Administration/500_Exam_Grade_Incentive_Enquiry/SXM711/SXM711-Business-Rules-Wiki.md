# Exam Grade Incentive Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam Grade
Incentive Enquiry module (SXM711, module S500) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module is a read-only, per-teacher summary of exam grade incentives: for one teacher
number OR one payroll year/month it lists, per teacher/payroll-month group, the pass count,
the total payable incentive, and the total already paid (from the teacher payroll detail),
with grand totals on the footer. Selecting a row opens one of two detail views (not
staged).

**Screen reference:** SCRN1 (Teacher# OR Payroll Yr/Mth inputs; title 'Teacher Exam Grade
Incentive Enquiry'; keys Cmd01/Cmd02), SCRN2 (12-row summary subfile: Sel, Month,
Teacher#/Name, Count, Amount Payble, Paid), SCRN3 (footer with Total amounts and Sel
legend) -- confirmed from local read of
01_SOURCE_FILE\SXM711_Exam_Grade_Incentive_Enquiry\SXM711FM.DSPF.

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

| Property | Value |
|---|---|
| Module Name | Exam Grade Incentive Enquiry |
| Primary Program | SXM711 |
| Controller | None (no CLP staged) |
| Screen File | SXM711FM |
| DDS Record Formats | SCRN1 (search screen + subfile control), SCRN2 (summary subfile rows), SCRN3 (footer + totals + Sel legend) |
| Primary Database Files | SXMGIDL2 (incentive detail list L2, by pay month), SXMGIDL3 (incentive detail list L3, by teacher) |
| Reference Files | MENUCTL, MENUPRF, SCHUALL1 (default school), STCMST (teacher master), STCPRD (payroll detail, paid amount) |
| Business Area | Music School Administration -- Teacher Payroll / Exam Grade Incentive |

---

## 2. How to Access This Module

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. In-program, each listed group is additionally checked for
the user's school access (see BR-005) before it is shown.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM711-User-Stories.md.

- **US-001:** Summarise incentives for one teacher
- **US-002:** Summarise incentives for one payroll month across teachers
- **US-003:** See payable vs paid amounts and grand totals
- **US-004:** Open the per-teacher or per-candidate detail view
- **US-005:** Be limited to schools the user is authorised for
- **US-006:** Return to the menu without changing anything

---

## 4. Business Rules

### BR-001: No Controller -- Read-Only Summary Enquiry

**Rule:** No CLP is staged. The menu calls SXM711 directly; there is no SGM580-style gate.
The program resolves the internal user number (MENUPRF chain on the user profile; zero when
unregistered) and the user's default school (SCHUALL1 -> DEFSCH). All business file access
is read-only.

Source: SXM711.RPG lines 45-49 (MENUPRF, SCHUALL1 chains); no write operations in source.

---

### BR-002: Search Is Teacher# OR Payroll Month -- Never Both, Never Neither

**Rule:** On Enter, if both the Teacher# (WGITCH) and the Payroll Yr/Mth (WGIPYM) are
blank/zero, the program requires one of them: "Pay Month must be input if teacher # is
blank." (ERR,2). If both are entered: "Enter either Pay Month or Teacher#." (ERR,3). A
non-zero pay month is date-validated (SGM525: "Pay Month must be in YYYYMM format.",
ERR,1) and year-range-checked (DAT506). When a valid new pay month differs from the last
latched value, the program latches it and reloads the list.

Source: SXM711.RPG lines 105-160 (ERR,2 line 109, ERR,3 line 114, ERR,1 line 140, latch
lines 155-160); error table lines 398-400.

---

### BR-003: Two List Sources -- Teacher List or Pay-Month List

**Rule:** When a teacher# is given, the list is built by reading the teacher-keyed incentive
detail list (SXMGIDL3, file renamed RSXMGID in the program) positioned on the teacher. When
a pay month is given instead, the list is built by reading the pay-month-keyed detail list
(SXMGIDL2) sequentially. Records with status 'V' (voided) or school code 0 are always
skipped; the teacher filter and/or pay-month filter are applied as entered.

Source: SXM711.RPG NEWOPT lines 216-236 (SETLL choice), LDSFLE lines 249-266 (read choice
and filters), lines 253-256 (V/0 skip).

---

### BR-004: Rows Are Teacher/Pay-Month Groups, Not Individual Records

**Rule:** Consecutive detail records with the same teacher + pay month are accumulated: the
per-record amount (SGIPAM) sums into the group's payable total and the record count. When
the group key changes (or the list ends), one summary row is written: pay month, teacher#,
teacher name, count, payable total. The trailing group is flushed after the read loop.

Source: SXM711.RPG lines 283-292 (first-group init), 294-335 (group-change flush),
337-341 (accumulation), 343-378 (trailing flush).

---

### BR-005: School Access Hides Unauthorised Groups

**Rule:** Before a group is shown, its school (SGITSC) is checked: school 150 (EDU) passes
when the user's default school is also 150; otherwise the shared school-access check SGM527
is called with the user's number and the record's school -- a non-'Y' result skips the
record entirely. (A source comment records that this check was deliberately moved from
before to after the teacher-master read.)

Source: SXM711.RPG lines 268-281 (comment lines 268-269; SGM527 call line 274; skip on
non-'Y' line 279).

---

### BR-006: Teacher Name Resolution

**Rule:** The teacher name is resolved by chaining the teacher master (STCMST) on the
teacher number; on a miss the program calls SST508, which concatenates the teacher's
first/last/other name parts into a 40-char display name.

Source: SXM711.RPG lines 300-308 and 351-359 (CHAIN STCMST; CALL SST508 fallback).

---

### BR-007: Paid Amount Comes From the Payroll Detail (Payment Code 'M')

**Rule:** For each group, the program chains the teacher payroll detail (STCPRD) on the
group's branch/sequence keys (XGIBCH/XGIBSQ); if the found detail carries payment code 'M'
(STPPCF), its amount (STPAMT) becomes the group's paid total. A chain miss leaves the paid
total at zero.

Source: SXM711.RPG lines 314-321 and 364-371 (KPRD chain, STPPCF='M' test, STPAMT add).

---

### BR-008: Grand Totals Are Accumulated Across the Whole List

**Rule:** Every group's payable total is added to a running payable grand total (GTTPAY)
and every paid total to a paid grand total (GATPAY); both are displayed on the SCRN3
footer next to the 'Total' label.

Source: SXM711.RPG lines 312-313 / 321-322 and 362-363 / 371-372 (GTTPAY/GATPAY adds);
SXM711FM.DSPF lines 101-110 (footer fields).

---

### BR-009: Row Selection Opens Detail Views That Are Not Staged

**Rule:** The subfile's Sel column accepts 'P' or 'C'. 'P' calls SXM712 (view incentive by
teacher#/pay month/exam month) with the row's teacher and pay month; 'C' calls SXM713
(view incentive by teacher#/candidates) with the teacher, pay month, and two zero
parameters. After the call the Sel is cleared and the row updated. SXM712/SXM713 are not
staged: their behaviour is "Unable to determine from source code."

Source: SXM711.RPG lines 177-205 (SEL='P' -> CALL SXM712 line 183; SEL='C' -> CALL SXM713
line 192); SXM711FM.DSPF Sel legend lines 97-106.

---

### BR-010: Startup Defaults the Pay Month From the Detail List

**Rule:** At startup the program reads the first record of SXMGIDL2 and latches its pay
period (WGIPYM/ZGIPYM); a zero period latches the sentinel 999999 as the "highest seen"
value (QGIPYM) used by the both-blank validation. The system year/month is also derived
(WSYSYM) but the staged source does not restrict the enquiry to it.

Source: SXM711.RPG lines 62-79 (first-record read, sentinel 999999 line 75).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Incentive Enquiry] --> B[Direct call -- no CLP wrapper]
    B --> C[Startup: user number, default school, first pay month latch]
    C --> D[SCRN1: Teacher# OR Payroll Yr/Mth]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 Search Teacher --> G[STC501 teacher search, fill teacher#] --> D
    E -- Enter --> H{Exactly one of teacher# or pay month?}
    H -- neither --> I[Error: pay month required] --> D
    H -- both --> J[Error: enter either one] --> D
    H -- one --> K{Pay month format valid and year in range?}
    K -- no --> L[Error: YYYYMM format] --> D
    K -- yes --> M[Read detail list by teacher or by pay month]
    M --> N[Skip voided, zero-school, and filtered records]
    N --> O{School access for the record?}
    O -- no --> N
    O -- yes --> P[Accumulate group: count and payable]
    P --> Q{Group key changed or end of list?}
    Q -- no --> N
    Q -- yes --> R[Write summary row with name, paid from payroll detail] --> D
    R --> S{User picks a row}
    S -- P --> T[Call SXM712 detail view -- not staged] --> D
    S -- C --> U[Call SXM713 candidate view -- not staged] --> D
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher# + Pay month | Exactly one entered | "Pay Month must be input if teacher # is blank." / "Enter either Pay Month or Teacher#." |
| V-002 | SCRN1 | Pay month | YYYYMM calendar-valid (SGM525) | "Pay Month must be in YYYYMM format." |
| V-003 | SCRN1 | Pay month | Year range (DAT506) | DAT506 error text into the error field |
| V-004 | (list) | SGISTS / SGITSC | Not 'V' and not 0 | Record skipped silently |
| V-005 | (list) | SGM527 school access | User authorised for the record's school | Record skipped silently |

---

## 7. Data Entities

### Exam Grade Incentive Detail List L2 (SXMGIDL2)

**Purpose:** Pay-month-keyed incentive detail records (fields referenced: SGIPYM pay period,
SGITCH teacher, SGITSC school, SGIBCH/SGIBSQ branch/sequence keys, SGIPAM amount, SGISTS
status). Definition not staged.

### Exam Grade Incentive Detail List L3 (SXMGIDL3)

**Purpose:** Teacher-keyed incentive detail records (same field family; the program renames
the file to RSXMGID and reads it positioned on the teacher). Definition not staged.

### Teacher Master (STCMST) and Teacher Payroll Detail (STCPRD)

**Purpose:** Teacher name lookup; paid amount (payment code 'M'). STCPRD staged in
_SUBPROGRAMS; STCMST definition not staged in this folder.

### Reference Files

- **MENUCTL / MENUPRF / SCHUALL1:** screen text, user number, default school. Staged in
  _SUBPROGRAMS.
- **SXM711FM:** display file (staged in this folder).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 / DAT507 | System date / conversion | Available (CTLSRC) |
| SGM525 / DAT506 | Date validity / year range | Available (staged in _SUBPROGRAMS) |
| STC501 | Teacher search popup (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access check per record | Available (staged in _SUBPROGRAMS) |
| SST508 | Teacher name concatenation | Available (staged in _SUBPROGRAMS) |
| SXM712 | Detail view 'P' | **Not found** -- Unable to determine from source code. |
| SXM713 | Candidate view 'C' | **Not found** -- Unable to determine from source code. |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMGIDL3 | Read (READE, teacher key) | Teacher-mode list source |
| SXMGIDL2 | Read (READ sequential) | Pay-month-mode list source; startup latch |
| STCMST | Read (CHAIN) | Teacher name |
| STCPRD | Read (CHAIN) | Paid amount (code 'M') |
| MENUCTL / MENUPRF / SCHUALL1 | Read (CHAIN) | Screen text, user, default school |

---

## 9. Security and Authorization

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. In-program: per-record school access via SGM527 (school
150/EDU special case tied to the user's default school). Unauthorised records are hidden
from the list rather than reported.

---

## 10. Error Messages

Compile-time ERR table (3 texts, all used), shown in the red ERROR field on SCRN3 with
indicator 21/22 highlight.

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Pay Month must be in YYYYMM format." | SGM525 date check fails |
| ERR,2 | "Pay Month must be input if teacher # is blank." | Both keys blank |
| ERR,3 | "Enter either Pay Month or Teacher#." | Both keys entered |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SXM712 / SXM713 not staged | The two detail views -- the payoff of the enquiry -- are not in staging. | BR-009 |
| Silent hiding | Unauthorised or voided records disappear without a message; users cannot tell why a teacher is missing. | BR-005 |
| Paid-amount chain is single-hit | Only ONE STCPRD detail is chained per group (KPRD on branch/sequence); whether more than one paid detail can exist per group cannot be determined from source code. | BR-007 |
| Startup latch sentinel | QGIPYM = 999999 when the first SXMGIDL2 period is zero -- a magic value in the validation logic. | BR-010 |
| SETON 2122 | The "both entered" error sets indicators 21 and 22 together (line 116). | BR-002 |

---

## 12. Considerations for Modernisation

1. **Obtain SXM712/SXM713 source** before migrating the detail views.
2. **Report rather than hide** unauthorised/voided records (or explain the omission).
3. **Replace the 999999 sentinel** with an explicit flag.
4. **Verify the single-hit paid-amount chain** against real data before migration.

---

*End of SXM711 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM711_Exam_Grade_Incentive_Enquiry\SXM711FM.DSPF*
*Business rules traced to local staged source: SXM711.RPG plus staged references STCPRD.pf, MENUCTL.pf, MENUPRF.pf, SCHUALL1.lf, STC501.rpg, SGM527.rpg, SST508.rpg*
*Document standard: Business View v2 | December 2026*
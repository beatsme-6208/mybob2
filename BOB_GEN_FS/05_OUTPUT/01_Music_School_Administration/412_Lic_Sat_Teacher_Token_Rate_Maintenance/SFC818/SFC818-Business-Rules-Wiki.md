# Lic/SAT Teacher Token Rate Mtd
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Lic/SAT
Teacher Token Rate Mtd module (SFC818) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

SFC818 maintains the **Licensee Teacher** token incentive pay rate table -- the
Licensee/SAT equivalent of the YMS Teacher Token Rate Maintenance module (STC904). Its
source is a line-for-line structural clone of STC904 with renamed programs, files, and
variables (verified by direct comparison of the two staged RPG sources: only names and
the SCRN1 field label differ). A rate band defines an effective date, an optional end
date, a working-hours range, and a token incentive percentage. New records are added
with Cmd09; future-dated records are edited with Cmd07; records already in effect are
display-only. Cmd03 searches via the shared enquiry program SFC815, and Cmd05 submits a
batch listing via SBMPGM / SFC819.

**DDS screen references:** SCRN1 (browse: field labelled "Start Month.....:" holding the
effective date, plus working hours from) and SCRN2 (description, effective date, end
date, working hours from/to, token %, last-updated audit) -- confirmed from local read
of 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818FM.DSPF.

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

The module maintains the Licensee Teacher token incentive pay rate table. Each record
defines one rate band:

- an **Effective Date** (mandatory, key part 1; the SCRN1 label reads "Start Month" but
  the field holds an 8-digit date -- see Known Gaps),
- an optional **End Date** (blank/zero means the band is still open),
- a **Working Hours From / Working Hours To** range (hours-from is key part 2),
- a **Token %** incentive rate,
- a free-text **Description** (max 40 characters).

Two screens: SCRN1 browse (roll keys or Cmd03 search via SFC815), SCRN2 maintenance
(description, dates, hours range, rate, audit). Cmd09 adds; Cmd07 accepts (future-dated
bands only); Cmd05 submits the batch listing (SBMPGM / SFC819).

| Property | Value |
|---|---|
| Module Name | Lic/SAT Teacher Token Rate Mtd |
| Primary Program | SFC818 |
| Controller | None -- no CLP wrapper (see Security section) |
| Screen File | SFC818FM |
| DDS Record Formats | SCRN1 (browse), SCRN2 (maintenance) |
| Primary Database File | SFCTPX -- Licensee Teacher Token Pay Table (read via logical SFCTPXL1UF) |
| Related Files | MENUCTL (System Control), MENUPRF (User Profile Access), SCHUSR (School User Master) |
| Business Area | Music School Administration -- Teacher Payroll / Token Incentive (Licensee/SAT) |
| Source Note | Structurally identical clone of STC904 (S411); renamed programs/files only |

---

## 2. How to Access This Module

This module is accessed from the Licensee/SAT teacher administration area of the Music
School Administration menu. The exact menu option number was not confirmed from source
code.

**No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority.** The staged folder contains only SFC818.RPG
and SFC818FM.DSPF; there is no SFC818CL member.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers the Lic/SAT Teacher Token Rate Mtd option |
| 3 | Select the option; the menu job calls SFC818 directly |
| 4 | The program reads the screen header from System Control (MENUCTL) and resolves the current user's user number from MENUPRF for audit stamping |
| 5 | The Licensee Teacher Token Incentive browse screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SFC818-User-Stories.md.

- **US-001:** Browse licensee teacher token rate bands (roll keys)
- **US-002:** Search and pick an existing token rate band (Cmd03)
- **US-003:** Add a new licensee teacher token rate band (Cmd09)
- **US-004:** Update a future-dated token rate band (Cmd07)
- **US-005:** View an in-effect token rate band (display-only)
- **US-006:** Print the Licensee Teacher Token Incentive Rate List (Cmd05)

---

## 4. Business Rules

### BR-001: No CLP Wrapper -- Direct Call

**Rule:** The module has no controller CLP. The menu job calls SFC818 directly;
authorisation is enforced by the calling menu and IBM i object authority. There is no
application-level school-user check (no SGM580 call anywhere in the source).

Source: staged folder 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\ contains
only SFC818.RPG and SFC818FM.DSPF; no CALL to SGM580 exists in SFC818.RPG.

---

### BR-002: User Number Resolved from MENUPRF for Audit Stamping Only

**Rule:** At startup the program chains the User Profile Access file (MENUPRF) by the
current IBM i user profile. If a record exists, the user number stored on it is used as
the "updated by / created by" value on saved records. If no record exists, the user
number is zero. This is audit tracking, not an authorisation check.

Source: SFC818.RPG lines 33-34 (CHAIN MENUPRF on QUSER; user number moved to the work
user field); lines 447-452, 466-467 (user field written to create/update audit fields
on save).

---

### BR-003: Browse by Effective Date + Working Hours From, with Wrap-around

**Rule:** SCRN1 browses the rate table sequentially. Roll-up reads forward from the
first record; roll-down positions at the highest key and reads backward, wrapping when
the top is reached. The band shown is identified by effective date + working hours from.

Source: SFC818.RPG lines 55-56 (SETOF at screen open), 99-118 (roll-up SETOF/READ,
blank on EOF), 120-140 (roll-down SETGT *HIVAL / READP, blank on EOF).

---

### BR-004: Effective Date Is Mandatory to Load or Save a Band

**Rule:** On Enter or Cmd07 on SCRN1, and on Cmd07 for a new record on SCRN2, the
Effective Date must not be zero.

**Business Impact:**
- Fail: "Effectective Date must be entered." is shown (source typo preserved).

Source: SFC818.RPG lines 144-147 (SCRN1, ERR,1) and 275-278 (SCRN2, ERR,1); message
table line 502.

---

### BR-005: Effective Date Must Be a Valid Date Within the Allowed Year Range

**Rule:** The Effective Date must pass the shared DDMMYYYY validity check (SGM525) and
the shared year-range check (DAT506, supplying its own error text). Both checks run on
SCRN1 before loading and on SCRN2 before save.

**Business Impact:**
- Fail format: "Effectective Date is not valid." is shown.
- Fail year range: the utility's error text is shown.

Source: SFC818.RPG lines 158-177 (SCRN1), 289-309 (SCRN2).

---

### BR-006: Working Hours From Is Mandatory

**Rule:** Working Hours From must not be zero. Checked on SCRN1 before load and on
SCRN2 (it is also a key part, not editable after creation).

**Business Impact:**
- Fail: "Teaching Hours From must be entered." is shown.

Source: SFC818.RPG lines 180-185 (ERR,3) and 360-365 (ERR,3).

---

### BR-007: Cmd07 Requires an Existing Band

**Rule:** Cmd07 on SCRN1 requires a band with exactly the entered effective date and
working hours from to exist.

**Business Impact:**
- Fail: "Teacher Token Incentive rate does not exist." is shown.

Source: SFC818.RPG lines 190-216 (GETREC chain; not-found -> ERR,10).

---

### BR-008: Locked Records Are Handled by the Shared Lock Handler

**Rule:** A locked record during the load chain invokes DEV500 with program name SFC818
and file name SFCTPX plus the ERR,4 warning text. Handler return '1' returns to SCRN1;
otherwise the load is retried.

**Business Impact:**
- The warning text is "Determine who is using LMS course id before pressing Cmd 05."
  -- inherited from another module (see Known Gaps).

Source: SFC818.RPG lines 191-210 (CHAIN 9998; DEV500 call with PGMNAM='SFC818',
FILNAM='SFCTPX').

---

### BR-009: In-Effect Bands Are Display-Only

**Rule:** A band whose start date is on or before the system date (and not zero) is
display-only on SCRN2: fields protected, Cmd07 suppressed, Cmd24 offered. The program
contains no Cmd24 handling, so Cmd24 has no effect.

Source: SFC818.RPG lines 220-225 (in-effect flag); SFC818FM.DSPF (CF24 on 61N51,
CF07 on N61, protected fields under the in-effect indicator); no Cmd24 handler in the
RPG.

---

### BR-010: Only Future-Dated Bands Can Be Updated

**Rule:** Cmd07 on SCRN2 is offered only for bands not in effect. The update changes
only Description, Working Hours To, End Date, Token %, and the updated-by audit trio.
Effective Date and Working Hours From (key parts) are immutable.

Source: SFC818.RPG lines 458-472 (N51N61 branch: UPDATE of description, hours to, end
date, rate, audit fields only).

---

### BR-011: End Date Is Optional, but When Entered Must Be Valid and After Both the Effective Date and the System Date

**Rule:** Blank end date = open band. If entered: valid DDMMYYYY, within year range,
greater than the Effective Date, and not earlier than the system date.

**Business Impact:**
- Fail format: "End Date is not valid." (ERR,11).
- Fail ordering: "End Date must be greater than Effective Date." (ERR,12).
- Fail past: "End Date must be greater than system date." (ERR,14).

Source: SFC818.RPG lines 311-358.

---

### BR-012: Description Is Mandatory

**Rule:** Description must not be blank (new and update). Fail: "Description must be
entered." (ERR,8).

Source: SFC818.RPG lines 368-373.

---

### BR-013: Working Hours To Is Mandatory and Must Be at Least Working Hours From

**Rule:** Working Hours To must not be zero and must be >= Working Hours From.

**Business Impact:**
- Fail zero: "Teaching Hours To must be entered." (ERR,5).
- Fail ordering: "Teaching Hrs To must be greater/equal Teaching Hrs From." (ERR,6).

Source: SFC818.RPG lines 375-387.

---

### BR-014: Token Rate Percentage Is Mandatory

**Rule:** Token % must not be zero (new and update). Fail: "Teacher Token Rate must be
entered." (ERR,7).

Source: SFC818.RPG lines 389-394.

---

### BR-015: No Duplicate Key for a New Band

**Rule:** Effective Date + Working Hours From must not already exist.

**Business Impact:**
- Fail: "Teacher Token rate already exist with same start date." (ERR,9).

Source: SFC818.RPG lines 398-404.

---

### BR-016: No Overlapping Band (Date Range x Hours Range Clash Check)

**Rule:** New bands are rejected if any existing band overlaps in BOTH date range and
hours range. A zero existing End Date is treated as ending 99-99-9999.

**Business Impact:**
- Fail: "Teacher Token incentive rate clashes with existing rec." (ERR,13).

Source: SFC818.RPG lines 406-433 (full-file scan from *LOVAL).

---

### BR-017: Audit Fields Are Stamped on Every Save

**Rule:** New records get created-by/time/date plus updated-by/time/date. Updates
rewrite only the updated-by trio.

Source: SFC818.RPG lines 441-453 (create), 461-468 (update).

---

### BR-018: Effective Date and Working Hours From Are Immutable Key Parts

**Rule:** Updates never change the key parts. No delete or re-key function exists in
this module (Cmd24 unhandled -- see Known Gaps).

Source: SFC818.RPG lines 461-468.

---

### BR-019: Cmd05 Submits the Batch Listing via SBMPGM / SFC819

**Rule:** Cmd05 calls SBMPGM with program name SFC819, which prints the full Licensee
Teacher Token Incentive Rate List as a batch job.

Source: SFC818.RPG lines 83-87 (Cmd05 -> EXSR PRINT), 479-482 (CALL 'SBMPGM' PARM
'SFC819').

---

### BR-020: Cmd03 Search Returns the Picked Band's Key Parts Only

**Rule:** Cmd03 calls SFC815 with mode 'M'. The returned effective date and hours from
are copied onto SCRN1; the user must then press Cmd07 to load. A zero return redisplays
the screen unchanged.

Source: SFC818.RPG lines 63-81 (KC branch: CALL 'SFC815' with zeroed parameters and
'M').

---

### BR-021: Last-Updater Name Is Resolved from the School User Master

**Rule:** SCRN2 shows the stored user number plus the SCHUSR name when resolvable.

Source: SFC818.RPG lines 255-257.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open SFC818] --> B[Read screen header from MENUCTL]
    B --> C[Resolve user number from MENUPRF]
    C --> D[Get system date via DAT508 and DAT507]
    D --> E[SCRN1 browse: show band by effective date and hours from]
    E --> F{User action}
    F -->|Roll keys| E
    F -->|Cmd03| G[CALL SFC815 mode M]
    G --> H{Selection returned}
    H -->|zero| E
    H -->|picked| I[Copy date and hours to screen] --> E
    F -->|Cmd05| J[CALL SBMPGM with SFC819] --> E
    F -->|Cmd09| K[Clear fields, set create-new flag] --> M[SCRN2]
    F -->|Enter or Cmd07| L[Validate effective date and hours from on SCRN1]
    L --> N{Chain existing band}
    N -->|locked| O[DEV500 lock handler, retry or return]
    N -->|not found| P[Error: rate does not exist] --> E
    N -->|found| Q{Start date in effect}
    Q -->|yes| R[Display-only SCRN2, Cmd24 offered but unhandled]
    Q -->|no| M
    M --> S{Cmd01}
    S -->|yes| T[Unlock and return to SCRN1]
    S -->|Cmd07| U[Validate all fields]
    U --> V{Create-new mode}
    V -->|yes| W[Clash checks: duplicate key and range overlap]
    W -->|clash| X[Show clash error] --> M
    W -->|clear| Y[WRITE new record with audit fields] --> E
    V -->|update| Z[UPDATE description, hours to, end date, rate, audit] --> E
```

---

## 6. Validation Rules

| # | Field / Action | Rule | Error Shown |
|---|---|---|---|
| V1 | Effective Date (SCRN1 + SCRN2) | Not zero | "Effectective Date must be entered." (ERR,1) |
| V2 | Effective Date | Valid DDMMYYYY (SGM525) | "Effectective Date is not valid." (ERR,2) |
| V3 | Effective Date | Year range (DAT506) | Utility-supplied message |
| V4 | Working Hours From | Not zero | "Teaching Hours From must be entered." (ERR,3) |
| V5 | End Date (if entered) | Valid DDMMYYYY | "End Date is not valid." (ERR,11) |
| V6 | End Date (if entered) | Year range | Utility-supplied message |
| V7 | End Date (if entered) | > Effective Date | "End Date must be greater than Effective Date." (ERR,12) |
| V8 | End Date (if entered) | >= system date | "End Date must be greater than system date." (ERR,14) |
| V9 | Description | Not blank | "Description must be entered." (ERR,8) |
| V10 | Working Hours To | Not zero | "Teaching Hours To must be entered." (ERR,5) |
| V11 | Working Hours To | >= hours from | "Teaching Hrs To must be greater/equal Teaching Hrs From." (ERR,6) |
| V12 | Token % | Not zero | "Teacher Token Rate must be entered." (ERR,7) |
| V13 | New band | No duplicate key | "Teacher Token rate already exist with same start date." (ERR,9) |
| V14 | New band | No date x hours overlap | "Teacher Token incentive rate clashes with existing rec." (ERR,13) |
| V15 | Cmd07 load | Band must exist | "Teacher Token Incentive rate does not exist." (ERR,10) |

---

## 7. Data Entities

- **Licensee Teacher Token Pay Rate band** (SFCTPX) -- central table; one record per
  rate band keyed on effective date + working hours from. Read via logical SFCTPXL1UF;
  written to physical SFCTPX. Neither definition is staged (see Known Gaps).
- **System Control** (MENUCTL) -- screen header/footer text.
- **User Profile Access** (MENUPRF) -- user profile -> user number for audit stamping.
- **School User Master** (SCHUSR) -- updater name resolution.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Screen system date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (CTLSRC) |
| SGM525 | DDMMYYYY date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validity check | Available (staged in _SUBPROGRAMS) |
| DEV500 | Record-lock warning handler | Available (CTLSRC) |
| SFC815 | Token rate search / selection (mode 'M') | Available (staged in SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq) |
| SBMPGM | Batch job submission (parameter: SFC819) | Available (CTLSRC) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| SFCTPX | Read (via logical SFCTPXL1UF) + Write/Update | Licensee Teacher Token Pay Table |
| MENUCTL | Read | Screen header/footer text |
| MENUPRF | Read | User profile -> user number for audit |
| SCHUSR | Read | Updater name resolution |

---

## 9. Security and Authorization

- **No CLP wrapper.** No CLP member is staged; the module is called directly from the
  menu/job. Authorisation is enforced by the calling menu and IBM i object authority.
- **No SGM580 (or any other) authorisation call** exists in SFC818.
- The MENUPRF chain at startup is **audit tracking only**.
- File-level protection relies on IBM i authority to SFCTPX (via the logical) and the
  display file.

---

## 10. Error Messages

Verbatim from the SFC818 error table (SFC818.RPG lines 500-515) -- identical to STC904:

| Ref | Message (verbatim) | Trigger |
|---|---|---|
| ERR,1 | Effectective Date must be entered. | Zero effective date |
| ERR,2 | Effectective Date is not valid. | SGM525 format check fails |
| ERR,3 | Teaching Hours From must be entered. | Zero working hours from |
| ERR,4 | Determine who is using LMS course id before pressing Cmd 05. | Record-lock warning via DEV500 -- inherited from another module |
| ERR,5 | Teaching Hours To must be entered. | Zero working hours to |
| ERR,6 | Teaching Hrs To must be greater/equal Teaching Hrs From. | Hours-to below hours-from |
| ERR,7 | Teacher Token Rate must be entered. | Zero token % |
| ERR,8 | Description must be entered. | Blank description |
| ERR,9 | Teacher Token rate already exist with same start date. | Duplicate key on new record |
| ERR,10 | Teacher Token Incentive rate does not exist. | Cmd07 chain finds no band |
| ERR,11 | End Date is not valid. | End date format check fails |
| ERR,12 | End Date must be greater than Effective Date. | End date before start date |
| ERR,13 | Teacher Token incentive rate clashes with existing rec. | Range overlap clash |
| ERR,14 | End Date must be greater than system date. | End date in the past |

---

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Detail |
|---|---|---|
| G1 | SFCTPX / SFCTPXL1UF definitions not staged | Field names/types inferred from RPG usage; physical key layout unconfirmed. |
| G2 | Cmd24 is a dead key | Offered for in-effect bands but unhandled in the program; intended delete/void behaviour Unable to determine from source code. |
| G3 | Inherited lock warning text | ERR,4 text belongs to another module (LMS course id). |
| G4 | No application-level authorisation | No SGM580 check. |
| G5 | SCRN1 label/field mismatch | The SCRN1 label reads "Start Month.....:" while the bound field holds an 8-digit effective date (YYYYMMDD internally). Cosmetic inconsistency carried from the STC904 clone. |
| G6 | In-effect bands cannot be changed | No edit path and no working delete. |
| G7 | Clash scan is a full-file scan | O(n) per save. |

---

## 12. Considerations for Modernisation

- SFC818 is a structural clone of STC904; any fix applied to one should be considered
  for the other (or the two merged behind one parameterised program).
- OPM RPG fixed-format, indicator-driven logic; ERR table mapped to indicators 21-26.
- Date handling depends on DAT508, DAT507, SGM525, DAT506.
- The clash check should move to database/constraint enforcement in a modern design.
- Resolve the dead Cmd24 and inherited lock message with business owners.

---

*End of SFC818 Business Rules Wiki -- Business View v2.0*
*Sources: 01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818.RPG, SFC818FM.DSPF; shared utilities per 01_SOURCE_FILE\_SUBPROGRAMS\*
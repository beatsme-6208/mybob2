# Teacher Token Rate Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Token Rate Maintenance module (STC904) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains the Teacher Token Incentive Pay Rate table: rate bands defined by an
effective date, an optional end date, a working-hours range, and a token incentive
percentage. New records are added with Cmd09; future-dated records are edited with Cmd07;
records already in effect are display-only. Cmd03 searches and picks an existing band
(via the shared enquiry program STC894), and Cmd05 submits a batch listing of the whole
table (via SBMPGM / STC905).

**DDS screen references:** SCRN1 (browse: effective date + working hours from) and SCRN2
(description, effective date, end date, working hours from/to, token %, last-updated
audit) -- confirmed from local read of
01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904FM.DSPF.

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

The Teacher Token Rate Maintenance module maintains the teacher token incentive pay rate
table. Each record defines one rate band:

- an **Effective Date** (mandatory, part of the record key),
- an optional **End Date** (blank/zero means the band is still open),
- a **Working Hours From / Working Hours To** range (the teaching-hours band the rate
  applies to; "Working Hours From" is the second key part),
- a **Token %** incentive rate,
- a free-text **Description** (max 40 characters).

The module has two screens. SCRN1 is a browse screen: the user rolls through existing
bands with the roll keys, or uses Cmd03 to search and pick a band. SCRN2 is the
maintenance screen for the selected band or a new band.

Key behaviours:

- **Cmd09 (Add Rec)** opens SCRN2 in create-new mode. Every field is validated on
  Cmd07, and the program checks that the new band does not duplicate an existing
  key and does not clash (overlap) with any existing band in both date range and hours
  range.
- **Cmd07 (Accept)** on SCRN1 loads the band identified by effective date + working
  hours from and moves to SCRN2. A band whose start date is already in effect is shown
  display-only (protected fields, Cmd07 suppressed). A future-dated band can be updated;
  the update changes only the description, working hours to, end date, and token %,
  because the effective date and working hours from form the key and are immutable.
- **Cmd03 (Search Token Rate)** calls the shared enquiry program STC894 in maintenance
  mode; the picked band's effective date and working hours from are copied back onto
  SCRN1.
- **Cmd05 (Print)** submits the batch print job for the full Teacher Token Incentive
  Rate List (program STC905 via SBMPGM).

| Property | Value |
|---|---|
| Module Name | Teacher Token Rate Maintenance |
| Primary Program | STC904 |
| Controller | None -- no CLP wrapper (see Security section) |
| Screen File | STC904FM |
| DDS Record Formats | SCRN1 (browse), SCRN2 (maintenance) |
| Primary Database File | STCTPX -- Teacher Token Pay Table (read via logical STCTPXL1UF) |
| Related Files | MENUCTL (System Control), MENUPRF (User Profile Access), SCHUSR (School User Master) |
| Business Area | Music School Administration -- Teacher Payroll / Token Incentive |

---

## 2. How to Access This Module

This module is accessed from the Teacher Payroll / Token administration area of the
Music School Administration menu. The exact menu option number was not confirmed from
source code.

**No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority.** The staged folder contains only STC904.RPG
and STC904FM.DSPF; there is no STC904CL member.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Token Rate Maintenance |
| 3 | Select the option; the menu job calls STC904 directly |
| 4 | The program reads the screen header from System Control (MENUCTL) and resolves the current user's user number from MENUPRF for audit stamping |
| 5 | The Teacher Token Incentive Pay Rate browse screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC904-User-Stories.md.

- **US-001:** Browse teacher token rate bands (roll keys)
- **US-002:** Search and pick an existing token rate band (Cmd03)
- **US-003:** Add a new teacher token rate band (Cmd09)
- **US-004:** Update a future-dated token rate band (Cmd07)
- **US-005:** View an in-effect token rate band (display-only)
- **US-006:** Print the Teacher Token Incentive Rate List (Cmd05)

---

## 4. Business Rules

### BR-001: No CLP Wrapper -- Direct Call

**Rule:** The module has no controller CLP. The menu job calls STC904 directly;
authorisation is enforced by the calling menu and IBM i object authority. There is no
application-level school-user check (no SGM580 call anywhere in the source).

Source: staged folder 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\ contains only
STC904.RPG and STC904FM.DSPF; no CALL to SGM580 exists in STC904.RPG.

---

### BR-002: User Number Resolved from MENUPRF for Audit Stamping Only

**Rule:** At startup the program chains the User Profile Access file (MENUPRF) by the
current IBM i user profile. If a record exists, the user number stored on it is used as
the "updated by / created by" value on saved records. If no record exists, the user
number is zero. This is audit tracking, not an authorisation check.

Source: STC904.RPG lines 33-34 (CHAIN MENUPRF on QUSER; if not found, user number
field moved to INUSR#); lines 447-452, 466-467 (INUSR# written to create/update user
fields on save).

---

### BR-003: Browse by Effective Date + Working Hours From, with Wrap-around

**Rule:** SCRN1 browses the token rate table sequentially. The roll-up key reads
forward from the first record; the roll-down key reads backward and wraps to the last
record (positioned at the highest key value) when the top is reached. The band shown is
identified by its effective date and working hours from.

Source: STC904.RPG lines 55-56 (SETOF at screen open), lines 99-118 (roll-up: SETOF/READ,
blank on EOF), lines 120-140 (roll-down: SETGT *HIVAL then READP, blank on EOF).

---

### BR-004: Effective Date Is Mandatory to Load or Save a Band

**Rule:** When the user presses Enter or Cmd07 on SCRN1, the Effective Date must not be
zero. On SCRN2 (new record), the same check applies before any other validation.

**Business Impact:**
- Fail: "Effectective Date must be entered." is shown (note the doubled 'e' typo in the
  source message, preserved verbatim).

Source: STC904.RPG lines 144-147 (SCRN1, ERR,1) and lines 275-278 (SCRN2 create-new,
ERR,1); message table line 502.

---

### BR-005: Effective Date Must Be a Valid Date Within the Allowed Year Range

**Rule:** The Effective Date must pass the shared date-format validity check (valid
DDMMYYYY, SGM525) and the shared year-range check (DAT506, which supplies its own error
text). Both checks run on SCRN1 (before loading) and again on SCRN2 (before save).

**Business Impact:**
- Fail format: "Effectective Date is not valid." is shown.
- Fail year range: the error text returned by the year-range utility is shown.

Source: STC904.RPG lines 158-177 (SCRN1: CALL SGM525 -> ERR,2; CALL DAT506 -> ERMSG),
lines 289-309 (SCRN2 same pair of checks).

---

### BR-006: Working Hours From Is Mandatory

**Rule:** The Working Hours From value must not be zero. It is checked on SCRN1 before
the record is loaded, and again on SCRN2 (where it is also a key part and therefore not
editable after creation).

**Business Impact:**
- Fail: "Teaching Hours From must be entered." is shown.

Source: STC904.RPG lines 180-185 (SCRN1, ERR,3) and lines 360-365 (SCRN2, ERR,3).

---

### BR-007: Cmd07 Requires an Existing Band

**Rule:** When Cmd07 is pressed on SCRN1, a band with exactly the entered effective
date and working hours from must exist in the table.

**Business Impact:**
- Fail: "Teacher Token Incentive rate does not exist." is shown.

Source: STC904.RPG lines 190-216 (GETREC: CHAIN via key list of start date + hours
from; not-found branch shows ERR,10).

---

### BR-008: Locked Records Are Handled by the Shared Lock Handler

**Rule:** If the chain to load a band hits a locked record, the shared record-lock
handler (DEV500) is invoked with program name STC904, file name STCTPX, and the warning
text from the error table. If the handler returns "1", the program returns to SCRN1;
otherwise it retries the load.

**Business Impact:**
- The warning text used is "Determine who is using LMS course id before pressing
  Cmd 05." -- this text is inherited from another module and does not describe this
  module's situation (see Known Gaps).

Source: STC904.RPG lines 191-210 (CHAIN with 98 error indicator; DEV500 call with
PGMNAM='STC904', FILNAM='STCTPX', WRNMSG from ERR,4; CMDKEY '1' -> SCR01, else retry).

---

### BR-009: In-Effect Bands Are Display-Only

**Rule:** A band whose effective date is on or before the system date (and not zero) is
flagged "in effect". On SCRN2 such a band is shown with all editable fields protected,
the Cmd07 (Accept) line suppressed, and Cmd24 offered. The program contains no handling
logic for Cmd24, so pressing it has no effect (see Known Gaps).

Source: STC904.RPG lines 220-225 (indicator 61 set when start date <= system date and
> 0); STC904FM.DSPF lines 68-69 (CF24 on 61N51; CF07 on N61), lines 99-139 (protected /
coloured field attributes under indicator 61); no Cmd24 handler exists in STC904.RPG.

---

### BR-010: Only Future-Dated Bands Can Be Updated

**Rule:** Cmd07 on SCRN2 is offered only for bands that are NOT in effect (start date
after the system date). On Accept of such a band, the program re-chains the record and
updates only: Description, Working Hours To, End Date, Token %, and the last-updated
audit fields. The Effective Date and Working Hours From (the key parts) are never
changed by an update.

Source: STC904.RPG lines 458-472 (N51N61 branch: chain found -> move description,
hours to, end date, rate, update time/user/date -> UPDATR; start date and hours from
not moved); STC904FM.DSPF line 69 (CF07 only on N61).

---

### BR-011: End Date Is Optional, but When Entered Must Be Valid and After Both the Effective Date and the System Date

**Rule:** The End Date may be blank (zero = band still open). If entered, it must:
pass the DDMMYYYY format check, pass the year-range check, be greater than the
Effective Date, and not be earlier than the system date.

**Business Impact:**
- Fail format: "End Date is not valid." is shown.
- Fail ordering: "End Date must be greater than Effective Date." is shown.
- Fail past: "End Date must be greater than system date." is shown.

Source: STC904.RPG lines 311-358 (SCRN2: DAT507 conversion, SGM525 -> ERR,11, DAT506 ->
ERMSG, WTPEDT < WTPSDT -> ERR,12, WTPEDT < WSYSDT -> ERR,14).

---

### BR-012: Description Is Mandatory

**Rule:** The Description (40 characters) must not be blank, for both new and updated
records.

**Business Impact:**
- Fail: "Description must be entered." is shown.

Source: STC904.RPG lines 368-373 (ERR,8, indicator 23).

---

### BR-013: Working Hours To Is Mandatory and Must Be at Least Working Hours From

**Rule:** Working Hours To must not be zero and must be greater than or equal to
Working Hours From.

**Business Impact:**
- Fail zero: "Teaching Hours To must be entered." is shown.
- Fail ordering: "Teaching Hrs To must be greater/equal Teaching Hrs From." is shown.

Source: STC904.RPG lines 375-387 (ERR,5 and ERR,6, indicators 24/25).

---

### BR-014: Token Rate Percentage Is Mandatory

**Rule:** The Token % must not be zero for both new and updated records.

**Business Impact:**
- Fail: "Teacher Token Rate must be entered." is shown.

Source: STC904.RPG lines 389-394 (ERR,7, indicator 26).

---

### BR-015: No Duplicate Key for a New Band

**Rule:** When creating a new band, the combination of Effective Date + Working Hours
From must not already exist.

**Business Impact:**
- Fail: "Teacher Token rate already exist with same start date." is shown.

Source: STC904.RPG lines 398-404 (create-new branch: chain on exact key; found -> ERR,9,
indicators 22/25).

---

### BR-016: No Overlapping Band (Date Range x Hours Range Clash Check)

**Rule:** When creating a new band, the program scans every existing record and rejects
the new band if any existing band's date range overlaps the new date range AND the
existing hours range overlaps the new hours range. An existing record with a zero End
Date is treated as ending on 99-99-9999 for the overlap comparison; the new band's zero
End Date is treated as "open" in the comparison logic.

**Business Impact:**
- Fail: "Teacher Token incentive rate clashes with existing rec." is shown.

Source: STC904.RPG lines 406-433 (full-file READ loop from *LOVAL; zero STPEDT replaced
by 999999999; compound overlap conditions on WTPSDT/WTPEDT vs STPSDT/STPEDT and
WTPFRH/WTPTOH vs STPFRH/STPTOH -> ERR,13, indicators 21/25).

---

### BR-017: Audit Fields Are Stamped on Every Save

**Rule:** On a new record, created-by (user number), created-time, and created-date are
stamped together with the updated-by trio. On an update, only the updated-by user
number, time, and date are rewritten.

Source: STC904.RPG lines 441-453 (create: all six audit fields from INUSR#, TIME,
system date) and lines 461-468 (update: updated-by user/time/date only).

---

### BR-018: Effective Date and Working Hours From Are Immutable Key Parts

**Rule:** Because the band is keyed on Effective Date + Working Hours From, changing a
band means changing its hours-to, end date, description, or rate only. There is no
function in this module to change the key parts of an existing band (no delete and no
re-key; see Known Gaps for Cmd24).

Source: STC904.RPG lines 461-468 (update moves only description, hours to, end date,
rate, audit fields).

---

### BR-019: Cmd05 Submits the Batch Listing via SBMPGM / STC905

**Rule:** Cmd05 does not print interactively. It calls the batch program submission
utility SBMPGM with the program name STC905, which prints the full Teacher Token
Incentive Rate List as a batch job.

Source: STC904.RPG lines 83-87 (Cmd05 -> EXSR PRINT) and lines 479-482 (PRINT
subroutine: CALL 'SBMPGM' PARM 'STC905').

---

### BR-020: Cmd03 Search Returns the Picked Band's Key Parts Only

**Rule:** Cmd03 calls the shared enquiry program STC894 with mode 'M' (maintenance
assist). The returned effective date and working hours from are copied onto SCRN1 (the
effective date is shown in DD/MM/YYYY form). If the search returns no selection
(zero date), the screen is simply redisplayed. The user must then press Cmd07 to load
the band into SCRN2.

Source: STC904.RPG lines 63-81 (KC branch: CALL 'STC894' with zeroed date/hours and
'M'; zero return -> SCR01; else copy to work fields, DAT507 YMD->DMY for display).

---

### BR-021: Last-Updater Name Is Resolved from the School User Master

**Rule:** The SCRN2 "Last Updated By" display shows the stored user number plus the
name looked up from the School User Master (SCHUSR) by that user number. If the lookup
fails, only the number is shown.

Source: STC904.RPG lines 255-257 (chain SCHUSR by update-user field; name moved to
display field on success).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open STC904] --> B[Read screen header from MENUCTL]
    B --> C[Resolve user number from MENUPRF]
    C --> D[Get system date via DAT508 and DAT507]
    D --> E[SCRN1 browse: show band by effective date and hours from]
    E --> F{User action}
    F -->|Roll keys| E
    F -->|Cmd03| G[CALL STC894 mode M]
    G --> H{Selection returned}
    H -->|zero| E
    H -->|picked| I[Copy date and hours to screen] --> E
    F -->|Cmd05| J[CALL SBMPGM with STC905] --> E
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
| V3 | Effective Date | Within allowed year range (DAT506) | Utility-supplied message (ERMSG) |
| V4 | Working Hours From | Not zero (SCRN1 + SCRN2) | "Teaching Hours From must be entered." (ERR,3) |
| V5 | End Date (if entered) | Valid DDMMYYYY (SGM525) | "End Date is not valid." (ERR,11) |
| V6 | End Date (if entered) | Within allowed year range (DAT506) | Utility-supplied message (ERMSG) |
| V7 | End Date (if entered) | Greater than Effective Date | "End Date must be greater than Effective Date." (ERR,12) |
| V8 | End Date (if entered) | Not earlier than system date | "End Date must be greater than system date." (ERR,14) |
| V9 | Description | Not blank | "Description must be entered." (ERR,8) |
| V10 | Working Hours To | Not zero | "Teaching Hours To must be entered." (ERR,5) |
| V11 | Working Hours To | >= Working Hours From | "Teaching Hrs To must be greater/equal Teaching Hrs From." (ERR,6) |
| V12 | Token % | Not zero | "Teacher Token Rate must be entered." (ERR,7) |
| V13 | New band | No existing band with same effective date + hours from | "Teacher Token rate already exist with same start date." (ERR,9) |
| V14 | New band | No date-range x hours-range overlap with any existing band | "Teacher Token incentive rate clashes with existing rec." (ERR,13) |
| V15 | Cmd07 load | Band must exist for the entered key | "Teacher Token Incentive rate does not exist." (ERR,10) |

Note: the end-date, description, hours-to, and rate validations (V5-V12) run on SCRN2
for both create-new and update; V13/V14 run for create-new only. The effective date and
working-hours-from validations (V1-V4) run on SCRN1 before the band is loaded.

---

## 7. Data Entities

- **Teacher Token Pay Rate band** (STCTPX) -- the central table; one record per rate
  band keyed on effective date + working hours from. Read via the keyed logical
  STCTPXL1UF; written to physical STCTPX. Neither file definition is staged (see Known
  Gaps).
- **System Control** (MENUCTL) -- screen header/footer text.
- **User Profile Access** (MENUPRF) -- maps the IBM i user profile to the school user
  number used for audit stamping.
- **School User Master** (SCHUSR) -- resolves the last-updated user number to a name.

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
| STC894 | Token rate search / selection (mode 'M') | Available (staged in STC894_YMS_Teacher_Token_Pay_Rate_Enq) |
| SBMPGM | Batch job submission (parameter: STC905) | Available (CTLSRC) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STCTPX | Read (via logical STCTPXL1UF) + Write/Update | Teacher Token Pay Table -- the rate bands |
| MENUCTL | Read | Screen header/footer text |
| MENUPRF | Read | User profile -> user number for audit |
| SCHUSR | Read | Updater name resolution |

---

## 9. Security and Authorization

- **No CLP wrapper.** The staged folder contains no CLP member; the module is called
  directly from the menu/job. Authorisation is enforced by the calling menu and IBM i
  object authority.
- **No SGM580 (or any other) authorisation call** exists in STC904.
- The MENUPRF chain at startup is **audit tracking only**: it supplies the user number
  stamped on saved records. A user without a MENUPRF record can still open the module
  (their user number simply stamps as zero).
- File-level protection relies on IBM i authority to STCTPX (opened for read + add via
  the logical) and to the display file.

---

## 10. Error Messages

Verbatim from the STC904 error table (STC904.RPG lines 500-515):

| Ref | Message (verbatim) | Trigger |
|---|---|---|
| ERR,1 | Effectective Date must be entered. | Zero effective date on Enter/Cmd07/SCRN2 save |
| ERR,2 | Effectective Date is not valid. | SGM525 format check fails |
| ERR,3 | Teaching Hours From must be entered. | Zero working hours from |
| ERR,4 | Determine who is using LMS course id before pressing Cmd 05. | Used as the record-lock warning passed to DEV500 -- text inherited from another module (see Known Gaps) |
| ERR,5 | Teaching Hours To must be entered. | Zero working hours to |
| ERR,6 | Teaching Hrs To must be greater/equal Teaching Hrs From. | Hours-to below hours-from |
| ERR,7 | Teacher Token Rate must be entered. | Zero token % |
| ERR,8 | Description must be entered. | Blank description |
| ERR,9 | Teacher Token rate already exist with same start date. | Duplicate key on new record |
| ERR,10 | Teacher Token Incentive rate does not exist. | Cmd07 chain finds no band |
| ERR,11 | End Date is not valid. | End date format check fails |
| ERR,12 | End Date must be greater than Effective Date. | End date before start date |
| ERR,13 | Teacher Token incentive rate clashes with existing rec. | Range overlap clash on new record |
| ERR,14 | End Date must be greater than system date. | End date in the past |

Note: "Effectective" (doubled 'e') in ERR,1 and ERR,2 is a source typo, preserved
verbatim.

---

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Detail |
|---|---|---|
| G1 | STCTPX / STCTPXL1UF definitions not staged | The physical file and its keyed logical are not in staging. Field names/types are inferred from RPG usage; the physical key layout (STC894 chains STCTPX on start date + end date + hours from) is not fully confirmable. |
| G2 | Cmd24 is a dead key | SCRN2 offers Cmd24 for in-effect bands (DDS condition 61N51), but STC904.RPG contains no Cmd24 handling. Any delete capability intended for in-effect bands cannot be determined from source code. |
| G3 | Inherited lock warning text | ERR,4 ("Determine who is using LMS course id before pressing Cmd 05.") is shown when a record is locked; it clearly belongs to a different module (LMS course id) and misleads users of this module. |
| G4 | No application-level authorisation | No SGM580 check; anyone with menu access and object authority can maintain the rate table. |
| G5 | In-effect bands cannot be changed | Once a band's start date is in effect, this module offers no edit path (Cmd07 suppressed) and no working delete (G2). Corrections would require another tool (Unable to determine from source code whether one exists). |
| G6 | Clash scan is a full-file scan | The overlap check reads the whole table from the lowest key; performance grows linearly with table size. |

---

## 12. Considerations for Modernisation

- OPM RPG (non-ILE) fixed-format source with indicator-driven conditional logic; the
  error table uses ERR,nn literals mapped to on-screen indicators 21-26.
- The create/update save logic relies on indicator-guarded DO groups around CHAIN +
  WRITE/UPDATE; any rewrite must preserve the "write only when the key does not yet
  exist / update only when it does" behaviour and the audit stamping.
- Date handling depends on four shared utilities (DAT508, DAT507, SGM525, DAT506);
  these must be re-implemented or replaced together.
- The clash check (BR-016) encodes business policy (no overlapping token bands) that a
  modern replacement should enforce at database/constraint level rather than by full
  scan.
- The dead Cmd24 (G2) and inherited lock message (G3) should be resolved with business
  owners before re-hosting.

---

*End of STC904 Business Rules Wiki -- Business View v2.0*
*Sources: 01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904.RPG, STC904FM.DSPF; shared utilities per 01_SOURCE_FILE\_SUBPROGRAMS\*
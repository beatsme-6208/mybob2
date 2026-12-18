# Fixed Pay Incentive Pay Rate Mtd
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Fixed Pay
Incentive Pay Rate Maintenance module (STC907) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The Fixed Pay Incentive Pay Rate Maintenance module maintains the TEACHER INCENTIVE RATE
TABLE for fixed-pay teachers. Each rate record defines an allowance percentage that applies
to a band of LA (lesson-attendance) teaching hours, effective from a start month to an end
month. The teacher incentive calculation elsewhere in the system uses this table to derive
the "incentive" component of a fixed-pay teacher's pay. This module adds, amends, deletes,
searches and prints those rate records. The record data lives in the Fixed Pay Teacher
Incentive Allowance file (STCFIA); the module updates that file directly.

**Note on controller:** there is NO CLP wrapper staged for this module. The program is
called directly from the menu/job; authorisation relies on the calling menu and IBM i
object authority (see Security and Authorization below).

**DDS screen references:** SCRN1 (search/entry: effective month + LA hours from) and
SCRN2 (rate record maintenance: description, effective/end months, hours band, allowance %,
last-updated audit) -- confirmed from local read of
01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907FM.DSPF.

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

The module keeps the fixed-pay teacher incentive rate table: which allowance percentage
applies to which band of LA teaching hours, for which effective-to-end month window. A
rate record is keyed by Effective Month + LA Hours From; it carries an End Month (0 means
open-ended), LA Hours From/To band, Allowance %, and a Description.

Two screens:

- **SCRN1 (search/entry):** Effective Month (YYYY/MM) and LA Hours From. Cmd03 opens the
  rate search (the enquiry program STC906 in selection mode); Cmd09 adds a new record;
  Cmd05 submits the print listing; Cmd07 accepts the typed key; Roll keys page through
  existing records.
- **SCRN2 (maintenance):** Description, Effective Month, End Month, LA Hours From/To,
  Allowance %, and the Last Updated By/Date/Time audit (hidden while creating a new
  record). Cmd07 Accept saves (create or amend), Cmd24 Delete removes the record, Cmd01
  returns.

Field protection is month-driven: when the loaded record's Effective Month is at or before
the current system month, the key fields become protected (read-only) -- you cannot change
the identity of an already-effective rate. When the End Month is at or before the current
system month, the End Month field is protected. Delete is available only when neither
protection applies.

Save-time clash detection scans the whole rate file: a new or amended record may not
overlap the month window AND hours band of any existing record (except an exact duplicate
of the record being amended). Rate % itself is NOT validated (the validation block is
commented out in the source).

| Property | Value |
|---|---|
| Module Name | Fixed Pay Incentive Pay Rate Mtd |
| Primary Program | STC907 |
| Controller | None staged (called directly from the menu/job) |
| Screen File | STC907FM |
| DDS Record Formats | SCRN1 (search/entry), SCRN2 (rate maintenance) |
| Primary Database File | STCFIA -- Fixed Pay Teacher Incentive Allowance (via logical STCFIAL1, update-enabled) |
| Related Files | MENUCTL (System Control), MENUPRF (Menu/User Profile), SCHUSR (School User Master) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |

---

## 2. How to Access This Module

This module is accessed from the Fixed Pay / Teacher Incentive area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.
There is no CL wrapper, so no application-level authentication gate runs before the
program; access control depends on the menu that launches it and on IBM i object
authority to the program and files.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Fixed Pay Incentive Pay Rate Mtd |
| 3 | Select the option -- the menu job calls STC907 directly |
| 4 | The program resolves your user profile to an internal user number (via the Menu/User Profile file) and opens SCRN1 |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC907-User-Stories.md.

- **US-001:** Access the rate maintenance module
- **US-002:** Search and page through incentive rate records (Cmd03, roll keys, Cmd07)
- **US-003:** Add a new incentive rate record (Cmd09)
- **US-004:** Amend an existing rate record (Cmd07)
- **US-005:** Delete a rate record (Cmd24)
- **US-006:** Print the rate listing (Cmd05)

---

## 4. Business Rules

### BR-001: No Application-Level Authentication Gate (No CL Wrapper)

**Rule:** The staged source contains no CL controller for this module. The program relies
on the calling menu and IBM i object authority for protection. It does resolve the signed-
on user profile to an internal user number (Menu/User Profile file, chained on the IBM i
user name; missing profile leaves the user number 0) for the audit stamp only.

**Business Impact:** anyone with object authority who can reach the menu option can
maintain the rate table; there is no school-user check inside the program.

Source: STC907.RPG lines 9-13 (no CL staged), lines 30-34 (CHAIN MENUPRF on QUSER ->
INUSR# = MENUSR).

---

### BR-002: Effective Month Is Required and Must Be a Valid Month in Range

**Rule:** Whenever the program carries a key forward (from the entry screen, the search,
or a roll), the Effective Month must be non-zero and must form a valid date (day 01 of the
month) and fall within the allowed year range.

**Business Impact:**
- Zero: "Effectective Month must be entered." (note the triple 'e' typo in the source).
- Invalid date: "Effectective Month is not valid."
- Out of year range: the range-check message from the shared date utility is shown.

Source: STC907.RPG lines 126-162 (startup validation) and lines 256-294 (save-time
validation): CHAIN key build, DAT507 conversion, SGM525 date-validity check (ERR,2),
DAT506 year-range check (dynamic message).

---

### BR-003: End Month Rules (Amend/Create Path)

**Rule:** The End Month is optional (zero = open-ended) but when entered must be a valid
date in range, must be GREATER than the Effective Month, and must be LATER than the
current system month.

**Business Impact:**
- Invalid date: "End Month is not valid."
- Not greater than Effective Month: "End Month must be greater than Effective Month."
- Before/at current system month: "End month must be greater than system month."

Source: STC907.RPG lines 297-351 (ERR,11 / ERR,12 / ERR,14).

---

### BR-004: Hours Band Is Required and Ordered

**Rule:** LA Hours From and LA Hours To are both required (non-zero), and LA Hours To must
be greater than or equal to LA Hours From.

**Business Impact:**
- Hours From zero: "Teaching Hours From must be entered."
- Hours To zero: "Teaching Hours To must be entered."
- To < From: "Teaching Hrs To must be greater/equal Teaching Hrs From."

Source: STC907.RPG lines 355-382 (ERR,3 / ERR,5 / ERR,6).

---

### BR-005: Rate Percentage Is NOT Validated

**Rule:** The allowance percentage may be zero or any value -- the validation that used to
require it to be entered is COMMENTED OUT in the source. The message "Teacher Incentive
rate must be entered." exists in the table but is never shown.

**Business Impact:** a rate of 0 % (or any figure) can be saved. Whether a 0 % rate is
acceptable business-wise cannot be enforced by the program.

Source: STC907.RPG lines 384-389 (commented ERR,7 block); message table line 518.

---

### BR-006: Description Is Required

**Rule:** A new/amended record must carry a description.

**Business Impact:** blank -> "Description must be entered."

Source: STC907.RPG lines 363-368 (ERR,8).

---

### BR-007: No Duplicate Key

**Rule:** On create, the key (Effective Month + LA Hours From) must not already exist.

**Business Impact:** "Teacher incentive rate already exist with same eff month."

Source: STC907.RPG lines 391-398 (CHAIN KFIAL1 found on create path -> ERR,9).

---

### BR-008: No Overlapping Month Window AND Hours Band

**Rule:** On create or amend, the program scans every existing rate record. A clash is
reported when an existing record's month window overlaps the new record's window
(open-ended records, stored as End Month 0, are treated as 999999) AND their hours bands
overlap (band inclusion/equality tests in either direction). The only exemption is an
exact match on Effective Month + Hours From + Hours To when the record being amended is
not itself past-effective -- i.e. amending a record does not clash with itself.

**Business Impact:** "Teacher incentive rate clashes with existing rec."

Source: STC907.RPG lines 402-445 (full-file SETLL/READ scan; overlap logic lines
408-440; self-exemption lines 431-435).

---

### BR-009: Effective Records Are Read-Only on Their Key Fields

**Rule:** When the loaded record's Effective Month is at or before the current system
month (and not zero), indicator 61 is set: the key fields (Effective Month, LA Hours
From/To) and Description become protected, and on save only End Month, Hours To and
Allowance % can be updated. When the End Month is at or before the current system month
(and not zero), indicator 62 protects the End Month field.

**Business Impact:** already-effective rates cannot have their identity (month/hours-from)
changed; only the band's upper limit, the end month (if still future), and the rate can be
amended. Note also that the Accept command key itself is withdrawn from the screen when
indicator 62 is on (the End Month field's past state), so a record whose End Month has
passed cannot be saved at all from this screen.

Source: STC907.RPG lines 197-210 (indicator 61/62 derivation) and lines 469-484 (amend
path updates only STFDSC/STFTOH/STFTYM/STFRAT -- wait: description IS updated too; see
note). DSPF protection at STC907FM.DSPF lines 98-153.

**Correction (traced precisely):** the amend path (lines 470-484) updates Description,
End Month, Hours To, Rate %, and the last-updated audit -- but NOT the key fields
(Effective Month, Hours From) and NOT the End Month when indicator 62 is on (Cmd24/Delete
and the End Month field are the protected ones). The create path (lines 449-468) writes
all fields plus both created and updated audit stamps.

---

### BR-010: Delete Requires a Live, Non-Protected Record

**Rule:** Cmd24 (Delete) is shown on the maintenance screen only when the effective-record
indicator (61) and the create-new indicator (51) are both off, and the delete handler runs
only when indicator 61 (Effective Month at/before the system month) AND indicator 62 (End
Month at/before the system month) are both off -- i.e. a future-effective record whose End
Month is still in the future or open-ended. The delete path re-chains the key and, if the
record still exists, deletes it from the file and reports success.

**Business Impact:** success message: "Incentive rate record deleted successfully." If the
record has vanished (chained not-found), nothing happens and no message is shown.

Source: STC907.RPG lines 244-252 (KYN62N61 handler: CHAIN, DELETR, ERR,15); DSPF line 70
(CF24 allowed on N61N62).

---

### BR-011: Record-in-Use Check Before Print (with a Wrong Program Name)

**Rule:** Before the GETREC point (after a key is accepted), if the record is NOT found
the program runs a record-in-use check: it calls the shared lock-check program DEV500
passing program name 'STC904' and file name 'STCFIA', with the warning "Determine who is
using rate rec before pressing Cmd 05." If the user confirms continuation (CMDKEY '1' is
not returned), the lookup is retried. NOTE: the program name passed is 'STC904' (the
Teacher Token Rate Maintenance program), not 'STC907' -- a probable copy/paste residue
from the sibling module.

Source: STC907.RPG lines 168-188 (DEV500 call, PGMNAM='STC904', FILNAM='STCFIA').

---

### BR-012: Search (Cmd03) Delegates to the Rate Enquiry Program

**Rule:** Cmd03 calls the rate enquiry program STC906 in maintenance-selection mode
(parameter 'M'), passing the current Effective Month and LA Hours From as starting
pointers. STC906 returns the picked record's Effective Month and Hours From; if non-zero
the program chains the record and moves to the maintenance screen. A zero return (cancel)
keeps the user on SCRN1.

Source: STC907.RPG lines 64-76 (KC handler: CALL 'STC906' PARM XTFFYM, XTFFRH, 'M';
XTFFYM non-zero -> load record).

---

### BR-013: Roll Keys Page Through the Rate File

**Rule:** Roll-up/roll-down keys move to the next/previous record in file order (by
Effective Month + LA Hours From). At the ends the key fields are set to high/zero values
(no record) and the entry screen redisplays.

Source: STC907.RPG lines 93-122 (indicator 88/89 handlers).

---

### BR-014: Print (Cmd05) Submits the Listing Program to Batch

**Rule:** Cmd05 calls the shared batch-job submission program SBMPGM with program name
'STC902' -- the printed listing of the rate table runs as a separate batch job. The
listing program's source is NOT staged (Not found); its layout cannot be documented here.

Source: STC907.RPG lines 78-82 (KE handler), lines 491-494 (PRINT subroutine: CALL
'SBMPGM' PARM 'STC902').

---

### BR-015: Audit Stamps Are Written on Save

**Rule:** Every create writes the created-by/time/date AND last-updated-by/time/date from
the internal user number and system clock. Every amend refreshes only the last-updated
trio. The maintenance screen shows the Last Updated By (name resolved from the School
User master), Date and Time -- hidden while creating a new record.

Source: STC907.RPG lines 449-468 (create: STFACI/STFACT/STFACD + STFAUI/STFAUT/STFAUD),
lines 469-484 (amend: STFAUT/STFAUI/STFAUD only), lines 219-229 (display: SCHUSR chain
for the updater name).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option calls STC907 directly, no CL gate] --> B[Resolve user profile to internal user number via MENUPRF]
    B --> C[SCRN1: Effective Month and LA Hours From]
    C --> D{User action}
    D -- Cmd01 Return --> E[Exit module]
    D -- Cmd03 Search --> F[Call STC906 in selection mode M]
    F --> G{Record picked?}
    G -- no --> C
    G -- yes --> H[Load rate record, set read-only indicators from months]
    D -- Cmd09 Add Rec --> I[Clear fields, set create-new flag] --> J[SCRN2 maintenance screen]
    D -- Cmd07 Accept --> K{Effective Month valid and in range?}
    K -- no --> L[Error messages, stay on SCRN1] --> C
    K -- yes --> M{Record exists?}
    M -- no --> N[Lock check via DEV500 if record in use] --> O[Error: rate does not exist] --> C
    M -- yes --> H
    D -- Roll keys --> P[Next or previous record in file order] --> C
    D -- Cmd05 Print --> Q[Submit STC902 listing via SBMPGM] --> C
    H --> J
    J --> R{User action on SCRN2}
    R -- Cmd01 Return --> C
    R -- Cmd24 Delete --> S{Record still exists?}
    S -- yes --> T[Delete record, success message] --> C
    S -- no --> C
    R -- Cmd07 Accept --> U{Validations: months, hours band, description}
    U -- fail --> V[Field-specific error messages] --> J
    U -- pass --> W{Create or amend?}
    W -- create --> X{Key duplicate?}
    X -- yes --> Y[Error: rate already exist with same eff month] --> J
    X -- no --> Z{Clash scan: month window and hours band overlap?}
    Z -- yes --> AA[Error: rate clashes with existing rec] --> J
    Z -- no --> AB[Write record with created and updated audit] --> C
    W -- amend --> AC{Clash scan excluding self}
    AC -- yes --> AA
    AC -- no --> AD[Update End Month, Hours To, Rate, Description and updated audit] --> C
```

Narrative:

1. The menu calls STC907 directly (no CL, no internal authentication gate). The program
   resolves the user profile to an internal user number for audit purposes.
2. SCRN1 accepts an Effective Month + LA Hours From key, or a search (Cmd03 -> STC906),
   an add (Cmd09), a print (Cmd05 -> SBMPGM/STC902), or roll-key paging.
3. An accepted key loads the record into SCRN2; read-only indicators are derived from the
   record's Effective Month and End Month versus the current system month.
4. Cmd07 validates months, hours band and description, runs the duplicate and clash
   checks, then writes (create) or updates (amend) the record with audit stamps.
5. Cmd24 deletes the record when it is not protected.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1/2 | Effective Month | Must not be zero | "Effectective Month must be entered." |
| V-002 | SCRN1/2 | Effective Month | Must form a valid date (SGM525) | "Effectective Month is not valid." |
| V-003 | SCRN1/2 | Effective Month | Must be in the allowed year range (DAT506) | Range message from DAT506 |
| V-004 | SCRN1/2 | Key lookup | Record must exist for an accepted key | "Teacher incentive rate does not exist." |
| V-005 | SCRN2 | End Month | If entered: valid date, > Effective Month, > system month | "End Month is not valid." / "End Month must be greater than Effective Month." / "End month must be greater than system month." |
| V-006 | SCRN2 | LA Hours From | Must not be zero | "Teaching Hours From must be entered." |
| V-007 | SCRN2 | Description | Must not be blank | "Description must be entered." |
| V-008 | SCRN2 | LA Hours To | Must not be zero | "Teaching Hours To must be entered." |
| V-009 | SCRN2 | LA Hours To | Must be >= LA Hours From | "Teaching Hrs To must be greater/equal Teaching Hrs From." |
| V-010 | SCRN2 | Allowance % | NOT validated (commented out) | Never fails |
| V-011 | SCRN2 create | Key | Must not already exist | "Teacher incentive rate already exist with same eff month." |
| V-012 | SCRN2 create/amend | Whole file scan | No overlap of month window AND hours band (self exempt) | "Teacher incentive rate clashes with existing rec." |
| V-013 | SCRN2 | Cmd24 Delete | Record must still exist | Silent no-op if gone |
| V-014 | (save point) | Record in use | DEV500 lock check with warning when record not found | "Determine who is using rate rec before pressing Cmd 05." (program name passed: 'STC904' -- quirk) |

---

## 7. Data Entities

### Fixed Pay Teacher Incentive Allowance (STCFIA, via logical STCFIAL1)

**Purpose:** The central entity. One record per rate band: Effective Month, LA Hours From
(key), End Month, LA Hours To, Allowance %, Description, plus created and last-updated
audit stamps. This module is the only staged writer of this file. The physical file
definition is NOT staged; the field list below is inferred from RPG usage.

### Menu/User Profile (MENUPRF)

**Purpose:** Maps the IBM i user profile to the internal user number used for audit stamps.

### School User Master (SCHUSR)

**Purpose:** Resolves the last-updated user number to a name for the maintenance screen.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC906 | Rate search/enquiry in selection mode ('M') -- Cmd03 | Available (staged in its own module folder) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range check with message | Available (staged in _SUBPROGRAMS) |
| DEV500 | Record-in-use (lock) check | Available (staged in _SUBPROGRAMS) |
| SBMPGM | Batch job submission (print) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| STC902 | Print listing program (submitted by SBMPGM) | **Not found** (not staged anywhere) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCFIAL1 (logical over STCFIA) | Read + Write + Delete (UF, keyed) | The rate table; keyed Effective Month + LA Hours From |
| MENUCTL | Read | Screen header/footer |
| MENUPRF | Read (keyed chain) | User profile -> internal user number |
| SCHUSR | Read (keyed chain) | Updater name resolution |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE staged -- no CL wrapper, no SGM580 call, no school-user check |
| Protection basis | Calling menu visibility + IBM i object authority to STC907, STC907FM and STCFIA/STCFIAL1 |
| User identity | Resolved from the IBM i user profile via MENUPRF for audit stamps only (no access decision) |
| Field protection | Month-driven read-only indicators (61/62) on effective/past fields |
| Write authority | The program writes/deletes STCFIA directly; IBM i file authority is the only gate |
| Delete | Cmd24, only when the record is not protected |

**Risk statement:** because there is no application-level authentication, any user with
menu reach and object authority can alter the incentive rate table. This is a deliberate
or accidental gap that business owners should confirm.

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Effectective Month must be entered." | Effective Month zero on carry-forward or save |
| ERR,2 | "Effectective Month is not valid." | SGM525 date-validity failure |
| ERR,3 | "Teaching Hours From must be entered." | Hours From zero on create save |
| ERR,4 | "Determine who is using rate rec before pressing Cmd 05." | Lock-check warning text passed to DEV500 |
| ERR,5 | "Teaching Hours To must be entered." | Hours To zero on create save |
| ERR,6 | "Teaching Hrs To must be greater/equal Teaching Hrs From." | Band order failure |
| ERR,7 | "Teacher Incentive rate must be entered." | NEVER SHOWN (validation commented out) |
| ERR,8 | "Description must be entered." | Blank description on save |
| ERR,9 | "Teacher incentive rate already exist with same eff month." | Duplicate key on create |
| ERR,10 | "Teacher incentive rate does not exist." | Accepted key not found in the file |
| ERR,11 | "End Month is not valid." | End Month date-validity failure |
| ERR,12 | "End Month must be greater than Effective Month." | End Month order failure |
| ERR,13 | "Teacher incentive rate clashes with existing rec." | Overlap scan failure |
| ERR,14 | "End month must be greater than system month." | End Month in the past |
| ERR,15 | "Incentive rate record deleted successfully." | Delete success |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authentication gate | The module has no CL wrapper and no school-user check; protection rests entirely on menu visibility and IBM i object authority. | BR-001 |
| Rate % unvalidated | The "rate must be entered" check is commented out; zero or absurd rates can be saved silently. | BR-005 |
| Wrong program name in lock check | The record-in-use check passes program name 'STC904' (the token-rate sibling) instead of 'STC907' -- the lock message may attribute the record to the wrong program. | BR-011 |
| Print program missing from staging | The listing program STC902 (submitted via SBMPGM) is not staged; its behaviour cannot be documented. | BR-014 |
| Physical file not staged | STCFIA/STCFIAL1 layouts are not in staging; field names/types are inferred from RPG usage. Migration must recover them from the live system. | Data entities |
| DSPF label typo | On SCRN2 both hour fields are labelled 'LA Hours From...' (the second should read 'LA Hours To'); the Hours To label is defined separately at line 167 but the first label at line 145 duplicates the From label. Cosmetic confusion risk. | UI |
| Message typo | "Effectective Month" (triple e) appears verbatim in ERR,1 and ERR,2. | Errors |
| Clash scan is a full-file read | Every create/amend reads the entire rate file sequentially; fine at current volumes, worth noting for growth. | BR-008 |

---

## 12. Considerations for Modernisation

1. **Add an authentication gate.** Either a CL wrapper with the standard SGM580 school-user
   check (as sibling modules use) or an explicit authority check inside the program.
2. **Re-enable rate validation.** Decide the acceptable rate domain (e.g. 0 < rate <=
   100) and restore the commented-out check with a suitable message.
3. **Fix the DEV500 program name** ('STC904' -> 'STC907') and review whether the lock
   check belongs at this point in the flow at all.
4. **Recover STC902 and STCFIA definitions** into the documentation set before migration.
5. **Replace the full-file clash scan** with keyed range queries (the file is keyed on
   Effective Month + Hours From, so a bounded scan is possible).
6. **Fix the SCRN2 label duplication** and the message typos.

---

*End of STC907 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907FM.DSPF*
*Business rules traced to local staged source: STC907.RPG (526 lines)*
*Document standard: Business View v2 | December 2026*
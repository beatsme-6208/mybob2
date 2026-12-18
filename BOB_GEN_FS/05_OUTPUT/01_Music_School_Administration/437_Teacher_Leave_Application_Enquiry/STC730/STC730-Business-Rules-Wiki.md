# Teacher Leave Application Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Teacher Leave Application Enquiry**
module (STC730CL / STC730 / STC730FM). It is written for business users, auditors and
analysts. All statements are traceable to the staged source files listed in section 8.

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

Teacher Leave Application Enquiry displays a teacher's leave-application records (originally
described in the program header as teacher medical leave records) for enquiry. The user enters
a teacher number and optional filters -- leave status, start-date-from, leave type -- and the
program lists up to 13 leave applications per page, each with application number, leave type,
start/end dates, start time, hours, hours-or-day unit, reason and status. The screen also
shows the teacher's current-month leave balance in the two balance categories (HL and MC).
Marking a row with 'I' opens the application detail via program STC731. The module can also
be called directly with a teacher number, in which case the teacher number is locked and only
the hours/day view is offered.

Source: STC730.RPG header (created 25 Mar 2013 by Tee Chong Hong; amendments 05 Jul 2013,
17 Jul 2013, 09 Oct 2013, 15 Oct 2014, 25 Oct 2021, 10 Feb 2021, 07 Jan 2022).

## 2. How to Access This Module

- From the school administration menu via STC730CL, which authenticates through SGM580 and
  then starts STC730 with the signed-on user number and teacher number 0.
- Alternatively the program may be called directly by another program with a teacher number
  (parameter 2 non-zero); in that mode the teacher number field is locked and the search is
  performed automatically (amendment 25 Oct 2021).
- Screen help: "Cmd 01 = Return", "Roll Keys to Page", "I = View Detail".

Source: STC730CL.CLP lines 18-27; STC730.RPG lines 46-63; STC730FM.DSPF SCRN3.

## 3. User Stories

- US-001: List a teacher's leave applications
- US-002: Filter by leave status, start date and leave type
- US-003: View the teacher's current leave balance
- US-004: Open the detail of a selected application
- US-005: Use a locked teacher view when called by another program

See `STC730-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (STC730CL) obtains the signed-on user profile, then calls SGM580 with the 'SCH'
check, the user profile, minimum level 1 and program name 'STC730'. If the cancel code is not
'OK' the module ends.
Source: STC730CL.CLP lines 18-21.

### BR-002: The teacher number is mandatory on the interactive screen
On each Enter the teacher number must not be blank; otherwise error 04 "Teacher# must not be
BLANK." is shown and the screen restarts.
Source: STC730.RPG lines 133-140, ERR line 438.

### BR-003: The teacher must exist in the teacher master
The teacher number is chained against the teacher master (STCMST). If not found, error 05
"Teacher# does not exist, please check." is shown. If found, the display name is resolved via
SST508 and the teacher's quit/qualifying date is converted for display.
Source: STC730.RPG lines 142-162, ERR line 439.

### BR-004: Leave-status filter is optional and listable
The leave-status filter may be blank. '?' lists the valid status values from the SAPSTS table
(TBLF03); the entered value is validated against SAPSTS (TBLF04) and its description is shown
beside the field. Records whose status differs from the filter are skipped when the subfile is
loaded. (Amendment 15 Oct 2014 changed the default status from 'W' to blank -- all statuses
are listed by default.)
Source: STC730.RPG lines 87-89, 164-195, 331-336.

### BR-005: Start-date-from filter is optional but must be a valid DDMMYYYY date
When entered, the start-date-from value must be a valid calendar date in DDMMYYYY format
(SGM525); otherwise error 03 "Invalid date input, try again!" is shown. Applications whose
start date is earlier than the filter are skipped.
Source: STC730.RPG lines 197-219, 338-341; ERR line 437.

### BR-006: Leave-type filter is optional and listable
The leave-type filter may be blank. '?' lists values from the SAPLVT table; the description is
resolved from the leave-type master (STCLVT). Records of a different type are skipped.
(Amendment 25 Oct 2021 enabled searching by leave-type description.)
Source: STC730.RPG lines 220-239, 343-346.

### BR-007: Only 'I' selections are accepted
On a listed row the user may type 'I' (view detail) or leave the field blank. Any other entry
raises error 01 "Please select by 'I' the record !" and the subfile is refreshed.
Source: STC730.RPG lines 268-274; ERR line 435.

### BR-008: Detail is opened through STC731 with the application number
For a row selected with 'I', the program calls STC731 with the signed-on user number and the
row's leave-application number, then clears the selection and refreshes the subfile.
Source: STC730.RPG lines 278-292.

### BR-009: Results are paged thirteen rows at a time
The subfile holds 14 slots with 13 rows per page (reduced from 15 by the 25 Oct 2021
amendment). The roll command loads the next page while records remain; end-of-file hides it.
Source: STC730FM.DSPF SCRN1 (SFLSIZ(0014) SFLPAG(0013), ROLLUP(03) under N55); STC730.RPG
lines 65-66 (SCRNSZ 13).

### BR-010: The screen shows the teacher's current leave balance in two categories
On every search the program totals the teacher's entitlement-balance records whose effective
period covers the current month, separately for balance category 'HL' and 'MC', and displays
both as "Bal HL/MC AsAtNow" in hours. The business meaning of the HL and MC category codes is
not defined in the staged source: "Unable to determine from source code."
Source: STC730.RPG lines 395-429 (RTRBAL: SETLL/READE STCETLL2 on (LTYPE, teacher), month
range test STESYM..STEEYM against CURYM, accumulate STEBAL).

### BR-011: A directly-passed teacher number locks the screen
When the program is called with a non-zero teacher number (parameter 2), that number is
loaded, the name and quit date resolved, the search run automatically and the teacher-number
field displayed as protected (not changeable). Only the balance/hours display remains
interactive.
Source: STC730.RPG lines 59-63, 100-121; STC730FM.DSPF lines 81-88 (indicators 12/N12).

### BR-012: Hours are shown with two decimals and unit Hour/Day
Each row shows the applied hours (format changed from 3,0 to 4,2 on 07 Jan 2022) and converts
the hours/day indicator: 'H' displays "Hour", 'D' displays "Day".
Source: STC730.RPG lines 29, 362-369; STC730FM.DSPF YAPTHR (4Y 2O, EDTCDE(3)).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via STC730CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C{Teacher number passed in}
    C -- non-zero --> D[Load teacher, run search automatically, lock teacher field]
    C -- zero --> E[Wait for user input]
    D --> F[List leave applications]
    E --> G{Validate teacher, status, date, type}
    G -- error --> E
    G -- valid --> F
    F --> H{Row filters: status, start date, leave type}
    H -- skip --> F
    H -- show --> I[Write row with hours, unit, reason, status]
    I --> J{User action}
    J -- Cmd01 Return --> Z
    J -- Cmd03 Roll --> F
    J -- Sel I --> K[Call STC731 detail with user number and app number]
    K --> E
    J -- Sel other --> L[Error 01 select by I] --> E
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Teacher # | Mandatory; must exist in STCMST | 04 / 05 |
| Leave status | Optional; '?' lists SAPSTS; validated via TBLF04 | 02 (legacy, see Known Gaps) |
| Start date from | Optional; valid DDMMYYYY (SGM525) | 03 Invalid date input, try again! |
| Leave type | Optional; '?' lists SAPLVT; description from STCLVT | -- |
| Sel column | Only 'I' or blank accepted | 01 Please select by 'I' the record ! |

## 7. Data Entities

- **Teacher Master** (STCMST) -- teacher existence and identity.
- **Leave Application** (STCAPL via logical STCAPLL2) -- the application records listed.
- **Leave Type Master** (STCLVT) -- leave-type description.
- **Leave Entitlement Balance** (STCETL via logical STCETLL2) -- balance totals by category and period.
- **Menu Control** (MENUCTL) -- menu strip.
- **System Tables** SAPSTS (application statuses) and SAPLVT (leave types) via TBLF03/TBLF04.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DAT508 | Screen date with century | Available |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SGM525 | Date format validity check | Available |
| TBLF03 / TBLF04 | Table list / table validate (SAPSTS, SAPLVT) | Available (MMSRC) |
| SST508 | Teacher name lookup | Available |
| STC731 | Application detail viewer (row 'I') | Not found |

### Database Files Used

| File | Use |
|---|---|
| STCMST | Teacher existence check |
| STCAPLL2 (logical on STCAPL) | Leave applications by teacher -- result set |
| STCLVT | Leave-type description |
| STCETLL2 (logical on STCETL) | Leave balance totals by category |
| MENUCTL | Menu control record |

## 9. Security and Authorization

- CLP: RTVUSRPRF + SGM580 ('SCH', MINLVL 1, PRGNM 'STC730'); exit unless CANCOD = 'OK'.
- The signed-on user number is passed to the program and on to STC731 for the detail call.
- No per-row authority check exists in this module (unlike STC775).
- Read-only module; it writes no records.

Source: STC730CL.CLP lines 18-27; STC730.RPG entry parameters.

## 10. Error Messages

| No. | Message (verbatim, source spelling) |
|---|---|
| 01 | Please select by 'I' the record ! |
| 02 | Status input is not VALID, try again ! |
| 03 | Invalid date input, try again ! |
| 04 | Teacher# must not be BLANK. |
| 05 | Teacher# does not exist, please check. |

Message 02 is defined in the ERR table but its raising logic is commented out (10021
amendment removed the old status whitelist check); it is currently unreachable.

## 11. Known Gaps and Business Risks

- **STC731 is not staged** (no folder, no README entry). The detail viewer called on row 'I'
  cannot be documented; its behaviour beyond the parameters (user number, application number)
  is "Unable to determine from source code."
- **SST508 is staged as a placeholder** stub; name-lookup behaviour is taken from the call
  interface only.
- The business meaning of balance categories 'HL' and 'MC' is not defined anywhere in the
  staged source: "Unable to determine from source code."
- ERR message 02 is unreachable (commented-out validation block, STC730.RPG lines 164-172
  and 331-333).
- Physical definitions of STCAPL, STCETL and STCLVT are not staged; field meanings are
  inferred from usage.

## 12. Considerations for Modernisation

- Restore or remove the dead status-validation block and message 02.
- The balance aggregation reads every entitlement record for the teacher in a full scan of
  the logical; consider a keyed summary.
- Document the HL/MC balance categories in a business glossary.
- Externalise error messages; the TXT-table default descriptions are cryptic single letters.
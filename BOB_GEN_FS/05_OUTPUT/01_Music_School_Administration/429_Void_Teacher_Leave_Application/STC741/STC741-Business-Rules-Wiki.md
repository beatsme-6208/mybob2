# Void Teacher Leave Application
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes the business behaviour of the **Void
Teacher Leave Application** module (program **STC741**, controller
**STC741CL**) in the Yamaha Music (Asia) Music School Administration System
on the AS/400 (IBM i).

The module lets an administrator void (cancel) an existing teacher leave
application. The user picks the leave application, sees its teacher, type,
period, remarks and creation stamps, and the program checks that the
application is not already voided, that all its detail records are still in
'Waiting' status, and that the teacher's leave entitlement record exists for
the leave period. On acceptance the program voids the application header,
voids every detail record (including the pay-relief status), stamps all
records with the voiding user/date/time, and reduces the teacher's pending
leave hours by the application's hours.

This document is written in business language. Command-key references (Cmd
01, Cmd 02, ...) refer to the function-key labels shown on the screen.
Where a behaviour cannot be proven from the staged source code, it is stated
as "Unable to determine from source code."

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

Teacher leave in the Music School Administration System is managed by a family
of modules:

- **Teacher Leave Application (Hourly)** (STC705) -- leave measured in hours.
- **Teacher Leave Application By Day** (STC772) -- leave measured in days.
- **Teacher No Pay Leave Entry** (STC746) -- unpaid leave.
- **Add Exceptional Class To Leave Batch** (STC743) -- extend an application.
- **Void Teacher Leave Application** (STC741). This is the module documented
  here.

Unlike the entry modules, STC741 is a SINGLE-PROGRAM module: the controller
STC741CL only authenticates the user and calls STC741 with the user number.
STC741 itself loads the application, runs the checks, and performs all the
void writes directly -- there is no chain and no session working files.

STC741 reads the leave application (STCAPL) and its detail file (STCREL), the
leave entitlement (STCETL), the teacher master (STCMST, with SST508 name
assembly), the school user master (SCHUSR), the leave type master (STCLVT)
and the menu control (MENUCTL). On acceptance it UPDATES three files:
STCAPL (header void stamp), STCREL (detail void stamps) and STCETL (pending
hours reduction).

## 2. How to Access This Module

- The module is launched from the school menu under the module control record
  (MENUCTL). The controller STC741CL is invoked for the signed-on user's
  school.
- Access is restricted to users authorised for the "SCH" (school) user group
  at minimum level 1 via the shared authority program SGM580, passing program
  name "STC741". If the user is not authorised, the program ends without
  displaying any screen.
- The screen title is "Void Teacher Leave Applicatio-n" (the title wraps
  across screen rows 2-3 in the display file).

## 3. User Stories

Full stories with acceptance criteria are in `STC741-User-Stories.md`.

| ID | Title |
|---|---|
| US-001 | Access the module as an authorised school user |
| US-002 | Identify the leave application to void |
| US-003 | See why an application cannot be voided |
| US-004 | Void the application and release the pending hours |
| US-005 | View the application detail before voiding |
| US-006 | Exit the module cleanly |

## 4. Business Rules

### BR-001: Access is restricted to authorised school users
The controller checks the signed-on user against the school user authority
table (group "SCH", minimum level 1) via SGM580, passing the program name
"STC741". If the returned cancellation code is not "OK", the program ends
immediately.
Source: STC741CL.CLP lines 20-23.

### BR-002: The leave application must be identified and must exist
The user enters (or searches with Cmd 02 via STC720) the Leave Application
number. A blank number is rejected ("Leave Application# must not be BLANK
!"); a number not found in the leave application file is rejected ("Leave
Application# is not exist, please check !"). When the application is found,
the screen is populated with its teacher (name assembled via SST508 from the
teacher master), leave type and description (from the leave type master since
the 07098 amendment), leave period, remarks, and creation stamps (creator
name resolved from the school user master SCHUSR).
Source: STC741.RPG lines 74-151 (Cmd 02 block), 161-233 (main validation).

### BR-003: An already-voided application cannot be voided again
An application with status 'V' is rejected ("Leave Application is Voided,
please check !"). The check runs both after the Cmd 02 search and on every
refresh.
Source: STC741.RPG lines 141-145, 229-233.

### BR-004: All detail records must still be in 'Waiting' status
Before a void is allowed, the program scans every detail record of the
application (STCREL rows for the application number). If any detail record's
status is not 'W' (Waiting), the void is refused ("DetailRecs are not all in
'Waiting' status,Void Not allowed!"). In other words, an application can only
be voided while nothing in it has been processed.
Source: STC741.RPG lines 262-280 (GOTTRX scan).

### BR-005: The teacher's entitlement record must exist for the leave period
Since the 08124 amendment, the program derives the leave year-month from the
application's START date (year-month of the leave taken-from date) and scans
the teacher's entitlement records (STCETL, keyed on teacher + leave type)
for a period covering that year-month (period start <= leave YM <= period
end). If no entitlement period covers it, the void is refused ("Leave
entitlement for the period not found.").
Source: STC741.RPG lines 235-259.

### BR-006: Voiding stamps the application header
On acceptance (Cmd 07, all checks passed), the application header (STCAPL) is
updated: status set to 'V', and the cancellation stamps set -- cancel user
number = the acting user (INNUMB), cancel date = today's century-inclusive
date, cancel time = the current time.
Source: STC741.RPG lines 284-294.

### BR-007: Voiding stamps every detail record
Each detail record (STCREL) of the application is updated: status set to 'V',
pay-relief status set to 'V' (270121 amendment: "Update 'Pay relief sts' ==>
'V'"), update user/date/time stamps set, and void user/date/time stamps set
(the 040914 amendment: "Add fields in STCREL, update voided date").
Source: STC741.RPG lines 296-313.

### BR-008: Voiding releases the pending leave hours
After the void, the teacher's entitlement record for the covering period is
located (teacher + leave type + period start year-month, the 08124 UPDETL
key). Its Pending hours figure is reduced by the application's hours
(SAPTHR): if Pending exceeds the application hours it is reduced by that
amount, otherwise it is set to zero (floored, never negative). The update is
stamped with the update date/time and the acting user.
Source: STC741.RPG lines 315-332.

### BR-009: The leave description comes from the leave type master
Since the 07098 amendment the leave description is read from the leave type
master (STCLVT, field SLVDSC); the older BLFLD table file and TBLF03/TBLF04
'TCLEVE' lookups are commented out.
Source: STC741.RPG lines 103-111, 192-199.

### BR-010: The module is a single program with no working files
The controller only authenticates and calls STC741 PARM(&INNBR); all loading,
checking and void writes happen inside STC741 itself. No MBRGET/ADDMBR/OVRDBF
statements exist in the controller.
Source: STC741CL.CLP (whole file, 31 lines).

### BR-011: Date handling uses DATE10, not DAT508
Since the 04094 amendment the century-inclusive system date is obtained via
DATE10 (the DAT508 call is commented out); conversions between display and
database date formats use DAT507.
Source: STC741.RPG lines 47-56.

### BR-012: Errors in red row 20; the application number is highlighted
Errors display on screen row 20 in red (field ERROR). *IN21 highlights the
Leave Application# field (Reverse Image + Position Cursor). Indicators 21-27
are cleared and ERROR blanked after every display.
Source: STC741.RPG lines 65-67; STC741FM.DSPF lines 45-51.

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu: Void Teacher Leave Application] --> B[STC741CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC741 SCRN1]
    D -->|Cmd01| Z
    D -->|Cmd02 search| D1[STC720 application search] --> D
    D -->|Cmd03 view detail| D2[STC742 detail view] --> D
    D -->|refresh| E{Validation chain}
    E -->|fail| D
    E -->|pass, no Cmd07| D
    E -->|pass, Cmd07| F[Update STCAPL status V + cancel stamps]
    F --> G[Update each STCREL row: status V, pay-relief V, void stamps]
    G --> H[Reduce STCETL pending hours by application hours]
    H --> Z
```

Narrative: the controller authenticates the user; STC741 loads and validates
the leave application (existence, not already voided, all detail records in
'Waiting' status, entitlement period exists); on Cmd 07 it voids the header
and all detail records with full user/date/time stamps and releases the
application's pending hours from the entitlement record.

## 6. Validation Rules

| ID | Field or Condition | What is Checked | If it Fails |
|---|---|---|---|
| V-001 | Leave Application # | Not blank | ERR,01 highlight *IN21 |
| V-002 | Leave Application # | Exists in STCAPL | ERR,02 highlight *IN21 |
| V-003 | Application status | Not 'V' (voided) | ERR,04 highlight *IN21 |
| V-004 | Entitlement period | A STCETL period covers the leave start year-month | ERR,06 highlight *IN21 |
| V-005 | Detail records | ALL STCREL rows have status 'W' (Waiting) | ERR,03 highlight *IN21 |

Checks run in this order on every refresh (after the Cmd 02/Cmd 03 popups
return). Message 05 ("Pls check who is accessing student before pressing Cmd
05.") is defined but never raised by the staged code.

## 7. Data Entities

| Entity | Physical File | Access | Purpose |
|---|---|---|---|
| Leave application | STCAPL | Read + UPDATE | Header load, status gates; on void: status 'V' + cancel stamps |
| Leave application detail | STCREL | Read + UPDATE | 'Waiting'-status scan; on void: status 'V', pay-relief 'V', update/void stamps |
| Leave entitlement | STCETL | Read + UPDATE | Period existence scan; on void: pending-hours reduction + update stamps |
| Teacher | STCMST | Read (chain) | Name parts for SST508 assembly |
| School user | SCHUSR | Read (chain) | Creator name from the application's creation stamp |
| Leave type | STCLVT | Read (chain) | Leave description |
| System control | MENUCTL | Read (chain) | Screen header text |
| BLFLD | (commented out) | -- | Legacy table file (07098) |

Definitions for STCAPL, STCREL and STCETL are not staged; field usage above
is from program code only.

## 8. External Interfaces

| Program / File | Direction | Purpose | Availability |
|---|---|---|---|
| SGM580 | Called by controller | School User authentication | Available |
| STC720 | Called by STC741 (Cmd 02) | Search Teacher Leave Application Batch (fills MAPP#) | Not found |
| STC742 | Called by STC741 (Cmd 03) | View application detail (comment: "View Teacher Medical Batch Detail") | Not found |
| SST508 | Called by STC741 | Name assembly from teacher name parts | Available (staged copy is a placeholder stub) |
| DATE10 / DAT507 | Called by STC741 | Century-inclusive system date / date format conversion | Available (CTLSRC) |
| TBLF03 / TBLF04 | Commented out | Legacy 'TCLEVE' table lookup (removed 07098) | Not used |

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC741CL, MINLVL=1, PRGNM='STC741' | Silent failure |
| Acting user | &INNBR from SGM580 is the only parameter; stamped on every voided record (cancel/update user fields) | Full audit trail of who voided |
| Screen data | Only one editable field: Leave Application #; everything else is output | Application data cannot be tampered with before the void |
| Write sensitivity | The module voids records and reduces pending hours | Guarded by the all-'Waiting' and not-already-voided checks |

## 10. Error Messages

The error table defines six messages in use (array ERR, 15 slots declared):

| ID | Message | Raised? |
|---|---|---|
| 01 | Leave Application# must not be BLANK ! | Yes |
| 02 | Leave Application# is not exist, please check ! | Yes |
| 03 | DetailRecs are not all in 'Waiting' status,Void Not allowed! | Yes |
| 04 | Leave Application is Voided, please check ! | Yes |
| 05 | Pls check who is accessing student before pressing Cmd 05. | No -- defined only |
| 06 | Leave entitlement for the period not found. | Yes |

All messages display on screen row 20 in red (field ERROR). *IN21 highlights
the application number.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Search/detail popups not staged | STC720 (application search) and STC742 (detail view) are not staged; only their call signatures are known. |
| Core file definitions not staged | STCAPL, STCREL and STCETL definitions are absent; field layouts inferred from program usage only. |
| Pending-hours reduction is one-way | The void reduces Pending by SAPTHR floored at zero; it never restores Pending if the reduction was partially applied, and no corresponding increase happens if the entitlement record is later re-created. Whether SAPTHR is always <= STEPST is not enforced beyond the zero floor. |
| Entitlement scan flag quirk | *IN10 is set ON before the entitlement scan begins; the ERR,06 condition (no covering period found) therefore effectively fires whenever WTESYM stays zero. Behaviour is correct as written but the flag logic is confusing. |
| 270121 amendment stamp | The header carries a "270121" stamp ("Update 'Pay relief sts' ==> 'V'") -- a future-dated stamp ID relative to the December 2026 documentation date; cited as-is. |
| No confirmation prompt | Cmd 07 voids immediately; there is no on-screen confirmation beyond the validation chain. Business should confirm this is intended. |
| MBRGET/ADDMBR/ZAPMBR discrepancy | Not applicable here (this module uses no working files), but the family-wide discrepancy between batch instructions section 6 ("Not found") and the staged `01_SOURCE_FILE\_SUBPROGRAMS\` copies (README marks them CTLSRC) is flagged for review in the sibling modules' documents. |

## 12. Considerations for Modernisation

1. **Source the missing popups** (STC720, STC742) before any re-implementation.
2. **Retrieve the STCAPL/STCREL/STCETL definitions** to confirm the full
   stamp-field layouts (SAPCCM/SAPCCD/SAPCCT, SCPUID/SCPUDT/SCPUTI,
   SCPVID/SCPVDT/SCPVIT, SCRPST, STELUD/STELUT/STELUB).
3. **Add an explicit confirmation step** before the void writes.
4. **Clarify the pending-hours release rule** (what happens when Pending is
   already lower than the application hours -- currently floored at zero).
5. **Remove dead code**: the commented BLFLD/TBLF03/TBLF04 lookups, the
   commented DAT508 call, the unused ERR,05 message.
6. **Replace the *IN10 flag quirk** in the entitlement scan with a clear
   found/not-found result.

---

*End of STC741 Business Rules Wiki -- Business View v2.0*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC741_Void_Teacher_Leave_Application\ (STC741CL.CLP, STC741.RPG, STC741FM.DSPF)*

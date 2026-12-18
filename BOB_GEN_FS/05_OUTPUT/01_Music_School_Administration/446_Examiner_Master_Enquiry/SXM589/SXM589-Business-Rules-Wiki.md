# Examiner Master Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Examiner
Master Enquiry module (S446, controller SXM589CL) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**Important scope note:** only the controller program SXM589CL.CLP is staged for this
module. There is no SXM589 RPG program and no SXM589 display file in staging. The
controller launches the enquiry program SXM543 against private work-file members. SXM543
is not staged, so everything that happens on the enquiry screen itself (fields,
validations, browse behaviour) cannot be documented from the staged sources.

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

The Examiner Master Enquiry module (menu name "Examiner Master Enquiry", S No S446) is
launched through the controller program SXM589CL. The controller:

1. asks the shared member-number utility (MBRGET) for a unique 8-character member name;
2. adds a new member with that name to the work file WRKPAS (physical file) and to
   WRKPASL1 (its logical-file companion, created over the WRKPAS member);
3. places IBM i file overrides on WRKPAS and WRKPASL1 so that both resolve to the
   private member;
4. calls the enquiry program SXM543, passing the single value 99999999;
5. when SXM543 returns, removes all file overrides and deletes (zaps) the two private
   members.

In the related enquiry program SXM546 (Examiner Invigilate Grade Enquiry, module S447),
the value 99999999 is the "no examiner specified" sentinel that makes the listing start
from the beginning. How SXM543 itself interprets the value 99999999 is Unable to
determine from source code (SXM543 is not staged).

Because SXM543 and its screen are not staged, the on-screen behaviour of this module --
search criteria, list columns, validation, and detail views -- is entirely
**Unable to determine from source code.**

| Property | Value |
|---|---|
| Module Name | Examiner Master Enquiry (S446) |
| Controller | SXM589CL |
| Enquiry Program | SXM543 (called by the controller; NOT staged) |
| Screen File | Not staged (no SXM589 DSPF) |
| Work Files Used | WRKPAS (physical), WRKPASL1 (logical) -- both NOT staged |
| Member Utility | MBRGET (returns a unique member name) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Examiner Master Enquiry |
| 3 | Select the option; the system runs SXM589CL |
| 4 | SXM589CL creates private work members, calls SXM543, and cleans up afterwards |
| 5 | The SXM543 enquiry screen is displayed (layout: Unable to determine from source code) |

Note: SXM589CL performs NO School User (SGM580) check and NO user-profile check of its
own (see BR-001).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM589-User-Stories.md.

- **US-001:** Launch the Examiner Master Enquiry from the menu
- **US-002:** Run the enquiry against private work-file members
- **US-003:** Automatic clean-up of private work members after the enquiry

---

## 4. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SXM589CL contains no authorisation logic. There is no SGM580
School User check, no user-profile check, and no access-level check anywhere in the
staged source. Access control therefore relies entirely on the calling menu and on IBM
i object authority.

**Business Impact:**
- Any user profile that can reach the menu option and has IBM i authority to run the
  programs can open this module.
- Compare with sibling exam modules SXM657/SXM625, whose controllers do call SGM580.

Source: SXM589CL.CLP lines 7-23 (full program body: no auth calls; only MBRGET, ADDMBR,
ADDLFMBR, OVRDBF, SXM543, DLTOVR, ZAPMBR).

---

### BR-002: Private Work-Member Execution Pattern

**Rule:** Every run of this module works against a private copy (member) of the work
files WRKPAS and WRKPASL1. The controller obtains a unique member name from the shared
utility MBRGET (which numbers members sequentially from the MBRROLL counter file), adds
the member to the physical file WRKPAS (ADDMBR), adds the matching member to the logical
file WRKPASL1 over that physical member (ADDLFMBR), and then overrides both files to the
private member for the duration of the call.

**Business Impact:**
- Concurrent users each get their own member name, so the override does not clash
  between sessions.
- The contents and purpose of WRKPAS/WRKPASL1 are Unable to determine from source code
  (neither file definition is staged). That they are work/pass-list style files used by
  SXM543 is an inference from the naming, clearly flagged as such.

Source: SXM589CL.CLP lines 11-16 (CALL MBRGET, CALL ADDMBR 'WRKPAS', CALL ADDLFMBR
'WRKPASL1' 'WRKPAS', OVRDBF x2).

---

### BR-003: Examiner Parameter Is Fixed at 99999999

**Rule:** The controller always passes the single value 99999999 to SXM543. There is no
user prompt and no parameter variation in the controller. In the related program SXM546,
the same value is the "no examiner specified" sentinel that resets the search to the
start of the list; how SXM543 interprets it is Unable to determine from source code
(SXM543 not staged).

Source: SXM589CL.CLP line 8 (DCL &EXM ... VALUE(99999999)) and line 18 (CALL SXM543
PARM(&EXM)); sentinel meaning observed in SXM546.RPG lines 39-47.

---

### BR-004: Enquiry Screen Behaviour Is Not Determinable from Staged Source

**Rule:** No RPG program and no display file are staged for SXM589. All screen content,
search criteria, browse behaviour, validation, and detail views belong to SXM543 (and
its screen file), which are not staged.

**Business Impact:**
- The functional behaviour of the enquiry itself cannot be re-implemented or tested from
  the staged library alone.

Source: 01_SOURCE_FILE\SXM589_Examiner_Master_Enquiry\ contains only SXM589CL.CLP.

---

### BR-005: Clean-Up Runs Only After Normal Return

**Rule:** After SXM543 returns, the controller removes all file overrides (DLTOVR
*ALL) and deletes the two private members (ZAPMBR on WRKPASL1 then WRKPAS). The
clean-up is a straight-line sequence with no error handler or on-exit routine: if
SXM543 (or any earlier step) ends the job abnormally, the private members are NOT
removed and can accumulate in WRKPAS/WRKPASL1.

**Business Impact:**
- Housekeeping risk: abandoned members accumulate if runs fail. No automatic purge of
  old members exists in the staged source.

Source: SXM589CL.CLP lines 20-22 (DLTOVR FILE(*ALL), CALL ZAPMBR x2) -- no MONMSG /
error-handling commands anywhere in the program.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Master Enquiry] --> B[SXM589CL starts]
    B --> C[MBRGET returns unique member name]
    C --> D[ADDMBR adds member to WRKPAS]
    D --> E[ADDLFMBR adds member to WRKPASL1 over WRKPAS member]
    E --> F[Override WRKPAS and WRKPASL1 to the private member]
    F --> G[CALL SXM543 with value 99999999]
    G --> H[Enquiry runs on private members - screen behaviour not determinable from staged source]
    H --> I[Remove all overrides DLTOVR]
    I --> J[ZAPMBR deletes WRKPASL1 member]
    J --> K[ZAPMBR deletes WRKPAS member]
    K --> L[Controller ends, user back at menu]
```

Narrative:

1. The user selects the module from the menu; SXM589CL starts. No authorisation check
   is performed by the controller.
2. A unique member name is obtained (MBRGET, backed by the MBRROLL counter file) and
   added to the work files WRKPAS and WRKPASL1.
3. Both work files are overridden to the private member.
4. SXM543 is called with the value 99999999. All enquiry behaviour inside SXM543 is
   Unable to determine from source code (program not staged).
5. When SXM543 returns, overrides are removed and both private members are deleted.

---

## 6. Validation Rules

No validation rules exist in the staged source (the controller performs no field entry
and no checks). All enquiry-time validation belongs to SXM543: Unable to determine from
source code.

---

## 7. Data Entities

### Examiner Pass Work File (WRKPAS) -- NOT STAGED

**Purpose:** Work file overridden to a private member for each run. Contents, layout,
and key are Unable to determine from source code (file definition not staged). Its use
as a pass-list/work file for SXM543 is an inference from the file name, clearly flagged.

### Examiner Pass Work File View (WRKPASL1) -- NOT STAGED

**Purpose:** Logical file over WRKPAS. Confirmed by the controller's ADDLFMBR call
(ADDLFM FILE(WRKPASL1) MBR(member) DTAMBRS((WRKPAS member))). Layout Unable to
determine from source code.

### Member Counter (MBRROLL) -- NOT STAGED

**Purpose:** Counter file used by the shared utility MBRGET to hand out unique member
names ('M' + sequential number). Confirmed from the staged MBRGET.rpg source; the MBRROLL
file definition itself is not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM543 | The actual examiner enquiry program (called with 99999999) | Not found (not staged anywhere in BIBASSRC mirror) |
| MBRGET | Return a unique 8-character member name from the MBRROLL counter | Not found per batch rules (local staged copy exists in _SUBPROGRAMS; library attribution unconfirmed) |
| ADDMBR | Add a member to a physical file (with busy-retry) | Not found per batch rules (local staged copy exists in _SUBPROGRAMS; library attribution unconfirmed) |
| ADDLFMBR | Add a member to a logical file over a physical member (with busy-retry) | Available (entry in _SUBPROGRAMS\README.md) |
| ZAPMBR | Remove a member from a file (with busy-retry) | Not found per batch rules (local staged copy exists in _SUBPROGRAMS; library attribution unconfirmed) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| WRKPAS | Read/write via override (private member per run) | Not staged; contents unknown |
| WRKPASL1 | Read via override (logical over WRKPAS member) | Not staged |
| MBRROLL | Read/update by MBRGET | Not staged; counter file |
| (SXM543's files) | Unknown | Unable to determine from source code |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in the controller. No SGM580 call, no RTVUSRPRF check in SXM589CL |
| Access level | Not applicable -- no check is made |
| Residual control | The calling menu and IBM i object authority only |
| Write authority | The controller only creates/deletes work members; SXM543's file activity unknown |

---

## 10. Error Messages

No error messages are declared in the staged source. The controller has no MONMSG and no
message handling; IBM i system messages (for example if a work file is busy) would appear
directly. Enquiry-time messages belong to SXM543: Unable to determine from source code.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Enquiry program not staged | SXM543 (and its CL wrapper SXM543CL, used by sibling modules for examiner search) are not in staging. The actual enquiry behaviour cannot be documented, tested, or re-implemented from the staged library alone. | BR-003, BR-004 |
| Work file definitions not staged | WRKPAS, WRKPASL1, and MBRROLL have no staged definitions; their layout and content are unknown. | BR-002 |
| No authorisation in controller | The module has no School User check; any authorised menu user can run it. Whether SXM543 performs its own check is unknown. | BR-001 |
| Member accumulation risk | If a run fails abnormally, the private members are never deleted; there is no purge routine in the staged source. | BR-005 |
| Member utility library unconfirmed | MBRGET, ADDMBR and ZAPMBR are marked "Not found" per batch rules although local copies exist in _SUBPROGRAMS; their library membership must be confirmed on the live system before migration. | BR-002, BR-005 |

---

## 12. Considerations for Modernisation

1. **Recover SXM543 (and SXM543CL).** The real value of this module lives in the
   unstaged enquiry program. It must be located and staged before any migration.
2. **Replace the member-override pattern.** The private-member + OVRDBF technique is an
   AS/400 workaround for concurrent work-file use; a modern design would use per-session
   tables, temporary objects managed by the application server, or row-level tenancy.
3. **Add authorisation.** Introduce the same School User (SGM580-style) gate used by
   sibling exam modules (SXM657, SXM625) so the module is not dependent on menu-level
   control alone.
4. **Guarantee clean-up.** Use an error handler / on-exit routine so private members are
   always removed, or move to session-scoped temporary storage that the platform reaps.
5. **Confirm the member utilities' library.** Verify MBRGET, ADDMBR and ZAPMBR locations
   (CTLSRC or elsewhere) on the live system and record them in the dependency inventory.

---

*End of SXM589 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SXM589CL.CLP only (SXM589 folder), plus staged references MBRGET.rpg, ADDMBR.clp, ADDLFMBR.clp, ZAPMBR.clp in 01_SOURCE_FILE\_SUBPROGRAMS and SXM546.RPG (sibling module) for the 99999999 sentinel observation.*
*Document standard: Business View v2 | December 2026*
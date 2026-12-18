# Merge Fixed Pay Tchr Token To Adj
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Merge Fixed
Pay Tchr Token To Adj module (STC888C2CL / STC888C2 -> shared RPG STC888) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

**Staging note (deviation from batch instructions):** the batch instructions mark
STC888C2 as "NOT STAGED" (rule 10.2). Local verification found that the STC888C2 controller
IS staged at 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888C2.CLP. A line-by-line
comparison proves it is the STC888CL base controller with one parameter change: &PYT
VALUE('F') instead of VALUE('C') (&GRP stays 'YMS'). Both controllers call the same shared
RPG STC888, and all three CLPs pass PRGNM='STC888' to the SGM580 access check. This document
is therefore written from the staged CLP plus the shared STC888.RPG evidence; behavioural
statements that cannot be proved from these sources read exactly "Unable to determine from
source code." The shared RPG is the same program documented in full under S407.

This module merges Token Pay payment records for **fixed pay** (PYT='F') into a Teacher
Adjustment batch.

**Screen reference:** SCRN1/SCRN2 of shared display file STC888FM -- same screens as the
S407 variant (screen title 'Merge Tchr Token Payment To Adj B-').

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

STC888C2 is a parameterised variant of the token-to-adjustment merge module. Its controller
STC888C2.CLP performs the standard School User authentication (SGM580, minimum level 1,
program name 'STC888' -- note the program name is NOT 'STC888C2') and then calls the shared
RPG STC888 with the parameters GRP='YMS' and PYT='F' (fixed pay). From that point the
behaviour is identical to the S407 variant except for the pay-type parameter, which the
shared RPG passes through to the merge program STC889 and uses in its group/pay-type
validation branching.

The module:

1. Derives the current payroll process month from the school's Teacher Payroll Processing
   Day (SGMTRD), with next-month rollover.
2. Lets the user pick a Payroll Batch Number (Cmd03, STC544) or create a NEW adjustment
   batch (Cmd09, STC543, adjustment type '5').
3. Validates the batch: exists, status 'N' (NEW), current period, school access, Token Pay
   type.
4. Locates unprocessed token payment records for the process month (STCTPH/STCTPD).
5. On Cmd07 calls STC889 with the user number, process month, target school/year/month,
   batch number, and the parameters WGRP='YMS', WPYT='F'.

| Property | Value |
|---|---|
| Module Name | Merge Fixed Pay Tchr Token To Adj |
| Primary Program | STC888C2 (CLP controller only; shared RPG is STC888) |
| Controller | STC888C2CL (staged member STC888C2.CLP) |
| Shared RPG | STC888 (documented in full under S407) |
| Screen File | STC888FM (shared; SCRN1 entry, SCRN2 confirmation window) |
| Parameters | GRP='YMS', PYT='F' (passed from STC888C2 to the shared RPG) |
| Business Area | Music School Administration -- Teacher Payroll / Adjustment |

---

## 2. How to Access This Module

Accessed from the Teacher Payroll/Adjustment area of the Music School Administration menu.
The exact menu option number was not confirmed from source code. Access requires a registered
School User account with access level 1 or higher, checked under program name 'STC888' (the
same profile as the other two variants).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC888C2-User-Stories.md.

- **US-001:** Secure access to Merge Fixed Pay Tchr Token To Adj
- **US-002:** See the correct payroll process month automatically
- **US-003:** Select an existing batch or create a new adjustment batch
- **US-004:** Merge fixed-pay token payments into the batch only when everything checks out
- **US-005:** Clear error guidance when the merge cannot proceed

---

## 4. Business Rules

### BR-001: School User Authentication Required (Under Shared Program Name)

**Rule:** Only users with a registered School User account can open this module. The
controller calls SGM580 with MINLVL=1 and PRGNM='STC888' -- NOT 'STC888C2'. The access-level
check is therefore identical for all three merge variants; a user authorised for the shared
program can open any of them. Whether the business intends separate access control per
variant cannot be determined from source code.

Source: STC888C2.CLP (&PRGNM VALUE('STC888'), RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK'
GOTO END).

---

### BR-002: Pay-Type Parameter Distinguishes This Variant

**Rule:** STC888C2 differs from the base controller in exactly one value: &PYT='F' (fixed
pay) instead of 'C'. The parameter is passed to the shared RPG as WPYT and forwarded to the
merge program STC889. The shared RPG branches its group/pay-type validation on WGRP/WPYT.

Source: STC888C2.CLP (&PYT VALUE('F')); STC888.RPG entry PLIST (PARM WGRP, WPYT).

---

### BR-003: All Downstream Behaviour Is the Shared STC888 Behaviour

**Rule:** Process-month derivation, batch search (STC544), new-batch creation (STC543, type
'5'), batch validation (exists / status 'N' / current period / SGM527 school access / type
'5'), token record checks (STCTPH/STCTPD), and the Cmd07 dispatch to STC889 are identical to
the S407 variant. Full rule detail: see STC888-Business-Rules-Wiki.md (S407), rules BR-002
through BR-011.

Source: STC888C2.CLP calls the same PGM(STC888) as STC888CL.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Fixed Pay Tchr Token To Adj] --> B{SGM580 School User check, program name STC888, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Call shared RPG STC888 with GRP YMS and PYT F]
    D --> E[Startup: user number, processing day, process month derivation]
    E --> F[SCRN1: merge screen opens with process month shown]
    F --> G{User action on SCRN1}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd03 Search Batch --> I[Open STC544, keep picked batch number] --> F
    G -- Cmd09 Create New Batch --> J[Call STC543 with adjustment type 5, SCRN2 confirmation] --> F
    G -- Enter or Cmd07 --> K[Batch and token validation chain, same as S407]
    K --> L{All checks passed and Cmd07?}
    L -- no --> F
    L -- yes --> M[Call STC889 with group YMS and pay type F] --> F
```

---

## 6. Validation Rules

The validation chain is the shared STC888 chain -- identical to the S407 module. See
STC888-Business-Rules-Wiki.md section 6 (V-001 through V-011) for the full table; the only
variant difference is the WPYT='F' parameter carried through to STC889 and the group/pay-type
branching inside the shared RPG.

---

## 7. Data Entities

Identical to the S407 module (same shared RPG, same files): STCPRH, STCPRD, STCTPH, STCTPD,
MENUPRF, SGMTRD. See STC888-ERD.md (S407).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC888'), called by STC888C2 | Available (SCSRC) |
| STC888 | Shared merge RPG (called with GRP='YMS', PYT='F') | Available (staged) |
| STC544 | Payroll batch search popup (Cmd03, inside STC888) | Available (staged in _SUBPROGRAMS) |
| STC543 | Adjustment batch create (Cmd09, inside STC888) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check (inside STC888) | Available (staged in _SUBPROGRAMS) |
| STC889 | Token-to-adjustment merge (Cmd07, inside STC888) | Not found |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='STC888' (shared across the three variants); silent exit on failure |
| Batch access | SGM527 school access check per batch (inside shared RPG) |
| Batch state guard | Only status 'N' (NEW) batches may be merged |
| Period guard | Batch period must equal the derived process month |
| Write authority | The merge itself happens in STC889 (not staged) |

---

## 10. Error Messages

Identical to the S407 variant (shared RPG message table). See STC888-Business-Rules-Wiki.md
section 10 for the verbatim list (ERR,1 through ERR,11).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Staging discrepancy vs batch instructions | The instructions mark STC888C2 "NOT STAGED", but STC888C2.CLP IS staged locally and was compared line-by-line against STC888CL.CLP. This document relies on that evidence. | BR-001, BR-002 |
| Shared PRGNM quirk | All three variants authenticate under PRGNM='STC888'; per-variant access control does not exist. | BR-001 |
| Merge program missing from staging | STC889 is not staged; the fixed-pay-specific write behaviour driven by WPYT='F' cannot be documented. | BR-003 |
| Token payment file definitions missing | STCTPH/STCTPD definitions are not staged. | BR-003 |
| Whether a separate STC888C2 RPG member exists on the live system | The staged CLP calls PGM(STC888), not a C2-specific program. Whether a live member STC888C2 exists separately cannot be determined from source code. | BR-003 |

---

## 12. Considerations for Modernisation

1. **Separate access control per variant** if the business intends it (currently all three
   share PRGNM='STC888').
2. **Consolidate the three CLP variants** into one parameterised entry point.
3. **Document STC889** -- the fixed-pay merge semantics are entirely inside it.
4. **Align the staging inventory** with the instructions (the "NOT STAGED" marking for the
   C2/C3 CLPs is outdated).

---

*End of STC888C2 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: STC888C2.CLP (verified present in
01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\), shared STC888.RPG, shared STC888FM.DSPF*
*Document standard: Business View v2 | December 2026*
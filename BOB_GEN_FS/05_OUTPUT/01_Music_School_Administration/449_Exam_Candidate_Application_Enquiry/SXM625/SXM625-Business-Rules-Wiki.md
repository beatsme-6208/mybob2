# Exam Candidate Application Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Candidate Application Enquiry module (S449, SXM625CL / SXM625) in plain business
language. It is intended for business stakeholders, system analysts, testers, and
anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module identifies an examination candidate -- either a student (Student Number) or
a non-student / payee (Candidate Number) -- shows the candidate's name, and hands the
candidate over to the application enquiry program SXM624. SXM624 (and the payer search
program SXM524) are NOT staged, so everything that happens inside the application
enquiry itself cannot be documented from the staged sources.

**DDS screen references:** SCRN1 (candidate lookup screen) -- confirmed from local read
of 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\SXM625FM.DSPF.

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

The Exam Candidate Application Enquiry module (screen title "Exam Candidate
Application Enquiry") is the entry point for looking up a candidate's examination
application. The user identifies the candidate by:

- **Candidate Type:** '1' = Student, or another value = Non-Student / Payee. The type
  description is resolved from the business table STTYPE; '?' opens the type-value
  prompt.
- **Candidate Ref#:** the Student Number (for students) or the Payee/Candidate Number
  (for non-students). The screen note reads "(Candidate Ref# = Student# or Payee#)".

The candidate can be positioned three ways:

1. **Direct entry** of the reference number and type, then Enter (the program chains
   the matching master record and shows the name);
2. **Roll keys** (the terminal Roll-up / Roll-down keys) browse the Student Master or the
   Non-Student master record by record, moving the Candidate Ref# forward/backward
   with wrap-around at the ends;
3. **Search programs:** Cmd02 opens the student search (SST501); Cmd03 opens the
   payee search (SXM524, not staged). Picking a candidate fills the reference number.

Once a candidate record is confirmed, pressing Cmd07 (Accept) -- or picking from
either search -- calls the application enquiry program SXM624 with the Candidate Ref#
and Type. SXM624's screens and behaviour are Unable to determine from source code
(program not staged).

| Property | Value |
|---|---|
| Module Name | Exam Candidate Application Enquiry (S449) |
| Primary Program | SXM625 |
| Controller | SXM625CL |
| Screen File | SXM625FM (SCRN1) |
| Primary Database Files | SSTMST (Student Master), SXMCAN (Non-Student / Candidate Master) |
| Related Files | TBLFLD (business table STTYPE), MENUCTL (System Control) |
| Handoff Program | SXM624 (application enquiry; NOT staged) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Candidate Application Enquiry |
| 3 | Select the option; the system runs SXM625CL |
| 4 | SXM625CL checks the School User registration via SGM580 (minimum level 1) |
| 5 | If authorised, SXM625 is called with the internal user number and the lookup screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM625-User-Stories.md.

- **US-001:** Secure access to the candidate lookup
- **US-002:** Identify a candidate by reference number and type (with validation)
- **US-003:** Browse candidates with the Roll keys
- **US-004:** Search for a student or a payee (Cmd02 / Cmd03)
- **US-005:** Accept the candidate and hand over to the application enquiry (Cmd07)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM625' and minimum level 1. If the check fails, the program ends.

Source: SXM625CL.CLP lines 20-23 (RTVUSRPRF, CALL SGM580 'SCH', MINLVL=1,
PRGNM='SXM625', IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Candidate Type Selects the Master File

**Rule:** Candidate Type '1' means Student: the Candidate Ref# is a Student Number
resolved against the Student Master (SSTMST). Any other (non-blank) type means
Non-Student / Payee: the Candidate Ref# is a Candidate Number resolved against the
Non-Student master (SXMCAN). The type description shown on screen comes from the
business table STTYPE (file TBLFLD); an unknown type code simply shows a blank
description.

Source: SXM625.RPG lines 40-49 (TYPCDE KLIST on TBLFLD, FLD1='STTYPE', FLD2=TYPE),
116, 236-257 (TYPE IFEQ '1' -> SSTMST else SXMCAN).

### BR-003: Candidate Type Supports the Prompt Key

**Rule:** Entering '?' in the Candidate Type field opens the STTYPE value prompt
(TBLF03). The picked value becomes the type, and its description is loaded from the
STTYPE table (TBLF04). If the table check says the value is invalid, the error
"Applicant Type must not be blank !" is shown (the same message as the blank-type
error).

Source: SXM625.RPG lines 197-217 (TBLF03 prompt, TBLF04 validation, TBLYN<>'Y' ->
ERR,2, indicator 22).

### BR-004: Enter-Time Validation Sequence

**Rule:** When Enter is pressed (without a command key), the program validates in
order: (1) Candidate Ref# must not be zero/blank -- otherwise "Applicant Ref# cannot
be blank !" (error indicator 21); (2) Candidate Type must not be blank -- otherwise
"Applicant Type must not be blank !" (error indicator 22); (3) the candidate record
must exist in the type's master file -- otherwise "Applicant record not exist, please
check !" (error indicator 21). On success the candidate's name is resolved and shown.

Source: SXM625.RPG lines 168-173 (STUDN=0 -> ERR,1), 175-180 and 229-234 (TYPE blank
-> ERR,2), 236-257 (chain miss -> ERR,3).

### BR-005: Candidate Names Are Assembled by the Shared Name Utility

**Rule:** For students the name is assembled by SST508 from the Student Master's three
name parts (Surname, First/Middle, Other). For non-students the same utility is fed
the Non-Student master's three name parts. The assembled name is displayed next to the
Candidate Ref#.

Source: SXM625.RPG lines 313-333 (RTRNAM: SSFNAM/SSLNAM/SSONAM -> SST508 -> SNAME;
RTRPAY: SXCFNA/SXCLNA/SXCONA -> SST508 -> SNAME).

### BR-006: Roll Keys Browse the Master Files Record by Record

**Rule:** The Roll-up key moves the Candidate Ref# to the next record in the current
master file (Student Master when Type='1', otherwise Non-Student master); the Roll-down
key moves to the previous record, wrapping to the highest key value (*HIVAL) when
before the first record. Each move updates the Candidate Ref# and re-resolves the name.

Source: SXM625.RPG lines 116-166 (indicators 88/89: SETLL/READ forward, SETGT/READPS
backward with MOVEL *HIVAL on SXNUMB/SSNUMB, EXSR RTRNAM/RTRPAY, GOTO START).

### BR-007: Cmd02 Searches Students, Cmd03 Searches Payees

**Rule:** Cmd02 sets the type to '1', clears the reference number, and calls the
student search program SST501; a picked student number fills the Candidate Ref# (a
cancelled search returns to the screen). Cmd03 sets the type to '0' and calls the payer
search program SXM524, which returns the candidate number and three name parts; the
name is assembled by SST508. A cancelled search (zero number) returns to the screen.
SXM524's layout and criteria: Unable to determine from source code (not staged).

Source: SXM625.RPG lines 77-112 (KB: SST501; KC: SXM524 with SURNAM/FIRSTN/OTHERN).

### BR-008: Accept (Cmd07) or a Search Pick Hands the Candidate to SXM624

**Rule:** Pressing Cmd07 (Accept) after a validated candidate -- or picking a
candidate from either search -- jumps to the handoff point: the command field is
cleared and SXM624 is called with the Candidate Ref# and Type. SXM624's behaviour
(the actual application enquiry screens) is Unable to determine from source code
(program not staged).

Source: SXM625.RPG lines 259-269 (NKG -> START; TAG02: blank CMDKEY, CALL SXM624
PARM(STUDN) PARM(TYPE)).

### BR-009: The Handoff Carries Only Two Values; Extra Parameters Are Disabled

**Rule:** The SXM624 call passes only Candidate Ref# and Type. Three additional
parameters (an add-flag, an application type, and a command key) are commented out in
the source, as is an entire follow-up call block to program SXM582 (with a
re-dispatch loop). The commented-out code is therefore inactive; the add-flag logic is
dead in the active path.

Source: SXM625.RPG lines 270-272 (commented PARMs), 278-299 (commented SXM582 call
and CKEY logic); note the CMDKEY 'KA'/'KG' checks after the handoff are unreachable
because CMDKEY is blanked at the handoff point (line 264) and SXM624 receives no
parameter through which to set it.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Application Enquiry] --> B{SGM580 School User check, minimum level 1, program SXM625}
    B -- not authorised --> C[Program ends, return to menu]
    B -- authorised --> D[SXM625 opens lookup screen, type defaults to 1 Student]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 Srch Student --> G[Student search SST501]
    G --> H{Student picked?}
    H -- no --> D
    H -- yes --> K[Fill ref number, resolve name, hand off]
    E -- Cmd03 Srch Payee --> I[Payee search SXM524, not staged]
    I --> J{Payee picked?}
    J -- no --> D
    J -- yes --> K
    E -- Roll keys --> L[Browse Student or Non-Student master record by record] --> D
    E -- Enter --> M{Ref#, type, record exist?}
    M -- ref blank --> N[Error: Applicant Ref# cannot be blank] --> D
    M -- type blank --> O[Error: Applicant Type must not be blank] --> D
    M -- record missing --> P[Error: Applicant record not exist, please check] --> D
    M -- valid --> Q[Show candidate name, redisplay] --> D
    E -- Cmd07 Accept --> R{Candidate validated?}
    R -- no --> D
    R -- yes --> K[Call SXM624 with ref number and type, behaviour not determinable]
    K --> D
```

Narrative:

1. SXM625CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends.
2. The lookup screen opens with Candidate Type defaulting to '1' (Student).
3. The user identifies the candidate by direct entry, Roll-key browsing, or a search
   (Cmd02 students / Cmd03 payees). Enter validates the reference number, the type,
   and the existence of the master record, then shows the candidate name.
4. Cmd07 (Accept) -- or a search pick -- calls SXM624 with the Candidate Ref# and
   Type. SXM624's screens are Unable to determine from source code.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM625' | Program ends, no screen shown |
| V-002 | SCRN1 | Candidate Ref# (Enter) | Must not be zero/blank | "Applicant Ref# cannot be blank !" (indicator 21) |
| V-003 | SCRN1 | Candidate Type (Enter) | Must not be blank | "Applicant Type must not be blank !" (indicator 22) |
| V-004 | SCRN1 | Candidate Type (Enter) | '?' opens STTYPE prompt via TBLF03; picked value validated via TBLF04 | Invalid value: "Applicant Type must not be blank !" (indicator 22) |
| V-005 | SCRN1 | Candidate record (Enter) | Chain SSTMST (type '1') or SXMCAN (other types) on the ref number | "Applicant record not exist, please check !" (indicator 21) |

---

## 7. Data Entities

### Student Master (SSTMST)

**Purpose:** Register of students, keyed by Student Number. For Candidate Type '1'
the Candidate Ref# is the Student Number; the record must exist for validation to
pass. Name parts (three fields) are assembled into the display name by SST508.
Read-only in this module; staged in _SUBPROGRAMS.

### Non-Student / Candidate Master (SXMCAN)

**Purpose:** Register of non-student candidates / payees, keyed by Candidate Number
(SXNUMB). For any other Candidate Type the Candidate Ref# is resolved here. Name
parts (three fields) feed SST508. Read-only in this module; staged in _SUBPROGRAMS.

### Business Table Field File (TBLFLD)

**Purpose:** Generic business-table storage. Table 'STTYPE' holds the Candidate Type
codes and their descriptions (shown beside the type entry) and the active flag used by
TBLF04. Read-only; staged in _SUBPROGRAMS.

### System Control (MENUCTL)

**Purpose:** Screen header text. Read-only; staged in _SUBPROGRAMS.

### Application Enquiry Data (via SXM624) -- NOT STAGED

**Purpose:** The actual examination application records queried after the handoff.
Unable to determine from source code (SXM624 not staged).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by SXM625CL | Available (SCSRC) |
| SST501 | Student search popup (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST508 | Assemble display name from three name parts | Available (staged in _SUBPROGRAMS) |
| SXM524 | Payee search popup (Cmd03) | Not found (not staged) |
| SXM624 | Application enquiry handoff (Cmd07 / search pick) | Not found (not staged) |
| TBLF03 | Business-table value prompt (STTYPE '?') | Available (MMSRC) |
| TBLF04 | Business-table value validation (STTYPE) | Available (MMSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SXM582 | (Commented-out follow-up call; inactive) | Not found (not staged; reference is commented out) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SSTMST | Read (chain + roll browse) | Student master; staged in _SUBPROGRAMS |
| SXMCAN | Read (chain + roll browse) | Non-Student master; staged in _SUBPROGRAMS |
| TBLFLD | Read (chain STTYPE) | Business table; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM625' from SXM625CL |
| Access level | Hardcoded as 1 in SXM625CL; requires a source change to modify |
| Write authority | None -- this module is read-only |
| Handoff | The Candidate Ref# and Type are passed in memory to SXM624; nothing is written here |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each); only three are assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Applicant Ref# cannot be blank !" | Candidate Ref# is zero/blank on Enter | SCRN1 row 19 |
| ERR,2 | "Applicant Type must not be blank !" | Candidate Type blank, or the prompted type fails the STTYPE check | SCRN1 row 19 |
| ERR,3 | "Applicant record not exist, please check !" | No SSTMST/SXMCAN record for the ref number and type | SCRN1 row 19 |

> **Note:** ERR,4 through ERR,15 are declared but never assigned in the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Handoff program not staged | SXM624 carries the actual application enquiry; its screens, files, and logic cannot be documented from staging. | BR-008 |
| Payee search not staged | SXM524 (Cmd03) is not staged; the payee search layout and criteria cannot be documented. | BR-007 |
| Disabled follow-up logic | A call block to SXM582 and three extra SXM624 parameters are commented out; the post-handoff CMDKEY checks are unreachable. The intended "add" behaviour cannot be recovered from the active source. | BR-009 |
| Unused inputs | The controller passes the internal user number (INNUMB), but no active code uses it; the computed current date (CURYMD) is also unused. | -- |
| Type-description error reuse | An invalid prompted type reuses the "must not be blank" message, which can confuse users. | BR-003 |

---

## 12. Considerations for Modernisation

1. **Recover SXM624 and SXM524** before migration; they carry the application enquiry
   and the payee search respectively.
2. **Clarify the handoff contract.** Decide whether the commented-out add-flag /
   SXM582 logic is still required business behaviour or confirmed dead code, and remove
   or restore it deliberately.
3. **Use distinct error messages** for blank type versus invalid type.
4. **Make the access level configurable** instead of hardcoding MINLVL=1 in the
   controller.
5. **Replace shared utilities** (DATE10, DAT507, SST508, TBLF03, TBLF04) with native
   equivalents in a modernised system.

---

*End of SXM625 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\SXM625FM.DSPF*
*Business rules traced to local staged source: SXM625.RPG, SXM625CL.CLP*
*Document standard: Business View v2 | December 2026*

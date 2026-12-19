# Course Income Analysis Inquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Course Income Analysis Inquiry**
module (SCI500CL / SCI500 / SCI500FM), module S524. It is written for business users,
auditors and analysts. All statements are traceable to the staged source files listed in
section 8.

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

Course Income Analysis Inquiry is the entry gate for the course income analysis inquiry
function. The staged entry point (SCI500CL) does two jobs before handing control to the
real inquiry program (SCI501, not staged):

1. It runs the access validation (SCI500): the signed-on IBM i user ID is looked up in
   the menu preference file (MENUPRF) to obtain the user's registered school user
   number, and that number is checked against the school control file (SCICTL). A user
   who is not registered, or whose school user number is not active in the school
   control file, sees a single error screen ("Sorry, You are not a registered school
   user." / "Sorry, You are not a registered user.") and can only press Cmd 01 to end.
2. It prepares a private inquiry workfile: the physical file SCIINQ is allocated
   exclusively, one member at a time from a fixed pool of ten members (SCIA0001 to
   SCIA0010). If all ten are in use by other users, a new member name is generated
   (MBRGET) and created on the fly (ALCMBR) together with seven alias members
   (SCIINQL1 to SCIINQL7). The workfile and its aliases are overridden for the session,
   SCI501 is called with the school user number, and afterwards the override is removed
   and the workfile is cleared (fixed member) or zapped (dynamic member).

The CLP header comment says "This CL calls SOE072 to check for users access limit" --
but no SOE072 call exists anywhere in the staged source. The actual access validation is
the MENUPRF / SCICTL check inside SCI500 (see BR-011).

Source: SCI500CL.CLP header lines 5-8, lines 46-170; SCI500.RPG lines 11-65.

## 2. How to Access This Module

- From the calling school administration menu, via the CL controller SCI500CL. The CLP
  makes no auth program call (no SGM580 or GETUSR); instead the RPG program SCI500
  enforces a registered-user check (MENUPRF + SCICTL), on top of the calling menu and
  IBM i object authority (see section 9).
- Registered users are taken directly into the inquiry program SCI501 (not staged); the
  staged programs of this module only cover the gate and the workfile preparation.
- Rejected users see the error screen "SCI500" with the message "Course Income Inquiry
  Access Validation" and a "Cmd 01 = End" hint; any other key simply redisplays.

Source: SCI500CL.CLP lines 46-53; SCI500.RPG lines 34-62; SCI500FM.DSPF lines 7-32.

## 3. User Stories

- US-001: Be validated as a registered school user
- US-002: Get a private inquiry workfile without waiting
- US-003: Be passed to the inquiry program with my school user number
- US-004: Have my workfile cleaned up on exit

See `SCI500-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Access requires a registered school user number
The signed-on IBM i user ID is chained to MENUPRF (menu preference file). If the user ID
is not found, or the registered school user number (MENUSR) on the found record is zero,
the user is treated as "not a registered school user" (indicator 99).
Source: SCI500.RPG lines 34-38.

### BR-002: The school user number must be active in the school control file
For a user with a non-zero school user number, that number is chained to SCICTL
(school control file). If it is not found (indicator 98), the user is treated as "not a
registered user".
Source: SCI500.RPG lines 44-46.

### BR-003: Rejected users see a single error screen with only "Cmd 01 = End"
On either rejection, the screen shows the header "Course Income Inquiry Access
Validation" and, on the error line, "Sorry, You are not a registered school user."
(indicator 99) or "Sorry, You are not a registered user." (indicator 98). The loop
redisplays until Cmd 01 is pressed; Cmd 01 sets the cancel code '1' and ends the program.
No other command key is defined.
Source: SCI500.RPG lines 49-65, TTL lines 67-70; SCI500FM.DSPF lines 23-26, 28.

### BR-004: The school user number is resolved and returned to the controller
On a successful chain, the MENUSR field of the user's MENUPRF record is copied to the
returned school user number parameter (USER / &USRSLS in the CLP); this value is the
single parameter later passed to the inquiry program SCI501.
Source: SCI500.RPG lines 36, 51-52 (CLP).

### BR-005: Users with several sales person IDs are flagged "multi"
After the first MENUPRF record is chained, the next record for the same user ID is read
(sequential-in-key read). If a second record exists, the MULTI flag is set to 'Y'
("to indicate a user with several sales person user id"). The flag is returned to the
CLP, which holds it in &MULTI; the staged CLP does not use &MULTI afterwards (it is not
passed to SCI501).
Source: SCI500.RPG lines 25, 40-42, 23; SCI500CL.CLP lines 20, 51-53, 153.

### BR-006: The job message queue is switched to break delivery
At start-up the CLP retrieves the signed-on user and job name (RTVJOBA) and sets the
job's message queue delivery to *BREAK, so that any unmonitored message from the
inquiry processing will hold the job at the message.
Source: SCI500CL.CLP lines 46-48.

### BR-007: The workfile is allocated from a fixed pool of ten members
The CLP attempts to allocate members SCIA0001 through SCIA0010 of the physical file
SCIINQ, one at a time, with exclusive read (ALCOBJ *EXCLRD, no waiting). On CPF1002
(member in use / unavailable) it tries the next member. The first member that can be
allocated is used, and the fixed-member flag (&ISFIX) is set to 'Y'.
Source: SCI500CL.CLP lines 57-118.

### BR-008: If all ten members are busy, a dynamic member is created
If none of the ten members can be allocated, the CLP generates a new member name
(MBRGET), creates/allocates it on SCIINQ (ALCMBR -- not staged), and builds seven alias
members SCIINQL1 to SCIINQL7 that point at it (ADDLFMBR, one per alias). The
fixed-member flag is then 'N', so cleanup zaps instead of clears.
Source: SCI500CL.CLP lines 120-137.

### BR-009: The workfile and its aliases are overridden for the session
At the START label the CLP overrides SCIINQ and SCIINQL1 to SCIINQL7 to the allocated
member. A CLP comment states the workfile exists "to allow ranking". The SCHDET file is
also overridden with SHARE(*YES) before the allocation (the 21 Mar 2014 amendment by
TAYLH recompiled the CLP "due to add field to SCHDET").
Source: SCI500CL.CLP lines 55, 140-148, header lines 10-12.

### BR-010: The inquiry program is called with the school user number only
The CLP calls SCI501 with the resolved school user number (&USRSLS) as its only
parameter. Per the CLP comment, "Control of which program to call will be done in RPG
program SCI501" -- i.e. SCI501 is the dispatcher into the actual inquiry screens.
SCI501 is not staged.
Source: SCI500CL.CLP lines 151-153.

### BR-011: The header comment about SOE072 does not match the code
The CLP header comment says "This CL calls SOE072 to check for users access limit", but
no SOE072 call exists in the staged source; the access check is the MENUPRF / SCICTL
validation inside SCI500 (BR-001 to BR-003). SOE072 is not staged and is "Unable to
determine from source code." The three declared CLP variables &LEVEL, &NAME and &VALUSR
are also unused in the staged code.
Source: SCI500CL.CLP lines 5-8, 14, 15, 21 (no SOE072 call in lines 13-170).

### BR-012: The workfile is always cleaned up on exit
After SCI501 returns, all file overrides are removed (DLTOVR FILE(*ALL)). For a fixed
member the member is cleared (CLRPFM) and the exclusive allocation released (DLCOBJ);
for a dynamic member all eight members (SCIINQL1 to SCIINQL7 plus SCIINQ/&MBRINQ) are
zapped (ZAPMBR). The cleanup runs on the normal return path.
Source: SCI500CL.CLP lines 155-169.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SCI500CL] --> B[RTVJOBA user and job, set message queue to break]
    B --> C[CALL SCI500 with user ID, school user no, multi flag, cmd key]
    C --> D[Chain MENUPRF by user ID]
    D -- not found or school user no zero --> E[Error screen: not a registered school user]
    D -- found --> F[Chain SCICTL by school user no]
    F -- not found --> G[Error screen: not a registered user]
    F -- found --> H[Second MENUPRF record read: set multi flag if present]
    H --> I[Return to CLP with school user no and multi flag]
    E --> J[Loop: Cmd 01 = End only]
    G --> J
    J --> K[CANCOD 1, CLP ends]
    I --> L[OVRDBF SCHDET share yes]
    L --> M[Try ALCOBJ SCIA0001 to SCIA0010 exclusive, one by one]
    M -- first free --> N[Fixed member chosen, ISFIX = Y]
    M -- all ten busy --> O[MBRGET new name, ALCMBR create, ADDLFMBR aliases L1 to L7, ISFIX = N]
    N --> P[OVRDBF SCIINQ plus aliases to the chosen member]
    O --> P
    P --> Q[CALL SCI501 with school user no - not staged]
    Q --> R[DLTOVR all overrides]
    R -- fixed member --> S[CLRPFM member, release allocation]
    R -- dynamic member --> T[ZAPMBR L1 to L7 plus SCIINQ member]
    S --> U[ENDPGM]
    T --> U
```

## 6. Validation Rules

| Input | Rule | Outcome |
|---|---|---|
| Signed-on user ID | Must exist in MENUPRF | else "not a registered school user" screen |
| Registered school user number (MENUSR) | Must not be zero | else "not a registered school user" screen |
| School user number | Must exist in SCICTL | else "not a registered user" screen |
| Inquiry workfile member | One of SCIA0001-SCIA0010 allocatable exclusive, else a dynamic member is created | always resolved; no user prompt |

There is no user data entry in the staged programs; the only key is Cmd 01 on the error
screen.

## 7. Data Entities

- **Menu Preference** (MENUPRF) -- signed-on user ID to registered school user number
  mapping; read here (chain + one sequential read).
- **School Control** (SCICTL) -- the registered/active school user numbers; read here
  (chain). Physical file not staged.
- **Course Income Inquiry Workfile** (SCIINQ) plus alias members SCIINQL1 to SCIINQL7 --
  the per-user private workfile created/cleared on every entry; physical definition not
  staged.
- **School Detail** (SCHDET) -- overridden with SHARE(*YES) for the inquiry program; not
  staged.
- **Menu Control** (MENUCTL) -- screen header text. Read-only here.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SCI500 | Access validation + workfile handover params (called by the CLP) | Staged (this module) |
| SCI501 | Inquiry dispatcher ("control of which program to call" per CLP comment) | Not found |
| DATE10 | System date with century (header) | Available (CTLSRC) |
| MBRGET | Generate next workfile member name | Available (_SUBPROGRAMS) |
| ALCMBR | Create/allocate the dynamic workfile member | Not found |
| ADDLFMBR | Create the SCIINQL1-L7 alias members | Available (_SUBPROGRAMS) |
| ZAPMBR | Zap the dynamic members on cleanup | Available (_SUBPROGRAMS) |
| SOE072 | Referenced in the CLP header comment only -- no call in the code | Not found (comment discrepancy) |

### Database Files Used

| File | Access |
|---|---|
| MENUPRF | Read (chain + one next-read) |
| SCICTL | Read (chain) |
| SCIINQ (members SCIA0001-SCIA0010 or dynamic) | Allocate/clear/zap in the CLP; overridden for SCI501 |
| SCIINQL1 to SCIINQL7 | Alias members: create, override, zap in the CLP |
| SCHDET | Override with SHARE(*YES) only |
| MENUCTL | Read (error screen header) |

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | No auth program call (no SGM580 / GETUSR) in the staged entry point; instead an in-program registered-user check: MENUPRF chain (user exists and school user number non-zero) then SCICTL chain (school user number active). On top of that, the calling menu and IBM i object authority apply |
| Rejected user experience | Single error screen; Cmd 01 = End is the only exit |
| Workfile privacy | Exclusive allocation (ALCOBJ *EXCLRD) of one of ten fixed members, or a freshly created member; cleared or zapped on exit |
| Message handling | Job message queue set to *BREAK so unmonitored messages hold the job |

## 10. Error Messages

All messages are stored in a compile-time array (TTL, 3 elements, 60 characters each) in
SCI500.RPG.

| No. | Message (verbatim) | Trigger |
|---|---|---|
| 1 | Course Income Inquiry Access Validation | Screen header (always shown on the error screen) |
| 2 | Sorry, You are not a registered school user. | User ID not in MENUPRF, or school user number zero |
| 3 | Sorry, You are not a registered user. | School user number not found in SCICTL |

## 11. Known Gaps and Business Risks

- **SCI501 (the inquiry dispatcher) is not staged** -- the actual course income inquiry
  screens, the "control of which program to call" logic, and what the workfile members
  contain are "Unable to determine from source code."
- **SCICTL, SCIINQ, SCIINQL1-L7, SCHDET and ALCMBR are not staged** -- only their
  call/usage patterns are known.
- **The SOE072 comment is stale**: the header advertises a call that does not exist in
  the code (BR-011); if SOE072 once enforced a user access limit, that limit is no
  longer visible in the staged source.
- **&MULTI is resolved but not used** by the staged CLP (not passed to SCI501); whether
  the multi-user flag matters downstream is in the un-staged SCI501.
- **The workfile pool is fixed at ten** simultaneous users per library before dynamic
  members start being created; a failure in ALCMBR / ADDLFMBR on that path is not
  monitored in the staged code (the *BREAK message queue would hold the job at the
  message).
- **Cleanup runs on the normal return path only**; if SCI501 is aborted at a break
  message the CLRPFM / ZAPMBR cleanup may not run, leaving the member allocated or
  dirty. The next user is given a different member, so the dirty/allocated member
  persists in the pool until it is allocated again and cleared at that session's
  cleanup.

## 12. Considerations for Modernisation

- Replace the ten-member ALCOBJ pool with a system temporary table (one per job), which
  removes the fixed-pool limit, the ALCMBR / ADDLFMBR / ZAPMBR machinery, and the
  cleanup-ordering risk.
- Remove the stale SOE072 comment (or restore the intended access-limit check) and the
  three unused CLP variables.
- Decide whether &MULTI should be passed to SCI501 as the RPG comment implies it is
  meaningful for "several sales person user id" users.
- Consolidate the access validation (MENUPRF + SCICTL) into a single shared gate
  program instead of a per-entry-point RPG.

---
*End of SCI500 Business Rules Wiki (Business View v2.0)*
*Document generated from staged sources: 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\ (SCI500.RPG, SCI500CL.CLP, SCI500FM.DSPF)*
*Document standard: Business View v2 | December 2026*

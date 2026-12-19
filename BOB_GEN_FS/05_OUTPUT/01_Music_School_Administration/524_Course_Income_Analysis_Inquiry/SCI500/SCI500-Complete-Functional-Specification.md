# SCI500 -- Course Income Analysis Inquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S524.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12.5 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

Course Income Analysis Inquiry (module S524, programs SCI500CL / SCI500 / SCI500FM) is
the entry gate and workfile preparer for the course income analysis inquiry function.
The staged entry point (SCI500CL) validates the signed-on user against the menu
preference file (MENUPRF) and the school control file (SCICTL) via the RPG program
SCI500; rejected users see a single error screen with "Cmd 01 = End". For accepted users
the CLP obtains a private inquiry workfile: it exclusively allocates one member at a
time from a fixed pool of ten SCIINQ members (SCIA0001 to SCIA0010); if all ten are
busy it generates a new member (MBRGET), creates it (ALCMBR) with seven alias members
(SCIINQL1 to SCIINQL7 via ADDLFMBR), overrides the workfile and aliases for the session,
calls the inquiry dispatcher SCI501 (not staged) with the resolved school user number,
and finally removes all overrides and clears (fixed member) or zaps (dynamic member)
the workfile.

The CLP header comment says "This CL calls SOE072 to check for users access limit", but
no SOE072 call exists in the staged source; the actual validation is the MENUPRF /
SCICTL check inside SCI500. The real inquiry screens live in the un-staged SCI501:
"Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\SCI500.RPG | 70 | Access validation (MENUPRF + SCICTL), multi-user flag, error screen |
| 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\SCI500CL.CLP | 170 | CL controller: message queue, workfile allocation, SCI501 call, cleanup |
| 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\SCI500FM.DSPF | 32 | Screen SCI500FM (single record SCRN1 -- the error screen) |

### 1.2 Scope

In scope: the RPG access validation and its error screen, the CLP session setup (RTVJOBA,
CHGMSGQ), the workfile allocation ladder (fixed pool then dynamic member), the override
set-up, the SCI501 call contract, and the cleanup. Out of scope: SCI501 and everything
behind it (not staged), SCICTL / SCIINQ / SCHDET physical definitions (not staged),
ALCMBR internals (not staged), MBRGET / ADDLFMBR / ZAPMBR / DATE10 internals (available
utilities).

## 2. Program Overview

### 2.1 SCI500CL.CLP (CL controller -- the staged entry point)

- Variables: &LEVEL ('A', unused), &NAME (CHAR 30, unused), &USRSLS (DEC 5 0),
  &USR400 (CHAR 10), &JOB (CHAR 10), &CMDKEY (CHAR 1), &MULTI (CHAR 1), &VALUSR
  (CHAR 1, unused), &MBRINQ (CHAR 8), &MBRINQ01 to &MBRINQ10 ('SCIA0001' to
  'SCIA0010'), &ISFIX ('N').
- Start-up: RTVJOBA USER -> &USR400; RTVJOBA JOB -> &JOB; CHGMSGQ MSGQ(&JOB)
  DLVRY(*BREAK).
- Gate: CALL PGM(SCI500) PARM(&USR400 &USRSLS &MULTI &CMDKEY); if &CMDKEY = '1' ->
  ENDPGM (rejected user).
- Workfile: OVRDBF SCHDET SHARE(*YES); then the ALCOBJ ladder: ALCOBJ
  OBJ((SCIINQ *FILE *EXCLRD &MBRINQnn)) WAIT(0) with MONMSG CPF1002 -> next label, for
  SCIA0001 to SCIA0010; first success sets &ISFIX='Y', &MBRINQ to that member, GOTO
  START. If all ten fail: NXTMBR label -- CALL MBRGET PARM(&MBRINQ); CALL ALCMBR
  PARM('SCIINQ' &MBRINQ); OVRDBF SCIINQ MBR; then seven times: CALL ADDLFMBR
  PARM('SCIINQLn' 'SCIINQ' &MBRINQ) + OVRDBF SCIINQLn MBR; &ISFIX='N'.
- Session: START label -- OVRDBF SCIINQ and SCIINQL1 to SCIINQL7 to MBR(&MBRINQ)
  (comment: "workfile to allow ranking"); CALL PGM(SCI501) PARM(&USRSLS) (comment:
  "Control of which program to call will be done in RPG program SCI501").
- Cleanup: DLTOVR FILE(*ALL); if &ISFIX='Y' -> CLRPFM FILE(SCIINQ) MBR + DLCOBJ
  *EXCLRD; else -> ZAPMBR SCIINQL1 to SCIINQL7 + SCIINQ MBR(&MBRINQ).
- No auth program call exists in the CLP.

### 2.2 SCI500.RPG (access validation, OPM)

- F-spec: MENUPRF (IF K, read); SCICTL (IF K, read); SCI500FM (workstation); MENUCTL
  (IF UC). TTL message subfile (3 x 60 chars).
- PLIST (4 params): USRNBR (10A, the IBM i user ID), USER (numeric 5 0, returned school
  user number), MULTI (1A, returned 'Y' flag), CANCOD (1A, returned cancel code).
- Start-up: initialise USER / MULTI / CANCOD blank; CALL DATE10 (SCDATE header date);
  CHAIN MENUPRF on USRNBR (indicator 99 on miss).
- Validation: on a hit, Z-ADD MENUSR into USER; USER = 0 -> indicator 99; else READE
  MENUPRF (next record for the same key; if found, indicator 97 off -> MULTI='Y');
  else CHAIN SCICTL on USER (indicator 98 on miss).
- Error screen (99 or 98): OPEN / CHAIN / CLOSE MENUCTL (indicator 96); MOVEL TTL,1
  into HEADER; indicator 99 -> TTL,2 into ERROR, else 98 -> TTL,3; loop EXFMT SCRN1;
  NKA redisplays; KA (Cmd 01) -> MOVE '1' CANCOD; exit -> SETON LR / RETRN.

### 2.3 SCI500FM.DSPF (screen, 24 x 80, MSGLOC(24), PRINT)

- SCRN1: CF01, KEEP, BLINK. Title 'SCI500' (row 1); centred system name (CTLCTR,
  MENUCTL) row 1; 'Date:' + SCDATE (8-digit dd/mm/yyyy display) row 1; 'Time:' + TIME
  row 2.
- HEADER (40A, row 2, underlined); ERROR (60A, row 13, highlight); CTLSCR (78A, row 22,
  from the MENUCTL chain); 'Cmd 01 = End' (row 23).
- This is the only screen of the staged programs, and it is only shown to rejected
  users.

## 3. Functional Specification

### 3.1 Session setup (CLP)

The signed-on user ID and job name are retrieved (RTVJOBA) and the job message queue is
switched to *BREAK delivery, so unmonitored messages during the inquiry hold the job.

### 3.2 Access validation (SCI500)

- The user ID is chained to MENUPRF. Miss, or MENUSR zero -> "not a registered school
  user" (99).
- Otherwise the school user number (MENUSR) is chained to SCICTL. Miss -> "not a
  registered user" (98).
- A second MENUPRF record for the same user ID (READE after the chain) sets MULTI='Y'
  (a user with several sales person user IDs).
- Rejection: the error screen (header TTL,1; message TTL,2 or TTL,3) loops until Cmd 01;
  Cmd 01 returns CANCOD='1' and the CLP ends.
- Acceptance: the CLP continues with &USRSLS = the school user number.

### 3.3 Workfile allocation (CLP)

SCHDET is overridden with SHARE(*YES). Then members SCIA0001 to SCIA0010 of SCIINQ are
tried one at a time with ALCOBJ *EXCLRD WAIT(0); CPF1002 (member in use / unavailable)
moves to the next. First success -> fixed member (&ISFIX='Y'). All ten failing ->
dynamic path: MBRGET generates a member name, ALCMBR creates/allocates it, and
ADDLFMBR + OVRDBF build and override the seven aliases SCIINQL1 to SCIINQL7
(&ISFIX='N'). At START the CLP re-overrides SCIINQ and all seven aliases to the chosen
member (the workfile "to allow ranking").

### 3.4 Inquiry call and cleanup (CLP)

SCI501 is called with the school user number as its only parameter; per the comment,
SCI501 itself controls which downstream program runs (SCI501 not staged). On return,
all overrides are removed (DLTOVR *ALL); fixed members are cleared (CLRPFM) and their
allocation released (DLCOBJ); dynamic members are zapped (ZAPMBR, all eight members).

## 4. Logical Application Structure

```
SCI500CL (staged entry point, CL controller)
|-- RTVJOBA user/job, CHGMSGQ DLVRY(*BREAK)
|-- CALL SCI500 (access validation)
|   |-- MENUPRF (chain by user ID + READE for multi flag)
|   |-- SCICTL (chain by school user no)
|   |-- MENUCTL + DATE10 (error screen header)
|   +-- rejected: error screen, Cmd 01 -> CANCOD '1' -> ENDPGM
|-- OVRDBF SCHDET SHARE(*YES)
|-- workfile allocation
|   |-- ALCOBJ SCIINQ SCIA0001..SCIA0010 (ladder, first free wins)
|   +-- else MBRGET + ALCMBR + ADDLFMBR SCIINQL1..L7 (dynamic member)
|-- START: OVRDBF SCIINQ + SCIINQL1..L7
|-- CALL SCI501 PARM(school user no) - not staged
|-- DLTOVR *ALL
+-- cleanup: CLRPFM+DLCOBJ (fixed) or ZAPMBR x8 (dynamic) -> ENDPGM
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the module from the calling menu. The CLP captures the user and job
names, sets the job message queue to *BREAK, and calls the validation program. The
validation program resolves the user's registered school user number from MENUPRF and
checks it against SCICTL; a user who fails either check is shown the error screen and
can only end (Cmd 01). An accepted user's school user number is returned to the CLP,
which overrides SCHDET with sharing, then walks the ten-member workfile ladder until it
holds an exclusive allocation of a free SCIINQ member -- or, if the pool is exhausted,
creates a new member with seven aliases. The workfile and aliases are overridden to that
member and SCI501 is called with the school user number; everything the user actually
sees during the inquiry is produced by SCI501 (not staged). When SCI501 returns, the
CLP removes all overrides and either clears the fixed member or zaps the dynamic one.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

### 6.1 Access validation ladder (SCI500)

1. CHAIN MENUPRF (user ID): miss -> 99.
2. MENUSR = 0 -> 99.
3. READE MENUPRF (same key): second record present -> MULTI='Y'.
4. CHAIN SCICTL (school user number): miss -> 98.
5. 99 or 98 -> error screen (TTL,2 for 99, TTL,3 for 98); Cmd 01 -> CANCOD '1'.
6. Otherwise normal return with USER (school user number) and MULTI.

### 6.2 Workfile allocation ladder (CLP)

ALCOBJ *EXCLRD WAIT(0) on SCIA0001; CPF1002 -> SCIA0002; ... CPF1002 -> SCIA0010;
CPF1002 -> dynamic path. Each rung sets &ISFIX='Y' and &MBRINQ on success. Dynamic path:
MBRGET (new name) -> ALCMBR -> OVRDBF SCIINQ -> 7 x (ADDLFMBR + OVRDBF SCIINQLn);
&ISFIX='N'. Unmonitored messages from ALCMBR / ADDLFMBR are not caught -- the *BREAK
queue holds the job at the message.

### 6.3 Cleanup choice

&ISFIX='Y' -> CLRPFM + DLCOBJ (member survives in the pool, emptied). &ISFIX='N' ->
ZAPMBR on SCIINQL1 to SCIINQL7 and SCIINQ/&MBRINQ (member destroyed). DLTOVR *ALL runs
in both cases before the choice.

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| CLP start | RTVJOBA + CHGMSGQ | validation call |
| Validation | user not registered (99) or not in SCICTL (98) | error screen loop |
| Error screen | any key other than Cmd 01 | error screen (redisplays) |
| Error screen | Cmd 01 | CLP ENDPGM (CANCOD '1') |
| Validation | registered + active user | workfile allocation |
| Allocation | first free fixed member | overrides + SCI501 (ISFIX 'Y') |
| Allocation | all ten busy | dynamic member created + overrides + SCI501 (ISFIX 'N') |
| SCI501 running | return to CLP | cleanup + ENDPGM |

## 8. Business Rules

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
redisplays until Cmd 01 is pressed; Cmd 01 sets the cancel code '1' and ends the
program. No other command key is defined.
Source: SCI500.RPG lines 49-65, TTL lines 67-70; SCI500FM.DSPF lines 23-26, 28.

### BR-004: The school user number is resolved and returned to the controller
On a successful chain, the MENUSR field of the user's MENUPRF record is copied to the
returned school user number parameter (USER / &USRSLS in the CLP); this value is the
single parameter later passed to the inquiry program SCI501.
Source: SCI500.RPG line 36; SCI500CL.CLP lines 51-53, 153.

### BR-005: Users with several sales person IDs are flagged "multi"
After the first MENUPRF record is chained, the next record for the same user ID is read
(sequential-in-key read, READE). If a second record exists, the MULTI flag is set to
'Y' ("to indicate a user with several sales person user id"). The flag is returned to
the CLP, which holds it in &MULTI; the staged CLP does not use &MULTI afterwards (it is
not passed to SCI501).
Source: SCI500.RPG lines 23, 25, 40-42; SCI500CL.CLP lines 20, 51-53, 153.

### BR-006: The job message queue is switched to break delivery
At start-up the CLP retrieves the signed-on user and job name (RTVJOBA) and sets the
job's message queue delivery to *BREAK, so that any unmonitored message from the
inquiry processing holds the job at the message.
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

### BR-012: The workfile is always cleaned up on the normal return path
After SCI501 returns, all file overrides are removed (DLTOVR FILE(*ALL)). For a fixed
member the member is cleared (CLRPFM) and the exclusive allocation released (DLCOBJ);
for a dynamic member all eight members (SCIINQL1 to SCIINQL7 plus SCIINQ/&MBRINQ) are
zapped (ZAPMBR). If SCI501 is aborted at a break message the cleanup may not run.
Source: SCI500CL.CLP lines 155-169.

## 9. User Stories

### US-001 | Be validated as a registered school user

**As a** system security officer
**I want** the course income inquiry to admit only users with a registered school user
number
**So that** sales/school data is visible only to registered school users

Acceptance Criteria:
- The signed-on IBM i user ID is chained to the menu preference file (MENUPRF). If the
  user ID is not found, or the registered school user number on the record is zero, the
  user gets the error screen with "Sorry, You are not a registered school user."
- A found, non-zero school user number is then chained to the school control file
  (SCICTL); if it is not found, the user gets "Sorry, You are not a registered user."
- No SGM580 / GETUSR auth program call exists in the staged entry point; on top of this
  in-program check, access is also bounded by the calling menu and IBM i object
  authority.
- The CLP header comment mentions SOE072, but no such call exists in the staged code
  (stale comment).

Source: SCI500.RPG lines 34-46, 49-65, TTL lines 67-70; SCI500CL.CLP lines 5-8, 46-53.

### US-002 | End the session when I am rejected

**As a** user who is not registered
**I want** a clear message and a simple way out
**So that** I understand why I cannot proceed

Acceptance Criteria:
- The error screen shows the header "Course Income Inquiry Access Validation" and the
  applicable "Sorry, ..." message on the error line, with the system date/time and the
  "Cmd 01 = End" hint.
- Pressing any key other than Cmd 01 redisplays the same screen.
- Cmd 01 sets the cancel code '1'; the controller ends the program with no workfile
  allocation and no further processing.

Source: SCI500.RPG lines 49-65; SCI500FM.DSPF lines 7-32; SCI500CL.CLP lines 51-53.

### US-003 | Get a private inquiry workfile without waiting

**As a** school sales user
**I want** my own private copy of the inquiry workfile every time I enter
**So that** my inquiry results cannot interfere with other users'

Acceptance Criteria:
- The controller tries ten fixed workfile members (SCIA0001 to SCIA0010 of SCIINQ) one
  at a time with exclusive allocation; the first free member is mine.
- If all ten are busy, a new member name is generated (MBRGET), the member created
  (ALCMBR), and seven alias members (SCIINQL1 to SCIINQL7) are built on it.
- The school detail file (SCHDET) is opened with sharing allowed for the session.
- I never see a "workfile busy" prompt; the allocation is fully automatic.

Source: SCI500CL.CLP lines 55-148.

### US-004 | Be passed to the inquiry program with my school user number

**As a** school sales user
**I want** the inquiry program to know exactly which school user number to work for
**So that** the inquiry returns my data

Acceptance Criteria:
- My registered school user number (MENUSR from MENUPRF) is resolved by the validation
  program and passed to the inquiry dispatcher (SCI501) as its single parameter.
- If my MENUPRF record has a second entry (several sales person user IDs), a "multi"
  flag is set to 'Y'; the staged controller holds the flag but does not pass it to
  SCI501 (its effect, if any, is in the un-staged SCI501).
- Per the controller comment, "Control of which program to call will be done in RPG
  program SCI501"; SCI501 and everything behind it are not staged ("Unable to determine
  from source code.").

Source: SCI500.RPG lines 36, 40-42; SCI500CL.CLP lines 20, 51-53, 151-153.

### US-005 | Have my workfile cleaned up on exit

**As a** system administrator
**I want** every inquiry session to leave the workfile pool clean
**So that** the next user always starts from an empty workfile

Acceptance Criteria:
- After the inquiry dispatcher returns, all file overrides are removed (DLTOVR FILE
  (*ALL)).
- For a fixed-pool member: the member is cleared (CLRPFM) and the exclusive allocation
  is released (DLCOBJ).
- For a dynamically created member: all eight members (SCIINQL1 to SCIINQL7 plus the
  SCIINQ member) are zapped (ZAPMBR).
- The job's message queue is set to *BREAK at start-up, so unmonitored messages during
  the inquiry hold the job for inspection rather than failing silently.

Source: SCI500CL.CLP lines 46-48, 155-169.

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Menu Preference | MENUPRF | User ID | Read: signed-on user ID -> registered school user number (MENUSR); a second record flags a multi-ID user |
| School Control | SCICTL | School user number | Read: the school user number must be registered/active |
| Course Income Inquiry Workfile | SCIINQ (members SCIA0001-SCIA0010 or a dynamic member) | -- (workfile) | Allocate/clear/zap in the CLP; overridden (with aliases SCIINQL1 to SCIINQL7) for the inquiry program |
| School Detail | SCHDET | -- | Override only, SHARE(*YES), for the inquiry program |
| Menu Control | MENUCTL | -- | Read: error screen header text |

Note: SCIINQL1 to SCIINQL7 are not separate physical files -- they are alias file
members added at run time (ADDLFMBR) that point at the session's chosen SCIINQ member.

The staged programs of this module write nothing to a persistent file: SCIINQ's members
are cleared or zapped on exit, and all inquiry data handling is done by the un-staged
SCI501 behind the overrides.

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MENU_PREFERENCE {
        string UserId PK
        string SchoolUserNo
    }
    SCHOOL_CONTROL {
        string SchoolUserNo PK
    }
    COURSE_INCOME_INQUIRY_WORKFILE {
        string MemberName
    }
    SCHOOL_DETAIL {
        string DetailRecord
    }
    SCHOOL_USER_SESSION {
        string UserId
        string SchoolUserNo
        string WorkfileMember
    }
    MENU_PREFERENCE }o--|| SCHOOL_CONTROL : "school user no must be registered"
    SCHOOL_USER_SESSION }o--|| COURSE_INCOME_INQUIRY_WORKFILE : "gets one private member"
    SCHOOL_USER_SESSION }o--o{ SCHOOL_DETAIL : "inquiry reads with share yes"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID (key) | char | Signed-on IBM i user profile (passed from the CLP via RTVJOBA) |
| MENUSR | numeric(5,0) | Registered school user number; zero or missing means "not a registered school user" |

Chained on the user ID at start-up; one further next-read detects a second record for
the same user (multi sales person ID flag). Available in CTLSRC.

#### 9A.3.2 School Control (SCICTL)

| Field | Type | Business meaning |
|---|---|---|
| School user number (key) | numeric(5,0) | The registered/active school user numbers; a miss means "not a registered user" |

Read-only here (chain). Physical definition not staged.

#### 9A.3.3 Course Income Inquiry Workfile (SCIINQ + SCIINQL1 to SCIINQL7)

| Field | Type | Business meaning |
|---|---|---|
| (unresolved) | Unable to determine from source code. | The workfile layout is not staged; it is a per-user scratch file ("workfile to allow ranking" per CLP comment) populated and read by the un-staged SCI501 |

Members: a fixed pool SCIA0001 to SCIA0010 (allocated exclusive, cleared on exit) or a
dynamically named member (created via ALCMBR, zapped on exit). Seven alias file members
(SCIINQL1 to SCIINQL7) are added at run time for the same member and overridden
together with SCIINQ.

#### 9A.3.4 School Detail (SCHDET)

| Field | Type | Business meaning |
|---|---|---|
| (unresolved) | Unable to determine from source code. | Not staged; only overridden with SHARE(*YES) for the inquiry program. The 21 Mar 2014 amendment (TAYLH) recompiled the CLP "due to add field to SCHDET", confirming the file carries detail fields consumed downstream |

#### 9A.3.5 Menu Control (MENUCTL)

Standard menu-control record (chained once when the error screen is shown, then closed);
provides the screen header text (CTLSCR field).

### 9A.4 Relationship Descriptions

- One **Menu Preference** record (per user ID, possibly two for multi-ID users) maps to
  exactly one **School Control** record; both must resolve for access to be granted.
- Each inquiry session ("school user session") is given exactly one **Course Income
  Inquiry Workfile** member, privately and exclusively.
- The inquiry session reads **School Detail** with sharing allowed (the 2014 amendment
  made this explicit with SHARE(*YES)).
- All relationships are application-enforced only; no database-level constraints exist
  in the staged source.

### 9A.5 Key Design Notes

- The staged programs are a gate plus a session-private scratch space: no persistent
  data is maintained by them.
- The workfile pool design (ten exclusive members, then dynamic creation) predates the
  use of system temporary tables; it trades a small amount of run-time machinery for
  per-user isolation.
- MENUPRF is keyed by user ID and may hold more than one record per user (hence the
  next-read multi check); SCICTL is chained on the numeric school user number.
- The error screen is the only display in the staged programs; everything else is
  control flow.

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Outcome |
|---|---|---|---|---|
| V-001 | (RPG) | Signed-on user ID | Must exist in MENUPRF | else error screen, TTL,2 |
| V-002 | (RPG) | Registered school user number (MENUSR) | Must not be zero | else error screen, TTL,2 |
| V-003 | (RPG) | School user number | Must exist in SCICTL | else error screen, TTL,3 |
| V-004 | (CLP) | Workfile member | One of SCIA0001-SCIA0010 allocatable exclusive, else dynamic member created | always resolved; no user prompt |

There is no user data entry in the staged programs; the only key is Cmd 01 on the error
screen.

## 11. Business Objects

- **School User Registration** -- the validated object: user ID -> MENUSR (MENUPRF) ->
  active in SCICTL; produces the school user number used for the session.
- **Inquiry Workfile Session** -- the transient object: one private SCIINQ member (fixed
  pool or dynamic) plus its seven aliases, created per session and destroyed/cleared on
  exit.
- **School Detail Data** -- the downstream object (SCHDET, overridden for SCI501) that
  the inquiry reads.

## 12. Database Analysis

### 12.1 MENUPRF (keyed read)

Chained on the signed-on user ID (from RTVJOBA); MENUSR (numeric 5 0) copied to the
returned parameter; one READE for the multi flag. Available in CTLSRC.

### 12.2 SCICTL (keyed read)

Chained on the school user number; miss = rejection. Physical definition not staged.

### 12.3 SCIINQ / SCIINQL1 to SCIINQL7 (allocate / clear / zap / override)

The session workfile. Fixed-pool members SCIA0001 to SCIA0010 or a dynamic member via
MBRGET + ALCMBR; seven alias file members via ADDLFMBR. Physical definitions not
staged.

### 12.4 SCHDET (override only)

OVRDBF SHARE(*YES) for the session; consumed by SCI501. Not staged; the 21 Mar 2014
recompile note ("add field to SCHDET") confirms it carries inquiry detail fields.

### 12.5 ERD Diagram

See section 9A.2 (Figure 4, `diagrams/fig4_erd.jpg`, mermaid source there).

## 13. Data Flow

1. RTVJOBA -> user ID + job name -> CHGMSGQ (*BREAK).
2. User ID -> MENUPRF chain -> MENUSR (school user number) -> SCICTL chain (gate);
   READE -> multi flag.
3. Rejection: TTL,1/TTL,2/TTL,3 -> error screen -> Cmd 01 -> CANCOD '1' -> ENDPGM.
4. Acceptance: ALCOBJ ladder (or MBRGET + ALCMBR + ADDLFMBR) -> chosen member -> OVRDBF
   SCIINQ + L1-L7 (+ SCHDET SHARE(*YES)) -> CALL SCI501 (school user number).
5. Return: DLTOVR *ALL -> CLRPFM + DLCOBJ (fixed) or ZAPMBR x8 (dynamic) -> ENDPGM.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Access Validation Error Screen (SCI500FM, record format: SCRN1)

- Title block: 'SCI500' (row 1); centred system name (CTLCTR, MENUCTL) row 1; 'Date:' +
  SCDATE (dd/mm/yyyy, DATE10) row 1; 'Time:' + system time row 2.
- HEADER (40A, row 2, underlined): "Course Income Inquiry Access Validation".
- ERROR (60A, row 13, highlighted blue/highlight): "Sorry, You are not a registered
  school user." or "Sorry, You are not a registered user."
- CTLSCR (78A, row 22): screen text from the MENUCTL chain.
- 'Cmd 01 = End' (row 23); only key defined: CF01.
- DSPF attributes: MSGLOC(24), CHGINPDFT(CS), KEEP, BLINK, PRINT.
- Shown only to rejected users; accepted users never see this screen (they are taken to
  the un-staged SCI501).

## 15. Reports

No report file is used by the staged programs; all inquiry output (if any) is produced
by the un-staged SCI501.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SCI500 | SCI500CL | Access validation (4-parameter PLIST) | Staged (this module) |
| SCI501 | SCI500CL | Inquiry dispatcher (school user number) | Not found |
| DATE10 | SCI500 (start-up) | System date with century (header) | Available (CTLSRC) |
| MBRGET | SCI500CL (dynamic path) | Generate next workfile member name | Available (_SUBPROGRAMS) |
| ALCMBR | SCI500CL (dynamic path) | Create/allocate the dynamic member | Not found |
| ADDLFMBR | SCI500CL (dynamic path) | Create SCIINQL1-L7 alias members | Available (_SUBPROGRAMS) |
| ZAPMBR | SCI500CL (cleanup, dynamic) | Zap the dynamic members | Available (_SUBPROGRAMS) |
| SOE072 | (header comment only -- no call in code) | "check for users access limit" per comment | Not found (comment discrepancy) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SCI500FM | SCRN1 | Workstation; staged (error screen only) |

## 17. Error Handling

Three compile-time messages (TTL array, 3 x 60 chars) in SCI500.RPG, displayed on the
error screen (header + error line). The CLP relies on the job message queue (*BREAK)
plus MONMSG CPF1002 on the ALCOBJ ladder; messages from ALCMBR / ADDLFMBR / ZAPMBR on
the dynamic path are not monitored and will hold the job at the break message.

| No. | Message (verbatim) | Trigger |
|---|---|---|
| 1 | Course Income Inquiry Access Validation | Screen header (always on the error screen) |
| 2 | Sorry, You are not a registered school user. | User ID not in MENUPRF, or MENUSR zero |
| 3 | Sorry, You are not a registered user. | School user number not found in SCICTL |

## 18. Security

- No auth program call (no SGM580 / GETUSR) in the staged entry point; instead an
  in-program registered-user check: MENUPRF chain (user exists and school user number
  non-zero) then SCICTL chain (school user number active). The calling menu and IBM i
  object authority also apply.
- Rejected users get a single error screen; Cmd 01 = End is the only exit.
- Workfile privacy: exclusive allocation (ALCOBJ *EXCLRD) of one of ten fixed members,
  or a freshly created member; cleared or zapped on the normal return path.
- Job message queue set to *BREAK so unmonitored messages hold the job.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu] --> C[SCI500CL]
    C --> S[SCI500 access validation]
    S --> D[DATE10 date]
    C --> A[MBRGET member name]
    C --> B[ALCMBR create member - not staged]
    C --> E[ADDLFMBR alias members]
    C --> Q[SCI501 inquiry dispatcher - not staged]
    C --> Z[ZAPMBR cleanup]
```

| Level | Program | Caller |
|---|---|---|
| 0 | Calling menu | -- |
| 1 | SCI500CL | menu |
| 2 | SCI500, MBRGET, ALCMBR, ADDLFMBR, ZAPMBR, SCI501 | SCI500CL |
| 3 | SCI500: DATE10 (validation); SCI501: downstream inquiry programs (not staged) | SCI500 / SCI501 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C[SCI500CL controller] --> S[SCI500 validation program]
    S --> F1[SCI500FM display file]
    S --> F2[MENUPRF - user to school user no]
    S --> F3[SCICTL - school user no check]
    S --> F4[MENUCTL - error screen header]
    S --> U1[DATE10 - header date]
    C --> F5[SCIINQ plus SCIINQL1 to L7 - session workfile]
    C --> F6[SCHDET - override share yes]
    C --> U2[MBRGET / ALCMBR / ADDLFMBR / ZAPMBR - member machinery]
    C --> U3[SCI501 - inquiry dispatcher]
```

## 21. Logical Architecture

CL controller (SCI500CL) + single-purpose OPM RPG validator (SCI500) + a
workfile-session layer built from ALCOBJ / MBRGET / ALCMBR / ADDLFMBR / ZAPMBR /
OVRDBF. The staged code is a gate and a private-scratch-space preparer: the validator
resolves the user to a school user number (MENUPRF -> SCICTL), and the CLP gives the
session an exclusive SCIINQ member (fixed pool of ten, then dynamic creation) before
handing over to the un-staged dispatcher SCI501. No persistent data is written by the
staged programs; cleanup (CLRPFM / ZAPMBR) restores the pool on the normal return path.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.5 |

## 23. Technical Observations

### 23.1 Code Complexity

Low in the staged code: one 70-line RPG validator and a 170-line CLP whose body is
mostly the ten-rung ALCOBJ ladder (labels NEXT2 to NEXT10 are near-duplicates) plus the
member-creation and cleanup blocks. The real complexity (the inquiry itself) is in the
un-staged SCI501.

### 23.2 Notable Patterns

- Gate-then-dispatch pattern: the CLP owns session infrastructure (message queue,
  workfile, overrides) and the RPG owns the user check; the dispatcher (SCI501) owns
  the feature.
- Fixed member pool with dynamic overflow: ten pre-created members (SCIA0001-SCIA0010)
  before MBRGET + ALCMBR fallback -- a pre-temporary-table concurrency design.
- Alias file members (ADDLFMBR) multiply one physical member into eight overridable
  file views (SCIINQ + L1-L7), matching the F-specs of the un-staged inquiry programs.
- MONMSG CPF1002 ladder: each rung tries the next member; only the last rung falls
  through to the dynamic path.
- Command key: KA = Cmd 01 (End) on the error screen; NKA redisplays.

### 23.3 Missing Documentation

- SCI501 (inquiry dispatcher and all inquiry screens): not staged -- "Unable to
  determine from source code."
- SCICTL, SCIINQ, SCIINQL1-L7, SCHDET physical definitions: not staged.
- ALCMBR (dynamic member creation): not staged; MBRGET, ADDLFMBR, ZAPMBR are available
  in _SUBPROGRAMS.
- SOE072: referenced only in a header comment; no call in code.

### 23.4 Commented-out / removed code and discrepancies

- Header comment (lines 5-8) advertises a SOE072 call that does not exist in the code
  (BR-011).
- Declared but unused CLP variables: &LEVEL ('A'), &NAME (CHAR 30), &VALUSR (CHAR 1).
- Amendment history: 21 Mar 2014 TAYLH "Recompile due to add field to SCHDET" (the
  OVRDBF SCHDET SHARE(*YES) line reflects that era); original program 27 November 2001
  by LIM SWEE ANN (DSPF timestamp 20011127 LIMSA).
- No column-7 '-' commented-out code found in SCI500.RPG.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| MENUPRF | Available (CTLSRC) -- read (chain + next-read) |
| MENUCTL | Available (CTLSRC) -- read |
| SCICTL | Not found -- read (chain) |
| SCIINQ (incl. members SCIA0001-SCIA0010) | Not found -- allocate/clear/zap/override |
| SCIINQL1 to SCIINQL7 | Not found -- alias members created/overridden/zapped |
| SCHDET | Not found -- override only (SHARE(*YES)) |

### A.2 Programs

| Program | Availability |
|---|---|
| SCI501 | Not found |
| SOE072 | Not found (comment only -- no call in code) |
| DATE10 | Available (CTLSRC) |
| MBRGET | Available (_SUBPROGRAMS) |
| ALCMBR | Not found |
| ADDLFMBR | Available (_SUBPROGRAMS) |
| ZAPMBR | Available (_SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SCI500FM | Available (staged) |

### A.4 Printer Files

None staged.

### A.5 Summary

8 callee program references (SCI501, SOE072-comment, DATE10, MBRGET, ALCMBR, ADDLFMBR,
ZAPMBR), 6 database file references (none updated persistently), 1 display file. Four
programs (SCI501, SOE072, ALCMBR, and the SCICTL/SCIINQ/SCHDET file definitions) are
Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SCI500.RPG | 70 | 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\SCI500.RPG |
| SCI500CL.CLP | 170 | 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\SCI500CL.CLP |
| SCI500FM.DSPF | 32 | 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\SCI500FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S524, batch S521-S525) |

## Appendix D: Program Call Matrix

### SCI500CL.CLP

| CALL / command | Purpose | Where staged |
|---|---|---|
| SCI500 | Access validation (4-parameter PLIST) | Staged (this module) |
| MBRGET | Dynamic workfile member name | _SUBPROGRAMS (available) |
| ALCMBR | Create/allocate dynamic member | Not found |
| ADDLFMBR | Create SCIINQL1-L7 alias members | _SUBPROGRAMS (available) |
| SCI501 | Inquiry dispatcher | Not found |
| ZAPMBR | Zap dynamic members (cleanup) | _SUBPROGRAMS (available) |

### SCI500.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Header system date | CTLSRC (available) |

---
## Provenance

Module S524 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\ (batch S521-S525, agent log
05_OUTPUT\_BUILDLOG_S521_S525.md). A CLP is staged (SCI500CL) but it contains no auth
program call; access is enforced by the in-program MENUPRF/SCICTL validation plus the
calling menu and IBM i object authority (see BR-001 to BR-003 / section 18).

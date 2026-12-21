# Enrolment Analysis Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S725 | Menu Name: Enrolment Analysis Enquiry | Program: SCI600 (controller SCI600CL -- staged as stub only)
Version 2.0 | December 2026 | Standard: Business View v2

> **Module:** Enrolment Analysis Enquiry (SCI600; entry controller SCI600CL -- staged as stub only)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** MENUPRF, MENUCTL, SCICTL, SCI600FMCF (display file)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| User Menu Profile | MENUPRF | USER_PROFILE (the AS/400 user profile name; declared UNIQUE) | Registration lookup: profile existence, school user number, multi-profile read-ahead. Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| Menu Control | MENUCTL | record key value 1 (key field name not in the staged extract) | Read on the rejection path before the rejection screen is shown; the result is never tested. Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| Enrolment Analysis Control | SCICTL | unknown -- chained on the school user number | Registration check for single-profile users. Not found (definition not staged) |
| Rejection Screen | SCI600FMCF (display file; staged member SCI600FM.dspf) | record format SCRN1 | The only screen the module can show; layout unknown. NOT STAGED (placeholder stub) -- layout: Unable to determine from source code. |
| Validation Result | (parameter handoff to the caller) | n/a | What the validation returns: school user number, multi-profile flag, cancel code. Downstream use: Unable to determine from source code (controller is a stub). |

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    USER_MENU_PROFILE {
        string USER_PROFILE PK "AS-400 profile name, key, declared UNIQUE"
        int DEFAULT_MENU "default menu"
        string DEFAULT_JOB_DESCRIPTION "default job description"
        string OVERRIDE_OUTQ "override output queue"
        string USERS_OVERRIDE_JOBQ "user override job queue"
        int DEFAULT_GL_COMPANY "default G/L company"
        int USER_NUMBER "school user number, 5-digit numeric"
    }
    MENU_CONTROL {
        string SYSTEM_NAME "system name"
        string SYSTEM_NAME_CENTERED "system name centred"
        string SHORT_NAME "short name"
        string SCREEN_NAME "screen name"
        string FASTPATH_USER_01 "fast path user 01"
        string FASTPATH_USER_02 "fast path user 02"
        string FASTPATH_USER_03 "fast path user 03"
        string FASTPATH_USER_04 "fast path user 04"
        string FASTPATH_USER_05 "fast path user 05"
    }
    ENROLMENT_ANALYSIS_CONTROL {
        string USER_NUMBER "chained on the school user number, definition not staged"
    }
    REJECTION_SCREEN {
        string TITLE "screen title text set by the program"
        string ERROR_MESSAGE "rejection message text set by the program"
        string DATE "date field filled by the date utility, layout unknown"
    }
    VALIDATION_RESULT {
        string SCHOOL_USER_NUMBER "returned to the caller"
        string MULTI_PROFILE_FLAG "Y when a second profile record was found"
        string CANCEL_CODE "1 when the rejection screen path was taken"
    }
    USER_MENU_PROFILE ||--o| ENROLMENT_ANALYSIS_CONTROL : "registration check chains school user number"
    USER_MENU_PROFILE ||--o| USER_MENU_PROFILE : "second profile record read-ahead raises multi-profile flag"
    USER_MENU_PROFILE ||--|| VALIDATION_RESULT : "school user number comes from the profile record"
    MENU_CONTROL ||--o| REJECTION_SCREEN : "record key 1 read before the rejection screen"
    REJECTION_SCREEN ||--|| VALIDATION_RESULT : "rejection screen path sets the cancel code"
```

Relationships drawn from the staged logic only:

| Relationship | Evidence | Cardinality note |
|---|---|---|
| User Menu Profile -> Enrolment Analysis Control | Chain on the school user number (single-profile users only) | Zero or one registration record; a miss rejects the user. SCICTL structure: Unable to determine from source code. |
| User Menu Profile -> itself (read-ahead) | Read-ahead for a second record with the same profile key raises the multi-profile flag and skips the registration check | Contradicts the staged UNIQUE key declaration of MENUPRF; runtime possibility: Unable to determine from source code. |
| User Menu Profile -> Validation Result | The school user number returned to the caller is the USER NUMBER of the found profile record | One profile record feeds the result. |
| Menu Control -> Rejection Screen | Record key 1 is read (open/chain/close) before the rejection screen; the result is never tested and no field is moved from the record afterwards -- the purpose: Unable to determine from source code | Zero or one record read per rejection. |
| Rejection Screen -> Validation Result | The rejection path ends with the cancel code set to 1 | The success path shows no screen and returns a blank cancel code. |

## 3. Field Dictionary

### 3.1 User Menu Profile (MENUPRF) -- staged extract available

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| USER_PROFILE | MENPRF | 10-character key | 'USER PROFILE'; declared UNIQUE; the chain key for the lookup |
| DEFAULT_MENU | MENDEF | 6 | Not used by this module |
| DEFAULT_JOB_DESCRIPTION | MENJBD | 10 | Not used by this module |
| OVERRIDE_OUTQ | MENPRQ | 10 | Not used by this module |
| USERS_OVERRIDE_JOBQ | MENUJQ | 10 | Not used by this module |
| DEFAULT_GL_COMPANY | MENCMP | 3S 0 | Not used by this module |
| USER_NUMBER | MENUSR | 5 0 | 'USER NUMBER'; zero means "not a registered school user" |

Source: MENUPRF.pf (staged extract, _SUBPROGRAMS).

### 3.2 Menu Control (MENUCTL) -- staged extract available

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| SYSTEM_NAME | CTLNAM | 40 | Not referenced by the program logic |
| SYSTEM_NAME_CENTERED | CTLCTR | 40 | Not referenced by the program logic |
| SHORT_NAME | CTLSHT | 10 | Not referenced by the program logic |
| SCREEN_NAME | CTLSCR | 78 | Not referenced by the program logic |
| FASTPATH_USER_01..05 | CTLUS1..CTLUS5 | 10 each | Not referenced by the program logic |

Source: MENUCTL.pf (staged extract, _SUBPROGRAMS). The record read on the rejection path
uses key value 1; the key field name is not present in the staged extract: Unable to
determine from source code. No field of the found record is used by the program logic.

### 3.3 Enrolment Analysis Control (SCICTL) -- definition not staged

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| USER_NUMBER | unknown | unknown | The chain on this file is performed with the school user number; the key field name, other keys and all other fields: Unable to determine from source code. |

The sibling module SCI504 reads the same-named file sequentially as a selection-code usage
file (usage slots); that access pattern does not establish the key structure SCI600 relies
on.

### 3.4 Rejection Screen (SCI600FMCF / SCI600FM, record format SCRN1) -- stub only

| Business term | Physical column | Type | Notes |
|---|---|---|---|
| TITLE | unknown | unknown | The program sets a title text on the rejection path; the field name and position: Unable to determine from source code (display file is a stub). |
| ERROR_MESSAGE | unknown | unknown | The program sets one of two rejection messages; field name and position: Unable to determine from source code. |
| DATE | unknown | unknown | The program retrieves the system date with century at start-up; whether the date is displayed on this screen: Unable to determine from source code. |

Naming note: the RPG file specification names the display file SCI600FMCF while the staged
display member is SCI600FM.dspf -- the same naming pattern the sibling module SCI504 shows
(SCI504FMCF in the file specification vs SCI504FM.DSPF staged). Reconciliation when the
real display source is obtained: record as an observation, not a confirmed defect.

### 3.5 Validation Result (parameter handoff to the caller)

| Business term | Direction | Size | Notes |
|---|---|---|---|
| AS/400 profile name | input | 10 | The lookup key for the menu profile file |
| School user number | output | 50 | The profile's USER NUMBER when validation reaches this point; otherwise blank |
| Multi-profile flag | output | 1 | 'Y' when a second profile record was found; otherwise blank |
| Cancel code | output | 1 | '1' after the rejection screen path; otherwise blank |

How the caller consumes these values: Unable to determine from source code (SCI600CL.clp
is a stub).

## 4. Known Gaps

| Area | Gap | Effect on this ERD |
|---|---|---|
| Controller | SCI600CL.clp not staged (stub) -- CLP entry behaviour: Unable to determine from source code. | The downstream consumer of the Validation Result entity cannot be modelled. |
| Display file | SCI600FM.dspf not staged (stub) -- screen layout: Unable to determine from source code. | The Rejection Screen entity has no field positions, labels or colours; field names are unknown. |
| SCICTL | File definition not staged. | The Enrolment Analysis Control entity has no key/field structure. |
| MENUPRF UNIQUE vs read-ahead | The second-profile-record read-ahead contradicts the staged UNIQUE key declaration. | Whether the self-relationship can occur at runtime: Unable to determine from source code. |
| Undeclared fields | The date, title and error-message fields are not declared in the staged RPG listing. | Presumed display-file record fields: Unable to determine from source code. |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 13, module S725, SCI600) |
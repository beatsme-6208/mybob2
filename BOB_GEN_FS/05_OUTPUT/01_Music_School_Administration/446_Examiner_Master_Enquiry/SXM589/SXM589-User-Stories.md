# Examiner Master Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Examiner Master
Enquiry module (S446, controller SXM589CL) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme.

Only the controller program SXM589CL.CLP is staged. The enquiry itself runs in SXM543,
which is not staged; stories that depend on SXM543's behaviour carry an explicit
"Unable to determine from source code" note.

---

## Metadata

| Field | Value |
|---|---|
| Module | Examiner Master Enquiry (S446) |
| Primary Program | SXM589 (no RPG staged) |
| Controller | SXM589CL |
| Enquiry Program | SXM543 (not staged) |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM589CL.CLP (staged); no RPG, no DSPF staged |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Opening the enquiry from the menu |
| Epic 2: Isolated Execution | US-002, US-003 | Private work members and clean-up |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM589CL |

---

## Epic 1: Access and Launch

### US-001 | Launch the Examiner Master Enquiry

**As a** Examination Administration user,
**I want to** open the Examiner Master Enquiry from the menu,
**so that** I can look up examiner master information.

**Priority:** P0 -- Must Have | **Confidence:** Low (enquiry program SXM543 not staged)

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM589CL, then a unique work
  member name is obtained and the work files WRKPAS/WRKPASL1 are prepared as private
  members for my session.
- Given the work members are ready, then the enquiry program SXM543 is called with the
  value 99999999 and its screen is displayed.
- Given SXM543's screen content, fields, and search behaviour: Unable to determine from
  source code (SXM543 not staged).
- Given the controller itself: no School User (SGM580) check and no access-level check
  is performed; access depends on the menu and IBM i object authority only.

**Business Rules Covered:** BR-001 (no controller authorisation), BR-003 (fixed
parameter 99999999), BR-004 (screen behaviour not determinable)

---

## Epic 2: Isolated Execution

### US-002 | Run the Enquiry Against Private Work Members

**As a** Examination Administration user,
**I want to** be sure my enquiry session does not clash with other users' sessions,
**so that** concurrent use of the enquiry is safe.

**Priority:** P1 -- Should Have | **Confidence:** High (for the mechanism); Low (for the
data content, which is unknown)

#### Acceptance Criteria

- Given my session starts, when SXM589CL runs, then MBRGET returns a unique member name
  from the MBRROLL counter and that member is added to WRKPAS (physical) and WRKPASL1
  (logical over the same member).
- Given both files are overridden to my private member, then SXM543 reads and works
  against my member only; other users work against their own members.
- Given the purpose and content of WRKPAS/WRKPASL1: Unable to determine from source code
  (file definitions not staged).

**Business Rules Covered:** BR-002 (private work-member execution pattern)

### US-003 | Automatic Clean-Up of Private Work Members

**As a** System Support user,
**I want to** the system to remove the temporary work members after each enquiry run,
**so that** the work files do not fill up with abandoned members.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given SXM543 returns normally, when control comes back to SXM589CL, then all file
  overrides are removed and both private members (WRKPASL1 first, then WRKPAS) are
  deleted.
- Given the run fails abnormally before the clean-up steps: the members are NOT removed
  (there is no error handler in the controller); such members must be purged manually.
- Given the contents/layout of the work files: Unable to determine from source code.

**Business Rules Covered:** BR-005 (clean-up runs only after normal return)

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Enquiry program missing | SXM543 / SXM543CL are not staged; the actual enquiry cannot be documented or rebuilt from staging alone. | US-001 |
| Work files unknown | WRKPAS, WRKPASL1, MBRROLL definitions are not staged. | US-002 |
| No authorisation gate | The controller performs no user check. | US-001 |
| Member accumulation | Failed runs leave orphan members behind; no purge exists. | US-003 |

---

## Considerations for Modernisation

1. Locate and stage SXM543 before migration; it carries all the real functionality.
2. Replace the member-override concurrency pattern with session-scoped storage.
3. Add a School User-style authorisation gate consistent with sibling exam modules.
4. Add guaranteed clean-up (error handler or platform-managed temporary objects).

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM589_Examiner_Master_Enquiry\SXM589CL.CLP (only staged file for this module)*
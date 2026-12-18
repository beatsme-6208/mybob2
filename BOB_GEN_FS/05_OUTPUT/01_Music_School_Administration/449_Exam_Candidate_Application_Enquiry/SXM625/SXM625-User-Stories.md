# Exam Candidate Application Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Candidate
Application Enquiry module (S449, SXM625CL / SXM625) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme.
Acceptance criteria are traceable to the staged source code. The downstream application
enquiry itself runs in SXM624, which is not staged; stories that depend on it carry an
explicit "Unable to determine from source code" note.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Candidate Application Enquiry (S449) |
| Primary Program | SXM625 |
| Controller | SXM625CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM625CL.CLP, SXM625.RPG, SXM625FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry via the School User check |
| Epic 2: Identifying the Candidate | US-002, US-003, US-004 | Entry validation, roll browsing, and searches |
| Epic 3: Handoff | US-005 | Accepting the candidate into the application enquiry |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM625CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to the Candidate Lookup

**As a** Examination Administration user,
**I want to** have my School User registration verified before the lookup opens,
**so that** only authorised users can reach candidate data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM625CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580)
  with program name 'SXM625' and minimum access level 1.
- Given my registration passes, then SXM625 is called with my internal user number and
  the lookup screen opens with Candidate Type defaulting to '1' (Student).
- Given my registration fails, then the program ends and I return to the menu.
- Given the access level: hardcoded at 1 in the controller.

**Business Rules Covered:** BR-001

---

## Epic 2: Identifying the Candidate

### US-002 | Identify a Candidate by Reference Number and Type

**As a** Examination Administration user,
**I want to** enter a Candidate Ref# and Candidate Type and have the candidate's name
shown,
**so that** I can confirm I have the right person before opening the application.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen: the header shows "Exam Candidate Application Enquiry"; fields are
  "Candidate Ref#" (with the note "Candidate Ref# = Student# or Payee#"), the resolved
  candidate name, and "Candidate Type" with a '?' prompt hint and the resolved type
  description.
- Given I enter Type '1' and a Student Number and press Enter: the program chains the
  Student Master; on success the name is shown.
- Given I enter any other non-blank Type and a Candidate Number and press Enter: the
  program chains the Non-Student master; on success the name is shown.
- Given the Candidate Ref# is blank/zero: "Applicant Ref# cannot be blank !" is shown.
- Given the Candidate Type is blank: "Applicant Type must not be blank !" is shown.
- Given no master record exists for the ref number and type: "Applicant record not
  exist, please check !" is shown.
- Given I enter '?' as the type: the STTYPE value prompt opens; the picked value is
  validated against the STTYPE table, and an invalid value shows the type error
  message.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005

### US-003 | Browse Candidates with the Roll Keys

**As a** Examination Administration user,
**I want to** step through candidate records one by one with the Roll keys,
**so that** I can inspect consecutive candidates without re-typing numbers.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Type '1': the Roll-up key moves the Candidate Ref# to the next Student Master
  record; the Roll-down key moves to the previous record, wrapping to the highest
  number when before the first record.
- Given any other type: the Roll keys browse the Non-Student master the same way.
- Given each move: the candidate name is re-resolved and displayed.

**Business Rules Covered:** BR-006

### US-004 | Search for a Student or a Payee

**As a** Examination Administration user,
**I want to** search for a candidate by name instead of knowing the number,
**so that** I can find the reference number from the search result.

**Priority:** P1 -- Should Have | **Confidence:** High (student search); Unable to
determine from source code (payee search layout, SXM524 not staged)

#### Acceptance Criteria

- Given I press Cmd02 (Srch Student): the type is set to '1', the reference number is
  cleared, and the student search (SST501) opens.
- Given I pick a student: the Candidate Ref# is filled, the name is resolved, and the
  candidate is handed to the application enquiry (see US-005).
- Given I cancel the student search: the lookup screen is redisplayed.
- Given I press Cmd03 (Srch Payee): the type is set to '0' and the payee search
  (SXM524) opens; picking a payee fills the reference number and name.
- Given the payee search's layout and criteria: Unable to determine from source code
  (SXM524 not staged).

**Business Rules Covered:** BR-007

---

## Epic 3: Handoff

### US-005 | Accept the Candidate and Open the Application Enquiry

**As a** Examination Administration user,
**I want to** accept the identified candidate so the application enquiry opens for
that candidate,
**so that** I can review the candidate's examination application.

**Priority:** P0 -- Must Have | **Confidence:** Low (handoff program SXM624 not
staged)

#### Acceptance Criteria

- Given a validated candidate is on screen and I press Cmd07 (Accept): the program
  calls SXM624 with the Candidate Ref# and Type.
- Given a candidate picked from either search: the same handoff to SXM624 occurs
  immediately.
- Given SXM624's screens, files, and behaviour: Unable to determine from source code
  (program not staged).
- Given the intended "add" follow-up logic (a call to SXM582 with extra parameters):
  it is commented out in the source and inactive; the active handoff carries only the
  Candidate Ref# and Type.

**Business Rules Covered:** BR-008, BR-009

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Handoff program missing | SXM624 is not staged; the application enquiry itself cannot be documented or rebuilt from staging. | US-005 |
| Payee search missing | SXM524 is not staged; the Cmd03 search cannot be documented. | US-004 |
| Disabled follow-up logic | The SXM582 call block and extra parameters are commented out; intended "add" behaviour is not recoverable from active source. | US-005 |
| Misleading type error | An invalid prompted type reuses the "must not be blank" message. | US-002 |

---

## Considerations for Modernisation

1. Recover SXM624 and SXM524 before migration.
2. Decide whether the commented-out add-flag / SXM582 logic is live business behaviour
   or dead code, and act deliberately.
3. Use distinct messages for blank versus invalid candidate type.
4. Make the access level configurable instead of hardcoding MINLVL=1.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM625_Exam_Candidate_Application_Enquiry\ (SXM625CL.CLP, SXM625.RPG, SXM625FM.DSPF)*

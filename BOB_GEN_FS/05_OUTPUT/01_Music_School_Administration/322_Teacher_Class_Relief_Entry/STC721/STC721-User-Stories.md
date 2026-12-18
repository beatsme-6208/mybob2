# Teacher Class Relief Entry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Class Relief
Entry module (STC721CL/STC721) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Class Relief Entry |
| Primary Program | STC721 |
| Controller | STC721CL |
| Menu | Music School Administration -- Teacher Leave / Class Relief area (exact menu option Unable to determine from source code) |
| Access Level | School user, minimum level 1 (SGM580 gate, silent exit) |
| Source Files | STC721CL.CLP, STC721.RPG, STC721FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Teacher Class Relief Entry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Identifying the Leave Application | US-002, US-004 | Finding the batch and protecting against invalid or voided batches |
| Epic 3: Entering Class Relief | US-003 | Starting the relief entry for the chosen application |

---

## How to Access This Module

This module is accessed from the teacher leave / class relief area of the Music School
Administration menu. Access is subject to the school user security check described in
US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave / Class Relief area | (exact option Unable to determine from source code) | STC721CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Teacher Class Relief Entry module and what
happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Teacher Class Relief Entry

**As a** school administration user,
**I want to** be sure that only authorised school staff can open the Teacher Class Relief
Entry module,
**so that** teacher leave and relief data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user against the
  registered school users, then only users with a school user account and access level 1
  or higher are allowed in.
- Given an authorised user passes the check: the Teacher Class Relief Entry screen opens
  with the current date and time in the header.
- Given an unauthorised user attempts to open the module: the screen never appears and the
  user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level 1
applies)

**Key Dependency:** Requires the school user register to be maintained with up-to-date
user accounts and access levels. If the register is unavailable, no one can open this
module.

#### User Interface

No screen is presented during the access check. If the user passes, the Teacher Class
Relief Entry screen opens immediately; if not, the system returns quietly to the calling
menu. (green-screen title: 'Teacher Class Relief Entry -', DDS record format: SCRN1)

---

## Epic 2: Identifying the Leave Application

This epic covers how the user identifies the leave application batch that needs class
relief entered, and the guards that keep invalid or voided batches out of the process.

---

### US-002 | Identify the Leave Application Batch to Process

**As a** school administration user,
**I want to** specify the leave application batch I need relief entered for -- either by
typing its number or by searching for it,
**so that** I can start the relief entry for the right application without having to
remember the exact number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the number: I can type the 8-digit Leave Application# directly into the
  field and press Enter; the system validates it before anything else happens.
- Given I do not know the number: I can press Cmd02 (Search Application#) to open the
  leave application search, select one, and the number is filled in for me; if the
  selection is valid the relief entry starts immediately.
- Given I cancel the search: I return to the screen with the field unchanged and no error.
- Given I press Cmd01 (Return) at any time: the module closes and I return to the menu.

**Business Rules Covered:** BR-006 (Cmd02 opens the search and hands over on valid
selection)

#### User Interface

**Screen:** Teacher Class Relief Entry (green-screen title: 'Teacher Class Relief Entry
-', DDS record format: SCRN1). A single-screen form with the centred system name and
current date/time in the header. The Leave Application# field (Z-edited 8 digits,
turquoise) is at row 8 column 39. Footer prompts: 'Cmd 01 = Return', 'Cmd 02 = Search
Application#', 'Cmd 07 = Accept'. Error messages appear at row 19 in red.

---

### US-004 | Be Protected From Invalid or Voided Batches

**As a** school administration user,
**I want to** be stopped with a clear message when the application number I give is blank,
does not exist, or has been voided,
**so that** relief is never entered against the wrong or a dead application batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Enter or Cmd07 with a blank Leave Application#: the error "Leave
  Application# must not be BLANK !" is shown and the field is highlighted for correction.
- Given I give a number that does not exist in the leave application file (whether typed
  or selected via search): the error "Leave Application# is not exist, please check !" is
  shown and the field is highlighted.
- Given the application's status is voided: the error "Leave Application batch is VOIDED,
  not allowed to proceed!" is shown and the relief entry process is not started.
- Given the application is valid: no error is shown and (on Cmd07) the relief entry
  process starts.

**Business Rules Covered:** BR-003 (not blank), BR-004 (must exist), BR-005 (void guard)

#### User Interface

**Screen:** Teacher Class Relief Entry (green-screen title: 'Teacher Class Relief Entry
-', DDS record format: SCRN1). The error message appears at row 19 column 11 in red; the
Leave Application# field switches to reverse image with the cursor placed in it until the
next screen refresh.

---

## Epic 3: Entering Class Relief

This epic covers the handover from this gateway screen to the actual relief entry
processing.

---

### US-003 | Enter Class Relief for the Application

**As a** school administration user,
**I want to** press Cmd07 (Accept) against a validated application batch and have the
class relief entry process started for it,
**so that** the relief for every affected class of the leaving teacher can be recorded.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid, non-voided Leave Application# is in the field: pressing Cmd07 starts the
  relief entry process (program STC722) with my user number and the application number.
- Given the relief entry process finishes or is left: I am returned to this screen, ready
  to process another application.
- Given I press Enter (without Cmd07) against a valid batch: the validations run but the
  relief entry process is not started until Cmd07 is pressed.
- The detailed work performed by the relief entry process (records created or updated,
  screens shown, further validations) happens inside STC722, whose source was not
  available in the staged sources -- the detailed behaviour is Unable to determine from
  source code until STC722 is reviewed.

**Business Rules Covered:** BR-007 (Cmd07 delegates to STC722), BR-008 (this module itself
writes no data)

#### User Interface

**Screen:** Teacher Class Relief Entry (green-screen title: 'Teacher Class Relief Entry
-', DDS record format: SCRN1). The 'Cmd 07 = Accept' prompt is shown in green at row 22
column 65. There is no confirmation prompt; a valid Cmd07 starts the process immediately.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Relief entry program STC722 source not available | Everything that Cmd07 actually does (the relief entry work) happens inside STC722, whose source was not found in the staged BIBASSRC sources. Its screens, validations, and data effects are undocumented in this batch. | US-003 |
| Search program STC720 source not available | The Cmd02 search behaviour (what can be searched, what is shown, how selection works) happens inside STC720, which was not found in the staged sources. | US-002 |
| Dead error messages in the source | Two error messages about "student" and a "Cmd 05" are defined but can never be shown; they are leftovers from a student module template. | US-004 |
| Superseded search call left in source | A commented-out call to an earlier search program (STC723) remains in the source; only the active STC720 call is used at runtime. | US-002 |
| Unused roll keys | The screen declares Roll-Up/Roll-Down keys but the program never uses them; pressing them does nothing. | US-002 |
| Minimum access level is hardcoded | The required access level (1) is set in the program source; changing it requires a code change and recompile. | US-001 |

---

## Considerations for Modernisation

1. **Recover or re-specify STC722 and STC720.** Their sources are missing from the
   source library; the relief entry and search flows cannot be migrated or fully
   documented without them.

2. **Show the application summary before handover.** A modern gateway would display key
   facts about the selected application (teacher, leave type, dates) before the user
   commits to relief entry, rather than a bare number field.

3. **Clean up the error table and dead code.** Remove the unused student-module error
   messages and the commented-out search call; fix the "is not exist" wording.

4. **Make the access level configurable.** The minimum level 1 is a compile-time
   constant in the controller.

5. **Remove or implement the unused roll keys.** Either delete the roll key declarations
   from the screen or add the browsing behaviour they imply.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\*

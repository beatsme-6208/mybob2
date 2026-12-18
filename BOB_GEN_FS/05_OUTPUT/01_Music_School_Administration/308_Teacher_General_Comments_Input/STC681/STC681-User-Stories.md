# Teacher General Comments Entry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher General
Comments Entry module (STC681CL/STC681) from the perspective of the people who use
it. Stories are written in plain business language so that business stakeholders,
product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Story Map: Teacher General Comments

| Theme | Stories |
|---|---|
| Secure access | US-001 |
| Review teacher comments | US-002, US-003 |
| Maintain comments | US-004 |
| Output | US-005 |

---

### US-001 | Secure Access to Teacher General Comments

**As a** school administration user,
**I want** only authorised school staff to open this module,
**so that** teacher comment data is protected.

**Acceptance Criteria:**
- Opening the module requires School User authentication at minimum access level 1.
- If authentication fails, the module exits silently with no message.
- The acting user's default school is resolved automatically and passed to the
  comment entry and detail functions.

**Covers:** BR-001, BR-002, BR-003

---

### US-002 | See All General Comments for One Teacher

**As a** school administration user,
**I want** to select a teacher and see every general comment held against them,
**so that** I can review the teacher's comment history in one place.

**Acceptance Criteria:**
- The list is strictly limited to the comment class for teachers, comment type 1,
  and the selected teacher.
- Each row shows the school short name, the comment creation date (display format),
  the creator's name, and the comment text.
- The module opens with no teacher selected; a teacher must be chosen via the
  teacher search before the list can be used.
- If the selected teacher does not exist, the message "Teacher not exist, please
  check !" is shown and the screen redisplays.

**Covers:** BR-004, BR-005, BR-009

---

### US-003 | Read the Full Detail of a Comment

**As a** school administration user,
**I want** to open the detail of a listed comment,
**so that** I can read it in full context.

**Acceptance Criteria:**
- Typing 'I' in the Select column of a row opens the shared comment-detail program
  with the teacher, comment type, default school, user number, the raw stored
  creation date, and the search flag.
- After the detail closes, the selection clears and the list redisplays unchanged.
- Typing 'X' in the Select column is accepted and simply cleared (no action).

**Covers:** BR-006, BR-007, BR-008

---

### US-004 | Add or Amend a Teacher's General Comment

**As a** school administration user,
**I want** to add a new general comment for a teacher or amend existing comments,
**so that** the teacher's record stays current.

**Acceptance Criteria:**
- The add/amend function is reachable only after a teacher number has been entered.
- The teacher number must not be blank ("Teacher Number must not be blank !") and
  the teacher must exist ("Teacher not exist, please check !").
- The shared comment-entry program is called with the teacher number, comment type,
  the user's default school, and the user number.
- After it returns, the list reloads so the new or amended comment is visible.

**Covers:** BR-009, command key rules (Cmd 09)

---

### US-005 | Print the Teacher's Comment Listing

**As a** school administration user,
**I want** to print a listing of the selected teacher's comments,
**so that** I have a hard copy for the teacher file or a meeting.

**Acceptance Criteria:**
- The print function is reachable only after a teacher number has been entered.
- The listing program is called; afterwards the screen list reloads.
- The layout and content of the printed listing are defined inside the listing
  program, which was not found in local staging. Unable to determine from source
  code.

**Covers:** command key rules (Cmd 05)

---

## Out of Scope for This Module

| Capability | Why |
|---|---|
| Internal validation inside comment entry | Owned by STC682 -- not found in staging |
| Comment detail layout and rules | Owned by STC683 -- not found in staging |
| Printed listing content | Owned by STC684CL -- not found in staging |
| Deleting a comment | No delete function is visible in STC681; any deletion (if it exists) happens inside STC682 |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial User Stories from local staged sources (Business View v2) |

---

*End of Teacher General Comments Entry -- User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\*

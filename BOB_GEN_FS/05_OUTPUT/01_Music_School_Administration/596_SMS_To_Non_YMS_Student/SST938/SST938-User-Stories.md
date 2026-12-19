# SMS To Non YMS Student
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the SMS To Non YMS Student
module (SST938CL/SST938) from the perspective of the people who use it. Stories are written
in plain business language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | SMS To Non YMS Student |
| S No | S596 |
| Primary Program | SST938 |
| Controller | SST938CL |
| Menu | Music School Administration -- Student/SMS (option number not confirmed from source) |
| Business Area | Music School Administration -- Student / SMS |
| Primary Users | School administration users |
| Access Level | No in-program gate (menu/IBMi object authority only) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST938CL.CLP, SST938.RPG, SST938FM.DSPF (staged) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the single-SMS send screen |
| Epic 2: Composing the Message | US-002, US-003 | Entering, validating, and balance-checking the send |
| Epic 3: Dispatch and Exit | US-004 | Send hand-off, logging, and clean return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. The staged controller
contains no in-program authentication call; access is enforced by the calling menu and IBM i
object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student/SMS | (option number not confirmed from source) | SST938CL |

---

## Epic 1: Access and Security

---

### US-001 | Access the Single-SMS Send Screen

**As a** school administration user,
**I want to** open a screen where I can send one SMS to a handphone number outside the
student records,
**so that** I can reach non-YMS students (for example trial-lesson attendees) directly by
message.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, then a per-session work-file member is created for the
  send log and the screen opens showing the date, the "The following message will be sent:"
  text area, the "Handphone..." field, and the command keys "Cmd 01 = Return" and
  "Cmd 07 = Confirm Send".
- Given my user profile is not registered in the user profile preferences, then the internal
  user number resolves to 0 and the sending school resolves to 0 (no screen error is raised
  at open time).
- Given the staged controller, then there is no school-user authentication prompt before the
  screen opens (access is enforced by the calling menu and IBM i object authority only).

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

**Screen:** SMS To Non YMS Student (SCRN1, 24x80). Fields: Handphone (row 5), message text
area (rows 8-19, 306 characters), error line (row 20, red), footer (rows 21-22), "Cmd 01 =
Return" and "Cmd 07 = Confirm Send" labels (row 22), "Roll Key To Page" label.

---

## Epic 2: Composing the Message

---

### US-002 | Send a Free-Text SMS to a Non-YMS Student's Handphone

**As a** school administration user,
**I want to** type a handphone number and a free-text message and confirm the send,
**so that** the message is delivered to that number by the shared SMS service.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the sender program MKT660 is not
staged)

#### Acceptance Criteria

- Given I enter a handphone number and message text and press Cmd07, then the system checks
  (in order): the school SMS balance record exists, the number is not blank, the number
  passes the mobile format check, the text is not blank, and the balance is positive.
- Given any check fails, then the corresponding error message is shown on the error line,
  the failing field is highlighted where applicable, and no SMS is sent.
- Given all checks pass, then a send-log record (destination number and school) is written to
  the session work file and the message is passed to the shared sender with message source
  "By Others", message type "From School", the sending school number, and the text split
  into two segments (256 + 203 characters).
- Given the send is dispatched, then the program ends and I return to the menu.

**Business Rules Covered:** BR-004, BR-006, BR-007, BR-009, BR-010, BR-012

#### User Interface

The message text area is rows 8-19 of SCRN1 (306 characters, single line wrapped display).
The "Cmd 07 = Confirm Send" label is shown at row 22, column 29.

---

### US-003 | Confirm the School Has SMS Balance Before Sending

**As a** school administration user,
**I want to** the system to refuse a send when my school has no SMS balance record or no
remaining balance,
**so that** we do not attempt sends we have not paid for.

**Priority:** P0 -- Must Have | **Confidence:** High (balance logic); Low (who decrements
the balance -- Unable to determine from source code)

#### Acceptance Criteria

- Given the school SMS balance record is missing, then pressing Cmd07 shows "SMS bal qty
  record does not exist.Pls check with ITD." and nothing is sent.
- Given the balance is zero or negative, then pressing Cmd07 shows "SMS bal qty is not
  sufficient to send message." and nothing is sent.
- Given a positive balance, then the send proceeds (this module itself does not decrement
  the balance; whether the shared sender does is Unable to determine from source code).

**Business Rules Covered:** BR-005, BR-008

#### User Interface

Error line at row 20 (red) of SCRN1.

---

## Epic 3: Dispatch and Exit

---

### US-004 | Return Without Sending

**As a** school administration user,
**I want to** leave the screen at any time without sending,
**so that** a changed mind or a mistyped message costs nothing.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (Return) at any point, then the module ends immediately, no SMS is
  sent, and no work-file records remain (the controller removes the file overrides and
  zeroes the work members).
- Given I press Enter (rather than Cmd07), then the screen simply re-displays and nothing is
  sent.

**Business Rules Covered:** BR-011

#### User Interface

The "Cmd 01 = Return" label is shown at row 22, column 2 of SCRN1.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No in-program authentication gate | The controller has no SGM580/GETUSR call; only menu/IBMi object authority controls entry. | US-001 |
| Sender program not staged | MKT660 (dispatcher) and CHKMBL (format check) are not in staging; delivery mechanics and balance decrement cannot be documented. | US-002, US-003 |
| School resolution can yield 0 | If the user's school is not found, the send goes out with school number 0 and the balance record check runs against the fixed option 0183; downstream effect is Unable to determine from source code. | US-001, US-002 |
| Balance not decremented in-module | The staged source reads the balance but never writes it; any decrement must happen in the sender. | US-003 |

---

## Considerations for Modernisation

1. **Add an explicit authentication gate** (SGM580 or equivalent) to the controller.
2. **Recover or rebuild the SMS chain** (MKT660, CHKMBL) before any migration.
3. **Guard school resolution** so a send cannot go out with school number 0.
4. **Make the SMS balance a first-class per-school setting** rather than a field inside a
   system options record.
5. **Replace shared date utilities** (DAT508, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*Provenance: S596 -- copied+adapted from S586 set (same program SST938 under two S Nos); S-No metadata updated*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST938CL_SMS_To_Non_YMS_Student\SST938FM.DSPF*

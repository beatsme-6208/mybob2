# Teacher Master Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Teacher Master Listing module
(STC597) in plain business language. Each story states who the actor is, what they want
to do, why it matters to them, and the acceptance criteria that must be true for the
story to count as done.

All behaviour is traced to the staged source files: STC597CL.CLP, STC597.RPG,
STC597FM.DSPF.

---

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Master Listing |
| Primary Program | STC597 |
| Controller | STC597CL |
| Menu | Teacher reporting area (Music School Administration) |
| Access Level | SGM580 gate in the CLP: user group 'SCH', minimum level 1, program name 'STC597' |
| Source Files | STC597CL.CLP (57L), STC597.RPG (110L), STC597FM.DSPF (45L) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Selection | US-001, US-002, US-003 |
| Epic 2: Submit and Return | US-004, US-005 |

---

## How to Access This Module

1. Log in to the IBM i system with a valid user profile.
2. Navigate to the Teacher reporting menu area.
3. Select the Teacher Master Listing option.
4. The controller authenticates the user as a School User (min level 1) and opens the
   screen.
5. Enter the Teachers Base and press Cmd07 to submit, or Cmd01 to return.

---

## Epic 1: Entry and Selection

### US-001 | Be authenticated as a School User before the screen opens

**As a** School User,
**I want to** have my authority checked when I open this module,
**so that** only people with the required access level can request teacher listings.

**Acceptance Criteria:**
- [ ] The controller retrieves the signed-on user profile (RTVUSRPRF).
- [ ] The controller calls the shared authority utility SGM580 with user group 'SCH',
      minimum level 1, and program name 'STC597'.
- [ ] If the check returns a code other than 'OK', the controller ends immediately and
      the selection screen is never opened (no error message from this module).
- [ ] Only when the check returns 'OK' does the screen program start.

---

### US-002 | Open the Teacher Master Listing selection screen

**As a** School User,
**I want to** open the Teacher Master Listing selection screen,
**so that** I can choose which course base's teachers to list.

**Acceptance Criteria:**
- [ ] The screen shows the title "Teacher Master Listing Printing".
- [ ] The screen shows the program ID STC597, the system date (century-inclusive,
      dd/mm/yyyy), the time, the system centre title, and the instruction footer.
- [ ] There is exactly one input field: Teachers Base (3-digit number, zero-decimal
      display).
- [ ] An 8-character echo area beside the field shows the course base short name after
      a search.
- [ ] An error line (60 characters, highlighted) shows validation messages.
- [ ] The available keys are Cmd01 = Return, Cmd02 = Search Base, Cmd07 = Accept Print,
      as labelled on the screen.

---

### US-003 | Choose the Teachers Base, by typing or by search

**As a** School User,
**I want to** enter the Teachers Base number directly or find it with the search key,
**so that** I can list the teachers of any course base without memorising numbers.

**Acceptance Criteria:**
- [ ] I can type a 3-digit base number directly into the field.
- [ ] Cmd02 opens the course base search (SGM539); on return, the chosen base number is
      placed in the field and its 8-character short name is echoed beside it.
- [ ] A base number that does not exist in the course base master shows "Teachers Base
      not exist, please check !" and the field is cleared of the echo.
- [ ] Only the 3-digit base number is carried forward to the report; any sub-base,
      category or sub-category returned by the search is display-only.

---

## Epic 2: Submit and Return

### US-004 | Submit the teacher master listing as a background batch job

**As a** School User,
**I want to** press Accept Print and have the listing produced as a background job,
**so that** I am not kept waiting at the terminal.

**Acceptance Criteria:**
- [ ] On Cmd07, a blank (zero) base is rejected with "Teachers Base must not be blank !".
- [ ] On Cmd07, a base that is not in the course base master is rejected with
      "Teachers Base not exist, please check !".
- [ ] When the base is valid, the controller resolves the target job queue from system
      option 8228 (via the shared option utility MENU16).
- [ ] The report program STC502 is submitted as a background job named STC502,
      receiving the base number (as a 3-character value), immediately -- there is no
      scheduling option on this screen.
- [ ] A confirmation message is displayed (via MSGJOBQ with key 'STC502') and the user's
      session returns to normal work.

---

### US-005 | Return without submitting

**As a** School User,
**I want to** press Return at any point,
**so that** I can abandon the request without producing a report.

**Acceptance Criteria:**
- [ ] Cmd01 returns control to the controller without submitting any job.
- [ ] No work files or temporary data are created by this module, so nothing needs
      cleaning up after a return.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Report program not in staging | STC502 is not staged; its layout, data sources and printer are "Unable to determine from source code." |
| Different job queue option | This module uses option 8228 for its job queue, not 9322 like the sibling report modules. |
| Search echo only | A sub-base search still produces the full base listing (only the base number is passed on). |
| Point-in-time listing | No month/date parameter exists; the listing always reflects current data. |
| Silent auth failure | A failed SGM580 check simply ends the controller; the user sees the menu return. |

---

## Considerations for Modernisation

1. Surface the sub-base scope or document that the listing is always per base.
2. Document the job queue option (8228) alongside 9322 in the operations manual.
3. Confirm the auth minimum level (1) is still the intended business level.
4. Replace the single-echo search pattern with a reusable lookup component.
5. Use native date handling for the header date display instead of DAT508/DAT507.
6. Consider an on-screen count/preview of teachers in the base before submitting.

---

*End of STC597 User Stories (Business View v2.0)*
*User stories traced to local source: STC597.RPG, STC597CL.CLP, STC597FM.DSPF*
*Document standard: Business View v2 | December 2026*

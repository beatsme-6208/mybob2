# Enrolment Analysis Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S725 | Menu Name: Enrolment Analysis Enquiry | Program: SCI600 (controller SCI600CL -- staged as stub only)
Version 2.0 | December 2026 | Standard: Business View v2

---

## About This Document

User stories for the module **Enrolment Analysis Enquiry** (module S725, program SCI600),
derived strictly from the staged source SCI600.rpg (62 lines) and the staged shared-file
extracts (MENUPRF.pf, MENUCTL.pf, DATE10.rpg). The entry controller SCI600CL.clp and the
display file SCI600FM.dspf are staged as placeholder stubs only; where a story depends on
either, the affected detail is marked "Unable to determine from source code."

Actor: the signed-on user of the Music School Administration System who selects the menu
option "Enrolment Analysis Enquiry". (The controller's user-identification steps: Unable to
determine from source code -- controller is a stub.)

## Story Map

| ID | Story | Priority |
|---|---|---|
| US-001 | Be recognised as a registered school user | High |
| US-002 | Be blocked when my AS/400 user profile has no menu profile | High |
| US-003 | Be checked for enrolment-analysis registration | High |
| US-004 | Be blocked when I am not registered for the enrolment analysis enquiry | High |
| US-005 | Receive my school user number and multi-profile flag when validation passes | High |
| US-006 | Leave the rejection screen with the Exit key | Medium |
| US-007 | Be flagged when my AS/400 profile holds more than one menu profile record | Low |

## Stories

### US-001: Be recognised as a registered school user

**As a** school staff member signed on to the AS/400,
**I want** my user profile to be recognised against the menu profile records,
**so that** the enrolment analysis enquiry can proceed if I am a registered school user.

**Acceptance criteria:**

1. When I open the module, the validation program receives my AS/400 profile name (10
   characters) as its input parameter.
2. The program looks my profile up in the menu profile file (MENUPRF, key: USER PROFILE).
3. If a profile record is found and its USER NUMBER (school user number, 5-digit numeric)
   is not zero, I am treated as a registered school user.
4. Before the lookup the program blanks its three output fields (school user number,
   multi-profile flag, cancel code) and retrieves the current system date with century
   (DATE10).

**Source:** SCI600.rpg lines 17-24, 26-27, 29-33; MENUPRF.pf lines 3, 10.

**Notes / gaps:** how the controller obtains and passes my AS/400 profile: Unable to
determine from source code (SCI600CL.clp is a stub).

### US-002: Be blocked when my AS/400 user profile has no menu profile

**As a** user whose profile is not set up in the menu profile file,
**I want** a clear rejection message,
**so that** I know I am not a registered school user.

**Acceptance criteria:**

1. If the menu profile lookup finds no record for my AS/400 profile, the not-registered-
   school-user condition is raised.
2. If a record is found but its school user number is zero, the same condition is raised.
3. The program reads menu control record key 1 (the result is never tested -- the purpose
   of this read: Unable to determine from source code).
4. The rejection screen is shown with the title "Enrollment Inquiry Access Validation" and
   the message "Sorry, You are not a registered school user."
5. The program sets the cancel code to '1' when I leave the rejection screen.

**Source:** SCI600.rpg lines 29, 32-33, 43, 45-49, 54, 59-62; MENUPRF.pf line 10.

**Notes / gaps:** the rejection screen layout (field positions, labels, colours): Unable to
determine from source code (SCI600FM.dspf is a stub).

### US-003: Be checked for enrolment-analysis registration

**As a** registered school user with a single menu profile record,
**I want** the system to verify that I am registered for the enrolment analysis enquiry,
**so that** only authorised users reach the enquiry.

**Acceptance criteria:**

1. After a successful profile lookup and a zero-check, the program reads ahead for a second
   menu profile record with the same profile key.
2. If no second record exists, the program chains the enrolment analysis control file
   (SCICTL) on my school user number.
3. If the control file lookup finds my user number, the registration check passes.

**Source:** SCI600.rpg lines 35-39.

**Notes / gaps:** the SCICTL file definition is not staged; the key and field structure it
relies on: Unable to determine from source code. (The sibling module SCI504 reads the same
file sequentially as a selection-code usage file.)

### US-004: Be blocked when I am not registered for the enrolment analysis enquiry

**As a** user who is not registered for the enrolment analysis enquiry,
**I want** a clear rejection message,
**so that** I do not reach the enquiry.

**Acceptance criteria:**

1. If the SCICTL lookup on my school user number finds no record, the not-registered-user
   condition is raised.
2. The program reads menu control record key 1 (result not tested), then shows the
   rejection screen with the title "Enrollment Inquiry Access Validation" and the message
   "Sorry, You are not a registered user."
3. The program sets the cancel code to '1' when I leave the rejection screen.

**Source:** SCI600.rpg lines 38-39, 43-44, 45-50, 54, 59-62.

**Notes / gaps:** the rejection screen layout: Unable to determine from source code
(SCI600FM.dspf is a stub). The two rejection conditions (US-002 / US-004) are mutually
exclusive in the branch structure.

### US-005: Receive my school user number and multi-profile flag when validation passes

**As a** caller program of the validation routine (the stub controller),
**I want** the validation program to return my school user number, a multi-profile flag and
a cancel code,
**so that** the caller can continue the enrolment enquiry or stop on cancellation.

**Acceptance criteria:**

1. When validation passes, the program ends silently: no screen is shown.
2. The returned school user number is the USER NUMBER taken from the found menu profile
   record.
3. The returned multi-profile flag is blank unless the second-profile-record read-ahead
   found a record (US-007).
4. The returned cancel code is blank unless the rejection screen path was taken.
5. What the caller does with the returned values (for example starting the actual enrolment
   enquiry program): Unable to determine from source code (SCI600CL.clp is a stub).

**Source:** SCI600.rpg lines 22-24, 31, 36, 43-44, 54, 56-57.

### US-006: Leave the rejection screen with the Exit key

**As a** user who has been rejected,
**I want** the rejection screen to wait for my Exit key press,
**so that** I control when the rejection ends.

**Acceptance criteria:**

1. The rejection screen (record format SCRN1 of the display file) is displayed.
2. The program redisplays the screen until the Exit key (KA) is pressed.
3. After the Exit key, the cancel code is set to '1' and the program ends.

**Source:** SCI600.rpg lines 51-54, 56-57.

**Notes / gaps:** the Exit key's exact on-screen label and the screen's field layout:
Unable to determine from source code (SCI600FM.dspf is a stub). The key value KA is the
standard IBM key constant; the label is a display-file property.

### US-007: Be flagged when my AS/400 profile holds more than one menu profile record

**As an** administrator diagnosing profile problems,
**I want** the validation program to raise a multi-profile flag when a second menu profile
record exists for the same AS/400 profile,
**so that** the anomaly is visible to the caller.

**Acceptance criteria:**

1. After a successful first profile lookup, the program reads ahead in the menu profile
   file for another record with the same profile key.
2. If a second record is found, the multi-profile flag is set to 'Y'.
3. In that case the enrolment-analysis registration check (SCICTL chain) is skipped
   entirely and the program ends silently with the flag set.
4. Observation to record for administrators: the staged MENUPRF definition declares the
   profile key UNIQUE, so a second record with the same key contradicts the uniqueness
   declaration; whether such a record can occur at runtime: Unable to determine from
   source code.

**Source:** SCI600.rpg lines 35-38; MENUPRF.pf lines 1, 11.

## Dependencies and External Programs

| Program / File | Type | Role | Availability |
|---|---|---|---|
| SCI600CL | CLP (controller) | Menu entry point; user identification and start level | Not staged (stub) -- entry behaviour: Unable to determine from source code. |
| DATE10 | RPG (utility) | Current system date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUPRF | Physical file | Menu profile lookup, user number, multi-profile read-ahead | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| MENUCTL | Physical file | Menu control master; record key 1 read on the rejection path | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SCICTL | Physical file | Enrolment-analysis registration check | Not found (definition not staged) |
| SCI600FMCF / SCI600FM | Display file | Rejection screen (SCRN1) | Not staged (stub) -- layout: Unable to determine from source code. |

No batch jobs are submitted by the staged source, and no SGM580 or GETUSR authority call
exists in the staged source.

## Known Gaps

- SCI600CL.clp not staged (stub) -- CLP entry behaviour: Unable to determine from source code.
- SCI600FM.dspf not staged (stub) -- screen layout: Unable to determine from source code.
- SCICTL file definition not staged -- key/field structure: Unable to determine from source code.
- The date field retrieved by DATE10 is not referenced again in the staged RPG; its use on
  the rejection screen: Unable to determine from source code (display file is a stub).
- The fields receiving the screen title and error message are not declared in the staged
  RPG listing; presumed display-file record fields: Unable to determine from source code.

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 13, module S725, SCI600) |
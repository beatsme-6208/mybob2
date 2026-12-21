# SPM791 -- GIRO Deduction Dates Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Module: S726 | Menu Name: GIRO Deduction Dates Enquiry | Program: SPM791 (direct entry; no controller CLP on the S726 menu path)
Built: December 2026 | Standard: Business View v2
Provenance: copied+adapted from S559 set, entry variant: S726 menu calls SPM791 RPG directly, no CLP wrapper on entry path.

**Note:** The S726 menu calls SPM791 DIRECTLY -- there is no CLP wrapper and no
SGM580/GETUSR auth call on the entry path; access is enforced by the calling menu and
IBM i object authority. The staged companion CLP SPM791CL (SGM580 school authority,
min level 1) belongs to the S559-era entry and is not on this path. All stories are
derived from the staged sources SPM791.rpg and SPM791FM.dspf (SPM791CL.clp for
reference only).

---

### US-001 | Access the Enquiry Through the Protected Menu

**As a** school administration user,
**I want** access to the enquiry to be controlled by my menu access and system
profile,
**so that** only authorised staff can view sensitive payment schedule information.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the S726 menu option: the menu calls SPM791 directly; no CLP wrapper and no
  SGM580/GETUSR auth call exists on this entry path.
- Given my user profile lacks the IBM i object authority for SPM791 (or access to the
  menu option): the enquiry cannot be run; access is enforced by the calling menu and
  IBM i object authority.
- Note: the companion CLP SPM791CL applies an SGM580 school-level gate (min level 1,
  program 'SPM791'), but it is not invoked by the S726 entry path.

### US-002 | Search GIRO Deduction Schedules by Year

**As a** school administration user,
**I want to** enter a 4-digit year and see all GIRO deduction schedules for that year,
**so that** I can review the submission and deduction dates planned and actually
processed.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("GIRO Deduction Dates Enquiry"): the year field is pre-filled with
  the current system year, and the result subfile is visible.
- Given I press Enter with a valid year: the list shows up to 13 records per page,
  each with submission date, scheduled deduction date, actual submission date, actual
  value date, created date, and created-by name (all dates in day-month-year format).
- Given a year with no records: the subfile is empty (no detail records).
- Given the Roll Keys: the next page loads from the saved position.
- Given I press Cmd01 (Return): the module exits.

### US-003 | See Actual Processing Dates

**As a** school administration user,
**I want** to see the actual submission and value dates alongside the scheduled dates,
**so that** I can verify whether the GIRO deduction was processed on time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a schedule record whose submission date is found in the GIRO history file
  (SPTGOH): the actual submission date and actual value date are displayed.
- Given a schedule record not found in SPTGOH but found in the SPM GIRO file
  (SPMGOH): the actual dates are displayed from that file.
- Given a schedule record found in neither file: the actual date fields display as
  blank (zero).

### US-004 | Validate the Year Input

**As a** school administration user,
**I want** clear error messages if my year entry is invalid,
**so that** I can correct the input and retry.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the year blank (zero): the error "Year must not be blanks !" is
  displayed.
- Given I enter a value that forms an invalid date (e.g., year '99'): the error "Year
  keyed in is Invalid !" is displayed.
- Given I enter a year outside the allowed range: a range error message is displayed
  in the error line.

### US-005 | See Who Created Each Schedule

**As a** school administration user,
**I want** to see the name of the user who created each GIRO schedule record,
**so that** I can identify the responsible person for queries.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a record whose created-by code matches a user profile: the user's display name
  is shown in the created-by column.
- Given a record whose created-by code has no matching profile: the created-by column
  is blank.

### US-006 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (Return): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

*End of SPM791 User Stories -- S726 (copied+adapted from the S559 set; entry variant: SPM791 direct menu call, no CLP wrapper on the entry path).*

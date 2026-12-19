# SST903 -- School SMS Store Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Module: S557 | Menu Name: School SMS Store Enquiry | Program: SST903 (Controller: SST903CL)
Built: December 2026 | Standard: Business View v2

**Note:** The controller CLP calls SST903 with three pass-by-reference variables and
performs no authentication. All stories are derived from the staged sources
SST903CL.CLP, SST903.RPG, and SST903FM.DSPF.

---

### US-001 | List Stores from a Starting Store Number

**As a** school administration user,
**I want to** list the stores, optionally starting at a given store number,
**so that** I can browse to the store I am looking for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("Search For SMS Store"): the "Start at Store #..." number field
  (default zero), the company-name line, and the store list are visible, with the
  date and time in the header.
- Given I enter a store number and press Enter (or the change key): the list is
  repositioned at that store and the company name for that store is shown above the
  list (blank if not found in the school master).
- Given no store number: the list starts at the first store in the file.
- Given each row: the selection column, store number, company name, SMS name, and SMS
  contact number are shown.
- Given the Roll Keys: the next page of the list loads from the saved position.

### US-002 | See Only School-Type Stores

**As a** school administration user,
**I want** non-school store types hidden,
**so that** the list is relevant to the music school SMS workflow.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a store record whose store type is 'S': it is eligible for the list.
- Given a store record of any other type: it is not listed.
- Given no search number is entered and the caller's store number is zero (the menu
  path): stores numbered zero are excluded from the list.

### US-003 | Select a Store and Return Its SMS Details

**As a** school administration user,
**I want** to select a store row and have its number, SMS phone, and SMS name passed
back,
**so that** the calling screen can use the store's SMS contact details.

**Priority:** P0 -- Must Have | **Confidence:** High for the return values; Low for
which rows actually display (see US-004)

#### Acceptance Criteria

- Given a row with 'X' in the selection column and Enter pressed: the module returns
  the store number, the store's SMS contact number, and the store's SMS name to the
  caller.
- Given the menu path (SST903CL): the controller itself does nothing further with the
  returned values.

### US-004 | Per-Store Access Restriction (Legacy)

**As a** school administration user,
**I want** the store list restricted to stores I may access,
**so that** I cannot view another school's store details.

**Priority:** P1 -- Should Have | **Confidence:** Low -- Unable to determine from
source code: the 29/02/2012 revision commented out the sales team/staff file (SCHUAL)
loop and the SGM527 per-store authority call and replaced them with a comparison
against the caller's store number; the row-display gate references a flag field not
declared in the staged source, so the effective display filter at runtime is Unable to
determine from source code.

#### Acceptance Criteria

- Given the current staged source: only the store-type 'S' filter and the caller-
  store exclusion (US-002) are provable.
- Given a row passing those filters: display additionally requires the (out-of-source)
  flag to equal 'Y'; that value is Unable to determine from source code.

### US-005 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (End): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

*End of SST903 User Stories.*

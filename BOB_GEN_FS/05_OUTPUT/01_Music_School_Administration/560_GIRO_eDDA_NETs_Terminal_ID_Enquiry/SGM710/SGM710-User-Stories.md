# SGM710 -- GIRO eDDA NETs Terminal ID Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Module: S560 | Menu Name: GIRO eDDA NETs Terminal ID Enquiry | Program: SGM710
Built: December 2026 | Standard: Business View v2

**Note:** This module has no controller CLP; the menu calls SGM710 directly. All
stories are derived from the staged sources SGM710.RPG and SGM710FM.DSPF.

---

### US-001 | List NETs Terminal ID Records

**As a** school administration user,
**I want to** list the NETs terminal ID records, optionally starting at a given
terminal ID,
**so that** I can see which terminals are configured for eDDA GIRO processing and
which store each is associated with.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("SCH eDDA NETs Terminal Id Enquiry"): the terminal ID search field
  (10 characters, default blank), and the terminal list are visible, with the date in
  the header.
- Given I enter a terminal ID and press Enter (or the change key): the list is
  repositioned at that terminal ID and shows records from that point forward.
- Given no terminal ID: the list starts at the first record in the file.
- Given a terminal ID with no matches: the list is empty (no detail records).
- Given each row: the NETs terminal ID, store number, store short name, printer
  identifier, created date (D-M-Y), created-by user, updated date (D-M-Y), and
  updated-by user are shown.

### US-002 | See the Store Associated with Each Terminal

**As a** school administration user,
**I want** to see which store each NETs terminal is linked to,
**so that** I can verify the terminal-to-store mapping for GIRO eDDA processing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a terminal record whose NETs ID is found in the POST terminal file (POSTEM):
  the store number and store short name are displayed.
- Given a terminal record whose NETs ID is NOT found in POSTEM: the store number and
  store short name display as blank.
- Given a terminal record whose school program group is 'SPM885': the store number
  and store short name are always blank (store resolution suppressed).

### US-003 | See Terminal Creation and Update Audit Information

**As a** school administration user,
**I want** to see who created and last updated each terminal record, and when,
**so that** I can trace changes and identify the responsible person.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a terminal record: the created date and updated date are displayed in
  day-month-year format.
- Given a terminal record: the created-by user ID and updated-by user ID are
  displayed.

### US-004 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (End): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

*End of SGM710 User Stories.*

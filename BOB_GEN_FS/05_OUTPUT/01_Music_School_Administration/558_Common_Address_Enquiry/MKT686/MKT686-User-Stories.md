# MKT686 -- Common Address Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Module: S558 | Menu Name: Common Address Enquiry | Program: MKT686 (Controller: MKT686CL)
Built: December 2026 | Standard: Business View v2

**Note:** The controller CLP calls MKT686 with nine blank variables and performs no
authentication. All stories are derived from the staged sources MKT686CL.CLP,
MKT686.RPG, and MKT686FM.DSPF.

---

### US-001 | Search Addresses by Postal Code

**As a** school administration user,
**I want to** search the address database by postal code,
**so that** I can pick the correct street address for a record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("Common Address Search"): the "Searching On.." line shows the
  active key, the postal code field is active, and the street name, block/house
  number, building name, and floor/unit fields are protected.
- Given I enter a postal code and press Enter: the address list starts at that postal
  code in the SingPost address database.
- Given a postal code with no matches: the list is empty (no detail records).
- Given each row: the street name, postal code, building name, block/house number,
  and floor/unit are shown.
- Given the Roll Keys: the next page of the list loads from the saved position.

### US-002 | Switch the Search Key (Currently Disabled)

**As a** school administration user,
**I want to** search by street name, block/house number, or building name as
alternatives to postal code,
**so that** I can find an address when I do not know the postal code.

**Priority:** P2 -- Could Have | **Confidence:** High that the code exists; the
feature is NOT operable in the staged source

#### Acceptance Criteria

- Given the staged source: the four keys (01 postal code, 02 street name, 03
  block/house number, 04 building name) are defined, with a toggle subroutine and an
  'X'-selectable key popup (SCRN4).
- Given Cmd04 (Search Key Field) or Cmd05 (Toggle Search): the corresponding handlers
  are commented out (column 7 '-'), so neither command changes the active key; only
  postal code is operable.
- Given the footer: the "Cmd04=SrchKeyField" and "Cmd05=ToggleSrch" hints are
  vestigial.

### US-003 | Filter by Floor/Unit and Postal Code (Caller-Supplied)

**As a** calling program,
**I want** to pass a floor/unit value and a postal code so the picker lists only
matching addresses,
**so that** the user is shown only addresses relevant to the data being entered.

**Priority:** P1 -- Should Have | **Confidence:** High for the parsing and floor/unit
comparison; the postal-code comparison as coded skips records whose file postal code
EQUALS the passed value (the inverse of the source note "stop go to next if postal
code <> pass in postal code") -- flagged as a source quirk

#### Acceptance Criteria

- Given A2 in the form "nn#ff-uuu" (number, '#', floor, '-', unit): the floor part and
  unit part are parsed at startup.
- Given a floor part: records are kept only if the file floor matches that part.
- Given a unit part (no floor part): records are kept only if the file unit matches
  that part.
- Given any of the above: as coded, records whose file postal code equals the passed
  postal code are also skipped (26/07/2019 change).
- Given the menu path (CLP): A2 and the postal code are blank, so no filtering
  applies.

### US-004 | Select an Address and Return Its Components

**As a** school administration user,
**I want** to select an address row and have the postal code and address components
passed back,
**so that** the calling screen can fill its address fields.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a row with 'X' in the selection column and Enter pressed: the module returns
  the row's postal code, block/house number plus street name, the composed
  floor/unit string, the building name, and a 'KG' command key.
- Given Cmd01 (Return): a 'KA' command key is returned and the module exits.
- Given any other non-blank selection: the mark is cleared and nothing is returned.

### US-005 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (Return): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

*End of MKT686 User Stories.*

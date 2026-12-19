# Licenses/Satellite School Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Licenses/Satellite School Enquiry** module (S555, primary
program SFC667). Roles are expressed in plain business terms. Each acceptance
criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S555 -- Licenses/Satellite School Enquiry |
| Primary Program | SFC667 (enquiry panel, OPM RPG) |
| Controller | SFC667CL (calls the panel with browse-all defaults 999/999; no auth program) |
| Batch chain | None (read-only panel) |
| Menu | Licenses/Satellite School Enquiry (screen title "Search Licensee/Satellite School") |
| Access Level | No auth program call in staged entry point; enforced by calling menu and IBM i object authority; per-user data filter via SFRUAL (user + franchise id authorisation) |
| Source Files | 01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry\ (SFC667CL.CLP, SFC667.RPG, SFC667FM.DSPF) |

---

## User Stories

### US-001 -- Search franchise (licensee/satellite) schools from a start point

**As a** franchise administration user
**I want to** search the licensee/satellite school records, optionally starting from
a particular franchise id or location
**so that** I can locate a franchise school in the system.

**Acceptance criteria**

1. Given the panel is open (browse-all mode from the staged controller), when I
   press Accept without a start point, then the list starts from the beginning of
   the franchise store file.
2. Given I enter a starting franchise id and location that exists, when I press
   Accept, then the list starts at that franchise.
3. Given I enter a starting franchise id/location that does not exist, when I press
   Accept, then the list is positioned from that key point onward (SETLL) and no
   error is raised.
4. Given the list is displayed, when I scroll the subfile, then each row shows the
   franchise id, school (location) number, description, short name and master
   location.
5. Given I press the roll keys, then the next page of the subfile is loaded.

**Source evidence:** SFC667.RPG NEWOPT and LDSFLE; SFC667FM.DSPF SCRN1/SCRN2/SCRN3.

### US-002 -- View the detail of a franchise school

**As a** franchise administration user
**I want to** open the detail screen for a listed franchise school
**so that** I can see its description, master location and audit information.

**Acceptance criteria**

1. Given I mark a listed row with 'I' (View Details), when I continue, then the
   detail screen shows the franchise id, description (from the franchise master),
   franchise school name, short name and master location.
2. Given the detail screen is displayed, when it is populated, then the created-by
   and last-updated-by user numbers are shown together with the resolved user names
   (school user file), and the create and last-update dates are shown in DD/MM/YYYY
   format with the times as recorded.
3. Given I press Cmd 01 (End) or Return on the detail screen, then I return to the
   list (or exit, per the key legend Cmd 01 = End on the detail screen).

**Source evidence:** SFC667.RPG DSPDTL (SFCSTR, SFCMST, SCHUSR, DAT507);
SFC667FM.DSPF SCRN4.

### US-003 -- Select a franchise school (select mode)

**As a** calling function that needs one franchise school
**I want to** invoke the search for a specific franchise and mark one row 'X'
**so that** the selected franchise id and location are returned to me.

**Acceptance criteria**

1. Given the panel is invoked with a specific (non-999) franchise id, when the list
   screen is shown, then the "X-Select Code" option is displayed.
2. Given I mark a listed row with 'X' in that mode, when I continue, then the
   selected franchise id and location are written to the panel's entry parameters
   and the program ends, returning the selection to the caller.
3. Given the panel is in browse-all mode (999/999), when I mark a row 'X', then the
   mark is cleared without effect (selection is not offered in this mode).

**Source evidence:** SFC667.RPG entry parameter handling (*IN72) and selection
block; SFC667CL.CLP defaults.

### US-004 -- See only the franchise schools I am authorised for

**As a** system user
**I want** the list to contain only the franchise schools my user number is
authorised for
**so that** I do not see franchise data outside my authorisation.

**Acceptance criteria**

1. Given my user number is resolved from the user preference file, when the list
   loads, then a franchise store row is shown only if an authorisation record
   exists in SFRUAL for my user number and that franchise id (010318 amendment).
2. Given no authorisation record exists for a franchise id, when the list loads,
   then that franchise store is not shown.
3. Given my user id has no user preference record, when the list loads, then my
   user number is zero and no franchise stores are shown.

**Source evidence:** SFC667.RPG initialisation (USERID, CHAIN MENUPRF) and LDSFLE
(CHAIN SFRUAL by user number + franchise id).

---

*End of SFC667 User Stories -- Business View v2.0, module S555.*

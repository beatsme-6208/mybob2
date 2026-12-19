# Music School Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Music School Enquiry** module (S554, primary program SGM685).
Roles are expressed in plain business terms. Each acceptance criterion is testable
and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S554 -- Music School Enquiry |
| Primary Program | SGM685 (enquiry panel, OPM RPG) |
| Controller | None staged for this module |
| Batch chain | None (read-only panel) |
| Menu | Music School Enquiry (screen title "School Enquiry -") |
| Access Level | No CLP wrapper -- no auth program call in the staged entry point; authorisation enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SGM685_Music_School_Enquiry\ (SGM685.RPG, SGM685FM.DSPF) |

---

## User Stories

### US-001 -- List music schools from a starting school number

**As a** school administration user
**I want to** see a list of the music schools, optionally starting from a particular
school number
**so that** I can quickly locate a school in the system.

**Acceptance criteria**

1. Given the panel is open, when I press Accept without a starting number, then the
   list starts from the first store in the store master.
2. Given I enter a starting school number that exists, when I press Accept, then the
   school name is echoed in the header and the list starts at that school.
3. Given I enter a starting school number that does not exist, when I press Accept,
   then no error is raised and the list starts from the beginning of the store
   master.
4. Given the list is loading, when a store has no store-extension record or its
   music-school flag (STBSCI) is not 'Y', then that store is not shown in the list.
5. Given the list is displayed, when I scroll the subfile, then each row shows the
   store number, store name, short name, region number, district and contact phone.

**Source evidence:** SGM685.RPG NEWOPT and LDSFLE; SGM685FM.DSPF SCRN1/SCRN2.

### US-002 -- View the full details of a music school

**As a** school administration user
**I want to** open the detail screen for a listed school
**so that** I can see its address, contact, manager and opening date.

**Acceptance criteria**

1. Given I mark a listed row with 'I' (View Details), when I continue, then the
   detail screen shows the store number, store name, short name, address lines 1-3,
   postal code, country code, telephone number, manager name, store bank account,
   warehouse, district and region number.
2. Given the detail screen is displayed, when the opening date is retrieved, then it
   is fetched through the date utility (DAT512, from the store's scene fields) and
   displayed in DD/MM/YYYY format (DAT507 conversion).
3. Given I press Cmd 01 (Return) on the detail screen, then I return to the list.

**Source evidence:** SGM685.RPG detail block (SEL 'I', CHAINTBLSTR, DAT512, DAT507,
EXFMT SCRN4); SGM685FM.DSPF SCRN4.

### US-003 -- End the enquiry

**As a** school administration user
**I want to** leave the enquiry at any time
**so that** I can return to my menu.

**Acceptance criteria**

1. Given I am on the list or the detail screen, when I press Cmd 01 (Return), then
   the program ends and control returns to the calling menu.

**Source evidence:** SGM685.RPG END tag; SGM685FM.DSPF SCRN3/SCRN4 key legend.

---

*End of SGM685 User Stories -- Business View v2.0, module S554.*

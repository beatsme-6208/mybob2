# Licenses/Satellite School Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Licenses/Satellite School Enquiry**
module (module S555, primary program SFC667). It is written in plain business
language for functional readers; program identifiers appear only where they are the
evidence source. Every rule is traceable to the staged source files listed in
Appendix B of the Functional Specification.

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Licenses/Satellite School Enquiry module (screen title "Search Licensee/
Satellite School"; program note "Franchise School Search") lets a user search the
franchise (licensee/satellite) school records. The controller SFC667CL calls the
panel SFC667 with a franchise ID and location, defaulting both to 999 (browse-all
mode). The user optionally enters a starting franchise ID / location and a company
name; a subfile lists the franchise stores from that point onward, restricted to the
stores the current user is authorised for (per the user-franchise authorisation
table SFRUAL, amendment 010318). Marking a row 'I' (View Details) shows the
franchise detail: franchise id, description (from the franchise master), franchise
school name, short name, master location, created by / date / time and last updated
by / date / time (user names resolved from the school user file, dates formatted by
DAT507). When the panel is invoked for a specific franchise (select mode), the
"X-Select Code" option is shown and marking a row 'X' passes the selected franchise
id/location back to the calling program. The legacy distinction between licensees
(id 1-99) and community clubs/centres (id 100-199) introduced in amendment 290115
is fully commented out in the staged source; no id-range filtering is applied in
this version. There is no background job, no report and no data update.

## 2. How to Access This Module

- Menu name: **Licenses/Satellite School Enquiry** (module S555).
- The staged controller SFC667CL contains **no authentication program call** (no
  SGM580 and no GETUSR); it simply calls the panel with the browse-all defaults
  (franchise id 999, location 999). Access is enforced by the calling menu and IBM
  i object authority; the per-user data filter is the SFRUAL authorisation check
  inside the panel.
- Screen title line: "Search Licensee/Satellite School".
- Operator key: Cmd 01 = End. Line selection: 'I' = View Details; 'X' = Select Code
  (shown only in select mode). Roll keys page the subfile (Rollup 03).

## 3. User Stories

Short list (full text in `SFC667-User-Stories.md`):

1. US-001 -- Search franchise (licensee/satellite) schools from a start point
2. US-002 -- View the detail of a franchise school
3. US-003 -- Select a franchise school (select mode)
4. US-004 -- See only the franchise schools I am authorised for

## 4. Business Rules

### BR-001: Two invocation modes -- browse-all and select
The controller SFC667CL calls the panel with franchise id 999 and location 999,
which the panel treats as browse-all mode: the list starts at the beginning of the
franchise store file and the "X-Select Code" option is not offered. When the panel
is invoked with a specific (non-999) franchise id, select mode is active: the list
is positioned at that franchise and the "X-Select Code" option is shown, allowing a
selection to be passed back to the caller.
Source: SFC667CL.CLP (&FID=999, &FLOC=999); SFC667.RPG entry parameter handling
(*IN72 set/cleared).

### BR-002: The user number is resolved from the user preference file
At start, the operating system user id (from the job descriptor string) is used to
chain the user preference file (MENUPRF); the user's number is taken from that
record (indicator raised when no preference record exists, in which case the user
number is zero). This user number drives the authorisation filter (BR-003).
Source: SFC667.RPG initialisation (USERID from *SDS, CHAIN MENUPRF).

### BR-003: Only franchise stores the user is authorised for are listed
For each franchise store record considered for the subfile, the panel chains the
user-franchise authorisation file (SFRUAL) by the user number and the record's
franchise id. A row is displayed only when an authorisation record exists for that
(user, franchise id) pair; otherwise the record is skipped. This is the 010318
amendment ("Change logic load authorise sch by user#").
Source: SFC667.RPG LDSFLE (CHAIN SFRUAL by INUSR#/SFLINO).

### BR-004: The list starts at the entered franchise
When a starting franchise id/location is entered, the franchise store file (SFCSTR)
is positioned by chain if the record exists, otherwise by SETLL at that key; the
subfile (14 rows of a 15-row area) is then filled by a forward read. The company
name header is blanked before positioning; when the starting chain fails, the
header field is reloaded from the file record whose contents are not defined after
a failed chain (on-screen effect: Unable to determine from source code).
Source: SFC667.RPG NEWOPT (CHAIN/SETLL SFCSTR); SFC667FM.DSPF SFLSIZ/SFLPAG.

### BR-005: A listed row can be opened for detail with 'I'
Marking a subfile row with 'I' (View Details) re-chains the franchise store record
by franchise id and location, then enriches the detail screen: the franchise master
(SFCMST, by franchise id) supplies the franchise description; the created-by and
last-updated-by user numbers are resolved to names in the school user file (SCHUSR);
the create and last-update dates are converted from YYYYMMDD to DD/MM/YYYY by DAT507
(times shown as entered).
Source: SFC667.RPG DSPDTL subroutine; SFC667FM.DSPF SCRN4.

### BR-006: In select mode, 'X' passes the selection back to the caller
In select mode (BR-001), marking a row 'X' writes the row's franchise id and
location into the program parameters (YFLINO/YFLOCN) and ends the program, so the
calling program receives the selected franchise. In browse-all mode the 'X' mark is
cleared without effect.
Source: SFC667.RPG selection block (SEL 'X' under *IN72).

### BR-007: The legacy id-range classification is disabled
Amendment 290115 introduced logic treating franchise ids 1-99 as licensees and
100-199 as community clubs/centres (controlling list start and inclusion). All of
that range-based logic is commented out in the staged source (01038C/29015C
markers); the current version applies no id-range filtering.
Source: SFC667.RPG commented blocks in NEWOPT and LDSFLE.

### BR-008: Paging and exit
The roll keys (Rollup 03 on the subfile control) load the next page; Cmd 01 (End)
sets the return indicator and ends the program.
Source: SFC667FM.DSPF (ROLLUP(03)); SFC667.RPG (Cmd03 handler, END tag).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SFC667CL calls SFC667 with franchise id and location, defaults 999/999] --> B[Resolve user number from MENUPRF by USERID]
    B --> C[MENUCTL header, system date via DAT508]
    C --> D{Invoked with specific franchise}
    D -->|no: 999/999| E[Browse-all mode, no X-Select option]
    D -->|yes| F[Select mode, X-Select option shown]
    E --> G[Enter optional start franchise id/location, company name]
    F --> G
    G --> H[NEWOPT: chain or SETLL franchise store file, load subfile page]
    H --> I[LDSFLE: forward read; keep rows with SFRUAL authorisation record for user and franchise id]
    I --> J{User action}
    J -->|Cmd 01 End| Z[End program]
    J -->|Roll keys| H
    J -->|New start point| G
    J -->|Mark row I View Details| K[Chain store record, enrich from SFCMST and SCHUSR, dates via DAT507]
    K --> L[Show franchise detail screen]
    L --> J
    J -->|Mark row X Select, select mode only| M[Write selected franchise id/location to parameters, end]
    M --> Z
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Line selection | 'I' (View Details) and, in select mode, 'X' (Select Code) are the accepted marks; any other character is cleared | Row mark cleared, no action (no specific message defined in the staged source) |
| V-02 | Starting franchise id/location | Optional; a key that does not exist positions the list with SETLL (or top) | No error; company name header handling per BR-004 |

No error message table is defined in the staged source (the line selection field
carries CHECK(ER); the message line is positioned by MSGLOC).

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Franchise Store | SFCSTR | Read (chain/SETLL/READ) -- list source and detail source |
| Franchise Master | SFCMST | Read (chain by franchise id) -- franchise description |
| User Franchise Authorization | SFRUAL | Read (chain by user number + franchise id) -- list filter |
| School User | SCHUSR | Read (chain by user number) -- created-by / updated-by names |
| User Preference | MENUPRF | Read (chain by user id) -- resolving the user number |
| Menu Control | MENUCTL | Read (chain key 1) -- screen header/footer |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SFC667CL | SFC667 | The panel | Available (staged, same folder) |
| SFC667 | DAT508 | System date with century for the header | Available (staged _SUBPROGRAMS / CTLSRC) |
| SFC667 | DAT507 | Date format conversion YYYYMMDD to DD/MM/YYYY (detail screen) | Available (staged _SUBPROGRAMS / CTLSRC) |

### Database Files Used

SFCSTR, SFCMST, SFRUAL, SCHUSR, MENUPRF, MENUCTL (all read). No updates, no work
files, no printer files. File layouts other than the fields referenced by the
staged RPG: Unable to determine from source code (DDS not staged).

## 9. Security and Authorization

The controller SFC667CL performs no authentication program call (it only calls the
panel with the browse-all defaults); the panel itself makes no SGM580/GETUSR call:
"No auth program call in the staged entry point; access is enforced by the calling
menu and IBM i object authority."
The module additionally applies a per-user data filter: the user number resolved
from the user preference file (MENUPRF) is combined with each franchise id and
chained against SFRUAL; only franchise stores with a matching authorisation record
are listed (010318 amendment). A user with no preference record (user number zero)
will have no matching authorisation rows and will see an empty list. The detail
screen exposes franchise master and audit (created/updated by) data to users who
can reach the module; protection depends on menu authority, object authority and
the SFRUAL filter.

## 10. Error Messages

No error message table is defined in the staged SFC667.RPG and no error message
texts are defined in SFC667FM.DSPF (the line selection field carries a CHECK(ER)
attribute; the message line is positioned by MSGLOC). Therefore: no module-specific
error messages -- Unable to determine from source code beyond what is stated here.

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| SFRUAL semantics | The authorisation table's record layout and maintenance path are not staged; its business meaning is documented from the usage (user number + franchise id inclusion filter). How authorisation rows are created: Unable to determine from source code. |
| User number dependency | The filter depends on the user having a MENUPRF record; users without one get user number zero and an empty list. |
| Id-range classification removed | The 290115 licensee (1-99) vs community club/centre (100-199) distinction is fully commented out; any report or menu that relied on that distinction now sees all authorised franchise stores together. |
| File layouts not staged | SFCSTR, SFCMST, SFRUAL, SCHUSR layouts are documented from RPG usage only; unused fields: Unable to determine from source code. |
| No completion/selection feedback | In select mode the selection is passed back silently (parameter update + return); any confirmation behaviour belongs to the calling program, which is not staged. |

## 12. Considerations for Modernisation

- Replace the per-row CHAIN SFRUAL filter with a single query joining the franchise
  store file to the authorisation table on (user, franchise id).
- Re-introduce the licensee vs community-club/centre distinction as an explicit
  type attribute if that business split is still required (the 290115 logic is
  currently dead code).
- Make the MENUPRF user-number resolution explicit (use the user id/profile
  directly) to avoid the empty-list behaviour for users without a preference record.
- The DAT508/DAT507 utility-call date display pattern repeats across panels; a
  shared date-formatting service would simplify migration.

---

*End of SFC667 Business Rules Wiki -- Business View v2.0, module S555.*
*Sources: 01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry\ (SFC667CL.CLP, SFC667.RPG, SFC667FM.DSPF).*

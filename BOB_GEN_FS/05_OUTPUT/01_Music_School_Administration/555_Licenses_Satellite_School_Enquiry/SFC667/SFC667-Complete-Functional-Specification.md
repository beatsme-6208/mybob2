# SFC667 -- Licenses/Satellite School Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 6 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 6 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Component Graph and Call Hierarchy](#6-component-graph-and-call-hierarchy)
7. [Input and Output Specification](#7-input-and-output-specification)
8. [Business Rules (Full)](#8-business-rules-full)
9. [User Stories (Full)](#9-user-stories-full)
9A. [Entity Relationship Diagram (Full)](#9a-entity-relationship-diagram-full)
10. [Data Files](#10-data-files)
11. [Technical Observations](#11-technical-observations)
12. [Appendix A -- Dependency Availability](#12-appendix-a---dependency-availability)
13. [Appendix B -- Staged Source Files](#13-appendix-b---staged-source-files)
14. [Appendix C -- Modification History](#14-appendix-c---modification-history)

---

## 1. Executive Summary

Module S555 is a read-only interactive search of the franchise (licensee/satellite)
school records. The controller SFC667CL calls the panel SFC667 with franchise id and
location defaulting to 999/999 (browse-all mode). The user optionally enters a
starting franchise id/location and company name; the subfile lists franchise stores
from that point onward, restricted to stores the current user is authorised for
(SFRUAL, keyed by user number resolved from MENUPRF plus franchise id; amendment
010318). 'I' opens the detail screen (franchise master description, school user
names for created/updated by, dates formatted by DAT507). When invoked with a
specific franchise (select mode), 'X' passes the selected franchise id/location back
to the caller. The 290115 licensee (id 1-99) vs community club/centre (id 100-199)
range logic is fully commented out in the staged source. No authentication program
call exists in the staged entry point; access is enforced by the calling menu and
IBM i object authority. There is no background job, no report and no data update.

## 2. Program Overview

| Item | Value |
|---|---|
| Module | S555 -- Licenses/Satellite School Enquiry |
| Primary program | SFC667 (search panel, OPM RPG; note "Franchise School Search") |
| Controller | SFC667CL (OPM CL; passes &FID=999, &FLOC=999 defaults; no auth) |
| Batch chain | None |
| Screen | SFC667FM (SCRN1 SFL control 15/14 with ROLLUP(03), SCRN2 subfile, SCRN3 keys, SCRN4 detail) |
| Auth | No auth program call in staged entry point; menu + object authority; per-user SFRUAL data filter |
| Creator | Janice Tay (TAYLH), 11/10/2006; amendments 290115, 010318 |

## 3. Functional Specification

3.1 The controller SFC667CL declares &FID and &FLOC (3-digit, value 999) and calls
SFC667 with both as parameters. The panel entry point receives YFLINO (franchise id)
and YFLOCN (location).

3.2 Initialisation: the user id is read from the job descriptor string (*SDS
positions 254-263) and MENUPRF is chained by user id; the user number (MENUSR) is
taken into INUSR# (zero, with indicator raised, when no preference record exists).
Mode: when both parameters are 999, browse-all mode is set (*IN72 off) and the list
starts at the top of SFCSTR; otherwise select mode is set (*IN72 on) and the list is
positioned at the given franchise id/location. MENUCTL is chained (key 1) for the
header/footer and DAT508 supplies the header date.

3.3 The user may enter a starting franchise id, location and company name (header
echo). On change (indicator 02) the panel re-positions SFCSTR (CHAIN if the exact
key exists, else SETLL at the key) and loads the first subfile page; the roll keys
(Rollup 03) load further pages. Subfile rows show franchise id (SFLINO), location
(SFLOCN), description (SFLOCD), short name (SFLOSN) and master location (SFMLOC)
plus the line selection field SEL.

3.4 Authorisation filter (010318): for each candidate row, SFRUAL is chained by the
user number (INUSR#) and the row's franchise id (SFLINO); the row is displayed only
when an authorisation record is found, otherwise it is skipped.

3.5 Detail (SEL = 'I'): SFCSTR is re-chained by franchise id/location; SFCMST is
chained by franchise id for the franchise description (SFFRDS); the created-by and
last-updated-by user numbers are chained in SCHUSR for the user names; the create
and last-update dates are converted YYYYMMDD to DD/MM/YYYY by DAT507 (times shown
as recorded). The detail screen shows franchise id, description, franchise school
name, short name, master location, created by (number + name), create date/time,
last updated by (number + name) and last update date/time.

3.6 Select mode (SEL = 'X' with *IN72 on): the row's franchise id and location are
written to the entry parameters YFLINO/YFLOCN and the program ends, returning the
selection to the caller. In browse-all mode an 'X' mark is cleared without effect.
Cmd 01 (End) ends the program from any screen.

## 4. Logical Application Structure

SFC667CL (controller)
- DCL &FID = 999, &FLOC = 999
- CALL SFC667 PARM(&FID &FLOC)
- (no auth program call)

SFC667 (panel)
- Entry: parameters YFLINO/YFLOCN; mode setup (*IN72); MENUPRF user number
- Initialisation: OPEN/CHAIN/CLOSE MENUCTL (key 1); CALL DAT508; EXSR NEWOPT
- Main loop: WRITESCRN3; EXFMT SCRN1; Cmd01 -> END; 02 -> NEWOPT; 03 -> LDSFLE
- NEWOPT -- position SFCSTR (CHAIN/SETLL at start key), load first page
- LDSFLE -- fill one subfile page, SFRUAL authorisation filter per row
- DSPDTL -- detail: SFCSTR, SFCMST, SCHUSR, DAT507 x2, EXFMT SCRN4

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

## 6. Component Graph and Call Hierarchy

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SFC667CL[SFC667CL controller] --> SFC667[SFC667 panel]
    SFC667 --> SFCSTR[SFCSTR franchise store]
    SFC667 --> SFCMST[SFCMST franchise master]
    SFC667 --> SFRUAL[SFRUAL user franchise auth]
    SFC667 --> SCHUSR[SCHUSR school user]
    SFC667 --> MENUPRF[MENUPRF user preference]
    SFC667 --> MENUCTL[MENUCTL]
    SFC667 --> DAT508
    SFC667 --> DAT507
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    ROOT[SFC667CL] --> P1[SFC667]
    P1 --> C1[DAT508]
    P1 --> C2[DAT507]
    P1 --> F1[SFCSTR read]
    P1 --> F2[SFCMST chain]
    P1 --> F3[SFRUAL chain]
    P1 --> F4[SCHUSR chain]
    P1 --> F5[MENUPRF chain]
    P1 --> F6[MENUCTL chain]
```

## 7. Input and Output Specification

### 7.1 Search screen (SFC667-1)

| Field | Type | Entry | Notes |
|---|---|---|---|
| Start at franchise id | 3-digit | Optional | Positions the list (CHAIN/SETLL) |
| Start at location | 3-digit | Optional | Part of the positioning key |
| Company name (header) | Alphanumeric | Optional/echo | Description of the starting franchise record |
| Subfile rows | -- | Output | Franchise id, school (location) number, description, short name, master location; line mark SEL |

Subfile: SFLSIZ 15, SFLPAG 14, ROLLUP(03). Operator keys: Cmd 01 = End. Line
selection: 'I' = View Details; 'X' = Select Code (select mode only, conditional
legend 72).

### 7.2 Detail screen (SFC667-2, SCRN4)

Read-only display: franchise id, description (SFCMST), franchise school name, short
name, master location, created by (user number + name), create date (DD/MM/YYYY) and
time, last updated by (user number + name), last update date (DD/MM/YYYY) and time.
Key legend: Cmd 01 = Return.

### 7.3 Output

No printer output. No files updated. In select mode the selected franchise
id/location are returned through the program parameters.

## 8. Business Rules (Full)

### BR-001: Two invocation modes -- browse-all and select
The controller SFC667CL calls the panel with franchise id 999 and location 999,
which the panel treats as browse-all mode: the list starts at the beginning of the
franchise store file and the "X-Select Code" option is not offered. When the panel
is invoked with a specific (non-999) franchise id, select mode is active: the list
is positioned at that franchise and the "X-Select Code" option is shown, allowing a
selection to be passed back to the caller.
Source: SFC667CL.CLP; SFC667.RPG entry parameter handling.

### BR-002: The user number is resolved from the user preference file
At start, the operating system user id (from the job descriptor string) is used to
chain the user preference file (MENUPRF); the user's number is taken from that
record (indicator raised when no preference record exists, in which case the user
number is zero). This user number drives the authorisation filter (BR-003).
Source: SFC667.RPG initialisation.

### BR-003: Only franchise stores the user is authorised for are listed
For each franchise store record considered for the subfile, the panel chains the
user-franchise authorisation file (SFRUAL) by the user number and the record's
franchise id. A row is displayed only when an authorisation record exists for that
(user, franchise id) pair; otherwise the record is skipped. This is the 010318
amendment ("Change logic load authorise sch by user#").
Source: SFC667.RPG LDSFLE.

### BR-004: The list starts at the entered franchise
When a starting franchise id/location is entered, SFCSTR is positioned by chain if
the record exists, otherwise by SETLL at that key; the subfile (14 rows of a
15-row area) is then filled by a forward read. The company name header is blanked
before positioning; when the starting chain fails, the header field is reloaded
from the file record whose contents are not defined after a failed chain (on-screen
effect: Unable to determine from source code).
Source: SFC667.RPG NEWOPT; SFC667FM.DSPF.

### BR-005: A listed row can be opened for detail with 'I'
Marking a subfile row with 'I' (View Details) re-chains the franchise store record
by franchise id and location, then enriches the detail screen: SFCMST (by franchise
id) supplies the franchise description; the created-by and last-updated-by user
numbers are resolved to names in SCHUSR; the create and last-update dates are
converted from YYYYMMDD to DD/MM/YYYY by DAT507 (times shown as entered).
Source: SFC667.RPG DSPDTL; SFC667FM.DSPF SCRN4.

### BR-006: In select mode, 'X' passes the selection back to the caller
In select mode (BR-001), marking a row 'X' writes the row's franchise id and
location into the program parameters (YFLINO/YFLOCN) and ends the program, so the
calling program receives the selected franchise. In browse-all mode the 'X' mark is
cleared without effect.
Source: SFC667.RPG selection block.

### BR-007: The legacy id-range classification is disabled
Amendment 290115 introduced logic treating franchise ids 1-99 as licensees and
100-199 as community clubs/centres (controlling list start and inclusion). All of
that range-based logic is commented out in the staged source (01038C/29015C
markers); the current version applies no id-range filtering.
Source: SFC667.RPG commented blocks in NEWOPT and LDSFLE.

### BR-008: Paging and exit
The roll keys (Rollup 03 on the subfile control) load the next page; Cmd 01 (End)
sets the return indicator and ends the program.
Source: SFC667FM.DSPF; SFC667.RPG.

## 9. User Stories (Full)

### US-001 -- Search franchise (licensee/satellite) schools from a start point
As a franchise administration user I want to search the licensee/satellite school
records, optionally starting from a particular franchise id or location, so that I
can locate a franchise school in the system.

Acceptance criteria:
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

### US-002 -- View the detail of a franchise school
As a franchise administration user I want to open the detail screen for a listed
franchise school so that I can see its description, master location and audit
information.

Acceptance criteria:
1. Given I mark a listed row with 'I' (View Details), when I continue, then the
   detail screen shows the franchise id, description (from the franchise master),
   franchise school name, short name and master location.
2. Given the detail screen is displayed, when it is populated, then the created-by
   and last-updated-by user numbers are shown together with the resolved user names
   (school user file), and the create and last-update dates are shown in DD/MM/YYYY
   format with the times as recorded.
3. Given I press Cmd 01 (End) or Return on the detail screen, then I return to the
   list (or exit, per the key legend).

### US-003 -- Select a franchise school (select mode)
As a calling function that needs one franchise school I want to invoke the search
for a specific franchise and mark one row 'X' so that the selected franchise id and
location are returned to me.

Acceptance criteria:
1. Given the panel is invoked with a specific (non-999) franchise id, when the list
   screen is shown, then the "X-Select Code" option is displayed.
2. Given I mark a listed row with 'X' in that mode, when I continue, then the
   selected franchise id and location are written to the panel's entry parameters
   and the program ends, returning the selection to the caller.
3. Given the panel is in browse-all mode (999/999), when I mark a row 'X', then the
   mark is cleared without effect.

### US-004 -- See only the franchise schools I am authorised for
As a system user I want the list to contain only the franchise schools my user
number is authorised for so that I do not see franchise data outside my
authorisation.

Acceptance criteria:
1. Given my user number is resolved from the user preference file, when the list
   loads, then a franchise store row is shown only if an authorisation record
   exists in SFRUAL for my user number and that franchise id (010318 amendment).
2. Given no authorisation record exists for a franchise id, when the list loads,
   then that franchise store is not shown.
3. Given my user id has no user preference record, when the list loads, then my
   user number is zero and no franchise stores are shown.

## 9A. Entity Relationship Diagram (Full)

### 9A.1 Entity Overview

| Business entity | Physical file | Role in module |
|---|---|---|
| Franchise Store | SFCSTR | List source and detail source (franchise id + location) |
| Franchise Master | SFCMST | Franchise description (chained by franchise id) |
| User Franchise Authorization | SFRUAL | List filter: (user number, franchise id) inclusion records |
| School User | SCHUSR | Created-by / last-updated-by user names |
| User Preference | MENUPRF | Resolving the user number from the user id |
| Menu Control | MENUCTL | Screen header/footer (chain key 1) |

### 9A.2 ERD Diagram

> **Figure 4 -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE_MASTER ||--o{ FRANCHISE_STORE : "one master per franchise id"
    FRANCHISE_STORE ||--o{ USER_FRANCHISE_AUTHORIZATION : "authorisation rows per franchise"
    USER_PREFERENCE ||--o{ USER_FRANCHISE_AUTHORIZATION : "user number of authorisation rows"
    SCHOOL_USER ||--o{ FRANCHISE_STORE : "created by and updated by user"
    SCHOOL_USER ||--|| USER_PREFERENCE : "same user population"
    MENU_CONTROL ||--|| SCREEN_HEADER : "chain key 1"
```

### 9A.3 Key Design Notes

- Read-only module; per-row CHAIN SFRUAL is the data-scoping mechanism.
- Two invocation modes (browse-all 999/999 vs select) are driven by the entry
  parameters; the "X-Select Code" legend is conditional on select mode (*IN72).
- The 290115 id-range logic is fully commented out (dead code).

## 10. Data Files

| File | Type | Access | Used by |
|---|---|---|---|
| SFCSTR | PF | Read (chain/SETLL/READ) | SFC667 |
| SFCMST | PF | Read (chain by franchise id) | SFC667 (detail) |
| SFRUAL | PF | Read (chain by user number + franchise id) | SFC667 (list filter) |
| SCHUSR | PF | Read (chain by user number) | SFC667 (detail) |
| MENUPRF | PF | Read (chain by user id) | SFC667 (initialisation) |
| MENUCTL | PF | Read (chain key 1) | SFC667 |

No updates, no work files, no printer files.

## 11. Technical Observations

1. **No authentication program call.** SFC667CL only declares the 999/999 defaults
   and calls the panel; the panel makes no SGM580/GETUSR call. Access is enforced by
   the calling menu and IBM i object authority, plus the per-user SFRUAL data
   filter inside the panel.
2. **SFRUAL semantics.** The authorisation filter chains SFRUAL by (user number from
   MENUPRF, franchise id); only rows with a matching record are shown. The table's
   layout and maintenance path are not staged: Unable to determine from source code.
   Users without a MENUPRF record get user number zero and see no rows.
3. **Dead code (290115/09075 range logic).** The licensee (id 1-99) vs community
   club/centre (id 100-199) classification logic is fully commented out (01038C and
   29015C markers) in both NEWOPT and LDSFLE; it has no effect in this version.
4. **Header description after failed chain.** In NEWOPT, when the starting key chain
   fails, the company-name header is MOVEL'd from the file record whose contents are
   not defined after a failed chain; the on-screen effect: Unable to determine from
   source code.
5. **No error messages defined.** Neither SFC667.RPG nor SFC667FM.DSPF defines an
   error message table; the SEL field carries CHECK(ER) and MSGLOC(24) positions the
   message line.
6. **Amendment markers.** 290115 and 010318 appear in the RPG header history;
   01038C/01038F markers identify the March-2008 changes (MENUPRF/SFRUAL file
   specs and the user-number filter); 09075C markers belong to the older range
   logic now commented out.

## 12. Appendix A -- Dependency Availability

| Dependency | Called by | Availability |
|---|---|---|
| SFC667 | SFC667CL | Available (staged, same folder) |
| DAT508 | SFC667 | Available (staged _SUBPROGRAMS / CTLSRC) |
| DAT507 | SFC667 | Available (staged _SUBPROGRAMS / CTLSRC) |

Database files (all read): SFCSTR, SFCMST, SFRUAL, SCHUSR (staged status: Not found
in staging -- layouts documented from usage), MENUPRF (staged, MENUPRF.pf), MENUCTL
(staged, MENUCTL.pf). No CLP utilities, report programs or batch programs involved.

## 13. Appendix B -- Staged Source Files

| File | Path |
|---|---|
| SFC667CL.CLP | 01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry\ |
| SFC667.RPG | 01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry\ |
| SFC667FM.DSPF | 01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry\ |

## 14. Appendix C -- Modification History

As recorded in the staged source:

| Date | By | Description |
|---|---|---|
| 11/10/2006 | Janice Tay (TAYLH) | Program created -- Franchise School Search (SFC667 + SFC667CL) |
| 290115 | TAYLH | Change logic licensee from 1 to 99; Community Club/Centre from 100 to 199 (range logic later fully commented out, see Technical Observations) |
| 010318 | TAYLH | Change logic load authorise sch by user# -- per-row SFRUAL authorisation filter by user number and franchise id |

---

*End of SFC667 Complete Functional Specification -- Business View v2.0, module S555.*

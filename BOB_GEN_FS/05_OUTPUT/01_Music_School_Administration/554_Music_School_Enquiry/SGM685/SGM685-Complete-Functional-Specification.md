# SGM685 -- Music School Enquiry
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

Module S554 is a read-only interactive enquiry. The user optionally enters a
starting school (store) number; a subfile then lists stores from that point onward
that carry the music-school flag (TBLSTX.STBSCI = 'Y'), showing store number, name,
short name, region, district and phone. Marking a row 'I' opens a detail screen with
the full store record (address, postal code, country, telephone, manager, bank
account, warehouse, district, region) and the store opening date retrieved through
the date utility DAT512 from the store's scene fields and formatted DD/MM/YYYY by
DAT507. Cmd 01 ends the program. No controller (CLP) is staged for this module; the
staged entry point contains no authentication program call, and access is enforced
by the calling menu and IBM i object authority. There is no background job, no
report and no data update.

## 2. Program Overview

| Item | Value |
|---|---|
| Module | S554 -- Music School Enquiry |
| Primary program | SGM685 (enquiry panel, OPM RPG) |
| Controller | None staged for this module |
| Batch chain | None |
| Screen | SGM685FM (SCRN1 SFL control, SCRN2 subfile 14/13, SCRN3 keys, SCRN4 detail) |
| Auth | No auth program call in staged entry point; menu + object authority |
| Creator | Janice Tay (TAYLH), 07/06/2012 (screen DDS predates this, 1991, VINCENT) |

## 3. Functional Specification

3.1 Initialisation: the menu control file is chained (key 1) for the header/footer;
the system date with century is retrieved by DATE10 into the header date field; the
first subfile page is loaded.

3.2 The user may enter a starting school number (WTRNUM). On change (indicator 02)
the panel re-positions: if the number exists it is chained (store name echoed in the
header) and the read starts with SETLL at that number; otherwise the read starts at
the top of the store master.

3.3 Subfile loading (LDSFLE): a forward READ of TBLSTR; for each store, TBLSTX is
chained by store number and the row is written to the subfile only when the chain
succeeds and STBSCI = 'Y'. Row fields: STRNUM, STRNAM, STSHRT, STRDST, REGNUM,
STPHON, plus the line selection field SEL.

3.4 Detail (SEL = 'I'): the store is re-chained in TBLSTR by its store number (YTRNUM
on the row). If found, the opening date is computed: DAT512 is called with the store
scene fields (STSCEN, STSDAT) returning the date, then DAT507 converts it from YYYYMM
DD to DD/MM/YYYY for display (VTSDAT). The detail screen (SCRN4) shows STRNUM,
STRNAM, STADD1-3, STZIP, STCNTR, STPHON, STMNGR, STSHRT, VTSDAT, STRWHS, STRDST,
REGNUM, STBACT.

3.5 Cmd 01 (Return) ends the program (LR set, RETRN).

## 4. Logical Application Structure

SGM685 (panel)
- Initialisation: OPEN/CHAIN/CLOSE MENUCTL (key 1); CALL DATE10; EXSR NEWOPT
- Main loop: WRITESCRN3; EXFMT SCRN1; Cmd01 -> END; indicator 02 (change) -> NEWOPT
- NEWOPT -- position store master (CHAIN/SETLL at start number), load first page
- LDSFLE -- fill one subfile page with STBSCI = 'Y' stores
- Detail block -- SEL 'I': CHAIN TBLSTR, CALL DAT512, CALL DAT507, EXFMT SCRN4

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SGM685] --> B[MENUCTL header, system date via DATE10]
    B --> C[Enter optional starting school number]
    C --> D[NEWOPT: chain store master at start number, SETLL, load subfile page]
    D --> E[LDSFLE: forward read store master; keep rows with TBLSTX STBSCI flag Y]
    E --> F{User action}
    F -->|Cmd 01 Return| Z[End program]
    F -->|New start number| C
    F -->|Mark row I View Details| G[Chain store master by store number]
    G --> H[DAT512 retrieve opening date from scene fields]
    H --> I[DAT507 format date YYYYMMDD to DDMMYYYY]
    I --> J[Show store detail screen SCRN4]
    J --> F
```

## 6. Component Graph and Call Hierarchy

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SGM685[SGM685 panel] --> TBLSTR[TBLSTR store master]
    SGM685 --> TBLSTX[TBLSTX store extension]
    SGM685 --> MENUCTL[MENUCTL]
    SGM685 --> DATE10
    SGM685 --> DAT512
    SGM685 --> DAT507
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    ROOT[SGM685] --> C1[DATE10]
    ROOT --> C2[DAT512]
    ROOT --> C3[DAT507]
    ROOT --> F1[TBLSTR read]
    ROOT --> F2[TBLSTX chain]
    ROOT --> F3[MENUCTL chain]
```

## 7. Input and Output Specification

### 7.1 List screen (SGM685-1)

| Field | Type | Entry | Notes |
|---|---|---|---|
| Start at School Number | 3-digit | Optional | Positions the list (CHAIN if found, else SETLL/top) |
| Subfile rows | -- | Output | Store number, store name, short name, region, district, phone; line mark SEL |

Subfile: SFLSIZ 14, SFLPAG 13. Operator key: Cmd 01 = Return. Line selection:
'I' = View Details.

### 7.2 Detail screen (SGM685-2 area, SCRN4)

Read-only display: store number, store name, short name, address lines 1-3, postal
code, country code, telephone number, manager name, store bank account, warehouse,
district, region number, date opened (VTSDAT).

### 7.3 Output

No printer output. No files updated.

## 8. Business Rules (Full)

### BR-001: Only stores flagged as music schools appear in the list
The subfile is built by a forward read of the store master (TBLSTR); for each store
the store extension master (TBLSTX) is chained by store number, and the row is
displayed only when the extension flag STBSCI equals 'Y'. All other stores are
skipped. The flag is the music-school indicator for this module; the flag label
itself is not defined in the staged source (TBLSTX DDS not staged).
Source: SGM685.RPG LDSFLE subroutine.

### BR-002: The list starts at the entered school number
When a starting school number is entered, the store master is positioned by chain if
the store exists (the store name is echoed on the header), and the read starts with
SETLL at that number; otherwise the read starts from the beginning of the file. The
subfile shows 13 rows per page of a 14-row area, filling the page by continuing the
forward read.
Source: SGM685.RPG NEWOPT; SGM685FM.DSPF SFLSIZ/SFLPAG.

### BR-003: A listed row can be opened for detail with 'I'
Marking a subfile row with 'I' (View Details) causes the store to be re-chained in
the store master by its store number; the detail screen then displays the store's
name, short name, address lines 1-3, postal code, country code, telephone, manager
name, store bank account, warehouse number, district, region number, and the store
opening date.
Source: SGM685.RPG detail block; SGM685FM.DSPF SCRN4.

### BR-004: The store opening date is retrieved through the date utility
For the detail screen, the program calls DAT512 passing the store's scene fields
(STSCEN, STSDAT), returning the opening date into the working date field; the date
is then converted from YYYYMMDD to DD/MM/YYYY by DAT507 for display.
Source: SGM685.RPG detail block (CALL DAT512; CALL DAT507 YMD-to-DMY into VTSDAT).

### BR-005: No background work, no updates
The module performs reads only: there are no output files, no batch submission and
no update/delete operations anywhere in the staged source.
Source: SGM685.RPG (read-only operations throughout).

### BR-006: Cmd 01 ends the program
The only operator key is Cmd 01 (Return), which sets the return indicator and ends
the program.
Source: SGM685.RPG END tag; SGM685FM.DSPF SCRN3.

## 9. User Stories (Full)

### US-001 -- List music schools from a starting school number
As a school administration user I want to see a list of the music schools,
optionally starting from a particular school number, so that I can quickly locate a
school in the system.

Acceptance criteria:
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

### US-002 -- View the full details of a music school
As a school administration user I want to open the detail screen for a listed school
so that I can see its address, contact, manager and opening date.

Acceptance criteria:
1. Given I mark a listed row with 'I' (View Details), when I continue, then the
   detail screen shows the store number, store name, short name, address lines 1-3,
   postal code, country code, telephone number, manager name, store bank account,
   warehouse, district and region number.
2. Given the detail screen is displayed, when the opening date is retrieved, then it
   is fetched through the date utility (DAT512, from the store's scene fields) and
   displayed in DD/MM/YYYY format (DAT507 conversion).
3. Given I press Cmd 01 (Return) on the detail screen, then I return to the list.

### US-003 -- End the enquiry
As a school administration user I want to leave the enquiry at any time so that I
can return to my menu.

Acceptance criteria:
1. Given I am on the list or the detail screen, when I press Cmd 01 (Return), then
   the program ends and control returns to the calling menu.

## 9A. Entity Relationship Diagram (Full)

### 9A.1 Entity Overview

| Business entity | Physical file | Role in module |
|---|---|---|
| Store Master | TBLSTR | List source and detail source (keyed by store number) |
| Store Extension | TBLSTX | Keyed by store number; STBSCI flag determines list inclusion |
| Menu Control | MENUCTL | Screen header/footer (chain key 1) |

### 9A.2 ERD Diagram

> **Figure 4 -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o| STORE_EXTENSION : "one extension row per store"
    STORE_EXTENSION }o--|| STORE_MASTER : "STBSCI music-school flag"
    MENU_CONTROL ||--|| SCREEN_HEADER : "chain key 1"
```

### 9A.3 Key Design Notes

- Read-only module: CHAIN/SETLL/READ on TBLSTR, CHAIN on TBLSTX; no work files, no
  updates, no printer files.
- The subfile is filled by a forward read with the STBSCI filter applied row by row.
- The opening date is computed by DAT512 from the store's scene fields and formatted
  by DAT507.

## 10. Data Files

| File | Type | Access | Used by |
|---|---|---|---|
| TBLSTR | PF | Read (chain/SETLL/READ) | SGM685 |
| TBLSTX | PF | Read (chain by STRNUM) | SGM685 |
| MENUCTL | PF | Read (chain key 1) | SGM685 |

## 11. Technical Observations

1. **No controller staged.** The calling chain (menu option to SGM685) is not in
   staging; how the panel is invoked and any parameter passing: Unable to determine
   from source code. The staged entry point SGM685 makes no SGM580/GETUSR call.
2. **TBLSTX not staged.** The store extension layout is documented from usage only
   (STRNUM key, STBSCI flag); the formal label of STBSCI: Unable to determine from
   source code.
3. **No error messages defined.** Neither SGM685.RPG nor SGM685FM.DSPF defines an
   error message table; the SEL field carries CHECK(ER) and MSGLOC(24) positions the
   message line, but no module-specific messages exist.
4. **Legend/behaviour mismatch.** SCRN3 shows "Roll Keys to Page", but no ROLLUP
   keyword is defined on the SFL control and no Cmd03 handling exists in the RPG
   (contrast SFC667, which defines ROLLUP(03) and handles Cmd03). Page navigation
   beyond the 13-row page in this version: Unable to determine from source code.
5. **Sensitive fields on screen.** The detail screen displays the store bank account
   (STBACT) and manager name (STMNGR) to any user reaching the module; protection
   depends on menu and object authority.
6. **Amendment marker.** A 01026C marker is present in the date-initialisation block
   (Z-ADD0 INDATE); the rest of the program carries no dated amendments beyond the
   creation header.

## 12. Appendix A -- Dependency Availability

| Dependency | Called by | Availability |
|---|---|---|
| DATE10 | SGM685 | Available (CTLSRC) |
| DAT512 | SGM685 | Available (staged in _SUBPROGRAMS) |
| DAT507 | SGM685 | Available (staged _SUBPROGRAMS / CTLSRC) |

No report programs, no CLP utilities (MBRGET/ADDMBR/ZAPMBR) and no batch programs
are involved.

## 13. Appendix B -- Staged Source Files

| File | Path |
|---|---|
| SGM685.RPG | 01_SOURCE_FILE\SGM685_Music_School_Enquiry\ |
| SGM685FM.DSPF | 01_SOURCE_FILE\SGM685_Music_School_Enquiry\ |

No CLP staged for this module.

## 14. Appendix C -- Modification History

As recorded in the staged source:

| Date | By | Description |
|---|---|---|
| 07/06/2012 | Janice Tay (TAYLH) | Program created -- Music School Enquiry |
| 01026 | (marker) | Date-initialisation block amendment marker (01026C) |
| 1991 | VINCENT | Screen DDS (SGM685FM) original, per DDS timestamps |

---

*End of SGM685 Complete Functional Specification -- Business View v2.0, module S554.*

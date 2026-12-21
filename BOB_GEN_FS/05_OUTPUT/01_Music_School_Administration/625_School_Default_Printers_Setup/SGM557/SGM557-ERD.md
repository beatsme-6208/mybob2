# School Default Printers Setup
## Entity Relationship Diagram (Business View)
> **Module:** School Default Printers Setup (SGM557CL / SGM557)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SCHTEM, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Terminal Program Setup | SCHTEM | Terminal ID + Program Name | The records maintained by this module (read here, written via SGM558) |
| Menu Control | MENUCTL | Control key 1 | Screen control ID and control text (read-only) |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MENU_CONTROL ||--o{ TERMINAL_PROGRAM_SETUP : "provides screen control values to"

    MENU_CONTROL {
        string ControlID
        string ControlScreenText
    }
    TERMINAL_PROGRAM_SETUP {
        string TerminalID
        string ProgramName
    }
```

## 3. Entity Definitions

### 3.1 Terminal Program Setup (SCHTEM)

The master maintained by this module. Each record associates a terminal (default
printer) identifier with a program name. Other staged modules read this file to
decide which functions are enabled for a given terminal and program.

| Field | Type | Business meaning |
|---|---|---|
| Terminal ID (SCHTID) | Char 10 | The terminal / default printer identifier (key part 1) |
| Program Name (SCHPPG) | Char 8 | The program associated with the terminal (key part 2) |
| (additional fields) | -- | The file carries further fields that other modules use (for example a secondary program reference and date/updated-by fields seen in SGM710 and SPM890), but this module does not reference them and the file DDS is not staged: "Unable to determine from source code." |

Access in this module: keyed (K) disk file. Operations used: CHAIN (existence
checks), SETLL/READ (first record), SETGT/READP (last record). All writes are
performed by program SGM558, never directly by SGM557.

### 3.2 Menu Control (MENUCTL)

Shared system control file (always available in CTLSRC). Record key 1 is chained at
start-up and supplies the on-screen control ID and control screen text.

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Control ID (CTLCTR) | Char | Displayed at screen line 1 (identifies the menu/control set) |
| Control screen text (CTLSCR) | Char | Displayed at screen line 21 (standard control-line text) |

A missing control record sets an internal indicator that is not checked; the module
continues.

## 4. Relationship Descriptions

- **MENU_CONTROL -- TERMINAL_PROGRAM_SETUP:** a display-level coupling only. The
  single menu control record supplies the screen header values shown while the user
  maintains terminal program setup records. There is no data dependency between the
  two files: control values do not affect which setup records exist or may be saved.
- **TERMINAL_PROGRAM_SETUP (intra-entity):** the key is the combination of Terminal
  ID and Program Name, so one terminal may carry several program associations, and
  the same program may appear under several terminals. The roll keys navigate the
  file in this key order (first record / last record).
- **Program-to-entity coupling (informational):** program SGM558 is the only
  writer of TERMINAL_PROGRAM_SETUP in this module; SGM559 and SGM563 read or list
  the master from outside SGM557 (their sources are not staged: "Unable to
  determine from source code.").

## 5. Key Design Notes

- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- SGM557 itself is read-only against both files; all persistence is delegated to
  SGM558, so the write side of the TERMINAL_PROGRAM_SETUP entity is outside the
  staged source of this module.
- The module is a single-record maintenance screen (no subfile, no batch): the
  "list" of records exists only in the physical file, not in-session.
- Other staged modules (SOE520, SGM710, SST734, SST934, SPM890) consume SCHTEM,
  confirming that this module's records gate downstream behaviour; those consumers
  are out of scope of this ERD.

## 6. Known Gaps and Migration Notes

- The SCHTEM file definition (DDS) is not staged; only the two key fields are
  evidenced by this module's source. A migration must recover the full layout from
  the live system or from the consumer modules.
- SGM558 (writer), SGM559 (searcher) and SGM563 (list reporter) are not staged;
  their read/write semantics against TERMINAL_PROGRAM_SETUP are "Unable to
  determine from source code."
- MENUCTL is a shared CTLSRC file; its layout is known from the staged display file
  references only (control ID, control screen text).

## 7. Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 | diagrams/fig4_erd.jpg |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD from staged source (S601-S765 batch) |

# Process Licensee Monthly Data - Entity Relationship Diagram

**Menu Function:** 674 - Process Licensee Monthly Data
**Primary Program:** SFC707
**Document Type:** Entity Relationship Document (Business View)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

---

## Table of Contents

1. [Purpose And Scope](#1-purpose-and-scope)
2. [Entity Overview](#2-entity-overview)
3. [Entity Relationship Diagram](#3-entity-relationship-diagram)
4. [Entity Definitions](#4-entity-definitions)
5. [Relationships And Cardinality](#5-relationships-and-cardinality)
6. [Key Design Notes](#6-key-design-notes)
7. [Data Gaps And Missing Definitions](#7-data-gaps-and-missing-definitions)
8. [Diagram Index And Version History](#8-diagram-index-and-version-history)

---

## 1. Purpose And Scope

This document describes the data that the Process Licensee Monthly Data
function reads. The function is a submission gate: it reads seven files to
decide whether a monthly licensee run may be released to the batch queue, and
it writes nothing.

The diagram therefore models the read side of the monthly licensee cycle -
who the licensee is, who may run it, whether the month's data exists, whether
the month has already been run, and whether the payroll cut-off has passed.

The files that the submitted batch job SFC702JQ writes are outside the scope of
this document because that program's source is not available in this repository.

Two of the file definitions shown here come from DDS source that is present in
this repository (MENUCTL and SGMTRD, and the job queue options file as seen
through MENU16). The remaining four have no DDS in this repository; their
content is inferred from how this program uses them and is marked accordingly.

---

## 2. Entity Overview

| Entity | Physical file | Business meaning | Key used by this module | Access | Definition source |
|---|---|---|---|---|---|
| System menu control | MENUCTL | Supplies the banner and footer captions shown on every screen | Record number 1 | Read | DDS available |
| Job queue options | OPTIONS | Maps a menu option number to the batch queue that job submissions should use | Option 8228 | Read, through program MENU16 | Inferred from MENU16 |
| Licensee master | SFCMST | The licensee trading names on the system | Licensee number | Read | Inferred from usage |
| User licensee authorisation | SFRUAL | Which licensee a user is linked to, and therefore allowed to run | User licensee number plus licensee number | Read | Inferred from usage |
| Payroll and royalty calendar | SGMTRD | The payroll and royalty processing day for each processing month | Processing yr/mth | Read | DDS available |
| Licensee month processed log | SFLPRD | Proof that a licensee has already been processed for a month | Month plus licensee | Read | Inferred from usage |
| Licensee royalty detail ledger | SFRDTLL2 | The captured monthly licensee detail records that a run works from | Status plus month plus licensee | Read | Inferred from usage |

There is no entity that this function writes.

Two further boxes appear in the diagram for completeness. They are not physical
files and hold no rows: PANEL is the panel SCRN1 together with the values it
collects, and BATCHJOB is the request the controller places on the batch queue.
They are drawn because the values the user enters are what travel from the
screen into the submitted job, and that movement is the whole point of the
function.

---

## 3. Entity Relationship Diagram

```mermaid
erDiagram
    MENUCTL ||--|{ PANEL : "supplies banner and footer text"
    OPTIONS ||--o{ BATCHJOB : "supplies the target batch queue"
    SFCMST ||--o{ SFRUAL : "is authorised to users"
    SFCMST ||--o{ SFRDTLL2 : "owns monthly detail rows"
    SFCMST ||--o{ SFLPRD : "is processed month by month"
    SGMTRD ||--o{ SFLPRD : "sets the cut-off day"

    MENUCTL {
        char CTLNAM "system name"
        char CTLCTR "system name centred"
        char CTLSHT "short name"
        char CTLSCR "screen name"
        char CTLUS1 "fastpath user 01"
    }
    OPTIONS {
        dec CTLQS "menu option number"
        char CTLQDS "description"
        char CTLQST "status"
        char CTLQNV "queue name value"
        char CTLQED "queue element descriptor"
        char CTLQAL "resolved queue name"
    }
    SFCMST {
        dec WFID "licensee number"
        char SFFRDS "licensee name"
    }
    SFRUAL {
        dec INNUMB "user licensee number"
        dec WFID "licensee number"
    }
    SGMTRD {
        dec SGMYMN "processing yr mth"
        dec SGMPRD "payroll processing day"
        dec SGMRYD "royalty processing day"
        char SGMDSC "description"
        dec SGMCDT "creation date"
        dec SGMUDT "updated date"
    }
    SFLPRD {
        dec YYMM "processing yr mth"
        dec WFID "licensee number"
    }
    SFRDTLL2 {
        char STATUS "record status"
        dec YYMM "processing yr mth"
        dec WFID "licensee number"
    }
    PANEL {
        dec WFID "licensee id on screen"
        char WFDSC "licensee name on screen"
        dec YYMM "licensee data yr mth"
        char OPT "processing option"
        dec XXRUND "run at date"
        dec XRUNTM "run at time"
        char ERROR "error line"
    }
    BATCHJOB {
        dec INNUMB "user licensee number"
        dec FID "licensee number"
        dec YYMM "processing yr mth"
        char OPT "processing option"
    }
```

---

## 4. Entity Definitions

### 4.1 System menu control - MENUCTL

| Field | Length | Business meaning | Known to this module |
|---|---|---|---|
| CTLNAM | 40 | System name | Read and used to build a caption |
| CTLCTR | 40 | System name, centred | Displayed at the top of the panel |
| CTLSHT | 10 | Short system name | Not used |
| CTLSCR | 78 | Screen footer caption | Displayed at the bottom of the panel |
| CTLUS1 to CTLUS5 | 10 each | Fastpath commands | Not used |

The program chains the first record of the file. If that record is not found,
indicator 99 is left set and no caption is loaded; the panel is still displayed.

Definition source: DDS member MENUCTL, available in this repository.

### 4.2 Job queue options - OPTIONS

| Field | Length | Business meaning | Known to this module |
|---|---|---|---|
| CTLQS | 4 | Menu option number used as the lookup key | Value 8228 is requested |
| CTLQDS | 60 | Description of the queue entry | Passed through by the controller |
| CTLQST | 1 | Status of the entry | Passed through by the controller |
| CTLQNV | 103 | Queue name value | Passed through by the controller |
| CTLQED | 1 | Queue element descriptor | Passed through by the controller |
| CTLQAL | 10 | Resolved queue name | Returned and used as the submission queue |

This file is not opened by the panel program. It is opened by program MENU16,
which the controller calls to translate option 8228 into a batch queue name.

Definition source: inferred from the file and parameter declarations in the
available copy of MENU16. No DDS for OPTIONS exists in this repository.

### 4.3 Licensee master - SFCMST

| Field | Business meaning | Known to this module |
|---|---|---|
| Licensee number | The licensee's number; keyed access | Read, supplied from the screen |
| SFFRDS | The licensee name | Read and displayed on the panel |

The panel chains this file twice with the same key: once before the first
display, so the licensee name appears with the panel, and once during
validation, where a missing record produces "Licensee Id not valid Id."

Definition source: no DDS in this repository. Field meaning inferred from usage
only.

### 4.4 User licensee authorisation - SFRUAL

| Field | Business meaning | Known to this module |
|---|---|---|
| User licensee number | The licensee number attached to the signed-on user by the security program | Key part |
| Licensee number | The licensee the user wants to run | Key part |

One row per user-licensee pairing. The panel chains the pair and refuses the run
with "You are not authorised to access this Id.Pls check." when the pair is not
present. Nothing else in the row is read by this module, so the remaining
attributes of this file cannot be described from source.

Definition source: no DDS in this repository.

### 4.5 Payroll and royalty calendar - SGMTRD

| Field | Length | Business meaning | Known to this module |
|---|---|---|---|
| SGMYMN | 6,0 | Processing year and month, the file key | Read as the current month |
| SGMPRD | 2,0 | Payroll processing day of the month | Read; used as the cut-off day |
| SGMRYD | 2,0 | Royalty processing day of the month | Not used by this module |
| SGMDSC | 60 | Description | Not used |
| SGMCDT, SGMCTI, SGMCID | 8, 6, 5 | Creation date, time and user | Not used |
| SGMUDT, SGMUTI, SGMUID | 8, 6, 5 | Update date, time and user | Not used |

File text carried in the DDS: "Teacher Payroll/Royalty Processing Dates File".

Definition source: DDS member SGMTRD, available in this repository.

### 4.6 Licensee month processed log - SFLPRD

| Field | Business meaning | Known to this module |
|---|---|---|
| Processing month | The month that was processed | Key part, supplied by the panel |
| Licensee number | The licensee that was processed | Key part, supplied by the panel |
| Licensee identifier | A licensee grouping value | Named in commented-out code only; not used by live logic |

The panel chains month plus licensee. A found record means the licensee has
already been processed and the run is refused with message 08.

Definition source: no DDS in this repository. The live logic only needs the
key, so nothing further can be stated. The commented-out block that used to read
this file sequentially refers to a licensee identifier field, which is
documented in the Functional Specification but not modelled here as a confirmed
attribute.

### 4.7 Licensee royalty detail ledger - SFRDTLL2

| Field | Business meaning | Known to this module |
|---|---|---|
| STATUS | Record status; this module looks for the value "A" | Key part, set by the program |
| Processing month | The month the detail belongs to | Key part, the forced current month |
| Licensee number | The licensee the detail belongs to | Key part, from the screen |
| Licensee identifier | A licensee grouping value | Named in commented-out code only |

The panel chains status "A" plus month plus licensee. A missing record means the
monthly data has not been captured and the run is refused with message 11.

Definition source: no DDS in this repository.

---

## 5. Relationships And Cardinality

| From | To | Kind | Business reading | How the link is made in code |
|---|---|---|---|---|
| SFCMST | SFRUAL | one to many | A licensee may be authorised to several users | Both keyed by licensee number |
| SFCMST | SFRDTLL2 | one to many | A licensee has many monthly detail rows | Keyed by licensee number and month |
| SFCMST | SFLPRD | one to many | A licensee is processed once per month, giving one processed row per month | Keyed by licensee number and month |
| SGMTRD | SFLPRD | one to many | One calendar row for a month governs every licensee run recorded for that month | Both addressed by the current month |
| SFRUAL | PANEL | one to one | The entered licensee must match one authorisation row for the user | Chained by user number and licensee |
| MENUCTL | PANEL | one to many | One control record captions every panel | Chain of record 1 |
| OPTIONS | BATCHJOB | one to many | One queue option serves many submitted jobs | MENU16 chains option 8228 |
| SGMTRD | PANEL | one to one | The current month's calendar row decides whether the panel can be accepted | Chained by the current month |

Absolute cardinalities for rows that are not read by this module cannot be
stated from source. The table describes only the links this program exercises.

---

## 6. Key Design Notes

1. **Read-only gate.** Every file in this module is opened input only. There is
   no output file, no update, no add and no delete. The design puts all writing
   in the submitted batch program.
2. **The month is not user data.** The panel forces the current month onto the
   month field before validation. Any entity access keyed on month therefore
   always uses the system month, never a user supplied value.
3. **Two different notions of "already processed".** Presence of a row in
   SFLPRD means the run has already happened; presence of a status "A" row in
   SFRDTLL2 means the input data exists. Both must be true in opposite
   directions before a job is released: detail data must exist and the processed
   log must not exist.
4. **Authorisation is a pairing, not a level.** SFRUAL decides whether a user
   may run a licensee. It carries no privilege level, so authorisation is all or
   nothing per user and licensee.
5. **The calendar row is mandatory, not optional.** A month with no SGMTRD row
   blocks every licensee run for that month, because the program cannot evaluate
   the cut-off.
6. **The cut-off is evaluated once.** The calendar read happens before the panel
   is first shown, and its outcome is latched; see the defect notes in the
   Business Rules Wiki.
7. **No file level joins.** Every relationship is walked by a keyed chain from
   the program. There is no join, no subfile and no read of a related record
   list in this module.
8. **Two files are shared infrastructure.** MENUCTL and OPTIONS are used by the
   whole menu system, not by this module alone.

---

## 7. Data Gaps And Missing Definitions

| Item | Status | Effect on this document |
|---|---|---|
| DDS for SFCMST | Not found in this repository | Only the licensee number and the name field SFFRDS can be shown |
| DDS for SFRUAL | Not found in this repository | Only the two key fields can be shown |
| DDS for SFLPRD | Not found in this repository | Only the key fields can be shown; the file likely carries more processing attributes |
| DDS for SFRDTLL2 | Not found in this repository | Only the three key fields can be shown; the ledger detail columns are unknown |
| DDS for OPTIONS | Not found in this repository | Field list inferred from MENU16 parameter declarations |
| Files written by SFC702JQ | Not traceable | The write side of the licensee monthly cycle is not modelled anywhere in this document |
| Where the error listing of a failed run is written | Unable to determine from source code | The error listing entity is not modelled |

---

## 8. Diagram Index And Version History

### 8.1 Diagram index

| Figure | Content | Presented in |
|---|---|---|
| ER-1 | Entity relationship diagram of the files read by this module | Section 3, and section 9A of the Functional Specification |
| ER-2 | Data flow from screen to submitted job | Section 13 of the Functional Specification |
| ER-3 | Component and dependency graph | Sections 19 and 20 of the Functional Specification |

No image files are produced for this module; all diagrams are carried as text
diagram blocks inside the documents.

### 8.2 Version history

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0 | 2026-12-20 | Reverse engineering from source | First issue. Entities derived from the file declarations and keyed reads in SFC707, and from the MENU16 call in SFC707CL |

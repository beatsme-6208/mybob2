# Select Batches for Cert.Printing

## Entity Relationship Diagram (Business View)

> **Module:** Select Batches for Cert.Printing (SST702CL / SST702)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SSTCPH (certificate batch master), SSTCPD (certificate batch detail), SCHUSR (school user master), MENUCTL (menu control), SST702FM (display file, not an entity), SST702IP (printer file, output only)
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
| CERTIFICATE_BATCH | SSTCPH | Batch number (SCPNUM) | The queue itself: searched from the start-from batch number, filtered by status, one list row per batch |
| CERTIFICATE_RECORD | SSTCPD | Batch number (B# key from the header) | The student certificate records inside a batch; read only to count them for the "No of Recs" column |
| SCHOOL_USER | SCHUSR ("School User Master") | User number (SCHNUM) | Supplies the Name column: one lookup per listed batch, on the user number held on the batch |
| MENU_CONTROL | MENUCTL | Unable to determine from source code (chained with the literal '1'; no key in the staged file definition) | Read once at start; its centred system name and screen name fill the two caption lines |
| BATCH_SELECTION_PAGE | SST702FM record format SCRN2 (display file -- transient, not a data file) | Subfile relative record number | The working list of up to twelve batches with the operator's option marks; rebuilt on every search and after every print run |
| PRINT_DISPATCH_REQUEST | (no physical file -- call parameters) | Batch number | One request per marked row at accept time, to SST709 (X) or SST848CL (F); one view request to SST549 (I) |
| CERTIFICATE_PRINT_FORM | SST702IP (printer file) | n/a | The certificate form prepared by the controller (form type 'Cert', 66 x 132 AFPDS) for the job step; the staged program produces no output through it |

Note: this module **writes no data file at all**. The only things it creates are
the transient on-screen selection list and, at accept time, one call per marked
batch. There is no work file, no log and no spooled control record produced by
this program.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER ||--o{ CERTIFICATE_BATCH : "user number held on the batch, looked up for the name column"
    CERTIFICATE_BATCH ||--o{ CERTIFICATE_RECORD : "holds the student certificate records that are counted for the list"
    CERTIFICATE_BATCH ||--o{ BATCH_SELECTION_PAGE : "listed at one position on the current page"
    BATCH_SELECTION_PAGE ||--o{ PRINT_DISPATCH_REQUEST : "a marked row releases one request at accept time"
    MENU_CONTROL ||--o| BATCH_SELECTION_PAGE : "supplies the system and screen captions"
    CERTIFICATE_PRINT_FORM ||--o{ PRINT_DISPATCH_REQUEST : "certificate form prepared for the job step"

    CERTIFICATE_BATCH {
        decimal BatchNumber PK
        string CertificateType
        decimal PrintYearMonth
        string BatchStatus
        decimal BatchRecordDate
        decimal GenerationDate
        decimal BatchUserNo FK
        decimal GenerationTime
    }

    CERTIFICATE_RECORD {
        decimal BatchNumber FK
        string RecordLayoutNotStaged
    }

    SCHOOL_USER {
        decimal UserNumber PK
        string UserName
        string UserPassword
        decimal CreatedDate
        decimal CreatedTime
        decimal UpdatedDate
        decimal UpdatedTime
    }

    MENU_CONTROL {
        string SystemName
        string SystemNameCentred
        string ShortName
        string ScreenName
    }

    BATCH_SELECTION_PAGE {
        decimal PagePosition
        string OptionMark
        decimal BatchNumber
        string CertificateType
        decimal PrintYearMonth
        string BatchStatus
        decimal BatchRecordDateShown
        decimal RecordCount
        string UserNameShown
        decimal GenerationDateShown
        decimal GenerationTimeShown
    }

    PRINT_DISPATCH_REQUEST {
        string Action
        decimal BatchNumber
        decimal PrintYearMonth
        string CertificateType
        string TargetProgram
    }

    CERTIFICATE_PRINT_FORM {
        string FormType
        string DeviceType
        string PageSize
    }
```

The single attribute 'RecordLayoutNotStaged' of CERTIFICATE_RECORD is a
placeholder: the certificate detail file is read only to count rows, its
definition is not staged, so no field names are claimed for it (see section 6).

## 3. Entity Definitions

### 3.1 CERTIFICATE_BATCH (SSTCPH)

The certificate batch master: one record per batch of student certificates. Read
in batch-number sequence from the batch number the operator supplies ("Start
From"), and kept only when the stored status matches the status filter on the
screen ('A' Active, 'C' Completed, blank filter = all). The record is never
written, updated or deleted by this module.

The physical file definition is **not staged**; the fields below are the ones this
program reads, in the order the list displays them. Their business definitions are
therefore stated as observed usage.

| Field | Type | Business meaning |
|---|---|---|
| Batch number (SCPNUM) | numeric, 8 digits, displayed zero-suppressed | Identifies the batch; the search position, the value passed to the print/view programs, and the key used to count the batch detail records |
| Certificate type (SCPTYP) | char 1, displayed in red | The kind of certificate in the batch. Values provable from this module: 'A' and 'G' (Attendance/Graduation, printed with option X) and 'F' (FSS, printed with option F). Any other value is Unable to determine from source code |
| Print year and month (SCPBYM) | numeric, 6 digits, displayed zero-suppressed | The year and month the certificates relate to; also passed to the batch detail viewer |
| Batch status (SCPSTS) | char 1, displayed in yellow | 'A' Active, 'C' Completed (the "already processed" state the X option refuses). Any other value is Unable to determine from source code |
| Batch record date (SCPYMD, shown as CLSDTE) | numeric 8-digit date stored year/month/day, displayed day/month/year | A date held on the batch, shown under the "Date" caption next to the status; its business definition is Unable to determine from source code |
| Generation date (SCPDTE, shown as CRTDTE) | numeric 8-digit date stored year/month/day, displayed day/month/year | The date shown in the "Generation" group of the list header |
| Batch user number (SCPBID) | numeric, 5 digits | The school user the batch belongs to (see 3.3); used only for the name lookup |
| Generation time (SCPTIM) | numeric 6-digit time, displayed hh:mm:ss | Shown in the "Generation" group. The program never assigns this field: with externally described files the display column takes the value of the last batch record read if the field exists in SSTCPH; whether it does is Unable to determine from source code |

Hidden list columns SGUNUM (6S0), STRNUM (3S0) and SCLAED (8S0) exist in the
screen definition but are never assigned by the program; their purpose is Unable
to determine from source code.

### 3.2 CERTIFICATE_RECORD (SSTCPD)

The individual student certificate records that make up a batch. This module uses
the file for exactly one purpose: to count how many records belong to the batch
being placed on the list (locate on the batch number, sequential read until the
batch's records are exhausted, one added to the count per record). Nothing else
about the detail records is read or changed here.

| Field | Type | Business meaning |
|---|---|---|
| Batch number (key used as B#) | numeric, 8 digits | The batch the certificate record belongs to; supplied from the batch header |
| (remaining layout) | Unable to determine from source code | The file definition is not staged. The only other fact available is the 2009 program note "Add field to SSTCPD", which does not identify the field's purpose |

### 3.3 SCHOOL_USER (SCHUSR -- "School User Master")

The school user master, keyed by user number. This module performs one keyed
lookup per listed batch, using the user number held on the batch header, and
displays the user name. A miss is silent: the name column is left blank and the
batch stays on the list.

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | numeric 5 0 | User number (the key; the batch's user number) |
| SCHNAM | char 30 | User name; copied into an 18-character display column, so longer names are cut |
| SCHPAS | char 12 | User password -- present in the file, never read by this module |
| SCHCDT / SCHCTI / SCHCID | numeric 8 0 / 6 0 / 5 0 | Created date, time and user -- present in the file, never read by this module |
| SCHUDT / SCHUTI / SCHUID | numeric 8 0 / 6 0 / 5 0 | Updated date, time and user -- present in the file, never read by this module |

Whether the user on a batch is the person who created it or the person it is
assigned to is Unable to determine from source code.

### 3.4 MENU_CONTROL (MENUCTL)

Shared caption record for the menu system. The file is opened, chained with the
literal '1' as the search argument (no indicator test on the result) and closed
again before the screen opens; the two caption fields then flow to the screen via
the display file's referenced-field definitions.

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | char 40 | System name -- not displayed by this module |
| CTLCTR | char 40 | System name, centred -- shown reverse-video at row 1 column 20 |
| CTLSHT | char 10 | Short name -- not displayed by this module |
| CTLSCR | char 78 | Screen name -- shown at row 22 column 2 |
| CTLUS1-CTLUS5 | char 10 each | Fastpath values -- not used by this module |

### 3.5 BATCH_SELECTION_PAGE (SST702FM.SCRN2 -- display file subfile, transient)

The on-screen working list: up to twelve batches, with the operator's option mark
against each. It behaves like a working file inside the run -- rows are written as
the search proceeds, re-read one by one by their position during the accept
sweep, updated when a mark is refused or used, and thrown away when the search is
re-run -- but nothing survives the session.

| Field | Type | Business meaning |
|---|---|---|
| Option mark (SEL) | char 1, input | X = print Attendance/Graduation certificates, F = print FSS certificates, I = view details, blank = leave alone |
| Batch number (SCPNUM) | numeric 8 0, output | As listed from the batch master |
| Certificate type (SCPTYP) | char 1, output (red) | As listed; drives the type-versus-action rules |
| Print year and month (SCPBYM) | numeric 6 0, output | As listed |
| Batch status (SCPSTS) | char 1, output (yellow) | As listed; drives the already-processed rule |
| Batch date shown (CLSDTE) | numeric 8 0, output, day/month/year | Converted from the batch record date |
| Record count (REC#) | numeric 5 0, output (pink) | Counted from the certificate detail file at display time |
| Name shown (CNAME) | char 18, output (blue) | From the school user master lookup |
| Generation date shown (CRTDTE) | numeric 8 0, output (yellow), day/month/year | Converted from the generation date |
| Generation time shown (SCPTIM) | numeric 6 0, output (red), hh:mm:ss | See 3.1 -- never assigned by the program |
| Batch user number (SCPBID), count key (B#) | numeric, hidden | Carry the batch user number and the detail-file key inside the row |
| Page position (SFSTRT) | numeric 4 0, hidden | The subfile start position: remembers where the operator was and shows the newly loaded page |

### 3.6 PRINT_DISPATCH_REQUEST (logical -- call parameters)

One request per marked row, created only at accept time. It is a call, not a
record: nothing is queued, nothing is written.

| Field | Type | Business meaning |
|---|---|---|
| Action | char 1 | X (Attendance/Graduation print), F (FSS print) or I (view details, issued immediately rather than at accept) |
| Batch number | numeric 8 0 | The batch to print or view |
| Print year and month | numeric 6 0 | Additional parameter for the view request only |
| Certificate type | char 1 | Additional parameter for the view request only |
| Target program | char 8 | SST709 for X, SST848CL for F, SST549 for I (all three: Not found in staging) |

### 3.7 CERTIFICATE_PRINT_FORM (SST702IP -- printer file)

The certificate output form. It is not referenced by the staged program's file
specifications; the controller overrides it for the job step before the program is
called, which is what makes the certificate stationery available to the print
programs that do use it.

| Attribute | Value | Business meaning |
|---|---|---|
| Form type | 'Cert' | The certificate form (certificate stationery) |
| Device type | *AFPDS | Advanced-function print data stream |
| Page size | 66 lines x 132 columns, 6 lines per inch, front margin 0, overflow 66 | The certificate page geometry used for the run |
| Definition / effective device | Not found | The printer-file member is not staged; the device and queue actually used are Unable to determine from source code |

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| SCHOOL_USER -- CERTIFICATE_BATCH | One-to-many (unenforced) | Each batch carries a user number; the name is fetched for display. An unknown user number is not an error -- the name is simply blank |
| CERTIFICATE_BATCH -- CERTIFICATE_RECORD | One-to-many (unenforced) | The batch's certificate records are counted at display time; a batch with no detail records is listed with a blank count, so the "relationship" is not enforced anywhere in the staged source |
| CERTIFICATE_BATCH -- BATCH_SELECTION_PAGE | One-to-many (transient) | Each batch matching the start-from number and the status filter can appear at one position of the working list, twelve per page |
| BATCH_SELECTION_PAGE -- PRINT_DISPATCH_REQUEST | One-to-many (transient) | At accept time each marked row releases one call; unmarked rows release nothing. Only marked rows were validated, but every loaded row is swept |
| MENU_CONTROL -- BATCH_SELECTION_PAGE | One-to-one (presentation only) | The shared captions are read once and appear as the two caption lines of the screen |
| CERTIFICATE_PRINT_FORM -- PRINT_DISPATCH_REQUEST | One-to-many (indirect) | The certificate form is prepared once for the job step and applies to whatever the dispatched print programs output |

## 5. Key Design Notes

1. **Read-only master, action by call.** The module never adds, updates or deletes
   a business record: the batch master is searched and displayed, and the actual
   work is done by calling another program per batch. The batch status that the
   already-processed rule depends on is therefore changed somewhere else -- in
   SST709/SST848CL, which are not staged.
2. **The list is the working file.** The subfile carries state that in a modern
   design would live in a table: which batch each row represents, the operator's
   mark, the counted record number, the looked-up name, and where the operator was
   in the list. That is why it appears as an entity here.
3. **Two different access paths over the same list.** Validation reads only rows
   the operator changed; the accept dispatch walks every loaded row by its position
   and prints whatever it finds marked. Both operate on the same entity, and the
   difference is deliberate in the code.
4. **No key constraints, no referential integrity.** Batch-to-detail and
   batch-to-user are both unenforced lookups; a missing detail set or an unknown
   user number silently yields a blank count or a blank name.
5. **Externally described field sharing.** The list columns that share a name with
   a batch-master field take their value straight from the last batch record read;
   this is how the batch number, type, year/month and status reach the screen
   without an explicit assignment, and it is why the untouched time column is
   ambiguous (see 3.1).
6. **The print form is environmental, not data.** The certificate form lives in a
   controller override, not in the program or on the screen, so it cannot be varied
   per batch or per user.
7. **No audit entity exists.** Nothing records who dispatched what. In a modernised
   design a print-request entity would be persisted, giving the queue, the operator
   and the result.

## 6. Known Gaps and Migration Notes

- **SSTCPH and SSTCPD are not staged.** No DDS exists for the certificate batch
  master or its detail file, so the full layouts, field definitions, key structure
  and value sets are Unable to determine from source code. The field list in 3.1 is
  limited to what this program reads, and the batch record date / generation date
  distinction is based on the display captions only.
- **The three action programs are not staged** (SST549, SST709, SST848CL; the
  commented-out SST708CL likewise). Consequences for the model: CERTIFICATE_RECORD
  has no provable attributes beyond its batch key; CERTIFICATE_BATCH has no provable
  status-transition owner; and CERTIFICATE_PRINT_FORM has no provable consumer.
- **SST702IP is not staged** and has no output specification in the staged program;
  only the controller's override describes it.
- **Staged file definitions used:** SCHUSR.pf and MENUCTL.pf (both in
  01_SOURCE_FILE\_SUBPROGRAMS); SST702FM.DSPF is staged with this module.
- **Menu control key:** the staged MENUCTL definition has no key field, yet the
  program chains it with the literal '1'; the run-time object must therefore be a
  keyed view. Unable to determine from source code.
- **Obsolete work-file entity:** a commented-out routine reads and deletes records
  from a file named WRKCER ("certificate work file") that no longer appears in the
  file specifications. It is not part of the model; its original role is Unable to
  determine from source code.
- **Migration notes:** on a modern platform this module becomes a batch-queue
  screen over the certificate batch table with an ownership filter, a persisted
  print-request row (operator, action, timestamp, result), and an asynchronous print
  job per request -- the read/display logic maps directly, while the "everything
  happens in my session" dispatch and the transient subfile state need replacing.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting); Business View v2 standard |

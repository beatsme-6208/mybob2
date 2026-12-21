# School RAS to AP Creation
## Entity Relationship Diagram (Business View)

> **Module:** School RAS to AP Creation (S714; entry CLP SPM729CL calls RPG SPM729)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SPMRPH, SPMRPD, WRKSCH; lookups SSTMST, TBLSTR, SCHUSR, MENUPRF,
> MENUCTL; unused SCHUAL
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
| Refund Payable Header | SPMRPH ("Refund Payable Header", record RSPMRPH) | SPRNUM (batch number) | Primary write target; read for view; status updated after the transaction row is written. Opened update (UF), keyed |
| Refund Payable Detail | SPMRPD ("Refund Payable Detail", record RSPMRPD) | SPRNUM + SPRPIN | One detail item written per payable. Opened output (O), keyed |
| School Transaction | WRKSCH ("School Transaction", record RWRKSCH) | None -- keyless physical file | One transaction row written per payable into the session's private member (override per session). Opened output (O) |
| Student Master | SSTMST ("Student Master File", record RSSTMST) | SSNUMB | Read-only existence validation and three name fields for display-name assembly |
| Store/School Master | TBLSTR ("MMS Store Table", record RTBLSTR) | STRNUM | Read-only school existence validation, school name, and the store/office location-type flag |
| School User Master | SCHUSR ("School User Master", record RSCHUSR) | SCHNUM | Read-only name lookup for the last-updated-by display |
| Menu Profile | MENUPRF (record RMENUPRF) | MENPRF (user profile) | Read-only mapping from signed-on profile to internal user number |
| Menu Control | MENUCTL (record RMENUCTL) | Read on fixed key value 1 | Read-only screen-heading source (centered system name, screen name) |
| User Access Level Control (unused) | SCHUAL ("User Access Level Control", record RSCHUAL) | SCHNUM + STRNUM | Defined in the library but NOT used by this module -- the access check against it is commented out in source and replaced by the SGM527 authority utility |

## 2. ERD Diagrams

### Figure 1 -- School RAS to AP Creation Data Relationships

> **Figure 1 -- School RAS to AP Creation Data Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`. No image is
> generated for this build; the mermaid source below is the authoritative diagram.

```mermaid
erDiagram
    REFUND_PAYABLE_HEADER ||--|{ REFUND_PAYABLE_DETAIL : "batch number SPRNUM - one or more detail items, this program writes exactly one"
    STUDENT_MASTER ||--o{ REFUND_PAYABLE_HEADER : "student number STNUMB"
    STORE_SCHOOL_MASTER ||--o{ REFUND_PAYABLE_HEADER : "school code SPRSTR"
    SCHOOL_USER_MASTER ||--o{ REFUND_PAYABLE_HEADER : "created and updated by user number - name lookup only"
    MENU_PROFILE ||--o{ REFUND_PAYABLE_HEADER : "internal user number stamped by this module"
    STORE_SCHOOL_MASTER ||--o{ SCHOOL_TRANSACTION : "location STRLOC equals school code"
    REFUND_PAYABLE_HEADER ||--o{ SCHOOL_TRANSACTION : "logical reference only - description carries the AP batch number and reference carries the student number"
    REFUND_PAYABLE_HEADER {
        number SPRNUM "Refund Payable Batch Number - key, 8 digits, assigned as highest existing plus one, 1 when file empty"
        number SPRSRC "Refund Payable Source Type - 2 digits, always 54 here, 54 means AFD"
        string SPRSTF "Refund Payable Status - 1 char, written V then finalized to A"
        number STNUMB "Student Number - from screen entry"
        number SPRSTY "Student Type - fixed 1 for records created here"
        number SPRCLN "Class Number - always 0 here"
        number SPRSTR "Store Number, used as school code - from screen entry"
        number SPRCSD "Class Start Date - always 0 here"
        number SPRRAA "Total Refund Payable Amount - the adjustment amount, 7 digits 2 decimals"
        number SPRRPA "Total Refund Pending Amount - always 0 here"
        number SPRRDA "Total Refunded Amount - always 0 here"
        number SPRCDT "Created Date - process date YYYYMMDD"
        number SPRCTI "Created Time - system time HHMMSS"
        number SPRCID "Created By - internal user number"
        number SPRUDT "Updated Date - process date YYYYMMDD"
        number SPRUTI "Updated Time - system time HHMMSS"
        number SPRUID "Updated By - internal user number"
    }
    REFUND_PAYABLE_DETAIL {
        number SPRNUM "Refund Payable Batch Number - key part 1"
        number SPRPIN "Payable Sequence Number - key part 2, always 1 here"
        string SPRTRM "Terminal ID - blank"
        number SPRHNM "Payment Batch Number - 0"
        number SPRIYM "Payable Item Month YYYYMM - process date divided by 100"
        string SPRTYP "Payable Item Type - always C here"
        number SPRITC "Payable Item Code - 0"
        number SPRITA "Payable Item Amount - the adjustment amount"
        number SPRGST "Payable GST Amount - 0"
        number SPRBAL "Payable Balance Amount - the adjustment amount"
        number SPRBGS "Payable GST Balance Amount - 0"
        number SPRQIA "Payable Cheque Request Amount - 0"
        number SPRQGS "Payable Cheque Request GST Amount - 0"
    }
    SCHOOL_TRANSACTION {
        string STRLTP "Location Type Store or Warehouse - copied from the school record flag STRHDO"
        number STRLOC "Location - the school code"
        number STITEM "Item Number - 0"
        number STXTYP "Transaction Type - always 52 here"
        number STRCEN "Transaction Date Century Code - 1 when process year 2000 or later else 0"
        number STXDAT "Transaction Date - low-order six digits of the process date"
        number STRQTY "Transaction Qty - 1"
        number STRRET "Item Amount - the adjustment amount"
        number STRCST "Cost Amount - the adjustment amount"
        string STRDSC "Description - AP number prefix plus the batch number"
        number SGBNUM "Base Number - 0"
        number SGBSBS "Sub-Base Number - 0"
        number SGBCAT "Category Number - 0"
        number SGBSCT "Sub-Category Number - 0"
        string STRREF "Reference Number - the student number"
        number STDAMT "Discount Amount - 0"
        string STSTNM "Staff Number - the internal user number"
        string STFLAG "Processed Flag - blank at creation, P when processed downstream"
        number STPCEN "Date Processed Century Code - 0 at creation"
        number STPDTE "Date Processed - 0 at creation"
        number STPPID "Processed By - 0 at creation"
    }
    STUDENT_MASTER {
        number SSNUMB "Student Number - key, existence validated here"
        string SSFNAM "First Name, Surname, 12 chars - display name part 1"
        string SSLNAM "Middle or Last Name, 16 chars - display name part 2"
        string SSONAM "Last or Maiden Name, 16 chars - display name part 3"
    }
    STORE_SCHOOL_MASTER {
        number STRNUM "Store Number, used as school code - key"
        string STRNAM "Store Name, used as school name - display only"
        string STRHDO "Store S Office O flag - becomes the transaction location type"
    }
    SCHOOL_USER_MASTER {
        number SCHNUM "User Number - key, chained by the header updated-by number"
        string SCHNAM "User Name - shown as Last Updated By"
    }
    MENU_PROFILE {
        string MENPRF "User Profile - key, the signed-on profile name"
        number MENUSR "User Number - the internal user number used everywhere by this module"
    }
```

Menu Control (MENUCTL) is listed in the Entity Overview and Entity Definitions but is
deliberately not drawn: it is a start-up read on fixed key value 1 with no data link to
the transaction entities. SCHUAL (User Access Level Control) is also excluded: its
access-check chain is commented out in source, so the entity plays no part in this
module's data flow.

## 3. Entity Definitions

Field definitions below are taken from the staged physical-file members (all staged
with real content under 01_SOURCE_FILE\_SUBPROGRAMS\ except SCHUSR.pf and MENUCTL.pf,
staged in module folders). The staged SPM729.RPG member contains no D-spec lines, so
program-side field types are reconstructed from these definitions, the display file and
usage.

### 3.1 Refund Payable Header -- SPMRPH (RSPMRPH, UNIQUE, key SPRNUM)

| Field | Type | Decimals | Business meaning (column heading) | Use in this module |
|---|---|---|---|---|
| SPRNUM | 8 | 0 | Refund Payable Batch Number | Key. Assigned as highest existing + 1, or 1 when the file is empty; displayed as AP Batch # |
| SPRSRC | 2 | 0 | Refund Payable Source Type | Written as 54; view path requires 54 (error 03 otherwise) |
| SPRSTF | 1 | - | Refund Payable Status | Written as V; updated to A after the transaction row write succeeds |
| STNUMB | 8 | 0 | Student Number | From the screen student number |
| SPRSTY | 1 | - | Student Type | Written as the screen type code; fixed 1 for records created here |
| SPRCLN | 8 | 0 | Class Number | Written as 0 |
| SPRSTR | 3 | 0 | Store Number | Holds the school code from the screen |
| SPRCSD | 8 | 0 | Class Start Date | Written as 0 |
| SPRRAA | 7 | 2 | Total Refund Payable Amount | The adjustment amount entered on screen 2 |
| SPRRPA | 7 | 2 | Total Refund Pending Amount | Written as 0 |
| SPRRDA | 7 | 2 | Total Refunded Amount | Written as 0 |
| SPRCDT | 8 | 0 | Created Date | Process date (YYYYMMDD) |
| SPRCTI | 6 | 0 | Created Time | System time |
| SPRCID | 5 | 0 | Created By | Internal user number |
| SPRUDT | 8 | 0 | Updated Date | Process date (YYYYMMDD); converted to display order for the view screen |
| SPRUTI | 6 | 0 | Updated Time | System time |
| SPRUID | 5 | 0 | Updated By | Internal user number; chained against SCHUSR for the name display |

### 3.2 Refund Payable Detail -- SPMRPD (RSPMRPD, UNIQUE, key SPRNUM + SPRPIN)

| Field | Type | Decimals | Business meaning | Value written |
|---|---|---|---|---|
| SPRNUM | 8 | 0 | Refund Payable Batch Number | Key part 1 -- the new batch number |
| SPRPIN | 2 | 0 | Payable Sequence Number | Key part 2 -- always 1 |
| SPRTRM | 10 | - | Terminal ID | Blank |
| SPRHNM | 6 | 0 | Payment Batch Number | 0 |
| SPRIYM | 6 | 0 | Payable Item Month YYYYMM | Process date divided by 100 |
| SPRTYP | 1 | - | Payable Item Type | C |
| SPRITC | 6 | 0 | Payable Item Code | 0 |
| SPRITA | 7 | 2 | Payable Item Amount | The adjustment amount |
| SPRGST | 7 | 2 | Payable GST Amount | 0 |
| SPRBAL | 7 | 2 | Payable Balance Amount | The adjustment amount |
| SPRBGS | 7 | 2 | Payable GST Balance Amount | 0 |
| SPRQIA | 7 | 2 | Payable Cheque Request Amount | 0 |
| SPRQGS | 7 | 2 | Payable Cheque Request GST Amount | 0 |

### 3.3 School Transaction -- WRKSCH (RWRKSCH, no key defined)

The physical file carries no key line; rows are written in sequence into the session's
private member and consumed by batch job SPM522JQ.

| Field | Type | Decimals | Business meaning | Value written |
|---|---|---|---|---|
| STRLTP | 1 | - | Location Type - Store/Warehouse | The school record's STRHDO flag |
| STRLOC | 3 | 0 | Location | The school code |
| STITEM | 6 | 0 | Item Number | 0 |
| STXTYP | 2 | 0 | Transaction Type | 52 (meaning of the code not defined in staged source) |
| STRCEN | 1 | 0 | Transaction Date Century Code | 1 when process year is 2000 or later, else 0 |
| STXDAT | 6 | 0 | Transaction Date | Low-order six digits of the process date |
| STRQTY | 7 | 0 | Transaction Qty | 1 |
| STRRET | 9 | 2 | Item Amount | The adjustment amount |
| STRCST | 9 | 3 | Cost Amount | The adjustment amount |
| STRDSC | 40 | - | Description | "AP # " text at positions 1-5, batch number right-justified at positions 7-16 |
| SGBNUM | 3 | 0 | Base Number | 0 |
| SGBSBS | 3 | 0 | Sub-Base Number | 0 |
| SGBCAT | 3 | 0 | Category Number | 0 |
| SGBSCT | 3 | 0 | Sub-Category Number | 0 |
| STRREF | 10 | - | Reference Number | The student number |
| STDAMT | 9 | 2 | Discount Amount | 0 |
| STSTNM | 6 | - | Staff Number | The internal user number |
| STFLAG | 1 | - | P - Processed | Blank at creation |
| STPCEN | 1 | 0 | Date Processed Century Code | 0 at creation |
| STPDTE | 6 | 0 | Date Processed | 0 at creation |
| STPPID | 5 | 0 | Processed By | 0 at creation |

### 3.4 Student Master -- SSTMST (RSSTMST, UNIQUE, key SSNUMB)

Staged in full; this module references only the key and the three name fields:
SSNUMB (Student Number, key), SSFNAM (First Name (Surname), 12), SSLNAM (Middle or Last
Name, 16), SSONAM (Last or Maiden Name, 16). The three name fields are passed to the
name formatting utility (ARR004) which assembles the 40-character display name. All
other Student Master fields (address, contact, demographic, registration and audit
fields) are untouched by this module.

### 3.5 Store/School Master -- TBLSTR (RTBLSTR, "MMS Store Table", UNIQUE, key STRNUM)

Staged in full; this module references: STRNUM (Store Number, key -- chained by the
school code), STRNAM (Store Name -- displayed as the school name), STRHDO (Store(S)
Office(O) flag -- becomes the transaction row location type). The file carries the full
store master layout (address, tax, POS, commission and allocation fields); none of the
remaining fields is referenced by this module.

### 3.6 School User Master -- SCHUSR (RSCHUSR, UNIQUE, key SCHNUM)

Referenced fields: SCHNUM (User Number, key -- chained by the header's updated-by
number), SCHNAM (User Name -- displayed as Last Updated By). Staged under
01_SOURCE_FILE\04_School_Fee_Term_Table\SCHUSR.pf.

### 3.7 Menu Profile -- MENUPRF (RMENUPRF, UNIQUE, key MENPRF)

Referenced fields: MENPRF (USER PROFILE, key -- the signed-on profile name from the job
data structure), MENUSR (USER NUMBER -- becomes the internal user number; zero when no
profile record exists). The file also holds default menu, job description, output queue,
user override job queue and default company fields -- none referenced here.

### 3.8 Menu Control -- MENUCTL (RMENUCTL)

Referenced fields: CTLCTR (SYSTEM NAME CENTERED, 40) and CTLSCR (SCREEN NAME, 78) --
displayed as screen headings on both screens. The record is read on fixed key value 1;
the result is not tested. The key field definition was not confirmed from the staged
excerpt -- "Unable to determine from source code." Staged copies exist under
01_SOURCE_FILE\_SUBPROGRAMS\ and module folders.

### 3.9 User Access Level Control -- SCHUAL (RSCHUAL, "User Access Level Control",
### UNIQUE, key SCHNUM + STRNUM) -- NOT USED

Layout (staged, 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf): SCHNUM (User Number), STRNUM
(Store Number), SCHALN (User Access Level), SCHDFS (Default Flag). The program's F-spec
for SCHUAL and its chain against the user/school key pair are commented out in source
(change marker 10022); the SGM527 authority utility replaced the direct check. The
entity is documented for completeness only -- it plays no part in this module's data
flow.

## 4. Relationship Descriptions

1. **Refund Payable Header to Refund Payable Detail (identifying, by convention):**
   every detail row carries the header's batch number (SPRNUM) as its first key part.
   This program writes exactly one detail item (sequence 1) per header. The link is a
   value link; IBM i physical files carry no referential-integrity constraint.
2. **Student Master to Header:** the header's student number (STNUMB) holds the student
   master key (SSNUMB). Existence is validated at entry time; the master is never
   modified.
3. **Store/School Master to Header:** the header's store number field (SPRSTR) holds
   the school code, i.e. the TBLSTR key (STRNUM). Existence is validated at entry time;
   the table is never modified.
4. **School User Master to Header:** the header's created-by/updated-by user numbers are
   chained against SCHNUM to obtain the Last Updated By name. Name lookup only; the
   user master is never modified.
5. **Menu Profile to Header (and to everything else):** the internal user number from
   MENUSR is stamped into the header created/updated-by fields and the transaction row
   staff number. Value-level link only.
6. **Store/School Master to School Transaction:** the transaction row location (STRLOC)
   holds the school code; the row's location type (STRLTP) is copied from the school
   record's store/office flag (STRHDO).
7. **Header to School Transaction (logical, not enforced):** the transaction row carries
   no batch-number key field. The linkage is by convention: the description holds the
   AP batch number text ("AP # " plus number) and the reference field holds the student
   number. Downstream batch processing must resolve the linkage from these fields.

## 5. Key Design Notes

1. **Work-member pattern for WRKSCH:** WRKSCH is keyless. Each session creates a unique
   member (MBRGET + ADDMBR), overrides the file to it (OVRDBF), writes its transaction
   rows into it, and hands the member to batch job SPM522JQ, which overrides the same
   member name before calling SPM522. On a normal exit the member's contents are
   deleted (ZAPMBR). Row order within a member equals write order.
2. **Batch number assignment:** position at the highest header record (SETGT with the
   high-value key) and read backwards (READP); if end-of-file is hit first, start at 1.
   The source shows no record lock or allocation around the assignment, so two
   concurrent sessions could in principle receive the same batch number -- noted as a
   design risk, not as an observed fault.
3. **File open modes:** SPMRPH is opened update (UF) because the status is finalized
   after the transaction row write; SPMRPD and WRKSCH are opened output (O) -- write
   only. All read-only lookups (MENUPRF, MENUCTL, SCHUSR, TBLSTR, SSTMST) are opened
   input.
4. **Date conventions:** header dates are stored as 8-digit process dates (YYYYMMDD);
   the transaction row stores the low-order six digits plus a separate century flag;
   the view screen converts the header's updated date from stored order to
   day/month/year order for display.
5. **Status lifecycle:** V at write, A after the transaction row write succeeds; a
   write failure leaves the header at V with error 11 on screen. The business meaning
   of V and A comes from the TBLF04 payable-status table whose contents are not staged
   -- "Unable to determine from source code."
6. **No D-specs in the staged RPG member:** a staging artifact. All program-side field
   names, lengths and types in this document are reconstructed from the physical-file
   definitions, the display file and operator usage.

## 6. Known Gaps and Migration Notes

1. SCHUAL is defined and staged but unused in this module (commented-out chain); the
   SGM527 authority utility is the live check. Do not "restore" the SCHUAL chain
   without business confirmation.
2. TBLF04 table contents (source-type, payable-status and student-type descriptions)
   are not staged; description text shown on screen 2 cannot be reproduced from staged
   source.
3. WRKSCH rows have no key and no uniqueness constraint; the batch consumer (SPM522,
   not staged) owns deduplication and processing semantics -- "Unable to determine from
   source code."
4. MENU16 resolves job queues from the OPTIONS table (staged: key CTLQS# question
   number; CTLQAL alpha value carries the queue name); option 9325 is the transaction
   queue (CLP comment: STRJOBQ). The OPTIONS table contents are live-library data.
5. The MENUCTL key field is not confirmed from the staged excerpt.
6. Migration note: the member handoff (WRKSCH member name passed to SPM522JQ) is the
   integration contract; any re-platform must either preserve it or replace it with an
   explicit queue of transaction rows.

## 7. Diagram File Index

| Figure | File | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | Not generated for this build -- mermaid source below/section 2 is authoritative | Section 2 of this document; embedded in the Complete Functional Specification section 9A |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source under Business View v2 and batch S601_S765 build instructions |

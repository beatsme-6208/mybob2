# Student General Comments Entry
## Business Rules Wiki

**Module:** Student General Comments Entry
**Primary Program:** SST838CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to view and add general comments against individual students. Comments are stored in the SGMCOM file. The main screen displays a subfile of existing comments for the selected student, showing the creation date, the creating user's name, and the comment text. New comments are added via SST839; existing comments are viewed in detail via SST840.

| Program | Type | Purpose |
|---|---|---|
| SST838CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST838 with INNBR and student number |
| SST838 | RPG OPM | Main subfile program (329 lines): displays comments for a student |
| SST839 | RPG OPM | Add new comment entry screen |
| SST840 | RPG OPM | View/edit existing comment detail |
| SST841CL | CL | Print listing (Cmd 05) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 8 | SST838CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST838'). Terminates if CANCOD != 'OK'.

The module can also be called with a pre-set student number parameter (non-zero STUDN), in which case the student number field is pre-populated and protected (*IN14 = OFF protects field when STUDN != 0).

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and View Comments for a Student | P0 |
| US-002 | Add a New Comment for a Student | P0 |
| US-003 | View Detail of an Existing Comment | P1 |
| US-004 | Search for a Student | P1 |
| US-005 | Print the Comment Listing | P2 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 (SCH, min level 1). Program terminates if CANCOD != 'OK'.

### BR-002: Student Number Is Required to Add a New Comment
When Cmd 09 (Add/Amend Record) is pressed, the student number must not be zero (ERR,01: "Student Number must not be blank !").

### BR-003: Student Must Exist in the Student Master
The student number must exist in the student name cross-reference file (SSTMSX). If not found, ERR,02: "Student not exist, please check !" is shown.

### BR-004: Inactive Global Membership Blocks Access
Added 05/12/2022 (TAYLH): If the student's global membership record (ECMMBR) has status 'I' (manually inactive), the system blocks access and displays ERR,03: "Global membership is inactive, Pls check with ITD." (*IN11 set ON).

### BR-005: Comments Are Loaded from SGMCOM Partitioned by Student Type
Comments are keyed by CTYPE ('SSTMST'), student number (STUDN), and type ('1'). The INVKEY KLIST is used to position and read through SGMCOM.

### BR-006: Default School Is Retrieved from User's Default School Record
The user's default school (DFSTR) is retrieved from SCHUALL1 using the user number and school flag 'Y'. This is passed to SST839 and SST840 when calling detail programs.

### BR-007: Comment Date Is Converted for Display
The creation date (SGMCDT) is retrieved from SGMCOM in YYYYMMDD format and converted to DDMMYYYY for display using DAT507.

### BR-008: Comment User Name Is Resolved from Menu Profile
The creating user ID (SGMCID) is chained against MENUPRL2 to retrieve the user's name (MENPRF) for display in the subfile.

### BR-009: Store Short Name Is Retrieved from TBLSTR
The school/store code (SGMSTR) for each comment is chained against TBLSTR to get the store short name (STSHRT) for display. If not found, STSHRT is blanked.

### BR-010: Subfile Loads in Pages of Up to 13 Rows
The subfile control defines SFLSIZ(14) and SFLPAG(13). Page load reads SGMCOM sequentially by INVKEY; at end of file, loading stops.

### BR-011: Cmd 02 Reloads the Subfile Without Changing the Student
Cmd 02 (view invoice detail -- label is misleading, actually reloads subfile) calls NEWOPT to clear and reload the subfile.

### BR-012: Student Name Is Displayed from SSTMSX
After any student number change or lookup, SSTMSX is chained for the student number to get the student name (SSNAME -> SNAME) for display next to the student number field.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST838CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[Terminate]
    C -- Yes --> E[SST838 called with INNBR and STUDN]
    E --> F[Open MENUCTL, get school name]
    F --> G[Call DAT508 - get current date]
    G --> H[Get user default school from SCHUALL1]
    H --> I[Get student name from SSTMSX if STUDN not zero]
    I --> J[Load subfile NEWOPT subroutine]
    J --> K[Display SCRN3 footer + SCRN1 subfile control]
    K --> L{Command key or option}
    L -- Cmd01 --> M[Exit]
    L -- Cmd02 --> N[Reload subfile NEWOPT]
    N --> K
    L -- Cmd03=Student Search --> O{*IN14 ON - student# editable}
    O -- Yes --> P[Call SST501 - student search popup]
    P --> N
    L -- Cmd05=Print --> Q{*IN14 ON}
    Q -- Yes --> R[Call SST841CL]
    R --> N
    L -- Cmd09=Add --> S{*IN14 ON and STUDN not zero}
    S -- No --> T[Error - student# required]
    S -- Yes --> U[Call SST839 to add new comment]
    U --> N
    L -- I=View --> V[Call SST840 to view detail]
    V --> N
    L -- Roll Up --> W[Load next page LDSFLE]
    W --> K
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Error |
|---|---|---|
| Student Number | Must not be zero when adding | ERR,01: Student Number must not be blank ! |
| Student Number | Must exist in SSTMSX | ERR,02: Student not exist, please check ! |
| Membership Status | Must not be 'I' in ECMMBR | ERR,03: Global membership is inactive, Pls check with ITD. |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| View comments | Same as access |
| Add comments | Requires student number to be unlocked (*IN14 ON) |
| Print | Requires student number to be unlocked |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| General Comments | SGMCOM | Read | CTYPE + STUDN + STYPE |
| Student Name Cross-Reference | SSTMSX | Read | Student Number |
| School User Access | SCHUALL1 | Read | User Number + Default School flag |
| Global Membership | ECMMBR | Read | Member Number |
| Menu User Profile | MENUPRL2 | Read | User ID |
| Store Reference | TBLSTR | Read | Store Number |
| Screen Header Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Number | Text | Trigger |
|---|---|---|
| ERR,01 | Student Number must not be blank ! | STUDN = 0 on Cmd 09 |
| ERR,02 | Student not exist, please check ! | STUDN not in SSTMSX |
| ERR,03 | Global membership is inactive, Pls check with ITD. | ECMMBR EMBSTS = 'I' |

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Not found in BIBASSRC |
| SST839 | Add new comment | Available |
| SST840 | View comment detail | Available |
| SST841CL | Print comment listing | Available |
| SST501 | Student search popup (Cmd 03) | Available |
| DAT508 | Get current date DDMMYYYY | Not found in BIBASSRC |
| DAT507 | Date format conversion | Not found in BIBASSRC |
| SGMCOM | General comments file | Available |
| ECMMBR | Global membership file | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| SGM580 not in BIBASSRC | Auth logic unverifiable |
| DAT508 / DAT507 not in BIBASSRC | Date display will fail if utilities unavailable |
| Cmd 02 label "VIEW INVOICE DETAIL" is misleading | Actually reloads the subfile; likely a copy error from another module |
| *IN27 indicator unused | Defined but never SET in SCRN1 |

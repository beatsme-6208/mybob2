# SST903 -- School SMS Store Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Module: S557 | Menu Name: School SMS Store Enquiry | Program: SST903 (Controller: SST903CL)
Built: December 2026 | Standard: Business View v2

**Source files analyzed:**

| File | Staged Path | Role |
|---|---|---|
| SST903CL.CLP | 01_SOURCE_FILE\SST903CL_School_SMS_Store_Enquiry\ | Controller (11 lines; no auth call) |
| SST903.RPG | same folder | Main program (177 lines) |
| SST903FM.DSPF | same folder | Display file (SCRN1 search screen, SCRN2 result subfile, SCRN3 overlay footer) |

**Note:** The controller CLP SST903CL performs NO authentication call (no SGM580, no
GETUSR). It only declares three pass-by-reference variables and calls SST903. No auth
program call exists anywhere in the staged entry point; access is enforced by the
calling menu and IBM i object authority.

---

## Purpose

SST903 ("Search For SMS Store") is a read-only store lister used to pick a store. The
user optionally enters a starting store number; the program pages forward through the
store master (MKTSTE) showing only school-type stores ('S'), with the store's SMS name,
SMS contact number, and company name. Selecting a row with 'X' returns the store
number, SMS phone, and SMS name to the calling program. A 2012 revision (290212 /
29022C) replaced the earlier sales-team/staff file (SCHUAL) plus SGM527 store-authority
logic with a simple comparison against the store number passed in by the caller.

---

## Business Rules

### BR-001: Controller Has No Authentication Gate

**Rule:** SST903CL declares &OUTSTR (decimal 3, no initial value -- zero), &PHONE
(char 20), and &STRNM (char 8), then calls SST903 with those three variables. No
SGM580/GETUSR or other auth program is called by the CLP or the RPG; access control is
menu-level plus IBM i object authority. The RPG receives the variables as pass-by-
reference parameters: the first is the starting store number input (and the output
store number), the second and third receive the selected store's SMS phone and SMS
name.

Source: SST903CL.CLP (lines 4-9); SST903.RPG *ENTRY PLIST (OUTSTR, OUTPHN, OUTSNM).

### BR-002: Startup Resolves the User Profile

**Rule:** On startup the program chains MENUCTL for the header, chains the user-menu
profile (MENUPRF) on the job user id, and takes the internal user number (zero if the
user is not in the profile). The user number is combined with the starting store
number into a key list, but the current search uses only the store number. The screen
date comes from DATE10.

Source: SST903.RPG startup section (CHAIN MENUPRF 97, KEYSTR KLIST, CALL DATE10).

### BR-003: Only School-Type Stores Are Listed

**Rule:** Only store master records whose store type is 'S' (school store) are
eligible for the list. Store records of any other type are skipped.

Source: SST903.RPG LDSFLE (STETYP IFEQ 'S' "only sch").

### BR-004: The Passed-In Store Number Is Excluded When No Search Number Is Entered

**Rule:** When the user does not enter a search store number, a row is listed only if
its store number differs from the store number passed in by the caller (through the
CLP this value is always zero, which excludes a store numbered zero). When a search
store number IS entered, no such exclusion applies and the list starts at that store.

Source: SST903.RPG LDSFLE (indicator 13 set only when WTESTR <> 0; OUTSTR IFNE STESTR
gate); SST903CL.CLP (&OUTSTR declared without a value).

### BR-005: Row Display Is Gated by an Out-of-Source Flag

**Rule:** Even a school-type store passing the BR-004 test is written to the subfile
only when a flag field (OUTCDA) equals 'Y'. That flag was set by the SGM527
store-authority call, which the 29022C revision commented out; OUTCDA is not declared
in the staged RPG or DSPF (it presumably belongs to the store master layout or a
hidden display field, neither staged). Its runtime value, and therefore which rows are
displayed, is Unable to determine from source code.

Source: SST903.RPG LDSFLE lines 140-164 (commented SGM527 call 145-149; OUTCDA IFEQ
'Y' gate active).

### BR-006: Name and Phone Resolution

**Rule:** Each row's company name, SMS phone, and SMS name come from the store master
record itself. The company name for the entered starting store number is looked up
separately in the school master (TBLSTR) and shown in pink above the list.

Source: SST903.RPG LDSFLE (MOVEL STEPHN/STENAM, CHAIN TBLSTR STESTR); NEWOPT (CHAIN
TBLSTR WTESTR).

### BR-007: Selection Returns the Store to the Caller

**Rule:** When a row is selected with 'X', the program returns immediately with the
row's store number in the first parameter, the SMS phone in the second, and the SMS
name in the third. The controller CLP does nothing with the returned values; any
calling program that re-enters through the same pattern consumes them. The CLP's
&STRNM is 8 characters, matching the store master's 8-character SMS name.

Source: SST903.RPG selection handling (SEL IFEQ 'X' -> MOVEL into OUTSTR/OUTPHN/OUTSNM,
GOTO END); SST903CL.CLP variable lengths.

### BR-008: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.

Source: SST903.RPG (no WRITE/UPDATE/DELE to any input file).

### BR-009: Legacy Store-Access Check Is Disabled

**Rule:** The 29/02/2012 revision added a sales team/staff file (SCHUAL) to the file
specifications and commented out the earlier logic: the KEYSTR/CHAINSCHUAL position,
the per-store SGM527 authority call, and the "exclude store zero" test (OUTSTR ANDNE
0). The file is opened but never read. The key list (user number + store number) built
at startup is likewise no longer used by the SETLL.

Source: SST903.RPG header change note 290212; commented lines marked 29022C (lines
109, 129-136, 141-149, 166-173).

### BR-010: Paging and Exit

**Rule:** The subfile holds 15 rows, 14 per page; the ROLLUP key (Cmd03) loads the next
page from the saved file position. Cmd01 (End) exits the module.

Source: SST903FM.DSPF (SFLSIZ 0015 / SFLPAG 0014, N55 ROLLUP(03)); SST903.RPG (KA ->
END).

---

## Data Files Touched (all read-only)

| File | Role |
|---|---|
| MENUCTL | Screen header text |
| MENUPRF | User profile -- internal user number |
| SCHUAL | Sales team/staff file -- declared and opened, never read (legacy, 2012) |
| TBLSTR | School master -- company name lookup |
| MKTSTE | Store master (key: store number) -- list driver; type / phone / name source |

Programs called: DATE10 (Available, CTLSRC); SGM527 (Available -- staged in
_SUBPROGRAMS; call commented out as of 29/02/2012, not invoked at runtime).

---

*End of SST903 Business Rules Wiki.*

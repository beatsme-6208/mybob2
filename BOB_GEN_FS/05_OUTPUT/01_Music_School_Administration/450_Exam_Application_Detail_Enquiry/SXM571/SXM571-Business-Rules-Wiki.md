# SXM571 -- Exam Application Detail Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Module: S450 | Menu Name: Exam Application Detail Enquiry | Program: SXM571
Built: December 2026 | Standard: Business View v2

**Source files analyzed:**

| File | Staged Path | Role |
|---|---|---|
| SXM571.RPG | 01_SOURCE_FILE\SXM571_Exam_Application_Detail_Enquiry\ | Main program (~746 lines) |
| SXM571FM.DSPF | same folder | Display file (SCRN1 search screen, SCRN2 result subfile, SCRN4 key-fields screen) |

**Note:** This module has NO controller CLP. The menu calls SXM571 directly; there is no
*ENTRY PLIST and no authentication check of its own.

---

## Purpose

SXM571 is a read-only enquiry that lists examination application details for a school,
exam period, and examination code, narrowed by either an Examiner Id or a Teacher number.
The user picks one of two search-key modes (Examiner Id key, or Teacher # key), fills in
the key fields on the search screen (with search-popups for school, exam period, exam
code, and teacher/examiner numbers), and the program reads the exam schedule / application
files to produce a 10-row subfile of applications. Selecting a subfile row ('I') opens
the detail popup SXM572 (not staged).

---

## Business Rules

### BR-001: Module Starts Without a Controller or Authentication Gate

**Rule:** There is no CLP for this module. The menu calls SXM571 directly. The program
has no parameter list and performs no SGM580-style check; it relies on the menu-level
registration only. The internal user number (INUSR#) is resolved from the user profile via
the user-menu profile file (MENUPRF chain on USERID); if not found, INUSR# is zero.

Source: SXM571.RPG startup section (MENUCTL/MENUPRF chains).

### BR-002: Default School and Exam Period Are Seeded at Startup

**Rule:** On startup the program: (1) chains MENUCTL for the screen header; (2) calls
DAT508/DAT507 to get the system date (SYSDAT, YMD) and the current year-month
(WSYSYM, YYYYMM); (3) chains the user school-authorisation list (SCHUALL1) on INUSR# to
derive the default school number STRNUM -> WTRNUM; (4) defaults the exam period WXYYMM to
the current system year-month; (5) sets the search-key mode TOG=1 (*IN42 on) -- a 2008-02-27
change that replaced an earlier Z-ADD0 default.

Source: SXM571.RPG startup section; header change note 2008-02-27.

### BR-003: Two Search-Key Modes, Cycled by Cmd05

**Rule:** The enquiry supports two key modes, shown as indicators *IN41 and *IN42:
mode 1 (*IN41 on) = "Sch/Period/ExamCde/ExaminerId"; mode 2 (*IN42 on) =
"Sch/Period/ExamCde/Teacher #". The message array KEY (elements 1-2) carries these labels.
Cmd05 (TOGGLE) cycles the mode between the two. Only the active mode's validation and
search path run.

Source: SXM571.RPG TOGGLE handling; KEY array lines 744-746.

### BR-004: Search Values Are Obtained Through Popups

**Rule:** Cmd02 opens the school search (SGM526, returning user number / school number);
Cmd03 opens the exam-code search (SXM505 -- NOT staged; fills WXMSNM and chains SGMEXML1);
Cmd04 opens an in-program key-fields screen (SCRN4, KEYS subroutine, EXFMTSCRN4, X-select
toggles); Cmd06 opens the examiner-id search (SXM543CL -- NOT staged; only active in mode
1); Cmd07 opens the teacher search (STC501 with XXETTY='1'; only active in mode 2);
Cmd08 opens the non-teacher search (STC621 -- NOT staged; sets XXETTY='0'; only active in
mode 2). SXM505, SXM543CL, STC621 internals: Unable to determine from source code.

Source: SXM571.RPG command handlers (~lines 100-230).

### BR-005: School Validation (Errors 1-3)

**Rule:** On Enter, in order: (1) WTRNUM = 0 -> ERR,1 "Please enter school number.";
(2) chain TBLSTR (school master) fails -> ERR,2 "Please eneter a valid school number."
(spelling as in source); (3) SGM527 is called with (INUSR#, WTRNUM, OUTCDA); OUTCDA <> 'Y'
-> ERR,3 "You are not authorised to access this school." The SGM527 check replaced a
commented-out KEYSTR/CHAINSCHUAL block on 2008-03-02.

Source: SXM571.RPG lines 234, 240, 252; error text lines 731-733.

### BR-006: Exam Period Validation (Errors 6-8)

**Rule:** (1) WXYYMM = 0 -> ERR,6 "Exam period must not be blank !"; (2) the period is
converted (WXYYMM x 100 + 1) and validated via DAT507/SGM525; ERRFDT='Y' -> ERR,7 "Exam
period must be YYYYMM format."; (3) DAT506 checks the year range; an out-of-range year
moves an error text into the ERROR field. A commented-out check "Exam period must be <=
system month" (ERR,8) is NOT active -- future periods are accepted.

Source: SXM571.RPG lines 261-299 (ERR,8 line commented at 299); error text lines
736-738.

### BR-007: Exam Code Validation (Errors 4-5)

**Rule:** (1) exam code blank -> ERR,4 "Please enter examination code."; (2) chain
SGMEXML1 (exam master) fails -> ERR,5 "Please eneter a valid examination code." (spelling
as in source); on success the internal exam number SXMNUM is set from WXMSNM.

Source: SXM571.RPG lines 309-320; error text lines 734-735.

### BR-008: Examiner Mode Validation (Error 9)

**Rule:** In mode 1 (*IN41), if an Examiner Id (WXRNUM) is entered, it is chained against
SXMENR (examiner master); a miss -> ERR,9 "Examiner Id is not valid." A blank examiner id
is allowed (no filter).

Source: SXM571.RPG lines 322-331; error text line 739.

### BR-009: Teacher Mode Validation (Errors 10-13)

**Rule:** In mode 2 (*IN42): (1) a '?' in the teacher-type field opens the STCTTY prompt
(TBLF03); the picked value is validated with TBLF04; invalid -> ERR,11 "Teacher type is not
valid."; (2) teacher type set but teacher # (XXETCH) = 0 -> ERR,12 "Teacher # must be
entered."; (3) teacher # entered but type blank -> ERR,10 "Teacher type must be entered.";
(4) chain STCMST (type '1') or SXMTCH (type '0') fails -> ERR,13 "Teacher # is not valid."

Source: SXM571.RPG lines 334-390; error text lines 740-743.

### BR-010: Examiner-Key Search Path (Mode 1)

**Rule:** The program reads the exam schedule detail header (SXMSDH, via logical SXMSDHL2)
positioned on internal exam number + school number, then exam period start date WXSTRD
(= period YYYYMM01), skipping records with schedule date SXSDTE > WXENDD (start + 30 days).
An optional examiner filter compares the schedule examiner fields (SXEEM1/2/3) with
WXRNUM. For each header it reads the detail records (SXMSDD via SXMSDDL1 on SXSBCH),
skipping voided details (SXDSTS='V'), resolves the grade name via SGMGRD, and chains the
application data (SXMEAP) on status/attendance/result flags, candidate number, application
type, and teacher type/number. Candidate names come from SSTMST (type '1') or SXMCAN
(other), assembled by SST508.

Source: SXM571.RPG LDSFLE subroutine (mode *IN41 branch).

### BR-011: Teacher-Key Search Path (Mode 2)

**Rule:** The program reads the application list (SXMEAP, via logical SXMEAPL2) positioned
on school number + exam period, skipping voided applications (SXESTS='V'), filtered by
teacher number/type (XXETCH/XXETTY) and internal exam number (SXMNUM). The grade must
chain SGMGRD. The schedule header is found through the detail list (SXMSDDL1 -> SXMSDH) on
the application's exam branch (SXEEM1).

Source: SXM571.RPG LDSFLE subroutine (mode *IN42 branch).

### BR-012: Result Subfile (SCRN2)

**Rule:** Results are shown in a 10-row subfile with columns: school number, application
number (App#), candidate name, teacher/examiner number, teacher/examiner type, examiner id,
grade name, application status, and attendance/result flags. Row data is formatted with
name resolution per row (BR-010/BR-011 paths).

Source: SXM571FM.DSPF SCRN2 record format; SXM571.RPG subfile write logic.

### BR-013: Row Selection Opens the Detail Popup SXM572

**Rule:** When a subfile row is selected (SEL = 'I'), the program calls SXM572 with the
selected row's schedule branch (YXSBCH), detail sequence (YXDSEQ), application number
(YXEAP#), and a blank status. After SXM572 returns, the selection flag is cleared and the
subfile is updated; a returned status of 'KA' triggers the return path. SXM572 internals:
Unable to determine from source code (not staged).

Source: SXM571.RPG selection handling (~lines 402-470; CALL SXM572 at line 413). Note:
these lines carry margin markers but are ACTIVE code.

### BR-014: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/read/READE. The
module enquires on examination applications without modifying them.

Source: SXM571.RPG (no WRITE/UPDATE/DELE operations in the file specifications).

### BR-015: Error Message Inventory

**Rule:** The ERR array holds 20 messages; 13 are used (see BR-005 through BR-009). The
KEY array holds 2 search-mode labels. Messages are displayed on the SCRN1 error line;
indicators 21-24+ gate the error display. Source text misspellings ("eneter") are
reproduced verbatim.

Source: SXM571.RPG lines 730-746.

---

## Data Files Touched (all read-only)

| File | Role |
|---|---|
| MENUCTL | Screen header text |
| MENUPRF | User profile -> internal user number |
| SCHUALL1 | User school list -> default school number |
| TBLSTR | School master (validation) |
| SGMEXML1 | Exam master (validation, internal exam number) |
| SXMENR | Examiner master (mode 1 validation) |
| STCMST / SXMTCH | Teacher masters, types '1'/'0' (mode 2 validation) |
| SXMSDH / SXMSDHL2 | Exam schedule detail header |
| SXMSDD / SXMSDDL1 | Exam schedule detail records |
| SXMEAP / SXMEAPL2 | Examination application data |
| SSTMST / SXMCAN | Student / non-student candidate masters (names) |
| TBLFLD | STCTTY teacher-type table ('?' prompt) |

Programs called: MENUCTL/MENUPRF (files), DAT508, DAT507, DAT506, SGM525, SGM526, SGM527,
SST508, STC501, TBLF03, TBLF04 (Available); SXM505, SXM543CL, STC621, SXM572 (Not found --
not staged).

---

*End of SXM571 Business Rules Wiki.*
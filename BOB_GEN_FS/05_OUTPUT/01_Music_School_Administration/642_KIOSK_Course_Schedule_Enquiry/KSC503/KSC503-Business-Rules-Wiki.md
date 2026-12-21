# KIOSK Course Schedule Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S642 "KIOSK Course Schedule Enquiry" (program KSC503, display file KSC503FM). The
module is a read-only, three-level enquiry: the user lists the KIOSK course schedule
by an optional school and course, drills into the classes for a selected course, and
then opens the full KIOSK schedule detail for a selected class. Access to schools is
restricted in-program: a user only ever sees schedule records for schools they are
authorised for.

Every rule carries a one-line source evidence reference. Where the staged source
cannot prove a behaviour, the text says "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The KIOSK course schedule is the set of courses and classes exposed to the KIOSK
booking front end. It is held in two related files: a course schedule header file
(KSCKSH, "Kiosk Class Schedule Header") that lists, per school and course, the course
description and a birth-date window; and a course schedule detail file (KSCKSD,
"Kiosk Class Schedule Details") that lists, per school, course and day/time slot, the
class number, fee amounts, GST, counts and creation/update audit. This module
(S642 / KSC503) is a read-only browser over those files.

On start-up the program:

- opens the screen control file and chains the key record for the screen header,
- resolves the signed-in user (from the screen system fields) and chains the menu
  user preference to determine the user number used for authority lookups (the
  preference record's user number; zero when the record is absent),
- pre-loads the user's own school (and its name) if the user is associated with a
  school; otherwise the school is left blank, which means "all authorised schools",
- obtains the system date with century, converts it for display, and
- runs the initial course-schedule search automatically (the course subfile is loaded
  from the header file).

The user can then:

- press Cmd 02 (School) to pick a school, or Cmd 03 (Course) to pick a course;
  each of these calls an external selection helper and, if the result is valid,
  reloads the course list,
- press Cmd 05 (View All Course Schedule) to open the class list for the entered
  school and course, or select an individual course row (mark it "X") to open the
  class list for that specific course,
- on the class list, mark a class row "I" to view the full KIOSK schedule detail, or
  "L" to open the class-details helper,
- press Cmd 01 (Return) at any level to go back (or, from the first screen, to leave
  the module).

The program is enquiry only. It opens every database file read-only and performs no
create, update, or delete operation anywhere in the staged source.

## 2. How to Access This Module

- Menu S642 "KIOSK Course Schedule Enquiry" calls program KSC503 directly.
- There is no CLP wrapper and no SGM580/GETUSR program-level gate. Entry access is
  enforced by the calling menu and IBM i object authority on KSC503 and the files it
  opens.
- In addition, per-school access is enforced inside the program by the SGM527
  authority check (BR-009, BR-011, BR-014). This is the module's only access gate
  beyond menu/object authority.

## 3. User Stories

Full user stories are in `KSC503-User-Stories.md`. Summary:

| Story | One-line summary |
|---|---|
| US-001 | Open the module from the menu with menu/object authority; per-school access is gated by SGM527 |
| US-002 | See the course schedule list (own school pre-loaded, or all authorised schools) on start-up |
| US-003 | Pick a school (Cmd 02) and/or a course (Cmd 03) to refilter the list |
| US-004 | View all classes for the school+course, or drill into one selected course |
| US-005 | View the full KIOSK schedule detail for a class (I), or open class details (L) |
| US-006 | Move back and leave the module with Cmd 01 (Return) |

## 4. Business Rules

### BR-001: Entry Access Is by Menu and Object Authority; Per-School Access by SGM527

The staged source contains no CLP wrapper and no SGM580/GETUSR call, so entry to the
module is controlled by the calling menu and IBM i object authority. Within the
module, access to each school's schedule is enforced by the SGM527 authority check
(whole-screen for an entered school, BR-009, and per-record when listing "all
authorised schools", BR-014).

*Evidence: F specs lines 13-26 (no authority program file); CALL 'SGM527' lines
164-172, 256-262, 334-340.*

### BR-002: Screen Header Comes From The Screen Control File

On start-up the program opens the screen control file (MENUCTL) and chains the key
record; the control text is shown in the screen header. If the chain fails (indicator
99) the program simply closes the file and continues -- the header area is then
blank, but the module remains usable.

*Evidence: OPEN MENUCTL (line 57), CHAIN MENUCTL 99 (line 58), CLOSE MENUCTL
(line 59); no exit path on 99.*

### BR-003: The User's Identity Resolves From The Screen System Fields

The program reads the user identifier and terminal identifier from the screen system
data structure (SDS) and uses the user identifier for the menu-user-preference
lookup and for every SGM527 authority call.

*Evidence: SDS data structure lines 34-39 (USERID, TERMID); CHAIN MENUPRF by USERID
(line 61); PARM INUSR# on every SGM527 call (lines 165, 257, 335).*

### BR-004: The Menu User Preference Determines The User Number For Authority

The program chains the menu user preference file by the signed-in user. If a
preference record exists, its user number (MENUSR) is loaded and used for all
SGM527 authority lookups; if no record exists, the user number is set to zero,
and SGM527 skips its check and returns blank, so no school is authorised.

*Evidence: CHAIN MENUPRF 97 (line 61); N97 Z-ADD MENUSR INUSR# 50 (line 62);
97 Z-ADD 0 INUSR# (line 63).*

### BR-005: The User's Own School Is Pre-Loaded If One Is Associated

At start-up the program chains the school-user (all) file by the user number with a
"Y" flag. If a record is found, the associated school number is loaded into the
school field and its name is resolved from the school master; otherwise the school
field is left blank (meaning "all authorised schools") and the school name is
blanked.

*Evidence: MOVEL 'Y' WCHDFS (line 44); CHAIN SCHUALL1 96 (line 65); N96 Z-ADD
STRNUM WTRNUM (line 66); CHAIN TBLSTR 96 (line 69); N96 MOVEL STRNAM WTRNAM
(line 70).*

### BR-006: The Screen Shows The System Date And Time With Century

The screen header shows the current date and time. The date is obtained by calling
DAT508 (system date with century) and then converted from day/month/year to
year/month/day for the work field and re-presented for display by DAT507.

*Evidence: CALL 'DAT508' PARM SCDATE (lines 73-74); CALL 'DAT507' SCDATE->SYSDAT
(lines 77-81); SCDATE displayed at row 1 of each screen (DSPF).*

### BR-007: Cmd 02 (School) Selects A School Via An External Helper

Cmd 02 calls the school-selection helper SGM526 with the user number and a zero
school input. If the helper returns a non-zero school number, that value is loaded
into the school field and the change indicator is set so the course list is rebuilt.
If the helper returns zero (no selection), nothing changes.

*Evidence: KB DO (line 105); CALL 'SGM526' PARM INUSR#, PARM 0 ZTRNUM (lines
107-109); ZTRNUM IFNE *ZEROS -- Z-ADD ZTRNUM WTRNUM, SETON 02 (lines 110-113).*

### BR-008: Cmd 03 (Course) Selects And Validates A Course Via An External Helper

Cmd 03 calls the course-selection helper SWS561, passing the current course short
name and receiving a result. If the result is blank the search is abandoned (no
change). Otherwise the returned short name is validated against the course master:
on a match, the course number, short name and description are loaded and the change
indicator is set so the course list is rebuilt; on no match, the course fields are
cleared (course number zero, short name and description blank).

*Evidence: KC DO (line 118); CALL 'SWS561' PARM INUSR#, PARM WGCSNM XGCSNM (lines
120-122); CHAIN SGMCCTL1 96 (line 125); N96 loads WGCNUM/WGCSNM/WGCDSC + SETON 02
(lines 126-131); 96 clears the fields (lines 132-136).*

### BR-009: An Entered School Must Exist In The School Master

If a specific school number is entered, it must exist in the school master (TBLSTR).
If it does not, the error "Please enter valid school number." (ERR 01) is shown, the
school name is blanked, and the screen is redisplayed without a new search.

*Evidence: WTRNUM IFEQ *ZEROS / ELSE CHAIN TBLSTR 99 (lines 149, 154); 99 --
MOVEL ERR,1 ERROR, SETON 21, GOTO SCR01 (lines 156-161).*

### BR-010: An Entered School Must Be One The User Is Authorised For

After an entered school is confirmed to exist, the program calls SGM527 with the
user number and that school. If the user is not authorised for the school, the error
"You are not authorised to access this school." (ERR 03) is shown and the screen is
redisplayed without a new search.

*Evidence: CALL 'SGM527' PARM INUSR#, PARM WTRNUM, PARM OUTCDA (lines 164-167);
OUTCDA IFNE 'Y' -- MOVEL ERR,3 ERROR, SETON 21, GOTO SCR01 (lines 168-171).*

### BR-011: An Entered Course Must Exist In The Course Master (Or Be Blank)

If a specific course short name is entered, it must exist in the course master
(SGMCCTL1). If it does not, the error "Please enter valid course code." (ERR 02) is
shown and the screen is redisplayed. A blank course is valid and means "all
courses"; the course-description area then shows the text "Blank for all courses"
(DSC 02).

*Evidence: WGCSNM IFEQ *BLANK -- MOVEL DSC,2 WGCDSC (line 179); ELSE CHAIN SGMCCTL1
96 (line 181); 96 -- MOVEL ERR,2 ERROR, SETON 20, GOTO SCR01 (lines 184-188).*

### BR-012: A Blank School Means "All Authorised Schools"

When the school field is blank (zero), the program does not validate a specific
school and instead shows the text "Blank for all authorised schools" (DSC 01) in the
school-name area. The resulting list is then restricted to schools the user is
authorised for (per-record SGM527 filtering, BR-014).

*Evidence: WTRNUM IFEQ *ZEROS -- MOVEL DSC,1 WTRNAM (lines 149-151); per-record
SGM527 in LDSFLE (lines 254-262).*

### BR-013: The Course Subfile Lists Matching Course Schedule Header Records

The course subfile is loaded by positioning the course schedule header file (KSCKSH)
at the entered school and course (SETLL on the store+course key) and reading forward
to end of file. A record is included only if it matches the school filter (a set
school must equal the record's school; a blank school includes every school) and the
course filter (a set course must equal the record's course; a blank course includes
every course). Each displayed row shows the school number, course code, course
description, and the birth date from/to.

*Evidence: KSCSH SETLL KSCKSH (line 243); READ KSCKSH 55 loop (lines 245, 290);
store stop WTRNUM IFNE 0 ANDNE KSHTRN -- GOTO ENDCSH (lines 248-250); course skip
WGCSNM IFNE *BLANK ANDNE KSHCSN -- GOTO NXTCSH (lines 265-268); row copy to
YKHTRN/YKHCSN/YKHCDS (lines 271-273); WRITE SCRN2 (line 289).*

### BR-014: Per-Record School Authority Filtering For "All Schools"

When the school filter is blank (all schools), each header record's school is checked
against the user's authority with SGM527; any record for a school the user is not
authorised for is skipped, so the list only ever contains the user's authorised
schools. When a specific school is selected, this per-record check is skipped because
the whole-screen authority check (BR-010) has already passed.

*Evidence: WTRNUM IFEQ 0 -- CALL 'SGM527' PARM KSHTRN, PARM OUTCDA (lines 254-259);
OUTCDA IFNE 'Y' -- GOTO NXTCSH (lines 260-262).*

### BR-015: Cmd 05 (View All Course Schedule) Opens The Class List

Cmd 05 loads the school and course into the detail key, then rebuilds the class
subfile and displays the class-list screen. It is available only when the course
subfile has data (the screen enables Cmd 05 only on the subfile-present indicator).

*Evidence: KE DO (line 141); Z-ADD WTRNUM YKHTRN, MOVEL WGCSNM YKHCSN (lines
142-143); EXSR NEWOP2, EXSR DSPDTL (lines 144-145); CF05 on indicator 51 in DSPF.*

### BR-016: Selecting A Course Row Opens The Class List For That Course

After the course list is built, the program checks whether any course row is marked
for selection. For each selected row it reads that subfile record back (restoring the
row's school and course), clears the selection, and opens the class list for that
specific school and course. This is the drill-down path from a single course to its
classes.

*Evidence: N51 GOTO SCR01 when subfile empty (line 197); loop CHAIN SCRN2 by RRN
(lines 202-203); SEL IFEQ 'X' -- MOVE *BLANK SEL, UPDAT SCRN2, EXSR NEWOP2, EXSR
DSPDTL (lines 205-210). These lines carry columns-1-5 change markers (see
Section 11 of the FS) and are live code.*

### BR-017: The Class Subfile Lists Matching Schedule Detail Records

The class subfile is loaded by positioning the course schedule detail file (KSCKSD)
at the selected school and course (SETLL on the store+course key) and reading forward
to end of file, applying the same school filter (stop on a differing set school), a
per-record SGM527 authority check when the school is blank, and the course filter
(skip on a differing set course). Each displayed row shows the school, class number,
course unit, start date, day code, start/end times, fee w/o GST, GST, payment period,
and allocated/registered/available counts.

*Evidence: KSCSD SETLL KSCKSD (line 321); READ KSCKSD 65 loop (lines 323, 371);
store stop (lines 326-328); per-record SGM527 (lines 332-340); course skip (lines
343-346); row copy to XSD* fields (lines 349-366); WRITE SCRN6 (line 370).*

### BR-018: On The Class List, "I" Opens The KIOSK Schedule Detail And "L" Opens Class Details

For each selected class row, the code in the selection box decides the action: "I"
(View KIOSK Schedule Details) clears the selection and runs the schedule-detail
subroutine (DSPREC), which displays the full detail screen; "L" (View Class Details)
clears the selection and calls the class-details helper SGM601 with the class number.
These two selection branches carry columns-1-5 change markers (see Section 11 of the
FS) and are live code.

*Evidence: DSPDTL loop CHAIN SCRN6 by RRN (lines 398); SEL6 IFEQ 'I' -- EXSR DSPREC
(lines 401-405); SEL6 IFEQ 'L' -- CALL 'SGM601' PARM XSDCLS OUTNMB (lines 406-411).*

### BR-019: The Schedule Detail Screen Resolves All Lookups For The Selected Class

For the selected class, the detail screen (via the KSCKSDL1 logical file, keyed on
class number) resolves and displays: the school number and its name (TBLSTR), the
course unit and its description (SGMCCUL1), the day code and its day-of-week text
(TBLF04 lookup on table "SZDAYC"), the start date, start and end times, payment
period, course type, and the counts (allocated/registered/reserved/available). The
creation and update date, time and "by" user (resolved to a user name via SCHUSR) are
also shown. If any lookup fails, the corresponding field is left blank but the screen
is still shown.

*Evidence: XSDCLS CHAIN KSCKSDL1 91 (line 426); CHAIN TBLSTR 92 (lines 429-431);
CHAIN SGMCCUL1 93 (lines 433-435); MOVEL 'SZDAYC' TBLNAM + CALL 'TBLF04' (lines
441-447); TBLYN IFEQ 'Y' MOVEL TBLDSC JSDDCT (lines 448-450); CHAIN SCHUSR for
created/updated by name (lines 500-501, 512-513); EXFMT SCRN8 (line 516).*

### BR-020: Fee Totals Are Computed As Net Plus GST

The detail screen shows three fee groups, each as a net amount, a GST amount, and a
computed total: course fee (total = course fee w/o GST + course fee GST), registration
fee (total = reg fee w/o GST + reg fee GST), and deposit (total = deposit w/o GST +
deposit GST).

*Evidence: Z-ADD KSDCSA CTOTAM / ADD KSDCGS CTOTAM (lines 468-469); Z-ADD KSDRGA
RTOTAM / ADD KSDRGS RTOTAM (lines 472-473); Z-ADD KSDDPA DTOTAM / ADD KSDDGS DTOTAM
(lines 476-477).*

### BR-021: Stored Dates Are Converted To Day/Month/Year For Display

All date fields stored as year-month-day are converted to day/month/year for display
using DAT507 (e.g. the birth date from/to, the class start date, the schedule detail
start date, and the creation/update dates).

*Evidence: repeated CALL 'DAT507' with INFORM 'YMD', OTFORM 'DMY' (e.g. lines 275-279,
281-285, 353-357, 455-459, 479-489, 492-496, 504-508).*

### BR-022: The Module Is Read-Only

Every database file is declared read-only (IF E DISK). The program performs no
create, update, or delete on any database file. The only UPDATE statements act on the
in-memory subfile records (SCRN2, SCRN6) to clear a selection flag; these do not touch
any physical file.

*Evidence: F specs lines 13-26 (all IF E); UPDAT SCRN2 (line 207), UPDAT SCRN6
(lines 403, 408); no UPDATE/DELETE/CREATE/REPLACE on disk files.*

### BR-023: Cmd 01 (Return) Goes Back A Level Or Ends The Program

On the first screen Cmd 01 ends the program. On the class-list screen Cmd 01 returns
to the course screen; on the schedule-detail screen Cmd 01 returns to the class list.

*Evidence: main KA GOTO END (line 100); DSPDTL KA GOTO ENDSC2 (line 394) then
GOTO SCR02 (line 415) / ENDSR (line 418); DSPREC KA GOTO ENDDSP (line 519) then
ENDSR (line 520).*

### BR-024: The Subfiles Are Capped At 11 Rows With No Page-Down

Both result subfiles (the course subfile and the class subfile) are defined with size
11 and page 10. The program handles no page-down command for either, so a result set
with more than 10 rows cannot be fully viewed by paging; the user must narrow the
search (by school or course) to see more rows.

*Evidence: SFLSIZ(0011) SFLPAG(0010) for both SCRN1 and SCRN5 (DSPF lines 25-26,
124-125); no ROLLUP/paging command logic in the RPG.*

## 5. Process Flow

1. Open and chain the screen control file for the header (BR-002).
2. Resolve the signed-in user from the screen system fields (BR-003) and chain the
   menu user preference to determine the user number used for authority (BR-004).
3. Pre-load the user's own school and name if one is associated; otherwise leave the
   school blank (all authorised schools) (BR-005).
4. Get the system date with century and convert it for display (BR-006).
5. Run the initial course-schedule search: position the header file at the school and
   course, read forward to end of file, apply the school/course filters and the
   per-record authority filter, and load the course subfile (BR-013, BR-014).
6. Display the course screen (header, date/time, school + name, course code +
   description, the course subfile, and the error line).
7. Wait for the user on the course screen:
   - Cmd 01 -> end (BR-023).
   - Cmd 02 (School) -> SGM526; on a selection, load the school and mark for re-search
     (BR-007).
   - Cmd 03 (Course) -> SWS561; validate the returned course; on a match load course
     number/description and mark for re-search (BR-008).
   - Validate: entered school must exist (BR-009) and be authorised (BR-010); entered
     course must exist or be blank (BR-011); a blank school shows "all authorised
     schools" (BR-012).
   - Cmd 05 (View All Course Schedule) -> open the class list for the entered
     school+course (BR-015).
   - If the course was changed, rebuild the course subfile (BR-013) and redisplay.
   - If a course row is selected (X), open the class list for that course (BR-016).
   - Loop to step 7.
8. On the class-list screen: load the class subfile (BR-017). Wait for the user:
   - Cmd 01 -> return to the course screen (BR-023).
   - "I" on a class row -> show the full schedule detail (BR-018, BR-019, BR-020).
   - "L" on a class row -> call SGM601 for class details (BR-018).
   - Loop on the class list.

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School | Blank is accepted (means all authorised schools); if entered it must exist in the school master | "Please enter valid school number." (01) |
| V2 | School (authority) | An entered school must be one the user is authorised for (SGM527) | "You are not authorised to access this school." (03) |
| V3 | Course | Blank is accepted (means all courses); if entered it must exist in the course master | "Please enter valid course code." (02) |

The school-exists and course-exists validations run on every user response other than
Cmd 01/Cmd 02/Cmd 03 selection actions. A failed validation redisplay the screen with
the error line set; no search runs in that round. The per-record authority filter
(BR-014) is applied silently during the list load, not as an on-screen error.

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| KIOSK Course Schedule Header | KSCKSH | Read: source of the course list (SETLL on store+course, forward read to end of file) |
| KIOSK Course Schedule Detail | KSCKSD | Read: source of the class list (SETLL on store+course, forward read to end of file) |
| KIOSK Course Schedule Detail (by class) | KSCKSDL1 (logical on KSCKSD) | Read: full schedule detail for the selected class (CHAIN on class number) |
| Course Master | SGMCCT | Read (via SGMCCTL1): course description for the entered/selected course |
| Course Master by Short Name | SGMCCTL1 (logical on SGMCCT) | Read: unique key on course short name for validation and description |
| Course Unit Master (by unit) | SGMCCU (via SGMCCUL1) | Read: course-unit description on the detail screen |
| School / Store Master | TBLSTR | Read: school name for the entered school and for each listed/selected record |
| School User (all) | SCHUALL1 | Read: the user's associated school (pre-load) |
| User / Teacher | SCHUSR | Read: created-by and updated-by user names on the detail screen |
| Menu User Preference | MENUPRF | Read: user number used for authority (zero when the record is absent) |
| Screen Control | MENUCTL | Read: chain key record for the screen header |
| Current Date | (via DAT508) | Read (indirect): system date with century |

Detailed field-level definitions are in `KSC503-ERD.md`.

## 8. External Interfaces

| Interface | Type | Direction | Purpose |
|---|---|---|---|
| SGM526 | CALLED program | In/Out | School-selection helper (Cmd 02); returns the selected school number |
| SWS561 | CALLED program | In/Out | Course-selection helper (Cmd 03); returns the selected course short name |
| SGM527 | CALLED program | In/Out | Per-school authority check; returns Y (authorised) / N (not authorised) |
| SGM601 | CALLED program | Out | Class-details helper (selection "L"); opened with the selected class number |
| DAT508 | CALLED program | Out | Returns the 8-digit system date with century |
| DAT507 | CALLED program | Out | Converts stored dates between year-month-day and day-month/year for display |
| TBLF04 | CALLED program | Out | Table lookup; resolves the day code to day-of-week text (table "SZDAYC") |
| KIOSK booking front end | Data consumer | Out (indirect) | Consumes the KIOSK schedule data that this module displays; KSC503 itself only reads it |

No other external systems, interfaces, or output media are used by the staged source.
The display file is defined with the PRINT keyword, but the program performs no printer
writes.

## 9. Security and Authorization

- Entry access is by menu authority (who may open menu S642) and IBM i object
  authority on program KSC503 and the files it opens (BR-001). There is no CLP, no
  SGM580 and no GETUSR.
- Per-school access is enforced in-program by SGM527 (BR-009, BR-010, BR-012, BR-014).
  An entered school must be one the user is authorised for; when listing all schools,
  only authorised schools' records are shown.
- The user number used for authority is the MENUSR field of the menu user
  preference record; when no record exists it is zero, and SGM527 then returns
  blank so no school is authorised (BR-004).
- No other user-specific filtering of the data is performed.

## 10. Error Messages

Messages are defined in the program's DSC (descriptive) and ERR (error) blocks:

| ID | Block | Text | Raised when |
|---|---|---|---|
| 01 | DSC | Blank for all authorised schools. | School field is blank (informational echo, not an error) |
| 02 | DSC | Blank for all courses. | Course field is blank (informational echo, not an error) |
| 01 | ERR | Please enter valid school number. | Entered school does not exist in the school master |
| 02 | ERR | Please enter valid course code. | Entered course does not exist in the course master |
| 03 | ERR | You are not authorised to access this school. | SGM527 reports the user is not authorised for the entered school |

Errors are displayed in the red error line (row 20) of the course screen; the screen
is redisplayed without rerunning the search. The two DSC texts are informational
placeholders shown in the school/course name area, not error conditions.

## 11. Known Gaps and Business Risks

1. **Result lists are capped at 10 rows with no paging (BR-024).** Both subfiles hold
   11 rows and display 10, and no page-down command is handled. For a school/course
   with more than 10 matching rows the user cannot see the rest without narrowing the
   search.
2. **Cmd 07 (Accept) is advertised on the screen but not handled.** The course screen
   shows "Cmd 07 = Accept" (enabled with the subfile) and the detail screen shows
   "Cmd 07 = Accept", but the staged RPG has no Cmd 07 logic. The key appears to do
   nothing.
3. **Helper-program behaviour is not in this module's staged source.** SGM526 (school
   select), SWS561 (course select) and SGM601 (class details) are called as black
   boxes; only the call signatures are visible. Their exact screens and any internal
   authority (e.g. SGM601's own CLP SGM601CL) are outside this module's source.
4. **Users without a menu user preference record are locked out (BR-004).** With no
   record the user number is zero, SGM527 skips its check and returns blank, an
   entered school raises Error 03 and browsing shows no records. Whether this is
   intended (locked out) or a configuration gap cannot be determined from this
   module's source.
5. **Day-of-week and unit lookups are silent on miss.** If the day code has no row in
   table "SZDAYC" (TBLYN = N) or the course unit is not found (indicator 93), the
   corresponding text is left blank with no warning.
6. **Created/updated-by name depends on the user file.** The created-by and
   updated-by fields are resolved to a user name by chaining the user file; if the
   user record is absent the name is left blank.

## 12. Considerations for Modernisation

- Add real paging (or server-driven pagination) to both result lists so the full
  result set is reachable, and consider an end-course bound for the search.
- Implement or remove the advertised Cmd 07 (Accept) so the screen text and behaviour
  match.
- Replace the DSC/ERR text blocks with a message file (QCPFMRG) with message IDs; the
  DSC and ERR blocks both use IDs 01/02, which is ambiguous and error-prone.
- Centralise the SGM527 authority filter so it is applied uniformly (both whole-screen
  and per-record) and surface an explicit "no authorised schools" message instead of
  a silently empty list.
- Verify the zero-user-number fallback for users without a menu user preference
  record (currently results in no authorised schools) and document the intent.
- In a modern stack this module is a read-only master-detail drill-down (course list ->
  class list -> class detail) over two tables joined on school+course, with a
  per-school security filter and an auxiliary day/unit/user reference lookups.

# Print Licencee Exam Notification

## Entity Relationship Diagram (Business View)

> **Module:** Print Licencee Exam Notification (SXM632CL / SXM632)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SXM632CL_Print_Licencee_Exam_Notification)
> **Physical Files:** MENUCTL, SFCMST, SGMEXML1 (logical), SXMECA, SXMSDHL2 (logical), SXMSDD, OPTIONX (via DAT506); the display file referenced by the program is SXM632FMCF (not staged), staged base SXM632FM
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
| USER | AS/400 user profile (RTVUSRPRF) | user profile name | Supplies the profile to SGM580 for authorization; the internal user number it returns is NOT forwarded to SXM632 (see design notes) |
| MENU_CONTROL | MENUCTL (record 1) | control record no | Top and bottom screen captions |
| EXAM | SGMEXML1 (logical; physical file DDS not staged) | exam code | Validates the Examination Code field; supplies the exam number, exam name and school base number |
| EXAM_CATEGORY | SXMECA | exam number | The lower-grade family guard: the exam's category must be LG, LP or AT |
| EXAM_SCHEDULE | schedule file, read through logical view SXMSDHL2 (DDS not staged) | positioned on exam number | The listed rows: schedule batch, schedule date, schedule status, centre number |
| EXAM_CANDIDATE | SXMSDD | schedule batch number | Candidate count per schedule batch; only candidates in status S are counted |
| EXAM_CENTRE | SFCMST | centre number | Validates the schedule row's centre; supplies the centre name shown on the row |
| YEAR_RANGE_OPTION | OPTIONX (records 9911 and 9912, read by DAT506) | option record no | The allowed year window for the keyed exam period |
| SELECTION_SUBFILE | display file SXM632FMCF (not staged); staged base SXM632FM SCRN2 | relative record number (RRN) | The panel itself: exam/period/studio header plus the 11-row schedule list with X/I flags and reporting times |
| PRINT_REQUEST | (no physical file -- 3-parameter call handed to SXM634CL on F7) | n/a | One request per selected row: batch number, reporting time, studio number |
| DETAIL_REQUEST | (no physical file -- 3-parameter call handed to SXM635 on a row marked I) | n/a | One request per detail row: batch number, reporting time (passed as 20 positions), studio number |
| EXAM_SEARCH_REQUEST | (no physical file -- 1-parameter call handed to SXM505 on Cmd 02) | n/a | One request per Cmd 02: exam code in/out |

Note: this module **writes no business file at all**. Every file SXM632
opens is input-only (the display file is the only non-disk file). The only
write-family opcodes in the active code update the program's own display
subfile (the SEL flags). All persistence, if any, happens inside SXM634CL
or SXM635, which are not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**

```mermaid
erDiagram
    USER ||--o{ SELECTION_SUBFILE : "keys exam, period, studio"
    USER ||--o{ PRINT_REQUEST : "F7 accepts selected rows"
    USER ||--o| DETAIL_REQUEST : "I row view detail"
    USER ||--o| EXAM_SEARCH_REQUEST : "Cmd 02 exam code search"
    EXAM ||--o| EXAM_CATEGORY : "guard reads the category"
    EXAM ||--o{ EXAM_SCHEDULE : "sessions run one exam"
    EXAM_CENTRE ||--o{ EXAM_SCHEDULE : "sessions held at a centre"
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "candidate detail rows per batch"
    EXAM_SCHEDULE ||--o| SELECTION_SUBFILE : "listed rows shown on the panel"
    SELECTION_SUBFILE ||--o| PRINT_REQUEST : "X rows handed to SXM634CL"
    SELECTION_SUBFILE ||--o| DETAIL_REQUEST : "I rows handed to SXM635"
    YEAR_RANGE_OPTION ||--o| SELECTION_SUBFILE : "bounds the keyed period year"
    MENU_CONTROL ||--o| SELECTION_SUBFILE : "captions shown on the panel"

    USER {
        char PROFILE "signed-on user profile, 10 characters"
        numeric INNBR "internal user number returned by SGM580, not forwarded"
    }

    MENU_CONTROL {
        numeric CTLREC "record 1"
        char CTLCTR "top caption, line 1 col 20"
        char CTLSCR "bottom caption, line 22 col 2"
    }

    EXAM {
        char EXAM "exam code keyed, 8 characters"
        numeric SXMNUM "exam number"
        char SXMNAM "exam name, shown in pink"
        numeric SGBNUM "school base number, loaded but unused"
    }

    EXAM_CATEGORY {
        numeric EXAMNO "exam number, file key"
        char SXECAT "exam category, 2 characters"
    }

    EXAM_SCHEDULE {
        numeric EXAMNO "exam number, position key"
        numeric SXSBCH "schedule batch number, shown in pink"
        char SXSSTS "schedule status, S listed"
        numeric SXSDTE "schedule date YMD, packed 8"
        numeric SXSSTR "centre number, 3 digits"
    }

    EXAM_CANDIDATE {
        numeric SXSBCH "schedule batch number, SETLL key"
        char SXDSTS "candidate status, S counted"
    }

    EXAM_CENTRE {
        numeric SXSSTR "centre number, file key"
        char SFFRDS "centre description, copied to the 30-character row field"
    }

    YEAR_RANGE_OPTION {
        numeric REC9911 "option record 9911, from year"
        numeric REC9912 "option record 9912, to year"
    }

    SELECTION_SUBFILE {
        char EXAM "exam code, line 4"
        numeric PERIOD "exam period YYYYMM, line 5"
        char WXSSTD "studio number, line 6, added 14/6/19"
        char SEL "row flag, X select or I view"
        numeric SXSBCH "row batch number"
        numeric EXMDTE "row exam date D/M/YYYY display"
        char CENTRE "row centre name, 30 characters"
        numeric CANDX "row candidate count"
        numeric RTIME "row reporting time in minutes"
    }

    PRINT_REQUEST {
        numeric SXSBCH "batch number"
        numeric RTIME "reporting time, full field"
        char WXSSTD "studio number, 8 characters"
    }

    DETAIL_REQUEST {
        numeric SXSBCH "batch number"
        numeric RTIME "reporting time, passed as 20 positions"
        char WXSSTD "studio number, 8 characters"
    }

    EXAM_SEARCH_REQUEST {
        char EXAM "exam code in and out, 8 characters"
    }
```

## 3. Entity Definitions

### 3.1 USER

The signed-on AS/400 profile. The controller retrieves it with RTVUSRPRF
and passes it to SGM580 (group SCH, minimum level 1, program SXM632). The
internal user number SGM580 returns (INNBR) is **not** passed on: the
controller calls SXM632 with a zero batch number, a zero reporting time
and a blank studio number instead, so the operator identity does not flow
into the partner programs from this path.

### 3.2 MENU_CONTROL

Record 1 of MENUCTL. Two fields (CTLCTR, CTLSCR) are referenced into the
screen by REFFLD and display as the top (line 1, col 20) and bottom
(line 22, col 2) captions. Read at start-up with no miss handler.

### 3.3 EXAM

Exam master, read through the logical file SGMEXML1 keyed on the 8-character
exam code. A hit supplies the exam number (positions the schedule search),
the exam name (shown in pink on line 4) and the school base number (stored,
never used afterwards). A miss rejects the panel with error 02.

### 3.4 EXAM_CATEGORY

Exam category file SXMECA, keyed on the exam number. The exam's category
(SXECAT, 2 characters) must equal one of the three codes in the program's
GRD table (LG, LP, AT, source lines 444-447); a missing record or an
out-of-set category rejects the panel with error 08. The business meaning
of the LP and AT codes is "Unable to determine from source code."

### 3.5 EXAM_SCHEDULE

The licensee exam schedule, read through the logical view SXMSDHL2
positioned on the exam number (SETLL) and read forward. A record is listed
only when its schedule status (SXSSTS) is S, the year-month part of its
schedule date (SXSDTE, packed YMD) equals the keyed period, and its centre
number (SXSSTR) exists in the centre master. The batch number (SXSBCH) is
the row's identity for the print and detail calls.

### 3.6 EXAM_CANDIDATE

Exam candidate detail SXMSDD, positioned on the schedule batch number
(SETLL) and read to the end of the batch's range. Only rows whose candidate
status (SXDSTS) is S are added to the row's candidate count (CAND#, 4
display digits).

### 3.7 EXAM_CENTRE

Examination centre master SFCMST, keyed on the schedule row's centre number.
The description (SFFRDS) is copied into the 30-character row field CENTRE;
a row whose centre is not found is skipped from the list.

### 3.8 YEAR_RANGE_OPTION

Option records 9911 (from year) and 9912 (to year) of OPTIONX, read and
compared inside DAT506. On failure the utility's 34-character message
("Year MUST be within ... and ...") is displayed in the red error line.

### 3.9 SELECTION_SUBFILE

The panel. The main record (SCRN1 of the staged base) carries the exam code
(line 4), the exam period in YYYYMM form (line 5), the studio number
(line 6, added 14/6/19) and the exam name (line 4, output, pink). The
subfile record (SCRN2) holds, per row: the selection flag SEL (X/I/blank),
the batch number (pink), the exam date in D/M/YYYY form (blue), the centre
name, the candidate count (red) and the reporting time in minutes; five
further fields are hidden on the row (school group number, school number,
calendar edition, centre number, schedule date in internal form). The staged
base declares SFLSIZ 12 / SFLPAG 11; the file the program actually opens
(SXM632FMCF) is not staged.

### 3.10 PRINT_REQUEST

One per row marked X, issued on F7 in row order, synchronously, in the
user's job: batch number (SXSBCH), reporting time (RTIME, full field) and
studio number (WXSSTD). No return value is inspected. What SXM634CL does
with the request is "Unable to determine from source code."

### 3.11 DETAIL_REQUEST

One per row marked I, issued during the Enter pass: batch number (SXSBCH),
reporting time passed as 20 positions (wider than the staged 2-digit row
field) and studio number (WXSSTD), after the program sets its internal
option flag to 1. The row's flag is cleared afterwards. What SXM635 shows
is "Unable to determine from source code."

### 3.12 EXAM_SEARCH_REQUEST

One per Cmd 02 press: the exam code as a single in/out parameter handed to
SXM505. On a blank result the name is cleared; on a hit the exam master
re-read fills number, name and base number and the list is rebuilt.

## 4. Relationship Descriptions

- One USER may key and accept many SELECTION_SUBFILE sessions over time;
  each accepted F7 run yields one PRINT_REQUEST per row marked X.
- One EXAM has at most one EXAM_CATEGORY row; a missing row or a category
  outside LG/LP/AT rejects the panel (error 08).
- One EXAM is run by many EXAM_SCHEDULE rows; the schedule file is always
  positioned on the exam number, so the listed rows are always scoped to
  the keyed exam.
- One EXAM_CENTRE hosts many EXAM_SCHEDULE rows; each row is held at
  exactly one centre, and rows with an unknown centre are skipped.
- One EXAM_SCHEDULE batch has many EXAM_CANDIDATE rows; only candidates
  with status S are counted on the row.
- Only EXAM_SCHEDULE rows with schedule status S whose year-month equals
  the keyed period appear on the SELECTION_SUBFILE.
- One SELECTION_SUBFILE row yields at most one PRINT_REQUEST (flag X) or
  one DETAIL_REQUEST (flag I) per pass; the flags and reporting times do
  not survive a list rebuild.
- YEAR_RANGE_OPTION bounds the year part of the keyed period through
  DAT506.
- MENU_CONTROL record 1 captions the panel during all activity.

## 5. Key Design Notes

1. **Read-only module.** SXM632 is a pure selection/print-dispatch panel:
   six input-only disk files plus the display file. All persistence, if
   any, sits in SXM634CL or SXM635.
2. **The print path is a synchronous per-row call.** F7 walks the subfile
   and calls SXM634CL once per X row in the user's own interactive job;
   there is no SBMJOB anywhere in the controller (unlike the sibling
   SXM636CL, which submits SXM637 as a batch job).
3. **The category guard is a table, not a file flag.** The allowed family
   is the 3-entry GRD table {LG, LP, AT} in the source; both a missing
   category record and an out-of-set category produce the same message 08.
4. **Date duality.** The period is keyed as YYYYMM (packed 6 0); the
   schedule date is packed YMD; display form is D/M/YYYY via DAT507;
   calendar validity is checked by SGM525 (month/day, leap-year aware) and
   the year window by DAT506 (OPTIONX 9911/9912).
5. **Operator identity does not flow through.** The controller uses the
   profile and internal user number only for SGM580; the parameters passed
   to SXM632 are a zero batch, a zero time and a blank studio, so
   SXM635/SXM634CL cannot identify the operator from this call path.
6. **Display file mismatch.** The F-spec opens SXM632FMCF; the staged base
   SXM632FM carries the same three record formats, title and most fields,
   but not the work fields the program uses (exam number, category,
   record counters, table key, validity flag, date work fields, option
   flag, category work fields, subfile location). The exact layout of
   SXM632FMCF is "Unable to determine from source code."

## 6. Known Gaps and Migration Notes

1. **No DDS staged for any referenced file.** MENUCTL, SGMEXML1, SXMECA,
   SXMSDHL2, SXMSDD, SFCMST and OPTIONX have no staged definitions; field
   names and keys above are those referenced by SXM632's active code and
   by DAT506.
2. **SXM632FMCF not staged.** The actual display file is absent; the
   staged SXM632FM is a base/related version. The exact row layout and
   subfile sizing of the live screen is "Unable to determine from source
   code."
3. **SXM634CL, SXM635 and SXM505 not staged.** The notification layout,
   any status or audit updates, the detail screen and the search
   behaviour are "Unable to determine from source code."
4. **Status semantics undocumented.** Only schedule status S and candidate
   status S are listed/counted; the meaning of other values is "Unable to
   determine from source code." (no DDS staged).
5. **Category codes partially undocumented.** LG is identified by the
   module and screen text as the licensee lower-grade family; the meaning
   of LP and AT is "Unable to determine from source code."
6. **Hidden row fields are unreferenced.** SGUNUM, STRNUM and SCLAED on
   the staged subfile row are never referenced by the active RPG code.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | (embedded mermaid, no image file) | mermaid source embedded in section 2; markdown-only build, no rendered image |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged sources in 01_SOURCE_FILE\SXM632CL_Print_Licencee_Exam_Notification. ASCII only, no rendered images; mermaid fenced block for Figure 4. |

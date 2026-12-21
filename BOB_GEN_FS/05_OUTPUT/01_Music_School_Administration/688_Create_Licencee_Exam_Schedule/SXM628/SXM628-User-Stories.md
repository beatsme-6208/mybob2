# Create Licencee Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Create
Licencee Exam Schedule module (SXM628CL/SXM628) from the point of view of
the people who use it. Stories are written in plain business language and
grouped by theme so that business stakeholders, product owners and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

Two boundaries matter when reading the criteria:

1. The module itself only **collects, validates and dispatches**. The
   actual creation of the schedule record is performed by SXM629CL on F7;
   its source is not staged, so criteria about what that program writes stop
   at the call ("Unable to determine from source code.").
2. There is no change and no delete path in this module, so no story
   promises a correction or a cancellation of a saved schedule.

---

## Metadata

| Field | Value |
|---|---|
| Module | Create Licencee Exam Schedule (S688) |
| Primary Program | SXM628 (entry/validation panel, 1233 source lines) |
| Controller | SXM628CL (32 source lines) |
| Display File | SXM628FM (single record format SCRN1, 169 source lines) |
| Called writer | SXM629CL (performs the schedule creation on F7) -- source not staged |
| Batch job | none -- everything runs in the interactive job (no SBMJOB) |
| Menu | S688 Create Licencee Exam Schedule |
| Business Area | Music School Administration -- licensee examination scheduling |
| Primary Users | Exam administration staff with school-user group SCH and access level 1 or higher |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM628CL.CLP, SXM628.RPG, SXM628FM.DSPF (staged); SGM580.RPG, DATE10, DAT507.RPG, SGM525.RPG (staged references); MENUCTL, SFCMST, SGMEXML1, STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2, SXMSDHL3, RSXMSDH (files referenced, no DDS staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Getting to the panel safely | US-01, US-02 | Authorized entry, a screen I can trust |
| E2 -- Booking an exam session | US-03, US-04, US-05 | Key it, search it, accept it |
| E3 -- Keeping the schedule clean | US-06, US-07 | Clear rejections, examiner governance |

---

## Epic E1 -- Getting to the panel safely

### US-01 -- Only authorized exam administrators can open the panel

**As a** exam administrator,
**I want to** be checked against my school-user rights before the schedule
panel appears,
**so that** nobody without exam-scheduling authority can start creating
examination schedules.

**Acceptance criteria**

1. Before the screen is shown, the controller performs the standard
   school-user check (SGM580) for user group SCH, minimum access level 1,
   program name SXM628 (BR-01).
2. If the check returns anything other than OK, the program ends
   immediately and the screen is never displayed (BR-01).
3. The whole run, including the F7 hand-off, happens in my own interactive
   job -- no background job is started (BR-02).

### US-02 -- The panel shows reliable context before I start typing

**As a** exam administrator,
**I want to** see the standard programme captions and today's date and time
at the top of the panel,
**so that** I am working in the right programme and I know the current date
while I key exam dates.

**Acceptance criteria**

1. The top and bottom caption lines come from the central menu control file
   (MENUCTL, record 1) -- the same captions used across the examination
   menus (BR-03).
2. The system date (with century) is shown on line 1 and the system time on
   line 2, both in yellow (BR-04).
3. If the menu control record is missing, the captions show blank and the
   panel still opens -- the missing record does not stop the session
   (BR-03; source-observable behaviour, no miss handler exists).

---

## Epic E2 -- Booking an exam session

### US-03 -- I can key one full exam session in one screen pass

**As a** exam administrator,
**I want to** key the centre, exam date, exam code, the session times, up
to three breaks and up to three examiners on a single screen,
**so that** one exam session is fully described without leaving the panel.

**Acceptance criteria**

1. The screen offers: Examination Centre (line 3), Examination Date
   (line 4), Examination Studio (line 5), Examination Code with its
   description (line 6), Schedule Start/End Time (line 8), Tea Break 1
   (line 10), Lunch (line 12), Tea Break 2 (line 14), and three
   Examiner#/Type/Name rows (lines 16-18).
2. The studio is always the same as the centre -- it is filled in for me
   and the former "search studio" function is no longer active (BR-06).
3. Times are keyed in 24-hour HHMM form; breaks are optional in pairs but
   must stay inside the session and in the order tea break 1, lunch, tea
   break 2 (BR-10 to BR-13).
4. Examiners 1 and 2 are mandatory; examiner 3 is optional (BR-14 to
   BR-16).
5. Back-dated exam dates are accepted by this panel -- the old
   passed-date rejection has been switched off (BR-07; gap section 11.2 of
   the Business Rules Wiki).
6. The panel itself saves nothing: SXM628 contains no write operation; the
   "Schedule Batch Status" line stays blank (BR-23).

### US-04 -- I can search for the values I do not remember

**As a** exam administrator,
**I want to** use the panel's function keys to look up the exam store, the
exam code and each examiner,
**so that** I do not have to remember internal numbers.

**Acceptance criteria**

1. F2 ("Cmd 02 = Srch Exam Store") asks the exam-store search program
   (SGM526) for my authorised exam store and fills the Examination Centre
   field; the centre description is then shown (BR-05; SGM526 selection
   behaviour "Unable to determine from source code." -- staged copy is a
   stub).
2. F4 ("Cmd 04 = Srch Exam") asks the exam search program (SXM505) for the
   exam code and fills the code and its description (SXM505 source not
   staged).
3. F5/F6/F8 ("Cmd 05/06/08 = Srch Exmner1/2/3") each ask the examiner
   search program (SXM546) and fill the examiner number, type and name for
   that examiner row (BR-17).
4. After any search the screen returns to the same panel with my other
   entries untouched, and no validation is triggered by a search (BR-21).
5. The F3 legend "Cmd 03 = Srch Studio" is still printed, but F3 does
   nothing -- the function has been removed (BR-06, gap section 11.8).

### US-05 -- I accept a schedule with F7 and can book the next one back to back

**As a** exam administrator,
**I want to** press F7 to hand the completed, fully checked schedule to the
scheduling program, and then continue straight into the next schedule,
**so that** I can batch-book a whole exam day quickly.

**Acceptance criteria**

1. F7 ("Cmd 07 = Grouping/Accept") works only after every validation has
   passed on a plain Enter (BR-21, BR-22).
2. The schedule is handed to SXM629CL with: my user number, the centre,
   the studio, the exam number, the date, the session start/end, the three
   break pairs, the three examiner numbers, and a return key field
   (BR-22). What SXM629CL writes is "Unable to determine from source
   code." (source not staged).
3. If the scheduling program returns the key KA, my data stays on screen
   for review; otherwise the panel blanks out ready for the next schedule
   (BR-22).
4. F1 ("Cmd 01 = Return") ends the program at any time (BR-21).

---

## Epic E3 -- Keeping the schedule clean

### US-06 -- I get a precise, well-placed rejection when my data is wrong

**As a** exam administrator,
**I want to** get one clear message in the red line at the bottom, with the
offending field(s) highlighted, when anything I keyed is invalid,
**so that** I can correct exactly the right field without guessing.

**Acceptance criteria**

1. Every rejection shows a specific message in the red message line
   (line 20) and highlights the field or fields involved (BR-24).
2. Rejections cover: centre missing or unknown (errors 01/02), date missing,
   not a real calendar date, or failing the system date check (errors
   03/04 plus the system's own message), exam code missing or unknown
   (errors 07/08), session and break time problems (errors 09-18, 22), and
   examiner problems (errors 19-21, 23, 28) (BR-05 to BR-20).
3. My keyed data is kept on screen after a rejection, so I correct and
   re-Enter without re-typing (BR-21).
4. A schedule that would overlap an existing non-verified schedule for the
   same exam, centre, date and studio is rejected as a duplicate (error
   26) (BR-09).
5. Known imperfections the business accepts today: the overlap and clash
   scans can over-react to later-dated records, a lunch start without a
   lunch end passes, and two break checks use a generic message or the
   wrong highlight (Business Rules Wiki, gaps 11.3 to 11.6).

### US-07 -- Only the right examiners can be booked, once, and only where free

**As a** exam administrator,
**I want to** the panel to refuse an examiner who does not exist, who is
not authorized to invigilate this exam on this date, who appears twice, or
who is already booked in another school on the same day,
**so that** the published schedule only contains qualified and available
examiners.

**Acceptance criteria**

1. Examiners 1 and 2 are required; a blank number is rejected (error 19),
   and a number not in the examiner register is rejected (error 21)
   (BR-14, BR-15). Examiner 3 may be left blank (BR-16).
2. Each named examiner must hold an invigilation record that covers the
   schedule date (a zero end date means no expiry) and whose grade maps to
   exactly this exam; otherwise the examiner is rejected (error 20)
   (BR-18).
3. The same examiner cannot be keyed in two of the three rows (error 23)
   (BR-19).
4. An examiner who already appears on a non-verified schedule of another
   school on that date is rejected (error 28); bookings within the same
   school do not clash (BR-20).
5. The examiner's type is shown on screen, and the name is resolved from
   the teacher master for type 1 examiners and from the licensee teacher
   file for the others; a missing referenced teacher shows a blank name
   rather than an error (BR-17).

---

## Traceability

| Story | Business rules | Source evidence (staged files) |
|---|---|---|
| US-01 | BR-01, BR-02 | SXM628CL.CLP lines 6, 14, 21-30 |
| US-02 | BR-03, BR-04 | SXM628.RPG lines 42-56; SXM628FM.DSPF lines 26-46 |
| US-03 | BR-05, BR-06, BR-07, BR-10 to BR-16, BR-23 | SXM628.RPG lines 326-443, 483-765, 769-933; SGM525.RPG lines 25-48; SXM628FM.DSPF lines 52-144 |
| US-04 | BR-05, BR-06, BR-17, BR-21 | SXM628.RPG lines 119-182, 186-322; SXM628FM.DSPF lines 36, 47, 147-151, 166-168 |
| US-05 | BR-21, BR-22, BR-23 | SXM628.RPG lines 1041-1071, 122 (declaration only) |
| US-06 | BR-05 to BR-20, BR-24 | SXM628.RPG lines 326-1035, 1205-1233; SXM628FM.DSPF line 49, per-field indicators |
| US-07 | BR-14 to BR-20 | SXM628.RPG lines 769-1035, 1111-1161 (CHKNER) |

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SXM628CL_Create_Licencee_Exam_Schedule\*

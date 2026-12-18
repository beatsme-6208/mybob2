# SXM571 -- Exam Application Detail Enquiry
## User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Module: S450 | Menu Name: Exam Application Detail Enquiry | Program: SXM571
Built: December 2026 | Standard: Business View v2

**Note:** This module has no controller CLP; the menu calls SXM571 directly. All stories
are derived from the staged sources SXM571.RPG and SXM571FM.DSPF.

---

### US-001 | Search Applications by School, Period, and Exam Code

**As a** Examination Administration user,
**I want to** search examination applications using a school, an exam period, and an
examination code,
**so that** I can see all applications registered for that examination.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the search screen ("Exam Application Details Enquiry"): the school number, exam
  period (YYYYMM), and exam code fields are visible, with the search key line showing
  "Now Searching on.." and the active key-mode label.
- Given I enter a school number: on Enter the school is validated against the school
  master; a missing school shows "Please enter school number."; an unknown school shows
  "Please eneter a valid school number."
- Given I enter an exam period: blank shows "Exam period must not be blank !"; a
  non-YYYYMM value shows "Exam period must be YYYYMM format."; an out-of-range year is
  rejected. Future periods are accepted (the "must be <= system month" check is
  commented out).
- Given I enter an exam code: blank shows "Please enter examination code."; an unknown
  code shows "Please eneter a valid examination code."
- Given valid keys: the application list for that school / period / exam is produced.

### US-002 | Choose Between Examiner and Teacher Search Keys

**As a** Examination Administration user,
**I want to** choose whether to narrow the search by Examiner Id or by Teacher number,
**so that** I can answer either "which exams does this examiner invigilate" or "what
applications does this teacher have".

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen: Cmd04 ("Search Key Fields") opens a popup ("Display Available
  Searches") listing the two key modes with 'X' selection; Cmd05 toggles between them.
- Given mode 1 (Examiner Id key, default): the Examiner Id field is active; the
  Teacher fields are protected.
- Given mode 2 (Teacher # key): the Teaching Teacher # and Teacher Type fields are
  active; the Examiner Id field is protected.
- Given each mode: the "Now Searching on.." label shows the matching key description
  ("Sch/Period/ExamCde/ExaminerId" or "Sch/Period/ExamCde/Teacher #").

### US-003 | Per-School Authorisation

**As a** School administrator,
**I want** the system to confirm I am authorised for the school I am searching,
**so that** I cannot view another school's application data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a school number and press Enter: the system calls the school-authority
  check (SGM527) with my internal user number and the entered school.
- Given I am not authorised: "You are not authorised to access this school." is shown
  and the search does not run.
- Given I am authorised: the search proceeds.

### US-004 | Search-Popups for Every Key Field

**As a** Examination Administration user,
**I want** search popups for school, exam code, examiner, and teacher,
**so that** I do not need to memorise numbers.

**Priority:** P1 -- Should Have | **Confidence:** High for school/teacher search; Unable
to determine from source code for the exam-code, examiner, and non-teacher popups (those
programs are not staged)

#### Acceptance Criteria

- Given Cmd02: the school search (SGM526) opens and fills the school number.
- Given Cmd03: the exam-code search opens (program not staged; the picked code is
  validated against the exam master and fills the internal exam number).
- Given Cmd06 (mode 1 only): the examiner search opens (program not staged; the picked
  id is validated against the examiner master).
- Given Cmd07 (mode 2 only): the teacher search (STC501, type '1') opens; cancelling
  clears the selection; a picked number sets teacher number and type '1'.
- Given Cmd08 (mode 2 only): the non-teacher search opens (program not staged; sets
  teacher type '0').
- Given the teacher type field: '?' opens the STCTTY prompt; an invalid type shows
  "Teacher type is not valid."

### US-005 | Validate Teacher Entries in Teacher Mode

**As a** Examination Administration user,
**I want** teacher-mode entries validated before the search runs,
**so that** I get a clear message instead of an empty or wrong result list.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given teacher type set but no teacher number: "Teacher # must be entered."
- Given teacher number but no type: "Teacher type must be entered."
- Given a teacher number that does not exist in the matching master (type '1' ->
  student-teacher master, type '0' -> non-student-teacher master): "Teacher # is not
  valid."
- Given an invalid teacher type from the prompt: "Teacher type is not valid."

### US-006 | View the Application List

**As a** Examination Administration user,
**I want** the results shown in a scrollable subfile with application, candidate,
teacher/examiner, grade, status, and attendance/result information,
**so that** I can review the applications at a glance.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a successful search: a subfile of up to 10 rows per screen shows school number,
  application number (App#), candidate name, teacher/examiner number, type, examiner id,
  grade name, status, and attendance/result flags.
- Given candidate names: they are resolved from the student master (type '1') or the
  non-student master (other types) by the shared name utility.
- Given grade names: resolved from the grade table for each row.
- Given mode 1 (examiner key): only schedule records within the period window (period
  start through start + 30 days) and matching the optional examiner filter appear;
  voided details are skipped.
- Given mode 2 (teacher key): only non-voided applications for that teacher, type, and
  exam appear.

### US-007 | Open an Application's Detail Popup

**As a** Examination Administration user,
**I want to** select a subfile row to open its application detail,
**so that** I can review the full application record.

**Priority:** P0 -- Must Have | **Confidence:** Low (detail program not staged)

#### Acceptance Criteria

- Given a subfile row with 'I' in the selection column: the detail program (SXM572) is
  called with the row's schedule branch, detail sequence, and application number.
- Given SXM572's screens and behaviour: Unable to determine from source code (not
  staged).
- Given the popup returns: the selection flag clears and the subfile redisplays; a
  'KA' return signals exit.

### US-008 | Return Without Changing Anything

**As a** Examination Administration user,
**I want to** leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (Return) on any screen: the module exits.
- Given the whole module: no database writes occur anywhere; it is read-only.

---

*End of SXM571 User Stories.*
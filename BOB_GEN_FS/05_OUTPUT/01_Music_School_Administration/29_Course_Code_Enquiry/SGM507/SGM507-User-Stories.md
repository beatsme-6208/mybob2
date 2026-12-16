# User Stories: Course Code Enquiry

**Module:** SGM507 - Course Code Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Overview

These user stories describe the behaviour of the Course Code Enquiry pop-up search screen from the perspective of a staff user needing to look up and select a course from within another programme.

---

## US-001: Browse Active Courses by Course Code

**As a** staff user working in a programme that requires a Course selection,
**I want to** see a list of active courses ordered by Course Code,
**So that** I can find the course I need quickly.

### Acceptance Criteria

**Given** I have opened the Course Code Enquiry from a calling programme,
**When** the search screen appears,
**Then** a list of active courses is displayed, with each row showing the Course Code, Course Number, Base Classification details, and other course attributes.

**Given** I enter a Course Code in the "Start at Course Code" field,
**When** the list refreshes,
**Then** the list positions to the first Course Code equal to or after my entry.

---

## US-002: See Only Active Courses

**As a** staff user,
**I want to** see only courses that are currently active,
**So that** I cannot accidentally select a course that is no longer in use.

### Acceptance Criteria

**Given** some courses in the system are marked as inactive,
**When** the results list is displayed,
**Then** inactive courses are not shown in the list.

---

## US-003: Identify Course by Base Classification

**As a** staff user,
**I want to** see the Base Classification name alongside each course in the list,
**So that** I can distinguish between courses with similar codes that belong to different departments.

### Acceptance Criteria

**Given** the results list is displayed,
**When** I look at the Base Short Name column,
**Then** each row shows the abbreviated name of the Base Classification the course belongs to.

**Given** a course has no matching Base Classification record,
**When** I look at the Base Short Name column for that row,
**Then** the Base Short Name is blank for that row.

---

## US-004: Navigate Multi-Page Results

**As a** staff user,
**I want to** page through the results when there are more than 14 active courses to show,
**So that** I can see all options.

### Acceptance Criteria

**Given** there are more active courses than fit on one page,
**When** I press the Roll Up key,
**Then** the next page of courses is loaded and displayed.

**Given** I am on the last page of results,
**When** I press Roll Up,
**Then** no additional records are loaded.

---

## US-005: Select a Course

**As a** staff user,
**I want to** select a course from the results list,
**So that** the calling programme receives the correct Course Code and Course Number.

### Acceptance Criteria

**Given** I can see the course I need in the results list,
**When** I type X in the selection field next to that course and press Enter,
**Then** the calling programme receives the Course Short Name and Course Number for the selected course, and the enquiry screen closes.

---

## US-006: Exit Without Selecting

**As a** staff user,
**I want to** close the Course Code Enquiry without selecting a course,
**So that** the calling programme is not affected.

### Acceptance Criteria

**Given** the Course Code Enquiry is open,
**When** I press Cmd 01 (End),
**Then** the enquiry closes and the calling programme receives a blank Course Code and zero Course Number.

---

## US-007: Pre-filled Search When Context is Provided

**As a** staff user launching the enquiry from a context that already knows a Course Code,
**I want to** see the Course Code pre-filled and the matching Course Description displayed,
**So that** I can confirm whether the existing value is correct or search for an alternative.

### Acceptance Criteria

**Given** the calling programme has passed a Course Code when opening the enquiry,
**When** the search screen appears,
**Then** the Course Code field is pre-filled with the passed value, and the Course Description and Course Number are shown in the header.

---

*User stories derived from source analysis of SGM507, SGM507CL, SGM507FM (OPM RPG, IBM i). This programme is read-only; no data is created or modified.*

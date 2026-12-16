# User Stories: Course Unit Enquiry

**Module:** SGM551 - Course Unit Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Overview

These user stories describe the behaviour of the Course Unit Enquiry pop-up search screen from the perspective of a staff user needing to look up a Course Unit, optionally view its details, or select one to return to a calling programme.

---

## US-001: Browse Course Units by Short Name

**As a** staff user,
**I want to** see a list of Course Units ordered by their short name (Course Unit Code),
**So that** I can quickly locate the unit I am looking for.

### Acceptance Criteria

**Given** the Course Unit Enquiry is opened,
**When** the initial search mode is Unit Short Name,
**Then** a list of Course Units is displayed, ordered by Unit Short Name.

**Given** I type a Unit Short Name in the search field,
**When** I press Enter,
**Then** the list scrolls to begin at the first unit whose short name is equal to or after my entry.

---

## US-002: Toggle Search Key

**As a** staff user,
**I want to** switch between searching by Unit Code, Unit Number, Course Code, and Course Number,
**So that** I can find a unit using whichever piece of information I already know.

### Acceptance Criteria

**Given** I am on the search screen,
**When** I press Cmd 05 (Toggle Search),
**Then** the search key changes to the next available option, the input field for the new key becomes active, and irrelevant input fields are cleared and locked.

**Given** I am on search key 4 (Course Number),
**When** I press Cmd 05,
**Then** the search key wraps back to option 1 (Unit Short Name).

---

## US-003: Select Search Key Directly via Key Fields Screen

**As a** staff user,
**I want to** jump directly to any of the four search modes without pressing Cmd 05 multiple times,
**So that** I can switch search approaches quickly.

### Acceptance Criteria

**Given** I press Cmd 04 (Search Key Fields),
**When** the Available Searches screen appears,
**Then** all four search key options are listed, each with a selection field.

**Given** I mark one search key with X and press Enter,
**When** I return to the main search screen,
**Then** the selected search key is now active.

**Given** I press Cmd 01 on the Available Searches screen,
**When** I return to the main search screen,
**Then** the search key is unchanged.

---

## US-004: Navigate Multi-Page Results

**As a** staff user,
**I want to** page through the results when there are more than 10 units on the list,
**So that** I can see all available options.

### Acceptance Criteria

**Given** there are more Course Units than fit on one page,
**When** I press the Roll Up key,
**Then** the next page of units is loaded and displayed.

**Given** I am on the last page of results,
**When** I press Roll Up,
**Then** no additional records are loaded.

---

## US-005: View Course Unit Details

**As a** staff user,
**I want to** view full details of a Course Unit without leaving the search screen,
**So that** I can inspect attributes like level, class type, age range, and certificate type before deciding whether to select it.

### Acceptance Criteria

**Given** I can see a Course Unit in the list that I want to inspect,
**When** I type I in the selection field for that unit and press Enter,
**Then** the Course Unit Detail screen opens showing the full attributes for that unit.

**Given** I am viewing the Course Unit Detail screen,
**When** I press Cmd 01 (Return),
**Then** I am returned to the search list.

---

## US-006: Understand Class Type and Certificate Type Descriptions

**As a** staff user viewing the Course Unit Detail screen,
**I want to** see a plain-language description alongside the type codes,
**So that** I do not need to memorise what each code means.

### Acceptance Criteria

**Given** a course unit has a Class Type code,
**When** I view the detail screen,
**Then** both the code and its description are shown side by side.

**Given** a course unit has a Certificate Type code,
**When** I view the detail screen,
**Then** both the code and its description are shown side by side.

**Given** no description is found for a code,
**When** I view the detail screen,
**Then** the description field is blank but the code is still shown.

---

## US-007: See Age Range and Lesson Frequency in List

**As a** staff user,
**I want to** see the age range eligibility and lessons per month for each unit directly in the list,
**So that** I can compare units at a glance without opening the detail screen.

### Acceptance Criteria

**Given** a course unit has age attributes defined,
**When** I look at the list row for that unit,
**Then** the Lessons per Month count is visible in the list.

**Given** a course unit has no age attributes defined,
**When** I look at that row,
**Then** Lessons per Month shows zero.

---

## US-008: Select a Course Unit (Selection Mode)

**As a** staff user working in a programme that requires a Course Unit value,
**I want to** select a unit from the list,
**So that** the calling programme receives the correct Unit Number and Unit Short Name.

### Acceptance Criteria

**Given** the Course Unit Enquiry is in Selection mode,
**When** I type X in the selection field for a unit and press Enter,
**Then** the calling programme receives the Unit Number and Unit Short Name for the selected unit, and the enquiry closes.

---

## US-009: Enquiry-Only Browsing (No Selection Required)

**As a** staff user browsing course unit information without needing to pick a value,
**I want to** use the Course Unit Enquiry without being prompted to select a unit,
**So that** I can look up details freely.

### Acceptance Criteria

**Given** the Course Unit Enquiry is opened in standalone (enquiry-only) mode,
**When** the search screen appears,
**Then** the X selection option is not shown in the command bar, and I cannot return a selection to any calling programme.

---

## US-010: Exit Without Selecting

**As a** staff user,
**I want to** close the Course Unit Enquiry without selecting any unit,
**So that** the calling programme is not affected.

### Acceptance Criteria

**Given** the Course Unit Enquiry is open in Selection mode,
**When** I press Cmd 01 (Return),
**Then** the enquiry closes and the calling programme receives a zero Unit Number and blank Unit Short Name.

---

*User stories derived from source analysis of SGM551, SGM551CL, SGM551FM (OPM RPG, IBM i). This programme is read-only; no data is created or modified.*

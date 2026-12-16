# User Stories: Course Base Enquiry

**Module:** SGM539 - Course Base Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Overview

These user stories describe the behaviour of the Course Base Enquiry pop-up search screen from the perspective of a staff user needing to look up and select a Base Classification entry within another programme.

---

## US-001: View Base Classification List

**As a** staff user working in a programme that requires a Base Classification value,
**I want to** see a list of Base Classification entries starting from a chosen Base number,
**So that** I can find and select the correct classification for the task I am performing.

### Acceptance Criteria

**Given** I have opened the Course Base Enquiry from a calling programme,
**When** the search screen appears,
**Then** a list of Base Classification entries is displayed, starting from Base 1 by default.

**Given** I enter a specific Base number in the Start Search At field,
**When** the list refreshes,
**Then** the list positions to records at or after that Base number.

---

## US-002: Navigate Multi-Page Results

**As a** staff user,
**I want to** page through the list of results when there are more than 12 entries,
**So that** I can see all available classifications and not miss any entries.

### Acceptance Criteria

**Given** there are more classification records than fit on one page,
**When** I press the Roll Up key,
**Then** the next page of results is loaded and displayed.

**Given** I am on the last page of results,
**When** I press the Roll Up key,
**Then** no additional records are loaded and the list remains unchanged.

---

## US-003: Filter by Hierarchy Level

**As a** staff user,
**I want to** narrow my search by activating Sub-Base, Category, or Sub-Category filter fields,
**So that** I can quickly locate a specific classification within a large hierarchy.

### Acceptance Criteria

**Given** the search screen is displayed with Base-only filtering,
**When** I press Cmd 05 (Toggle Selection),
**Then** the Sub-Base filter field becomes active and I can enter a Sub-Base number.

**Given** I press Cmd 05 again,
**When** the screen refreshes,
**Then** the Category filter field also becomes active.

**Given** I press Cmd 05 a third time,
**When** the screen refreshes,
**Then** the Sub-Category filter field also becomes active, and all four levels are filterable.

**Given** I am at any filter level and press Cmd 05 to cycle back to Base-only,
**When** the screen refreshes,
**Then** the Sub-Base, Category, and Sub-Category values are automatically cleared to zero.

---

## US-004: Select a Classification Entry

**As a** staff user,
**I want to** select a classification entry from the results list,
**So that** the calling programme receives the correct Base, Sub-Base, Category, Sub-Category, and Short Name values.

### Acceptance Criteria

**Given** I can see the classification entry I need in the results list,
**When** I type X in the selection field next to that entry and press Enter,
**Then** the calling programme receives the Base, Sub-Base, Category, Sub-Category, and Short Name for that entry, and the enquiry screen closes.

**Given** I type X next to an entry that has no valid Base number,
**When** I press Enter,
**Then** the selection is ignored and I remain on the search screen.

---

## US-005: View Classification Hierarchy at a Glance

**As a** staff user,
**I want to** understand which hierarchy level each row represents,
**So that** I can distinguish between Base, Sub-Base, Category, and Sub-Category entries at a glance.

### Acceptance Criteria

**Given** the results list is displayed,
**When** I look at the row colours and the Short Name column,
**Then** Base-level entries are shown in yellow, Sub-Base entries in white, Category entries in blue, and Sub-Category entries in pink.

---

## US-006: Exit Without Selecting

**As a** staff user,
**I want to** exit the Course Base Enquiry without making a selection,
**So that** the calling programme is not affected and I can return to what I was doing.

### Acceptance Criteria

**Given** the Course Base Enquiry is open,
**When** I press Cmd 01 (End),
**Then** the enquiry closes and the calling programme receives zero or blank values for all output fields.

---

## US-007: View Creation and Update Dates

**As a** staff user,
**I want to** see the creation date and last updated date for each classification entry,
**So that** I can judge how current or historical a particular entry is.

### Acceptance Criteria

**Given** the results list is displayed,
**When** I look at the Creation Date and Updated Date columns,
**Then** both dates are shown in DD/MM/YYYY format.

---

*User stories derived from source analysis of SGM539, SGM539FM (OPM RPG, IBM i). This programme is read-only; no data is created or modified.*

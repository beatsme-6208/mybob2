# Suspended Course Unit Enquiry

**Module:** S34 | **Primary Program:** SGM681CL | **Type:** Subfile Search + Detail Enquiry
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Suspended Course Unit Enquiry screen allows authorised school users to browse and inspect
suspended course fee records. Users can search by course unit name, filter by school number and
record status, view a paginated list of suspended fee records, and drill into full detail for any
record. No data is created or modified -- this is a read-only enquiry. The screen may also be
called in pass-through mode from SGM682 to display the detail of a specific suspended record
directly.

---

## 2. Access Control

**BR-001 -- School-Level Authentication Required**
Access requires a valid school user account validated by the central access control check.
Users who fail the access check are returned to the calling menu without seeing any data.

**BR-002 -- School Number Must Be Authorised**
If a school number is manually entered, the system validates that the logged-in user has access
to that school. Entering an unauthorised school number shows an error and the list is not
refreshed.

---

## 3. Direct Detail Mode

**BR-003 -- Pass-Through from SGM682**
When called from the Course Fee Enquiry By School screen (SGM682) with a pre-selected course
unit number, school, class type, and fee start date, the system bypasses the search list and
opens the detail screen directly for that record. This allows cross-screen drilldown without
the user needing to re-search.

---

## 4. Search and Filter Behaviour

**BR-004 -- Course Unit Search by Short Name**
The user may type a course unit short name in the "Start at Course Unit" field. The list scrolls
to begin at the matching position. Cmd 03 opens an interactive course unit search popup (via the
Course Unit Enquiry helper SGM551) to find and select a unit by name.

**BR-005 -- School Number Filter**
Entering a school number in the School field filters the list to suspended fee records for that
school only. Leaving the field blank or zero shows all schools the user is authorised for.

**BR-006 -- Record Status Filter**
A record status code (such as Active or Inactive) may be entered to narrow the list. Pressing
"?" in the status field cycles through valid status codes from the reference table. Leaving
the field blank shows all statuses.

**BR-007 -- Paginated Subfile List**
Matching records are displayed in a paginated subfile (12 rows per page). The Roll Up key
advances to the next page. Scroll position is preserved across page changes.

---

## 5. Subfile Display Columns

The list screen (green-screen title: 'Search For Suspended Course Unit') shows per row:

- Course unit short name and description
- School number and school short name
- Class hour type code
- Suspension effective date (DD/MM/YYYY)
- Record status code

---

## 6. Detail View

**BR-008 -- I Selection Opens Suspended Course Unit Details**
Entering "I" against a list row opens the detail screen (green-screen title: 'Suspended Course
Unit Details') showing:
- Course unit short name and full description
- Suspended school number and name
- Class hour type code and description (decoded from SOPTYP reference table)
- Suspension effective date
- Record status and status description
- Created by: user name, date, time, and user number
- Last updated by: user name, date, time, and user number

**BR-009 -- Class Hour Type Description Decoded at Runtime**
The class hour type code is decoded against the SOPTYP reference table using the shared table
lookup utility. If not found, the description field is left blank.

**BR-010 -- Record Status Description Decoded at Runtime**
The record status code is decoded against the SZSTSF reference table using the shared table
lookup utility. The description is displayed beside the status code on both the list and
detail screens.

**BR-011 -- Audit Fields Decoded to User Names**
The created-by and last-updated-by user numbers are resolved to the user's full name using
the school user master file. If the user number is not found, the name is left blank.

---

## 7. Record Selection

**BR-012 -- X Selection Returns the Selected Record**
Entering "X" against a row returns the course unit number, school, class type, and effective
date to the calling program. This supports the cross-program drilldown initiated from SGM682.

**BR-013 -- Invalid Selections Cleared Silently**
Any selection code other than I or X is cleared from the row without an error message. The
subfile remains on the same page.

---

## 8. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Unit Master | Provides unit description for the search header and list |
| Suspended Class Fee Record | Core data entity; suspension records per unit, school, type, date |
| School Location | School number-to-name mapping for display |
| Class Hour Type Reference | Decodes class hour type codes to descriptions (SOPTYP) |
| Fee Record Status Reference | Decodes status codes to descriptions (SZSTSF) |
| School User Master | Resolves user numbers to full names for audit fields |

---

## 9. Command Keys

| Key | Action |
|---|---|
| Cmd 01 | Return to menu or close detail screen |
| Cmd 03 | Open interactive course unit search popup |
| Roll Up | Advance to next page of results |
| Change (02) | Reload subfile when search fields are changed |

---

## 10. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| School number entered | User must be authorised for that school | Error if not authorised |
| Record status "?" entered | Cycles to first valid code from SZSTSF reference table | Status code and description updated |
| Record status entered | Must be a valid code in the SZSTSF reference table | Error if not found |

---

## 11. Error Messages

| Error | Condition |
|---|---|
| School code is not invalid | Entered school is not accessible to this user |
| Rec status must be A Active or I Inactive | Status code not found in SZSTSF reference table |

---

## 12. Known Gaps and Limitations

- Modification history indicates screen size logic was added in July 2013 (TAYLH); no
  documentation of what triggered that change.
- The pass-through (direct detail) mode from SGM682 uses caller-supplied parameters
  without re-validating them against the database -- the system trusts the caller.

---

## 13. Modernisation Notes

- The two-step decode pattern (class type + status code via shared lookup) is used
  consistently across enquiry modules; a centralised decode service would reduce
  duplication.
- The creation and update audit trail (user, date, time) is manually maintained;
  database-level journaling would be a more reliable audit mechanism.

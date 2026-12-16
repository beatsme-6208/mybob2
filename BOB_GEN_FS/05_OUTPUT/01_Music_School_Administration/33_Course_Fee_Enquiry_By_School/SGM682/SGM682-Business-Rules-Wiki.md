# Course Fee Enquiry By School

**Module:** S33 | **Primary Program:** SGM682CL | **Type:** Subfile Search + Detail Enquiry
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Course Fee Enquiry By School screen allows authorised school users to browse and inspect
course fee records filtered by school and fee status. Users can scroll through a paginated list
of course units, see fee totals, suspended class details, and drill into full fee band breakdowns.
The screen does not create or modify any data -- it is a read-only enquiry tool.

---

## 2. Access Control

**BR-001 -- School-Level Authentication Required**
Access requires a valid school user account. The system verifies the user identity and school
access level before the main screen is displayed. Users who fail this check are returned to the
calling menu without seeing any data.

**BR-002 -- School Number Defaults to User's Assigned School**
When no school number is manually entered, the system defaults to the school number associated
with the logged-in user's profile. Users with authority across multiple schools may override
this default.

**BR-003 -- School Must Be Authorised for the User**
If a school number is manually entered, the system validates that the logged-in user is
authorised to access that school. Entering an unauthorised school number produces an error and
the list is not refreshed.

---

## 3. Search and Filter Behaviour

**BR-004 -- Course Unit Search by Short Name**
The user may type a course unit short name in the "Start at Course Unit" field. The list scrolls
to begin at the matching position in alphabetical order. Cmd 03 opens an interactive course unit
search popup (via the Course Unit Enquiry helper) to find and select a unit by name.

**BR-005 -- Fee Status Filter**
A fee status filter field is available. Entering a status code (such as Active or Inactive)
narrows the list to records matching that status. Pressing "?" in the status field cycles
through available status values from the reference table. Leaving the field blank returns all
statuses.

**BR-006 -- Paginated Subfile List**
Matching records are displayed in a paginated subfile. The Roll Up key advances to the next
page. Cmd 06 (Toggle) switches between a condensed and an expanded row format. Scroll position
is preserved across page changes.

---

## 4. Subfile Display Columns

The list screen (green-screen title: 'Search For Course Fee By School') shows the following
per row:

- Course unit short name (identifier)
- Course unit description (up to 19 characters)
- School number and school short name
- Total fee amount
- Class hour type code
- Fee start and end dates (displayed in DD/MM/YYYY)
- Suspended class effective date (if applicable)
- Record status indicator

---

## 5. Fee Calculation and GST

**BR-007 -- Fee Total Includes Tuition and Facility Components**
The displayed fee total combines the tuition fee and the facility fee for the course unit.
Both components are sourced from the course fee record.

**BR-008 -- GST is Computed at Display Time**
The system retrieves the current GST rate from the system options table. The GST amount is
calculated as (Total Fee x GST Rate / 100). The fee-with-GST figure is computed but stored
separately from the fee components -- it is a display-only value.

**BR-009 -- Fee Terms Month**
The number of fee payment months is displayed alongside the fee band. This value is taken from
the fee terms table linked to the course unit's school.

**BR-010 -- Special Billing Override**
If a special billing record exists for a course unit (added from June 2065 onwards), the fee
term months are taken from the special billing record rather than the standard fee term. This
override is applied silently -- no warning is shown to the user.

---

## 6. Record Selection

**BR-011 -- I Selection Opens Fee Band Detail**
Entering "I" against a row opens the detail view showing the full fee schedule: tuition, facility,
start date, end date, class hour type description, and audit trail (created by/date/time, last
updated by/date/time).

**BR-012 -- X Selection Returns the Selected Record**
Entering "X" against a row returns the course unit number, school, class type, and fee start date
to the calling program. This supports cross-program drilldown (e.g. from SGM681 Suspended Course
Unit Enquiry).

**BR-013 -- S Selection Opens Suspended Course Unit View**
Entering "S" against a row calls the Suspended Course Unit Enquiry (SGM681) in pass-through mode,
showing suspension details for that course unit. This option is only shown when the calling context
includes suspension data.

**BR-014 -- Invalid Selections Cleared Silently**
Any selection code other than I, X, or S is cleared from the row without an error message. The
subfile is refreshed to the same page position.

---

## 7. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Unit Master | Core course unit records; provides unit number and description |
| Course Fee Band | Fee records per course unit; tuition, facility amounts, dates, status |
| Suspended Class Fee | Extension table with suspension effective dates per fee record |
| School Location | School number-to-name mapping |
| Fee Terms Table | Number of payment months per school-course combination |
| Special Billing Record | Overrides fee term months for specific course units |
| GST Rate (System Options) | Current GST percentage retrieved at runtime |
| Course Unit Alpha View | Logical view of course units sorted by short name for search |

---

## 8. Command Keys

| Key | Action |
|---|---|
| Cmd 01 | Return to menu |
| Cmd 03 | Open interactive course unit search popup |
| Cmd 06 | Toggle between condensed and expanded row view |
| Roll Up | Advance to next page of results |
| Change (02) | Reload subfile when search fields are changed |

---

## 9. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| School number entered | User must be authorised for that school | Error if not authorised |
| Course unit short name entered | Must exist in course unit master | No match = blank description shown |
| Fee status "?" entered | Cycles to first valid status code from reference table | Status description updated |
| Fee status entered | Must be a valid code from the SZSTSF reference table | Error if not found |

---

## 10. Error Messages

| Error | Condition |
|---|---|
| School code is not invalid | Entered school number is not accessible to this user |
| Rec status must be A Active or I Inactive | Entered status code not found in reference table |

---

## 11. Known Gaps and Limitations

- The fee-with-GST figure is a display-only runtime calculation; it is not persisted.
- S selection (Suspended Course Unit view) is only enabled when the caller passes
  a non-zero course unit number as a parameter (SGM681 integration).
- The screen size is set to 10 rows per page; wider terminals (27-row) are not
  explicitly handled for this module.

---

## 12. Modernisation Notes

- The fee calculation logic (tuition + facility + GST) could be extracted into a shared
  service to avoid duplication across SGM681, SGM682, and SGM513.
- The special billing override (silent, no user notification) is a risk; a visual
  indicator on the row would improve transparency.
- The "?" status lookup pattern is a legacy UI convenience; a dropdown or prompt would
  be cleaner in a modern interface.

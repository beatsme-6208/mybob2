# Miscellaneous Charge Code Enquiry -- Business Rules Wiki

**Module:** S No 207 -- Miscellaneous Charge Code Enquiry
**Called program:** SPM696CL (wrapper) / SPM696 (interactive enquiry)
**Document type:** Business Rules Wiki (Business View v2 -- plain English, no program internals)
**Content source:** staged source analysis only (SPM696.RPG, SPM696CL.clp, SPM696FM.DSPF and staged shared utilities). AS400 files downloaded: NONE.
**Prepared:** 2026-12-17

---

## 1. System Overview

The Miscellaneous Charge Code Enquiry is a read-only, interactive enquiry screen that lets
authorised school administration staff list the miscellaneous charge codes held on the system
and inspect each code's key attributes: charge number, description, whether the code is
GST-flagged, its GST reference number, its general ledger code, and its record status.

Key characteristics:

- **Listing:** Charge codes are listed in charge-number sequence, starting from a
  charge number entered by the operator (or from the beginning of the file if no start number
  is given). Fourteen charge codes are shown per page.
- **Paging:** The operator pages forward through the listing with the roll keys. There is no
  previous-page function.
- **Re-search:** Changing the start charge number and pressing Enter restarts the listing
  from the new number.
- **Drill-down:** Typing "I" against a listed charge code hands the selected charge number
  and its description to a separate detail program for viewing. The enquiry screen itself
  never shows or changes detail records.
- **Read-only:** No data on the system is created, changed, or deleted by this enquiry.

The screen presents the charge code listing with a header showing the system name, the
screen title "Miscellaneous Charge Code Enquiry", and the system date and time. A footer
line reads "Cmd 01 = Return", "I = View Detail" and "Roll Keys to Page".

## 2. How to Access

- **Menu:** Yamaha Music school administration menu, S No 207 -- "Miscellaneous Charge Code Enquiry".
- **Screen:** Miscellaneous Charge Code Enquiry (green-screen title: 'Miscellaneous Charge Code Enquiry').
- **Entry point:** The menu runs the wrapper program SPM696CL, which first checks the operator's
  authorisation and then starts the enquiry screen SPM696.
- **Exit:** The exit key (the specific 5250 key is Unable to determine from source code); the
  screen footer advertises "Cmd 01 = Return" (F1).

## 3. User Stories Summary

Full stories are in SPM696-User-Stories.md. Summary:

1. As authorised staff, I want to list all miscellaneous charge codes so that I can find the
   code I am interested in.
2. As authorised staff, I want to start the listing from a specific charge number so that I do
   not have to page through unrelated codes.
3. As authorised staff, I want to page forward through the listing so that I can see codes
   beyond the first page.
4. As authorised staff, I want to view the detail of a charge code so that I can inspect the
   information behind the listed code.
5. As authorised staff, I want the record status of each code highlighted when it is active so
   that I can identify active codes at a glance.
6. As a system administrator, I want only authorised school users to reach the enquiry so that
   charge code data is not exposed to unauthorised users.

## 4. Business Rules

### BR-001 -- The enquiry is read-only

The enquiry only reads charge code information. It never creates, changes, or deletes any
record on the system.

- **Pass:** The operator browses and pages the listing; no data change is possible.
- **Fail:** Not applicable -- there is no update path in this program.

### BR-002 -- Listing starts at or after the entered charge number

The listing always begins at the first charge code whose charge number is greater than or
equal to the charge number entered by the operator. If the start number is zero or blank, the
listing starts at the beginning of the file.

- **Pass:** A start number is accepted; listing begins at the first code at or after that number.
- **Fail:** No explicit range or edit validation of the start number exists beyond the numeric
  field definition; handling of invalid operator entries: Unable to determine from source code.

### BR-003 -- Fixed page size and ordering

Charge codes are listed in charge-number key order, fourteen codes per page.

- **Pass:** Each page shows up to fourteen records in charge-number order.
- **Fail:** End of file ends the listing; the last page simply shows fewer records.

### BR-004 -- Only 'I' is accepted for detail viewing

Only the value 'I' entered against a listed charge code is accepted to open the detail view.
Any other value produces the error message "Please key in only 'I' for Detail Viewing !" and
the selection column is highlighted.

- **Pass:** 'I' entered against a listed code -> the selected charge number and description are
  handed to the detail program and the operator moves to the detail view.
- **Fail:** Any other value (including a changed record whose selection was cleared) -> the
  message above is shown, the invalid entry is cleared, and the listing redisplays. Note that
  because the check is "not equal to 'I'", a changed record whose selection was cleared to
  blanks also triggers the message.

### BR-005 -- Active-status highlighting

A charge code whose record status is 'A' is highlighted with reverse image in the Status
column; other statuses are shown without reverse image. The status character itself is always
displayed.

- **Pass:** Status 'A' -> highlighted on screen.
- **Fail:** Any other status -> shown normally. Meaning of status values other than the
  highlighting rule: Unable to determine from source code.

### BR-006 -- Detail viewing is delegated

Detail viewing hands the selected charge number and its description to the separate detail
program (SPM697). The enquiry program itself does not display or process detail records.

- **Pass:** The drill-down passes the selected code to the detail program.
- **Fail:** The detail program's own behaviour: Unable to determine from source code (not staged).

### BR-007 -- Authorisation is mandatory

Program execution requires successful school-user authorisation: the authorisation check must
return "OK" for user group 'SCH' (School User), minimum access level 1, for program 'SPM696'.
On failure the wrapper ends immediately and the enquiry never runs.

- **Pass:** Authorisation returns "OK" -> the enquiry screen starts.
- **Fail:** Authorisation fails -> the wrapper ends silently; the enquiry screen is never
  displayed. The authorisation program shows its own messages (see Section 10).

### BR-008 -- Re-search resets, paging continues

Each new search (the operator changes the start charge number and presses Enter) clears the
listing and reloads from the new start number. The paging position is reset to zero by a new
search and continues from the saved position when the roll keys are used.

- **Pass:** New search -> listing restarts at the new start number. Roll key -> next page from
  the saved position.
- **Fail:** There is no previous-page handling; rolling back beyond the first page is not coded.

### BR-009 -- Screen header information

The screen header information (the system name, centered, and the screen name in the footer)
is taken from the menu control file. The program title "SPM696" and the screen title
"Miscellaneous Charge Code Enquiry" are fixed screen literals.

- **Pass:** The menu control record is found -> header/footer display fields are populated.
- **Fail:** If the menu control record is not found, processing continues and the display
  fields keep their initial values.

<!-- BR-WIKI-CONT -->
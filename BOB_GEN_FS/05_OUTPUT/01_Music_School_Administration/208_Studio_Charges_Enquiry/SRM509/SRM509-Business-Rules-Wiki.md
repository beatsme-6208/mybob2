# SRM509 -- Business Rules Wiki
## Studio Charges Enquiry (Business View v2)

| Item | Value |
|---|---|
| Module (manifest S No) | 208 |
| Manifest name | Studio Charges Enquiry |
| Entry program | SRM509CL |
| Main program | SRM509 -- Studio Booking Charge Rate Search |
| Detail program | SRM510 -- Search For Studio Booking Charge Details |
| Data | Booking Charge Header and Booking Charge Detail (rate ranges) -- read-only |
| Staged source folder | SRM509_Studio_Occupancy_Enquiry (folder name differs from the manifest name; the source content is unambiguously a Studio Booking Charge enquiry -- see Section 11) |
| Document basis | Staged source analysis only (`_analysis\SRM509.md`); no live AS/400 connection; AS400 files downloaded: NONE |

---

## 1. System Overview

Studio Charges Enquiry is a purely interactive, read-only enquiry for studio booking charges. A
studio booking charge is a chargeable studio/instrument booking offering; each charge carries a
header record (who it is for, what it applies to, minimum booking hours, active/inactive status)
and one or more dated rate ranges (hourly booking rate per store and hours indicator).

The module lets an authorised school user:

1. List studio booking charge headers on the screen Studio Charges Enquiry (green-screen title:
   'Search For Studio Charge Number'), starting at a charge number of their choice and filtering
   by status: Active, Inactive, or All.
2. Drill into the dated rate ranges of one selected charge on the screen Studio Charges Enquiry
   -- Charge Details (green-screen title: 'Search For Charge Number Information'), which shows
   each rate range's store, hours indicator, effective dates and hourly booking rate.

The module never writes data: there are no create, update or delete operations, no printed
reports and no general-ledger posting. It depends on a shared school-user authority check before
any screen is shown.

## 2. How to Access

| Step | What happens |
|---|---|
| 1 | The user invokes the menu option "Studio Charges Enquiry" (manifest S No 208), which runs entry program SRM509CL. |
| 2 | SRM509CL captures the signed-on 400 user ID and calls the shared authority program SGM580 for user group 'SCH' with minimum access level 1 and program name 'SRM509'. |
| 3 | If the authority check does not return OK, the entry program ends silently -- no screen is shown and no message is produced by SRM509CL itself. |
| 4 | If the check returns OK, the Studio Charges Enquiry screen is displayed. The user may then select a listed charge with code I to open the Charge Details enquiry. |

Screens:

- Studio Charges Enquiry (green-screen title: 'Search For Studio Charge Number') -- charge header list.
- Studio Charges Enquiry -- Charge Details (green-screen title: 'Search For Charge Number Information') -- rate range detail list for one charge.

## 3. User Stories Summary

Full stories with acceptance criteria are in `SRM509-User-Stories.md`. Summary:

| Story | Summary |
|---|---|
| US-01 | As a school administrator I want to see the list of studio booking charges with a status filter, so that I can find current charges. |
| US-02 | As a school administrator I want to start the list at a specific charge number, so that I can jump straight to a known charge. |
| US-03 | As a school administrator I want to view the dated rate ranges of one charge, so that I can check the hourly booking rate that applies today. |
| US-04 | As a school administrator I want the module to be limited to authorised school users, so that charge data is only visible to approved staff. |
| US-05 | As a downstream system operator I want a selected charge number returned when I use select code X, so that a caller program could consume it. (Currently unused by the entry program.) |

## 4. Business Rules

Rules are numbered BR-###. Each rule states the plain-English rule and its Pass/Fail impact.

### BR-001 -- Entry requires school-user authority

The enquiry is reachable only after the shared authority check returns cancel code OK for user
group 'SCH' with minimum access level 1.
- **Pass:** the entry program launches the charge enquiry screen.
- **Fail:** the entry program ends silently; no screen is shown and SRM509CL itself produces no message text (any message would be raised inside the shared authority program).

### BR-002 -- Status selection defaults to Active

On both screens the status selection (Sel All/Active/Inactive rec) defaults to A (Active rec) at startup.
- **Pass:** the first list shows charges qualified as active.
- **Fail:** not applicable -- the default is unconditional.

### BR-003 -- Organisation charges are excluded from the list

Charges whose student-type value is blank are treated as organisation charges and never listed.
- **Pass:** the header appears in the list.
- **Fail:** the header is skipped silently. (A source comment describes organisation charges as
  student type = zero while the code tests blank; whether they are stored as blank or zero is
  unable to determine from source code.)

### BR-004 -- Status selection filters listed charges

When a status A or I is selected, only headers whose charge status equals the selection are listed.
- **Pass:** the header matches the selection and passes the further date test below.
- **Fail:** the header is skipped.

### BR-005 -- Active selection requires a rate range covering today

With status A (Active rec), a header is listed only when at least one of its rate ranges covers the
system date: start date on or before today and end date on or after today. An end date of zero
counts as open-ended, i.e. it never expires.
- **Pass:** the header is listed.
- **Fail:** no rate range covers today, so the header is skipped.

### BR-006 -- Inactive selection requires a rate range NOT covering today

With status I (Inactive rec), a header is listed only when at least one of its rate ranges does NOT
cover the system date.
- **Pass:** the header is listed.
- **Fail:** every rate range covers today, so the header is skipped.

### BR-007 -- Blank status lists every non-organisation charge

With status blank (All), every non-organisation header is listed without any date test.
- **Pass:** the header is listed.
- **Fail:** not applicable beyond the organisation-charge exclusion (BR-003).

### BR-008 -- The list shows charge headers, not rate rows

The list displays charge header information (charge number, student type, group/individual
indicator, usage, department, model/type, description, minimum booking hours, charge status).
The detail (rate range) records are used only to qualify the header under a status selection; they
are never displayed on this screen.
- **Pass:** one row per qualifying header.
- **Fail:** not applicable.

### BR-009 -- Start-at charge number positions and echoes

Entering a Start at Charge Number positions the list at that charge number (the first listed
charge is the first one at or after the entered number). When the entered number exists, its
description is echoed beside the input field.
- **Pass:** the list starts at or after the entered number.
- **Fail:** nothing is validated -- any value is accepted; if the number does not exist no
  description is echoed and the list starts at the beginning of the file position reached.

### BR-010 -- Select code X returns the charge number and ends

Select code X on a listed charge returns that charge number to the calling program and ends the
enquiry. The calling entry program does not use the returned value.
- **Pass:** the charge number is handed back and the session ends.
- **Fail:** not applicable.

### BR-011 -- Select code I opens the detail enquiry

Select code I on a listed charge opens the Charge Details enquiry for that charge, but only when
the row's student-type value is not blank.
- **Pass:** the detail enquiry opens for the charge.
- **Fail:** if the student type is blank, nothing happens (the alternative maintenance branch is
  commented out in the source and does nothing).

### BR-012 -- Returning from details resets the drill context

After the Charge Details enquiry returns, the header screen resets its copy of the charge number
and mode flag and redisplays the header list.
- **Pass:** the user is back on the header list.
- **Fail:** not applicable.

### BR-013 -- The detail enquiry is read-only in enquiry mode

The Charge Details screen is display-only: the selection column and the charge-number input are
protected. A maintenance mode exists in the detail program (editable charge number, checkable
selection) but no staged program can reach it.
- **Pass:** the user can browse, roll pages and exit.
- **Fail:** not applicable -- selection is protected in enquiry mode.

### BR-014 -- Detail filtering uses the end date only

In the detail enquiry, status A hides rate ranges that expired before today; status I hides rate
ranges that are not yet expired (open-ended or ending today or later); blank applies no date
filter. The detail screen does not validate the status selection at all -- any other value simply
disables the filter and lists all rate ranges.
- **Pass:** only qualifying rate ranges are listed.
- **Fail:** no message; a non-A/I/blank value is accepted silently (behavioural gap, see Section 11).

### BR-015 -- Detail rows show the rate range and its charge context

Detail rows display: charge number, student type, group/individual indicator, usage, instrument
department, instrument model code, minimum booking hours, school/store number, hours indicator,
start date and end date, and the hourly booking rate. Dates are shown in day/month/year form;
an open-ended end date displays as zero.
- **Pass:** each row is fully populated.
- **Fail:** not applicable.

### BR-016 -- Open-ended end date is treated consistently

An open-ended rate range (end date zero) displays as a zero end date on the detail screen, while
the header screen treats it as never expiring when testing active status.
- **Pass/Fail:** not a pass/fail rule; recorded so users are not confused by a zero end date
  meaning "still open".

### BR-017 -- Department and model descriptions are shown only when found

The instrument department short name is shown only when the department is found in the department
file; the instrument model/type description is shown only when the model code exists in the
generic table file (table STIMOD). Otherwise the columns are blank.
- **Pass:** the description appears.
- **Fail:** the column stays blank; no message is shown.

### BR-018 -- Paging behaviour differs between the two screens

The detail enquiry pages at 12 rows per page with roll-key paging. The header screen's original
page limiter was commented out in 2011, so its load pass reads the whole charge file in one go and
roll-key paging is effectively inert.
- **Pass:** the detail screen pages normally.
- **Fail:** on the header screen, what happens when more than the subfile capacity of headers
  qualifies is unable to determine from source code.

### BR-019 -- On-screen function instructions

The screens instruct users: "Cmd 01 = End", "I-Enquiry Details", "Roll Keys to Page",
"X - Select Code" (header screen) and "X - Select rec" (detail screen).
- **Pass/Fail:** display text only; no processing impact.
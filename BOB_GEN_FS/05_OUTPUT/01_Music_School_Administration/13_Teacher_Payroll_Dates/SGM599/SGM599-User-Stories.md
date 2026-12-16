# Teacher Payroll/Royalty Dates Maintenance
## User Stories

**Module:** Teacher Payroll/Royalty Processing Dates Maintenance
**Primary Program:** SGM599CL / SGM599
**CSV S No:** 13
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access | US-001 |
| EP-02 | Record Creation | US-002 |
| EP-03 | Record Maintenance | US-003, US-004 |
| EP-04 | Reporting | US-005 |

---

## EP-01: Access

### US-001: Authenticate Before Access

**As a** school payroll administrator,
**I want** the system to verify my school user access before showing any screen,
**So that** only authorised users can configure teacher processing dates.

**Given** I have school user access level 1 or higher,
**When** I open the Teacher Payroll/Royalty Dates screen,
**Then** Screen 1 is displayed with the current date and the month entry field.

**Screen:** (green-screen title: 'SGM599-1', DDS record format: SCRN1)

---

## EP-02: Record Creation

### US-002: Add a New Monthly Processing Date Record

**As a** school payroll administrator,
**I want** to define the teacher payroll and royalty processing days for a future month,
**So that** the teacher adjustment system knows when to run.

**Given** I enter a future year-month (YYYYMM) and press Cmd 09 (Add),
**When** no record exists for that month,
**Then** Screen 2 opens with blank day fields for me to enter.

**Given** I enter the teacher payroll day and royalty processing day on Screen 2 and press Cmd 07,
**When** both day values result in valid calendar dates,
**Then** the system saves the new record and returns to Screen 1.

**Given** I enter a year-month that already has a record,
**When** I press Cmd 09,
**Then** the system shows 'Payroll/Royalty Processing rec exist, <ADD> not allowed !'

**Given** I enter a year-month that is in the past or current month,
**When** I press Cmd 09,
**Then** the system shows 'Payroll/Royalty Date not allowed for Past Date !'

**Screen:** (green-screen title: 'SGM599-2', DDS record format: SCRN2)

---

## EP-03: Record Maintenance

### US-003: Update Processing Days for a Future Month

**As a** school payroll administrator,
**I want** to change the processing day values for a month that has not yet been processed,
**So that** scheduling adjustments can be made in advance.

**Given** I select an existing month record and open Screen 2,
**When** no teacher adjustment records exist for that month and the dates are still in the future,
**Then** the day fields are editable and I can change them.

**Given** I modify the day values and press Cmd 07,
**When** the new day values result in valid calendar dates,
**Then** the system saves the updated record.

**Given** Teacher payroll adjustment records already exist for the month,
**When** I open Screen 2,
**Then** the day fields are shown as read-only and cannot be changed.

**Screen:** (green-screen title: 'SGM599-2', DDS record format: SCRN2)

---

### US-004: Delete a Processing Date Record

**As a** school payroll administrator,
**I want** to remove a monthly processing date record that is no longer needed,
**So that** the system does not process teacher adjustments for that month.

**Given** I am viewing an existing month record on Screen 2 with no adjustment records and future dates,
**When** I press Cmd 24 (Delete),
**Then** the system deletes the record and shows 'Record <Deleted> successful ........'

**Given** Teacher adjustment records exist for the month,
**When** I open Screen 2,
**Then** Cmd 24 is not available and the record cannot be deleted.

**Screen:** (green-screen title: 'SGM599-2', DDS record format: SCRN2)

---

## EP-04: Reporting

### US-005: Print a Listing of Processing Dates

**As a** school payroll administrator,
**I want** to print a report of all teacher payroll and royalty processing dates,
**So that** I can review or share the schedule with the payroll team.

**Given** I press Cmd 05 (Print List) from Screen 1,
**When** Screen 3 opens,
**Then** I can enter a 4-digit year to restrict the report, or leave it blank for all records.

**Given** I press Cmd 07 (Accept Print) on Screen 3,
**When** the year is valid (or blank),
**Then** the system submits the print job and shows 'Teacher Payroll/Royalty Processing Dates Printing Completed!'

**Screen:** (green-screen title: 'SGM599-3', DDS record format: SCRN3)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM580 (School User Authentication) | Available |
| SGM585 (Date Search Popup) | Available |
| SGM502 (Print Report) | Available |
| DAT508 (Current Date) | Available (CTLSRC) |
| DAT507 (Date Format Conversion) | Available (CTLSRC) |
| DAT506 (Year Range Validation) | Available (CTLSRC) |

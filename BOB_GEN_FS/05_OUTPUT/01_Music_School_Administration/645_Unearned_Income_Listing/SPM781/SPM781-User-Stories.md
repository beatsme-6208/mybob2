# Unearned Income Listing -- User Stories

Module S645 | Program SPM781 with controller SPM781CL | v2 Business View

Persona: an authorised Yamaha Music School administration user who runs the Unearned Income Listing reports (for example, a sales team member, school head, or central staff with school access).

---

## US-01 Select the school scope of the report

As a report user, I want to limit the Unearned Income Listing to a single school, so that I can review unearned income for that school only.

Acceptance criteria:
- I can type a 3-digit school number on the selection screen.
- When the school exists, its name is displayed next to the number.
- If the school number does not exist, I see "School selected does not exist." and the school field is highlighted.
- If I am not authorised for the school, I see "You are not authorised to access this school." and the school field is highlighted.
- On acceptance, only that school is included in the report run.

## US-02 Report on all schools

As a report user, I want to leave the school field blank, so that the report covers all schools without typing anything.

Acceptance criteria:
- The screen shows the hint "(Blank = all authorised schools)" when no school is entered.
- I can press Accept Selections with the school field blank.
- The batch run covers all schools.

## US-03 Select several schools at once

As a report user, I want to pick several schools with a multi-school selection screen, so that one report run covers a set of schools (for example, the schools in my chain).

Acceptance criteria:
- Pressing the Multi School command (Cmd 02) opens the school selection screen.
- The selection screen lists the schools available to me; schools I may not access are not listed.
- I mark the schools I want and accept on that screen; any number of schools can be marked.
- Back on the selection screen, the school area shows "Multi-selected" and the school number field is protected against further typing.
- If I cancel out of the multi-school screen or mark no school, the single-school/blank behaviour continues.
- On acceptance, the schools I marked are the ones included in the report run.

## US-04 Choose the report date as at

As a report user, I want to set the report date "as at" (defaulting to today), so that the report reflects unearned income at a specific date.

Acceptance criteria:
- The date field is pre-filled with the current system date in DD/MM/YYYY format.
- If I clear the date, I see "Report date as at must not be blank !" and the date field is highlighted.
- If I enter a date that is not a real calendar date (for example a 31st February), I see the invalid-date message and the date field is highlighted.
- If I enter a date outside the allowed year range, I see the year-range message from the shared date utility and the date field is highlighted.
- The accepted date (YYYYMMDD) is what the report is based on.

## US-05 Choose which report(s) to run

As a report user, I want to select one or both of the two report types, so that I get the detail I need without running extra reports.

Acceptance criteria:
- Report 1 is "Details By School, Invoice#, Item Month" and Report 2 is "Summary By School, Item Month".
- I mark a report by typing 'X' at its position.
- If I accept with no report marked, I see "At least one report must be selected." and both report lines are highlighted.
- I may run either report alone or both in one submission.

## US-06 Run the report immediately

As a report user, I want to submit the report to run right away, so that it is produced without scheduling.

Acceptance criteria:
- If I leave Run at Date and Run at Time blank and accept, a batch job named UI_RPT is submitted immediately to the standard report job queue (the queue is determined by menu option 8228).
- After submission I receive the job-queue confirmation message for job UI_Rpt.

## US-07 Schedule the report for later

As a report user, I want to set a future run at date and time, so that the report runs automatically when I want it.

Acceptance criteria:
- I enter the run at date (DD/MM/YYYY) and run at time (HH:MM:SS).
- If I enter a time but no date, I see "Invalid Run at Date entered."
- If the date is not a real calendar date, I see "Invalid Run at Date entered."
- If the date is before the current date, I see "Run at Date cannot be before Current Date."
- If the date is entered but the time is left blank, I see "Run at Time can only be 0 if the Run at Date is blank."
- If the time is out of range (for example 25:00:00 or seconds above 59), I see "Invalid Run at Time entered."
- If the date is today and the time is already in the past, I see "Invalid Run at Time entered."
- On acceptance, the job is submitted scheduled for the entered date and time.

## US-08 Cancel without running anything

As a report user, I want to leave the screen without submitting, so that no report job is created.

Acceptance criteria:
- Pressing Return (Cmd 01) ends the program with a cancel result.
- No batch job is submitted.
- The private temporary work file member created for my session is removed.

## US-09 Be restricted to schools I am authorised for

As a system administrator, I want school access to be enforced per user (explicit authorizations or chain authority via the sales team/staff file), so that users only ever report on schools they are allowed to see.

Acceptance criteria:
- Entering a school the user is not authorised for is rejected with "You are not authorised to access this school."
- The multi-school selector only lists schools the user may access.
- Authorization follows the shared school-authorization rules (explicit user/school record, or chain-type sales team/staff entry with the school flagged accessible).
- Note: this module's controller performs no separate minimum-level authorization call; enforcement relies on the per-school checks above.

## US-10 Keep each user's selection private

As a system administrator, I want each user's school selection stored in a private work file member, so that two users running the report at the same time do not overwrite each other's selections.

Acceptance criteria:
- A unique work file member is created for the session before the screen is shown.
- The member name travels with the submitted job, so the batch run reads exactly the selections made at acceptance.
- On cancel or completion, the override is cleared; on cancel, the member is deleted.

# SPM209 -- GIRO Refund Submitted Batch Enquiry -- Business Rules Wiki

**Project:** Yamaha Music (Asia) -- AS/400 School Administration System
**Module:** S No 201 -- GIRO Refund Submitted Batch Enquiry
**Called program:** SPM209 (OPM RPG, fixed-format; display file SPM209FM)
**Document view:** Business View v2 -- plain English business rules; no program internals
**Companion documents:** SPM209-User-Stories.md, SPM209-ERD.md, SPM209_Complete_Functional_Specification.md

---

## 1. System Overview

The GIRO Refund Submitted Batch Enquiry (menu option S No 201) lets finance and
administrative staff review the batches of GIRO refund payments that have been
submitted to the bank. A "GIRO refund submitted batch" is a group of customer
refund requests that were packaged together and sent for bank processing. Each
batch carries its batch number, the range of customer reference numbers covered
by the batch, a count of customers, the total refund value, a batch status code,
and two batch dates.

The enquiry is interactive and enquiry-only: it lists submitted batches on a
green screen (menu name: GIRO Refund Submitted Batch Enquiry; green-screen
title: 'GIRO Refund Submitted Batch Enquiry'), optionally filtered by batch
status, and allows the operator to open a full header view or a detail view for
any listed batch. It never changes any data.

Key capabilities:

- List GIRO refund submitted batches, newest first, starting from a given batch
  number, at most 14 batches per page, with roll keys to page through results.
- Filter the list by a valid batch status code, either typed directly or chosen
  from an interactive list of valid statuses.
- Drill into the header view of a selected batch, or the detail view of a
  selected batch, for closer inspection.
- See the batch date, customer reference range, count, total refund value and
  status for each listed batch, with the screen date and time shown for
  reference.

## 2. How to Access

| Item | Value |
|---|---|
| Menu | S No 201 -- GIRO Refund Submitted Batch Enquiry |
| Called program | SPM209 |
| Screen | GIRO Refund Submitted Batch Enquiry (green-screen title: 'GIRO Refund Submitted Batch Enquiry') |
| Access mode | Interactive green-screen enquiry |
| Exit | Command 01 (Return) |

From the main menu, select option 201 (GIRO Refund Submitted Batch Enquiry).
The enquiry screen appears. Enter a start-from GIRO refund batch number, and
optionally a batch status (or type '?' to choose a status from a list), then
press Enter to list the batches.

## 3. User Stories Summary

Full stories are in SPM209-User-Stories.md. In summary:

1. As finance staff, I want to list GIRO refund submitted batches from a chosen
   starting batch number so that I can review what has been sent to the bank.
2. As finance staff, I want to narrow the list to a specific batch status so
   that I can check only the batches in a given state.
3. As finance staff, I want to open the header view of a batch so that I can
   see its full header information.
4. As finance staff, I want to open the detail view of a batch so that I can
   inspect the individual items inside the batch.
5. As a supervisor, I want this enquiry to be read-only so that reviewing
   submitted batches cannot change any financial records.

<!-- CONTINUES -->
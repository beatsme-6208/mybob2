# Teacher Teaching Report
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Teaching Report (STC598CL / STC598)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System Control | MENUCTL | Record 1 (unique) | Read-only screen header: centered header text and screen name shown on the request screen |
| Report Request (transient) | -- (no physical file) | -- | The user's selection (report year/month, run date, run time) carried as program parameters from STC598 to STC598CL and on to the batch program STC600JQ |

This module does not create, update, or delete any physical file records. The interactive part
is validation-only; the report selection travels as call parameters.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
        string SystemName
        string ShortName
    }
    REPORT_REQUEST {
        numeric ReportYearMonth
        date RunDate
        time RunTime
        string SelectionStatus
    }
    SYSTEM_CONTROL ||--|| REPORT_REQUEST : "provides screen header for"
```

## 3. Entity Definitions

### 3.1 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40A | System name (left-aligned header) |
| CTLCTR | 40A | System name centered -- displayed on row 1 of the screen |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name -- displayed on row 22 of the screen |
| CTLUS1 - CTLUS5 | 10A each | Fast-path user 01-05 assignments (not used by this module) |

The module reads the single control record once at program start and displays the centered
header text and the screen name. No writes are made. (Field list per the staged MENUCTL
definition; fields other than CTLCTR and CTLSCR are not referenced by STC598.)

### 3.2 Report Request (transient)

Not a physical file. Business attributes carried through the module:

| Attribute | Format | Business meaning |
|---|---|---|
| ReportYearMonth | 6-digit numeric (YYYYMM) | Month for which the teacher teaching report is produced |
| RunDate | 8-digit numeric (DDMMYYYY) | Optional scheduled run date; zero means run immediately |
| RunTime | 6-digit numeric (HHMMSS) | Optional scheduled run time; zero with a zero date means run immediately |
| SelectionStatus | 8-character code | CANCEL or ACCEPT, returned by the screen to the controller |

On ACCEPT, the controller converts the report year/month to a 6-character value and passes it
as the sole parameter to the batch print program STC600JQ.

## 4. Relationship Descriptions

- SYSTEM_CONTROL --provides screen header for--> REPORT_REQUEST: the request screen presents
  the user's selection under the standard centered header and screen name taken from the
  system control record. This is a display-time reference, not a data link.

No other relationships exist: no business master or transaction file is involved in the
interactive part of this module. The batch program (STC600JQ) reads the teaching data files it
needs, but its source is not staged, so its data relationships are "Unable to determine from
source code."

## 5. Key Design Notes

- **Request-only module.** STC598 is a pure parameter-capture program: one read of the system
  control record, no work files, no record locks, no updates. All persistence happens inside
  the batch job, which is out of scope of the staged sources.
- **Multi-member work files are not used here.** Unlike sibling report-request modules
  (e.g. STC671, STC619), this module passes a single month value, so no temporary work-file
  member (MBRGET/ADDMBR/ZAPMBR) is needed.
- **Job routing.** The destination job queue is data-driven (system option 9322 looked up via
  MENU16), so report load balancing is an administration concern, not a code change.

## 6. Known Gaps and Migration Notes

- STC600JQ (batch print program) has no staged source. The teaching data entities it reads,
  the report layout, and any per-user data restriction inside it cannot be documented.
- The report request is passed as a positional call parameter chain (STC598 -> STC598CL ->
  SBMJOB -> STC600JQ). A modern design would pass a named parameter structure or a message.
- MENUCTL is a single-record control file shared by all screens; if the system is
  modernised, this becomes configuration data (screen titles).

## Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in Section 2 of this document) |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation from staged sources (STC598CL.CLP, STC598.RPG, STC598FM.DSPF, MENUCTL.pf) |

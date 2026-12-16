# SGM578 -- On Demand Course Unit Enquiry -- ERD

**Module:** S36 | **Primary Program:** SGM578CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitMaster ||--o{ OnDemandEventRecord : "has on-demand entries"
    CourseUnitAlphaView }o--|| CourseUnitMaster : "indexed view of"

    CourseUnitMaster {
        int     UnitNumber
        string  UnitShortName
        string  UnitDescription
    }

    CourseUnitAlphaView {
        string  UnitShortName
        int     UnitNumber
        string  UnitDescription
    }

    OnDemandEventRecord {
        int     UnitNumber
        int     EventNumber
        int     ValidPeriodMonths
        int     EventPricePerMonth
        int     NumberOfLessons
        decimal LessonDurationHours
    }
```

---

## Relationship Notes

| Relationship | Type | Notes |
|---|---|---|
| CourseUnitMaster to OnDemandEventRecord | One-to-Many | One course unit may have multiple on-demand event configurations |
| CourseUnitAlphaView to CourseUnitMaster | View-to-Base | Logical file sorted by short name used for search positioning |

---

## Database Design Findings

1. **Enquiry-only module -- no writes** -- SGM578 opens both files as input-only.
   No insert, update, or delete operations occur. This is a safe read-only design.

2. **No detail view** -- The on-demand enquiry shows only the subfile list. There is
   no drill-down to a detail screen. All available fields are shown on the list row
   directly.

3. **Effective date not shown** -- The on-demand event records include a fee start date
   (SCFSDT is in the DSPF subfile row) but no fee end date or expiry is displayed.
   This may cause confusion if outdated on-demand configurations remain in the table.

4. **Course units with no on-demand records produce no rows** -- The load logic reads
   SGMCUE (on-demand events) keyed by unit number; units with no events are silently
   skipped. Users cannot distinguish between "no on-demand events" and "not yet loaded."

5. **September 2013 change removed mandatory course unit filter** -- The blank search
   constraint was removed (TAYLH). The list now loads from the beginning of the alpha
   view if no course unit is specified. This could produce a large result set for
   systems with many on-demand units.

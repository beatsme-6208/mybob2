# Void Licencee Exam Schedule

## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S689 | Version 2.0 (Business View) | December 2026
Programs: SXM631CL (controller) / SXM631 (panel) / SXM631FM (display file)

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

Void Licencee Exam Schedule reads one core aggregate -- an **exam schedule
batch** (header SXMSDH + its detail lines SXMSDD) -- plus the masters that
explain it, and writes void status into that aggregate and, by design, into
the application and session entities attached to it.

| Group | Entities |
|---|---|
| Core aggregate (written by void) | SXMSDH (batch header), SXMSDD (batch details) |
| Release targets (intended writes) | SXMEAP (exam application), SXMESJ (exam sessions) |
| Exam masters | SGMEXM (exam master), SXMECA (fundamental exam master) |
| People masters | SCHUSR (school user), SXMENR (examiner reference), SXMTCH (trainer), STCMST (teacher) |
| Text / caption | TBLFLD (code descriptions), MENUCTL (screen captions) |
| Authorization (via SGM580) | MENUPRF (profile), SCHUAL (user access level), SCHPAL (program access level) |
| Helper programs (not entities) | SXM558 (batch search), SXM542 (display only, not staged) |

## 2. ERD Diagram

### Figure 4 -- Entity Relationship Diagram

```mermaid
erDiagram
    SXMSDH ||--o{ SXMSDD : "one batch has many detail lines"
    SXMEAP ||--o{ SXMSDD : "one application has many detail lines"
    SXMEAP ||--o{ SXMESJ : "one application appears in many sessions"
    SGMEXM ||--o{ SXMSDH : "exam code of the batch"
    SFCMST ||--o{ SXMSDH : "centre of the batch"
    SXMECA ||--o{ SXMSDH : "fundamental exam existence gate"
    SCHUSR ||--o{ SXMSDH : "creator and updater user"
    SXMENR ||--o{ SXMSDH : "up to three examiner references"
    SXMTCH ||--o| SXMENR : "trainer name when examiner type is 0"
    STCMST ||--o| SXMENR : "teacher name for other examiner types"
    TBLFLD ||--o| SXMSDH : "status letter description"
    MENUPRF ||--o| SCHUAL : "profile to access levels"
    SCHUSR ||--o| SCHUAL : "school user to access levels"
    SCHPAL ||--o| MENUPRF : "program access level per profile"

    SXMSDH {
        SXSBCH "batch number, key"
        SXSSTS "status, S scheduled, V void"
        SXSSTR "centre number"
        SXSDTE "schedule date, YMD"
        SXEXMN "exam number"
        SXEASF "flag, N value gates the fundamental check"
        SXHCID "created by user"
        SXHUID "updated by user"
        SXHUDT "updated date, YMD"
        SXHUTI "updated time"
    }
    SXMSDD {
        SXSBCH "batch number, key part 1"
        SXDSTS "status, C completed, V void"
        "SXDAP#" "application number, key part 2"
        SXDUDT "updated date, YMD"
        SXDUID "updated by user"
    }
    SXMEAP {
        "SXDAP#" "application number, key"
        SXESTS "status, A active, S and other values"
        SXEUDT "updated date, YMD"
        SXEUID "updated by user"
    }
    SXMESJ {
        "SXDAP#" "application number, key part"
        "SXSBT#" "session batch reference"
        "SXSTD#" "session start batch reference"
        SXSSDT "session start date, zeroed on cleanup"
        SXSSSD "session scheduled date, zeroed on cleanup"
        SXSSED "session end date, zeroed on cleanup"
    }
    SGMEXM {
        SXNUM "exam number, key"
        SXMSNM "exam code, displayed"
        SXMNAM "exam description, displayed"
    }
    SFCMST {
        FID "centre number, key"
        SFFRDS "centre name, displayed"
    }
    SXMECA {
        EXNUM "exam number, key"
    }
    SCHUSR {
        USRNO "user number, key"
        SCHNAM "user name, displayed"
    }
    SXMENR {
        ENO "examiner number, key"
        SXRTNU "examiner number, displayed"
        SXETTY "examiner type, 0 means trainer"
    }
    SXMTCH {
        TCHNO "trainer number, key"
        SXFNAM "first name part"
        SXLNAM "last name part"
        SXONAM "other name part"
    }
    STCMST {
        TCHNO "teacher number, key"
        STFNAM "first name part"
        STLNAM "last name part"
        STONAM "other name part"
    }
    TBLFLD {
        FLD1 "code type, SXSSTS for status"
        FLD2 "code value"
        TBLDSC "description, displayed"
    }
    MENUCTL {
        CTLCTR "centre caption, row 1"
        CTLSCR "screen caption, row 2"
    }
```

Notes on the diagram: the attribute lists show only the fields this module
touches; full record layouts are "Unable to determine from source code" for
the unstaged files. The MENUCTL self-loop marks it as a caption source used
once per pass, not a data relationship.

## 3. Entity Definitions

### 3.1 EXAM_SCHEDULE_BATCH (SXMSDH) -- written

Header of an examination schedule batch. Key: batch number (SXSBCH). The void
sets status SXSSTS to 'V' and stamps SXHUID / SXHUDT / SXHUTI. Fields read for
display: centre (SXSSTR), date (SXSDTE), exam number (SXEXMN), status
(SXSSTS), the flag SXEASF, the three time pairs (SXSSTI/SXSETI,
SXEB1S/SXEB1E, SXELCS/SXELCE, SXEB2S/SXEB2E), examiners (SXEEM1..3), creator
(SXHCID, SXHCDT, SXHCTI), updater (SXHUID, SXHUDT, SXHUTI).

### 3.2 EXAM_SCHEDULE_DETAIL (SXMSDD) -- written

One exam line within a batch. Key: batch number (plus a line discriminator).
The void scans all lines of the batch for status 'C' (completed -- blocks the
void) and then sets every line whose status is not already 'V' to 'V' with
audit SXDUID / SXDUDT / SXDUTI. Each line carries the application number
SXDAP# used for the (defective-branch) application/session cleanup.

### 3.3 EXAM_APPLICATION (SXMEAP) -- update intended, restricted

The application under which the schedule was entered. The coded intent is to
reset status SXESTS to 'A' (active) with audit on void. As coded, this update
is issued only in the application-chain-miss branch (see 5, note 1).

### 3.4 EXAM_SESSION (SXMESJ) -- update intended, restricted

Session records that reference an application. Intended cleanup on void:
zero SXSSDT / SXSSSD / SXSSED, stamp audit; when the session's batch reference
(SXSBT#) equals the voided batch, also clear SXSBT# and SXSTD#. Coded in the
same chain-miss branch as 3.3.

### 3.5 EXAM_MASTER (SGMEXM)

Keyed exam master; supplies the displayed exam code (SXMSNM) and description
(SXMNAM) by the batch's exam number. A miss leaves both blank.

### 3.6 FUNDAMENTAL_EXAM_MASTER (SXMECA)

Used only for an existence check by exam number (the ERR,06 gate). Its
relationship to the SXEASF flag on SXMSDH is "Unable to determine from source
code."

### 3.7 CENTRE_MASTER (SFCMST)

Centre/franchise master; supplies the centre name (SFFRDS) by the batch's
centre number (SXSSTR). A miss leaves the name blank.

### 3.8 SCHOOL_USER (SCHUSR)

School user master. Supplies creator/updater names (SCHNAM) by user number;
also the profile basis of SGM580 (its own staged copy lists SCHNAM/SCHPAS).
A miss leaves the name blank.

### 3.9 EXAMINER_REFERENCE (SXMENR)

Maps the stored examiner number (SXEEM1..3) to a display number (SXRTNU) and
type (SXETTY). Type '0' selects the trainer master for the name, any other
value the teacher master. A miss shows zero/blank.

### 3.10 TRAINER (SXMTCH) and TEACHER (STCMST)

Name sources for examiners: first/middle/last parts (SXFNAM/SXLNAM/SXONAM and
STFNAM/STLNAM/STONAM) concatenated by SST508 into the 40-char displayed name.

### 3.11 CODE_DESCRIPTION (TBLFLD)

Two-field-keyed description table; queried with FLD1 = 'SXSSTS' and FLD2 = the
status letter to produce the status description shown beside the red status
letter.

### 3.12 MENU_CONTROL (MENUCTL)

Caption file; row 1 supplies the centre caption (CTLCTR) and row 2 the screen
name (CTLSCR), referenced by the display file via REFFLD.

### 3.13 Authorization entities (via SGM580)

MENUPRF (profile to internal user number), SCHUAL (user access levels; the
level of the row with the default flag is compared), SCHPAL (per-program
access level for 'SXM631'; a missing row falls back to the minimum level 1).
These are staged and documented with SGM580; they gate entry only, never the
void path itself (the in-program SCHUAL re-check is commented out).

## 4. Relationship Descriptions

| From | To | Type | How used here |
|---|---|---|---|
| SXMSDH | SXMSDD | 1 to many | SETLL by batch, sequential scan (completed test; void loop) |
| SXMEAP | SXMSDD | 1 to many | detail lines reference the application by SXDAP# |
| SXMEAP | SXMESJ | 1 to many | SETLL by application, READE loop in the session cleanup |
| SGMEXM | SXMSDH | 1 to many | CHAIN by exam number for display |
| SFCMST | SXMSDH | 1 to many | CHAIN by centre number for display |
| SXMECA | SXMSDH | 1 to many (check) | CHAIN by exam number; miss + flag 'N' blocks the void |
| SCHUSR | SXMSDH | 1 to many | CHAIN by creator and updater user numbers |
| SXMENR | SXMSDH | 1 to many (x3) | CHAIN per examiner position |
| SXMTCH | SXMENR | 1 to 1 | name source when examiner type '0' |
| STCMST | SXMENR | 1 to 1 | name source for other examiner types |
| TBLFLD | SXMSDH | many to 1 | CHAIN (type, value) for the status description |
| MENUCTL | panel | 1 to 1 | CHAIN record 1 at start-up |
| MENUPRF/SCHUSR/SCHUAL/SCHPAL | entry | gate | inside SGM580, before the panel runs |

## 5. Key Design Notes

1. **The write set is status-only.** No entity is ever deleted; the void
   toggles letters ('S' to 'V', detail status to 'V', intended 'A' reset) and
   zeroes session date fields. This makes the module reversible in principle
   but not in practice: there is no un-void path in this system, and a
   half-voided batch (some details 'V', header still 'S') is stuck, because
   the completed/voided refusal (BR-10/US-07) then blocks any further action.
2. **The application/session link is the weak point.** The cleanup of SXMEAP
   and SXMESJ is coded in the chain-**miss** branch of the application
   lookup, and the SXMEAP update in that branch acts on a buffer not
   populated from the file. Both the intent (release on void) and the defect
   (wrong branch) are evident from the source; the runtime effect of the
   miss-branch update is "Unable to determine from source code."
3. **The key fan-out is batch number.** SXMSDD is accessed exclusively by
   SETLL on the batch number; there is no other access path in this module,
   which keeps the void loop simple but means every action on a batch reads
   all its lines.
4. **People lookups are display-only and silent.** SCHUSR, SXMENR, SXMTCH,
   STCMST, TBLFLD and SFCMST misses never raise errors; the panel degrades to
   blanks. The examiner-name chain (SXMENR to SXMTCH or STCMST by type '0')
   is the only polymorphic reference in the module.
5. **Authorization entities sit entirely outside the write path.** MENUPRF /
   SCHUSR / SCHUAL / SCHPAL protect entry via SGM580 only; the in-program
   per-keystroke SCHUAL check and the CHUAL file are commented out, so no
   authorization entity participates in the void itself.

## 6. Known Gaps and Migration Notes

- SXMSDH, SXMSDD, SXMEAP, SXMESJ, SXMECA, SGMEXM, SFCMST, SXMENR, SXMTCH are
  **not staged**; all attributes above are inferred from this program's usage
  plus the display file. Real layouts: "Unable to determine from source
  code."
- SXMTCH, SXMENR, SXMESJ, SXMEAP, SXMECA, SXMSDH, SXMSDD, SGMEXM and SFCMST
  may have additional keys/fields used by sibling exam modules; this ERD
  asserts only what SXM631 proves.
- The examiner-2 name defect (EXNER1 written twice) is a presentation defect,
  not a data-model defect: the underlying records are fine.
- For a rebuild: model the void as one unit of work over (SXMSDD rows +
  SXMEAP + SXMESJ rows + SXMSDH), move the application/session cleanup onto
  the chain-found path, and add an explicit status-domain table for SXSSTS /
  SXDSTS / SXESTS whose current values are only partially evidenced here
  ('S', 'V', 'C', 'A' observed).

## 7. Diagram File Index

| Figure | Content | Source |
|---|---|---|
| Figure 4 -- ERD | section 2 of this file | mermaid fenced block (not rendered this pass) |

The Complete Functional Specification embeds this document in section 9A and
repeats the diagram reference in its section 12 (Database Analysis).

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 (Business View) | 2026-12-20 | Generated for S689 from staged sources (SXM631CL_Void_Licencee_Exam_Schedule); ASCII only, mermaid fenced block, unstaged files documented as inference-only. |

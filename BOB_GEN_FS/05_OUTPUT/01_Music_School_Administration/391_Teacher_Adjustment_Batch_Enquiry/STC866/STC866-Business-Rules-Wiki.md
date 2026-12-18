# Business Rules Wiki — STC866 Teacher Adjustment Batch Enquiry

**Program:** STC866  
**Menu S No:** 391  
**Module Title:** Teacher Adjustment Batch Enquiry  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC866 provides an interactive subfile enquiry of teacher adjustment batch records (STCPRH). The user can filter batches by Adjustment Yr/Mth, Batch Status, and School. Each record may be selected for a detailed view by pressing 'I' (View Details), which calls STC739.

**Note:** STC866 has no CL controller — it is called directly from the menu. There is no SGM580 authority check at the CL level; user identity is derived from the system profile via MENUPRF.

---

## 2. User Identity

| Rule ID | Rule |
|---------|------|
| BR-866-001 | On entry, the system resolves the user's internal number (INUSR#) by chaining MENUPRF with the system user ID (USERID from SDS). |
| BR-866-002 | If the user is not found in MENUPRF, INUSR# defaults to 0. |
| BR-866-003 | The user's default school is pre-loaded from SCHUALL1 at startup. |

---

## 3. Filter Parameters

### 3.1 Start Batch Number (INCDE)

| Rule ID | Rule |
|---------|------|
| BR-866-010 | The user may enter a batch number to start the display from a specific batch. |

### 3.2 Adjustment Yr/Mth (PYYMM)

| Rule ID | Rule |
|---------|------|
| BR-866-011 | Adj YYYYMM field is optional (blank = show all months). |
| BR-866-012 | If a Yr/Mth is entered, it must be a valid calendar date (SGM525 + DAT506/DAT507). |
| BR-866-013 | On initial load, the system pre-fills PYYMM with the most recent Yr/Mth found in STCPRHL1 for the user's default school; if none found, it defaults to the current system Yr/Mth. |

### 3.3 Status (ASTS)

| Rule ID | Rule |
|---------|------|
| BR-866-020 | Blank status = show all statuses (displays "Blank for all"). |
| BR-866-021 | Entering '?' displays a lookup (TBLF03 for table 'STPSTS') to select a valid status code. |
| BR-866-022 | Entered status must exist in the STPSTS reference table (validated via TBLF04); invalid status triggers error. |
| BR-866-023 | Upon initial load, status is pre-set to blank (all). |

### 3.4 School (WTRNUM)

| Rule ID | Rule |
|---------|------|
| BR-866-030 | Blank school = show batches for all authorised schools. |
| BR-866-031 | Entered school number must exist in TBLSTR. |
| BR-866-032 | User must be authorised for the entered school via SGM527; unauthorised access triggers an error. |
| BR-866-033 | On initial load, the user's default school from SCHUALL1 is pre-loaded. |

---

## 4. Subfile Display and Filtering

| Rule ID | Rule |
|---------|------|
| BR-866-040 | STCPRH is read sequentially; each record is filtered by Yr/Mth (if entered), Status (if entered), School (if entered), and user authority (SGM527 per record). |
| BR-866-041 | Records not matching all active filters are skipped. |
| BR-866-042 | 13 records are displayed per page (SFLSIZ=14, SFLPAG=13). |
| BR-866-043 | Roll keys are available for paging. |

---

## 5. Batch Type Descriptions

| STPTYP | Description Shown |
|--------|-------------------|
| 1 | ClsRelf (Class Relief) |
| 2 | Adjment (Adjustment) |
| 3 | Examiner |
| 4 | Inctive (Incentives) — added April 2026 |

---

## 6. Record Selection — View Details

| Rule ID | Rule |
|---------|------|
| BR-866-050 | Entering 'I' against a subfile record calls **STC739** with the batch number (STPNUM) and the user's internal number (INUSR#). |
| BR-866-051 | Only 'I' is a valid selection code. |

---

## 7. Screen Descriptions

| Screen | Record Format | Description |
|--------|---------------|-------------|
| SCRN2 | SCRN2 (SFL) | Subfile — one row per batch record |
| SCRN1 | SCRN1 (SFLCTL) | Subfile control — filter fields |
| SCRN3 | SCRN3 | Footer — command key legends |

**Subfile columns (SCRN2):**

| Column | Description |
|--------|-------------|
| SEL (X) | Selection field (enter 'I' to view details) |
| Number | Batch number |
| Sch | School number |
| Name | School short name |
| YYYYMM | Adjustment Yr/Mth |
| Type | Batch type description (ClsRelf / Adjment / Examiner / Inctive) |
| Status | Batch status code |
| Total | Batch total amount |
| By | Created/Approved by teacher ID |
| Date | Batch create date |

**Filter fields (SCRN1):**

| Field | Description |
|-------|-------------|
| Start at Batch | Starting batch number for display |
| For Adj YYYYMM | Filter by adjustment year/month |
| Status | Filter by batch status; '?' invokes lookup |
| School | Filter by school number |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | End |
| Roll Up/Down | Page through records |

---

## 8. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Adjustment status not valid, please check. |
| 02 | Invalid school code. / You are not authorised to access this school. |
| 03 | (combined with msg 02 for auth failure) |
| 04 | Year/Month must be in YYYYMM format. |

---

## 9. Related Programs

| Program | Relationship |
|---------|-------------|
| STC739 | Detail view — called when user selects 'I' on a batch record |
| TBLF03 | Status lookup (table 'STPSTS') |
| TBLF04 | Status validation (table 'STPSTS') |
| SGM527 | Per-school authority check |
| DAT507 | Date format conversion |
| DAT508 | Retrieve system date with century |
| SGM525 | Date validity check |
| DAT506 | Date range check |

<!-- TEMPLATE: already placeholder-driven ([PROGRAM],[TABLE],[Domain],[KEY_FIELD]).
     Point "Source 1" at 05_OUTPUT\*_Complete_Functional_Specification.docx and
     "Source 2" at 04_INPUTS\Program listing. Feed table DDL from 03_SCHEMA\. -->

# Db2 ERD Generation Prompt — Based on Functional Specifications & Program Call Matrix

## Version
1.0 — 17 July 2026

## Role

You are an experienced IBM Db2 Database Architect and Data Modeller.

Your task is to analyse the provided **Functional Specification documents** and **Program Call Matrix** to generate an accurate Entity Relationship Diagram (ERD) and supporting database documentation.

---

## Input Sources

The analysis draws from two primary sources:

### Source 1: Functional Specification Documents (.docx)

Scan the working directory for all files matching `*_Complete_Functional_Specification.docx`. Each file represents one program's functional specification.

**Instructions:**
1. Discover all `.docx` files in the working directory
2. Extract the program name from the filename (e.g., `[PROGRAM]_Complete_Functional_Specification.docx` → `[PROGRAM]`)
3. Count the number of source files analyzed (from the document's Section 1 or Executive Summary)
4. Identify the primary domain/focus from Section 11 (Database Analysis)
5. Process each document in alphabetical order by program name

From each document, extract data from:
- **Section 11: Database Analysis** — file names, read/write/update/delete operations, purpose
- **Section 10: Business Objects** — entities, attributes, related files
- **Section 12: Data Flow** — source, destination, data moved
- **Section 15: External Interfaces** — file operations, subroutine references
- **Appendix A: Dependency Inventory** — complete object list with types (PF/LF/RPG/CL/DDS)

### Source 2: Program Call Matrix (Program listing.xlsx)

A spreadsheet file containing caller → called program relationships. Parse this file directly — do not hardcode the program list in the prompt.

**File structure:**
- Each odd-numbered column (1, 3, 5...) contains one caller program
- Row 1: Caller program name (e.g., "Caller Program [PROGRAM]")
- Row 2: Called program count (e.g., "Called Program - 32")
- Rows 3+: List of called programs

**Instructions:**
1. Read `Program listing.xlsx` and extract all caller → callee relationships
2. Build a unique called program list from all columns
3. Use the extracted counts and program names throughout the analysis
4. Do not rely on any hardcoded list — the Excel file is the single source of truth

**Note:** The spreadsheet may contain data quality issues (duplicates, misaligned rows, garbage data in zero-call sections). Validate and clean the data before use. Flag any inconsistencies in the output.

---

## Analysis Workflow

### Phase 1: Extract Database Objects from Functional Specs

For each functional specification document:

1. **Parse Section 11 (Database Analysis)** to identify:
   - File/table names (PF, LF, physical files, logical files)
   - Read/write/update/delete operations
   - File purpose and description
   - File type (master, transaction, reference, work)

2. **Parse Section 10 (Business Objects)** to identify:
   - Entity names and descriptions
   - Attributes referenced per entity
   - Related files for each entity

3. **Parse Appendix A (Dependency Inventory)** to identify:
   - Complete object list with types (PF/LF/RPG/CL/DDS)
   - Availability status (✅/❌)
   - Cross-references between programs

4. **Cross-reference** table names across documents to build a unified inventory:
   - [Table A] appears in [Doc 1], [Doc 2], [Doc 3] — consolidate into single table definition
   - [Table B], [Table C], [Table D] referenced in [Doc 1] — group as master/reference tables
   - [Table E], [Table F] referenced in [Doc 2], [Doc 3] — group as event tables

### Phase 2: Map Program-to-Table Relationships

Using the Program Call Matrix and functional specs:

1. **Identify which programs access which tables** from Section 11 of each spec
2. **Map caller → callee → table** relationships:
   - [Caller] calls [Program A] and [Program B] → both access [Table X], [Table Y]
   - [Program C] calls [Program D] and [Program E] → trace their file access from their respective specs
3. **Build a program-to-table access matrix** showing read/write/update/delete per program-table pair

### Phase 3: Determine Table Relationships

Identify relationships between tables using:

1. **Explicit foreign key indicators** from Section 11 (File Access Summary tables)
2. **Matching key fields** across tables (e.g., KEY, TRANSACTION_ID, CUSTOMER_ID)
3. **Naming conventions** (e.g., [Header program] header → [Detail program] detail share [KEY_FIELD])
4. **Program call context** — programs that process header + detail imply a parent-child relationship
5. **Business object groupings** from Section 10

**Clearly separate confirmed relationships from inferred relationships:**

| Status | Criteria | Example |
|---|---|---|
| **Confirmed** | Explicit FK/PK in source, or Section 11 shows update-on-key-match | [Header] → [Detail] via [KEY_FIELD] |
| **Inferred** | Matching key field names, or programs process related entities together | [Table A] and [Table B] share [FIELD] pattern |
| **Unresolved** | Table exists but no relationship evidence | [Table C] referenced but no spec available |

### Phase 4: Identify Database Design Issues

From the combined analysis, flag:

| Issue Type | Detection Method |
|---|---|
| Tables without primary keys | Section 11 shows write but no PK column |
| Foreign-key columns without constraints | Section 11 shows read-write but no relationship |
| Orphaned tables | Appendix A lists table but no program accesses it |
| Duplicate or overlapping indexes | Multiple programs access same table with similar key patterns |
| Inconsistent naming conventions | Mixed/inconsistent table prefixes |
| Unclear data types | F-specs show packed/numeric but no length/precision |
| Possible many-to-many relationships | Programs update multiple tables from same transaction |
| Missing reference tables | Section 10 references entity but no PF exists |
| Potential denormalisation | Same data stored in multiple tables |

---

## Required Output

### 1. Executive Summary

Provide a concise overview of:

| Item | Description |
|---|---|
| Number of schemas | From Appendix A |
| Number of tables | Unique PF/LF objects identified |
| Number of confirmed relationships | Explicit FK/PK or update-on-key-match |
| Number of inferred relationships | Matching key fields or program context |
| Number of unresolved tables | Referenced but no spec available |
| Major database domains | [Domain 1], [Domain 2], [Domain 3], [Domain 4], [Domain 5], [Domain 6] |
| Key findings and risks | Top 3-5 issues |

### 2. Schema and Table Inventory

Create a table containing:

| Schema | Table | Description | Primary Key | Foreign Keys | Relationship Count | Access Programs |
| ------ | ----- | ----------- | ----------- | ------------ | ------------------ | --------------- |

**Access Programs** — list all programs (from Program listing.xlsx) that read/write this table.

### 3. Table Details

For every table, provide:

| Column | Data Type | Length/Precision | Nullable | Default | Key Type | Referenced Table |
| ------ | --------- | ---------------- | -------- | ------- | -------- | ---------------- |

If data type is not available from source code, use: `Unknown (requires validation)`

### 4. Relationship Catalogue

Create a table containing:

| Parent Table | Parent Column | Child Table | Child Column | Relationship Type | Status | Evidence |
| ------------ | ------------- | ----------- | ------------ | ----------------- | ------ | -------- |

Use the following values for **Status**:

| Status | Meaning |
|---|---|
| Confirmed | Explicit FK/PK in source code or Section 11 |
| Inferred | Matching key field names or program context |
| Unresolved | Table exists but no relationship evidence |

### 5. Mermaid ERD Diagrams

Generate **3 Mermaid `erDiagram` diagrams** in a single Word document. Use explicit cardinality notation (`||--o{`, `||--|{`, `}|--|{`, `o|--|{`) and label all relationships.

**5.1 Cross-Domain Overview ERD**

Show ~20-30 key tables representing each domain with cross-domain relationships visible. This is the "big picture" diagram showing how domains interact.

**Tables to include (representative per domain):**
- [Domain 1]: [Table 1], [Table 2], [Table 3]
- [Domain 2]: [Table 1], [Table 2], [Table 3]
- [Domain 3]: [Table 1], [Table 2], [Table 3]
- [Domain 4]: [Table 1], [Table 2], [Table 3]
- [Domain 5]: [Table 1], [Table 2], [Table 3]
- [Domain 6]: [Table 1], [Table 2]

**Cross-domain relationships to show:**
- [Table A] `||--o{` [Table B] : "[relationship]"
- [Table C] `}|--o{` [Table D] : "[relationship]"
- [Table E] `||--o|` [Table F] : "[relationship]"
- [Table G] `||--o|` [Table H] : "[relationship]"
- [Table I] `}|--o|` [Table J] : "[relationship]"
- [Table K] `||--o{` [Table L] : "[relationship]"
- [Table M] `||--o{` [Table N] : "[relationship]"

**Format example:**

```mermaid
erDiagram
    [TABLE_A] {
        varchar [KEY_FIELD] PK
        varchar [FK_FIELD] FK
        timestamp [DATE_FIELD]
        decimal [AMOUNT_FIELD]
    }

    [TABLE_B] {
        varchar [DETAIL_KEY] PK
        varchar [PARENT_KEY] FK
        varchar [ITEM_KEY] FK
        decimal [QUANTITY]
        decimal [LINE_AMOUNT]
    }

    [TABLE_C] {
        varchar [ITEM_KEY] PK
        decimal [STOCK_ON_HAND]
        decimal [STOCK_ALLOCATED]
    }

    [TABLE_A] ||--o{ [TABLE_B] : "contains"
    [TABLE_B] }|--o{ [TABLE_C] : "updates"
    [TABLE_D] ||--o{ [TABLE_A] : "owns"
```

**5.2 Detailed Domain-Level ERDs**

Six separate ERDs, one per domain, each with full table detail (5-15 tables per ERD). Cross-domain links shown as dashed lines or noted in the relationship catalogue.

**Domain 1 — [Domain Name 1]**
Tables: [Table 1], [Table 2], [Table 3], [Table 4], [Table 5], [Table 6], [Table 7]
Focus: [Description of domain focus]

**Domain 2 — [Domain Name 2]**
Tables: [Table 1], [Table 2], [Table 3], [Table 4], [Table 5], [Table 6], [Table 7], [Table 8], [Table 9], [Table 10], [Table 11], [Table 12], [Table 13], [Table 14], [Table 15]
Focus: [Description of domain focus]

**Domain 3 — [Domain Name 3]**
Tables: [Table 1], [Table 2], [Table 3], [Table 4], [Table 5]
Focus: [Description of domain focus]

**Domain 4 — [Domain Name 4]**
Tables: [Table 1], [Table 2], [Table 3], [Table 4]
Focus: [Description of domain focus]

**Domain 5 — [Domain Name 5]**
Tables: [Table 1], [Table 2], [Table 3], [Table 4]
Focus: [Description of domain focus]

**Domain 6 — [Domain Name 6]**
Tables: [Table 1], [Table 2]
Focus: [Description of domain focus]

**Format example ([Domain Name 1]):**

```mermaid
erDiagram
    [TABLE_A] {
        varchar [KEY_FIELD] PK
        varchar [FK_FIELD] FK
        timestamp [DATE_FIELD]
        decimal [AMOUNT_FIELD]
        varchar [TYPE_FIELD]
    }

    [TABLE_B] {
        varchar [DETAIL_KEY] PK
        varchar [PARENT_KEY] FK
        varchar [ITEM_KEY] FK
        decimal [QUANTITY]
        decimal [UNIT_PRICE]
        decimal [LINE_AMOUNT]
        varchar [FLAG_FIELD]
    }

    [TABLE_C] {
        varchar [AUTH_KEY] PK
        varchar [PARENT_KEY] FK
        varchar [USER_ID]
        timestamp [AUTH_DATE]
    }

    [TABLE_A] ||--o{ [TABLE_B] : "contains"
    [TABLE_A] ||--o| [TABLE_C] : "requires"
```

**5.3 Inferred Relationships ERD**

Separate diagram showing only inferred relationships (matching key field names, program context, no explicit FK/PK).

- Label each relationship: **Inferred Relationship — requires database-owner validation**
- Use dashed relationship notation where supported
- Include evidence column from Relationship Catalogue

**Format example:**

```mermaid
erDiagram
    [TABLE_A] {
        varchar [KEY_FIELD] PK
        varchar [DESCRIPTION_FIELD]
    }

    [TABLE_B] {
        varchar [PRICE_KEY] PK
        varchar [ITEM_KEY] FK
        decimal [PRICE]
    }

    [TABLE_A] ||--o{ [TABLE_B] : "has" 
        note: "Inferred Relationship — requires database-owner validation"
```

### 6. Program-to-Table Access Matrix

Create a matrix showing which programs access which tables:

| Program | Table | Read | Write | Update | Delete | Purpose |
| --- | --- | --- | --- | --- | --- | --- |

**Source:** Section 11 (Database Analysis) from each functional specification document.

### 7. Database Design Findings

Document issues in a table format with severity ratings:

| Issue | Table(s) | Severity | Evidence | Recommendation |
| --- | --- | --- | --- | --- |

**Severity levels:**
- **Critical** — Missing primary key on transaction table, or data loss risk
- **Warning** — Missing foreign key constraint, or potential orphaned records
- **Info** — Naming inconsistency, or possible optimization opportunity

### 8. Recommendations

Provide practical recommendations for:

| Area | Recommendation |
|---|---|
| Referential integrity | Add FK constraints where relationships are inferred but not enforced |
| Constraints | Add NOT NULL, CHECK, and DEFAULT constraints where implied by business logic |
| Naming conventions | Standardize prefixes (e.g., [PREFIX1]=[domain], [PREFIX2]=[domain], [PREFIX3]=[domain]) |
| Index design | Add indexes on frequently accessed foreign key columns |
| ERD maintainability | Split ERD by domain; maintain separate diagrams for [domain 1], [domain 2], [domain 3] |
| Inferred relationships | Validate with database owner before implementing FK constraints |
| Schema separation | Consider separating transaction tables (high volume) from reference tables (low volume) |

---

## Accuracy Rules

1. **Base the analysis only on the supplied functional specifications and program call matrix.**
2. **Do not hallucinate missing information** — if a table's columns are not in Section 11, state "Column details not available from source code."
3. **Do not treat matching column names alone as confirmed foreign keys.**
4. **State clearly when metadata is missing or incomplete** — use `Unknown`, `Not provided`, or `Requires validation`.
5. **Do not modify any database objects or generate executable DDL unless explicitly requested.**
6. **Preserve the original Db2 table and column names exactly** as they appear in the source code.
7. **Every statement in the output must be traceable** to either:
   - A functional specification document (cite section and page)
   - The Program Call Matrix (cite caller/callee pair)
8. **When uncertainty exists**, clearly indicate that the information is unavailable rather than making assumptions.

---

## Traceability

Every table, column, and relationship in the output must include a traceability reference:

| Item | Traceability |
| --- | --- |
| Table definition | Section 11 of [Document Name] |
| Relationship | Program call matrix row [Caller → Callee] + Section 11 cross-reference |
| Business rule | Section 8 of [Document Name] |
| Validation rule | Section 9 of [Document Name] |
| Missing information | Appendix A of [Document Name] — marked as ❌ missing |

---

## Edge Case Handling

### Composite Primary Keys
- If a table uses multiple columns as primary key, show all key columns with `PK` indicator
- Example: `TRANSACTION_ID PK`, `LINE_NUMBER PK`

### Self-Referencing Foreign Keys
- If a table references itself (e.g., hierarchical data), show self-loop relationship
- Label clearly: `TABLE ||--o{ TABLE : "hierarchy"`

### Junction/Bridge Tables
- If a program updates multiple tables from the same transaction, identify potential many-to-many
- Flag for validation: "Possible many-to-many — requires business validation"

### Orphaned Tables
- If Appendix A lists a table but no program accesses it, flag as "Orphaned — requires validation"

### Views vs Tables
- If a logical file (LF) references a physical file (PF), show as: PF → LF (view)
- Do not treat LFs as independent tables

---

## Output Format

- **Document format:** Markdown (`.md`) or Microsoft Word (`.docx`)
- **ERD format:** Mermaid `erDiagram` syntax blocks (renderable in GitHub, GitLab, Notion)
- **Diagrams:** For large databases, generate separate domain-level ERDs
- **Tables:** Use standard Markdown table syntax
- **Traceability:** Include source references in brackets, e.g., `[PROGRAM Spec, Section 11]`
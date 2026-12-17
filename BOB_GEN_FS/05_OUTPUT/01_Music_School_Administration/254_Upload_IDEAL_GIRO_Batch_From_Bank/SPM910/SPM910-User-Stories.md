# User Stories -- Upload IDEAL GIRO Batch From Bank

**Program:** SPM910 / SPM910CL
**Module:** School Payment Management

---

## US-01: Upload a GIRO Return File From the Bank

**As a** school accounts officer,
**I want to** upload the GIRO IBG return file received from the bank via IDEAL,
**So that** the system is updated with the bank's GIRO processing results.

### Acceptance Criteria
- I can enter the batch number, submission date, and value date on the selection screen.
- After confirming, the system copies the return file from the IFS staging folder into the database.
- The return data is processed automatically after upload.
- A success message is displayed if the upload and processing complete successfully.
- An error message is displayed if the file is not found or the upload fails.

---

## US-02: Upload Multiple Return Files in One Session

**As a** school accounts officer,
**I want to** upload multiple GIRO return files without returning to the main menu each time,
**So that** I can process a batch of return files efficiently.

### Acceptance Criteria
- After each successful upload, the system returns to the selection screen automatically.
- I can upload another file or cancel to exit.

---

## US-03: Archive the Uploaded File After Processing

**As a** school accounts officer,
**I want to** have the uploaded return file automatically backed up after processing,
**So that** a copy of each processed file is retained for audit purposes.

### Acceptance Criteria
- After processing, the original file is copied to the designated backup folder.
- The backup file uses the same date-stamped filename.

---

## US-04: Cancel Without Uploading

**As a** school accounts officer,
**I want to** exit the upload screen without processing,
**So that** I can cancel if the return file is not ready or I entered the wrong date.

### Acceptance Criteria
- Cancelling at the selection screen exits without uploading any data.

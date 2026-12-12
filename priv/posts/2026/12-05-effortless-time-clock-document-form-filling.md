%{
  title: "Effortless Time Clock Update: Import, Fill, and Save Documents in One Clean Swoop",
  tags: ~w(projects product saas elixir pdf),
  description: "How Effortless Time Clock handles browser-side PDF form filling, signature stamping, and per-record AES-256-GCM encryption without server-side Office or PDF binaries.",
  canonical_url: "https://zacharydarland.com/blog/effortless-time-clock-document-form-filling"
}
---

The onboarding paperwork pipeline on [Effortless Time Clock](/projects/effortless-time-clock) ([effortlesstimeclock.com](https://effortlesstimeclock.com)) is now working end-to-end: a manager uploads a PDF, places any missing signature or text boxes on top of it, and new hires fill, sign, and submit a flattened copy straight from the browser.

Getting this to feel smooth without bloating the production Docker image with LibreOffice, Poppler, or headless Chromium turned out to be one of the more interesting pieces of the project.

## Keeping the Server Binary-Free

Everything heavy happens on the client with two vendored ES modules (`PDF.js` for rendering and `pdf-lib` for writing), while the Phoenix server handles validation, uploads, and encryption:

1. **Upload validation:** Uploaded templates are checked by magic bytes (`%PDF-` for PDFs, `PK\x03\x04` for DOCX) and capped at 10 MB. For `.docx` templates, the server unzips `word/document.xml` in memory with Erlang's `:zip.unzip/2` and extracts plain text and `[Placeholder]` tokens without invoking external binaries.
2. **Visual field placement (`PdfFieldPlacer`):** On the manager's screen, `PDF.js` renders each page to `<canvas>` at 1.5x scale with `AnnotationMode.DISABLE` so default static widget boxes don't clash with our UI. We inspect `page.getAnnotations()` to highlight existing AcroForm fields automatically, then let the manager click to place up to 50 extra overlay fields (`signature`, `date`, `text`, or `checkbox`), drag them around, and resize them with Pointer Events.
3. **Percentage coordinates:** Every placed overlay is stored as viewport percentages (`x`, `y`, `w`, `h` from `0` to `100`) and validated server-side in `Template` changesets, so overlays line up cleanly across desktop and tablet widths.

## Dual-Engine Filling and Flattening in the Browser

When an employee opens an assigned document, the `PdfFormFiller` hook fetches the blank PDF (served with `Cache-Control: private, no-store` and `X-Content-Type-Options: nosniff`) and loads the same `ArrayBuffer` into both `PDF.js` and `pdf-lib`.

Native AcroForm inputs and manager-placed overlays are merged into a single reading-order list positioned over each canvas, with CSS container-query sizing (`cqw`) so inputs scale cleanly inside narrow fields. Clicking a signature field opens a modal supporting either a typed cursive signature rendered onto a 640×160 offscreen canvas or a freehand Pointer Events drawing canvas, both exported as PNGs.

Three subtle details mattered most when flattening the finished PDF on submit:

- **Coordinate and rotation math:** HTML overlays start at the top-left in percentages, while PDF user space starts at the bottom-left in points and pages can carry 90°/180°/270° rotation metadata. Converting each overlay back through `viewport.convertToPdfPoint(...)` while honoring `pdfPage.getRotation().angle` keeps stamped text and signatures locked to the exact spot the employee saw.
- **WinAnsi font safety:** `pdf-lib`'s built-in Helvetica font throws if someone types smart quotes, em-dashes, or non-WinAnsi characters. Running every text value through a sanitizer before `drawText` avoids silent submit failures.
- **Bridging async PDF builds into LiveView uploads:** Both PDF hooks use `phx-update="ignore"` so LiveView patches don't wipe rendered canvases. On form submit, the hook intercepts the event, builds `filled-<filename>` via `await doc.save()`, pushes it through LiveView's native `this.upload("filled_file", [file])` (`auto_upload: true`), waits for a hidden `#pdf-upload-ready` sentinel, and lets the form complete.

## Encrypting Filled Paperwork at Rest

Onboarding packets often contain sensitive personal details, so submissions are never stored as raw plaintext binaries. Inside a transaction using `FOR SHARE` on the organization and `FOR UPDATE` on the employee row, both the form JSON payload and the uploaded PDF binary are encrypted with Erlang's `:crypto` module using **HKDF-SHA-256 + AES-256-GCM** envelope encryption.

Each encrypted blob gets a fresh 32-byte salt, a 12-byte IV, and record-specific Additional Authenticated Data (AAD) so ciphertext cannot be swapped across tenants, employees, or fields:

```elixir
aad = "org:#{org_id}:emp:#{emp_id}:tmpl:#{tmpl_id}:field:#{field}"
encrypted_pdf = Appname.Vault.encrypt(pdf_bytes, aad)
```

List views explicitly exclude the binary `file_data` column from `SELECT` queries so multi-megabyte PDFs are only fetched and decrypted when an authorized manager or the owning employee downloads the file.

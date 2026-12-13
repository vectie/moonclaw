///|
pub(all) struct PdfOcrProcess {
  status : Int32
}

///|
#warnings("-unused_async")
pub async fn run_process(
  command : String,
  arguments : Array[String],
  cwd~ : String? = None,
) -> Result[PdfOcrProcess, String] {
  ignore(command)
  ignore(arguments)
  ignore(cwd)
  Err(
    "native PDF extraction refused: no configured ExecutionSandbox route is available",
  )
}

///|
pub async fn extract_text_from_pdf(
  saved_path : String,
  extracted_text_path : String,
  scratch_dir : String,
  run_command : async (String, Array[String], String?) -> Result[
    PdfOcrProcess,
    String,
  ],
) -> (String?, String?) {
  let direct = run_command("pdftotext", [saved_path, extracted_text_path], None)
  match direct {
    Ok(process) if process.status == 0 &&
      (@fsx.exists(extracted_text_path) catch { _ => false }) =>
      return (Some(extracted_text_path), Some("Extracted text with pdftotext"))
    _ => ()
  }

  if (extract_pdf_text_layer(saved_path, extracted_text_path) catch {
      _ => false
    }) {
    return (Some(extracted_text_path), Some("Extracted text with PDFLite"))
  }
  let ppm_dir = scratch_dir + "/ocr-pages"
  @fsx.make_directory(ppm_dir, recursive=true, exists_ok=true) catch {
    _ => ()
  }
  let prefix = ppm_dir + "/page"
  let rasterized = run_command("pdftoppm", ["-png", saved_path, prefix], None)
  match rasterized {
    Ok(process) if process.status == 0 => ()
    _ =>
      return (
        None,
        Some(
          "PDF remained binary: PDFLite found no usable text layer. Install pdftotext or pdftoppm+tesseract to extract text",
        ),
      )
  }

  let pages = (@fsx.list_directory(ppm_dir) catch { _ => [] }).filter(fn(
    entry,
  ) {
    entry.kind is Regular && entry.name.has_suffix(".png")
  })
  if pages.is_empty() {
    return (
      None,
      Some("PDF OCR could not run because pdftoppm produced no page images"),
    )
  }
  let sections : Array[String] = []
  for page in pages {
    let output_base = page.path[:page.path.length() - 4].to_owned()
    let ocr = run_command("tesseract", [page.path, output_base], None)
    match ocr {
      Ok(process) if process.status == 0 => {
        let page_text_path = "\{output_base}.txt"
        let page_text_exists = @fsx.exists(page_text_path) catch { _ => false }
        if page_text_exists {
          let page_text = @fsx.read_file(page_text_path)
          if !page_text.trim().to_owned().is_blank() {
            sections.push("## \{page.name}")
            sections.push("")
            sections.push(page_text.trim_end().to_owned())
            sections.push("")
          }
        }
      }
      _ => ()
    }
  }
  if sections.is_empty() {
    return (
      None,
      Some("PDF OCR could not extract readable text with tesseract"),
    )
  }
  @fsx.write_to_file(extracted_text_path, sections.join("\n")) catch {
    _ => ()
  }
  (
    Some(extracted_text_path),
    Some("Extracted text with OCR (pdftoppm + tesseract)"),
  )
}

///|
/// Read a bounded, unencrypted text layer in-process. Leave scanned pages,
/// malformed documents and unsupported inputs to the existing OCR route.
async fn extract_pdf_text_layer(input : String, output : String) -> Bool {
  guard @fs.kind(input, follow_symlink=false) == Regular else { return false }
  let file = @fs.open(input, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard size > 0L && size <= 32L * 1024L * 1024L else { return false }
  let data = file.read_exactly(size.to_int())
  guard data.has_prefix(b"%PDF-") else { return false }
  let document = @pdflite.pdf_read_document_from_bytes(data)
  guard !document.is_encrypted() else { return false }
  let pages = document.pages_of_pagetree_quick()
  guard pages > 0 && pages <= 500 else { return false }
  let markdown = @markdown.pdf_document_to_markdown(document)
  guard markdown.length() <= 4_000_000 else { return false }
  let lines = []
  let mut next_page = 1
  for line in markdown.split("\n") {
    if line == "# Page \{next_page}" {
      next_page += 1
    } else {
      lines.push(line.to_owned())
    }
  }
  let text = lines.join("\n").trim().to_owned()
  guard text != "" else { return false }
  @fsx.write_to_file(output, text)
  true
}

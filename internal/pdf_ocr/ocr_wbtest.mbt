///|
async test "extract_text_from_pdf reports missing local tools" {
  @fsx.with_temporary_directory("pdf-ocr-missing-tools-XXXXXX", async fn(dir) {
    let saved_path = dir + "/brief.pdf"
    let extracted_path = dir + "/brief.extracted.txt"
    @fsx.write_bytes_to_file(saved_path, @encoding/utf8.encode("pdf")) catch {
      _ => ()
    }
    let (text_path, note) = extract_text_from_pdf(
      saved_path,
      extracted_path,
      dir,
      fn(_command, _args, _cwd) { Err("missing tool") },
    )
    inspect(text_path is None, content="true")
    inspect(
      note.unwrap_or("").contains("Install pdftotext or pdftoppm+tesseract"),
      content="true",
    )
  })
}

///|
async test "default PDF OCR process route fails closed" {
  let result = run_process("pdftotext", ["input.pdf", "output.txt"])
  guard result is Err(message) else {
    fail("expected ExecutionSandbox refusal")
  }
  assert_true(message.contains("ExecutionSandbox"))
}

///|
async test "extract_text_from_pdf uses pdftotext output when available" {
  @fsx.with_temporary_directory("pdf-ocr-pdftotext-XXXXXX", async fn(dir) {
    let saved_path = dir + "/brief.pdf"
    let extracted_path = dir + "/brief.extracted.txt"
    @fsx.write_bytes_to_file(saved_path, @encoding/utf8.encode("pdf")) catch {
      _ => ()
    }
    let (text_path, note) = extract_text_from_pdf(
      saved_path,
      extracted_path,
      dir,
      async fn(command, _args, _cwd) {
        if command == "pdftotext" {
          @fsx.write_to_file(extracted_path, "converted text") catch {
            _ => ()
          }
          Ok({ status: 0, })
        } else {
          Err("unexpected command")
        }
      },
    )
    inspect(text_path.unwrap_or(""), content=extracted_path)
    inspect(note.unwrap_or(""), content="Extracted text with pdftotext")
  })
}

///|
fn pdf_fixture(stream : String) -> Bytes {
  let objects = [
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
    "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    "<< /Length \{stream.length()} >>\nstream\n\{stream}\nendstream",
  ]
  let mut source = "%PDF-1.4\n"
  let mut table = "xref\n0 6\n0000000000 65535 f \n"
  for index, obj in objects {
    let offset = source.length().to_string()
    table += "0".repeat(10 - offset.length()) + offset + " 00000 n \n"
    source += "\{index+1} 0 obj\n\{obj}\nendobj\n"
  }
  @encoding/utf8.encode(
    source +
    table +
    "trailer\n<< /Root 1 0 R /Size 6 >>\nstartxref\n\{source.length()}\n%%EOF\n",
  )
}

///|
async test "PDFLite reads the text layer when pdftotext is unavailable" {
  @fsx.with_temporary_directory("pdf-ocr-layer-XXXXXX", async fn(dir) {
    let input = dir + "/brief.pdf"
    let output = dir + "/brief.extracted.txt"
    @fsx.write_bytes_to_file(
      input,
      pdf_fixture("BT /F1 12 Tf 10 700 Td (Lunar Mobility) Tj ET"),
    )
    let commands = []
    let (path, note) = extract_text_from_pdf(input, output, dir, fn(cmd, _, _) {
      commands.push(cmd)
      Err("unavailable")
    })
    assert_eq(commands, ["pdftotext"])
    assert_eq(path, Some(output))
    assert_eq(note, Some("Extracted text with PDFLite"))
    assert_eq(@fsx.read_file(output), "Lunar Mobility")
  })
}

///|
async test "empty page headers and malformed PDFs fall through to OCR" {
  @fsx.with_temporary_directory("pdf-ocr-blank-XXXXXX", async fn(dir) {
    let input = dir + "/blank.pdf"
    let output = dir + "/blank.txt"
    for data in [pdf_fixture("q Q"), b"%PDF-broken"] {
      @fsx.write_bytes_to_file(input, data)
      let commands = []
      let (path, _) = extract_text_from_pdf(input, output, dir, fn(cmd, _, _) {
        commands.push(cmd)
        Err("unavailable")
      })
      assert_eq(commands, ["pdftotext", "pdftoppm"])
      assert_true(path is None)
      assert_false(@fsx.exists(output))
    }
  })
}

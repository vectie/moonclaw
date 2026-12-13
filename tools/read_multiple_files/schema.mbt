///|
/// Authoritative arguments for read_multiple_files. Each entry requires a
/// path and may supply an inclusive start and exclusive end line.
let schema : @tool.JsonSchema = @tool.JsonSchema::from_json({
  "properties": {
    "files": {
      "items": {
        "properties": {
          "end_line": { "type": "number" },
          "path": { "type": "string" },
          "start_line": { "type": "number" },
        },
        "required": ["path"],
        "type": "object",
      },
      "type": "array",
    },
  },
  "required": ["files"],
  "type": "object",
})

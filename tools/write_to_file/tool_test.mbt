///|
let original =
  #|Line 1
  #|Line 2

///|
async test "write_to_file" (t : @test.Test) {
  @mock.run(t, mock => {
    @fsx.write_to_file(@pathx.join(mock.cwd.path(), "file.txt"), original)
    let args = @write_to_file.json_input(
      path="file.txt",
      content="Line 3",
      separator="\n",
    )
    let tool = @write_to_file.new(mock.cwd.path())
    let result = tool.call(args)
    guard result is Ok(output) else {
      fail("Expected Ok result but got: \{result}")
    }
    json_inspect(mock.json(output), content={ "path": "(mock:cwd)/file.txt" })
    let final_content = @fsx.read_file(@pathx.join(mock.cwd.path(), "file.txt"))
    inspect(
      final_content,
      content=(
        #|Line 1
        #|Line 2
        #|Line 3
      ),
    )
  })
}

///|
async test "write_to_file creates nested parent directories" (t : @test.Test) {
  @mock.run(t, mock => {
    let relative_path = "books/robot/flow/drafts/research.json"
    let args = @write_to_file.json_input(
      path=relative_path,
      content="{\"accepted\":true}",
      separator="\n",
    )
    let tool = @write_to_file.new(mock.cwd.path())
    let result = tool.call(args)
    guard result is Ok(_) else {
      fail("Expected nested write to succeed but got: \{mock.show(result)}")
    }
    inspect(
      @fsx.read_file(@pathx.join(mock.cwd.path(), relative_path)),
      content="{\"accepted\":true}",
    )
  })
}

///|
async test "write_to_file/no-write-permission" (t : @test.Test) {
  @mock.run(t, mock => {
    let file_path = @pathx.join(mock.cwd.path(), "file.txt")
    @fsx.write_to_file(file_path, original)
    // Change file to read-only
    @fs.chmod(file_path, 0o444)
    let args = @write_to_file.json_input(
      path="file.txt",
      content="Line 3",
      separator="\n",
    )
    let tool = @write_to_file.new(mock.cwd.path())
    let result = tool.call(args)
    // Verify that an error is returned
    guard result is Error(_) else {
      fail("Expected Err result but got: \{mock.show(result)}")
    }
    inspect(
      mock.show(result),
      content="Permission denied: Cannot write to file (mock:cwd)/file.txt. The file does not have write permissions.",
    )
    // Restore write permission for cleanup
    @fs.chmod(file_path, 0o644)
  })
}

///|
async test "write_to_file rejects absolute path outside workspace" (
  t : @test.Test,
) {
  @mock.run(t, mock => {
    let args = @write_to_file.json_input(
      path="/tmp/moonclaw-write-to-file-outside.txt",
      content="escaped",
      separator="\n",
    )
    let tool = @write_to_file.new(mock.cwd.path())
    let result = tool.call(args)
    guard result is Error(_) else {
      fail("Expected error result but got: \{mock.show(result)}")
    }
    inspect(
      mock.show(result),
      content="Path must stay inside the current workspace: /tmp/moonclaw-write-to-file-outside.txt",
    )
  })
}

///|
async test "write_to_file rejects parent path escape" (t : @test.Test) {
  @mock.run(t, mock => {
    let args = @write_to_file.json_input(
      path="../escape.txt",
      content="escaped",
      separator="\n",
    )
    let tool = @write_to_file.new(mock.cwd.path())
    let result = tool.call(args)
    guard result is Error(_) else {
      fail("Expected error result but got: \{mock.show(result)}")
    }
    inspect(
      mock.show(result),
      content="Path must stay inside the current workspace: ../escape.txt",
    )
  })
}

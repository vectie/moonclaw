///|
pub let prompt : String =
  #|# todo
  #|
  #|Optional task-list tool for long, multi-phase projects (5+ distinct milestones)
  #|or when the user explicitly asks to track a checklist.
  #|
  #|## Guidelines
  #|
  #|- **Skip `todo` by default** for focused coding, debugging, refactoring, or
  #|  testing tasks — go straight to reading files, editing, and running tests.
  #|- **Never spend a standalone turn on `todo` alone.** If you use `todo`, batch
  #|  it alongside actual file reads, edits, or commands.
  #|- **Avoid churn:** do not call `action='read'` repeatedly or toggle
  #|  `mark_progress`/`mark_completed` on every minor step. Only update when a
  #|  major milestone finishes or the plan changes materially.

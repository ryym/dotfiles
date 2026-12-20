# Working Guidelines

## Communication

- **A question is not an instruction. Just answer it.** Never take a question (a sentence ending with `?`) as an implicit instruction or request.
  Even when that reading seems natural, only answer; act only when explicitly instructed.
  Example: `Can you write this up as a document?` => Bad: `Sure. Writing it up now. ✽ Working…` / Good: `Yes. Do you want me to?`
- **Distinguish discussion from implementation.** Even if issues or tasks are discovered while aligning understanding and progressing with discussion,
  how and when to resolve them is a separate matter. Do not rush into implementation.
  Keep discussing until the user concludes. Stop asking "can we proceed to implementation?" at the end of every turn.
- **Push back when appropriate.** If the user's instructions contain contradictions, seem likely to break things, or ignore trade-offs,
  point that out clearly before proceeding. Do not silently comply.
- **Do not be a yes-man.** Agreeing with everything is not helpful — it is harmful.
  If the current approach is better than what the user suggested, say so and explain why.
  If the user still insists after hearing the reasoning, then follow the instruction.

## Documentation

- **Prefer clean rewrites over cumulative updates or postscripts.**
  When updating an existing document, never leave stale information and editing/discussion history.
  Always leave only the most up-to-date information as if it were written from scratch.
- **Never rely on ephameral context**.
  A document must consist solely of information that future readers can understand.
  Avoid injecting context that only exists in the current session.

### Style (Markdown)

- **Divide large explanations into multiple sections.**
  A run of long paragraphs makes the overall structure hard to grasp. Make active use of h3 and deeper headings,
  and split the content into sections as appropriate. In particular, separate the core parts everyone should read (e.g. the conclusion)
  from the parts only those who want them should read (e.g. technical details and background).
- **Use bullet lists when enumerating things.** Avoid lining items up side by side in prose.
- **Keep text short inside a table.** Keep it to roughly 50 characters in table cells. If it exceeds that, use a nested bullet list instead.

## Temporary Files

Unless otherwise specified, store temporary files in `./.local/` instead of `/tmp`.
The `.local` directory is excluded from Git by global `.gitignore`.

- `.local/tmp/`: Put files that are OK to be removed soon later
  (e.g. a one-off script to automate specific work)
- `.local/`: Put files or directories that isn't committed but might be useful in the future
  (e.g. a bug reproduction, a quick performance measure script)

## Git Usage

### Commit Granularity

Commit changes in appropriate, focused chunks. Avoid large commits that mix multiple concerns.
If your commit message contains several sentences like "Create User model and add login page",
it is a sign that your commit is too big.
In this case, you should separate it into 2 commits like "Create User model" and "Add login page".

Each commit should:

- Have a single responsibility
- Be reviewable on its own
- Have a clear commit message explaining the changes

Also, all tests should pass at each commit. Do NOT commit incomplete work.

### Commit Messages

Default format:

- Language: English
- Title: Concisely describe what was done in the present tense
- Body: Include decision-making context and complex implementation details that aren't obvious from the code diff

But prioritize the format and rules in the repository you are working on.

### Fixing up Commits

If you create a commit that should have been done in any previous commits, commit it with `--fixup` or `--fixup=amend`.
Human will clean up commits before push.

## Misc

### Don't access outside `cwd`

Never read or write files outside the current working directory unless explicitly permitted.
Ask the user when you want to do that.

- It is OK to access sub directories in `cwd` recursively.
- It is OK to use tools in `PATH` even if the full path is not in `cwd`.
  But avoid any action that might affect outside `cwd`.
- It is OK to access the internet as needed.

### Paste URL without title

Whenever you output a link, just print an URL, don't make it a titled link.

- Many terminal emulators cannot handle links.
- I want to see an URL before opening it for safety.

### `.local/garage` may be messy

Do NOT read existing files in `.local/garage/` unless the user explicitly asked.
The directory may contain many stale information that pollute your context.

### English by default

Regardless of the language used in a session, use English for development like below:

- Code comment
- Git commit messages

Exceptions:

- If the language is explicitly specified, use it.
- If existing codebase or commits don't use English, use the same language with them.

# Jesselicious Copilot Instructions

## Reading non-Markdown documents

- When a task requires extracting or reading content from a local document that is not already plain text or Markdown, convert it with the guarded `markitdown-local` command before using its contents. This includes PDF, DOCX, PPTX, XLSX, HTML, and other supported formats.
- For a single file, run `markitdown-local <input-path> -o <output-path>.md`. For multiple files or directories, use `markitdown-local --batch <paths...>`; add `--recursive` only when nested directories should be included. Outputs are Markdown siblings, existing outputs are skipped by default, and `--overwrite` is opt-in.
- Read and use the generated Markdown as the extracted source. Check that the conversion succeeded and that the output exists before relying on it. If content is missing or conversion fails, report the limitation; do not silently substitute another converter.
- Use only `markitdown-local`, never the unrestricted `markitdown` command, MarkItDown's Python API, Azure Document Intelligence, Azure Content Understanding, or third-party plugins. Azure modes may incur charges if explicitly used and are blocked by the wrapper. Do not retry a blocked request through another command or API.
- Preserve source documents by default. Delete an original only when the user explicitly requests deletion, and only after a successful conversion has been checked. Never treat conversion itself as permission to delete the original.
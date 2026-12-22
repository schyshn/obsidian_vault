// Copies the report prompt from English_Learning_Method.md (section 5.1) to the clipboard.
const SOURCE = "60_Learning/English/English_Learning_Method.md";

module.exports = async (params) => {
  const { app, obsidian } = params;
  const file = app.vault.getAbstractFileByPath(SOURCE);
  if (!file) {
    new obsidian.Notice(`Not found: ${SOURCE}`);
    return;
  }

  const text = await app.vault.read(file);
  const section = text.split(/^### 5\.1 .*$/m)[1];
  const match = section && section.match(/```markdown\n([\s\S]*?)\n```/);
  if (!match) {
    new obsidian.Notice("Report prompt (section 5.1) not found.");
    return;
  }

  await navigator.clipboard.writeText(match[1]);
  new obsidian.Notice("Report prompt copied.");
};

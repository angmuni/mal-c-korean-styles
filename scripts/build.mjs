import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const rootDir = join(dirname(fileURLToPath(import.meta.url)), "..");
const shortMaxChars = 1500; // ChatGPT 무료 요금제의 맞춤 지침 제한
const fullMaxBytes = 24000; // Antigravity의 규칙 파일 하나당 제한

/** 디렉터리를 만들고 UTF-8, LF 형식으로 파일을 씁니다. */
function writeText(filePath, text) {
  mkdirSync(dirname(filePath), { recursive: true });
  writeFileSync(filePath, text, "utf8");
}

/** output style 파일을 name, description, 본문으로 나눕니다. */
function parseStyle(filePath) {
  const text = readFileSync(filePath, "utf8").replace(/\r\n/g, "\n");
  const match = text.match(/^---\n([\s\S]*?)\n---\n+([\s\S]*)$/);
  if (!match) throw new Error(`${filePath}: 프론트매터가 없습니다. 파일 맨 앞에 --- 블록을 추가하세요.`);
  const readField = (key) => match[1].match(new RegExp(`^${key}: *(.+)$`, "m"))?.[1].trim();
  const style = { name: readField("name"), description: readField("description"), body: match[2] };
  if (!style.name || !style.description) {
    throw new Error(`${filePath}: name 또는 description이 없습니다. 프론트매터에 두 필드를 추가하세요.`);
  }
  return style;
}

/** 디렉터리에 있는 Markdown 파일의 이름을 돌려줍니다. */
function listMarkdown(dirName) {
  return readdirSync(join(rootDir, dirName)).filter((fileName) => fileName.endsWith(".md"));
}

for (const fileName of listMarkdown("output-styles")) {
  const { name, description, body } = parseStyle(join(rootDir, "output-styles", fileName));
  if (`${name}.md` !== fileName) throw new Error(`${fileName}: 파일 이름과 name(${name})을 똑같이 맞추세요.`);
  const shortPath = join(rootDir, "short", `${name.replace(/-explanatory$/, "")}.md`);
  if (!existsSync(shortPath)) throw new Error(`${fileName}: 짧은 버전이 없습니다. ${shortPath} 파일을 만드세요.`);
  const baseName = name.replace(/-explanatory$/, "");
  if (baseName !== name && !body.endsWith(parseStyle(join(rootDir, "output-styles", `${baseName}.md`)).body)) {
    throw new Error(`${fileName}: ${baseName}.md와 규칙이 다릅니다. Insight 설명 뒤의 내용을 똑같이 맞추세요.`);
  }
  const byteCount = Buffer.byteLength(body, "utf8");
  if (byteCount > fullMaxBytes) {
    throw new Error(`${fileName}: 본문이 ${byteCount}바이트입니다. ${fullMaxBytes}바이트 이하로 줄이세요.`);
  }
  writeText(join(rootDir, "instructions", fileName), body);
  writeText(
    join(rootDir, "skills", name, "SKILL.md"),
    `---\nname: ${name}\ndescription: ${description}. 한국어로 답하거나 문서를 쓸 때 사용합니다.\n---\n\n${body}`,
  );
}

for (const fileName of listMarkdown("short")) {
  const charCount = readFileSync(join(rootDir, "short", fileName), "utf8").length;
  if (charCount > shortMaxChars) {
    throw new Error(`short/${fileName}: ${charCount}자입니다. ${shortMaxChars}자 이하로 줄이세요.`);
  }
}

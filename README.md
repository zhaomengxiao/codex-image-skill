# codex-image-skill

A [ZCode](https://z.ai) skill that gives your coding agent the ability to **generate and edit bitmap images** by delegating to the locally-installed [Codex CLI](https://github.com/openai/codex) (which renders via OpenAI's `gpt-image-2`).

Instead of writing yet another wrapper, this skill teaches the agent *when* to reach for an image model and *how* to call Codex safely — so art/design tasks happen autonomously, without you switching tools.

## What it does

- **Generates** photoreal / artistic images from a natural-language request
- **Edits** an existing image (e.g. "change the palette to cool tones", "add a logo")
- Auto-translates and lightly enhances prompts (English works best with gpt-image-2)
- Saves every image to a single predictable directory with findable filenames
- Runs Codex in a `workspace-write` sandbox scoped to the image dir — never full disk access

## Trigger surfaces

The skill auto-triggers on **visual design / art asset** work. Priority use cases:

| Use case | Examples |
|----------|----------|
| UI prototypes | app-screen mockups, component visuals, design comps |
| Material & textures | tileable patterns, game/3D textures, background textures |
| Front-end visuals | hero art, brand visuals, decorative illustration |
| Art / design | concept art, character/scene illustration, logo *exploration* sketches, posters |

**It deliberately does NOT trigger for** things code can describe precisely:

- Data charts (bar/line/pie) → matplotlib / chart.js
- Flow / architecture / sequence / ER diagrams → mermaid
- Geometric / circuit / math schematics → SVG / TikZ
- Viewing or analyzing an existing image → read the file directly

Decision heuristic: *can the image be precisely described in code?* Yes → code. No → this skill.

## Requirements

- [Codex CLI](https://github.com/openai/codex) installed and logged in (`codex login status`)
- The `image_generation` feature enabled (`codex features list | grep image_generation` → `true`)
- A ZCode-compatible agent runtime

## Install

Copy (or symlink) the `codex-image/` directory into one of your ZCode skill discovery paths:

```bash
# personal skills, available everywhere
cp -r codex-image-skill ~/.agents/skills/codex-image

# or project-scoped
cp -r codex-image-skill .zcode/skills/codex-image
```

Restart your ZCode session so the skill is discovered.

## Usage

You don't invoke it directly — just ask for an image as part of any task:

> 帮我设计一个音乐播放器 app 的首页界面

The agent will: craft an enhanced English prompt, call `codex exec` in a sandbox, save the PNG to `~/ZCodeProject/generated-images/`, and report the path.

To iterate on the last image:

> 把上一张图的配色换成冷色调

The bundled `scripts/latest_image.sh` finds the most recent image and passes it to Codex via `-i` for editing.

## How it calls Codex

```bash
codex exec \
  -s workspace-write \
  -C ~/ZCodeProject/generated-images \
  --skip-git-repo-check \
  -o /tmp/codex-image-last.txt \
  "<enhanced English prompt; instructs Codex to save as <slug>.png>"
```

For edits, the prompt is piped via **stdin** (a positional prompt gets misparsed as an image path when `-i` is present):

```bash
echo "<edit instruction>" | codex exec ... -i "$LAST"
```

See [`SKILL.md`](SKILL.md) for the full contract, prompt-enhancement rules, and pitfalls.

## License

MIT — see [LICENSE](LICENSE).

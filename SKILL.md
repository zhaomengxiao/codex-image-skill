---
name: codex-image
description: Generate and edit photoreal/artistic bitmap images (UI mockups, textures, concept art, front-end visual assets) by delegating to the locally-installed `codex` CLI (uses OpenAI gpt-image-2). Use whenever the task needs visual design, interface prototypes, material/texture maps, illustration, or any artwork that cannot be precisely produced with code. Trigger on requests like "设计一个界面", "生成材质贴图", "画一张配图", "UI prototype", "texture", "concept art", "mockup", "海报", "插画" — even when the user does not mention codex. Do NOT use for data charts, flow/architecture diagrams, or math/circuit schematics (those belong to matplotlib/mermaid/SVG); and do NOT use merely to view or analyze an existing image.
---

# Codex Image Generation

Generate and edit bitmap images by delegating to the local `codex` CLI, which renders via OpenAI's `gpt-image-2`. This skill is how you (the agent) get art/design capabilities the code path cannot provide.

## When to use this skill

Use it for **visual design and art assets** — work whose output is a painted/photographic image rather than a precisely-specified technical diagram.

**Primary use cases (reach for this eagerly):**
- UI prototypes, app-screen mockups, component visuals, design comps
- Material & texture maps, tileable patterns, background textures (game / 3D / front-end)
- Front-end visual assets: hero art, brand visuals, decorative illustration
- Art/design tasks: concept art, character/scene illustration, logo *exploration* sketches, poster visuals

**Secondary:**
- Other photoreal or artistic bitmaps (book/article illustration, concept imagery)

**Do NOT use this skill — use code instead:**
- Data charts (bar/line/pie/scatter) → matplotlib / chart.js
- Flow / architecture / sequence / ER diagrams → mermaid / graphviz
- Geometric / circuit / math schematics → SVG / TikZ
- Viewing or analyzing an existing image → read the image directly, don't generate
- Final-deliverable precise vector icons/logos → hand-author SVG (logo *exploration* concepts are fine here)

**Decision heuristic:** *Can the image be precisely described in code?* Yes → code. No (needs artistry/realism) → this skill.

## Prerequisites (verify once, then trust)

`codex` must be installed and logged in, with the `image_generation` feature on. Check with:

```bash
codex login status              # expect "Logged in using ChatGPT"
codex features list | grep image_generation   # expect "true"
```

If either fails, stop and tell the user — you cannot generate images without them.

## Output location

All images are written to a single fixed directory:

```
~/ZCodeProject/generated-images/
```

Create it if it does not exist. Filenames carry a semantic slug + timestamp so they stay findable, e.g. `2026-07-09-153012-music-player-home.png`.

## Step 1 — Craft the prompt

Before calling codex, build an enhanced English prompt from the user's intent:

1. **Translate to English.** gpt-image-2 follows English prompts more reliably.
2. **Add implied visual detail** — lighting, composition, style cues the user gestured at but didn't spell out. Keep it light; do not over-specify.
3. **Fill defaults the user did NOT specify:** square 1024×1024 unless an aspect was implied; photoreal style unless another was named.
4. **Never override explicit user constraints.** If they said "横图" / "水墨画风" / "4 张变体", encode exactly that.
5. **Append a save instruction** so the file lands with a sensible name:
   `Save the image as <slug>.png in the current directory.`

**Example — user says "帮我设计一个音乐播放器 app 的首页界面":**

Enhanced prompt to send:
> A clean modern mobile music player app home screen UI, dark theme with album-art-forward layout, play/pause and skip controls, a now-playing card, soft shadows, rounded corners, vibrant accent gradient (purple to pink), high-fidelity mockup, portrait 9:16. Save the image as music-player-home.png in the current directory.

## Step 2 — Generate (from scratch)

Run codex non-interactively with a workspace-write sandbox scoped to the image directory:

```bash
codex exec \
  -s workspace-write \
  -C ~/ZCodeProject/generated-images \
  --skip-git-repo-check \
  -o /tmp/codex-image-last.txt \
  "<your enhanced English prompt>"
```

Flags, why each matters:
- `-s workspace-write` — codex may write files, but only inside the workspace. Never use `danger-full-access` for generation.
- `-C <dir>` — sets the workspace root to the image dir, so the PNG lands there.
- `--skip-git-repo-check` — required; the image dir is not a git repo.
- `-o <file>` — captures codex's final message; read it to confirm the saved filename.

Generation can take 20–90s. Use a generous timeout on the Bash call.

## Step 3 — Edit / iterate an existing image

When the user wants to refine a previous result ("把上一张配色换冷", "add a logo to the mockup"), pass the source image with `-i`.

To target "the last image", use the bundled helper:

```bash
bash ~/.agents/skills/codex-image/scripts/latest_image.sh
# prints the newest image path, exits 1 if none
```

Then pass the edit instruction via **stdin**, not as a positional argument:

```bash
LAST=$(bash ~/.agents/skills/codex-image/scripts/latest_image.sh)
echo "Change the color palette to cool blue tones, keep composition. Save as music-player-home-v2.png in the current directory." | codex exec \
  -s workspace-write \
  -C ~/ZCodeProject/generated-images \
  --skip-git-repo-check \
  -o /tmp/codex-image-last.txt \
  -i "$LAST"
```

**Why stdin:** when `-i <file>` is present, codex parses subsequent positional tokens as image paths, so a positional prompt gets misread as a filename ("No prompt provided via stdin"). Piping the prompt through stdin avoids this — verified working. Always use the `echo "<prompt>" | codex exec ... -i <file>` form for edits.

If the user names a specific file, use that path instead of the latest one.

## Step 4 — Report the result

After the call:

1. Read `/tmp/codex-image-last.txt` to confirm codex finished and get any message.
2. List the image dir by modification time to find the newly created file:
   ```bash
   ls -t ~/ZCodeProject/generated-images | head -3
   ```
3. Tell the user the absolute path of the generated image. If you can display it (e.g. via the Read tool on the PNG), do so they can see the result.

Be honest in reporting: if codex returned an error, or no new file appeared, say so with the actual output rather than claiming success.

## Common pitfalls

- **Wrong tool.** A request for a "chart" or "flow diagram" is not this skill — use code. Re-check the decision heuristic before calling.
- **Missing the save instruction.** Without it codex may not persist a file you can retrieve. Always end the prompt with the `Save the image as <slug>.png` instruction.
- **Too-short timeout.** gpt-image-2 is slower than text. Set the Bash timeout high (e.g. 180000ms) to avoid spurious failures.
- **Over-enhancing.** Add detail the user implied; don't invent a style they didn't ask for. When in doubt, stay close to the literal request.
- **Positional prompt with `-i`.** Edits must pipe the prompt via stdin. A positional prompt after `-i <file>` is misparsed as an image path and fails.

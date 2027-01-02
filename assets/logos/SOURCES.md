# Logo sources

The seven SVGs were retrieved on 2026-12-31 and the AGY PNG on 2027-01-02.
The marks belong to their owners and are used only to identify each tool.

`logos.blood` repeats each SVG because Blood cannot embed files at compile time. Path data is identical.
The only changes are listed below. Every viewBox was changed so the marks look the same size in a square;
Pi and OpenCode are also placed so their grid falls on whole pixels at 64 px and 32 px.

## Claude Code (Anthropic): `claude.svg`

- Source (first-party): Official VS Code extension `anthropic.claude-code` 2.1.358 (verified publisher anthropic.com), file `extension/resources/claude-logo.svg` inside
  https://marketplace.visualstudio.com/_apis/public/gallery/publishers/anthropic/vsextensions/claude-code/2.1.358/vspackage?targetPlatform=darwin-arm64
- sha256: `a3101f3047a119aa11825ad9369510f0c472428c8c52d420e31bc62db44a8364`
- viewBox: `0 0 24 24` to `-0.77 -0.77 25.53 25.53`
- Other changes: None besides the viewBox. Official colour #D97757.
- Note: The starburst is the icon the extension uses for every Claude Code command, sidebar and session list, and the one beside "Claude Code" in the docs header. The same package also has the pixel mascot (`clawd.svg`), but uses it for no command or view icon. The path is the same as LobeHub's Claude icon; this copy is the one Anthropic ships. https://claude.ai/favicon.svg draws the same starburst.

## Codex (OpenAI): `codex.svg`

- Source (first-party): Official VS Code extension `openai.chatgpt` 26.51218.102019, "Codex - OpenAI's coding agent" (verified publisher openai.com), file `extension/webview/assets/codex_new.6122a14d57.svg` inside
  https://marketplace.visualstudio.com/_apis/public/gallery/publishers/openai/vsextensions/chatgpt/26.51218.102019/vspackage?targetPlatform=darwin-arm64
  The same bytes ship in ChatGPT.app, `webview.asar` `/webview/assets/6122a14d575f.svg`.
- sha256: `0b490f33f9c5b62c7db578f5101497efb87b774720f91b9e878243e761952c52`
- viewBox: `0 0 24 24` to `1.2 1.2 21.59 21.59`
- Other changes: Fill #0D0D0D to #EDEDED (three paths).
- Note: The Codex cloud with the prompt. The blue gradient version was only found as a PNG (`codex-app-ga-logo`) in OpenAI's own files, so the one-colour SVG is used. The extension's sidebar icon is the OpenAI blossom, which is the company mark.

## OpenCode: `opencode.svg`

- Source (first-party): Brand page https://opencode.ai/brand, file
  https://opencode.ai/brand/files/opencode-logo-dark.svg
- sha256: `c6e736136fe3c57f98ea73228907c6ac7cc1ced6216ddef1feb637d84737a2b5`
- viewBox: `0 0 240 300` to `-40 -10 320 320`
- Other changes: None besides the viewBox. Official dark-surface colours #EEEEEE and #4B4B4B. The file has a clipPath and a mask that both cover the full canvas; the renderer ignores them and nothing is lost.
- Note: `opencode-logo-transparent-dark.svg` was not used: its 28% fill renders too light because the UI kit blends in linear light.

## Factory Droid: `factory.svg`

- Source (first-party): Official VS Code extension `Factory.factory-vscode-extension` 0.2.3, "Droid", file `extension/resources/icons/droid-light.svg` (the variant it uses on dark themes) inside
  https://marketplace.visualstudio.com/_apis/public/gallery/publishers/Factory/vsextensions/factory-vscode-extension/0.2.3/vspackage
- sha256: `1ca80a4733138f2922fcc390dd5be0dd99dc46b5fb375726b494e084d00dcd80`
- viewBox: `100 90 700 700` to `133.42 133.42 632.22 632.22`
- Other changes: None besides the viewBox. Official dark-theme colour #CCCCCC.
- Note: Same mark as the favicon and header on factory.com (factory.ai redirects there).

## Pi (pi coding agent): `pi.svg`

- Source (first-party): Site favicon https://pi.dev/favicon.svg
- sha256: `d266b2c1d2c7bf169ca30d438963b176fba16fea6263b9ac30c8302f34ad7ce7`
- viewBox: `0 0 560 560` to `-40 -40 640 640`
- Other changes: The file sets its colour in a `<style>` block, which the renderer does not support. The block is removed and `class="mark"` becomes `fill="#f6f6f6"`, the colour that block gives for dark mode.
- Note: Same geometry as the logo in the pi.dev header.

## Command Code: `commandCode.svg`

- Source (first-party): Official VS Code extension `CommandCode.commandcode-vscode` 0.2.7, file `extension/icons/icon-dark.svg` inside
  https://marketplace.visualstudio.com/_apis/public/gallery/publishers/CommandCode/vsextensions/commandcode-vscode/0.2.7/vspackage
  The same bytes are in the installed npm package `command-code`, `vsix/commandcode-vscode.vsix`.
- sha256: `df9dce3a1f405eb3946c830a3b92609db4a0a1221af4dc3e0d9c2febb616bdd7`
- viewBox: `0 0 144 144` to `-7.98 -7.98 159.56 159.56`
- Other changes: None besides the viewBox. Official dark-theme colour white.
- Note: The rounded outline is part of the vendor's mark. It is the same design as `symbol.svg` on https://commandcode.ai/brand.

## Grok (xAI, now SpaceX Super Intelligence): `grok.svg`

- Source (first-party): Inline SVG in the header (`data-track="header.logo"`) of the Grok Build page, copied verbatim from the HTML
  https://grok.com/product/build
- sha256: `4727ffb9e2e6c5616e8892cdbfdc6b1c413cdf481070c34fcf71923b930c8bdd`
- viewBox: `0 0 34 32` to `0.16 -1.01 34.01 34.01`
- Other changes: Fill `currentColor` to #EDEDED (two paths).
- Note: The brand page (https://spacexsi.com/legal/brand-guidelines) only offers the company's SpaceX marks, not a Grok symbol. It asks that its logos be used without alteration. The Grok favicon has the same mark on a black tile with a blur filter.

## AGY (Antigravity CLI): `agy.png`

- Source: [Google Antigravity](https://antigravity.google/assets/image/antigravity-logo.png), linked by the official CLI page.
- sha256: `193ba1805de11c23cd0c7a1df92aa0a886708e57350f6f7766100afe5befed73`.
- The website uses the original PNG. For the app, crop the transparent margins to a
  centered 208 px square and scale to 64 px. Embed the RGBA pixels as gzip + base64
  to preserve Google's gradient without SVG masks or filters.
- Regenerate with `ffmpeg -v error -i assets/logos/agy.png -vf crop=208:208:34:34,scale=64:64:flags=lanczos -pix_fmt rgba -f rawvideo - | gzip -n -9 | base64`.

## Launch target icons (embedded in `logos.blood` only)

These four marks are used in the `Resume` split button and its dropdown menu to identify each target app.
They are excluded from Catchword's MIT license, belong to their respective owners, and imply no endorsement.

- **Ghostty**: retrieved from [Simple Icons](https://cdn.jsdelivr.net/npm/simple-icons@latest/icons/ghostty.svg) (CC0 collection; trademark remains with the owner). Recolored to `#161616` on the light `Resume` button and `#EDEDED` in the dark dropdown menu.
- **Cursor**: retrieved from [Simple Icons](https://cdn.jsdelivr.net/npm/simple-icons@latest/icons/cursor.svg) (CC0 collection; trademark remains with the owner). Recolored to `#EDEDED`.
- **Zed**: retrieved from [Simple Icons](https://cdn.jsdelivr.net/npm/simple-icons@latest/icons/zedindustries.svg) (CC0 collection; trademark remains with the owner). Recolored to `#EDEDED`.
- **Rex (Superlogical)**: retrieved from [Dashboard Icons](https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/rex.svg) (`homarr-labs/dashboard-icons`, Apache-2.0 collection; trademark remains with the owner). Recolored to `#EDEDED`.

If any owner objects to the use or recoloring of their mark, open an issue and it will be replaced or removed.

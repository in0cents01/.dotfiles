# Terminal

Both terminal emulators share the same minimal look: no decorations, no
padding, block cursor without blink, dark background `#101010`, foreground
`#c8d3e8`, `Maple Mono` 11.5pt, 10 000 lines of scrollback, `F11` toggles
fullscreen.

## Kitty

Config: [`kitty/kitty.conf`](../kitty/kitty.conf) → `~/.config/kitty/kitty.conf`

| Setting | Value |
| --- | --- |
| Font | `Maple Mono` Regular, 11.5, ligatures disabled |
| Window | 800x600 initial, remembered size off, no padding, top-left placement, decorations hidden |
| Background opacity | 1.0 |
| Tab bar | Hidden |
| Cursor | Block, no blink, no cursor trail animation, `shell_integration no-cursor` |
| Scrollback | 10 000 lines |
| Bell | Audio bell disabled |
| Key | `F11` toggle fullscreen |

### Colors

| Role | Color | Role | Color |
| --- | --- | --- | --- |
| background | `#101010` | foreground | `#c8d3e8` |
| color0 / color8 | `#181818` / `#6b6b6b` | color1 / color9 | `#ac4242` / `#c55555` |
| color2 / color10 | `#90a959` / `#aac474` | color3 / color11 | `#f4bf75` / `#feca88` |
| color4 / color12 | `#6a9fb5` / `#82b8c8` | color5 / color13 | `#aa759f` / `#c28cb8` |
| color6 / color14 | `#75b5aa` / `#93d3c3` | color7 / color15 | `#d8d8d8` / `#f8f8f8` |

Selection foreground/background are `none`.

## Alacritty

Config: [`alacritty/alacritty.toml`](../alacritty/alacritty.toml) → `~/.config/alacritty/alacritty.toml`

| Section | Setting |
| --- | --- |
| Window | padding 0, decorations `None`, opacity 1, dynamic padding off |
| Font | `Maple Mono` Regular, 11.5 |
| Cursor | Block, blinking off |
| Scrolling | 10 000 lines history |
| Keyboard | `F11` = `ToggleFullscreen` |
| Colors | background `#101010`, foreground `#c8d3e8` |

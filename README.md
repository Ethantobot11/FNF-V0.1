# FNF-V0.1
NAh fr this is a test for my 2DS

## Assets

The game reads assets from `romfs:/assets/` when running as a CIA.

For a **3DSX** build there is no embedded RomFS, so assets are read from the SD card.
Any of these layouts work:

- `sdmc:/3ds/FNF/romfs/assets/`
- `sdmc:/3ds/FNF/assets/`
- `sdmc:/FNF/assets/`

Put the converted assets (`images/`, `songs/`, `data/`, `characters/`, `stages/`,
`scripts/`, `fonts/`, ...) inside one of those `assets/` folders.
Extra mods still go in `sdmc:/FNF/mods/<mod name>/`.

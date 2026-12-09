PSX Textures

90 seamless textures in 9 families, each one converted to five looks.
Pick the look folder you prefer; every look has the same families and file names.

Looks
  A_classic: 64 px, 16 colors, PS1 dither
  B_flat: 64 px, 16 colors, no dither
  C_soft: 128 px, 32 colors, light dither
  D_murky: 64 px, 24 colors, dark and grimy
  E_chunky: 32 px, 16 colors, PS1 dither

Families
  brick: 10
  concrete-stone: 11
  plaster-paper: 7
  tiles: 9
  wood: 11
  metal: 9
  ground-street: 11
  roofs-ceilings: 12
  carpet-fabric: 10

Using the textures
  The PNGs are small on purpose. Set texture filtering to Nearest (Point) and turn mipmaps off, or the
  pixels blur. In Godot: Filter = Nearest in the material, Repeat = Enabled. In Unity: Filter Mode = Point,
  Generate Mip Maps off, Compression = None. The file names are the ambientCG material ids, see CREDITS.txt.

How they were made: the palette is picked by median cut over 15-bit colors and the dither is
ordered (PS1 4x4 matrix, Bayer 4x4 or Bayer 8x8 depending on the look).

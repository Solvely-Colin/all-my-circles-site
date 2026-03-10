# All My Circles Design Direction

## Goal

Move the product away from generic AI startup visuals and toward a higher-value, more considered look:

- Apple: semantic color, material, restraint, hierarchy
- Tesla: severity, large quiet surfaces, confidence
- Notion: calm content-first neutrality
- Linear: refined dark neutrals with a controlled accent
- Vercel: precise systemized scales and typography discipline

## Core Direction

The interface should feel:

- premium, not flashy
- calm, not noisy
- product-led, not marketing-led
- tactile, not candy-coated
- intentional, not gradient-heavy

## Main Visual Decision

Do not use neon green as the main brand experience.

That immediately pushes the product toward generic AI tooling aesthetics.

Instead:

- use a restrained neutral foundation
- use one deep accent color
- use one warm support color
- let spacing, typography, and material do most of the premium work

## Recommended Palette

### Light Theme

- `bg.canvas`: `#F5F3EE`
- `bg.elevated`: `#FFFCF8`
- `bg.subtle`: `#ECE8E1`
- `border.default`: `#D8D2C8`
- `text.primary`: `#111513`
- `text.secondary`: `#66706B`
- `text.tertiary`: `#8A938E`
- `accent.primary`: `#1E6A57`
- `accent.primaryHover`: `#175446`
- `accent.soft`: `#DCEEE7`
- `accent.support`: `#6B7C95`
- `accent.supportSoft`: `#E2E8F0`
- `accent.warm`: `#A9782D`
- `accent.warmSoft`: `#F3E7D3`
- `status.success`: `#2E7D5B`
- `status.warning`: `#B37A1F`
- `status.error`: `#B4504D`

### Dark Theme

- `bg.canvas`: `#0E1211`
- `bg.elevated`: `#141A18`
- `bg.subtle`: `#1B2320`
- `border.default`: `#28312D`
- `text.primary`: `#F4F6F4`
- `text.secondary`: `#A4B0AA`
- `text.tertiary`: `#7C8782`
- `accent.primary`: `#58B597`
- `accent.primaryHover`: `#6EC8AA`
- `accent.soft`: `#16352C`
- `accent.support`: `#91A9C9`
- `accent.supportSoft`: `#202B38`
- `accent.warm`: `#D1A15A`
- `accent.warmSoft`: `#332717`
- `status.success`: `#62C49E`
- `status.warning`: `#D8A34F`
- `status.error`: `#D97A77`

## Why This Palette

### Apple fit

- neutral backgrounds
- semantic contrast
- color used as emphasis, not wallpaper
- supports material and translucency well

### Linear fit

- dark neutrals are the base
- accent is desaturated and controlled
- cards and chrome feel composed, not loud

### Notion fit

- warm paper light theme
- editorial calm
- content can breathe

### Tesla fit

- strong black/graphite base
- high confidence contrast
- fewer colors, larger areas, sharper restraint

### Vercel fit

- tokenized scale
- strict hierarchy
- no accidental rainbow

## What To Avoid

- purple gradients
- cyan-purple AI duo palettes
- pure black plus neon green everywhere
- too many colored pills
- overly rounded toy-like cards
- shallow contrast in dark mode
- glowing borders on every component

## iOS-Specific Guidance

Use system semantics wherever possible for actual app UI:

- background surfaces should map to system backgrounds when feasible
- text should use semantic primary/secondary values
- separators and fills should adapt to accessibility and contrast modes
- the app accent color should be a single brand accent, not multiple conflicting hues

For custom styling:

- keep brand accent mostly for actions, selection, and important states
- use material sparingly and intentionally
- use translucency on bars, sheets, and overlays rather than on everything
- prefer hierarchical symbol rendering over multicolor in most UI

## Typography Direction

For iOS:

- use `SF Pro`
- use strong weight contrast, not decorative font variety
- titles should feel crisp and quiet, not oversized for its own sake

Recommended hierarchy:

- large title: `34–40`, semibold or bold
- screen title: `28–32`, semibold
- section title: `20–24`, semibold
- body: `17`
- secondary body: `15`
- metadata / pill labels: `12–13`

## Component Styling Rules

### Cards

- less color, more structure
- use subtle tinting, not full saturated fills
- let one hero card per screen earn stronger color

### Buttons

- primary button: dark green or warm dark graphite with white text
- secondary button: neutral fill with subtle border
- tertiary action: text only

### Pills and Tags

- fewer on screen at once
- make circles feel important
- make tags feel quieter than circles

### Icons

- default monochrome or hierarchical
- multicolor only for large illustrative moments

## Brand Expression

If you want the product to feel expensive, the brand should come more from:

- composition
- spacing
- confidence
- copy restraint
- material quality
- motion quality

and less from:

- loud color
- novelty gradients
- visual tricks

## Recommended Final Direction

The strongest direction for All My Circles is:

- light theme: warm editorial paper + deep evergreen
- dark theme: graphite + muted emerald + warm ochre
- very limited blue usage, only as a support/system accent
- circles as the main brand expression
- one premium hero area per screen, not many competing highlights

## Implementation Note

For actual iOS implementation, prefer semantic Apple colors and materials first, then layer brand tokens on top for:

- accent color
- premium hero surfaces
- circle identity
- paid upgrade states

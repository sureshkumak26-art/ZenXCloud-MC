# Theme integration

The CSS in this folder is a brand layer, not a complete Pterodactyl theme package. Pterodactyl frontend components and class names can change between releases, so selectors should be mapped and tested against the exact upstream Panel version before deployment.

## Brand assets

Animated community logo:
`https://cdn.discordapp.com/icons/1547198576684306532/a_c315380fba0ecd6086d1b3f4a29871e5.gif?size=4096`

Use it in the sidebar/login branding only where the corresponding Pterodactyl component supports an image. Keep the GIF URL in a configurable theme setting rather than hardcoding it into unrelated UI.

## Visual direction

- Dark navy background with violet/cyan accents.
- Glass-style cards, restrained neon focus/hover glow and gradient outlines.
- Smooth transitions, clear keyboard focus and reduced-motion support.
- Mobile-first layouts; preserve upstream accessibility and responsive behavior.

## Status

The CSS tokens and generic utility classes are provided. Exact Pterodactyl component overrides, logo insertion, compiled frontend integration and browser testing remain to be implemented against a pinned Panel release.

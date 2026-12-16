# MedNet UI brand spec

## Brand assets

- Full-colour MedNet logo for light surfaces: `web/public/brand/mednet-logo.webp`
- Reversed MedNet logo for dark surfaces: `web/public/brand/mednet-logo-reversed.webp`
- MedNet mark: `web/public/brand/mednet-mark.webp`
- Existing product image: `web/public/images/hero-care.jpg`
- Provider page reference: `web/src/app/(public)/for-providers/page.tsx`, rendered at `/for-providers` in the local app. The browser preview is not stored as a separate image.

The app's existing `Wordmark` component owns logo sizing and accessible naming. Keep assets in `web/public/brand` so current runtime paths remain valid.

## Visual system

- Palette: action green `#147453`, deep green `#0b3127`, ink `#17231f`, secondary ink `#50605a`, soft surface `#f6f8f7`, white surface `#ffffff`; use the semantic tokens in `web/src/app/globals.css`.
- Typography: Source Sans 3, loaded through `next/font`; use the existing semantic type scale.
- Spacing: 4px base, with 16px, 24px, and 32px as common layout gaps.
- Radius: 8px controls and 12px cards.
- Elevation: borders and spacing provide structure; use the existing subtle card shadow and reserve stronger shadows for overlays.
- Motion: quiet, state-focused transitions; no decorative movement on informational pages.

## Provider application page

Preserve the existing Clinical Calm visual language, public routes, credential requirements, and account/application behavior. Use a compact, numbered roadmap to explain the established account, details, credential-reference, and administrator-review stages. Keep the existing logo, typography, and semantic color tokens; do not imply independent credential verification.

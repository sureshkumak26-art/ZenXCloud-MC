# Applying the ZenXCloud theme

## Compatibility warning

The CSS in `theme/zenxcloud.css` is a brand token and utility layer. It is not a complete drop-in theme for every Pterodactyl release. Pterodactyl 1.x does not provide the same supported theme/extension interface as the 2.0 beta theme system. Do not overwrite vendor files blindly.

## Recommended deployment

1. Install Pterodactyl using the documented upstream procedure.
2. Record the exact Panel version and take a database + file backup.
3. Build a staging copy and inspect the compiled frontend and layout entry points for that version.
4. Integrate the brand mark and CSS through a version-controlled patch/fork or a supported theme interface for the exact release.
5. Rebuild frontend assets, clear Laravel caches and test login, admin, customer pages, console, mobile layout and keyboard focus.
6. Reapply and regression-test the patch before every Panel upgrade.

The animated Discord GIF is hosted by Discord. For production, download and self-host an authorized copy under your own asset domain, so branding does not depend on a third-party CDN URL. Keep a static fallback and meaningful alt text.

## No secret in frontend

Do not embed application API keys, Wings tokens, database passwords, Cashfree credentials or crypto provider secrets in theme JavaScript or CSS.

# Changelog

## Unreleased

### Added
- **Exposure mode toggle** — Button in the upper-left corner of the capture screen switches between slow-shutter mode (1/30s for DMD/LED tables with refresh flicker) and auto-exposure mode (for monitor-based tables that get overexposed with the longer shutter). Setting persists between app launches.

### Fixed
- **Slow shutter for display flicker** — Camera now uses a minimum exposure duration of 1/30s (33ms) instead of fully automatic exposure. This captures at least one full refresh cycle of pinball DMD/LED/LCD displays (60-120Hz), preventing partial digits, blank segments, and dim readings in photos. ISO is set to the geometric mean of the device's supported range for consistent indoor exposure. Devices that don't support custom exposure mode (e.g. simulator) are unaffected.

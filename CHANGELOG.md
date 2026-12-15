# Changelog

## 1.3

- Activity shows who is signed in and which calls are up.
- Each call is stored in the database. Activity draws those counts as a line by day, month, or year, and the admin chooses how many periods to include. The counts stay after the activity list drops older entries.
- Diagnostics keeps the newest lines of a long report and lists the camera's screen on and off commands.
- Settings can schedule a camera health check: off, every 15 minutes, every hour, every 6 hours, or once a day. A connected camera still running an older page is rebooted so it loads the current page. A camera in a call is left alone. The first automatic check waits one full interval after the schedule is saved.

## Earlier releases

Notes for 1.0, 1.1, 1.2, and 1.2.1 are on the GitHub releases page.

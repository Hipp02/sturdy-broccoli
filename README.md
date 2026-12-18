# Selkies Linux Desktop in Codespaces

This Codespace runs Selkies' official Linux desktop container and forwards its
web stream on port 8080. Create or reopen a Codespace for this repository; on
first start, Codespaces builds the devcontainer and starts Selkies.

Open the forwarded **Selkies desktop** port (8080) from the Codespaces **Ports**
tab and sign in with:

- Username: `Sand`
- Password: `Castle`

The credentials are for Selkies' web login. The desktop's Linux account remains
`ubuntu` (with `Castle` as its password).

Port 8080 is configured as private in Codespaces. `Castle` is a deliberately
weak deterrent, not suitable for sensitive data or a public port. The
credentials are stored in `.devcontainer/devcontainer.json`, so anyone with
access to this repository can read them.

To apply configuration changes to an existing Codespace, run **Codespaces:
Rebuild Container** from the Command Palette. No separate volume is configured
for the desktop home directory, so files and settings stored outside the
workspace may not survive a container rebuild or recreation.

## Save data and persistence

The desktop's XDG data directory is set to `persistent-data/xdg-data` in the
workspace. Firefox's profile and configuration (`~/.config/mozilla` and
`~/.mozilla`) and the desktop folder are also linked to persistent storage.
This keeps Firefox profile data and the Firefox desktop shortcut across
container rebuilds. Linux applications that follow the XDG standard (including
many games) will store new save data in `persistent-data/xdg-data`. Use
`persistent-data/saves` for files you save manually. These workspace locations
survive stopping or rebuilding this Codespace.

This is not a guarantee against deleting the Codespace, losing access to the
account, or workspace/repository damage. `persistent-data` is excluded from
Git to avoid accidentally committing potentially large or private saves. Keep
an additional backup outside the Codespace (for example, periodically download
the folder or copy it to a private backup location). Apps that save outside
these persistent locations need their save location configured separately.

## Stream performance

The desktop uses Selkies' WebSocket transport for compatibility through
Codespaces port forwarding. It starts at 30 FPS and a 5 Mbps video bitrate to
reduce encoding workload and network queueing, with congestion-aware encoding,
browser-rendered cursors, threaded CPU encoding, dynamic resolution, and a 2 GB
shared-memory allocation. The bitrate is an initial value, not a limit, so you
can raise it in the stream settings when your connection has spare capacity.

After rebuilding the container, reload the desktop page to apply the stream
settings. If stuttering continues, reduce the remote browser window or desktop
resolution first, since it directly reduces encoding and bandwidth demand.
Reducing the frame rate further or lowering the video bitrate can also reduce
CPU and network load, at the cost of smoothness or image quality.

If parts of the picture briefly become blocky or distorted, the stream may be
compressing more aggressively because the connection is congested or the
encoder cannot keep up. First reduce the remote browser window or desktop
resolution and check whether the artifacts improve. If they happen mostly
during motion or network activity, bandwidth congestion is more likely; if
they persist even on a static desktop, encoder load may be the cause. Avoid
lowering the video bitrate when image quality is the priority, since that can
make blockiness more noticeable.

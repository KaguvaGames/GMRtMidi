#!/bin/bash
# no_sequencer.sh <command ...>   Run a command with /dev/snd empty, as on a Linux without the ALSA sequencer.
# Only that command sees it (private mount namespace); the machine doesn't change. Needs sudo.
exec sudo unshare -m bash -c 'mount -t tmpfs none /dev/snd && exec sudo -u "$0" -H "$@"' "$(id -un)" "$@"

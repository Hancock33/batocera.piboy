#!/bin/sh
# Report where boot and game launch time goes. Runs on the device, not the build host:
#   ssh root@batocera.local 'sh -s boot' < scripts/linux/profile-device.sh
#
#   boot     time spent in each init script during the last boot
#   start    profile every game launch from now on (until stop or a reboot)
#   launch   report on the last profiled launch
#   stop     switch launch profiling off
#   menu     time EmulationStation starts with an empty and a filled disk cache, restarts it 6 times

BOOT_LOG="${BOOT_LOG:-/var/run/boot.log}"
SENTINEL=/var/run/batocera-launch.perf
PROFILE="${PROFILE:-/var/run/batocera-launch.prof}"
ES_INIT="${ES_INIT:-/etc/init.d/S31emulationstation}"
ES_READY="${ES_READY:-/tmp/emulationstation.ready}"
DROP_CACHES="${DROP_CACHES:-/proc/sys/vm/drop_caches}"
ROUNDS=3

report_boot() {
    [ -r "$BOOT_LOG" ] || { echo "$BOOT_LOG not found" >&2; exit 1; }
    echo "== init scripts, slowest first (ms)"
    awk '
        {
            split($2, t, /[:,]/)
            now = ((t[1] * 60 + t[2]) * 60 + t[3]) * 1000 + t[4]
            name = $3; sub(/.*\//, "", name)
        }
        $NF == "starting" { begin = now; day = $1 }
        $NF == "started" {
            spent = now - begin
            # boards without a clock battery change the time during boot
            if ($1 != day || spent < 0 || spent > 120000) { print "clock changed during " name > "/dev/stderr"; next }
            total += spent
            printf "%7d  %s\n", spent, name
        }
        END { printf "%7d  total\n", total }
    ' "$BOOT_LOG" | sort -rn | head -25
    echo "== scripts run one after another, EmulationStation is started by S31emulationstation"
}

report_launch() {
    [ -r "$PROFILE" ] || { echo "$PROFILE not found: run start, then play and quit a game" >&2; exit 1; }
    python3 - "$PROFILE" <<'PY'
import pstats
import sys

stats = pstats.Stats(sys.argv[1])
print('== by total time, including calls')
stats.sort_stats('cumulative').print_stats(35)
print('== by own time')
stats.sort_stats('tottime').print_stats(20)
PY
    echo "== launcher imports, slowest first (us: own | total)"
    python3 -X importtime -c 'import batocera_launch.launch' 2>&1 | grep 'import time:' | sort -t'|' -k2 -rn | head -25
}

uptime_ms() {
    read -r up _ < /proc/uptime
    # 12.34 -> 12340, the 1 keeps a leading zero from being read as octal
    echo $(( ${up%.*} * 1000 + (1${up#*.} - 100) * 10 ))
}

stop_menu() {
    "$ES_INIT" stop < /dev/null > /dev/null 2>&1
    n=0
    while pidof emulationstation Xorg labwc > /dev/null; do
        n=$((n + 1))
        [ "$n" -gt 200 ] && { echo "the menu did not stop" >&2; return 1; }
        sleep 0.1
    done
}

start_menu() {
    # its own session, it has to survive the end of the ssh connection
    setsid "$ES_INIT" start < /dev/null > /dev/null 2>&1
}

# prints the milliseconds until the menu is ready
time_menu() {
    begin=$(uptime_ms)
    start_menu
    while [ ! -e "$ES_READY" ]; do
        if pidof batocera-launch > /dev/null; then
            echo "a game was started, disable the boot game first" >&2
            return 1
        fi
        [ $(($(uptime_ms) - begin)) -gt 120000 ] && { echo "$ES_READY not found after 120s" >&2; return 1; }
        sleep 0.05
    done
    echo $(($(uptime_ms) - begin))
}

restore_menu() {
    trap - EXIT
    pidof emulationstation > /dev/null || start_menu
}

report_menu() {
    [ -x "$ES_INIT" ] || { echo "$ES_INIT not found" >&2; exit 1; }
    [ -e "$ES_READY" ] || { echo "$ES_READY not found: wait for the menu first" >&2; exit 1; }
    if pidof batocera-launch > /dev/null; then
        echo "a game is running, quit it first" >&2
        exit 1
    fi
    if [ -n "$(batocera-settings-get global.bootgame.path < /dev/null 2>/dev/null)" ]; then
        echo "a boot game is set, disable it first" >&2
        exit 1
    fi

    trap restore_menu EXIT
    trap 'exit 1' INT TERM HUP
    cold_total=0
    warm_total=0
    echo "== menu start (ms)"
    round=1
    while [ "$round" -le "$ROUNDS" ]; do
        stop_menu || exit 1
        sync
        echo 3 > "$DROP_CACHES" || exit 1
        cold=$(time_menu) || exit 1
        # let the menu finish loading in the background
        sleep 5
        stop_menu || exit 1
        warm=$(time_menu) || exit 1
        printf 'round %d  cold %6d  warm %6d\n' "$round" "$cold" "$warm"
        cold_total=$((cold_total + cold))
        warm_total=$((warm_total + warm))
        round=$((round + 1))
    done
    cold=$((cold_total / ROUNDS))
    warm=$((warm_total / ROUNDS))
    printf 'average  cold %6d  warm %6d\n' "$cold" "$warm"
    echo "== preloading can save at most $((cold - warm)) ms, less in a real boot"
}

case "$1" in
    boot) report_boot ;;
    start) rm -f "$PROFILE"; touch "$SENTINEL" && echo "profiling on: play and quit a game, then run launch" ;;
    launch) report_launch ;;
    stop) rm -f "$SENTINEL"; echo "profiling off" ;;
    menu) report_menu ;;
    *) echo "usage: $0 {boot|start|launch|stop|menu}" >&2; exit 1 ;;
esac

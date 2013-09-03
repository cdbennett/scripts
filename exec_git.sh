#!/bin/sh
#
# Script to execute a command for each commit in a range.
# Checks out each commit and runs the command, logging the
# results.
#
# Colin D Bennett, 11 July 2013.

usage() {
    echo "Usage: $0 COMMITRANGE LOGFILE COMMAND [-n]" >&2
    echo "  -n  Perform a dry run, only log what would have been done." >&2
    exit 1
}

die() {
    echo "Error: $1" >&2
    exit 1
}

COMMITRANGE="$1"
shift
LOGFILE="$1"
shift
COMMAND="$1"
shift

DRY_RUN="n"
while [ $# -ge 1 ]; do
    case "$1" in
        -n) DRY_RUN="y";;
    esac
    shift
done

[ -n "$COMMITRANGE" ] || usage
[ -n "$LOGFILE" ] || usage
[ -n "$COMMAND" ] || usage

REVLIST=$(git rev-list $COMMITRANGE --)
[ $? = 0 ] || die "rev-list failed"

echo >> "$LOGFILE"
echo >> "$LOGFILE"
echo "========================================================" >> "$LOGFILE"
echo "Starting exec-git" >> "$LOGFILE"
date >> "$LOGFILE"
echo "  COMMITRANGE: $COMMITRANGE" >> "$LOGFILE"
echo "  COMMAND: $COMMAND" >> "$LOGFILE"
echo "" >> "$LOGFILE"
echo "  COMMIT LIST:" >> "$LOGFILE"
for COMMIT in $REVLIST; do
    echo "    $COMMIT" >> "$LOGFILE"
done
echo "========================================================" >> "$LOGFILE"

for COMMIT in $REVLIST; do
    echo >> "$LOGFILE"
    git log --oneline "${COMMIT}^..${COMMIT}" >> "$LOGFILE"
    if [ "$DRY_RUN" = "n" ]; then
        if git checkout "$COMMIT"; then
            if bash -c "$COMMAND"; then
                echo " * OK" >> "$LOGFILE"
            else
                echo " * FAILED: Exec command returned failure code $?" >> "$LOGFILE"
            fi
        else
            echo " * FAILED: Checkout failed" >> "$LOGFILE"
        fi
    fi
done


# vim: set ft=sh et sw=4 ts=4:

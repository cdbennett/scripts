#!/usr/bin/env sh

case "$1" in
    st)
        parallel -k -a .repos --tag git -C {} status -s
        ;;
    pull)
        parallel -k -a .repos --tag git -C {} pull --ff-only --rebase=false
        ;;
    current-branch)
        parallel -k -a .repos --tag git -C {} rev-parse --abbrev-ref HEAD
        ;;
    help|-h|--help)
        echo "Usage: $0 st|pull"
        exit 1
        ;;
    git)
        shift
        parallel -k -a .repos --tag git -C {} "$@"
        ;;
esac

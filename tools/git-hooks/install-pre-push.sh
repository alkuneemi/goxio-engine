#!/usr/bin/env bash
# Install the Omxio GitHub-first pre-push hook into our git clones on this machine.
# Usage:
#   install-pre-push.sh                 # scan /root and /data (default on ksa)
#   install-pre-push.sh --dry-run
#   install-pre-push.sh --roots /path1 /path2
#   install-pre-push.sh --repo /path/to/clone
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HOOK_SRC="${SCRIPT_DIR}/pre-push"
DRY_RUN=0
ROOTS=()
SINGLE=()

usage() {
    sed -n '2,8p' "$0"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1; shift ;;
        --roots)
            shift
            while [ $# -gt 0 ] && [ "${1#-}" = "$1" ]; do ROOTS+=("$1"); shift; done
            ;;
        --repo)
            shift
            [ $# -gt 0 ] || { echo "missing path for --repo" >&2; exit 2; }
            SINGLE+=("$1"); shift
            ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo "unknown argument: $1" >&2
            usage
            exit 2
            ;;
    esac
done

if [ ! -f "$HOOK_SRC" ]; then
    echo "hook source missing: $HOOK_SRC" >&2
    exit 1
fi

if [ ${#ROOTS[@]} -eq 0 ] && [ ${#SINGLE[@]} -eq 0 ]; then
    ROOTS=(/root /data)
fi

is_skipped() {
    local p="$1"
    case "$p" in
        *kn-svc-*|*Tabweeb*|*tabweeb*) return 0 ;;
    esac
    return 1
}

is_ours() {
    local repo="$1" url=""
    url=$(git -C "$repo" remote get-url origin 2>/dev/null || true)
    url_lc=$(printf '%s' "$url" | tr '[:upper:]' '[:lower:]')
    case "$url_lc" in
        *github.com[:/]alkuneemi/*|*github.com[:/]alkuneemi/*)
            return 0
            ;;
    esac
    # Local clones of our catalog / engine / skills still count.
    case "$repo" in
        *omxio*|*omx90*|*goxio*|*omx27*)
            return 0
            ;;
    esac
    return 1
}

install_into() {
    local repo="$1"
    local hook_path marker chained
    hook_path=$(git -C "$repo" rev-parse --git-path hooks/pre-push 2>/dev/null) || {
        echo "FAIL  $repo  (cannot resolve hooks path)"
        return 1
    }
    # rev-parse may return a relative path
    case "$hook_path" in
        /*) ;;
        *) hook_path="$repo/$hook_path" ;;
    esac
    if [ "$DRY_RUN" -eq 0 ]; then
        mkdir -p "$(dirname "$hook_path")"
    fi

    if [ -e "$hook_path" ] || [ -L "$hook_path" ]; then
        if grep -q 'Omxio pre-push guard (2026-12-01)' "$hook_path" 2>/dev/null; then
            echo "UPDATE $repo  hook=$hook_path"
            if [ "$DRY_RUN" -eq 0 ]; then
                cp "$HOOK_SRC" "$hook_path"
                chmod 755 "$hook_path"
            fi
            return 0
        fi
        chained="${hook_path}.omxio-prev"
        echo "CHAIN  $repo  existing hook saved to $chained"
        if [ "$DRY_RUN" -eq 0 ]; then
            if [ ! -e "$chained" ]; then
                cp "$hook_path" "$chained"
                chmod +x "$chained" 2>/dev/null || true
            fi
            {
                cat "$HOOK_SRC"
                printf '\n# Chain previously installed hook\n'
                printf 'if [ -x %q ]; then\n' "$chained"
                printf '    "%s" "$@" || exit $?\n' "$chained"
                printf 'fi\n'
            } > "$hook_path"
            chmod 755 "$hook_path"
        fi
        return 0
    fi

    echo "INSTALL $repo  hook=$hook_path"
    if [ "$DRY_RUN" -eq 0 ]; then
        cp "$HOOK_SRC" "$hook_path"
        chmod 755 "$hook_path"
    fi
}

declare -a FOUND=()

if [ ${#SINGLE[@]} -gt 0 ]; then
    for repo in "${SINGLE[@]}"; do
        if [ ! -d "$repo" ]; then
            echo "SKIP missing $repo"
            continue
        fi
        git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1 || git -C "$repo" rev-parse --is-bare-repository >/dev/null 2>&1 || {
            echo "SKIP not-a-git-repo $repo"
            continue
        }
        FOUND+=("$repo")
    done
fi

for root in "${ROOTS[@]+"${ROOTS[@]}"}"; do
    [ -d "$root" ] || continue
    # Bound the walk. Skip bulky / obvious third-party trees.
    while IFS= read -r gitdir; do
        [ -n "$gitdir" ] || continue
        repo=$(dirname "$gitdir")
        if is_skipped "$repo"; then
            echo "SKIP off-limits $repo"
            continue
        fi
        if ! is_ours "$repo"; then
            echo "SKIP not-ours $repo  origin=$(git -C "$repo" remote get-url origin 2>/dev/null || echo none)"
            continue
        fi
        FOUND+=("$repo")
    done < <(find "$root" -maxdepth 6 \( -path '*/kn-svc-*' -o -path '*Tabweeb*' -o -path '*tabweeb*' -o -path '*/node_modules/*' -o -path '*/.cache/*' -o -path '*/filestore/*' \) -prune -o -name .git -print 2>/dev/null)
done

# Unique
if [ ${#FOUND[@]} -gt 0 ]; then
    mapfile -t FOUND < <(printf '%s\n' "${FOUND[@]}" | sort -u)
fi

echo "Found ${#FOUND[@]} clone(s). dry_run=$DRY_RUN"
for repo in "${FOUND[@]+"${FOUND[@]}"}"; do
    echo "CANDIDATE $repo  origin=$(git -C "$repo" remote get-url origin 2>/dev/null || echo none)"
done
failed=0
for repo in "${FOUND[@]+"${FOUND[@]}"}"; do
    if ! install_into "$repo"; then
        failed=$((failed + 1))
    fi
done
echo "Done. failed=$failed"
[ "$failed" -eq 0 ]

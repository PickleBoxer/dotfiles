#!/usr/bin/env bash
# Checks for wize-back, on PHP files changed since a base ref plus untracked ones.
#
# Per chunk (default, base HEAD, so the uncommitted chunk):
#   1. Pint (fixes in place)
#   2. the 4 PHPStan configs CI runs (tests only through phpstan-types.neon, as in CI)
#   3. the complexity gate CI runs (cognitive via PHPStan, cyclomatic via PHPMD), on changed
#      production files under app/ and database/migrations/
#   4. the changed test files
#
# --full (base defaults to the branch point with origin/master), once all chunks are in:
#   1-4 as above, on the whole branch's files
#   5. every touched container's whole test suite, in parallel
#   6. tests outside those containers that reference a changed class
#
# Usage: check-chunk.sh [--full] [--base <ref>] [--dry-run] [Container ...]
# Containers default to those the changed files live in, *Test.php files excepted.

base=
full=0
dry_run=0
containers=()

while [ $# -gt 0 ]; do
    case $1 in
        --base) base=$2; shift 2 ;;
        --full) full=1; shift ;;
        --dry-run) dry_run=1; shift ;;
        *) containers+=("$1"); shift ;;
    esac
done

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "Not in a git repository."; exit 2; }
cd "$repo_root" || exit 2
[ -d project/app ] || { echo "Run this inside wize-back."; exit 2; }

if [ -z "$base" ]; then
    if [ $full -eq 1 ]; then
        base=$(git merge-base HEAD origin/master) || { echo "No merge base with origin/master; pass --base."; exit 2; }
    else
        base=HEAD
    fi
fi

strip_ansi() { sed 's/\x1b\[[0-9;]*[A-Za-z]//g'; }

files=()
while IFS= read -r file; do
    [ -n "$file" ] && [ -f "project/$file" ] && files+=("$file")
done < <(
    { git diff --name-only --diff-filter=d "$base" -- project; git ls-files --others --exclude-standard -- project; } \
        | grep '\.php$' | sed 's#^project/##' | sort -u
)

if [ ${#files[@]} -eq 0 ]; then
    echo "No changed PHP files since $base."
    exit 0
fi

tests=()
complexity_files=()
code_files=()
for file in "${files[@]}"; do
    case $file in
        *Test.php) tests+=("$file") ;;
        */Tests/*|tests/*) ;;
        app/*|database/migrations/*) complexity_files+=("$file"); code_files+=("$file") ;;
    esac
done

if [ ${#containers[@]} -eq 0 ]; then
    # A changed *Test.php already runs in step 4; only code and test support (fixtures, helpers) can break the rest.
    while IFS= read -r container; do
        [ -n "$container" ] && containers+=("$container")
    done < <(printf '%s\n' "${files[@]}" | grep -v 'Test\.php$' | sed -n 's#^app/Containers/\([^/]*\)/.*#\1#p' | sort -u)
fi

# Test files outside the touched containers and the changed tests that name a changed class.
affected=()
if [ $full -eq 1 ]; then
    patterns=()
    for file in "${files[@]}"; do
        case $file in
            *Test.php) ;;
            app/*)
                fqcn="App/${file#app/}"
                fqcn=${fqcn%.php}
                patterns+=("${fqcn//\//\\\\}([^A-Za-z0-9_]|\$)")
                ;;
        esac
    done

    if [ ${#patterns[@]} -gt 0 ]; then
        grep_args=()
        for pattern in "${patterns[@]}"; do
            grep_args+=(-e "$pattern")
        done

        while IFS= read -r test; do
            test=${test#project/}
            for container in "${containers[@]}"; do
                case $test in "app/Containers/$container/"*) continue 2 ;; esac
            done
            for changed in "${tests[@]}"; do
                [ "$test" = "$changed" ] && continue 2
            done
            affected+=("$test")
        done < <(
            grep -rlE --include='*Test.php' "${grep_args[@]}" project/app/Containers/*/Tests project/tests 2>/dev/null | sort -u
        )
    fi
fi

echo "Mode: $([ $full -eq 1 ] && echo full || echo chunk)"
echo "Base: $base"
echo "Files (${#files[@]}):"
printf '  %s\n' "${files[@]}"
if [ $full -eq 1 ]; then
    echo "Containers: ${containers[*]:-none}"
    echo "Affected tests outside them (${#affected[@]}):"
    [ ${#affected[@]} -gt 0 ] && printf '  %s\n' "${affected[@]}"
fi
echo

if [ $dry_run -eq 1 ]; then
    summary="Dry run: would run Pint and 4 PHPStan configs on the files above, the complexity gate on ${#complexity_files[@]} file(s), ${#tests[@]} changed test file(s)"
    [ $full -eq 1 ] && summary="$summary, each container's suite and ${#affected[@]} affected test file(s)"
    echo "$summary."
    exit 0
fi

failed=0

# Prints one status line per step; on failure, the last 40 lines of output.
run_step() {
    local name=$1
    shift
    local output status summary
    output=$(mktemp)

    if "$@" >"$output" 2>&1; then
        status=PASS
    else
        status=FAIL
        failed=1
    fi

    summary=$(strip_ansi <"$output" | grep -E 'Tests:|\[OK\]|\[ERROR\]|PASS|FAIL' | tail -1 | sed 's/^ *//')
    printf '%-4s  %-34s %s\n' "$status" "$name" "$summary"

    if [ $status = FAIL ]; then
        strip_ansi <"$output" | tail -40 | sed 's/^/      /'
    fi

    rm -f "$output"
}

run_step "pint" docker exec backend ./vendor/bin/pint "${files[@]}"

# Only phpstan-types.neon covers tests in CI; the other three analyse app/ and database/migrations/.
run_step "phpstan-types.neon" docker exec backend ./vendor/bin/phpstan analyse -c phpstan-types.neon --memory-limit=2G --no-progress "${files[@]}"
if [ ${#code_files[@]} -gt 0 ]; then
    for config in phpstan.neon phpstan-closure-params.neon phpstan-queue-payload.neon; do
        run_step "$config" docker exec backend ./vendor/bin/phpstan analyse -c "$config" --memory-limit=2G --no-progress "${code_files[@]}"
    done
fi

# Same tools and configs as CI's "Check code complexity" step. A branch from before the gate has no configs.
if [ ${#complexity_files[@]} -gt 0 ] && [ -f project/phpmd-complexity.xml ]; then
    if docker exec backend test -f vendor/bin/phpmd -a -d vendor/tomasvotruba/cognitive-complexity; then
        run_step "complexity: cognitive" docker exec backend ./vendor/bin/phpstan analyse -c phpstan-complexity.neon --memory-limit=2G --no-progress "${complexity_files[@]}"
        run_step "complexity: cyclomatic" docker exec backend php -d memory_limit=-1 ./vendor/bin/phpmd analyze --ruleset phpmd-complexity.xml --baseline-file phpmd-complexity-baseline.xml --no-progress --ignore-errors-on-exit "${complexity_files[@]}"
    else
        printf '%-4s  %-34s %s\n' FAIL "complexity" "tools missing: docker exec backend composer install --no-scripts"
        failed=1
    fi
fi

if [ ${#tests[@]} -gt 0 ]; then
    run_step "changed tests (${#tests[@]})" docker exec backend php artisan test --compact "${tests[@]}"
fi

if [ $full -eq 1 ]; then
    for container in "${containers[@]}"; do
        run_step "container $container" docker exec backend php artisan test --compact --parallel "app/Containers/$container"
    done

    # --parallel (ParaTest) takes one path, so the files go in a throwaway suite. It lives in the
    # container's /tmp, outside the repo, so its paths are absolute.
    if [ ${#affected[@]} -gt 0 ]; then
        affected_config=/tmp/chunk-affected.phpunit.xml
        app_root=$(docker exec backend pwd)
        trap 'docker exec backend rm -f "$affected_config"' EXIT
        python3 - "$app_root" "${affected[@]}" <<'PY' | docker exec -i backend sh -c "cat > $affected_config"
import re
import sys

root, tests = sys.argv[1], sys.argv[2:]
xml = open('project/phpunit.xml').read()
xml = re.sub(r'(bootstrap|cacheDirectory)="(?!/)', lambda m: f'{m.group(1)}="{root}/', xml)
xml = xml.replace('>./', f'>{root}/')
files = ''.join(f'      <file>{root}/{test}</file>\n' for test in tests)
suite = f'<testsuites>\n    <testsuite name="Affected">\n{files}    </testsuite>\n  </testsuites>'
sys.stdout.write(re.sub(r'<testsuites>.*?</testsuites>', lambda _: suite, xml, count=1, flags=re.S))
PY
        run_step "affected tests (${#affected[@]})" docker exec backend php artisan test --compact --parallel --configuration="$affected_config"
    fi
fi

exit $failed

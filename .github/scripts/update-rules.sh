#!/usr/bin/env bash
# Refreshes our copies of the upstream rule files. Run by .github/workflows/update-rules.yml.
# usage: update-rules.sh <checkout of the rule-set branch>
# Every new file is checked first; when anything looks wrong the script fails and the old copies stay.
set -euo pipefail

rule_set_dir=$(realpath "$1")
repo=${GITHUB_REPOSITORY:-RHCloud1/RHCloud-V2BX}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/new" "$work/old"

fetch() { curl -fsSL --retry 3 "$1" -o "$2"; }

# A wiped or broken upstream usually shows up as a much smaller file.
check_size() {
    local new old
    new=$(stat -c %s "$1") old=$(stat -c %s "$2")
    if ((new * 10 < old * 7)); then
        echo "::error::$(basename "$1") shrank from $old to $new bytes, keeping the old copy"
        exit 1
    fi
}

for name in geoip.dat geosite.dat; do
    fetch "https://raw.githubusercontent.com/Loyalsoldier/v2ray-rules-dat/release/$name" "$work/new/$name"
    fetch "https://raw.githubusercontent.com/Loyalsoldier/v2ray-rules-dat/release/$name.sha256sum" "$work/$name.sha256sum"
    (cd "$work/new" && sha256sum -c "$work/$name.sha256sum")
    fetch "https://github.com/$repo/releases/download/build-deps/$name" "$work/old/$name"
    check_size "$work/new/$name" "$work/old/$name"
done

for name in geoip geosite; do
    fetch "https://raw.githubusercontent.com/SagerNet/sing-$name/rule-set/$name-cn.srs" "$work/$name-cn.srs"
    if [[ $(head -c 3 "$work/$name-cn.srs") != SRS ]]; then
        echo "::error::$name-cn.srs is not a compiled rule set, keeping the old copy"
        exit 1
    fi
    check_size "$work/$name-cn.srs" "$rule_set_dir/$name-cn.srs"
done

# Everything passed: replace the copies.
if cmp -s "$work/new/geoip.dat" "$work/old/geoip.dat" && cmp -s "$work/new/geosite.dat" "$work/old/geosite.dat"; then
    echo "geoip.dat and geosite.dat are up to date"
else
    (cd "$work/new" && sha256sum geoip.dat geosite.dat > SHA256SUMS.txt)
    gh release upload build-deps -R "$repo" --clobber "$work"/new/*
    echo "geoip.dat and geosite.dat updated"
fi

cp "$work"/*.srs "$rule_set_dir/"
cd "$rule_set_dir"
if [[ -z $(git status --porcelain) ]]; then
    echo "rule-set branch is up to date"
else
    git add -A
    git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
        commit -qm "Update rule sets"
    git push -q origin HEAD:rule-set
    echo "rule-set branch updated"
fi

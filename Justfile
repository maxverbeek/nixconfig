host := `hostname`

switch *ARGS:
    git pull --rebase --autostash
    nh os switch --file . hosts.{{host}} {{ARGS}}

apply host:
    nh os switch --file . hosts.{{host}} --build-host root@{{host}} --target-host root@{{host}}

test:
    nh os test --file . hosts.{{host}}

deploy host ip:
    nixos-anywhere --target-host root@{{ip}} --store-paths \
        "$(nix-build --no-out-link -A hosts.{{host}}.config.system.build.diskoScript)" \
        "$(nix-build --no-out-link -A hosts.{{host}}.config.system.build.toplevel)"

update:
    just lockfile && just commit && just

# CI owns the server/shared pins; update laptop-only pins here,
# e.g. `just lockfile barbell`. No args = full update (rarely needed).
lockfile *INPUTS:
    git pull --rebase --autostash
    GH_TOKEN=$(gh auth token) tack update {{INPUTS}}


changes := `git diff-index HEAD .tack`

commit:
    if [ -n "{{changes}}" ]; then
    git add .tack
    git commit -m "chore(pins): update"
    else
    exit 1
    fi

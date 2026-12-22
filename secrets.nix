# agenix recipient manifest, derived from secrets/default.nix. Only read by the
# `agenix` CLI (edit/rekey time), never by the config. Run agenix from the repo
# root: `agenix -e secrets/<name>.age -i ~/.config/age/key.txt`.
let
  keys = (import ./publickeys.nix).age;
  secrets = import ./secrets;
  recipients = secret: [ keys.max ] ++ map (host: keys.${host}) (secret.hosts or [ "scopecreep" ]);
in
builtins.listToAttrs (
  map (name: {
    name = "secrets/${baseNameOf secrets.${name}.file}";
    value.publicKeys = recipients secrets.${name};
  }) (builtins.attrNames secrets)
)

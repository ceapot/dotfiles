{
  inputs,
  lib,
  ...
}:
let
  skillNames = lib.filterAttrs (_: type: type == "directory") (
    builtins.readDir "${inputs.skills}/skills"
  );

  linkSkill =
    root: name: _:
    lib.nameValuePair "${root}/${name}" {
      source = "${inputs.skills}/skills/${name}";
      recursive = true;
    };
in
{
  home.file =
    lib.mapAttrs' (linkSkill ".agents/skills") skillNames
    // lib.mapAttrs' (linkSkill ".claude/skills") skillNames;

  xdg.configFile."opencode/plugins/opencode-pstack".source = "${inputs.skills}/vendor/oc-pstack";
}

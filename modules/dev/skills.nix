{
  inputs,
  lib,
  ...
}:
let
  skillNames = lib.filterAttrs (_: type: type == "directory") (
    builtins.readDir "${inputs.skills}/skills"
  );
in
{
  home.file =
    lib.mapAttrs' (
      name: _:
      lib.nameValuePair ".agents/skills/${name}" {
        source = "${inputs.skills}/skills/${name}";
        recursive = true;
      }
    ) skillNames
    // lib.mapAttrs' (
      name: _:
      lib.nameValuePair ".claude/skills/${name}" {
        source = "${inputs.skills}/skills/${name}";
        recursive = true;
      }
    ) skillNames;

  xdg.configFile."opencode/plugins/opencode-pstack".source = "${inputs.skills}/vendor/oc-pstack";
}

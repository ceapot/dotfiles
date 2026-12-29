{ pkgs, ... }:
{
  programs.opencode = {
    enable = true;

    extraPackages = [ pkgs.nodejs ];

    cli = {
      theme = {
        name = "system";
        mode = "dark";
      };
      animations = true;
      plugins = [ "./herdr-opencode" ];
      session = {
        sidebar = "hide";
        thinking = "show";
        new_location = "launch";
        permissions = "prompt";
      };
    };

    settings = {
      mcp.servers.agentgateway = {
        type = "remote";
        url = "https://mcp.internal.reli.cc/mcp";
        oauth = false;
        headers.Authorization = "{file:~/.config/opencode/agentgateway-auth}";
      };
      plugins = [
        "@dietrichgebert/ponytail"
        "@vectorize-io/hindsight-coding-agents"
      ];
    };
  };

  home.file.".hindsight/coding-agent.json".text = builtins.toJSON {
    apiUrl = "https://hindsight.internal.reli.cc";
    bankId = "bank";
    dynamicBankId = false;
    autoUpdate = false;
  };
}

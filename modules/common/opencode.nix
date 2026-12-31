{ pkgs, ... }:
let
  askRule = action: {
    inherit action;
    resource = "*";
    effect = "ask";
  };

  askVaultWrites = map askRule [
    "agentgateway_silverbullet_create-note"
    "agentgateway_silverbullet_edit-note"
    "agentgateway_silverbullet_delete-note"
  ];

  denyRule = action: resource: {
    inherit action resource;
    effect = "deny";
  };

  secretPaths = [
    "$HOME/.ssh/*"
    "$HOME/.kube/*"
    "$HOME/.talos/*"
    "$HOME/.config/sops/*"
    "$HOME/.gnupg/*"
    "$HOME/.config/opencode/agentgateway-auth"
    "$HOME/.config/opencode/agentgateway-auth*"
  ];

  secretReadDenies = map (denyRule "read") secretPaths;

  secretEditDenies = map (denyRule "edit") secretPaths;

  permissions = askVaultWrites ++ secretReadDenies ++ secretEditDenies;

  deniedShell = [
    "sudo *"
    "rm -rf /"
    "rm -rf /*"
    "git push *--force*"
    "git push -f*"
    "git push --force*"
    "git reset --hard*"
    "gh pr merge"
    "gh pr merge *"
    "kubectl create *"
    "kubectl apply *"
    "kubectl delete *"
    "kubectl edit *"
    "kubectl patch *"
    "kubectl scale *"
    "kubectl replace *"
    "kubectl drain *"
    "kubectl cordon *"
    "kubectl uncordon *"
    "kubectl rollout restart *"
    "kubectl annotate *"
    "kubectl label *"
    "helm install *"
    "helm upgrade *"
    "helm uninstall *"
    "helm rollback *"
    "flux delete *"
    "flux suspend *"
    "flux resume *"
    "flux bootstrap *"
    "talosctl reset *"
    "talosctl upgrade *"
    "talosctl apply-config *"
    "talosctl bootstrap *"
    "talosctl etcd *"
  ];

  deniedReads = [
    "read:*/.ssh/*"
    "read:*/.kube/*"
  ];

  deniedMcpTools = [
    "agentgateway_flux_apply_kubernetes_manifest"
    "agentgateway_flux_delete_kubernetes_resource"
    "agentgateway_flux_patch_kubernetes_resource"
    "agentgateway_flux_install_flux_instance"
    "agentgateway_flux_suspend_flux_reconciliation"
    "agentgateway_github_merge_pull_request"
    "agentgateway_github_delete_file"
    "agentgateway_github_create_repository"
    "agentgateway_github_fork_repository"
    "agentgateway_github_actions_run_trigger"
    "agentgateway_truenas_call_method"
  ];

  policyRule = resource: {
    action = "tool.use";
    inherit resource;
    effect = "deny";
  };

  shellPolicy = command: policyRule ("shell:" + command);

  mcpPolicy = tool: policyRule (tool + ":*");

  shellPolicies = map shellPolicy deniedShell;

  readPolicies = map policyRule deniedReads;

  mcpPolicies = map mcpPolicy deniedMcpTools;

  policies = shellPolicies ++ readPolicies ++ mcpPolicies;
in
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
      inherit permissions policies;
    };
  };

  home.file.".hindsight/coding-agent.json".text = builtins.toJSON {
    apiUrl = "https://hindsight.internal.reli.cc";
    bankId = "bank";
    dynamicBankId = false;
    autoUpdate = false;
  };
}

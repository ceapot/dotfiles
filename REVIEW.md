# Review guidelines

What failure means here: a broken or mis-evaluating NixOS or home-manager activation on `desktop` or `laptop` — wrong packages, options, or module wiring. Merging to `main` deploys nothing until the owner runs `os`/`hm`, but activation breakage is still blocking. Also treat as blocking: any change to `system.stateVersion`/`home.stateVersion`, deletion or overwrite of `hosts/*/hardware-configuration.nix`, or changing the NVIDIA channel in `hosts/desktop/nvidia.nix` (a deliberate workaround).

- Every behavior claim needs file+line evidence (`path:line`). If you cannot point at it, say so instead of guessing.
- Flag patterns, not one-offs: a workaround repeated across modules or hosts is a root-cause problem. One unusual line may be intentional — check the vault's "Why / history" before calling it wrong.
- Skip `flake.lock`, generated files, and anything CI already checks (`nixfmt`, `nix flake check`, `deadnix`, `statix`). Do not repeat CI findings.
- Cap nits at five; correctness and safety come before style.
- Do not change CI, Renovate, or PR rules in a review — hand those to the owner.
- No code comments: rationale goes in the vault, not in `.nix` files.

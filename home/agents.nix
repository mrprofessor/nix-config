{ config, pkgs, ... }:

{
  # Shared agent-facing files.
  #
  # Human-authored guidance lives under home/agents/ so agent CLIs share one
  # source. Tool-specific runtime state stays in each tool's own config dir
  # (never managed here).
  home.file = {
    # Canonical guidance home (~/.agents).
    # ~/.claude/CLAUDE.md is handled by claude-code.nix's memory.source,
    # since Claude Code has no user-level AGENTS.md location.
    ".agents/AGENTS.md".source = ./agents/AGENTS.md;
  };
}

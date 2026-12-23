# Shell history in a SQLite database, with search by directory, host, session and exit code.
# - Local only by default: a consumer re-declares this wrapper with its own `sync_address`
# - Hooked into the shell by the zsh wrapper
{...}: {
  flake.wrappers.atuin = {wlib, ...}: {
    imports = [wlib.wrapperModules.atuin];

    settings = {
      update_check = false; # updates come from the package, not from atuin itself
      auto_sync = true; # a no-op without a server, so a consumer only has to add the address
      sync_frequency = "5m";

      style = "compact";
      inline_height = 20; # opens below the prompt instead of taking over the whole terminal
      show_preview = true; # the full command when it's too long for one line
      enter_accept = true; # Enter runs the pick, Tab puts it on the command line to edit first

      filter_mode_shell_up_key_binding = "session"; # Up: this shell's own commands first, Ctrl-R cycles the wider filters
      workspaces = true; # inside a git repo, a filter mode for the whole repo, not just the current directory
      search_mode = "fuzzy";

      # Kept out of the database (and the sync), on top of the built-in secret patterns
      history_filter = [
        "^ " # a command typed with a leading space, the same convention as HIST_IGNORE_SPACE
      ];
    };
  };
}

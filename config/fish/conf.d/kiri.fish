# 霧 KIRI — fish: palette syntax colours, transient prompt (prompt in functions/fish_prompt.fish).
# Linked into ~/.config/fish/conf.d by install.sh; runs before ~/.config/fish/config.fish.
status is-interactive; or return

# finished prompts collapse to "❯ command" in the scrollback (fish ≥ 4.1)
set -g fish_transient_prompt 1
# the pure prompt package adds its own blank line before every prompt; ours spaces itself
functions -q _pure_prompt_new_line; and functions -e _pure_prompt_new_line

# syntax colours while typing: ink-and-paper, colour only where it means something
set -g fish_color_command        e8e4dc            # washi
set -g fish_color_keyword        e8e4dc --italics
set -g fish_color_param          b8b9bd            # silver
set -g fish_color_option         8b8d93            # stone
set -g fish_color_quote          a9bba3            # moss, lifted
set -g fish_color_redirection    8a9bb0
set -g fish_color_end            8b8d93
set -g fish_color_operator       8b8d93
set -g fish_color_escape         c9a66b            # gold
set -g fish_color_comment        62646a --italics  # ash
set -g fish_color_error          d0583f            # shu: unknown command
set -g fish_color_valid_path     --underline
set -g fish_color_autosuggestion 4f5157            # a faint ghost of the rest
set -g fish_color_search_match   --background=2f3035
set -g fish_color_selection      e8e4dc --background=2f3035
set -g fish_color_cancel         62646a
set -g fish_pager_color_prefix                e8e4dc --bold
set -g fish_pager_color_completion            b8b9bd
set -g fish_pager_color_description           62646a
set -g fish_pager_color_progress              62646a
set -g fish_pager_color_selected_background   --background=26272b
set -g fish_pager_color_selected_prefix       e8e4dc --bold
set -g fish_pager_color_selected_completion   e8e4dc

# git status in the prompt: compact, no colour noise
set -g __fish_git_prompt_showdirtystate 1
set -g __fish_git_prompt_showuntrackedfiles 1
set -g __fish_git_prompt_showupstream informative
set -g __fish_git_prompt_char_dirtystate '✱'
set -g __fish_git_prompt_char_stagedstate '+'
set -g __fish_git_prompt_char_untrackedfiles '?'
set -g __fish_git_prompt_char_upstream_ahead '↑'
set -g __fish_git_prompt_char_upstream_behind '↓'
set -g __fish_git_prompt_char_upstream_prefix ' '
set -g __fish_git_prompt_char_cleanstate ''

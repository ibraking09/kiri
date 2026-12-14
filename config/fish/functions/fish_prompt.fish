# 霧 KIRI — prompt
#
#   ~/desktop-project   main ✱  ·  4.2s  ·  exit 1
#   ❯
#
# Line one: folder (washi), git branch and state (stone), how long the last command
# took if over 2 s, its exit code if it failed (shu). Line two: the ❯, vermilion after
# a failure. Once a command runs, its prompt collapses to "❯ command" (transient).
function fish_prompt
    set -l codes $pipestatus
    set -l last $codes[-1]
    set -l mark (set_color e8e4dc)
    test $last -ne 0; and set mark (set_color d0583f)

    if contains -- --final-rendering $argv
        echo -n -s (set_color 62646a) '❯ ' (set_color normal)
        return
    end

    # a blank line between the previous output and a new prompt (not on the first one)
    if set -q __kiri_prompt_shown
        echo
    end
    set -g __kiri_prompt_shown 1

    set -l parts (set_color e8e4dc)(prompt_pwd --full-length-dirs 2 --dir-length 3)
    if set -l git (fish_git_prompt '%s' 2>/dev/null); and test -n "$git"
        set -a parts (set_color 8b8d93)' '$git
    end
    if set -q VIRTUAL_ENV
        set -a parts (set_color 8b8d93)' '(path basename $VIRTUAL_ENV)
    end
    if test "$CMD_DURATION" -gt 2000 2>/dev/null
        set -l s (math --scale 1 $CMD_DURATION / 1000)
        test $CMD_DURATION -ge 60000; and set s (math --scale 0 $CMD_DURATION / 60000)'m '(math --scale 0 $CMD_DURATION / 1000 % 60)
        set -a parts (set_color 62646a)'·  '(set_color 8b8d93)$s's'
    end
    if test $last -ne 0
        set -a parts (set_color 62646a)'·  '(set_color d0583f)'exit '(string join '|' $codes)
    end

    echo -s (string join '   ' $parts) (set_color normal)
    echo -n -s $mark '❯ ' (set_color normal)
end

# Two lines: where I am and the git state, then the command.
#
#   ~/bmct/materials (main ⇡1 +2 !3 ?1) 12s [1]
#   ❯
#
# ⇡ ahead  ⇣ behind  + staged  ! modified  ? untracked  = conflict
set -g __fish_git_prompt_show_informative_status 1
set -g __fish_git_prompt_showuntrackedfiles 1
set -g __fish_git_prompt_showcolorhints 1
set -g __fish_git_prompt_char_stateseparator ''
set -g __fish_git_prompt_char_upstream_ahead ' ⇡'
set -g __fish_git_prompt_char_upstream_behind ' ⇣'
set -g __fish_git_prompt_char_stagedstate ' +'
set -g __fish_git_prompt_char_dirtystate ' !'
set -g __fish_git_prompt_char_untrackedfiles ' ?'
set -g __fish_git_prompt_char_invalidstate ' ='
set -g __fish_git_prompt_char_cleanstate ''
set -g __fish_git_prompt_color_branch magenta
set -g __fish_git_prompt_color_stagedstate green
set -g __fish_git_prompt_color_dirtystate yellow
set -g __fish_git_prompt_color_invalidstate red

function fish_prompt
    set -l code $status
    set -l ms $CMD_DURATION

    # narrow pane: shorten the path and the branch
    set -l dir (prompt_pwd -d 0)
    set -g __fish_git_prompt_shorten_branch_len 60
    if test $COLUMNS -lt 100
        set dir (prompt_pwd -d 1 -D 2)
        set __fish_git_prompt_shorten_branch_len 24
    end

    echo
    # user@host only over SSH
    set -q SSH_TTY; and echo -ns (set_color yellow) (prompt_login) ' '
    echo -ns (set_color blue) $dir (set_color normal) (fish_git_prompt)
    test "$ms" -ge 5000 2>/dev/null; and echo -ns (set_color brblack) ' ' (math -s0 $ms / 1000)s
    test $code -ne 0; and echo -ns (set_color red) " [$code]"
    echo

    set_color (test $code -eq 0; and echo green; or echo red)
    echo -n '❯ '
    set_color normal
end

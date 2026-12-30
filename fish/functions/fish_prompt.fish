function fish_prompt
    set -l last $status
    set -q nagi_accent; or set -l nagi_accent f49f71
    set -q nagi_accent2; or set -l nagi_accent2 e2ea86
    set -q nagi_on_accent; or set -l nagi_on_accent 1d1511
    set -q nagi_surface; or set -l nagi_surface 32231b
    set -q nagi_fg; or set -l nagi_fg f1e9e4

    # pill helper: left cap, text, right cap
    function __nagi_pill -a bg fg text
        set_color $bg; printf '\ue0b6'
        set_color -b $bg $fg; printf '%s' $text
        set_color -b normal $bg; printf '\ue0b4'
        set_color normal
    end

    echo
    __nagi_pill $nagi_accent $nagi_on_accent "><> $USER@"(prompt_hostname)
    printf ' '
    __nagi_pill $nagi_surface $nagi_fg (prompt_pwd)
    set -l branch (command git branch --show-current 2>/dev/null)
    if test -n "$branch"
        printf ' '
        __nagi_pill $nagi_surface $nagi_accent2 " $branch"
    end
    echo
    if test $last -ne 0
        set_color $fish_color_error
        printf '%s ' $last
    else
        set_color $nagi_accent
    end
    printf '❯ '
    set_color normal
end

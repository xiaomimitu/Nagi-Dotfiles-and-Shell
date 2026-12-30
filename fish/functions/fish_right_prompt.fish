function fish_right_prompt
    set_color $fish_color_comment
    if test "$CMD_DURATION" -gt 2000
        printf '%ss  ' (math -s1 $CMD_DURATION / 1000)
    end
    date +%H:%M
    set_color normal
end

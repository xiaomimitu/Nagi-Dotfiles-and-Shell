function fish_greeting
    if command -q fastfetch
        fastfetch
    else
        set_color $nagi_accent
        echo '   ><(((º>    welcome back'
        set_color normal
    end
end

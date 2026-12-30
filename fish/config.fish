# nagi fish rice. Colours come from conf.d/nagi-colors.fish (made by nagi-theme).
fish_add_path ~/.local/bin

if status is-interactive
    abbr -a g git
    abbr -a gs 'git status'
    abbr -a gc 'git commit'
    abbr -a gp 'git push'
    abbr -a .. 'cd ..'
    abbr -a v nvim
    abbr -a theme nagi-theme

    if test -f /etc/NIXOS
        abbr -a rebuild 'sudo nixos-rebuild switch'
        abbr -a search 'nix search nixpkgs'
    else if command -q pacman
        abbr -a up 'sudo pacman -Syu'
        abbr -a in 'sudo pacman -S'
        abbr -a search 'pacman -Ss'
    end

    if command -q eza
        alias ls 'eza --icons --group-directories-first'
        alias ll 'eza -la --icons --git'
    end
end

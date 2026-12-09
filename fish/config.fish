if status is-interactive
    # Starship custom prompt
    command -v starship &> /dev/null && starship init fish | source

    # Direnv + Zoxide
    command -v direnv &> /dev/null && direnv hook fish | source
    command -v zoxide &> /dev/null && zoxide init fish --cmd cd | source

    # Better ls
    command -v eza &> /dev/null && alias ls='eza --icons --group-directories-first -1'

    # Abbrs
    abbr lg 'lazygit'
    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log'
    abbr gs 'git status'
    abbr gst 'git stash'
    abbr gsp 'git stash pop'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gsm 'git switch main'
    abbr gb 'git branch'
    abbr gbd 'git branch -d'
    abbr gco 'git checkout'
    abbr gsh 'git show'

    abbr l 'ls'
    abbr ll 'ls -l'
    abbr la 'ls -a'
    abbr lla 'ls -la'

    # Custom colours
    cat ~/.local/state/caelestia/sequences.txt 2> /dev/null

    # For jumping between prompts in foot terminal
    function mark_prompt_start --on-event fish_prompt
        echo -en "\e]133;A\e\\"
    end

    # Custom fish config
    set -q XDG_CONFIG_HOME && set -l cConf $XDG_CONFIG_HOME/caelestia || set -l cConf $HOME/.config/caelestia
    source $cConf/user-config.fish 2> /dev/null
end


    # ==========================================
    # MERGED FROM BASHRC: SYSTEM PATH & ALIASES
    # ==========================================
    fish_add_path "$HOME/.local/bin"

    alias grep="grep --color=auto"
    alias sl="ls --color=auto"
    alias rm="safe-rm"
    alias amongus="bash /home/kin/geometrydash.sh"
    alias glass_cava="bash /home/kin/glasscava.sh"
    alias ttyglass="kitty -o background_opacity=0 tty-clock -c"
    alias matrix="unimatrix -s 100"
    alias matrixo="echo tangina"
    alias ricehelp="cat .config/help.txt"
    alias install="yay -S"
    alias installroblox="flatpak install org.vinegarhq.Sober"
    alias whatisthedate="echo The date is (date)"
    alias spacetheme="caelestia shell wallpaper set ~/Pictures/Wallpapers/extracted_space.png && mpvpaper -o '--hwdec=auto-safe --vo=gpu --loop --no-audio' eDP-1 ~/Pictures/travel_space.mp4 && cd ~"
    alias gemini="aichat"
    alias fixeveryerror="echo 'finding every error...'; sleep 11;  echo 'sucessfully fixed'"
function fish_preexec --description "Intercept dangerous commands"
    set -l cmd (string lower (string trim -- $argv))

    if string match -r '.*rm\s+-[a-z]*r[a-z]*f[a-z]*\s+/\*?.*' $cmd
        or string match -r '^sudo\s+su(\s+.*)?$' $cmd
        or string match -r '^su$' $cmd
        
        echo -e "\n\033[1;31m[!] CRITICAL SYSTEM BLOCK:\033[0m"
        echo -e "\033[0;32mHyprland Protected Environment:\033[0m Destructive command intercepted."
        echo -e "Aborting execution to save the rice. Nice try!\n"

        if type -q paplay
            paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga >/dev/null 2>&1 &
        else if type -q speaker-test
            speaker-test -t pink -l 1 -p 1 >/dev/null 2>&1 &
        end

        commandline -r ""
        return 11
    end
end

function fish_command_not_found
    echo "error : unknown command: Command '$argv[1]' not found"
    speak error-command-$argv[1]-is-not-found &
    disown
end



































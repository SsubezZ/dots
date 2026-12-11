export PATH=$HOME/bin:/usr/local/bin:$PATH

white="\033[37m"
red="\033[31m"
blue="\033[34m"
cyan="\033[36m"
bold="\[$(tput bold)\]"
reset="\[$(tput sgr0)\]"

username_color="${reset}${bold}${cyan}\$([[ \${EUID} == 0 ]] && echo \"${red}\")"
at_color=$reset$bold$white
er_color=$reset$bold$red
host_color=${reset}${bold}${cyan}
directory_color=$reset$blue
etc_color=$reset$white
on_error="\$(if [ \$? -ne 0 ]; then echo \"${etc_color}[${er_color}X${etc_color}]─\"; fi)"
symbol="${reset}${white}$(if [[ ${EUID} == 0 ]]; then echo '#'; else echo '$'; fi)"
PS1="
${etc_color}┌─${on_error}["
PS1+="${username_color}\u"
#PS1+="${at_color}@";
#PS1+="${host_color}\h"
PS1+="${etc_color}]─["
PS1+="${directory_color}\w"
PS1+="${etc_color}]\n└───▶ "
# PS1+="${symbol}${reset} "
PS1+="${reset}"

source /home/subez/.aliases

_fzf_pkg_args=(
  --multi
  --preview-label='alt-p: toggle description, alt-j/k: scroll, tab: multi-select, F11: maximize'
  --preview-label-pos='bottom'
  --preview-window 'down:65%:wrap'
  --bind 'alt-p:toggle-preview'
  --bind 'alt-d:preview-half-page-down,alt-u:preview-half-page-up'
  --bind 'alt-k:preview-up,alt-j:preview-down'
)

pkg_install() {
  local query="$1"
  local pkg_names
  local fzf_args=("${_fzf_pkg_args[@]}" --preview 'yay -Sii {1}' --color 'pointer:green,marker:green')

  pkg_names=$(yay -Slq | fzf "${fzf_args[@]}" --query="$query")

  if [[ -n "$pkg_names" ]]; then
    echo "$pkg_names" | tr '\n' ' ' | xargs yay -S --noconfirm
  fi
}

pkg_uninstall() {
  local query="$1"
  local pkg_names
  local fzf_args=("${_fzf_pkg_args[@]}" --preview 'yay -Qi {1}' --color 'pointer:red,marker:red')

  pkg_names=$(yay -Qqe | fzf "${fzf_args[@]}" --query="$query")

  if [[ -n "$pkg_names" ]]; then
    echo "$pkg_names" | tr '\n' ' ' | xargs yay -Rns --noconfirm
  fi
}

_pkg_install_completion() {
  COMPREPLY=($(compgen -W "$(yay -Slq)" -- "${COMP_WORDS[1]}"))
}
complete -F _pkg_install_completion pkg_install

_pkg_uninstall_completion() {
  COMPREPLY=($(compgen -W "$(yay -Qqe)" -- "${COMP_WORDS[1]}"))
}
complete -F _pkg_uninstall_completion pkg_uninstall

slowfetch() {
  bash -c '
    stty -echo
    trap "stty echo" EXIT

    script -q -c "fastfetch --config \"$HOME/.config/fastfetch/for_shell.jsonc\"" /dev/null |
    while IFS= read -r -d "" -n1 char; do
      printf "%s" "$char"
      sleep 0.0005
    done
  '
}
# if [[ ${EUID} != 0 ]]; then slowfetch; fi
fastfetch --config "$HOME/.config/fastfetch/for_shell.jsonc"

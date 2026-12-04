# ~/.zshrc file for zsh interactive shells.
# see /usr/share/doc/zsh/examples/zshrc for examples
setopt autocd              # change directory just by typing its name
# setopt correct            # auto correct mistakes
setopt interactivecomments # allow comments in interactive mode
setopt magicequalsubst     # enable filename expansion for arguments of the form ‘anything=expression’
setopt nonomatch           # hide error message if there is no match for the pattern
setopt notify              # report the status of background jobs immediately
setopt numericglobsort     # sort filenames numerically when it makes sense
setopt promptsubst         # enable command substitution in prompt


# oh-my-zsh stuff
export ZSH="$HOME/.oh-my-zsh"

if (( EUID == 0)) ;then
	unset ZSH
fi

# plugins
plugins=(
	fzf
	virtualenv
	zsh-autosuggestions
	zsh-interactive-cd
	colored-man-pages
	bob
	git-prompt
)

# add user completion functions before compinit runs.
fpath=(
	"$HOME/.zsh.d"
	"$HOME/.local/share/zsh/site-functions"
	$fpath
)

# load oh my zsh for non-root shells where it is enabled.
if [[ -n "$ZSH" && -r "$ZSH/oh-my-zsh.sh" ]]; then
	mkdir -p "$HOME/.config/zsh"
	export ZSH_COMPDUMP="$HOME/.config/zsh/zcompdump"
	source "$ZSH/oh-my-zsh.sh"
fi

# LS_COLORS theme
# Source: https://github.com/sharkdp/vivid/
# or simply: pacman -S vivid
if command -v vivid >/dev/null 2>&1; then
	export LS_COLORS="$(vivid generate snazzy)"
fi

WORDCHARS=${WORDCHARS//\/} # don't consider certain characters part of the word

# hide EOL sign ('%')
PROMPT_EOL_MARK=""

# configure key keybindings
bindkey -e                                        # emacs key bindings
# up/down search history using the text already typed.
zmodload zsh/terminfo
[[ -n "${terminfo[kcuu1]}" ]] && bindkey "${terminfo[kcuu1]}" history-beginning-search-backward
[[ -n "${terminfo[kcud1]}" ]] && bindkey "${terminfo[kcud1]}" history-beginning-search-forward

bindkey ' ' magic-space                           # do history expansion on space
bindkey '^U' backward-kill-line                   # ctrl + U
bindkey '^[[3;5~' kill-word                       # ctrl + Supr
bindkey '^[[3~' delete-char                       # delete
bindkey '^[[1;5C' forward-word                    # ctrl + ->
bindkey '^[[1;5D' backward-word                   # ctrl + <-
bindkey '^[[5~' beginning-of-buffer-or-history    # page up
bindkey '^[[6~' end-of-buffer-or-history          # page down
bindkey '^[[H' beginning-of-line                  # home
bindkey '^[[F' end-of-line                        # end
bindkey '^[[Z' undo                               # shift + tab undo last action

# custom completion settings, shamelessly stolen from https://github.com/gh0stzk/dotfiles
# props to him!
# also completion initialization fallback for shells not initialized by oh my zsh.
if [[ -z "$ZSH" || ! -r "$ZSH/oh-my-zsh.sh" ]]; then
	autoload -Uz compinit
	zmodload zsh/datetime
	mkdir -p "$HOME/.config/zsh"
	if [[ ! -e "$HOME/.config/zsh/zcompdump" ]] || (( EPOCHSECONDS - $(stat -c %Y "$HOME/.config/zsh/zcompdump" 2>/dev/null || echo 0) > 86400 )); then
		compinit -d "$HOME/.config/zsh/zcompdump"
	else
		compinit -C -d "$HOME/.config/zsh/zcompdump"
	fi
fi

autoload -Uz vcs_info

# completion menu
# highlight the currently selected completion candidate
zle_highlight+=(region:bg=#eadab1)

zstyle ':completion:*' verbose true
zstyle ':completion:*:warnings' format "%B%F{red}No matches for:%f %F{white}%d%b"
zstyle ':completion:*:descriptions' format '%F{yellow}[-- %d --]%f'
zstyle ':vcs_info:*' formats ' %B%s-[%F{blue}%f %F{yellow}%b%f]-'
zstyle ':completion:*' matcher-list \
	'm:{a-zA-Z}={A-Za-z}' \
	'+r:|[._-]=* r:|=*' \
	'+l:|=*'
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# completion menu
zstyle ':completion:*:*:*:*:*' menu select
	zstyle ':completion:*' auto-description 'specify: %d'
	zstyle ':completion:*' completer _expand _complete
	zstyle ':completion:*' format 'Completing %d'
	zstyle ':completion:*' group-name ''
	#  zstyle ':completion:*' list-colors '' -- retarded me
	zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
	#  zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
	zstyle ':completion:*' rehash true
	zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
	zstyle ':completion:*' use-compctl false
	zstyle ':completion:*' verbose true
	zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'
	zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'

# history configurations
HISTFILE=~/.zsh_history
HISTSIZE=1000
SAVEHIST=2000
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_verify            # show command with history expansion to user before running it
#setopt share_history         # share command history data

# force zsh to show the complete history
alias history="history 0"

# configure `time` format
TIMEFMT=$'\nreal\t%E\nuser\t%U\nsys\t%S\ncpu\t%P'

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# add a blank line between commands and prompts.
NEWLINE_BEFORE_PROMPT=yes

# for really long paths, this bullshit:
prompt_compact_path() {
	local path="${PWD/#$HOME/~}"
	local -a parts
	parts=("${(@s:/:)path}")
	local count=${#parts}
		local keep=3
		if (( count <= keep + 1 )); then
			print -r -- "$path"
			return
		fi

		local result="${parts[1]}"
		for (( i = 2; i <= count - keep; i++ )); do
			result+="/${parts[i][1]}"
		done

		for (( i = count - keep + 1; i <= count; i++ )); do
			result+="/${parts[i]}"
		done

		print -r -- "$result"
}

# prompt
autoload -Uz colors
colors

# PROMPT_USER_HOST='%F{#ff7b72}' -- naaah
PROMPT_USER_HOST='%{%F{203}%}'
PROMPT_DIR='%F{#79c0ff}'
PROMPT_BRACKET='%F{#f2cc60}'
PROMPT_SUCCESS='%F{#20f040}'
PROMPT_ERROR='%F{#f62324}'
PROMPT_LAMBDA='%F{#eadab1}λ'
PROMPT_BOLD='%B'
PROMPT_EBOLD='%b'
PROMPT_RESET='%f'

if (( EUID == 0 )); then
	# keep the raw background escape zero-width for zsh's prompt layout.
	PROMPT_LAMBDA=$'%B%{\e[48;2;246;35;36m%}%F{#ffffff}λ%b%{\e[49m%}%f'
else
	PROMPT_LAMBDA='%B%F{#eadab1}λ%b%f'
fi

# exit status is captured at the start of precmd, before any other commands.

# huge ass prompt definition
PROMPT='${PROMPT_BOLD}${PROMPT_BRACKET}[${PROMPT_USER_HOST}%n@%m ${PROMPT_DIR}$(prompt_compact_path)${PROMPT_RESET}${PROMPT_BRACKET}] ${PROMPT_STATUS}${PROMPT_BRACKET}${PROMPT_EBOLD} ${PROMPT_LAMBDA}${PROMPT_RESET} '

# update status, title, spacing, and vcs information before each prompt.
# capture $? before running any other commands.
precmd() {
	local previous_status=$?

	if (( previous_status == 0 )); then
		PROMPT_STATUS="${PROMPT_SUCCESS}(${previous_status})"
	else
		PROMPT_STATUS="${PROMPT_ERROR}(${previous_status})"
	fi

	# OSC 0 title; st and xterm-compatible terminals support this.
	case "$TERM" in
		xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty|st*)
		local venv_title=""
		[[ -n "$VIRTUAL_ENV" ]] && venv_title="($(basename -- "$VIRTUAL_ENV")) "
		print -Pn -- $'\e]0;'"${venv_title}"'%n@%m: %~'$'\a'
		;;
	esac

	# print a new line before the prompt, except before the first prompt.
	if [[ "$NEWLINE_BEFORE_PROMPT" == yes ]]; then
		if [[ -z "$_NEW_LINE_BEFORE_PROMPT" ]]; then
			_NEW_LINE_BEFORE_PROMPT=1
		else
			print
		fi
	fi

	vcs_info
}

#==============================================================================
#======== are there basic utils replacements in this system? ==================
#==============================================================================

# check if a command exists in $PATH
has_cmd() {
    (( $+commands[$1] ))
}

# if eza exists in $PATH, go with it
if has_cmd eza; then
	alias ls='eza -l --color=auto --group-directories-first' # all this redundancy
	alias l='eza -l --color=auto --group-directories-first' # is for typos,
	alias ll='eza -lh --color=auto --group-directories-first' # scientifically proven to work
	alias la='eza -la --color=auto --group-directories-first'
	alias lt='eza --tree --color=auto --group-directories-first'
else
	# at least use GNU ls color support right?
	if command ls --color=auto -d . >/dev/null 2>&1; then
		alias ls='ls -l --color=auto'
	fi

	alias l='ls -l -F'
	alias ll='ls -lh'
	alias la='ls -A'
fi

# if bat || batcat exists in $PATH, go with either
if has_cmd bat; then
	alias cat='bat --paging=never --style=plain'
elif has_cmd batcat; then
	alias cat='batcat --paging=never --style=plain'
fi

# if fdfind exists in $PATH, go with it. (i never install it lmao)
if has_cmd fd; then
	:
elif has_cmd fdfind; then
	alias fd='fdfind'
fi

# use dircolors only as a fallback; vivid's LS_COLORS first
if ! command -v vivid >/dev/null 2>&1 && has_cmd dircolors; then
	if [[ -r ~/.dircolors ]]; then
		eval "$(dircolors -b ~/.dircolors)"
	else
		eval "$(dircolors -b)"
	fi
fi

# fix colors for world-writable directories.
export LS_COLORS="${LS_COLORS:+${LS_COLORS}:}ow=30;44"
# reapply after LS_COLORS is finalized so completion receives the current one.
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# enable colors for common utilities
if has_cmd grep; then
	alias grep='grep --color=auto'
fi

if has_cmd diff; then
	alias diff='diff --color=auto'
fi

if has_cmd ip; then
	alias ip='ip --color=auto'
fi

# less and man color support
if has_cmd less; then
	export LESS_TERMCAP_mb=$'\E[1;31m'
	export LESS_TERMCAP_md=$'\E[1;36m'
	export LESS_TERMCAP_me=$'\E[0m'
	export LESS_TERMCAP_so=$'\E[01;33m'
	export LESS_TERMCAP_se=$'\E[0m'
	export LESS_TERMCAP_us=$'\E[1;32m'
	export LESS_TERMCAP_ue=$'\E[0m'
fi

# vvvvvvvv let's deprecate this vvvvvvvvv
# some more ls/eza aliases
# if command -v eza >/dev/null 2>&1; then
# 	alias ll='eza -l'
# 	alias la='eza -A'
# 	alias l='eza -F'
# else
# 	alias ll='ls -l'
# 	alias la='ls -A'
# 	alias l='ls -F'
# fi

# ==============================================================================
# ======= unconditional aliases ================================================
# ==============================================================================

# clanker
alias qwen='ollama launch claude --model qwen3.5:4b'

alias vim='nvim'
alias e='nvim'
alias rcp='rsync -a --progress --stats '
alias fd='fdfind'
alias gs='git status'
alias ga='git add'
alias gp='git pull'
alias commit='git commit -S -a'


# enable auto-suggestions based on the history
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
	. /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
	# change suggestion color
	ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#999'
fi

# enable command-not-found if installed
if [ -f /etc/zsh_command_not_found ]; then
	. /etc/zsh_command_not_found
fi

command_not_found_handler() {
	printf "%s? Whatcha mean?\n" "$1" >&2
	return 127
}

# ==============================================================================
# ============================ CUSTOM FUNCTIONS ================================
# ==============================================================================
# maybe i should abstract all of this bullshit into another file?

function fzf-lovely(){
	if [ "$1" = "h" ]; then
		fzf -m --reverse --preview-window down:20 --preview '[[ $(file --mime {}) =~ binary ]] &&
			echo {} is a binary file ||
			(bat --style=numbers --color=always {} ||
			highlight -O ansi -l {} ||
			coderay {} ||
			rougify {} ||
			cat {}) 2> /dev/null | head -500'
	else
		fzf -m --preview '[[ $(file --mime {}) =~ binary ]] &&
			echo {} is a binary file ||
			(bat --style=numbers --color=always {} ||
			highlight -O ansi -l {} ||
			coderay {} ||
			rougify {} ||
			cat {}) 2> /dev/null | head -500'
	fi
}

function settarget() {
	if [ -z "$1" ]; then
		echo "Usage: settarget <IPv4_address>"
		return 1
	fi
	export TARGET="$1"
	echo "TARGET set to '$TARGET'"
}

function htbferox() {
	if [ -z "$1" ]; then
		echo "Usage: htbferox <full-url>"
		return 1
	fi

	TARGET="$1"
	WORDLIST="/usr/share/seclists/Discovery/Web-Content/directory-list-2.3-small.txt"
	THREADS=20
	DEPTH=3

	echo "[*] Starting feroxbuster on $TARGET ..."
	OUTPUT_FILE="$(basename "$TARGET" | tr '/' '_').log"
	feroxbuster --url "$TARGET" --wordlist "$WORDLIST" --depth "$DEPTH" --threads "$THREADS" --quiet -o "$OUTPUT_FILE"

	echo "[*] Checking for 403/401 responses..."
	# Extract URLs with 403/401
	grep -E "\s(403|401)\s" ferox-initial.log | awk '{print $2}' | while read -r url; do
	echo "[!] Found protected URL: $url"
	echo "[*] Trying common bypass tricks..."

	for bypass in "/." "/..;/" "%2e/" "%2e%2e/" "/%2e%2e/" "/%20/" "/%09/" "//" "/./"; do
		try_url="${url}${bypass}"
		echo "[*] Testing $try_url"
		curl -sk -o /dev/null -w "%{http_code} %{url_effective}\n" "$try_url" | grep -E "200|301|302"
	done
done

echo "[✓] Initial scan + bypass attempts complete."
}

# fetch a PR and create a local branch pr-N
fetchpr() {
	local n="$1"
	if ! command -v git >/dev/null 2>&1; then
		echo "Error: git not detected in your system, install it with pacman -S git"
		return 127
	fi

	if [[ ! "$n" =~ ^[0-9]+$ ]]; then
		echo "Usage: fetchpr <PR-number>"
		return 1
	fi

	if ! git rev-parse --is-inside-work-tree &>/dev/null; then
		echo "Error: Not inside a Git repository."
		return 1
	fi

	if git show-ref --verify --quiet "refs/heads/pr-$n"; then
		echo "Error: Branch pr-$n already exists."
		return 1
	fi

	git fetch origin "pull/$n/head:pr-$n" &&
		git switch "pr-$n"
}

# source and export a buncha stuffs
source /usr/share/fzf/key-bindings.zsh
source /usr/share/fzf/completion.zsh
export PATH="$PATH:/opt/nvim-linux-x86_64/bin"
export PATH="$PATH:$HOME/.local/bin"
export EDITOR="$(command -v nvim)"
export GPG_TTY=$(tty)
export SSH_AUTH_SOCK=$(gpgconf --list-dirs agent-ssh-socket)

# testing clanker stuffs
export ANTHROPIC_BASE_URL="http://127.0.0.1:11434"
export ANTHROPIC_AUTH_TOKEN="ollama"
export ANTHROPIC_API_KEY=""
export CLAUDE_CODE_AUTO_MODE_SERVER=0
export CLAUDE_CODE_AUTO_MODE_MODEL='qwen3.5:4b'

# more clanker bullshit
export PATH="$HOME/.opencode/bin:$PATH"

# directx compiler
export PATH="$HOME/Applications/dxc-linux/bin:$PATH"

# Rust (exclude root, my man did nuffin wrong to deserve that punishment)
if (( EUID != 0 )); then
	. "$HOME/.cargo/env"
fi

if [ -d "/opt/platform-tools" ] ; then
	export PATH="/opt/platform-tools:$PATH"
fi


# ============================================================================ #
# =========================== SYNTAX HIGHTLIGHTING =========================== #
# ============================================================================ #

# syntax highlighting (must be loaded last)
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
	source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi


typeset -gA ZSH_HIGHLIGHT_STYLES

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)

ZSH_HIGHLIGHT_STYLES[default]='fg=15'
ZSH_HIGHLIGHT_STYLES[path]='fg=15,bold'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=15'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=15'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=green,underline'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=green,underline'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=green,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=cyan'

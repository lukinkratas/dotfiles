setopt globdots

export EDITOR=nvim
export BUN_INSTALL="$HOME/.bun"
export PATH="$PATH:$HOME/.local/bin:$BUN_INSTALL/bin:$HOME/.antigravity/antigravity/bin:$HOME/.hunk/bin"
export XDG_CONFIG_HOME="$HOME/.config"
export NVM_DIR="$HOME/.nvm"

# add Homebrew to PATH if MacOS
[[ -f /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Setup fzf key bindings and fuzzy completion if MacOS
source <(fzf --zsh)

[[ $OSTYPE == darwin* ]] && source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# This loads nvm
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
# This loads nvm bash_completion
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

# The next line updates PATH for the Google Cloud SDK.
[[ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]] && source "$HOME/google-cloud-sdk/path.zsh.inc"
# The next line enables shell command completion for gcloud.
[[ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]] && source "$HOME/google-cloud-sdk/completion.zsh.inc"

# ----- .env -----
[[ -f ~/.env ]] && source ~/.env

# ----- prompt -----
# # made with https://zsh-prompt-generator.site/
# export PROMPT=" %? %F{69}%~%f %F{214}${vcs_info_msg_0_}%f > "
# export RPROMPT="%F{69}%w %*%f "

# starhip
# eval "$(starship init zsh)"

# omp
eval "$(oh-my-posh init zsh)"
# standard terminal has issues displaying the ANSI characters correctly
[[ "$TERM_PROGRAM" != "Apple_Terminal" ]] && eval "$(oh-my-posh init zsh --config $HOME/.config/omp.toml)"

# ----- cds -----
alias proj="cd $HOME/projects/ && l"
alias cdd="cd $HOME/dotfiles && l"

# ----- configs -----
alias rc="$EDITOR $HOME/.zshrc"
alias nvrc="$EDITOR ${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.lua"
alias ghstrc="$EDITOR ${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config"
alias omprc="$EDITOR $HOME/.config/omp.toml"
alias trc="$EDITOR $HOME/.tmux.conf"
alias ccrc="$EDITOR $HOME/.claude/settings.json"
alias codexrc="$EDITOR $HOME/.codex/config.toml"
alias pirc="$EDITOR $HOME/.pi/agent/settings.json"
alias sshrc="$EDITOR $HOME/.ssh/config"
alias grc="$EDITOR $HOME/.gitconfig"
alias dbxrc="$EDITOR $HOME/.databrickscfg"
alias hrc="$EDITOR $HOME/.config/herdr/config.toml"

# ----- system -----
alias bb="brew bundle --file=$HOME/dotfiles/Brewfile"
alias l="ls -lahFG --color=auto"
alias lt="ls -lahFGtr --color=auto"
alias mkdir="mkdir -vp"
alias mv="mv -v"
alias rm="rm -v"
alias rmd="rm -Rfv"
alias rma="rm -RIv *"
alias reload="source $HOME/.zshrc"
alias cp="cp -Rv"
alias ssh-fwd="ssh -L 8020:localhost:8020"
alias ssh-gen="ssh-keygen -t ed25519"

function cs {
  [[ $# -ne 1 ]] && echo "Usage: $0 <directory>" >&2 && return 1
  local directory="$1"

  if [[ -d $directory ]]; then
    cd $directory && l
  else
    echo "$directory is not a directory" >&2 && return 1
  fi
}

function md {
  # create directory from all args
  mkdir $@
  # if single arg, then cd into it
  [[ $# -eq 1 ]] && cd $1
}

# ----- tools -----
alias bat="bat --color=always"
alias rg="rg --no-ignore --hidden"
alias tree="tree -I __pycache__ -I node_modules -I .git -I .venv"
alias py="python3"
alias pip="pip3"
alias jnb="jupyter notebook"
alias nv="nvim"
alias nvf='nvim $(fzf -m --preview="bat --color=always {}")'
alias chrome="open -a 'Google Chrome'"
alias lg='lazygit'
alias ld='lazydocker'
alias cc="sbx run claude"
alias pw="playwright-cli"

command -v fdfind >/dev/null \
  && alias fd="fdfind --no-ignore --hidden" \
  || alias fd="fd --no-ignore --hidden"

command -v pbcopy >/dev/null \
  && alias toclipboard="pbcopy" \
  || alias toclipboard='{ printf "\033]52;c;%s\a" "$(base64 | tr -d "\n")" > /dev/tty; }' # OSC 52 copy - univesal, works on linux and macos

# used for prompting llms
function tomd {
  local include_tree=false
  local args=()


  function _tomd_file {
    echo "$1: \`\`\`"
    cat "$1"
    echo "\`\`\`"
    echo
  }

  # parse args
  for arg in "$@"; do
    case "$arg" in
      -t) include_tree=true ;;
      *)  args+=("$arg") ;;
    esac
  done

  (( ${#args[@]} == 0 )) && args=(.)

  {
    # add tree (optional)
    if $include_tree; then
      echo "### Project Structure"
      tree -I __pycache__ -I node_modules -I .git -I .venv
      echo
    fi

    # add files
    for arg in "${args[@]}"; do
      if [[ -f "$arg" ]]; then
        _tomd_file "$arg"
      elif [[ -d "$arg" ]]; then
        # TODO: use _tomd_file
        fd --no-ignore --hidden --type f \
          --exclude __pycache__ --exclude .git --exclude node_modules --exclude .venv \
          . "$arg" \
          --exec sh -c '
            echo "$0: \`\`\`"
            cat "$0"
            echo "\`\`\`"
            echo
          ' {}
      fi
    done

  } | toclipboard
}

# ----- git -----
# https://kapeli.com/cheat_sheets/Oh-My-Zsh_Git.docset/Contents/Resources/Documents/index
# https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git
alias gi="git init"
alias gcp="git_config_personal"
alias gcl="git_clone_bare"
alias gc="git checkout"
alias gcb="git checkout -b"
alias gb="git branch"            # see local branches
alias gbr="git branch --remotes" # see remote branches
alias gba="git branch --all"     # see local and remote branches
alias gs="git status"
alias ga="git add "
alias gaa="git add --all"
alias gcm="git commit --message"
alias gd="git difftool --tool=nvimdiff --no-prompt"
alias gl="git log"
alias gp="git push"
alias gpt="git push --tags"
alias gpl="git pull --rebase"
alias gw="git worktree"
alias gwa="git_worktree_add"
alias gwls="git worktree list"
alias gwrm="git worktree remove"

function git_config_personal {
  git config user.name lukinkratas
  git config user.email lukinkratas@seznam.cz
}

function git_clone_bare {
  [[ $# -lt 1 ]] && echo "Usage: gcl <url>" >&2 && return 1
  local url="$1"
  local dir=$(basename "${url%.git}")  # repo name without .git

  git clone --bare "$url" "$dir/.bare" || return 1
  cd $dir || return 1
  echo "gitdir: ./.bare" > .git  # so git commands work from $dir/

  git fetch origin # fetch remote branches

  git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*" || return 1  # sets refrespec (place for fetched branched)
  git_worktree_add "$(git symbolic-ref --short HEAD)"  # default branch - main
}

function git_worktree_add {
  [[ $# -ne 1 ]] && echo "Usage: $0 <branch>" >&2 && return 1
  local branch="$1"

  # Find the repo root (works from any subfolder or worktree)
  local common_dir
  common_dir="$(git rev-parse --path-format=absolute --git-common-dir)" || return 1
  local root="$(dirname "$common_dir")"
  local folder="$root/${branch//\//-}"

  git fetch origin || return 1 # fetch remote branches

  if [[ -n "$(git branch -a --list "$branch" "remotes/origin/$branch")" ]]; then # local or remote
    git worktree add "$folder" "$branch"
  else  # new
    git worktree add -b "$branch" "$folder"
  fi && echo "Worktree ready: $folder" && cd "$folder"
}

# ----- gh cli -----
alias ghal="gh auth login --git-protocol ssh"
alias ghrc="gh repo create"
alias ghprc="gh pr create"
alias ghic="gh issue create"

# ----- pre-commit -----
alias pc="pre-commit"
alias pci="pre-commit install"
alias pcr="pre-commit run --all-files --verbose"

# ----- hunk -----
alias hd="hunk diff" # uncommitted only
alias hs="hunk show" # last commit only
# # alias hdm="hunk diff main...HEAD" # all committed branch work
alias hdm='hunk diff $(git merge-base main HEAD)' # all commited branch work, plus uncommitted edits

# ----- terraform -----
# https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/terraform/README.md
alias tf="terraform"
alias tfi="terraform init"
alias tfv="terraform validate"
alias tfp="terraform fmt && terraform validate && terraform plan"
alias tfa="terraform fmt && terraform validate && terraform apply"
alias tfls="terraform state list"
alias tfrm="terraform destroy"

# ----- docker -----
alias dcp="docker compose up -d"

# ----- dbx -----
alias dbx="databricks"
alias dbxal="databricks auth login" # (profile)
alias dbxbi="databricks bundle init"
alias dbxbv="databricks bundle validate"
alias dbxbd="databricks bundle deploy" # (profile)
alias dbxbr="databricks bundle run"
alias dbxbrm="databricks bundle destroy" # (profile)
alias dbxtls="databricks tables list" # catalog schema (profile)

# ----- aws cli -----
alias al="aws login"
alias asls="aws s3 ls"

# ----- gcloud -----
alias gcal="gcloud auth login"
alias gcal-def="gcloud auth application-default login" # for terraform or SDK
alias gcsls="gcloud storage ls"
alias gcprojls="gcloud projects list"
alias gcprojset="gcloud config set project"

# ----- hcloud -----
alias hcs="hcloud server"
alias hcsls="hcloud server list"
alias hcsrp="hcloud server reset-password"

function hcsc() {
  [[ $# -ne 1 ]] && echo "Usage: $0 <name>" >&2 && return 1
  local name="$1"

  local ip
  ip=$(hcloud server create \
    --name "$name" --type cx23 --image ubuntu-26.04 --location fsn1 \
    --ssh-key macos \
    --ssh-key ios \
    --user-data-from-file "$HOME/dotfiles/hcloud/cloud-init.yaml" \
    -o json | jq -r '.server.public_net.ipv4.ip') || return 1

  # local ip=$(hcloud server ip $name) || return 1
  echo "$name IP: $ip"

  [[ -d "$HOME/.ssh/config.d" ]] || mkdir "$HOME/.ssh/config.d"
  local filepath="$HOME/.ssh/config.d/$name"
  cat > "$filepath" <<EOF
Host $name
  HostName $ip
  Port 2222
  User dev
  StrictHostKeyChecking accept-new
  PreferredAuthentications publickey
  IdentityFile ~/.ssh/id_ed25519
  IdentitiesOnly yes
  ForwardX11 yes
  ForwardX11Trusted yes
EOF

  # removes the old host key for that IP and port from ~/.ssh/known_hosts.
  ssh-keygen -R "[$ip]:2222" &>/dev/null
  echo "SSH config written: $filepath"

  echo "Waiting for SSH..."
  until ssh -o ConnectTimeout=5 -o BatchMode=yes $name true &>/dev/null; do sleep 5; done
  ssh $name 'cloud-init status --wait' >/dev/null

  echo "You can 'ssh $name' now."
  [[ -f "$HOME/dotfiles/ansible_playbooks/$name.yml" ]] && echo "ansible-playbook -v $HOME/dotfiles/ansible/$name.yml -i '$name,'"
  echo "rex hosts add $name ssh://dev@$name"
}

function hcsrm() {
  [[ $# -ne 1 ]] && echo "Usage: $0 <name>" >&2 && return 1
  local name="$1"
  local ip=$(hcloud server ip "$name" 2>/dev/null)

  hcloud server delete $name || return 1
  rm -fv "$HOME/.ssh/config.d/$name"
  [[ -n $ip ]] && ssh-keygen -R "[$ip]:2222" &>/dev/null
}

# ----- functions -----
function extract {
  if [ -f $1 ]; then
    case $1 in
      *.tar.bz2)   tar xjvf $1;;
      *.tar.gz)    tar xzvf $1;;
      *.tar.xz)    tar xvf $1;;
      *.bz2)       bzip2 -d $1;;
      *.rar)       unrar2dir $1;;
      *.gz)        gunzip $1;;
      *.tar)       tar xf $1;;
      *.tbz2)      tar xjf $1;;
      *.tgz)       tar xzf $1;;
      *.zip)       unzip2dir $1;;
      *.Z)         uncompress $1;;
      *.7z)        7z x $1;;
      *)           echo -e "Unknown archive format.";;
    esac
  else
    echo -e "$1 is not a valid file."
  fi
}

# bun completions
[ -s "/Users/lukin/.bun/_bun" ] && source "/Users/lukin/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

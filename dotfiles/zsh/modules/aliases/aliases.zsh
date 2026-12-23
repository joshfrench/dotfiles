alias ls=eza
alias ll='eza -l'
# alias tmux='env TERM=screen-256color tmux'
alias vim=nvim
alias tf=terraform
alias diff=colordiff
alias cat=bat
alias chrome='/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome'
alias hk='heroku'

k() {
  if [[ $1 == '-u' ]]; then
    kubectl config unset current-context
    [[ -v TMUX ]] && tmux set -qgu @tmux_kubecontext_status_config
  else
    kubectl $@
  fi
  [[ -v TMUX ]] && tmux refresh-client -S
}

# git branch (interactive)
function gb() {
  if [[ -n "$1" ]]; then git checkout "$1" && return 0; fi
  local branches selection branch
  # branches=$(git branch --sort=-committerdate -vv) &&
  branches=$(git branch --column=plain --sort=committerdate --format='%(HEAD) %(align:width=36)%(refname:short)%(end) %(align:width=14)%(committerdate:relative)%(end) %(contents:subject) %(upstream:track)') &&
     selection=$(echo "$branches" | fzf --tac --height=20%) &&
    branch=$(echo "$selection" | awk '{print $1}' | sed "s/.* //") &&
    if [[ -t 1 ]]; then git checkout "$branch"; else echo $branch; fi
}

function _wt_paths() {
  local root=${WT_ROOT:-$HOME/dev/infra} repo dir
  for repo in $root/*/.git(N:h); do
    git -C $repo worktree list --porcelain | sed -n 's/^worktree //p' | while IFS= read -r dir; do
      [[ $dir == $root/worktrees/* && -d $dir ]] && echo $dir
    done
  done
}

# remove worktrees whose PR is merged; dry run unless --apply
function _wt_prune() {
  local root=${WT_ROOT:-$HOME/dev/infra} apply=0 dir branch slug repo out line st n o ow me pr reason merged cwds action i
  local -a rm_dirs rm_branches
  [[ $1 == --apply ]] && apply=1
  cwds=$(lsof -d cwd -Fn 2>/dev/null | sed -n 's/^n//p')
  me=$(gh api user -q .login 2>/dev/null)
  printf '%-8s %-40s %-16s %s\n' ACTION WORKTREE PR REASON
  for dir in ${(f)"$(_wt_paths)"}; do
    branch=$(git -C $dir symbolic-ref --short -q HEAD)
    slug=$(git -C $dir remote get-url origin | sed -E 's#.*github.com[:/]##; s#\.git$##')
    pr=- reason="no PR" merged=0 action=keep
    if [[ -z $branch ]]; then
      reason="detached HEAD"
    elif ! out=$(gh pr list -R $slug --head $branch --state all --limit 20 --json number,state,headRefOid,headRepositoryOwner \
        --jq '.[] | "\(.state) \(.number) \(.headRefOid) \(.headRepositoryOwner.login)"' 2>/dev/null); then
      reason="gh failed"
    else
      for line in ${(f)out}; do
        read -r st n o ow <<< $line
        [[ $ow == $me || $ow == ${slug%%/*} ]] || continue
        case $st in
          MERGED)
            pr="#$n merged"
            if ! git -C $dir cat-file -e "$o^{commit}" 2>/dev/null; then reason="merged head not in local clone"
            elif ! git -C $dir merge-base --is-ancestor HEAD $o; then reason="commits not in merged #$n"
            else merged=1; break; fi ;;
          OPEN) pr="#$n open"; reason="PR open" ;;
          CLOSED) pr="#$n closed"; reason="PR closed, not merged" ;;
        esac
      done
    fi
    if (( merged )); then
      if [[ -n $(git -C $dir status --porcelain) ]]; then reason="uncommitted or untracked files"
      elif [[ -n $(print -r -- $cwds | awk -v d=$dir '$0 == d || index($0, d "/") == 1 { print; exit }') ]]; then reason="in use by a running process"
      else action=REMOVE reason="merged, clean, nothing unpushed"; rm_dirs+=$dir; rm_branches+=$branch; fi
    fi
    printf '%-8s %-40s %-16s %s\n' $action ${dir#$root/worktrees/} $pr $reason
  done
  if (( ${#rm_dirs} == 0 )); then echo "nothing to prune"; return 0; fi
  if (( ! apply )); then echo "dry run: ${#rm_dirs} to remove. Run 'wt prune --apply' to remove them."; return 0; fi
  for (( i = 1; i <= ${#rm_dirs}; i++ )); do
    repo=$(git -C ${rm_dirs[i]} rev-parse --path-format=absolute --git-common-dir)
    git -C ${repo:h} worktree remove ${rm_dirs[i]} && git -C ${repo:h} branch -D ${rm_branches[i]}
    dir=${rm_dirs[i]:h}
    while [[ $dir == $root/worktrees/*/* ]]; do rmdir $dir 2>/dev/null || break; dir=${dir:h}; done
  done
}

# claude: inside the infra workspace run it in the infra sandbox, elsewhere on the host
function clod() {
  local root=${WT_ROOT:-$HOME/dev/infra}
  if [[ $PWD == $root(|/*) ]]; then
    sbx exec -it -w "$PWD" infra claude --dangerously-skip-permissions "$@" --add-dir $root
  else
    claude "$@"
  fi
}

# git worktree (interactive): pick a worktree under $WT_ROOT/worktrees, open it in nvim
function wt() {
  [[ $1 == prune ]] && { shift; _wt_prune "$@"; return; }
  local root=${WT_ROOT:-$HOME/dev/infra} dir rows selection label
  rows=$(
    _wt_paths | while IFS= read -r dir; do
      printf '%s\t%-40s %-14s %-2s %s\n' \
        $(git -C $dir log -1 --format=%ct) \
        ${dir#$root/worktrees/} \
        "$(git -C $dir log -1 --format=%cr)" \
        "$([[ -n $(git -C $dir status --porcelain) ]] && echo '*')" \
        "$(git -C $dir log -1 --format=%s)"
    done | sort -rn | cut -f2-
  )
  if [[ -z $rows ]]; then echo "no worktrees under $root/worktrees" >&2; return 1; fi
  selection=$(echo "$rows" | fzf --height=20% --select-1 --query="$1") &&
    label=$(echo "$selection" | awk '{print $1}') &&
    if [[ -t 1 ]]; then (cd $root/worktrees/$label && nvim .); else echo $root/worktrees/$label; fi
}

function aws_login() {
  local profile=$1 old login
  aws sts get-caller-identity &> /dev/null
  if [[ $? != 0 ]]; then
    aws sso login --profile $profile
  fi
  export AWS_PROFILE=$profile
  if [[ -v TMUX ]]; then
    tmux set -q @aws-profile $profile
    tmux setenv AWS_PROFILE $profile
    tmux refresh-client -S
  fi
}

# AWS profile
function ap() {
  if [[ $1 == "-u" ]]; then
    unset AWS_PROFILE
    aws sso logout
    if [[ -v TMUX ]]; then
      tmux set -qu @aws-profile
      tmux refresh-client -S
    fi
    return 0
  fi
  local profiles selection profile
  profiles=$(aws configure list-profiles)
  if [[ -n "$1" ]] && [[ "$profiles" =~ (^|[[:space:]])"$1"($|[[:space:]]) ]]; then selection="$1"; else selection=$(echo "$profiles" | fzf --height=10%); fi &&
  if [[ -t 1 ]]; then
    aws_login "$selection"
    export AWS_REGION=$(aws configure get region --profile "$selection")
  else
    echo "$selection"
  fi
}

# set pane-title for tmux use
alias claude='printf "\033]2;claude\033\\" && command claude'

ql() {
  # Quick Look does not run JavaScript, so Mermaid diagrams stay as plain text.
  # For a single markdown file, render it with the QLMarkdown CLI (Mermaid loaded
  # from the CDN, so diagrams need internet) and open the HTML in the default browser.
  if [[ $# -eq 1 && "${1:l}" == (*.md|*.markdown) && -f "$1" ]]; then
    local out="${TMPDIR:-/tmp}/ql-$$-${1:t:r}.html"
    /Applications/QLMarkdown.app/Contents/Resources/qlmarkdown_cli \
      --inline-images on -o "$out" "$1" >/dev/null 2>&1 && open "$out"
    return
  fi
  (qlmanage -p "$@" >& /dev/null &)
  sleep 0.2
  osascript -e 'tell application "System Events" to set frontmost of process "qlmanage" to true' 2>/dev/null
}

rb () {
  ( cd "${WT_ROOT:-$HOME/dev/infra}/infra-agents" &&
    clod --settings /home/agent/.config/infra-review-prs-v2/claude-settings.json "$@" )
}

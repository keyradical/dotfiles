#!/usr/bin/env bash
# Claude Code status line:
#   prompt (dir, git) │ model │ context left │ 5-hour limit │ weekly limit │ spend limit (if any)
# ./install links this to ~/.claude/statusline.sh; "statusLine" in config/claude/settings.json
# (generated into ~/.claude/settings.json) points at it. Claude Code pipes session JSON to stdin.
# Needs jq. Stays bash 3.2-compatible for macOS /bin/bash: no negative array indices.
# Field reference: https://code.claude.com/docs/en/statusline

input=$(cat)

IFS='|' read -r model ctx_used h5_pct h5_reset d7_pct d7_reset sp_pct sp_reset sp_used sp_limit sp_period cwd < <(
  jq -r '
    def pct:   if type == "number" then (. + 0.5 | floor | tostring) else "" end;
    def epoch: if type == "number" then (floor | tostring) else "" end;
    def usd:   if type == "number" then ((. * 100 | round) / 100 | tostring) else "" end;
    def str:   if . == null then "" else tostring end;
    [
      (.model.display_name // "?"),
      (.context_window.used_percentage   | pct),
      (.rate_limits.five_hour.used_percentage   | pct),
      (.rate_limits.five_hour.resets_at         | epoch),
      (.rate_limits.seven_day.used_percentage   | pct),
      (.rate_limits.seven_day.resets_at         | epoch),
      (.rate_limits.spend_limit.used_percentage | pct),
      (.rate_limits.spend_limit.resets_at       | epoch),
      (.rate_limits.spend_limit.used_usd        | usd),
      (.rate_limits.spend_limit.limit_usd       | usd),
      (.rate_limits.spend_limit.period          | str),
      (.workspace.current_dir // .cwd           | str)
    ] | join("|")
  ' <<<"$input"
)

RESET=$'\e[0m'
DIM=$'\e[2m'

# Green below 70% used, yellow below 90%, red at 90% and above.
color() {
  if   (( $1 >= 90 )); then printf '\033[31m'
  elif (( $1 >= 70 )); then printf '\033[33m'
  else                      printf '\033[32m'
  fi
}

# 10-cell bar filled to the given percentage.
bar() {
  local p=$1 w=10 f i out=""
  (( p > 100 )) && p=100
  f=$(( (p * w + 50) / 100 ))
  for (( i = 0; i < w; i++ )); do
    if (( i < f )); then out+="█"; else out+="░"; fi
  done
  printf '%s' "$out"
}

# Time until a Unix epoch timestamp, e.g. "42m", "2h13m", "3d4h".
until_reset() {
  local s=$(( $1 - $(date +%s) ))
  (( s < 0 )) && s=0
  local d=$(( s / 86400 )) h=$(( s % 86400 / 3600 )) m=$(( s % 3600 / 60 ))
  if   (( d > 0 )); then echo "${d}d${h}h"
  elif (( h > 0 )); then echo "${h}h${m}m"
  else                   echo "${m}m"
  fi
}

# "<label> NN% ↻<time to reset>"
limit() {
  local label=$1 pct=$2 reset=$3 s
  s="${label} $(color "$pct")${pct}%${RESET}"
  [[ -n $reset ]] && s+=" ${DIM}↻$(until_reset "$reset")${RESET}"
  printf '%s' "$s"
}

# Prompt segment, mirroring ~/.config/starship.toml:
#   [user@host (ssh only)] directory  git branch  git state  git status  python venv
# Uses the cwd from the stdin JSON, not $PWD.
prompt_segment() {
  local dir=$cwd C=$'\e[36m' B=$'\e[1;36m' I=$'\e[3;36m' G=$'\e[90m'
  [[ -z $dir ]] && return
  local s="" top="" rel="" disp git_dir br st="" n

  # user@host, only over ssh
  if [[ -n $SSH_CONNECTION || -n $SSH_TTY ]]; then
    s+="${B}$(id -un)${RESET}@${B}$(hostname -s)${RESET} "
  fi

  # Directory: repo root in bold, rest of the path, truncated to 2 components
  top=$(git --no-optional-locks -C "$dir" rev-parse --show-toplevel 2>/dev/null)
  if [[ -n $top ]]; then
    rel=${dir#"$top"}; rel=${rel#/}
    local base=${top##*/}
    if [[ -n $rel ]]; then
      IFS=/ read -ra _c <<<"$rel"
      if (( ${#_c[@]} > 2 )); then rel="…/${_c[${#_c[@]}-2]}/${_c[${#_c[@]}-1]}"; fi
      s+="${B}${base}${RESET}${C}/${rel}${RESET} "
    else
      s+="${B}${base}${RESET} "
    fi
  else
    disp=$dir
    [[ $disp == "$HOME" ]] && disp="~"
    [[ $disp == "$HOME"/* ]] && disp="~/${disp#"$HOME"/}"
    IFS=/ read -ra _c <<<"${disp#/}"
    if (( ${#_c[@]} > 2 )); then disp="…/${_c[${#_c[@]}-2]}/${_c[${#_c[@]}-1]}"; fi
    s+="${C}${disp}${RESET} "
  fi

  if [[ -n $top ]]; then
    br=$(git --no-optional-locks -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null \
         || git --no-optional-locks -C "$dir" rev-parse --short HEAD 2>/dev/null)
    [[ -n $br ]] && s+="${I}${br}${RESET} "

    # In-progress rebase / merge / cherry-pick
    git_dir=$(git --no-optional-locks -C "$dir" rev-parse --absolute-git-dir 2>/dev/null)
    local state=""
    if   [[ -d $git_dir/rebase-merge || -d $git_dir/rebase-apply ]]; then state="REBASING"
    elif [[ -f $git_dir/MERGE_HEAD ]];       then state="MERGING"
    elif [[ -f $git_dir/CHERRY_PICK_HEAD ]]; then state="CHERRY-PICKING"
    fi
    [[ -n $state ]] && s+="${G}(${state})${RESET} "

    # Status: untracked "?", ahead "⇡N", behind "⇣N"
    if [[ -n $(git --no-optional-locks -C "$dir" status --porcelain 2>/dev/null | grep -m1 '^??') ]]; then
      st+="? "
    fi
    n=$(git --no-optional-locks -C "$dir" rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null)
    if [[ -n $n ]]; then
      local behind=${n%%[[:space:]]*} ahead=${n##*[[:space:]]}
      (( behind > 0 && ahead > 0 )) && st+="⇕⇡${ahead}⇣${behind} " \
        || { (( ahead > 0 )) && st+="⇡${ahead} "; (( behind > 0 )) && st+="⇣${behind} "; }
    fi
    [[ -n $st ]] && s+="${C}${st% }${RESET} "
  fi

  # Python venv name
  [[ -n $VIRTUAL_ENV ]] && s+="${G}${VIRTUAL_ENV##*/}${RESET} "

  printf '%s' "${s% }"
}

parts=()
prompt=$(prompt_segment)
[[ -n $prompt ]] && parts+=("$prompt")
parts+=("$model")

# Context: percentage is measured against the auto-compact threshold,
# so "left" is how much room remains before Claude Code compacts.
if [[ -n $ctx_used ]]; then
  left=$(( 100 - ctx_used )); (( left < 0 )) && left=0
  parts+=("ctx $(color "$ctx_used")$(bar "$ctx_used") ${left}% left${RESET}")
else
  parts+=("ctx ${DIM}--${RESET}")
fi

# Subscription limits (Pro/Max/Ultra). Absent until the first API response.
[[ -n $h5_pct ]] && parts+=("$(limit 5h "$h5_pct" "$h5_reset")")
[[ -n $d7_pct ]] && parts+=("$(limit week "$d7_pct" "$d7_reset")")

# Spend limit (only when an admin/gateway sets one; period is daily/weekly/monthly).
if [[ -n $sp_pct ]]; then
  if [[ -n $sp_used && -n $sp_limit ]]; then
    s="${sp_period:-spend} $(color "$sp_pct")\$${sp_used}/\$${sp_limit}${RESET}"
    [[ -n $sp_reset ]] && s+=" ${DIM}↻$(until_reset "$sp_reset")${RESET}"
    parts+=("$s")
  else
    parts+=("$(limit "${sp_period:-spend}" "$sp_pct" "$sp_reset")")
  fi
fi

sep=" ${DIM}│${RESET} "
out=""
for p in "${parts[@]}"; do out+="${out:+$sep}$p"; done
printf '%s\n' "$out"

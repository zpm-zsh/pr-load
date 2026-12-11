#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_LOAD_FILE:=/proc/loadavg}
: ${PR_LOAD_INTERVAL:=30}
: ${PR_LOAD_MIN:=0}
: ${PR_LOAD_SYMBOL:='⇡'}

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
fi

zmodload zsh/datetime

typeset -g pr_load=''
typeset -gi _pr_load_checked=0
typeset -g _pr_load_value=''
typeset -gi _pr_load_ncpu=0

# Number of CPUs, read once at load.
function _pr_load_init() {
  if [[ -r /proc/cpuinfo ]]; then
    setopt local_options extended_glob
    local -a cpus=( ${(M)${(f)"$(</proc/cpuinfo)"}:#processor[[:space:]]#:*} )
    _pr_load_ncpu=$#cpus
  elif (( $+commands[sysctl] )); then
    _pr_load_ncpu=$(command sysctl -n hw.ncpu 2>/dev/null)
  fi
}

# Sets _pr_load_value to the 1-minute load average, empty when unavailable.
function _pr_load_read() {
  local MATCH MBEGIN MEND
  local -a match mbegin mend
  if [[ -r $PR_LOAD_FILE ]]; then
    local first
    read -r first _ < $PR_LOAD_FILE
    _pr_load_value=$first
    return 0
  fi

  # macOS: sysctl forks, so it is queried at most every PR_LOAD_INTERVAL seconds.
  if (( ! $+commands[sysctl] )); then
    _pr_load_value=''
    return 0
  fi
  if (( _pr_load_checked && EPOCHSECONDS - _pr_load_checked < PR_LOAD_INTERVAL )); then
    return 0
  fi
  _pr_load_checked=$EPOCHSECONDS
  local out
  out=$(command sysctl -n vm.loadavg 2>/dev/null)
  _pr_load_value=''
  if [[ $out =~ '([0-9]+([.,][0-9]+)?)' ]]; then
    _pr_load_value=${match[1]/,/.}
  fi
}

function _pr_load() {
  pr_load=''

  _pr_load_read

  [[ $_pr_load_value == <->(|.<->) ]] || return 0
  (( _pr_load_value >= PR_LOAD_MIN )) || return 0

  local color=''
  if (( _pr_load_ncpu > 0 && _pr_load_value >= _pr_load_ncpu )); then
    color=${c[yellow]}
  fi

  pr_load=" %{$color%}${PR_LOAD_SYMBOL//\%/%%} $_pr_load_value%{${c[reset]}%}"
}

_pr_load_init
unfunction _pr_load_init

autoload -Uz add-zsh-hook
add-zsh-hook precmd _pr_load
_pr_load

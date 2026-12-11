#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT

PR_LOAD_FILE="$root/loadavg"
load_plugin pr-load

loadavg() { print -r -- "$1 0.50 0.40 1/200 12345" >| "$root/loadavg" }

# default PR_LOAD_MIN=0 shows always
_pr_load_ncpu=4
loadavg 0.42
run_hooks
assert_eq " $PR_LOAD_SYMBOL 0.42" "$(plain "$pr_load")" 'shows the 1-minute load'
assert_eq ' ' "${pr_load[1]}" 'segment starts with one space'
assert_eq 0 "$([[ $pr_load == *${c[yellow]}* ]]; print $(( ! $? )))" 'not yellow below the CPU count'

loadavg 0.00
run_hooks
assert_eq " $PR_LOAD_SYMBOL 0.00" "$(plain "$pr_load")" 'zero load shown with the default minimum'

loadavg 4.10
run_hooks
assert_eq " $PR_LOAD_SYMBOL 4.10" "$(plain "$pr_load")" 'high load text'
assert_eq 1 "$([[ $pr_load == *${c[yellow]}* ]]; print $(( ! $? )))" 'yellow at or above the CPU count'

loadavg 4.00
run_hooks
assert_eq 1 "$([[ $pr_load == *${c[yellow]}* ]]; print $(( ! $? )))" 'yellow exactly at the CPU count'

PR_LOAD_MIN=1.0
loadavg 0.99
run_hooks
assert_eq '' "$pr_load" 'hidden below PR_LOAD_MIN set after load'
loadavg 1.00
run_hooks
assert_eq " $PR_LOAD_SYMBOL 1.00" "$(plain "$pr_load")" 'shown at PR_LOAD_MIN'
PR_LOAD_MIN=0

PR_LOAD_SYMBOL='%'
loadavg 0.42
run_hooks
assert_eq ' % 0.42' "$(plain "$pr_load")" 'a literal % in the symbol is shown'
PR_LOAD_SYMBOL='L'
run_hooks
assert_eq ' L 0.42' "$(plain "$pr_load")" 'PR_LOAD_SYMBOL set after load takes effect'

PR_LOAD_FILE="$root/none"
local oldpath=( $path )
path=( "$root/nobin" )
hash -r
run_hooks
path=( $oldpath )
hash -r
assert_eq '' "$pr_load" 'hidden without a load source'

print -r -- 'garbage' >| "$root/loadavg"
PR_LOAD_FILE="$root/loadavg"
run_hooks
assert_eq '' "$pr_load" 'hidden on unparsable input'

harness_finish

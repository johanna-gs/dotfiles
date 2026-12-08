#!/usr/bin/env zsh

renovate-dry-run() (
  emulate -L zsh
  unsetopt xtrace

  local usage='Usage: renovate-dry-run [manager[,manager...]]'
  case "${1:-}" in
    -h|--help) print -r -- "$usage"; return 0 ;;
  esac
  if (( $# > 1 )) || [[ "${1:-}" == -* ]]; then
    print -u2 -r -- "$usage"
    return 2
  fi

  local repo_root
  repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    print -u2 'Run renovate-dry-run from inside a Git checkout.'
    return 1
  }
  cd -- "$repo_root" || return

  if [[ -z "${GITHUB_COM_TOKEN:-}" ]] && command -v gh >/dev/null 2>&1; then
    GITHUB_COM_TOKEN=$(command gh auth token --hostname github.com 2>/dev/null) &&
      export GITHUB_COM_TOKEN
  fi
  if (( $# == 1 )); then
    export RENOVATE_ENABLED_MANAGERS="$1"
  fi

  export LOG_LEVEL="${LOG_LEVEL:-info}"
  export RENOVATE_BASE_DIR="${RENOVATE_BASE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/renovate-local}"
  if [[ -z "${RENOVATE_CONFIG:-}" ]]; then
    export RENOVATE_CONFIG='{
      "force": {"lockFileMaintenance": {"enabled": false}},
      "logLevelRemap": [{"matchMessage": "/^prTitle:/", "newLogLevel": "info"}]
    }'
  fi
  command renovate --platform=local --dry-run=lookup --onboarding=false
)

alias rdr=renovate-dry-drun

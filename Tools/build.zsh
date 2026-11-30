#!/bin/zsh
# shell: zsh

project_dir="${0:A:h:h}"
links=''

cleanup() {
  local module
  for module in hvigor hvigor-ohos-plugin cangjie-build-support; do
    if [[ -L "$links/node_modules/@ohos/$module" ]]; then
      unlink "$links/node_modules/@ohos/$module"
    fi
  done
  rmdir "$links/node_modules/@ohos" "$links/node_modules" "$links"
}

main() {
  set -euo pipefail
  setopt NO_NOMATCH

  local tool_root="${JOBS_HARMONY_CLT_HOME:-}"
  if [[ -z "$tool_root" ]]; then
    print -u2 'Set JOBS_HARMONY_CLT_HOME to the verified HarmonyOS 6.1.1.280 command-line-tools directory.'
    return 2
  fi
  tool_root="${tool_root:A}"
  local node_bin="$tool_root/tool/node/bin/node"
  local hvigor_js="$tool_root/hvigor/hvigor/bin/hvigor.js"
  local ohpm_bin="$tool_root/ohpm/bin/ohpm"
  export DEVECO_SDK_HOME="$tool_root/sdk"
  export DEVECO_NODE_HOME="$tool_root/tool/node"
  if [[ ! -x "$node_bin" || ! -f "$hvigor_js" || ! -x "$ohpm_bin" || ! -d "$DEVECO_SDK_HOME/default/openharmony/ets" ]]; then
    print -u2 'The selected HarmonyOS toolchain lacks Node, Hvigor, OHPM or the SDK.'
    return 2
  fi

  export DEVECO_CANGJIE_PATH="${DEVECO_CANGJIE_PATH:-$HOME/.cangjie-sdk}"
  if [[ -d "$DEVECO_CANGJIE_PATH" ]]; then
    DEVECO_CANGJIE_PATH="${DEVECO_CANGJIE_PATH:A}"
  fi
  local support_dir="${CANGJIE_BUILD_SUPPORT_PATH:-$DEVECO_CANGJIE_PATH/build-tools/tools/hvigor/cangjie-build-support}"
  if [[ ! -f "$support_dir/index.js" ]]; then
    print -u2 'The HarmonyOS Cangjie build plug-in is missing. Set CANGJIE_BUILD_SUPPORT_PATH to the authorized @ohos/cangjie-build-support directory.'
    return 2
  fi
  support_dir="${support_dir:A}"
  if [[ ! -d "$DEVECO_SDK_HOME/default/openharmony/native/sysroot" ]]; then
    print -u2 'The HarmonyOS SDK is missing its native sysroot. Use the complete DevEco SDK.'
    return 2
  fi

  export PATH="${node_bin:h}:$PATH"
  export npm_config_offline=true
  links="$(mktemp -d "${TMPDIR:-/tmp}/jobs-harmony-cangjie-hvigor.XXXXXX")"
  mkdir -p "$links/node_modules/@ohos"
  trap cleanup EXIT
  ln -s "$tool_root/hvigor/hvigor" "$links/node_modules/@ohos/hvigor"
  ln -s "$tool_root/hvigor/hvigor-ohos-plugin" "$links/node_modules/@ohos/hvigor-ohos-plugin"
  ln -s "$support_dir" "$links/node_modules/@ohos/cangjie-build-support"
  export NODE_PATH="$links/node_modules"

  cd "$project_dir"
  "$ohpm_bin" install --all --strict_ssl true --retry_times 0 --fetch_timeout 10000
  "$node_bin" "$hvigor_js" --mode module -p product=default -p module=entry@default assembleHap --no-daemon --no-parallel --optimization-strategy memory --offline
}

main "$@"

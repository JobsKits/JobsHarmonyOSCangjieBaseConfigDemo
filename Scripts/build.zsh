#!/bin/zsh
# shell: zsh

project_dir="${0:A:h:h}"
mirror='https://libsdl.org/harmonyos-devtools/'
cangjie_plugin='build-tools/tools/hvigor/cangjie-build-support'
links=''

jobs_build_display_code() {
  local shade=31
  [[ "$1" != 0 ]] || shade=32
  if [[ -t 2 && -z ${NO_COLOR+x} && ${TERM:-dumb} != dumb && ${PLAIN_OUTPUT:-0} != 1 && ${IS_SOURCETREE_RUNTIME:-0} != 1 ]]; then
    printf '\033[1;%sm%s\033[0m' "$shade" "$1"
  else
    printf '%s' "$1"
  fi
}

cleanup() {
  local module
  for module in hvigor hvigor-ohos-plugin cangjie-build-support; do
    if [[ -L "$links/node_modules/@ohos/$module" ]]; then
      unlink "$links/node_modules/@ohos/$module"
    fi
  done
  rmdir "$links/node_modules/@ohos" "$links/node_modules" "$links"
}

download_from_mirror() {
  local url="$1" output="$2" response transfer_code delay=2 attempt=1
  local -a display=(--no-progress-meter)
  [[ "$url" != "$mirror" && -t 2 ]] && display=(--progress-bar)
  while true; do
    transfer_code=0
    response="$(/usr/bin/curl --disable --proto '=https' --fail --show-error \
      "${display[@]}" --connect-timeout 10 --speed-limit 1024 --speed-time 30 \
      --output "$output" --write-out '%{http_code}' -- "$url")" || transfer_code=$?
    case "$transfer_code:$response" in
      0:200) return 0 ;;
      22:408|22:429|22:5??|5:*|6:*|7:*|18:*|28:*|52:*|55:*|56:*) ;;
      130:*|143:*) return "$transfer_code" ;;
      *)
        print -u2 -r -- "SDL 镜像请求停止（HTTP $response，curl 退出码 $(jobs_build_display_code "$transfer_code")）。"
        return 2
        ;;
    esac
    print -u2 -r -- "SDL 镜像第 $attempt 次请求失败（HTTP $response，curl 退出码 $(jobs_build_display_code "$transfer_code")），${delay} 秒后重试。按 Ctrl+C 可结束。"
    sleep "$delay" || return $?
    attempt=$((attempt + 1))
    delay=$((delay < 15 ? delay * 2 : 30))
  done
}

cangjie_sdk_version() {
  local sdk="$1" plugin="${2:-$1/$cangjie_plugin}" compiler_format manifest version
  [[ -f "$plugin/index.js" && -r "$plugin/index.js" && -d "$sdk/api" && \
    -x "$sdk/build-tools/bin/cjc" && \
    ( -x "$sdk/build-tools/tools/bin/cjpm" || -x "$sdk/build-tools/bin/cjpm" ) ]] || return 1
  compiler_format="$(/usr/bin/file -bL "$sdk/build-tools/bin/cjc")" || return 1
  [[ "$compiler_format" == *Mach-O*"$host_arch"* ]] || return 1
  # 仓颉组件版本独立于鸿蒙平台 API，从组件自己的清单读取。
  for manifest in "$sdk/oh-uni-package.json" "$sdk/uni-package.json"; do
    [[ -r "$manifest" ]] || continue
    version="$(/usr/bin/plutil -extract version raw -o - "$manifest" 2>/dev/null)" || continue
    [[ "$version" =~ '^[0-9]+(\.[0-9]+)+([+-][A-Za-z0-9.-]+)?$' ]] || continue
    print -r -- "$version"
    return 0
  done
  return 1
}

cangjie_sdk_candidates() {
  local index candidate
  matches=()
  for index in "$1"/**/cangjie-build-support/index.js(N.); do
    [[ "$index" == */"$cangjie_plugin"/index.js ]] || continue
    candidate="${index%/$cangjie_plugin/index.js}"
    if cangjie_sdk_version "$candidate" >/dev/null; then
      matches+=("$candidate")
    fi
  done
}

check_cangjie_mirror() (
  local listing
  listing="$(mktemp "${TMPDIR:-/tmp}/jobs-cangjie-index.XXXXXXXX")" || return 1
  trap '/bin/rm -f -- "$listing"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  print -u2 -r -- "缺少鸿蒙仓颉 SDK，正在查询 SDL 镜像 $mirror"
  download_from_mirror "$mirror" "$listing" || return $?
  if /usr/bin/grep -Eiq 'href="[^"]*cangjie[^"]*\.zip"' "$listing"; then
    print -u2 'SDL 镜像列出了仓颉归档。需要与当前 DevEco 工具链配套的制品地址和独立 SHA-256。'
  else
    print -u2 'SDL 镜像缺少仓颉 SDK 制品。常规 CLT 不含 @ohos/cangjie-build-support。'
  fi
  print -u2 '请提供与当前工具链配套且获授权的仓颉 SDK ZIP（CANGJIE_SDK_ARCHIVE）或已核验的 SDL 镜像 ZIP 地址（CANGJIE_SDK_ARCHIVE_URL），以及独立校验值 CANGJIE_SDK_SHA256。'
  return 2
)

install_cangjie_sdk() (
  local archive="${CANGJIE_SDK_ARCHIVE:-}" url="${CANGJIE_SDK_ARCHIVE_URL:-}"
  local digest="${CANGJIE_SDK_SHA256:-}" stage checksum source candidate destination sdk_zip component_version
  local -a matches=() nested_archives=()
  if [[ -n "$archive" && -n "$url" ]]; then
    print -u2 '请只配置一个仓颉 SDK 制品来源。'
    return 2
  fi
  if [[ -z "$archive$url" ]]; then
    check_cangjie_mirror
    return $?
  fi
  if [[ ! "$digest" =~ '^[[:xdigit:]]{64}$' ]]; then
    print -u2 '安装仓颉 SDK 需要来自独立可信渠道的 CANGJIE_SDK_SHA256。'
    return 2
  fi
  if [[ -n "$url" && ! "$url" =~ '^https://libsdl\.org/harmonyos-devtools/[A-Za-z0-9][A-Za-z0-9._-]*\.zip$' ]]; then
    print -u2 -r -- "仓颉 SDK 下载仅接受 $mirror 下的 ZIP 地址。"
    return 2
  fi
  if [[ -n "$archive" && ( ! -f "$archive" || ! -r "$archive" ) ]]; then
    print -u2 'CANGJIE_SDK_ARCHIVE 指向的本地归档不可读。'
    return 2
  fi
  umask 077
  mkdir -p -- "$sdk_cache" || return 1
  stage="$(mktemp -d "$sdk_cache/.stage.XXXXXXXX")" || return 1
  trap '/bin/rm -rf -- "$stage"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  destination="$sdk_cache/sdk-${digest:l}"
  source="${url:-本地授权包 ${archive:t}}"
  print -u2 -r -- "准备鸿蒙仓颉 SDK（macOS $host_arch）。来源 $source。用户缓存 $sdk_cache。"
  if [[ -n "$url" ]]; then
    download_from_mirror "$url" "$stage/sdk.zip" || return $?
  else
    /bin/cp -- "$archive" "$stage/sdk.zip" || return 1
  fi
  checksum="$(/usr/bin/shasum -a 256 "$stage/sdk.zip")" || return 1
  if [[ "${checksum%% *}" != "${digest:l}" ]]; then
    print -u2 '仓颉 SDK ZIP 的 SHA-256 不匹配。'
    return 2
  fi
  mkdir -- "$stage/unpacked" || return 1
  /usr/bin/tar -xf "$stage/sdk.zip" -C "$stage/unpacked" || return 2
  cangjie_sdk_candidates "$stage/unpacked"
  if (( ${#matches} == 0 )); then
    # DevEco 的 IDE 插件包按宿主架构打包独立的仓颉 SDK ZIP。
    case "$host_arch" in
      arm64) sdk_zip='harmonyos-cangjie-sdk-mac-arm.zip' ;;
      x86_64) sdk_zip='harmonyos-cangjie-sdk-mac.zip' ;;
    esac
    nested_archives=( "$stage/unpacked"/**/"${sdk_zip:-unavailable}"(N.) )
    if (( ${#nested_archives} == 1 )); then
      mkdir -- "$stage/payload" || return 1
      /usr/bin/tar -xf "$nested_archives[1]" -C "$stage/payload" || return 2
      cangjie_sdk_candidates "$stage/payload"
    fi
  fi
  if (( ${#matches} != 1 )); then
    print -u2 '归档须包含唯一一套与本机架构匹配的仓颉 SDK，以及组件清单、编译器、CJPM 和 @ohos/cangjie-build-support。'
    return 2
  fi
  candidate="${matches[1]}"
  component_version="$(cangjie_sdk_version "$candidate")" || return 2
  printf 'source=%s\nsha256=%s\nversion=%s\narch=%s\n' "$source" "${digest:l}" "$component_version" "$host_arch" > "$candidate/.jobs-sdk-receipt" || return 1
  if [[ -e "$destination" || -L "$destination" ]]; then
    if cangjie_sdk_version "$destination" >/dev/null; then
      print -r -- "$destination"
      return 0
    fi
    destination="$destination-${stage:t}"
  fi
  # 同盘原子发布。并行构建已发布相同摘要时，复检并复用。
  if ! "$node_bin" -e '
    const { renameSync } = require("node:fs");
    try {
      renameSync(process.argv[1], process.argv[2]);
    } catch (error) {
      if (error.code !== "ENOTEMPTY" && error.code !== "EEXIST") throw error;
      process.exitCode = 1;
    }
  ' "$candidate" "$destination" && ! cangjie_sdk_version "$destination" >/dev/null; then
    print -u2 '无法发布仓颉 SDK 到用户缓存。'
    return 1
  fi
  cangjie_sdk_version "$destination" >/dev/null || return 2
  print -u2 -r -- "仓颉 SDK 已安装并通过预检 $destination"
  print -r -- "$destination"
)

prepare_cangjie_sdk() {
  local installed_sdk="$HOME/.cangjie-sdk" candidate root version best_version='' digest="${CANGJIE_SDK_SHA256:-}"
  local -a candidates=() matches=()
  if [[ -n "${DEVECO_CANGJIE_PATH:-}${CANGJIE_BUILD_SUPPORT_PATH:-}" ]]; then
    support_dir="${CANGJIE_BUILD_SUPPORT_PATH:-${DEVECO_CANGJIE_PATH:-$installed_sdk}/$cangjie_plugin}"
    if [[ "$support_dir" == */"$cangjie_plugin" ]]; then
      installed_sdk="${support_dir%/$cangjie_plugin}"
    fi
    candidate="${DEVECO_CANGJIE_PATH:-$installed_sdk}"
    if cangjie_sdk_version "$candidate" "$support_dir" >/dev/null; then
      DEVECO_CANGJIE_PATH="$candidate"
      return 0
    fi
    print -u2 -r -- "显式仓颉配置缺少本机架构的完整 SDK、组件清单或构建插件：$candidate / $support_dir"
    return 2
  fi
  if [[ "$digest" =~ '^[[:xdigit:]]{64}$' ]]; then
    candidates=( "$cangjie_cache"/*/sdk-"${digest:l}"(N/) "$cangjie_cache"/*/sdk-"${digest:l}"-*(N/) )
  elif [[ -z "$digest${CANGJIE_SDK_ARCHIVE:-}${CANGJIE_SDK_ARCHIVE_URL:-}" ]]; then
    for root in "$installed_sdk" "$cangjie_cache" "$tool_root/sdk/default/cangjie" "$tool_root/sdk/default/openharmony/cangjie"; do
      [[ -d "$root" ]] || continue
      cangjie_sdk_candidates "$root"
      candidates+=( "${matches[@]}" )
    done
  fi
  for candidate in "${candidates[@]}"; do
    version="$(cangjie_sdk_version "$candidate")" || continue
    if [[ -z "$best_version" ]] || is-at-least "$best_version" "$version"; then
      best_version="$version"
      DEVECO_CANGJIE_PATH="$candidate"
    fi
  done
  if [[ -z "$best_version" ]]; then
    DEVECO_CANGJIE_PATH="$(install_cangjie_sdk)" || return $?
  fi
  support_dir="$DEVECO_CANGJIE_PATH/$cangjie_plugin"
}

select_harmony_toolchain() {
  local root sdk tools node_home version api manifest
  local -a candidates=()
  if [[ -n "${JOBS_HARMONY_CLT_HOME:-}" ]]; then
    root="${JOBS_HARMONY_CLT_HOME:A}"
    [[ "$root" != *.app ]] || root="$root/Contents"
    candidates=( "$root" )
  else
    candidates=( /Applications/*DevEco*.app/Contents(N/) "$HOME"/Applications/*DevEco*.app/Contents(N/)
      "$HOME/Library/Application Support/JobsHarmonySimulator"/clt-*(N/) )
  fi

  for root in "${candidates[@]}"; do
    sdk="$root/sdk/default/openharmony"
    [[ -d "$root/sdk/default/hms/ets" && -d "$sdk/native/sysroot" ]] || continue
    manifest="$sdk/ets/oh-uni-package.json"
    version="$(/usr/bin/plutil -extract version raw -o - "$manifest" 2>/dev/null)" || continue
    api="$(/usr/bin/plutil -extract apiVersion raw -o - "$manifest" 2>/dev/null)" || continue
    [[ "$api" == <1-> && "$version" =~ '^[0-9]+(\.[0-9]+)+$' ]] || continue

    if [[ -d "$root/tools/hvigor" ]]; then
      tools="$root/tools"
      node_home="$tools/node"
    else
      tools="$root"
      node_home="$root/tool/node"
    fi
    [[ -x "$node_home/bin/node" && -x "$tools/ohpm/bin/ohpm" && \
      -f "$tools/hvigor/hvigor/bin/hvigor.js" && -r "$tools/hvigor/hvigor-ohos-plugin/package.json" ]] || continue

    if (( api > sdk_api )) || { (( api == sdk_api )) && is-at-least "$sdk_version" "$version"; }; then
      sdk_api="$api"
      sdk_version="$version"
      tool_root="$root"
      tool_dir="$tools"
      node_bin="$node_home/bin/node"
    fi
  done

  if [[ -z "$tool_root" ]]; then
    print -u2 '未找到具备 Node、Hvigor、OHPM 和原生 sysroot 的完整鸿蒙工具链。可通过 JOBS_HARMONY_CLT_HOME 指定已验证的 DevEco Studio 或命令行工具目录。'
    return 2
  fi
}

main() {
  set -euo pipefail
  setopt NO_NOMATCH
  autoload -Uz is-at-least

  local tool_root='' tool_dir='' node_bin='' sdk_version='' sdk_api=0
  local host_arch sdk_cache support_dir component_version
  local cangjie_cache="$HOME/Library/Caches/JobsSoftwareEnvironments/HarmonyOS/Cangjie"
  select_harmony_toolchain || return $?
  export DEVECO_SDK_HOME="$tool_root/sdk"
  export DEVECO_NODE_HOME="${node_bin:h:h}"
  if [[ -x "$tool_root/jbr/Contents/Home/bin/java" ]]; then
    export JAVA_HOME="$tool_root/jbr/Contents/Home"
  fi
  print -r -- "鸿蒙工具链：API $sdk_api / SDK $sdk_version，$tool_root"

  host_arch="$(/usr/bin/uname -m)"
  sdk_cache="$cangjie_cache/$host_arch"
  prepare_cangjie_sdk || return $?
  export DEVECO_CANGJIE_PATH="${DEVECO_CANGJIE_PATH:A}"
  export CANGJIE_BUILD_SUPPORT_PATH="${support_dir:A}"
  component_version="$(cangjie_sdk_version "$DEVECO_CANGJIE_PATH" "$CANGJIE_BUILD_SUPPORT_PATH")" || return 2
  print -r -- "仓颉组件：$component_version，$DEVECO_CANGJIE_PATH"

  export PATH="${node_bin:h}:$PATH"
  export npm_config_offline=true
  links="$(mktemp -d "${TMPDIR:-/tmp}/jobs-harmony-cangjie-hvigor.XXXXXX")"
  trap cleanup EXIT
  mkdir -p "$links/node_modules/@ohos"
  ln -s "$tool_dir/hvigor/hvigor" "$links/node_modules/@ohos/hvigor"
  ln -s "$tool_dir/hvigor/hvigor-ohos-plugin" "$links/node_modules/@ohos/hvigor-ohos-plugin"
  ln -s "$CANGJIE_BUILD_SUPPORT_PATH" "$links/node_modules/@ohos/cangjie-build-support"
  export NODE_PATH="$links/node_modules"

  cd "$project_dir"
  "$tool_dir/ohpm/bin/ohpm" install --all --strict_ssl true --retry_times 0 --fetch_timeout 10000
  "$node_bin" "$tool_dir/hvigor/hvigor/bin/hvigor.js" --mode module -p product=default -p module=entry@default assembleHap --no-daemon --no-parallel --optimization-strategy memory --offline
}

main "$@"

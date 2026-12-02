#!/bin/zsh
# shell: zsh

project_dir="${0:A:h:h}"
mirror='https://libsdl.org/harmonyos-devtools/'
cangjie_plugin='build-tools/tools/hvigor/cangjie-build-support'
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
        print -u2 -r -- "SDL 镜像请求停止（HTTP $response，curl 退出码 $transfer_code）。"
        return 2
        ;;
    esac
    print -u2 -r -- "SDL 镜像第 $attempt 次请求失败（HTTP $response，curl 退出码 $transfer_code），${delay} 秒后重试。按 Ctrl+C 可结束。"
    sleep "$delay" || return $?
    attempt=$((attempt + 1))
    delay=$((delay < 15 ? delay * 2 : 30))
  done
}

cangjie_sdk_ready() {
  local sdk="$1" compiler_format
  [[ -f "$sdk/$cangjie_plugin/index.js" && -r "$sdk/$cangjie_plugin/index.js" && -d "$sdk/api" && \
    -x "$sdk/build-tools/bin/cjc" && \
    ( -x "$sdk/build-tools/tools/bin/cjpm" || -x "$sdk/build-tools/bin/cjpm" ) ]] || return 1
  compiler_format="$(/usr/bin/file -bL "$sdk/build-tools/bin/cjc")" || return 1
  [[ "$compiler_format" == *Mach-O*"$host_arch"* ]] || return 1
  # 仓颉组件的 apiVersion 与项目 compileSdkVersion 的编号独立。
  "$node_bin" -e '
    const { existsSync, readFileSync } = require("node:fs");
    const { join } = require("node:path");
    const files = ["oh-uni-package.json", "uni-package.json"];
    const manifest = files.map(file => join(process.argv[1], file)).find(file => existsSync(file));
    if (!manifest) process.exit(1);
    try {
      const { version } = JSON.parse(readFileSync(manifest, "utf8"));
      process.exitCode = typeof version === "string" && version.trim() ? 0 : 1;
    } catch {
      process.exitCode = 1;
    }
  ' "$sdk"
}

cangjie_sdk_candidates() {
  local index candidate
  matches=()
  for index in "$1"/**/cangjie-build-support/index.js(N.); do
    [[ "$index" == */"$cangjie_plugin"/index.js ]] || continue
    candidate="${index%/$cangjie_plugin/index.js}"
    if cangjie_sdk_ready "$candidate"; then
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
    print -u2 'SDL 镜像列出了仓颉归档。需要已核实的 API 24 制品地址和独立 SHA-256 才能安装。'
  else
    print -u2 'SDL 镜像缺少仓颉 SDK 制品。常规 CLT 不含 @ohos/cangjie-build-support。'
  fi
  print -u2 '请提供获授权的 API 24 仓颉 SDK ZIP（CANGJIE_SDK_ARCHIVE）或已核验的 SDL 镜像 ZIP 地址（CANGJIE_SDK_ARCHIVE_URL），以及独立校验值 CANGJIE_SDK_SHA256。'
  return 2
)

install_cangjie_sdk() (
  local archive="${CANGJIE_SDK_ARCHIVE:-}" url="${CANGJIE_SDK_ARCHIVE_URL:-}"
  local digest="${CANGJIE_SDK_SHA256:-}" stage checksum source candidate destination sdk_zip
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
  print -u2 -r -- "准备鸿蒙仓颉 SDK（API 24，macOS $host_arch）。来源 $source。用户缓存 $sdk_cache。"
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
  printf 'source=%s\nsha256=%s\napi=24\narch=%s\n' "$source" "${digest:l}" "$host_arch" > "$candidate/.jobs-sdk-receipt" || return 1
  if [[ -e "$destination" || -L "$destination" ]]; then
    if cangjie_sdk_ready "$destination"; then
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
  ' "$candidate" "$destination" && ! cangjie_sdk_ready "$destination"; then
    print -u2 '无法发布仓颉 SDK 到用户缓存。'
    return 1
  fi
  cangjie_sdk_ready "$destination" || return 2
  print -u2 -r -- "仓颉 SDK 已安装并通过预检 $destination"
  print -r -- "$destination"
)

prepare_cangjie_sdk() {
  local installed_sdk="$HOME/.cangjie-sdk" candidate digest="${CANGJIE_SDK_SHA256:-}"
  local -a candidates=()
  if [[ -n "${DEVECO_CANGJIE_PATH:-}${CANGJIE_BUILD_SUPPORT_PATH:-}" ]]; then
    support_dir="${CANGJIE_BUILD_SUPPORT_PATH:-${DEVECO_CANGJIE_PATH:-$installed_sdk}/$cangjie_plugin}"
    if [[ -f "$support_dir/index.js" && -r "$support_dir/index.js" ]]; then
      if [[ "$support_dir" == */"$cangjie_plugin" ]]; then
        installed_sdk="${support_dir%/$cangjie_plugin}"
      fi
      DEVECO_CANGJIE_PATH="${DEVECO_CANGJIE_PATH:-$installed_sdk}"
      return 0
    fi
    print -u2 -r -- "显式配置的仓颉插件目录缺少 index.js：$support_dir"
    return 2
  fi
  if [[ "$digest" =~ '^[[:xdigit:]]{64}$' ]]; then
    candidates=( "$sdk_cache"/sdk-"${digest:l}"(N/) "$sdk_cache"/sdk-"${digest:l}"-*(N/) )
  elif [[ -z "$digest${CANGJIE_SDK_ARCHIVE:-}${CANGJIE_SDK_ARCHIVE_URL:-}" ]]; then
    candidates=( "$installed_sdk" "$installed_sdk/6.1.1/cangjie" "$installed_sdk/6.1/cangjie" "$sdk_cache"/sdk-*(N/) )
  fi
  for candidate in "${candidates[@]}"; do
    if cangjie_sdk_ready "$candidate"; then
      DEVECO_CANGJIE_PATH="$candidate"
      support_dir="$candidate/$cangjie_plugin"
      return 0
    fi
  done
  DEVECO_CANGJIE_PATH="$(install_cangjie_sdk)" || return $?
  support_dir="$DEVECO_CANGJIE_PATH/$cangjie_plugin"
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
  local host_arch sdk_cache support_dir
  export DEVECO_SDK_HOME="$tool_root/sdk"
  export DEVECO_NODE_HOME="$tool_root/tool/node"
  if [[ ! -x "$node_bin" || ! -f "$hvigor_js" || ! -x "$ohpm_bin" || ! -d "$DEVECO_SDK_HOME/default/openharmony/ets" ]]; then
    print -u2 'The selected HarmonyOS toolchain lacks Node, Hvigor, OHPM or the SDK.'
    return 2
  fi

  if [[ ! -d "$DEVECO_SDK_HOME/default/openharmony/native/sysroot" ]]; then
    print -u2 'The HarmonyOS SDK is missing its native sysroot. Use the complete DevEco SDK.'
    return 2
  fi
  host_arch="$(/usr/bin/uname -m)"
  sdk_cache="$HOME/Library/Caches/JobsSoftwareEnvironments/HarmonyOS/Cangjie/api24-$host_arch"
  prepare_cangjie_sdk || return $?
  export DEVECO_CANGJIE_PATH="${DEVECO_CANGJIE_PATH:A}"
  export CANGJIE_BUILD_SUPPORT_PATH="${support_dir:A}"

  export PATH="${node_bin:h}:$PATH"
  export npm_config_offline=true
  links="$(mktemp -d "${TMPDIR:-/tmp}/jobs-harmony-cangjie-hvigor.XXXXXX")"
  trap cleanup EXIT
  mkdir -p "$links/node_modules/@ohos"
  ln -s "$tool_root/hvigor/hvigor" "$links/node_modules/@ohos/hvigor"
  ln -s "$tool_root/hvigor/hvigor-ohos-plugin" "$links/node_modules/@ohos/hvigor-ohos-plugin"
  ln -s "$CANGJIE_BUILD_SUPPORT_PATH" "$links/node_modules/@ohos/cangjie-build-support"
  export NODE_PATH="$links/node_modules"

  cd "$project_dir"
  "$ohpm_bin" install --all --strict_ssl true --retry_times 0 --fetch_timeout 10000
  "$node_bin" "$hvigor_js" --mode module -p product=default -p module=entry@default assembleHap --no-daemon --no-parallel --optimization-strategy memory --offline
}

main "$@"

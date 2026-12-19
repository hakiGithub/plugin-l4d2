#!/usr/bin/env bash
#
# Build plugin-l4d2 from this standalone repository.
#
# Usage:
#   bash scripts/build.sh                  # build frontend + JAR (tests skipped for speed)
#   bash scripts/build.sh --with-tests     # also run the Java test suite
#   bash scripts/build.sh --skip-frontend  # reuse existing resources/ui
#   bash scripts/build.sh --skip-frontend --skip-tests
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CORE_DIR="${ROOT_DIR}/plugin-l4d2-core"
FRONTEND_DIR="${ROOT_DIR}/frontend"
UI_DIR="${CORE_DIR}/src/main/resources/ui"

SKIP_FRONTEND=0
SKIP_TESTS=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skip-frontend) SKIP_FRONTEND=1; shift ;;
    --skip-tests) SKIP_TESTS=1; shift ;;
    --with-tests) SKIP_TESTS=0; shift ;;
    *) echo "未知参数: $1" >&2; exit 1 ;;
  esac
done

if [[ ${SKIP_FRONTEND} -eq 0 ]]; then
  echo "[plugin-l4d2] 构建前端..."
  cd "${FRONTEND_DIR}"
  if [[ ! -d node_modules || ! -d node_modules/vite ]]; then
    npm ci
  fi
  npm run build
  [[ -s "${UI_DIR}/index.html" ]] || { echo "错误: 前端构建未生成 ${UI_DIR}/index.html" >&2; exit 1; }
  echo "[plugin-l4d2] 前端产物就绪: ${UI_DIR}"
else
  echo "[plugin-l4d2] 跳过前端构建"
fi

if [[ ! -d "${CORE_DIR}/src/main/resources/builtin-plugins" ]]; then
  echo "[plugin-l4d2] 提示: 缺少 builtin-plugins/，内置插件市场将为空；可运行 bash download-plugin-assets.sh" >&2
fi

MVN_ARGS=(-f "${ROOT_DIR}/pom.xml" -pl plugin-l4d2-core -am clean package)
if [[ ${SKIP_TESTS} -eq 1 ]]; then
  MVN_ARGS+=(-DskipTests)
fi

echo "[plugin-l4d2] Maven 打包..."
mvn -B "${MVN_ARGS[@]}"

JAR="${CORE_DIR}/target/plugin-l4d2-core-1.0.0.jar"
[[ -s "${JAR}" ]] || { echo "错误: 未生成插件 JAR ${JAR}" >&2; exit 1; }
echo "[plugin-l4d2] 构建完成: ${JAR}"

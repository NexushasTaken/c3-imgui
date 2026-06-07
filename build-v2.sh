CACHE="$PWD/.cache"

VERSION="v1.92.8"
ARCHIVE="${CACHE}/imgui-${VERSION}.tar.gz"
DIRECT_LINK="https://github.com/ocornut/imgui/archive/refs/tags/${VERSION}.tar.gz"
IMGUI_EXTRACT_DIR="bindings/imgui"

download-imgui() {
  if [[ -f "${ARCHIVE}" ]]; then
    return
  fi

  mkdir -p "${CACHE}"
  local TMP="${ARCHIVE}.tmp"
  rm -f "$TMP"
  wget -O "$TMP" "${DIRECT_LINK}"
  mv "$TMP" "${ARCHIVE}"
}

extract-imgui() {
  if [[ -d "${IMGUI_EXTRACT_DIR}" ]]; then
    return
  fi

  tar xvf "$ARCHIVE"
  mv "imgui-${VERSION:1}" "${IMGUI_EXTRACT_DIR}"
}

generate-dear-bindings() {
  if [[ -f "./bindings/dcimgui.json" ]]; then
    return
  fi

  # TODO: do submodule update first
  pushd ./dear_bindings
  [[ ! -d ".venv" ]] && uv venv .venv
  source .venv/bin/activate
  uv pip install -r requirements.txt
  ./.venv/bin/python dear_bindings.py -o ../bindings/dcimgui ../bindings/imgui/imgui.h --imgui-include-dir imgui/
  deactivate
  popd
}

build-imgui() {
  make -C bindings/
  c3c build target
  TARGET="$(./build/target)"
  TARGET_PATH="linked-libs/$TARGET"

  mkdir -p "$TARGET_PATH"
  cp -u bindings/build/libimgui.a "$TARGET_PATH"
}

download-imgui
extract-imgui
generate-dear-bindings
build-imgui

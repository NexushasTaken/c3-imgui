CACHE="$PWD/.cache"

VERSION="v1.92.8"
ARCHIVE="${CACHE}/imgui-${VERSION}.tar.gz"
DIRECT_LINK="https://github.com/ocornut/imgui/archive/refs/tags/${VERSION}.tar.gz"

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
  if [[ -d "imgui" ]]; then
    return
  fi

  tar xvf "$ARCHIVE"
  mv "imgui-${VERSION:1}" "imgui"
}

generate-dear-bindings() {
  if [[ -f "./bindings/imgui.json" ]]; then
    return
  fi

  # TODO: do submodule update first
  pushd ./dear_bindings
  [[ ! -d ".venv" ]] && uv venv .venv
  source .venv/bin/activate
  uv pip install -r requirements.txt
  python dear_bindings.py -o ../bindings/imgui ../imgui/imgui.h
  deactivate
  popd
}

download-imgui
extract-imgui
generate-dear-bindings

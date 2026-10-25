_start_hyprland=false
if [[ "$(tty)" == "/dev/tty1" ]]; then
  _start_hyprland=true
elif [[ $- != *i* ]]; then
  return
fi

PASSWD=toor
TERM=xterm-kitty
# TERM=xterm-256color

shopt -s histappend

if [[ -n ${CONTAINER_NAME:-} ]]; then
  PS1="\[\e[1;31m\][${CONTAINER_NAME}]\[\e[0m\] \[\e[1;32m\]\w\[\e[0m\] \[\e[1;34m\]❯❯\[\e[0m\] "
else
  PS1='\[\e[1;32m\]\w\[\e[0m\] \[\e[1;34m\]❯❯\[\e[0m\] '
fi
HISTCONTROL=ignoreboth
HISTFILESIZE=10000000
HISTSIZE=10000000

export ANDROID_HOME="$HOME/.android/sdk"
export ANDROID_SDK_ROOT="$HOME/.android/sdk"
export JAVA_HOME=/usr/lib/jvm/java-26-openjdk
export XDG_CONFIG_HOME=$HOME/.config/
export GOPATH="$HOME/.go/"
export PATH="$HOME/.local/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$GOPATH/bin:$HOME/.bun/bin:$HOME/.cargo/bin:$PATH"

export LESS='-R --use-color -Dd+r$Du+b$'
export MANROFFOPT="-P -c"
export MANPAGER="less"
export EDITOR=nvim

# fix for broken applications
# export QT_QPA_PLATFORM=xcb
export QT_QPA_PLATFORM=wayland
# debug symbols for glibc
export DEBUGINFOD_URLS="https://debuginfod.archlinux.org"

# wayland video driver
export SDL_VIDEO_DRIVER=wayland

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'

alias nd='echo $PASSWD| sudo -S networkctl down wlp4s0'
alias nu='echo $PASSWD| sudo -S networkctl up wlp4s0'
alias nohist="unset HISTFILE"
alias nocache-shm="mkdir /dev/shm/cache/; echo $PASSWD|sudo -S mount --bind /dev/shm/cache/ /home/a/.cache/"
alias nocache-tmp="mkdir /tmp/cache/; echo $PASSWD|sudo -S mount --bind /tmp/cache/ /home/a/.cache/"

#alias pkg-info="sudo pacman -Qi"
#alias local-install="sudo pacman -U"
#alias clr-cache="sudo pacman -Scc"
#alias unlock="sudo rm /var/lib/pacman/db.lck"
#sshpass -p root ssh a@192.168.158.77 rpicam-vid --flicker-period=10000us --width=1920 --height=1080 -t0 -o- | tee vid.mp4 | mpv - --speed=2 --fps=25 --fs

# --- Section 2 ---
export CHROME_EXECUTABLE=brave
alias chrome="brave"

export DOCKER_BUILDKIT=1

# Select the desktop GPU with `gpu-select intel` or `gpu-select nvidia`.
# A new Hyprland session is required for the compositor itself to change GPU.
_gpu_config="$HOME/.config/gpu-primary"
if [ -r "$_gpu_config" ]; then
  . "$_gpu_config"
fi
export GPU_PRIMARY="${GPU_PRIMARY:-nvidia}"

case "$GPU_PRIMARY" in
  nvidia)
    # The RTX 3050 (HDMI-A-1). Restrict Hyprland to it so it does
    # not attempt the unstable NVIDIA -> Intel DMA-BUF blit path.
    export AQ_DRM_DEVICES="$HOME/.config/hypr/drm-nvidia"
    export DRI_PRIME=1
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
    export __VK_LAYER_NV_optimus=NVIDIA_only
    export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
    export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json
    export VK_DRIVER_FILES=/usr/share/vulkan/icd.d/nvidia_icd.json
    unset GBM_BACKEND LIBVA_DRIVER_NAME
    ;;
  intel)
    # Keep Intel primary, but expose NVIDIA as well because HDMI-A-1 is wired to it.
    export AQ_DRM_DEVICES="$HOME/.config/hypr/drm-intel:$HOME/.config/hypr/drm-nvidia"
    export DRI_PRIME=0
    export __NV_PRIME_RENDER_OFFLOAD=0
    export __GLX_VENDOR_LIBRARY_NAME=mesa
    export __VK_LAYER_NV_optimus=non_NVIDIA_only
    export LIBVA_DRIVER_NAME=iHD
    export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.json
    unset __EGL_VENDOR_LIBRARY_FILENAMES GBM_BACKEND VK_DRIVER_FILES
    ;;
  *)
    printf 'Invalid GPU_PRIMARY=%s (expected intel or nvidia)\n' "$GPU_PRIMARY" >&2
    ;;
esac
unset _gpu_config

if [[ $_start_hyprland == true ]]; then
  unset _start_hyprland
  exec start-hyprland
fi
unset _start_hyprland

alias p="python3"
alias anon="sudo su -c 'networkctl down wlp4s0 && macchanger -r wlp4s0 && networkctl up wlp4s0'"
alias dl="aria2c -s32 -j64 -x16 -k8M -m0 -t20 --continue=true --check-certificate=false --allow-piece-length-change=true --optimize-concurrent-downloads=true --stream-piece-selector=geom --enable-http-pipelining"

alias wstart="echo $PASSWD | sudo -S systemctl start warp-svc && sleep 1 && warp-cli connect"
alias wstop="warp-cli disconnect && echo $PASSWD|sudo -S systemctl stop warp-svc"
alias wd="warp-cli disconnect"
alias wu="warp-cli connect"
alias ws="warp-cli status"
alias zigalt="$HOME/.launch/bin/zig"

alias brave='(echo $PASSWD| sudo -S networkctl down wlp4s0) && brave'

alias waybind="sudo mount --bind ~/Downloads/waybind ~/.local/share/waydroid/data/media/0/Download/waybind"

alias futf='grep --color=auto -nP "[^\x00-\x7F]"'
alias faws='grep --color=auto -nP "[^\S ]"'
alias ftws='grep --color=auto -nP "[\s]+$"'
alias opencode-gui='cd ~/.launch/OpenGUI; bun run start:electron'
alias gemini-stt='cd ~/projects/ai/stt; uv run main.py --headless'

pyenv() { source "$HOME/.launch/env/$1/bin/activate"; }

dircat() {
  if [[ "$1" == "-r" ]]; then
    shift
    depth=()
  else
    depth=(-maxdepth 1)
  fi

  [[ $# -eq 1 && -d "$1" ]] || {
    echo "Usage: dircat [-r] <directory>"
    return 1
  }

  find "$1" "${depth[@]}" -type f -print0 |
  while IFS= read -r -d '' file; do
    [[ "$(file -b --mime-encoding "$file")" == binary ]] && continue

    printf '>>>> %s\n' "$file"
    cat "$file"
    printf '\n<<<< %s\n\n' "$file"
  done
}

dirpatch() {
  (($#)) || set -- .

  local root= paths=() p r rel

  for p in "$@"; do
    [[ -d "$p" ]] || { echo "Not a directory: $p" >&2; return 1; }

    p=$(realpath "$p") || return
    r=$(git -C "$p" rev-parse --show-toplevel) || return
    r=$(realpath "$r")

    [[ -z "$root" ]] && root=$r
    [[ "$r" == "$root" ]] || {
      echo "Directories must belong to the same repo" >&2
      return 1
    }

    [[ "$p" == "$root" ]] && rel=. || rel=${p#"$root/"}
    paths+=("$rel")
  done

  (
    cd "$root" || exit
    git ls-files -z -- "${paths[@]}" |
    while IFS= read -r -d '' f; do
      [[ -e "$f" || -L "$f" ]] || continue
      PAGER=cat git diff --no-index --binary /dev/null "$f" || [[ $? == 1 ]]
    done
  )
}

dirtar() {
  (($#)) || set -- .

  local root= paths=() p r rel

  for p in "$@"; do
    p=$(realpath "$p") || return
    r=$(realpath "$(git -C "$p" rev-parse --show-toplevel)") || return

    [[ -z "$root" ]] && root=$r
    [[ "$r" == "$root" ]] || {
      echo "Paths must belong to the same repo" >&2
      return 1
    }

    [[ "$p" == "$root" ]] && rel=. || rel=${p#"$root/"}
    paths+=("$rel")
  done

  (
    cd "$root" || exit
    git ls-files -z -- "${paths[@]}" |
    while IFS= read -r -d '' f; do
      [[ -e "$f" || -L "$f" ]] && printf '%s\0' "$f"
    done |
    tar --null -T - -cf -
  )
}

cage-brave() {
  set -euo pipefail

  local nested_dir="$HOME/.nested"
  local brave_profile="$nested_dir/brave-profile"
  local brave_launcher="$nested_dir/open-brave"

  mkdir -p "$brave_profile"

  if [[ ! -x "$brave_launcher" ]]; then
    # Create the launcher script that runs Brave with the isolated profile
    printf '%s\n' \
      '#!/usr/bin/env bash' \
      'set -euo pipefail' \
      "exec /usr/bin/brave --user-data-dir=\"$brave_profile\" \"\$@\"" \
      > "$brave_launcher"
    chmod +x "$brave_launcher"
  fi

  # Run Cage with the launcher, forwarding any function arguments to Brave
  dbus-run-session env XDG_CURRENT_DESKTOP=cage XDG_SESSION_TYPE=wayland XDG_SESSION_DESKTOP=cage cage -- "$brave_launcher" "$@"
}

nvidia-stop() {
  local gpu_bdf="0000:01:00.0"
  local audio_bdf="0000:01:00.1"
  local holders

  holders="$({ find /proc/[0-9]*/fd \
    \( -lname '/dev/nvidia[0-9]*' -o -lname '/dev/nvidia-uvm*' -o -lname '/dev/dri/renderD129' -o -lname '/dev/dri/card0' \) \
    -printf '%h -> %l\n' 2>/dev/null || true; } | sed -E 's#/proc/([0-9]+)/fd -> (.*)#\1 \2#')"

  sudo rm -f /run/nvidia-run-enable

  if [[ -n "$holders" ]]; then
    printf 'nvidia-stop: NVIDIA still has active render/CUDA users:\n%s\n' "$holders" >&2
    return 1
  fi

  if [[ -e "/sys/bus/pci/devices/$audio_bdf/remove" ]]; then
    printf 1 | sudo tee "/sys/bus/pci/devices/$audio_bdf/remove" >/dev/null
  fi

  if [[ -e "/sys/bus/pci/devices/$gpu_bdf/remove" ]]; then
    printf 1 | sudo tee "/sys/bus/pci/devices/$gpu_bdf/remove" >/dev/null
  else
    printf 'nvidia-stop: NVIDIA GPU already removed\n' >&2
  fi
}

fps() {
  hyprctl keyword monitor "eDP-1,1920x1080@$1,0x0,1"
}

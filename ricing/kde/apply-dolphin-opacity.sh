#!/usr/bin/env bash
# 把 Dolphin 整窗 80% 不透明（KWin opacityactive=80）规则合并进 ~/.config/kwinrulesrc。
# 用户级，无需 sudo；--dry-run 只打印不写入。
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
RULES="$HOME/.config/kwinrulesrc"
DRY_RUN=0
[[ ${1:-} == --dry-run ]] && DRY_RUN=1
OPACITY="${DOLPHIN_OPACITY:-80}"
if ! [[ $OPACITY =~ ^[0-9]+$ ]] || (( OPACITY < 1 || OPACITY > 100 )); then
  echo "DOLPHIN_OPACITY 必须是 1-100（不透明度百分比）" >&2
  exit 1
fi

python3 - "$RULES" "$DRY_RUN" "$OPACITY" <<'PY'
import pathlib, re, sys, time

path = pathlib.Path(sys.argv[1])
dry = sys.argv[2] == "1"
opacity = sys.argv[3]
text = path.read_text() if path.exists() else ""
lines = text.splitlines()

# 找到/更新 Dolphin 规则
want = {
    "Description": "Dolphin translucency",
    "opacityactive": opacity,
    "opacityactiverule": "2",
    "opacityinactive": opacity,
    "opacityinactiverule": "2",
    "types": "1",
    "wmclass": "dolphin",
    "wmclassmatch": "2",
}

groups = {}
cur = None
for i, line in enumerate(lines):
    m = re.match(r"^\[(\d+)\]\s*$", line)
    if m:
        cur = int(m.group(1))
        groups[cur] = {"start": i, "end": len(lines), "keys": {}}
        continue
    m = re.match(r"^\[([^\]]+)\]\s*$", line)
    if m:
        cur = None
        continue
    if cur is not None:
        if "=" in line:
            k, v = line.split("=", 1)
            groups[cur]["keys"][k] = v
# 计算每个数字组结束位置
starts = sorted(groups)
for idx, g in enumerate(starts):
    groups[g]["end"] = groups[starts[idx + 1]]["start"] if idx + 1 < len(starts) else len(lines)

target = None
for g, info in groups.items():
    if info["keys"].get("Description") == "Dolphin translucency":
        target = g
        break

if target is None:
    target = max(starts, default=0) + 1
    # 追加新组
    lines += ["", f"[{target}]"]
    for k, v in want.items():
        lines.append(f"{k}={v}")
    groups[target] = {"start": len(lines) - 1, "end": len(lines), "keys": dict(want)}
    print(f"新增规则 [{target}]")
else:
    # 在组内替换/补键
    info = groups[target]
    body = lines[info["start"] + 1:info["end"]]
    keys = {}
    for line in body:
        if "=" in line:
            k, v = line.split("=", 1)
            keys[k] = v
    out = []
    for line in body:
        if "=" in line:
            k, v = line.split("=", 1)
            if k in want:
                out.append(f"{k}={want[k]}")
                keys.pop(k, None)
                continue
        out.append(line)
    for k, v in want.items():
        if k in keys:
            out.append(f"{k}={v}")
    lines[info["start"] + 1:info["end"]] = out
    print(f"更新规则 [{target}]")

# 更新 [General] count
maxg = max(groups.keys())
gl = None
for i, line in enumerate(lines):
    if line.strip() == "[General]":
        gl = i
        break
if gl is None:
    lines = ["[General]", f"count={maxg}", ""] + lines
else:
    ci = None
    for i in range(gl + 1, len(lines)):
        if lines[i].startswith("["):
            break
        if lines[i].startswith("count="):
            ci = i
            break
    if ci is None:
        lines.insert(gl + 1, f"count={maxg}")
    else:
        lines[ci] = f"count={maxg}"

new = "\n".join(lines) + "\n"
if dry:
    print("--- 将写入 kwinrulesrc ---")
    print(new)
else:
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        backup = path.with_name(path.name + ".bak-" + time.strftime("%Y%m%d-%H%M%S"))
        backup.write_text(text)
        print(f"备份：{backup}")
    path.write_text(new)
    print(f"写入：{path}")
PY

if ((! DRY_RUN)); then
  qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  echo "已通知 KWin 重读规则；重开 Dolphin 生效。"
fi

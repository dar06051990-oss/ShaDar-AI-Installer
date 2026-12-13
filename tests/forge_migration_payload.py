import ast
import copy
import json
import os
import re
import sys
import tempfile
from pathlib import Path

TARGET = "PRESET+TORCH215"
SOURCE = "PY313"
FIELDS = ("sampler", "scheduler", "step", "cfg", "width", "height", "batch_size")
MODEL_FIELDS = {"checkpoint": "forge_checkpoint_", "modules": "forge_additional_modules_",
                "dtype": "forge_unet_storage_dtype_"}
GLOBALS = {"checkpoint": "sd_model_checkpoint", "modules": "forge_additional_modules",
           "dtype": "forge_unet_storage_dtype"}

def read_json(path, default=None, optional=False):
    if optional and not path.exists():
        return copy.deepcopy(default)
    if path.stat().st_size > 32 * 1024 * 1024:
        raise ValueError(f"JSON is too large: {path.name}")
    return json.loads(path.read_text(encoding="utf-8-sig"))

def require_plain(path):
    # Reject config/preset links and junctions; do not touch model paths.
    for q in (path, *path.parents):
        if q.is_symlink() or (q.exists() and getattr(q.lstat(), "st_file_attributes", 0) & 0x400):
            raise ValueError(f"Linked configuration path: {q}")

def is_number(v):
    return type(v) in (int, float) and float("-inf") < v < float("inf")

def check_sampling(v):
    if not isinstance(v, dict) or not set(FIELDS[:-1]).issubset(v):
        raise ValueError("Invalid preset sampling schema")
    if set(v) - set(FIELDS) - {"dcfg", "shift"}:
        raise ValueError("Unsupported preset sampling schema")
    for k in ("sampler", "scheduler"):
        if not isinstance(v[k], str) or not v[k]:
            raise ValueError(f"Invalid {k}")
    for k in ("step", "width", "height", "batch_size"):
        if k in v and (type(v[k]) is not int or v[k] < (1 if k in ("step", "batch_size") else 0)):
            raise ValueError(f"Invalid {k}")
    for k in ("cfg", "dcfg", "shift"):
        if k in v and (not is_number(v[k]) or v[k] < 0):
            raise ValueError(f"Invalid {k}")

def check_preset(p):
    if not isinstance(p, dict) or set(p) - {"name","arch","t2i","hr","i2i","distill","shift","fps"}:
        raise ValueError("Unsupported preset schema")
    for k in ("name", "arch"):
        if not isinstance(p.get(k), str) or not p[k].strip():
            raise ValueError(f"Invalid preset {k}")
    for k in ("distill", "shift"):
        if k in p and type(p[k]) is not bool:
            raise ValueError(f"Invalid preset {k}")
    if "fps" in p and (type(p["fps"]) is not int or p["fps"] < 0):
        raise ValueError("Invalid fps")
    for k in ("t2i","hr","i2i"):
        check_sampling(p.get(k))

def model_value_ok(k, v):
    if k == "modules":
        return isinstance(v, list) and all(isinstance(s, str) for s in v)
    return isinstance(v, str) or (k == "checkpoint" and v is None)

def convert(config, builtin, existing, user):
    if not isinstance(config, dict) or not isinstance(existing, dict) or not isinstance(builtin, list) or not builtin:
        raise ValueError("Invalid configuration or preset JSON")
    if config.get("VERSION_UID") != SOURCE:
        raise ValueError("Unsupported old VERSION_UID: only PY313 is supported")
    if not isinstance(user, list):
        if isinstance(user, dict):
            user = [user]
        else:
            raise ValueError("Invalid user.json")
    config = copy.deepcopy(config)
    overrides = copy.deepcopy(existing)
    by_arch = {}
    names = set()
    for p in builtin:
        check_preset(p)
        if p["arch"] in by_arch or p["name"] in names:
            raise ValueError("Duplicate builtin arch/name")
        by_arch[p["arch"]] = p
        names.add(p["name"])
    for arch, p in overrides.items():
        check_preset(p)
        if arch not in by_arch or p["arch"] != arch:
            raise ValueError("Unknown or mismatched override architecture")
    effective = {a: overrides.get(a, p) for a, p in by_arch.items()}
    names = {p["name"] for p in effective.values()}
    if len(names) != len(effective):
        raise ValueError("Duplicate effective preset name")
    for p in user:
        if not isinstance(p, dict) or not isinstance(p.get("name"), str):
            raise ValueError("Invalid user preset")
        names.add(p["name"])
    old_active = config.get("forge_preset")
    records = config.get("forge_preset_models", {})
    if not isinstance(records, dict) or any(not isinstance(v, dict) for v in records.values()):
        raise ValueError("Invalid forge_preset_models")
    changed = 0
    kept = 0
    unsupported = set()
    for k in config:
        m = re.fullmatch(r"(.+?)_(?:t2i|i2i)_(?:sampler|scheduler|step|cfg|dcfg|shift|width|height|batch_size|hr_step|hr_cfg|hr_dcfg)", k)
        if m and m[1] not in by_arch:
            unsupported.add(m[1])
    for arch, original in by_arch.items():
        preset = copy.deepcopy(effective[arch])
        have_old = False
        if arch in overrides:
            kept += 1
        else:
            show = arch + "_show_shift"
            if show in config and not preset.get("distill", False):
                if type(config[show]) is not bool:
                    raise ValueError(f"Invalid {show}")
                preset["shift"] = config[show]
                have_old = True
            for mode, prefix in (("t2i","t2i"),("hr","t2i_hr"),("i2i","i2i")):
                for field in FIELDS + ("dcfg", "shift"):
                    key = f"{arch}_{prefix}_{field}"
                    if key not in config:
                        continue
                    dest = field
                    if field == "dcfg" and not preset.get("distill", False):
                        dest = "shift"
                        # If an explicit old shift exists, it wins.
                        if f"{arch}_{prefix}_shift" in config:
                            continue
                    preset[mode][dest] = config[key]
                    have_old = True
            if have_old:
                check_preset(preset)
                overrides[arch] = preset
                changed += 1
        rec = {}
        for dest, prefix in MODEL_FIELDS.items():
            key = prefix + arch
            if key in config:
                rec[dest] = config[key]
        if arch == old_active:
            for dest, key in GLOBALS.items():
                if key in config:
                    rec[dest] = config[key]
        if rec:
            for k, v in rec.items():
                if not model_value_ok(k, v):
                    raise ValueError(f"Invalid model selection: {arch}/{k}")
            # A previously migrated or edited record takes priority.
            records[preset["name"]] = {**rec, **records.get(preset["name"], {})}
    if old_active in effective:
        selected = effective[old_active]["name"]
    elif isinstance(old_active, str) and old_active in names:
        selected = old_active
    else:
        selected = next(iter(effective.values()))["name"]
        print("Previous preset unavailable; selected:", selected)
    config["forge_preset"] = selected
    config["forge_preset_models"] = records
    config["VERSION_UID"] = TARGET
    return config, overrides, changed, kept, sorted(unsupported)

def serialize(data):
    return (json.dumps(data, ensure_ascii=False, indent=4, allow_nan=False) + "\n").encode("utf-8")


# No Forge imports or execution: inspect the selected installation's source.
PATH_KEYS = {
    "temp_dir", "outdir_samples", "outdir_grids", "outdir_txt2img_samples",
    "outdir_hires_samples", "outdir_img2img_samples", "outdir_extras_samples",
    "outdir_videos", "outdir_txt2img_grids", "outdir_img2img_grids",
    "outdir_save", "outdir_init_images",
}

def read_source(path):
    require_plain(path)
    if path.stat().st_size > 8 * 1024 * 1024:
        raise ValueError(f"Source too large: {path.name}")
    return ast.parse(path.read_text(encoding="utf-8-sig"), filename=str(path))

def get_uid(tree):
    for node in tree.body:
        if isinstance(node, ast.Assign):
            names = node.targets
        elif isinstance(node, ast.AnnAssign):
            names = [node.target]
        else:
            continue
        if any(isinstance(n, ast.Name) and n.id == "VERSION_UID" for n in names):
            if isinstance(node.value, ast.Constant) and isinstance(node.value.value, str):
                return node.value.value
            raise ValueError("Unrecognized target VERSION_UID")
    return None

def literal(node):
    try:
        return True, ast.literal_eval(node)
    except (ValueError, TypeError, SyntaxError):
        return False, None

def option_specs(root):
    specs = {}
    primary = root / "modules" / "shared_options.py"
    if not primary.is_file():
        raise ValueError("Target core settings source not found; no changes made")
    for path in (primary, root / "modules_forge" / "shared_options.py"):
        if not path.is_file():
            continue
        for node in ast.walk(read_source(path)):
            if not isinstance(node, ast.Dict):
                continue
            for key, value in zip(node.keys, node.values):
                if not isinstance(key, ast.Constant) or not isinstance(key.value, str):
                    continue
                call = value
                while isinstance(call, ast.Call) and isinstance(call.func, ast.Attribute):
                    call = call.func.value
                if not isinstance(call, ast.Call) or not isinstance(call.func, ast.Name) or call.func.id != "OptionInfo" or not call.args:
                    continue
                known, default = literal(call.args[0])
                choices = None
                for arg in [*call.args[1:], *(kw.value for kw in call.keywords)]:
                    if isinstance(arg, ast.Dict):
                        for k, v in zip(arg.keys, arg.values):
                            if isinstance(k, ast.Constant) and k.value == "choices":
                                ok, values = literal(v)
                                if ok and isinstance(values, (tuple, list)):
                                    choices = values
                specs[key.value] = (known, default, choices)
    if not specs:
        raise ValueError("No core OptionInfo definitions found; no changes made")
    return specs

def target_output_dir(root):
    path = root / "modules" / "paths_internal.py"
    if not path.is_file():
        return None
    for node in read_source(path).body:
        if isinstance(node, ast.Assign) and any(isinstance(n, ast.Name) and n.id == "default_output_dir" for n in node.targets):
            val = node.value
            if (isinstance(val, ast.Call) and len(val.args) == 2
                and isinstance(val.args[0], ast.Name) and val.args[0].id == "data_path"
                and isinstance(val.args[1], ast.Constant) and val.args[1].value in ("output", "outputs")):
                return val.args[1].value
    return None

def adapt_options(cfg, specs):
    changes, warnings = [], []
    key = "quicksettings_accordion"
    if key in cfg and key in specs:
        known, default, choices = specs[key]
        old = cfg[key]
        new = old
        if known and type(default) is str and choices and set(choices) == {"Off", "Closed", "Opened"} and type(old) is bool:
            new = "Closed" if old else "Off"
        elif known and type(default) is bool and type(old) is str and old in ("Off", "Closed", "Opened"):
            new = old != "Off"
        if type(new) is not type(old) or new != old:
            cfg[key] = new
            changes.append(f"{key}: {old!r} -> {new!r}")
    # Diagnose other known incompatible literal types, never guess their conversion.
    for key, (known, default, choices) in sorted(specs.items()):
        if key not in cfg:
            continue
        v = cfg[key]
        if known and default is not None and type(default) in (str, bool, int, float, list, dict):
            expected = type(default)
            valid = type(v) is expected or (expected in (float, int) and type(v) in (float, int))
            if not valid:
                warnings.append(f"Review core option {key}: {type(v).__name__} != {expected.__name__}; kept unchanged")
        if choices and isinstance(v, (str, int, float, bool)) and v not in choices:
            warnings.append(f"Review core option {key}: value not among target choices; kept unchanged")
    return changes, warnings

def is_inside(root, path):
    try:
        return os.path.commonpath([os.path.normcase(str(root)), os.path.normcase(str(path))]) == os.path.normcase(str(root))
    except ValueError:
        return False

def path_plan(root, cfg, specs, output_name):
    dirs, warnings, changes = set(), [], []
    for key in sorted(PATH_KEYS & specs.keys()):
        if key not in cfg:
            if key == "temp_dir":
                # Verified current Forge Neo/Classic default: data_path/tmp.
                # If an older branch uses system TEMP, do not invent a setting.
                known, default, _ = specs[key]
                if not known:
                    dirs.add(root / "tmp")
            continue
        v = cfg[key]
        if not isinstance(v, str):
            continue
        if not v:
            continue  # explicit system TEMP / inherited output
        # Paths are interpreted relative to the selected installation (default data dir).
        p = Path(v)
        if p.drive and not p.is_absolute():
            warnings.append(f"Review drive-relative path {key}; left unchanged")
            continue
        if os.name == "nt" and p.anchor and not p.is_absolute():
            warnings.append(f"Review rooted path {key}; left unchanged")
            continue
        path = Path(os.path.abspath(p if p.is_absolute() else root / p))
        if path.is_dir():
            continue  # valid shared or local directory
        if not is_inside(root, path):
            # Rebase only a missing standard path demonstrably belonging to another Forge.
            # Do not change arbitrary external output or model locations.
            candidates = [(Path("tmp"), key == "temp_dir")]
            if output_name and key.startswith("outdir_"):
                for top in ("output", "outputs"):
                    tail = Path(top)
                    if path.name and path.parent.name.lower() == top:
                        tail = tail / path.name
                    candidates.append((tail, True))
            rebased = None
            for suffix, allowed in candidates:
                if not allowed or len(path.parts) <= len(suffix.parts):
                    continue
                if tuple(x.lower() for x in path.parts[-len(suffix.parts):]) != tuple(x.lower() for x in suffix.parts):
                    continue
                other = path
                for _ in suffix.parts:
                    other = other.parent
                if other != root and (other / "launch.py").is_file() and (other / "modules" / "shared_options.py").is_file():
                    relative = Path("tmp") if key == "temp_dir" else Path(output_name, *suffix.parts[1:])
                    rebased = root / relative
                    break
            if rebased is None:
                warnings.append(f"Missing external directory for {key}; kept unchanged")
                continue
            path = rebased
            cfg[key] = str(path.relative_to(root))
            changes.append(f"{key}: rebased missing standard Forge directory to {cfg[key]}")
        if path.exists() and not path.is_dir():
            warnings.append(f"Path for {key} is a file; kept unchanged")
            continue
        require_plain(path)
        dirs.add(path)
    # Create the detected default output root only, not arbitrary external paths.
    if output_name:
        default = root / output_name
        if not default.is_dir():
            require_plain(default)
            dirs.add(default)
    for path in dirs:
        if path.exists() and not path.is_dir():
            raise ValueError(f"Directory blocked by a file: {path}")
    return sorted(dirs, key=str), changes, warnings

def prepare(root):
    root = Path(root).absolute()
    config_path = root / "config.json"
    launch_path = root / "modules" / "launch_utils.py"
    require_plain(root)
    require_plain(config_path)
    target_uid = get_uid(read_source(launch_path))
    specs = option_specs(root)
    cfg = read_json(config_path, {}, optional=True)
    if not isinstance(cfg, dict):
        raise ValueError("config.json must be an object")
    original = copy.deepcopy(cfg)
    print("Selected target:", root)
    print("Target VERSION_UID:", target_uid or "(not declared)")
    print("Saved VERSION_UID:", cfg.get("VERSION_UID", "(not declared)"))
    warnings, messages, writes = [], [], []
    if target_uid == TARGET and cfg.get("VERSION_UID") == SOURCE:
        presets = root / "presets"
        builtin, overrides, user = (presets / n for n in ("builtin.json", "overrides.json", "user.json"))
        for path in (builtin, overrides, user):
            require_plain(path)
        existing = read_json(overrides, {}, optional=True)
        cfg, new_overrides, count, kept, unsupported = convert(
            cfg, read_json(builtin), existing, read_json(user, [], optional=True))
        if new_overrides != existing:
            writes.append((overrides, serialize(new_overrides)))
        messages.append(f"Preset migration: {count}; existing overrides preserved: {kept}")
        if unsupported:
            warnings.append("Unknown legacy architecture keys preserved: " + ", ".join(unsupported))
    elif target_uid and cfg.get("VERSION_UID") != target_uid and config_path.exists():
        warnings.append("Unknown VERSION_UID transition: not changed; Forge may still require migration")
    change, warn = adapt_options(cfg, specs)
    messages.extend(change)
    warnings.extend(warn)
    dirs, change, warn = path_plan(root, cfg, specs, target_output_dir(root))
    messages.extend(change)
    warnings.extend(warn)
    if cfg != original:
        writes.append((config_path, serialize(cfg)))
    for message in messages:
        print("CHANGE:", message)
    for path in dirs:
        print("CREATE DIRECTORY:", path)
    for path, _ in writes:
        print("UPDATE FILE:", path.relative_to(root))
    for warning in warnings:
        print("WARNING:", warning)
    print("Extension settings, UI config, models, packages and launcher are not modified.")
    return writes, dirs, warnings

def migrate(root, apply=False):
    writes, dirs, warnings = prepare(root)
    if not apply:
        return "SHADAR_MIGRATION_PLAN" if writes or dirs else "SHADAR_MIGRATION_SKIP"
    # Stage all JSON before replacing anything. Keep the existing UID until the
    # preset override write succeeds. No automatic backup archive.
    staged = []
    try:
        for path, data in writes:
            require_plain(path)
            fd, temp = tempfile.mkstemp(prefix=".shadar-migrate-", suffix=".tmp", dir=path.parent)
            staged.append((path, Path(temp)))
            with os.fdopen(fd, "wb") as stream:
                stream.write(data)
                stream.flush()
                os.fsync(stream.fileno())
        for path in dirs:
            require_plain(path)
            path.mkdir(parents=True, exist_ok=True)
        for path, temp in staged:
            os.replace(temp, path)
    finally:
        for _, temp in staged:
            temp.unlink(missing_ok=True)
    if not writes and not dirs:
        return "SHADAR_MIGRATION_SKIP"
    return "SHADAR_MIGRATION_OK"

if __name__ == "__main__":
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="backslashreplace")
    try:
        if len(sys.argv) != 3 or sys.argv[2] not in ("--plan", "--apply"):
            raise ValueError("Expected root and --plan or --apply")
        print(migrate(sys.argv[1], apply=sys.argv[2] == "--apply"))
    except Exception as exc:
        print(f"Migration error: {exc}", file=sys.stderr)
        sys.exit(1)

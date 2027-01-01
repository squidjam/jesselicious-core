#!/usr/bin/env python3
"""Build the pinned offline 3D squat pilot and four muscle-only body variants."""

from __future__ import annotations

import argparse
import copy
import hashlib
import json
import math
import shutil
import struct
import subprocess
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUTPUT = ROOT / "assets/data/exercise_3d_pilot"
SOURCE_REPOSITORY = "https://github.com/cihataykas/talktofit-3d-exercises"
SOURCE_REVISION = "af19398b6309c9985e064c4cedbbab2cdc6414cc"
JESSELICIOUS_ID = "qXTaZnJ"
UPSTREAM_ID = "barbell-squat"
SOURCE_RIG = "body-grip-male"
FORMS = ("good", "knees", "lean", "half")
SHOULDER_JOINTS = {"chest", "upperL", "upperR"}
HIP_JOINTS = {"pelvis", "thighL", "thighR"}
ARM_TRANSLATION_JOINTS = (
    "upperL",
    "fore0L",
    "fore1L",
    "fore2L",
    "gripL",
    "upperR",
    "fore0R",
    "fore1R",
    "fore2R",
    "gripR",
)

VARIANTS = (
    {"id": "a", "shoulderWidth": "narrow", "hipWidth": "wide", "shoulderScale": 0.78, "hipScale": 1.20, "shoulderTranslationOffset": 0.08},
    {"id": "b", "shoulderWidth": "wide", "hipWidth": "wide", "shoulderScale": 1.0, "hipScale": 1.20, "shoulderTranslationOffset": 0.0},
    {"id": "c", "shoulderWidth": "wide", "hipWidth": "narrow", "shoulderScale": 1.0, "hipScale": 0.82, "shoulderTranslationOffset": 0.0},
    {"id": "d", "shoulderWidth": "narrow", "hipWidth": "narrow", "shoulderScale": 0.78, "hipScale": 0.82, "shoulderTranslationOffset": 0.08},
)


def read_json(path: Path) -> Any:
    with path.open(encoding="utf-8") as handle:
        return json.load(handle)


def verify_source_revision(data: Path) -> Path:
    repository = data.resolve().parent
    revision = subprocess.check_output(
        ["git", "-C", str(repository), "rev-parse", "HEAD"], text=True
    ).strip()
    if revision != SOURCE_REVISION:
        raise ValueError(f"Expected upstream revision {SOURCE_REVISION}, found {revision}")
    return repository


def parse_clip(path: Path) -> tuple[bytes, dict[str, Any], int]:
    raw = path.read_bytes()
    if len(raw) < 16 or raw[:4] != b"TTF1":
        raise ValueError(f"Not a TTF1 clip: {path}")
    payload_start = struct.unpack_from("<I", raw, 4)[0]
    if payload_start < 16 or payload_start % 16 or payload_start >= len(raw):
        raise ValueError(f"Invalid TTF1 payload offset in {path}")
    header = json.loads(raw[8:payload_start].decode("utf-8").rstrip())
    return raw, header, payload_start


def rebuild_clip(raw: bytes, header: dict[str, Any], payload_start: int, payload: bytes) -> bytes:
    encoded = json.dumps(header, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    new_start = (8 + len(encoded) + 15) & ~15
    prefix = bytearray(new_start)
    prefix[:4] = raw[:4]
    struct.pack_into("<I", prefix, 4, new_start)
    prefix[8 : 8 + len(encoded)] = encoded
    prefix[8 + len(encoded) :] = b" " * (new_start - 8 - len(encoded))
    return bytes(prefix) + payload


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def transform_rig(source: bytes, header: dict[str, Any], variant: dict[str, Any]) -> bytes:
    layout = header["layout"]
    for name, (offset, size) in layout.items():
        if offset < 0 or size < 0 or offset + size > len(source):
            raise ValueError(f"Invalid rig section {name}")

    spans_start, spans_size = layout["spans"]
    bones_start, bones_size = layout["bones"]
    bind_start, bind_size = layout["bind"]
    spans = source[spans_start : spans_start + spans_size]
    bones = source[bones_start : bones_start + bones_size]
    if sum(spans) != len(bones) or bind_size != 16 * len(bones):
        raise ValueError("Rig influence arrays are inconsistent")

    result = bytearray(source)
    influence = 0
    for span in spans:
        for _ in range(span):
            joint_index = bones[influence]
            try:
                joint = header["joints"][joint_index]
            except IndexError as error:
                raise ValueError(f"Invalid joint index {joint_index}") from error
            if joint in SHOULDER_JOINTS:
                scale = variant["shoulderScale"]
            elif joint in HIP_JOINTS:
                scale = variant["hipScale"]
            else:
                scale = 1.0
            if scale != 1.0:
                position = bind_start + 16 * influence
                x = struct.unpack_from("<f", source, position)[0]
                if not math.isfinite(x):
                    raise ValueError("Non-finite position in rig bind data")
                struct.pack_into("<f", result, position, x * scale)
            influence += 1
    return bytes(result)


def transform_clip_payload(
    payload: bytes,
    clip_header: dict[str, Any],
    rig_header: dict[str, Any],
    variant: dict[str, Any],
) -> bytes:
    result = bytearray(payload)
    joints = rig_header["joints"]
    joint_indices = {name: index for index, name in enumerate(joints)}
    missing = set(ARM_TRANSLATION_JOINTS) - joint_indices.keys()
    if missing:
        raise ValueError(f"Missing arm joints for clip retargeting: {sorted(missing)}")

    floats_per_frame = 12 * len(joints)
    for path in set(clip_header["paths"].values()):
        offset, size = clip_header["layout"][path]
        if offset < 0 or size < 0 or offset + size > len(payload) or size % (4 * floats_per_frame):
            raise ValueError(f"Invalid pose path section {path}")
        frame_count = size // (4 * floats_per_frame)
        for name in ARM_TRANSLATION_JOINTS:
            direction = 1 if name.endswith("L") else -1
            delta = direction * variant["shoulderTranslationOffset"]
            joint = joint_indices[name]
            for frame in range(frame_count):
                position = offset + 4 * (frame * floats_per_frame + 12 * joint + 3)
                x = struct.unpack_from("<f", payload, position)[0]
                struct.pack_into("<f", result, position, x + delta)
    return bytes(result)


def copy_equipment(data: Path, output: Path, clip_header: dict[str, Any]) -> list[str]:
    names: set[str] = set()
    for key in ("prop", "stationary"):
        if isinstance(clip_header.get(key), str):
            names.add(clip_header[key])
    names.update(piece[0] for piece in clip_header.get("pieces", []))
    names.update(clip_header.get("rigid", []))
    for name in sorted(names):
        for suffix in (".json", ".bin"):
            source = data / "equipment" / f"{name}{suffix}"
            if not source.is_file():
                raise FileNotFoundError(f"Missing required equipment asset: {source}")
            target = output / "equipment" / source.name
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
    return sorted(names)


def generate(source_data: Path, output: Path) -> int:
    repository = verify_source_revision(source_data)
    source_clip_path = source_data / "clips" / f"{UPSTREAM_ID}-male.bin"
    raw_clip, clip_header, payload_start = parse_clip(source_clip_path)
    if clip_header.get("rig") != SOURCE_RIG:
        raise ValueError(f"Unexpected source rig: {clip_header.get('rig')}")
    if set(clip_header.get("paths", {})) != set(FORMS):
        raise ValueError("The source clip's form set changed; review the mapping before regenerating")

    source_rig_header = read_json(source_data / "rigs" / f"{SOURCE_RIG}.json")
    source_rig = (source_data / "rigs" / f"{SOURCE_RIG}.bin").read_bytes()
    source_rig_hash = sha256(source_rig)
    if clip_header.get("rigHash") != source_rig_hash:
        raise ValueError("Source clip does not match the pinned source rig hash")

    catalog = read_json(source_data / "catalog.json")
    source_exercise = next((item for item in catalog if item.get("id") == UPSTREAM_ID), None)
    if source_exercise is None:
        raise ValueError(f"Missing upstream catalog exercise {UPSTREAM_ID}")

    skin = source_data / "skins" / "male.jpg"
    if not skin.is_file():
        raise FileNotFoundError(f"Missing muscle-only source skin: {skin}")
    output.mkdir(parents=True, exist_ok=True)
    (output / "clips").mkdir(exist_ok=True)
    (output / "rigs").mkdir(exist_ok=True)
    (output / "skins").mkdir(exist_ok=True)
    shutil.copyfile(skin, output / "skins" / "male.jpg")
    shutil.copyfile(repository / "LICENSE", output / "LICENSE")
    equipment = copy_equipment(source_data, output, clip_header)

    catalog_entries = []
    variant_manifest = {}
    total_bytes = 0
    for variant in VARIANTS:
        suffix = variant["id"]
        rig_name = f"body-grip-{suffix}"
        clip_id = f"{UPSTREAM_ID}-{suffix}"
        rig_bytes = transform_rig(source_rig, source_rig_header, variant)
        rig_hash = sha256(rig_bytes)
        variant_clip_header = dict(clip_header)
        variant_clip_header["rig"] = rig_name
        variant_clip_header["rigHash"] = rig_hash
        clip_payload = transform_clip_payload(
            raw_clip[payload_start:], clip_header, source_rig_header, variant
        )
        clip_bytes = rebuild_clip(raw_clip, variant_clip_header, payload_start, clip_payload)

        rig_bin_path = output / "rigs" / f"{rig_name}.bin"
        rig_json_path = output / "rigs" / f"{rig_name}.json"
        clip_path = output / "clips" / f"{clip_id}-male.bin"
        rig_bin_path.write_bytes(rig_bytes)
        rig_json_path.write_text(json.dumps(source_rig_header, separators=(",", ":")), encoding="utf-8")
        clip_path.write_bytes(clip_bytes)
        total_bytes += len(rig_bytes) + len(clip_bytes)

        catalog_entry = copy.deepcopy(source_exercise)
        catalog_entry["id"] = clip_id
        catalog_entries.append(catalog_entry)
        variant_manifest[suffix] = {
            **variant,
            "nativeExerciseId": clip_id,
            "rigName": rig_name,
            "rigBinary": f"rigs/{rig_name}.bin",
            "rigMetadata": f"rigs/{rig_name}.json",
            "rigSha256": rig_hash,
            "clip": f"clips/{clip_id}-male.bin",
        }

    (output / "catalog.json").write_text(
        json.dumps(catalog_entries, ensure_ascii=False, separators=(",", ":")), encoding="utf-8"
    )
    source_form_metadata = {item["id"]: item for item in source_exercise.get("mistakes", [])}
    forms = [{"id": "good", "label": "Correct form", "kind": "correct"}]
    forms.extend(
        {
            "id": form_id,
            "label": source_form_metadata[form_id]["label"],
            "region": source_form_metadata[form_id]["region"],
            "kind": "mistake",
        }
        for form_id in FORMS[1:]
    )
    manifest = {
        "schemaVersion": 1,
        "runtimeNetworkRequired": False,
        "mappingPolicy": "reviewed-exact-match-v1",
        "source": {
            "repository": SOURCE_REPOSITORY,
            "revision": SOURCE_REVISION,
            "license": "MIT",
            "sourceRig": SOURCE_RIG,
            "sourceRigSha256": source_rig_hash,
            "sourceClip": f"{UPSTREAM_ID}-male.bin",
            "sourceClipSha256": sha256(raw_clip),
        },
        "sharedAssets": {
            "catalog": "catalog.json",
            "skin": "skins/male.jpg",
            "equipment": [
                {"id": name, "metadata": f"equipment/{name}.json", "binary": f"equipment/{name}.bin"}
                for name in equipment
            ],
        },
        "exercises": [
            {
                "jesseliciousId": JESSELICIOUS_ID,
                "jesseliciousName": "Barbell Full Squat",
                "upstreamId": UPSTREAM_ID,
                "upstreamName": source_exercise["name"],
                "mappingEvidence": "Reviewed Jesselicious back-squat instructions against the upstream barbell squat clip.",
                "modelSource": "body-grip-male muscle-only rig",
                "breastTissueIncluded": False,
                "forms": forms,
                "variants": variant_manifest,
            }
        ],
    }
    manifest_path = output / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    notice = (
        "The bundled exercise data is derived from the upstream repository at the pinned revision "
        f"{SOURCE_REVISION}. The MIT license and copyright notice are in LICENSE. The four local "
        "rigs transform the source muscle-only male rig's bind positions and retarget the existing "
        "arm tracks; no upstream logo or product branding is included.\n"
    )
    (output / "UPSTREAM-NOTICE.md").write_text(notice, encoding="utf-8")
    total_bytes += skin.stat().st_size
    total_bytes += sum((output / "equipment" / f"{name}{suffix}").stat().st_size for name in equipment for suffix in (".json", ".bin"))
    total_bytes += manifest_path.stat().st_size + (output / "catalog.json").stat().st_size + (output / "LICENSE").stat().st_size
    return total_bytes


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-data", type=Path, required=True, help="Pinned upstream repository's data directory")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="Local pilot asset directory")
    args = parser.parse_args()
    total = generate(args.source_data, args.output)
    print(f"Generated the four-variant offline squat pilot ({total:,} bytes) at {args.output}")


if __name__ == "__main__":
    main()
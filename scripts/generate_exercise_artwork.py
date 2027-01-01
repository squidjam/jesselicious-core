#!/usr/bin/env python3
"""Generate the offline four-provider exercise artwork manifest."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "lib/catalog/exercise_catalog.dart"
MANIFEST = ROOT / "assets/data/exercise_artwork_manifest.json"
REVIEW = ROOT / "docs/exercise-artwork-mapping-review.md"
EXPECTED_EXERCISE_COUNT = 515

SOURCES = {
    "still": {
        "repository": "AlexMollard/Open-Exercise-Art",
        "revision": "0f11ea4680746970e58b83448cdcdb64e4fc2793",
        "name": "Open Exercise Art / Ironvellum",
        "mediaLicense": "CC-BY-SA-4.0",
        "dataLicense": "CC-BY-SA-4.0",
        "format": "png",
    },
    "webp": {
        "repository": "AbanoubAmir/open-exercise-figures",
        "revision": "e70493854afa3a8ceb6d049e975b81f0c9d08f8c",
        "name": "Open Exercise Figures",
        "mediaLicense": "CC0-1.0",
        "dataLicense": "CC0-1.0",
        "format": "webp",
    },
    "flow": {
        "repository": "ozansozuozgit/flow-exercise-dataset",
        "revision": "961bb2739015da373daa43b960c28ee839fe93e6",
        "name": "Flow Exercise Dataset",
        "mediaLicense": "CC0-1.0",
        "dataLicense": "MIT",
        "format": "svg-sequence",
        "limitations": [
            "Upstream form/provenance review remains an explicit limitation.",
            "The upstream dataset contains AI-derived artwork; anatomy review is required."
        ],
    },
}

LICENSE_FILES = (
    ("still", "LICENSE-ARTWORK.md", "OPEN-EXERCISE-ART-CC-BY-SA-4.0.md"),
    ("still", "ATTRIBUTION.md", "OPEN-EXERCISE-ART-ATTRIBUTION.md"),
    ("webp", "LICENSE-CC0.txt", "OPEN-EXERCISE-FIGURES-CC0.txt"),
    ("flow", "ARTWORK-LICENSE", "FLOW-ARTWORK-CC0.txt"),
    ("flow", "NOTICE.md", "FLOW-NOTICE.md"),
)


def normalize(value: object) -> str:
    raw = str(value or "")
    if "Ã" in raw or "Â" in raw:
        raw = raw.encode("cp1252", "ignore").decode("utf-8", "replace")
    text = unicodedata.normalize("NFKD", raw)
    text = "".join(ch for ch in text if not unicodedata.combining(ch))
    text = text.lower().replace("&", " and ")
    return re.sub(r"[^a-z0-9]+", "", text)


EQUIPMENT = {
    "none": "bodyweight",
    "body weight": "bodyweight",
    "bodyweight": "bodyweight",
    "assisted bodyweight": "assisted",
    "body weight assisted": "assisted",
    "dumbell": "dumbbell",
    "dumbbells": "dumbbell",
    "barbell ez": "barbell",
    "ez barbell": "barbell",
    "ez bar": "barbell",
    "cable machine": "cable",
    "smith machine": "machine",
    "leverage machine": "machine",
    "weighted": "weight",
    "resistance band": "band",
    "band": "band",
}


def normalize_equipment(value: object) -> str:
    text = re.sub(r"\s+", " ", str(value or "").strip().lower())
    return EQUIPMENT.get(text, normalize(text))


def read_json(path: Path) -> Any:
    with path.open(encoding="utf-8") as handle:
        return json.load(handle)


def dart_string(block: str, field: str) -> str | None:
    quoted = r"""'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*" """
    match = re.search(rf"\b{field}:\s*({quoted.strip()})", block)
    if not match:
        return None
    value = match.group(1)[1:-1]
    return re.sub(r"""\\(['"\\])""", r"\1", value)


def parse_catalog() -> list[dict[str, Any]]:
    source = CATALOG.read_text(encoding="utf-8")
    blocks = re.findall(r"^  Exercise\((.*?)(?=^  Exercise\(|^\];)", source, re.MULTILINE | re.DOTALL)
    exercises: list[dict[str, Any]] = []
    for block in blocks:
        exercise_id = dart_string(block, "id")
        name = dart_string(block, "name")
        equipment = dart_string(block, "equipment")
        art = dart_string(block, "art")
        if not exercise_id or not name:
            continue
        aliases_match = re.search(r"\baliases:\s*\[(.*?)\]", block, re.DOTALL)
        aliases = (
            [
                re.sub(r"""\\(['"\\])""", r"\1", value[1:-1])
                for value in re.findall(r"""'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*" """.strip(), aliases_match.group(1))
            ]
            if aliases_match
            else []
        )
        exercises.append(
            {
                "id": exercise_id,
                "name": name,
                "aliases": aliases,
                "equipment": equipment or "Other",
                "art": art or "",
            }
        )
    if len(exercises) != EXPECTED_EXERCISE_COUNT:
        raise RuntimeError(
            f"Expected {EXPECTED_EXERCISE_COUNT} Jesselicious exercises, found {len(exercises)}"
        )
    if len({exercise["id"] for exercise in exercises}) != len(exercises):
        raise RuntimeError("Jesselicious exercise IDs are not unique")
    return exercises


def source_entries(provider: str, raw: Any) -> list[dict[str, Any]]:
    entries = raw["exercises"] if provider == "still" else raw
    output: list[dict[str, Any]] = []
    for entry in entries:
        if provider == "still" and not entry.get("png", {}).get("file"):
            continue
        if provider == "webp" and not entry.get("animation"):
            continue
        if provider == "flow" and not (entry.get("animation") or {}).get("frames"):
            continue
        output.append(
            {
                "id": str(entry["id"]),
                "name": entry["name"],
                "aliases": entry.get("aliases") or [],
                "equipment": entry.get("equipment", ""),
                "entry": entry,
            }
        )
    return output


def match_exercise(
    exercise: dict[str, Any], entries: list[dict[str, Any]]
) -> tuple[str | None, str, dict[str, Any] | None, list[dict[str, Any]]]:
    exact_name = normalize(exercise["name"])
    alias_names = {normalize(alias) for alias in exercise["aliases"] if normalize(alias)}
    primary: list[dict[str, Any]] = []
    alias: list[dict[str, Any]] = []
    for candidate in entries:
        source_names = {normalize(candidate["name"])}
        source_names.update(normalize(value) for value in candidate["aliases"])
        source_names.update(normalize(candidate["id"]) for _ in [0] if "-" in candidate["id"])
        if exact_name in source_names:
            primary.append(candidate)
        elif alias_names.intersection(source_names):
            alias.append(candidate)

    candidates = primary or alias
    if not candidates:
        return None, "unmatched", None, []
    if len(candidates) == 1:
        return ("exact-name" if primary else "exact-alias"), "matched", candidates[0], []

    local_equipment = normalize_equipment(exercise["equipment"])
    equipment_matches = [
        candidate
        for candidate in candidates
        if normalize_equipment(candidate["equipment"]) == local_equipment
    ]
    if len(equipment_matches) == 1:
        return "exact-equipment", "matched", equipment_matches[0], []

    summary = [
        {
            "id": candidate["id"],
            "name": candidate["name"],
            "equipment": candidate["equipment"],
        }
        for candidate in candidates
    ]
    return None, "ambiguous", None, summary


def raw_url(provider: str, path: str) -> str:
    source = SOURCES[provider]
    return (
        f"https://raw.githubusercontent.com/{source['repository']}/"
        f"{source['revision']}/{path}"
    )


def download(url: str, destination: Path, expected_sha256: str | None = None) -> str:
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.exists():
        digest = hashlib.sha256(destination.read_bytes()).hexdigest()
        if expected_sha256 is None or digest == expected_sha256:
            return digest
    request = urllib.request.Request(url, headers={"User-Agent": "jesselicious-artwork-migration"})
    with urllib.request.urlopen(request, timeout=120) as response:
        data = response.read()
    digest = hashlib.sha256(data).hexdigest()
    if expected_sha256 and digest != expected_sha256:
        raise RuntimeError(f"Checksum mismatch for {url}: {digest} != {expected_sha256}")
    destination.write_bytes(data)
    return digest


def mapped_media(
    provider: str, exercise: dict[str, Any], match: dict[str, Any]
) -> tuple[dict[str, Any], list[tuple[str, Path, str | None]]]:
    entry = match["entry"]
    base = ROOT / "assets/artwork" / provider
    downloads: list[tuple[str, Path, str | None]] = []
    if provider == "still":
        source_path = entry["png"]["file"]
        destination = base / f"{exercise['id']}.png"
        asset_path = destination.relative_to(ROOT).as_posix()
        downloads.append((source_path, destination, entry["png"].get("sha256")))
        return {
            "format": "png",
            "asset": asset_path,
            "sourceAsset": source_path,
            "sourceSha256": entry["png"].get("sha256"),
        }, downloads
    if provider == "webp":
        source_path = entry["animation"]
        destination = base / f"{exercise['id']}.webp"
        downloads.append((source_path, destination, None))
        return {
            "format": "webp",
            "asset": destination.relative_to(ROOT).as_posix(),
            "sourceAsset": source_path,
        }, downloads

    animation = entry["animation"]
    frames: list[str] = []
    asset_frames: list[str] = []
    for index, source_path in enumerate(animation["frames"]):
        destination = base / f"{exercise['id']}-{index}.svg"
        downloads.append((source_path, destination, None))
        frames.append(source_path)
        asset_frames.append(destination.relative_to(ROOT).as_posix())
    return {
        "format": "svg-sequence",
        "assets": asset_frames,
        "sourceAssets": frames,
        "sequence": animation.get("sequence", list(range(len(frames)))),
        "frameDurationMs": animation.get("frameDurationMs", 180),
        "provenance": animation.get("provenance"),
    }, downloads


def generate(args: argparse.Namespace) -> dict[str, Any]:
    exercises = parse_catalog()
    catalogs = {
        "still": source_entries("still", read_json(args.still)),
        "webp": source_entries("webp", read_json(args.webp)),
        "flow": source_entries("flow", read_json(args.flow)),
    }
    downloads: list[tuple[str, Path, str | None]] = []
    exercise_manifest: dict[str, Any] = {}
    review: dict[str, dict[str, list[dict[str, Any]]]] = {
        provider: {"unmatched": [], "ambiguous": []}
        for provider in ("original", *SOURCES)
    }
    summary: dict[str, dict[str, int]] = {
        "original": {"matched": 0, "unmatched": 0}
    }
    summary.update(
        {
            provider: {"matched": 0, "ambiguous": 0, "unmatched": 0}
            for provider in SOURCES
        }
    )

    for exercise in exercises:
        original_asset = f"assets/art/{exercise['art']}.txt" if exercise["art"] else ""
        original = {
            "status": "mapped" if original_asset and (ROOT / original_asset).is_file() else "missing",
            "format": "jesselicious-path-sequence",
            "asset": original_asset,
            "source": "original",
        }
        summary["original"][
            "matched" if original["status"] == "mapped" else "unmatched"
        ] += 1
        if original["status"] == "missing":
            review["original"]["unmatched"].append(
                {
                    "id": exercise["id"],
                    "name": exercise["name"],
                    "equipment": exercise["equipment"],
                    "aliases": exercise["aliases"],
                }
            )
        providers: dict[str, Any] = {"original": original}
        for provider, entries in catalogs.items():
            match_type, status, match, ambiguous = match_exercise(exercise, entries)
            summary[provider][status] += 1
            if match is None:
                providers[provider] = {
                    "status": status,
                    "reason": "No exact stable-name/alias/equipment match" if status == "unmatched"
                    else "Multiple exact candidates remain; manual review is required",
                    **({"candidates": ambiguous} if ambiguous else {}),
                }
                review[provider][status].append(
                    {
                        "id": exercise["id"],
                        "name": exercise["name"],
                        "equipment": exercise["equipment"],
                        "aliases": exercise["aliases"],
                        **({"candidates": ambiguous} if ambiguous else {}),
                    }
                )
                continue
            media, pending = mapped_media(provider, exercise, match)
            downloads.extend((raw_url(provider, source), target, digest) for source, target, digest in pending)
            providers[provider] = {
                "status": "mapped",
                "approval": "deterministic-exact-match-v1",
                "match": match_type,
                "sourceExerciseId": match["id"],
                "sourceName": match["name"],
                "sourceEquipment": match["equipment"],
                "sourceRevision": SOURCES[provider]["revision"],
                **media,
            }
        exercise_manifest[exercise["id"]] = {
            "name": exercise["name"],
            "equipment": exercise["equipment"],
            "aliases": exercise["aliases"],
            "providers": providers,
        }

    if not args.metadata_only:
        print(f"Downloading {len(downloads)} matched provider files...", file=sys.stderr)
        for index, (url, destination, digest) in enumerate(downloads, start=1):
            download(url, destination, digest)
            if index % 25 == 0 or index == len(downloads):
                print(f"  {index}/{len(downloads)}", file=sys.stderr)
        license_dir = ROOT / "assets/artwork/LICENSES"
        for provider, source_path, target_name in LICENSE_FILES:
            download(raw_url(provider, source_path), license_dir / target_name)

    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "schemaVersion": 1,
        "catalogVersion": 1,
        "inventoryCount": len(exercises),
        "policy": {
            "defaultProvider": "original",
            "fallbackProvider": "original",
            "allowAmbiguousAutomaticMatches": False,
            "runtimeNetworkRequired": False,
        },
        "sources": {
            "original": {
                "name": "Jesselicious original artwork",
                "repository": "squidjam/jesselicious-core",
                "revision": "cd0bc84537bf0102230b3c0a48730c59de523731",
                "mediaLicense": "See repository LICENSE / ATTRIBUTION.md",
                "format": "jesselicious-path-sequence",
            },
            **SOURCES,
        },
        "summary": summary,
        "exercises": exercise_manifest,
    }
    MANIFEST.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    write_review(payload, review)
    return payload


def render_review(payload: dict[str, Any], review: dict[str, dict[str, list[dict[str, Any]]]]) -> str:
    lines = [
        "# Exercise artwork mapping review",
        "",
        "Generated deterministically by `scripts/generate_exercise_artwork.py`. Runtime use is",
        "local-only. Ambiguous names are never activated automatically; missing provider art",
        "falls back to the original Jesselicious renderer.",
        "",
        "## Pilot preferences and privacy",
        "",
        "- The selected provider and per-exercise changes are stored only in the existing",
        "  local Jesselicious state and its user-controlled backups.",
        "- There is no renderer telemetry, network request, analytics event, or automatic",
        "  feedback submission.",
        "- Anonymous feedback remains disabled until a privacy-safe, explicit aggregation",
        "  and export design is reviewed.",
        "",
        "## Inventory",
        "",
        f"- Jesselicious exercises: **{payload['inventoryCount']}**",
        f"- Jesselicious original art: **{payload['summary']['original']['matched']} mapped**, "
        f"**{payload['summary']['original']['unmatched']} missing** "
        f"across {sum(1 for _ in (ROOT / 'assets/art').glob('*.txt'))} original illustration files",
    ]
    for provider in ("still", "webp", "flow"):
        totals = payload["summary"][provider]
        source = payload["sources"][provider]
        lines.append(
            f"- {source['name']}: **{totals['matched']} matched**, "
            f"**{totals['ambiguous']} ambiguous**, **{totals['unmatched']} unmatched** "
            f"(`{source['revision']}`)"
        )
    lines.extend(["", "## Manual review", ""])
    for provider in ("original", "still", "webp", "flow"):
        rows = review[provider]
        lines.extend([f"### {provider}", ""])
        if not rows["ambiguous"] and not rows["unmatched"]:
            lines.extend(["Complete coverage with no unresolved mappings.", ""])
            continue
        for status in ("ambiguous", "unmatched"):
            for item in rows[status]:
                candidates = item.get("candidates")
                suffix = ""
                if candidates:
                    suffix = " candidates=" + ", ".join(
                        f"{candidate['name']} [{candidate['id']}, {candidate.get('equipment') or '-'}]"
                        for candidate in candidates
                    )
                lines.append(
                    f"- `{item['id']}` {item['name']} — {status}"
                    f" (equipment: {item['equipment']}){suffix}"
                )
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def write_review(payload: dict[str, Any], review: dict[str, dict[str, list[dict[str, Any]]]]) -> None:
    REVIEW.parent.mkdir(parents=True, exist_ok=True)
    with REVIEW.open("w", encoding="utf-8", newline="\n") as handle:
        handle.write(render_review(payload, review))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--still", type=Path, required=True, help="Open Exercise Art catalogue.json")
    parser.add_argument("--webp", type=Path, required=True, help="Open Exercise Figures exercises.json")
    parser.add_argument("--flow", type=Path, required=True, help="Flow data/exercises.json")
    parser.add_argument("--metadata-only", action="store_true", help="Do not download matched assets")
    args = parser.parse_args()
    payload = generate(args)
    print(json.dumps(payload["summary"], indent=2))


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Собирает assets/data/duas.json из таблицы (CSV/TSV).

Ожидаемые столбцы (порядок не важен, лишние игнорируются):

    number, section, section_ky, section_ar, section_ru, icon,
    title_ky, title_ar, title_ru,
    arabic, translit_ky, translit_ru,
    translation_ky, translation_ar, translation_ru,
    source, source_ky, source_ar, source_ru,
    audio_url, tags

Пример:

    python3 tool/import_content.py texts.tsv -o assets/data/duas.json

Разделитель определяется по расширению файла (.tsv -> табуляция) либо
задаётся флагом --delimiter.
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import sys
import unicodedata
from collections import OrderedDict
from pathlib import Path

LANGS = ("ky", "ar", "ru", "en")


def slugify(value: str) -> str:
    """Латинский id раздела из произвольного заголовка."""
    normalized = unicodedata.normalize("NFKD", value)
    ascii_only = re.sub(r"[^a-zA-Z0-9]+", "-", normalized).strip("-").lower()
    if ascii_only:
        return ascii_only
    # Кириллица/арабица: берём устойчивый хеш, чтобы id не менялся между запусками.
    return "section-" + str(abs(hash(value.strip())) % 10_000)


def language_map(row: dict[str, str], prefix: str, fallback: str = "") -> dict[str, str]:
    """Собирает {'ky': ..., 'ru': ...} из столбцов вида prefix_ky, prefix_ru."""
    result: dict[str, str] = {}
    for lang in LANGS:
        value = (row.get(f"{prefix}_{lang}") or "").strip()
        if value:
            result[lang] = value
    if not result and fallback:
        value = (row.get(fallback) or "").strip()
        if value:
            return {lang: value for lang in LANGS}
    return result


def parse_rows(path: Path, delimiter: str | None) -> list[dict[str, str]]:
    if delimiter is None:
        delimiter = "\t" if path.suffix.lower() in {".tsv", ".tab"} else ","
    with path.open(encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle, delimiter=delimiter)
        if reader.fieldnames is None:
            raise SystemExit(f"{path}: не найдена строка заголовков")
        rows = []
        for row in reader:
            # Пропускаем полностью пустые строки.
            if any((value or "").strip() for value in row.values()):
                rows.append({(k or "").strip(): (v or "") for k, v in row.items()})
        return rows


def build(rows: list[dict[str, str]], content_source: str, is_sample: bool) -> dict:
    sections: "OrderedDict[str, dict]" = OrderedDict()
    duas: list[dict] = []
    warnings: list[str] = []

    for index, row in enumerate(rows, start=2):  # 1 — строка заголовков
        raw_section = (row.get("section") or "").strip()
        section_titles = language_map(row, "section", fallback="section")
        if not raw_section and not section_titles:
            raw_section = "Жалпы"
            section_titles = {"ky": "Жалпы"}
        section_id = slugify(raw_section or next(iter(section_titles.values())))

        if section_id not in sections:
            sections[section_id] = {
                "id": section_id,
                "order": len(sections) + 1,
                "icon": (row.get("icon") or "").strip() or None,
                "titles": section_titles or {"ky": raw_section},
                "subtitles": language_map(row, "subtitle"),
            }

        arabic = (row.get("arabic") or "").strip()
        if not arabic:
            warnings.append(f"строка {index}: нет арабского текста — пропущена")
            continue

        raw_number = (row.get("number") or "").strip()
        try:
            number = int(raw_number)
        except ValueError:
            number = len(duas) + 1
            if raw_number:
                warnings.append(
                    f"строка {index}: номер «{raw_number}» не число, поставлен {number}"
                )

        dua_id = (row.get("id") or "").strip() or str(number)
        translations = language_map(row, "translation")
        if "ky" not in translations:
            warnings.append(f"строка {index} (№{number}): нет кыргызского перевода")

        tags = [t.strip() for t in re.split(r"[,;]", row.get("tags") or "") if t.strip()]

        duas.append(
            {
                "id": dua_id,
                "number": number,
                "sectionId": section_id,
                "titles": language_map(row, "title"),
                "arabic": arabic,
                "transliterations": language_map(row, "translit"),
                "translations": translations,
                "source": language_map(row, "source", fallback="source"),
                "audioUrl": (row.get("audio_url") or "").strip() or None,
                "tags": tags,
            }
        )

    duas.sort(key=lambda item: item["number"])

    ids = [dua["id"] for dua in duas]
    duplicates = {i for i in ids if ids.count(i) > 1}
    if duplicates:
        warnings.append(f"повторяющиеся id: {', '.join(sorted(duplicates))}")

    for section in sections.values():
        if section["icon"] is None:
            del section["icon"]

    bundle = {
        "version": 1,
        "isSample": is_sample,
        "contentSource": content_source,
        "sections": list(sections.values()),
        "duas": duas,
    }
    return {"bundle": bundle, "warnings": warnings}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("input", type=Path, help="CSV или TSV с текстами")
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=Path("assets/data/duas.json"),
        help="куда писать JSON (по умолчанию assets/data/duas.json)",
    )
    parser.add_argument("--delimiter", default=None, help="разделитель столбцов")
    parser.add_argument("--source", default="", help="строка «источник текстов»")
    parser.add_argument(
        "--sample",
        action="store_true",
        help='пометить содержимое как демо-данные ("isSample": true)',
    )
    args = parser.parse_args()

    rows = parse_rows(args.input, args.delimiter)
    result = build(rows, args.source, args.sample)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", encoding="utf-8") as handle:
        json.dump(result["bundle"], handle, ensure_ascii=False, indent=2)
        handle.write("\n")

    bundle = result["bundle"]
    print(
        f"{args.output}: {len(bundle['duas'])} дуа, {len(bundle['sections'])} раздел(ов)"
    )
    for warning in result["warnings"]:
        print(f"  ! {warning}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Extract architecture source text from Markdown, text, DOCX, or text PDF."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Sequence
from xml.etree import ElementTree


SUPPORTED = {".md": "md", ".txt": "txt", ".docx": "docx", ".pdf": "pdf"}
WORD_NS = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}


class ExtractionError(Exception):
    def __init__(self, code: str, message: str):
        super().__init__(message)
        self.code = code
        self.message = message

    def __str__(self) -> str:
        return f"{self.code}: {self.message}"


@dataclass(frozen=True)
class ExtractionResult:
    path: str
    kind: str
    sha256: str
    text: str
    warnings: tuple[str, ...]


def _read_text(path: Path) -> tuple[str, tuple[str, ...]]:
    try:
        return path.read_text(encoding="utf-8-sig"), ()
    except UnicodeDecodeError as exc:
        raise ExtractionError("TEXT_ENCODING_UNSUPPORTED", "source must use UTF-8 text") from exc
    except OSError as exc:
        raise ExtractionError("SOURCE_READ_FAILED", str(exc)) from exc


def _text_in(element: ElementTree.Element) -> str:
    return "".join(node.text or "" for node in element.findall(".//w:t", WORD_NS)).strip()


def _read_docx(path: Path) -> tuple[str, tuple[str, ...]]:
    try:
        with zipfile.ZipFile(path) as archive:
            payload = archive.read("word/document.xml")
    except (OSError, KeyError, zipfile.BadZipFile) as exc:
        raise ExtractionError("DOCX_READ_FAILED", "DOCX package is unreadable or missing document.xml") from exc

    try:
        root = ElementTree.fromstring(payload)
    except ElementTree.ParseError as exc:
        raise ExtractionError("DOCX_READ_FAILED", "DOCX document XML is invalid") from exc

    body = root.find("w:body", WORD_NS)
    if body is None:
        raise ExtractionError("DOCX_READ_FAILED", "DOCX document body is missing")

    blocks: list[str] = []
    paragraph_tag = f"{{{WORD_NS['w']}}}p"
    table_tag = f"{{{WORD_NS['w']}}}tbl"
    for child in body:
        if child.tag == paragraph_tag:
            text = _text_in(child)
            if text:
                blocks.append(text)
        elif child.tag == table_tag:
            for row in child.findall("w:tr", WORD_NS):
                cells = [_text_in(cell) for cell in row.findall("w:tc", WORD_NS)]
                if any(cells):
                    blocks.append("\t".join(cells))
    return "\n".join(blocks), ()


def _read_pdf(path: Path) -> tuple[str, tuple[str, ...]]:
    try:
        from pypdf import PdfReader
    except ImportError as exc:
        raise ExtractionError(
            "PDF_DEPENDENCY_MISSING",
            "Install PDF support with: python -m pip install pypdf",
        ) from exc

    try:
        reader = PdfReader(str(path))
        if reader.is_encrypted:
            raise ExtractionError("PDF_ENCRYPTED", "password-protected PDFs are not supported")
        pages: list[str] = []
        warnings: list[str] = []
        for index, page in enumerate(reader.pages, start=1):
            text = (page.extract_text() or "").strip()
            if text:
                pages.append(text)
            else:
                warnings.append(f"PDF_PAGE_{index}_NO_TEXT")
    except ExtractionError:
        raise
    except Exception as exc:
        raise ExtractionError("PDF_READ_FAILED", "PDF is unreadable or invalid") from exc

    combined = "\n\n".join(pages).strip()
    if not combined:
        raise ExtractionError(
            "OCR_REQUIRED",
            "PDF contains no extractable text; scanned/image-only PDFs are not supported",
        )
    return combined, tuple(warnings)


def extract_input(path: Path) -> ExtractionResult:
    path = path.expanduser().resolve()
    if not path.exists() or not path.is_file():
        raise ExtractionError("SOURCE_NOT_FOUND", f"source file does not exist: {path}")

    kind = SUPPORTED.get(path.suffix.lower())
    if not kind:
        raise ExtractionError(
            "UNSUPPORTED_EXTENSION",
            "supported inputs are .md, .txt, .docx, and text-based .pdf",
        )

    try:
        raw = path.read_bytes()
    except OSError as exc:
        raise ExtractionError("SOURCE_READ_FAILED", str(exc)) from exc

    if kind in {"md", "txt"}:
        text, warnings = _read_text(path)
    elif kind == "docx":
        text, warnings = _read_docx(path)
    else:
        text, warnings = _read_pdf(path)

    text = text.strip()
    if not text:
        raise ExtractionError("SOURCE_EMPTY", "source contains no usable text")

    return ExtractionResult(
        path=str(path),
        kind=kind,
        sha256=hashlib.sha256(raw).hexdigest(),
        text=text,
        warnings=warnings,
    )


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Extract text from an architecture input source.")
    parser.add_argument("source", type=Path)
    args = parser.parse_args(argv)
    try:
        result = extract_input(args.source)
    except ExtractionError as exc:
        print(str(exc), file=sys.stderr)
        return 2
    print(json.dumps(asdict(result), ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

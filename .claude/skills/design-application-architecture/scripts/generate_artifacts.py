#!/usr/bin/env python3
"""Render the review HTML and finalize an approved architecture Markdown file."""

from __future__ import annotations

import argparse
import html
import json
import re
import sys
import textwrap
from pathlib import Path
from typing import Any, Sequence

SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

from validate_review_state import find_open_markers, load_state, validate_state  # noqa: E402


def _text(value: Any) -> str:
    if value is None:
        return ""
    if isinstance(value, (dict, list)):
        return json.dumps(value, ensure_ascii=False)
    return str(value)


def _h(value: Any) -> str:
    return html.escape(_text(value), quote=True)


def _items(values: Any, empty: str = "None recorded") -> str:
    if not isinstance(values, list) or not values:
        return f"<p class='muted'>{_h(empty)}</p>"
    rendered = []
    for value in values:
        if isinstance(value, dict):
            value = value.get("statement") or value.get("reason") or value.get("summary") or value
        rendered.append(f"<li>{_h(value)}</li>")
    return "<ul>" + "".join(rendered) + "</ul>"


def _flow(approach: dict[str, Any]) -> str:
    edges = approach.get("flow") if isinstance(approach.get("flow"), list) else []
    if not edges:
        return "<p class='muted'>No flow recorded.</p>"
    rows = []
    for edge in edges:
        if isinstance(edge, dict):
            rows.append(
                "<div class='edge'><span class='node'>"
                + _h(edge.get("from"))
                + "</span><span class='arrow' aria-hidden='true'>→</span><span class='node'>"
                + _h(edge.get("to"))
                + "</span></div>"
            )
        else:
            rows.append(f"<div class='edge'><span class='node'>{_h(edge)}</span></div>")
    return "".join(rows)


_NODE_W, _NODE_H, _GAP_X, _GAP_Y, _LABEL_COL, _PAD = 190, 64, 40, 84, 140, 24


def _clip(value: Any, limit: int) -> str:
    text = _text(value)
    return text if len(text) <= limit else text[: limit - 1] + "…"


def _wrap(value: Any, width: int = 24, lines: int = 2) -> list[str]:
    wrapped = textwrap.wrap(_text(value), width) or [""]
    if len(wrapped) > lines:
        wrapped = wrapped[:lines]
        wrapped[-1] = _clip(wrapped[-1] + "…", width)
    return wrapped


def _diagram_model(state: dict[str, Any]) -> tuple[str, list[dict[str, Any]], list[dict[str, Any]]] | None:
    """Return (title, layers, edges) from `architecture_diagram`, else derive from the selected approach flow."""
    diagram = state.get("architecture_diagram")
    if isinstance(diagram, dict) and isinstance(diagram.get("layers"), list) and isinstance(diagram.get("edges"), list):
        layers = [
            {
                "name": _text(layer.get("name")),
                "nodes": [n for n in layer.get("nodes", []) if isinstance(n, dict) and n.get("id")],
            }
            for layer in diagram["layers"]
            if isinstance(layer, dict)
        ]
        layers = [layer for layer in layers if layer["nodes"]]
        edges = [e for e in diagram["edges"] if isinstance(e, dict)]
        if layers:
            return _text(diagram.get("title") or "Detailed architecture flow"), layers, edges
    approaches = [a for a in state.get("approaches", []) if isinstance(a, dict)]
    chosen = next(
        (a for a in approaches if a.get("id") == state.get("selected_approach_id")),
        next((a for a in approaches if a.get("recommended") is True), approaches[0] if approaches else None),
    )
    flow = [e for e in (chosen or {}).get("flow", []) if isinstance(e, dict) and e.get("from") and e.get("to")]
    if not flow:
        return None
    names = list(dict.fromkeys(_text(x) for e in flow for x in (e["from"], e["to"])))
    depth = {name: 0 for name in names}
    for _ in names:
        for e in flow:
            depth[_text(e["to"])] = min(max(depth[_text(e["to"])], depth[_text(e["from"])] + 1), len(names))
    rows: dict[int, list[dict[str, Any]]] = {}
    for name in names:
        rows.setdefault(depth[name], []).append({"id": name, "label": name})
    layers = [{"name": f"Step {i + 1}", "nodes": rows[d]} for i, d in enumerate(sorted(rows))]
    edges = [{"from": e["from"], "to": e["to"], "label": e.get("label", ""), "kind": e.get("kind", "sync")} for e in flow]
    return f"Detailed architecture flow — {_text(chosen.get('name'))}", layers, edges


def _diagram(state: dict[str, Any]) -> str:
    model = _diagram_model(state)
    if not model:
        return "<p class='muted'>No architecture diagram has been recorded yet.</p>"
    title, layers, edges = model
    cols = max(len(layer["nodes"]) for layer in layers)
    inner_w = cols * _NODE_W + (cols - 1) * _GAP_X
    width = _LABEL_COL + inner_w + _PAD
    height = _PAD * 2 + len(layers) * _NODE_H + (len(layers) - 1) * _GAP_Y
    pos: dict[str, tuple[float, float, int]] = {}
    bands, boxes = [], []
    for i, layer in enumerate(layers):
        y = _PAD + i * (_NODE_H + _GAP_Y)
        count = len(layer["nodes"])
        row_w = count * _NODE_W + (count - 1) * _GAP_X
        x0 = _LABEL_COL + (inner_w - row_w) / 2
        bands.append(
            f"<rect class='band b{i % 2}' x='0' y='{y - _GAP_Y / 2 + 6:.0f}' width='{width}' height='{_NODE_H + _GAP_Y - 12}' rx='10'/>"
            f"<text class='layer-name' x='14' y='{y + _NODE_H / 2 + 4:.0f}'>{_h(_clip(layer['name'], 18))}</text>"
        )
        for k, node in enumerate(layer["nodes"]):
            x = x0 + k * (_NODE_W + _GAP_X)
            pos[_text(node["id"])] = (x, y, i)
            label = _wrap(node.get("label") or node["id"], 24, 2)
            detail = _wrap(node["detail"], 30, 1)[0] if node.get("detail") else ""
            text = "".join(
                f"<text class='n-title' x='{x + _NODE_W / 2:.0f}' y='{y + 20 + j * 15:.0f}'>{_h(line)}</text>"
                for j, line in enumerate(label)
            )
            if detail:
                text += f"<text class='n-detail' x='{x + _NODE_W / 2:.0f}' y='{y + _NODE_H - 9:.0f}'>{_h(detail)}</text>"
            boxes.append(f"<g><title>{_h(node.get('detail') or node.get('label') or node['id'])}</title><rect class='node-box' x='{x:.0f}' y='{y}' width='{_NODE_W}' height='{_NODE_H}' rx='10'/>{text}</g>")
    valid = [e for e in edges if _text(e.get("from")) in pos and _text(e.get("to")) in pos]
    slots: dict[tuple[str, str], list[int]] = {}
    for idx, e in enumerate(valid):
        sf, st = pos[_text(e["from"])], pos[_text(e["to"])]
        src_side = "bottom" if st[2] > sf[2] else "top"
        dst_side = "bottom" if st[2] < sf[2] else "top"
        slots.setdefault((_text(e["from"]), src_side), []).append(idx)
        slots.setdefault((_text(e["to"]), dst_side), []).append(idx)

    def anchor(node: str, side: str, idx: int) -> tuple[float, float]:
        x, y, _ = pos[node]
        group = slots[(node, side)]
        offset = (group.index(idx) - (len(group) - 1) / 2) * 16
        return x + _NODE_W / 2 + offset, y if side == "top" else y + _NODE_H

    paths = []
    for idx, e in enumerate(valid):
        a, b = _text(e["from"]), _text(e["to"])
        up, same = pos[b][2] < pos[a][2], pos[b][2] == pos[a][2]
        src_side = "top" if (up or same) else "bottom"
        dst_side = "bottom" if up else "top"
        (x1, y1), (x2, y2) = anchor(a, src_side, idx), anchor(b, dst_side, idx)
        if same:
            dy1 = dy2 = -46
        else:
            dy1, dy2 = (_GAP_Y * 0.55, -_GAP_Y * 0.55) if not up else (-_GAP_Y * 0.55, _GAP_Y * 0.55)
        c1, c2 = (x1, y1 + dy1), (x2, y2 + dy2)
        mx = (x1 + 3 * c1[0] + 3 * c2[0] + x2) / 8
        my = (y1 + 3 * c1[1] + 3 * c2[1] + y2) / 8
        kind = _text(e.get("kind")) if _text(e.get("kind")) in {"sync", "async", "data"} else "sync"
        label = _clip(e.get("label"), 28)
        paths.append(
            f"<path class='edge-line {kind}' marker-end='url(#arrow-{kind})' d='M{x1:.0f},{y1:.0f} C{c1[0]:.0f},{c1[1]:.0f} {c2[0]:.0f},{c2[1]:.0f} {x2:.0f},{y2:.0f}'/>"
            + (f"<text class='edge-label' x='{mx:.0f}' y='{my:.0f}'>{_h(label)}</text>" if label else "")
        )
    markers = "".join(
        f"<marker id='arrow-{k}' viewBox='0 0 10 10' refX='9' refY='5' markerWidth='7' markerHeight='7' orient='auto-start-reverse'><path class='m-{k}' d='M0,0 L10,5 L0,10 z'/></marker>"
        for k in ("sync", "async", "data")
    )
    components = "".join(
        f"<tr><td>{_h(n.get('label') or n['id'])}</td><td>{_h(layer['name'])}</td><td>{_h(n.get('detail') or '—')}</td></tr>"
        for layer in layers
        for n in layer["nodes"]
    )
    legend = (
        "<div class='legend'><span><i class='sw sync'></i>Synchronous call</span>"
        "<span><i class='sw async'></i>Asynchronous / queued</span><span><i class='sw data'></i>Data read/write</span></div>"
    )
    return (
        f"<h3>{_h(title)}</h3>{legend}"
        f"<div class='diagram'><svg xmlns='http://www.w3.org/2000/svg' role='img' aria-label='{_h(title)}' viewBox='0 0 {width:.0f} {height:.0f}' width='{width:.0f}' height='{height:.0f}'>"
        f"<defs>{markers}</defs>{''.join(bands)}{''.join(paths)}{''.join(boxes)}</svg></div>"
        f"<h4>Components in this diagram</h4><table><thead><tr><th>Component</th><th>Layer</th><th>Responsibility</th></tr></thead><tbody>{components}</tbody></table>"
    )


def _approaches(state: dict[str, Any]) -> str:
    cards = []
    selected = state.get("selected_approach_id")
    for approach in state.get("approaches", []):
        if not isinstance(approach, dict):
            continue
        recommended = approach.get("recommended") is True
        approach_id = _h(approach.get("id"))
        badge = "<span class='badge recommended'>Recommended</span>" if recommended else "<span class='badge'>Alternative</span>"
        if approach.get("id") == selected:
            badge += "<span class='badge selected'>Selected</span>"
        cards.append(
            f"""
            <article class="approach{' is-recommended' if recommended else ''}" data-approach-id="{approach_id}" data-recommended="{str(recommended).lower()}">
              <div class="card-head"><div><span class="eyebrow">{approach_id}</span><h3>{_h(approach.get('name'))}</h3></div><div>{badge}</div></div>
              <p class="summary">{_h(approach.get('summary'))}</p>
              <p><strong>Fit:</strong> {_h(approach.get('fit'))}</p>
              <div class="split"><div><h4>Advantages</h4>{_items(approach.get('pros'))}</div><div><h4>Trade-offs</h4>{_items(approach.get('cons'))}</div></div>
              <h4>Principal risks</h4>{_items(approach.get('risks'))}
              <h4>Compact flow</h4><div class="flow" data-flow="{approach_id}">{_flow(approach)}</div>
              <p class="score"><strong>Weighted score:</strong> {_h(approach.get('score', 'Not scored'))}</p>
            </article>
            """
        )
    return "".join(cards) or "<p>No approaches have been proposed yet.</p>"


def _criteria(state: dict[str, Any]) -> str:
    criteria = state.get("criteria") if isinstance(state.get("criteria"), dict) else {}
    rows = "".join(
        f"<tr><td>{_h(item.get('name'))}</td><td>{_h(item.get('weight'))}%</td></tr>"
        for item in criteria.get("items", [])
        if isinstance(item, dict)
    )
    score_heads = "".join(
        f"<th>{_h(item.get('id'))}</th>" for item in state.get("approaches", []) if isinstance(item, dict)
    )
    score_cells = "".join(
        f"<td>{_h(item.get('score', '—'))}</td>" for item in state.get("approaches", []) if isinstance(item, dict)
    )
    return f"""
      <div class="matrix-grid">
        <table><thead><tr><th>Criterion</th><th>Weight</th></tr></thead><tbody>{rows}</tbody></table>
        <table><thead><tr>{score_heads}</tr></thead><tbody><tr>{score_cells}</tr></tbody></table>
      </div>
      <p class="muted">Status: {_h(criteria.get('status', 'draft'))}; approved by {_h(criteria.get('approved_by') or 'not yet approved')}.</p>
    """


def _decisions(state: dict[str, Any]) -> str:
    blocks = []
    for item in state.get("decisions", []):
        if not isinstance(item, dict):
            continue
        blocks.append(
            f"""
            <article class="decision" data-decision-id="{_h(item.get('id'))}">
              <div class="card-head"><h3>{_h(item.get('topic'))}</h3><span class="eyebrow">{_h(item.get('id'))}</span></div>
              <p><strong>Decision:</strong> {_h(item.get('selected'))}</p>
              <p><strong>Rationale:</strong> {_h(item.get('rationale'))}</p>
              <h4>Guardrails</h4>{_items(item.get('guardrails'))}
              <h4>Reconsider when</h4>{_items(item.get('triggers'))}
            </article>
            """
        )
    return "".join(blocks) or "<p>No decisions recorded.</p>"


def _technology(state: dict[str, Any]) -> str:
    rows = []
    for item in state.get("technology_decisions", []):
        if isinstance(item, dict):
            alternatives = ", ".join(_text(x) for x in item.get("alternatives", [])) or "None recorded"
            rows.append(
                f"<tr><td>{_h(item.get('area'))}</td><td><strong>{_h(item.get('selected'))}</strong></td>"
                f"<td>{_h(alternatives)}</td><td>{_h(item.get('rationale'))}</td></tr>"
            )
    return "".join(rows) or "<tr><td colspan='4'>Technology selection has not started.</td></tr>"


def _coverage(state: dict[str, Any]) -> str:
    return "".join(
        f"<tr><td>{_h(item.get('area'))}</td><td><span class='status'>{_h(item.get('status'))}</span></td><td>{_h(item.get('reason'))}</td></tr>"
        for item in state.get("coverage", [])
        if isinstance(item, dict)
    )


def render_html(state: dict[str, Any]) -> str:
    project = state.get("project") if isinstance(state.get("project"), dict) else {}
    final = state.get("final_approval") if isinstance(state.get("final_approval"), dict) else {}
    selected = next(
        (x for x in state.get("approaches", []) if isinstance(x, dict) and x.get("id") == state.get("selected_approach_id")),
        None,
    )
    status = "Approved" if final.get("status") == "approved" else "In review"
    open_questions = [q for q in state.get("questions", []) if isinstance(q, dict) and q.get("status") != "answered"]
    revisions = [x.get("summary") for x in state.get("revisions", []) if isinstance(x, dict)]
    return f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{_h(project.get('name'))} — Architecture Review</title>
<style>
:root{{--ink:#172033;--muted:#5c6575;--line:#dfe4ea;--paper:#fff;--wash:#f4f6f9;--accent:#2854d7;--good:#08795c;--good-bg:#eaf8f2;--warn:#9b5b00}}*{{box-sizing:border-box}}body{{margin:0;background:var(--wash);color:var(--ink);font:15px/1.55 system-ui,-apple-system,Segoe UI,sans-serif}}main{{max-width:1180px;margin:auto;padding:32px 20px 64px}}header{{background:linear-gradient(135deg,#172f70,#2854d7);color:white;padding:28px;border-radius:18px;box-shadow:0 12px 34px #172f7024}}h1{{margin:4px 0;font-size:clamp(28px,5vw,46px);line-height:1.1}}h2{{margin:0 0 18px;font-size:25px}}h3{{margin:3px 0 8px}}h4{{margin:18px 0 5px}}section{{margin-top:26px;background:var(--paper);padding:25px;border:1px solid var(--line);border-radius:16px}}.eyebrow{{text-transform:uppercase;letter-spacing:.1em;font-size:12px;font-weight:800}}.meta{{display:flex;gap:10px;flex-wrap:wrap;margin-top:16px}}.badge,.status{{display:inline-block;border-radius:999px;padding:4px 10px;background:#e9edf5;font-size:12px;font-weight:750}}.recommended,.selected{{background:var(--good-bg);color:var(--good);margin-left:6px}}.approaches{{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,310px),1fr));gap:18px}}.approach,.decision{{border:1px solid var(--line);border-radius:14px;padding:20px;background:white}}.approach.is-recommended{{border:2px solid var(--good);box-shadow:0 10px 28px #08795c18}}.card-head{{display:flex;align-items:flex-start;justify-content:space-between;gap:12px}}.summary{{font-size:17px}}.split,.matrix-grid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:16px}}.flow{{display:grid;gap:7px;background:#f7f9fc;border-radius:10px;padding:12px;overflow:auto}}.edge{{display:flex;align-items:center;gap:8px;white-space:nowrap}}.node{{border:1px solid #cdd5e1;border-radius:8px;background:white;padding:7px 10px}}.arrow{{color:var(--accent);font-weight:900}}.muted{{color:var(--muted)}}.score{{border-top:1px solid var(--line);padding-top:12px}}table{{width:100%;border-collapse:collapse}}th,td{{text-align:left;padding:10px;border-bottom:1px solid var(--line);vertical-align:top}}th{{background:#f7f9fc}}ul{{padding-left:20px}}.decision-grid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(290px,1fr));gap:14px}}.diagram{{overflow:auto;border:1px solid var(--line);border-radius:12px;background:#fbfcfe;padding:6px;margin:10px 0 18px}}.diagram svg{{display:block;max-width:none;font-family:inherit}}.band.b0{{fill:#f1f4fa}}.band.b1{{fill:#f8f9fc}}.layer-name{{font-size:12px;font-weight:800;fill:#5c6575;text-transform:uppercase;letter-spacing:.06em}}.node-box{{fill:#fff;stroke:#2854d7;stroke-width:1.5}}.n-title{{font-size:13px;font-weight:700;fill:#172033;text-anchor:middle}}.n-detail{{font-size:10.5px;fill:#5c6575;text-anchor:middle}}.edge-line{{fill:none;stroke-width:1.8}}.edge-line.sync{{stroke:#2854d7}}.edge-line.async{{stroke:#9b5b00;stroke-dasharray:7 4}}.edge-line.data{{stroke:#08795c;stroke-dasharray:2 4}}.m-sync{{fill:#2854d7}}.m-async{{fill:#9b5b00}}.m-data{{fill:#08795c}}.edge-label{{font-size:11px;fill:#172033;text-anchor:middle;paint-order:stroke;stroke:#fff;stroke-width:4px;stroke-linejoin:round}}.legend{{display:flex;gap:18px;flex-wrap:wrap;font-size:13px;color:var(--muted)}}.sw{{display:inline-block;width:26px;height:0;border-top:2px solid;margin-right:6px;vertical-align:middle}}.sw.sync{{border-color:#2854d7}}.sw.async{{border-color:#9b5b00;border-top-style:dashed}}.sw.data{{border-color:#08795c;border-top-style:dotted}}@media(max-width:600px){{main{{padding:14px 10px 40px}}section,header{{padding:18px;border-radius:12px}}.edge{{white-space:normal}}}}
</style></head><body><main>
<header><span class="eyebrow">Software architecture review</span><h1>{_h(project.get('name'))}</h1><p>{_h(project.get('application_type'))} · Architecture before planning and code</p><div class="meta"><span class="badge">{_h(status)}</span><span class="badge">Selected: {_h(state.get('selected_approach_id') or 'Pending')}</span></div></header>
<section><h2>Executive summary</h2><p><strong>Selected direction:</strong> {_h(selected.get('name') if selected else 'Not selected')}</p><p>{_h(selected.get('summary') if selected else 'Architecture review is still in progress.')}</p><h3>Confirmed drivers</h3>{_items(state.get('facts'))}<h3>Open questions</h3>{_items(open_questions, 'No unresolved questions.')}</section>
<section id="detailed-flow"><h2>Detailed architecture flow</h2><p class="muted">One end-to-end picture of the selected (or currently recommended) architecture: layers top to bottom, with every component and how requests, background work, and data move between them.</p>{_diagram(state)}</section>
<section><h2>Architecture approaches</h2><p class="muted">All credible approaches remain visible. The recommendation is emphasized, not hidden from comparison.</p><div class="approaches">{_approaches(state)}</div></section>
<section><h2>Weighted decision matrix</h2>{_criteria(state)}</section>
<section><h2>Decision register</h2><div class="decision-grid">{_decisions(state)}</div></section>
<section><h2>Technology stack</h2><table><thead><tr><th>Layer</th><th>Selected</th><th>Alternatives</th><th>Rationale</th></tr></thead><tbody>{_technology(state)}</tbody></table></section>
<section><h2>Architecture coverage</h2><table><thead><tr><th>Area</th><th>Status</th><th>Reason</th></tr></thead><tbody>{_coverage(state)}</tbody></table></section>
<section><h2>Approval and revisions</h2><p><strong>Status:</strong> {_h(status)}</p><p><strong>Approved by:</strong> {_h(final.get('approved_by') or 'Pending')}</p><p><strong>Approved at:</strong> {_h(final.get('approved_at') or 'Pending')}</p><h3>Revision history</h3>{_items(revisions)}</section>
</main></body></html>"""


def _mermaid(approach: dict[str, Any] | None) -> str:
    if not approach:
        return "flowchart LR\n  Pending[Architecture pending]"
    lines = ["flowchart LR"]
    ids: dict[str, str] = {}
    for edge in approach.get("flow", []):
        if not isinstance(edge, dict):
            continue
        pair = []
        for key in ("from", "to"):
            label = _text(edge.get(key))
            if label not in ids:
                ids[label] = f"N{len(ids) + 1}"
            safe = label.replace('"', "'")
            pair.append((ids[label], safe))
        lines.append(f'  {pair[0][0]}["{pair[0][1]}"] --> {pair[1][0]}["{pair[1][1]}"]')
    return "\n".join(lines)


def _md_list(values: Any, empty: str = "None recorded.") -> str:
    if not isinstance(values, list) or not values:
        return empty
    output = []
    for value in values:
        if isinstance(value, dict):
            value = value.get("statement") or value.get("reason") or value.get("summary") or value
        output.append(f"- {_text(value)}")
    return "\n".join(output)


def render_markdown(state: dict[str, Any]) -> str:
    project = state["project"]
    approaches = [x for x in state["approaches"] if isinstance(x, dict)]
    selected = next(x for x in approaches if x.get("id") == state["selected_approach_id"])
    decisions = [x for x in state["decisions"] if isinstance(x, dict)]
    tech = [x for x in state["technology_decisions"] if isinstance(x, dict)]
    decision_register = []
    guardrails: list[Any] = []
    triggers: list[Any] = []
    for item in decisions:
        decision_register.append(
            f"### {item.get('id')} — {item.get('topic')}\n\n"
            f"- Decision: {_text(item.get('selected'))}\n"
            f"- Rationale: {_text(item.get('rationale'))}\n"
            f"- Important trade-off: {_text(item.get('tradeoff') or 'See rationale and rejected alternatives.')}\n"
            f"- Reconsider when: {', '.join(map(_text, item.get('triggers', []))) or 'No trigger recorded.'}"
        )
        guardrails.extend(item.get("guardrails", []))
        triggers.extend(item.get("triggers", []))
    rejected = [x for x in approaches if x.get("id") != selected.get("id")]
    tech_rows = "\n".join(
        f"| {_text(x.get('area'))} | {_text(x.get('selected'))} | {', '.join(map(_text, x.get('alternatives', []))) or 'None'} | {_text(x.get('rationale'))} |"
        for x in tech
    )
    coverage_by_area = {x.get("area"): x.get("reason") for x in state.get("coverage", []) if isinstance(x, dict)}

    def coverage(*names: str) -> str:
        found = [f"- {name}: {_text(coverage_by_area[name])}" for name in names if name in coverage_by_area]
        return "\n".join(found) or "See the approved decision register."

    approval = state["final_approval"]
    return f"""# {_text(project.get('name'))} — Approved Software Architecture

## Status and scope

- Status: Approved
- Selected approach: {_text(selected.get('id'))} — {_text(selected.get('name'))}
- Approved by: {_text(approval.get('approved_by'))}
- Approved at: {_text(approval.get('approved_at'))}
- Scope: Software architecture and technology stack for a new {_text(project.get('application_type'))} application.

## Architecture drivers and constraints

{_md_list(state.get('facts'))}

## Approved approach

**{_text(selected.get('name'))}.** {_text(selected.get('summary'))}

Fit: {_text(selected.get('fit'))}

Principal trade-offs:

{_md_list(selected.get('cons'))}

## System context and boundaries

```mermaid
{_mermaid(selected)}
```

{coverage('system-boundaries')}

## Component responsibilities

Component responsibilities follow the boundaries in the approved flow and decision register. Components must expose explicit interfaces and own their internal data and behavior.

## Request, data, and asynchronous flows

```mermaid
{_mermaid(selected)}
```

## Frontend architecture

{coverage('frontend')}

## Backend architecture

{coverage('backend')}

## Data and storage architecture

{coverage('data', 'storage')}

## Caching decision

{coverage('caching')}

## Rate limiting and abuse protection

{coverage('rate-limiting')}

## Queues, events, and background work

{coverage('queues-events')}

## Workload distribution and scaling

{coverage('workload-distribution', 'scaling')}

## Integrations

{coverage('integrations')}

## Identity, security, privacy, and compliance

{coverage('security', 'privacy', 'compliance')}

## Reliability, backup, and recovery

{coverage('reliability', 'backup-recovery')}

## Observability, configuration, and secrets

{coverage('observability', 'configuration', 'secrets')}

## Approved technology stack

| Area | Selected | Considered alternatives | Rationale |
|---|---|---|---|
{tech_rows}

## Decision register

{chr(10).join(decision_register)}

## Rejected alternatives

{_md_list([f"{x.get('id')} — {x.get('name')}: {x.get('summary')} Trade-offs: {', '.join(map(_text, x.get('cons', [])))}" for x in rejected])}

## Implementation guardrails

{_md_list(guardrails)}

## Risks, assumptions, and evolution triggers

Risks:

{_md_list(selected.get('risks'))}

Evolution triggers:

{_md_list(triggers)}

## Explicit exclusions

- Implementation plan, sprint plan, and task breakdown
- Application code and detailed endpoint contracts
- Full database schema
- Deployment-provider selection, infrastructure-as-code, CI/CD, and deployment runbooks
"""


def _atomic_write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(content.rstrip() + "\n", encoding="utf-8")
    temporary.replace(path)


def write_review(state_path: Path, output_dir: Path) -> tuple[Path, list[str]]:
    state = load_state(state_path)
    errors = validate_state(state, "review")
    if errors:
        return output_dir / "architecture-report.html", errors
    destination = output_dir / "architecture-report.html"
    _atomic_write(destination, render_html(state))
    return destination, []


def finalize(state_path: Path, output_dir: Path) -> tuple[list[Path], list[str]]:
    state = load_state(state_path)
    errors = validate_state(state, "finalize")
    if errors:
        return [], errors
    html_path = output_dir / "architecture-report.html"
    md_path = output_dir / "architecture.md"
    markdown = render_markdown(state)
    markers = find_open_markers(markdown)
    if markers:
        return [], [
            "OPEN_ITEMS_IN_ARCHITECTURE: architecture.md would contain unresolved markers ("
            + ", ".join(markers)
            + "); resolve them with the user before finalizing"
        ]
    try:
        _atomic_write(html_path, render_html(state))
        _atomic_write(md_path, markdown)
        if not html_path.exists() or not md_path.exists() or not html_path.stat().st_size or not md_path.stat().st_size:
            raise OSError("final artifacts were not written completely")
    except OSError as exc:
        return [], [f"ARTIFACT_WRITE_FAILED: {exc}"]
    state_path.unlink()
    return [html_path, md_path], []


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("html", "finalize"))
    parser.add_argument("state", type=Path)
    parser.add_argument("output_dir", type=Path)
    args = parser.parse_args(argv)
    try:
        if args.mode == "html":
            path, errors = write_review(args.state, args.output_dir)
            paths = [path]
        else:
            paths, errors = finalize(args.state, args.output_dir)
    except (OSError, ValueError, json.JSONDecodeError) as exc:
        print(f"ARTIFACT_FAILED: {exc}")
        return 2
    if errors:
        print("\n".join(errors))
        return 2
    for path in paths:
        print(path.resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

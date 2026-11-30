"""Render a grilling session's design tree as a knowledge-graph PNG.

Usage: python knowledge_graph.py <graph.json> <out.png>

graph.json:
{
  "title": "Session title",
  "nodes": [{"id": "Q1", "label": "Short decision text", "kind": "issue|decision|rejected|action"}],
  "edges": [{"from": "Q1", "to": "Q11", "label": "unblocks"}]
}
Needs: pip install matplotlib networkx
"""
import json
import sys
import textwrap

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import networkx as nx  # noqa: E402

COLORS = {"issue": "#f4a261", "decision": "#2a9d8f", "rejected": "#e76f51", "action": "#457b9d", "root": "#264653"}


def layered_pos(g):
    """Top-down layout by longest path from the roots, so the tree reads in rounds."""
    depth = {}
    for n in nx.topological_sort(g):
        preds = list(g.predecessors(n))
        depth[n] = 1 + max((depth[p] for p in preds), default=-1)
    layers = {}
    for n, d in depth.items():
        layers.setdefault(d, []).append(n)
    pos = {}
    for d, ns in layers.items():
        for i, n in enumerate(ns):
            pos[n] = ((i - (len(ns) - 1) / 2) * 3.2, -d * 2.2)
    return pos, max(len(v) for v in layers.values()), len(layers)


def main(src, out):
    data = json.load(open(src, encoding="utf-8"))
    g = nx.DiGraph()
    for n in data["nodes"]:
        g.add_node(n["id"], **n)
    for e in data["edges"]:
        g.add_edge(e["from"], e["to"], label=e.get("label", ""))
    if nx.is_directed_acyclic_graph(g):
        pos, width, height = layered_pos(g)
    else:
        pos = nx.spring_layout(g, seed=7, k=2.5)
        width = height = max(4, int(len(g) ** 0.5) + 2)

    fig, ax = plt.subplots(figsize=(max(10, width * 3.4), max(7, height * 2.4)))
    nx.draw_networkx_edges(g, pos, ax=ax, arrows=True, arrowsize=16, edge_color="#888", node_size=5200, connectionstyle="arc3,rad=0.05")
    nx.draw_networkx_edge_labels(g, pos, ax=ax, edge_labels=nx.get_edge_attributes(g, "label"), font_size=7, font_color="#555")
    for n, attrs in g.nodes(data=True):
        x, y = pos[n]
        text = f"{n}\n" + "\n".join(textwrap.wrap(attrs.get("label", ""), 22))
        ax.text(x, y, text, ha="center", va="center", fontsize=8, color="white",
                bbox=dict(boxstyle="round,pad=0.6", fc=COLORS.get(attrs.get("kind"), "#6c757d"), ec="none"))
    handles = [plt.Line2D([], [], marker="s", ls="", color=c, markersize=10, label=k) for k, c in COLORS.items()]
    ax.legend(handles=handles, loc="lower right", fontsize=8, frameon=False)
    ax.set_title(data.get("title", "Design tree"), fontsize=14)
    ax.axis("off")
    ax.margins(0.12)
    fig.tight_layout()
    fig.savefig(out, dpi=150)
    print(out)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

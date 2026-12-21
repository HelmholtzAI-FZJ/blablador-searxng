"""Update the pinned SearXNG Brave adapter and verify its request parameters."""
from pathlib import Path
import sys
from urllib.parse import parse_qs, urlsplit

path = Path(sys.argv[1])
source = path.read_text()
changes = (
    ("from urllib.parse import urlencode", "import os\nfrom urllib.parse import urlencode"),
    ('    if not api_key:\n', '    global api_key\n    api_key = os.environ.get("BRAVE_SEARCH_API_KEY") or api_key\n    if not api_key:\n'),
    ('{"day": "past_day", "week": "past_week", "month": "past_month", "year": "past_year"}',
     '{"day": "pd", "week": "pw", "month": "pm", "year": "py"}'),
    ('search_args["time_range"] =', 'search_args["freshness"] ='),
)
for old, new in changes:
    if source.count(old) != 1:
        raise ValueError(f"Pinned Brave adapter changed around {old!r}")
    source = source.replace(old, new)

# Exercise the patched request builder without a credential or network access.
import ast
from urllib.parse import urlencode
tree = ast.parse(source)
names = {"request", "time_range_map", "safesearch_map"}
nodes = [node for node in tree.body if
         (isinstance(node, ast.FunctionDef) and node.name in names) or
         (isinstance(node, ast.Assign) and any(
             isinstance(target, ast.Name) and target.id in names for target in node.targets))]
env = dict(urlencode=urlencode, results_per_page=20, api_key="fixture",
           base_url="https://api.search.brave.com/res/v1/web/search")
exec(compile(ast.Module(body=nodes, type_ignores=[]), str(path), "exec"), env)
for window, value in ((None, None), ("day", "pd"), ("week", "pw"), ("month", "pm"), ("year", "py")):
    params = dict(pageno=1, time_range=window, safesearch=2, headers={})
    env["request"]("Rust retain_mut", params)
    query = parse_qs(urlsplit(params["url"]).query)
    assert "time_range" not in query
    assert query.get("freshness") == ([value] if value else None)
path.write_text(source)

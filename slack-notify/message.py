import html
import json
from os import environ as env
from urllib.request import Request, urlopen


def merged_pr():
    token = env.get("SLACK_NOTIFY_GITHUB_TOKEN")
    if not token:
        return None
    sha = env["GITHUB_SHA"]
    request = Request(
        f"{env['GITHUB_API_URL']}/repos/{env['GITHUB_REPOSITORY']}/commits/{sha}/pulls",
        headers={"Authorization": f"Bearer {token}"},
    )
    try:
        with urlopen(request, timeout=5) as response:
            return next((pr for pr in json.load(response)
                         if pr.get("merged_at") and pr.get("merge_commit_sha") == sha), None)
    except (OSError, ValueError):
        return None


def label(value):
    line = " ".join(value.split())[:120]
    return html.escape(line, quote=False).replace("|", "｜")


with open(env["GITHUB_EVENT_PATH"], encoding="utf-8") as source:
    event = json.load(source)

repo = env["GITHUB_REPOSITORY"]
url = f"{env['GITHUB_SERVER_URL']}/{repo}"
target = label(env["TARGET"] or env["GITHUB_WORKFLOW"])
icon, result = ("✅", "성공") if env["STATUS"] == "success" else ("❌", "실패")
heading = f"{icon} *{repo.split('/')[-1]}* · {target} · {result}"
pr = event.get("pull_request") or merged_pr()
if pr:
    number = pr["number"]
    detail = f"<{url}/pull/{number}|#{number} {label(pr['title'])}> · {env['GITHUB_ACTOR']}"
else:
    sha = env["GITHUB_SHA"]
    subject = (event.get("head_commit") or {}).get("message", "").partition("\n")[0]
    detail = f"{label(env['GITHUB_REF_NAME'])} · <{url}/commit/{sha}|{sha[:7]}>"
    detail += " · " + (label(subject) or env["GITHUB_ACTOR"])

log = f"<{url}/actions/runs/{env['GITHUB_RUN_ID']}|실행 로그 ↗>"
print("payload=" + json.dumps({
    "channel": env["CHANNEL"],
    "text": f"{heading}\n{detail} · {log}",
    "unfurl_links": False,
    "unfurl_media": False,
}, ensure_ascii=False))

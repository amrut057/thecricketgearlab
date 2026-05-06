#!/usr/bin/env python3
"""
check_secrets.py — PreToolUse hook
Blocks any file write that contains API keys or credentials.
Called by .claude/settings.json on every Write tool call.
"""

import sys
import json
import re

PATTERNS = [
    (r'sk-ant-[a-zA-Z0-9\-_]{20,}', 'Anthropic API key'),
    (r'AKIA[0-9A-Z]{16}', 'AWS access key'),
    (r'sk_live_[a-zA-Z0-9]{24,}', 'Stripe live key'),
    (r'ghp_[a-zA-Z0-9]{36}', 'GitHub token'),
    (r'-----BEGIN.*PRIVATE KEY-----', 'Private key'),
]

def check(content: str) -> list:
    found = []
    for pattern, label in PATTERNS:
        if re.search(pattern, content):
            found.append(label)
    return found

if __name__ == "__main__":
    try:
        tool_input = json.loads(sys.argv[1]) if len(sys.argv) > 1 else {}
        content = tool_input.get("new_string", "") or tool_input.get("content", "")
        
        issues = check(content)
        if issues:
            result = {
                "decision": "block",
                "reason": f"Detected potential secrets: {', '.join(issues)}. "
                          f"Use environment variables instead of hardcoding credentials."
            }
            print(json.dumps(result))
            sys.exit(2)
        else:
            sys.exit(0)
    except Exception:
        sys.exit(0)  # Don't block on hook errors

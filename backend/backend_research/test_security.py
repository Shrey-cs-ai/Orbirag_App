"""
Unauthenticated access check for tracking, sync, and registration endpoints.

Sends POST requests with no Authorization header.
Expected result: 401 Unauthorized for every endpoint.
"""

import sys

import requests

BASE_URL = "http://localhost:8001"

ENDPOINTS = [
    ("POST /api/auth/sync", "/api/auth/sync", {"display_name": "qa-check"}),
    ("POST /logins/record", "/logins/record", {"status": "success"}),
    ("POST /usage/record", "/usage/record", {"event_type": "gap_analysis"}),
    ("POST /students/register", "/students/register", {"name": "qa-check"}),
]


def main(base_url: str = BASE_URL) -> int:
    print(f"Target: {base_url}")
    print("Sending POST requests with no Authorization header\n")

    failed = 0
    for name, path, payload in ENDPOINTS:
        url = f"{base_url}{path}"
        try:
            response = requests.post(
                url,
                json=payload,
                headers={"Content-Type": "application/json"},
                timeout=5,
            )
            code = response.status_code
            label = "401 Unauthorized" if code == 401 else str(code)
            print(f"{name}: {label}")
            if code != 401:
                failed += 1
        except requests.exceptions.RequestException as exc:
            print(f"{name}: request failed ({exc})")
            failed += 1

    return 1 if failed else 0


if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else BASE_URL
    raise SystemExit(main(target))

"""Gọi một công cụ của Build Hub công ty (build.iclever.vn) từ dòng lệnh.

Dùng chính client MCP trong bộ kit của công ty, nên không cần mở lại IDE
sau khi đặt token. Token đọc từ biến môi trường MACOS_BUILDER_TOKEN,
không bao giờ ghi vào repo.

    python scripts/build_hub.py whoami
    python scripts/build_hub.py run_shell '{"script": "uname -a"}'

Thư mục bộ kit: biến MACOS_BUILDER_KIT, mặc định K:/DACS/macos-team-builder-kit.
"""

import json
import os
import sys

KIT = os.environ.get("MACOS_BUILDER_KIT", "K:/DACS/macos-team-builder-kit")
sys.path.insert(0, KIT)

import macos_team_mcp_client as hub  # noqa: E402


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    args = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
    print(hub._handle_tool(sys.argv[1], args))
    return 0


if __name__ == "__main__":
    sys.exit(main())

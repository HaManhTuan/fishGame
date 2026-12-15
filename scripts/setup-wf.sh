#!/usr/bin/env bash
# Cài plugin workflow wf (wfendtoend) cho Claude Code. Chạy một lần trên mỗi máy.
set -euo pipefail

if ! command -v claude >/dev/null 2>&1; then
  echo "Chưa có Claude Code CLI. Cài theo https://docs.claude.com/en/docs/claude-code rồi chạy lại." >&2
  exit 1
fi

if claude plugin marketplace list 2>/dev/null | grep -q "wfendtoend"; then
  claude plugin marketplace update wfendtoend
else
  claude plugin marketplace add HaManhTuan/wfendtoend
fi

claude plugin install wf@wfendtoend --scope user -y

echo "Xong. Khởi động lại Claude Code (CLI hoặc cửa sổ VS Code), mở repo này rồi gõ /wf:status."

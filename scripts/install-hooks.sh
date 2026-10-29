#!/bin/sh
# Install the git pre-commit hook (run once per clone).
set -eu
cd "$(dirname "$0")/.."
cat > .git/hooks/pre-commit <<'HOOK'
#!/bin/sh
# Lint staged Swift files and scan staged changes for secrets.
set -eu
files=$(git diff --cached --name-only --diff-filter=ACM -- '*.swift')
if [ -n "$files" ]; then
    # shellcheck disable=SC2086
    swift format lint --strict $files
fi
if command -v gitleaks >/dev/null 2>&1; then
    gitleaks git --staged --redact --no-banner
else
    echo "pre-commit: gitleaks not installed, skipping secret scan (CI still runs it)" >&2
fi
HOOK
chmod +x .git/hooks/pre-commit
echo "Installed .git/hooks/pre-commit"

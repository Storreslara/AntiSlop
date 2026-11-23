# spec-master's acceptance runner. `bash accept.sh <unit>` copies context-guard to a temp dir, adds the unit's
# acceptance tests, runs `claude plugin test` there, and prints the `(pass) accept >` count then the `(fail)` count.
# The repo's context-guard/ is never written. cg-writer's two free-form-summary tests are retired from cg-handoff-doc on.
K=docs/plans/context-guard/kit; T=$(mktemp -d); cp -r context-guard "$T/cg"
case "$1" in
  cg-writer) files="writer.accept.test.ts writer-fix1.accept.test.ts" ;;
  cg-handoff-doc) files="doc.accept.test.ts writer.accept.test.ts writer-fix1.accept.test.ts" ;;
  cg-button) files="doc.accept.test.ts writer.accept.test.ts writer-fix1.accept.test.ts button.accept.test.tsx" ;;
  *) echo "unknown unit $1"; exit 2 ;;
esac
for f in $files; do cp "$K/$f" "$T/cg/tests/"; done
[ "$1" = cg-writer ] || sed -i "/test('answered fork/,/^  })$/d; /test('nothing-to-fork/,/^  })$/d" "$T/cg/tests/writer.accept.test.ts"
o=$(claude plugin test "$T/cg" 2>&1)
printf '%s\n' "$o" | grep -c '^(pass) accept > '
printf '%s\n' "$o" | grep -c '^(fail)' || true

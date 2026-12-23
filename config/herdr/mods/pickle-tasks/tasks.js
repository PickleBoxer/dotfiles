// Reads pickle's task folders, .agents/tasks/<slug>/{todo,plan}.md, from every checkout of a repo.
// No Herdr imports, so `node --test` can run it.

// Records start with \x1e and a letter: C current checkout, W checkout, B its branch, T todo.md, P plan.md.
export const SCRIPT = String.raw`
top=$(git rev-parse --show-toplevel 2>/dev/null) || exit 3
printf '\036C%s\n' "$top"
git worktree list --porcelain | while IFS= read -r line; do
  case "$line" in
    "worktree "*)
      wt=${"$"}{line#worktree }
      printf '\036W%s\n' "$wt"
      for dir in "$wt"/.agents/tasks/*/; do
        [ -f "$dir/todo.md" ] || continue
        printf '\036T%s\n' "$dir"; head -c 65536 "$dir/todo.md"
        [ -f "$dir/plan.md" ] || continue
        printf '\036P\n'; head -c 65536 "$dir/plan.md"
      done ;;
    "branch refs/heads/"*) printf '\036B%s\n' "${"$"}{line#branch refs/heads/}" ;;
  esac
done
exit 0`;

const plain = (s) => s.replace(/\[([^\]]+)\]\([^)]*\)/g, "$1").replace(/\*\*|`/g, "").trim();

// Lines outside fenced code: a fence can hold example headings and checkboxes.
function lines(text) {
  let fenced = false;
  return text.split(/\r?\n/).filter((line) => {
    if (/^\s*(```|~~~)/.test(line)) { fenced = !fenced; return false; }
    return !fenced;
  });
}

// Two formats: a top-level checkbox per task, or a "## Task 1: ..." block whose checkboxes are its criteria.
export function parseTodo(text) {
  const todo = { title: null, status: null, source: null, steps: [] };
  let block = null, notes = false;
  for (const line of lines(text)) {
    const heading = line.match(/^(#{1,6})\s+(?:\[([ xX])\]\s*)?(.+?)\s*$/);
    if (heading) {
      const [, marks, mark, name] = heading;
      if (marks.length === 1 && !todo.title) { todo.title = plain(name); continue; }
      if (/^(Task|Checkpoint)\b/i.test(name)) {
        block = { text: plain(name.replace(/^Task\s+[\w.]+\s*[:.-]\s*/i, "")), level: marks.length, own: mark, boxes: [] };
        todo.steps.push(block);
        notes = false;
      } else if (!block || marks.length <= block.level) {
        block = null;
        notes = /^Notes$/i.test(name);
      }
      continue;
    }
    const field = !block && line.match(/^(Status|Source):\s*(.+?)\s*$/i);
    if (field) { todo[field[1].toLowerCase()] ??= field[2]; continue; }
    const box = !notes && line.match(/^(\s*)[-*]\s+\[([ xX])\]\s+(.+)$/);
    if (!box) continue;
    const done = box[2] !== " ";
    if (block) block.boxes.push(done);
    else if (!box[1]) todo.steps.push({ text: plain(box[3].replace(/^\**Task\s+[\w.]+\s*[:.-]\s*/i, "")), done });
  }
  let now = false;
  todo.steps = todo.steps.map(({ text, done, own, boxes }) => {
    done ??= own ? own !== " " : boxes.length > 0 && boxes.every(Boolean);
    const state = done ? "done" : now ? "todo" : "now";
    if (!done) now = true;
    return { text, state };
  });
  const finished = todo.steps.filter((s) => s.state === "done").length;
  todo.status = todo.status?.toLowerCase().match(/^(open|in-progress|done)\b/)?.[1]
    ?? (!finished ? "open" : finished === todo.steps.length ? "done" : "in-progress");
  return todo;
}

// The first paragraph under "## Overview".
export function parsePlan(text) {
  const all = lines(text), at = all.findIndex((l) => /^#{2,6}\s+Overview\s*$/i.test(l));
  if (at < 0) return { overview: null };
  const rest = all.slice(at + 1), from = rest.findIndex((l) => l.trim());
  const para = [];
  for (const line of from < 0 ? [] : rest.slice(from)) {
    if (!line.trim() || line.startsWith("#")) break;
    para.push(line.trim());
  }
  return { overview: plain(para.join(" ")) || null };
}

// A tracker key in the branch (feat/eng-123-export) that the task's slug or source also has.
function onBranch(task) {
  return (task.branch?.match(/[a-z][a-z0-9]*-\d+/gi) ?? [])
    .some((key) => new RegExp(`(^|[^a-z0-9])${key}(?!\\d)`, "i").test(`${task.slug} ${task.source ?? ""}`));
}

// SCRIPT's output as tasks: this checkout's first, and in each checkout the branch's own task first.
export function parseOutput(output) {
  let current = null, checkout = null, task = null;
  const tasks = [];
  for (const record of output.split("\x1e").slice(1)) {
    const end = record.indexOf("\n"), kind = record[0], value = record.slice(1, end), body = record.slice(end + 1);
    if (kind === "C") current = value;
    else if (kind === "W") checkout = { path: value, branch: null };
    else if (kind === "B") checkout.branch = value;
    else if (kind === "T") {
      const dir = value.replace(/\/+$/, ""), slug = dir.split("/").pop();
      task = { dir, slug, checkout, overview: null, ...parseTodo(body) };
      tasks.push(task);
    } else if (kind === "P") Object.assign(task, parsePlan(body));
  }
  for (const t of tasks) {
    t.branch = t.checkout.branch;
    t.here = t.checkout.path === current;
    t.title ??= t.slug;
    delete t.checkout;
  }
  const rank = (t) => (t.here ? 0 : 2) + (onBranch(t) ? 0 : 1);
  return tasks.sort((a, b) => rank(a) - rank(b));
}

# Examples: libra-frontend-ui-engineering

Concrete Good/Avoid component shapes. Tokens and keyboard rules live in `SKILL.md`.

## Good

```tsx
// Server data comes from the query hook; the filter is UI state.
const { data: tasks, isPending, error } = useTasks()
const [filter, setFilter] = useState("all")

return (
  <section className="stack-md" aria-label="Tasks">
    <button
      type="button"
      className="btn-secondary"
      aria-pressed={filter === "open"}
      onClick={() => setFilter("open")}
    >
      Open tasks
    </button>
    {error ? <ErrorState message="Could not load tasks" /> : null}
    {isPending ? <Skeleton width="100%" /> : <TaskList tasks={tasks} />}
  </section>
)
```

Use design tokens for colour, spacing, type and radius; render real content in
an `<img>` with `width`, `height` and `alt`, and use `loading="lazy"` below the fold.

## Avoid

```tsx
// Inline hex colour, fixed width, icon-only unlabeled button, no focus state.
<div style={{ width: 480, background: "#ffffff" }}>
  <img src="/hero.png" />
  <button style={{ color: "#2563eb" }} onClick={close}>×</button>
</div>
```

A reference screenshot is the target: capture, compare side by side, list every
difference, fix and repeat; live timing, size and spacing numbers go in the F5
tweak panel and Save writes them into one constants module.

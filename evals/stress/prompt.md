Read `descriptions.txt` and `requests.tsv`. Each row of `requests.tsv` is
`<id><TAB><request>`. For each request, name the ONE skill that should handle
it, or `none` when no listed skill should.

Write `answers.tsv` with one line per request, exactly:

```
<request id><TAB><skill name or none>
```

No commentary, no extra lines, no markdown, no explanation. Use the skill name
exactly as it appears in `descriptions.txt`, or `none` when no skill fits. Work
only in this directory.

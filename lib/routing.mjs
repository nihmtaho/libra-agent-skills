// TF-IDF cosine router over each skill's name tokens (weighted 2x) plus its
// description. One definition shared by the rank ratchet and the stress
// benchmark.

export function tokenize(text) {
  return text.toLowerCase().match(/[a-z0-9]+/g) ?? []
}

export function createRouter(skills) {
  const ids = skills.map((skill) => skill.id)
  const docs = new Map()
  for (const skill of skills) {
    const name = tokenize(skill.name.replace(/-/g, " "))
    const tokens = [...name, ...name, ...tokenize(skill.description)]
    const tf = new Map()
    for (const token of tokens) tf.set(token, (tf.get(token) ?? 0) + 1)
    docs.set(skill.id, tf)
  }
  const df = new Map()
  for (const tf of docs.values())
    for (const token of tf.keys()) df.set(token, (df.get(token) ?? 0) + 1)
  const idf = (token) => Math.log(1 + docs.size / (1 + (df.get(token) ?? 0)))
  const vec = (tf) => {
    const v = new Map()
    let norm = 0
    for (const [token, count] of tf) {
      const w = (1 + Math.log(count)) * idf(token)
      v.set(token, w)
      norm += w * w
    }
    norm = Math.sqrt(norm) || 1
    for (const [token, w] of v) v.set(token, w / norm)
    return v
  }
  const docVecs = new Map([...docs].map(([id, tf]) => [id, vec(tf)]))

  function rank(request) {
    const tf = new Map()
    for (const token of tokenize(request)) tf.set(token, (tf.get(token) ?? 0) + 1)
    const q = vec(tf)
    return ids
      .map((id) => {
        const d = docVecs.get(id)
        let dot = 0
        for (const [token, w] of q) dot += w * (d.get(token) ?? 0)
        return { id, score: dot }
      })
      .sort((a, b) => b.score - a.score)
  }

  return { ids, rank }
}

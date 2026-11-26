// One-off migration helper: reads src/content/tutorials/*.md and emits the
// INSERT statements for migrations/0005_tutorials.sql. Run once with
// `node scripts/build-tutorials-seed-sql.mjs`, then paste the output under the
// CREATE TABLE in that migration — mirrors scripts/build-seed-sql.mjs.
import { readdirSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import matter from 'gray-matter';

const root = path.dirname(fileURLToPath(import.meta.url)) + '/..';

function sql(value) {
  if (value === undefined || value === null || value === '') return 'NULL';
  return `'${String(value).replace(/'/g, "''")}'`;
}

const dir = path.join(root, 'src/content/tutorials');
const tutorials = readdirSync(dir)
  .filter((f) => f.endsWith('.md'))
  .map((f) => {
    const raw = readFileSync(path.join(dir, f), 'utf8');
    const { data, content } = matter(raw);
    return { slug: f.replace(/\.md$/, ''), data, body: content.trim() };
  })
  .sort((a, b) => a.data.order - b.data.order);

const lines = [];
lines.push('INSERT INTO tutorials (id, slug, title, device, level, order_index, description, github_path, body_md, status) VALUES');
lines.push(
  tutorials
    .map((t, i) => {
      const githubPath = t.data.githubPath ? `https://github.com/pwd-vw/computer-vision/tree/main/${t.data.githubPath}` : null;
      return `  (${i + 1}, ${sql(t.slug)}, ${sql(t.data.title)}, ${sql(t.data.device)}, ${sql(t.data.level)}, ${t.data.order}, ${sql(t.data.description)}, ${sql(githubPath)}, ${sql(t.body)}, 'published')`;
    })
    .join(',\n') + ';'
);

console.log(lines.join('\n'));

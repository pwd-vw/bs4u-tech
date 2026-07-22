-- CMS schema for www.bs4u-tech.com (Hub), per claude.md section 4.
-- tools gets an extra body_md column vs. the brief's proposal: the existing
-- Image Filter page is long-form (formulas + CV notes per technique), not a
-- <=300-word cheatsheet, so it needs somewhere to hold that body.

CREATE TABLE subjects (
  id INTEGER PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  name_th TEXT NOT NULL,
  name_en TEXT NOT NULL,
  description TEXT,
  sort_order INTEGER DEFAULT 0,
  status TEXT DEFAULT 'active'
);

CREATE TABLE foundation_articles (
  id INTEGER PRIMARY KEY,
  subject_id INTEGER REFERENCES subjects(id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  summary TEXT,
  body_md TEXT NOT NULL,
  order_index INTEGER,
  colab_url TEXT,
  github_url TEXT,
  seo_title TEXT,
  seo_description TEXT,
  faq_json TEXT,
  status TEXT DEFAULT 'draft',
  created_at TEXT,
  updated_at TEXT,
  UNIQUE(subject_id, slug)
);

CREATE TABLE tools (
  id INTEGER PRIMARY KEY,
  subject_id INTEGER REFERENCES subjects(id),
  related_foundation_id INTEGER REFERENCES foundation_articles(id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  formula_snippet TEXT,
  code_snippet TEXT,
  body_md TEXT,
  colab_url TEXT,
  status TEXT DEFAULT 'draft',
  UNIQUE(subject_id, slug)
);

CREATE TABLE blog_posts (
  id INTEGER PRIMARY KEY,
  related_foundation_id INTEGER REFERENCES foundation_articles(id),
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  hook TEXT,
  body_md TEXT NOT NULL,
  dedup_criteria TEXT,
  seo_title TEXT,
  seo_description TEXT,
  status TEXT DEFAULT 'draft',
  published_at TEXT
);

CREATE TABLE projects (
  id INTEGER PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  subdomain_url TEXT NOT NULL,
  description TEXT,
  status TEXT DEFAULT 'active'
);

CREATE TABLE stories (
  id INTEGER PRIMARY KEY,
  project_id INTEGER REFERENCES projects(id),
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  metrics_json TEXT,
  source_url TEXT NOT NULL,
  is_featured INTEGER DEFAULT 0,
  submitted_at TEXT,
  status TEXT DEFAULT 'pending'
);

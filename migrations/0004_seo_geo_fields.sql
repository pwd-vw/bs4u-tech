-- Adds SEO/GEO fields the admin forms were missing: tags (meta keywords /
-- topical grouping), and per-entity excerpt + seo_title/seo_description/faq_json
-- where the entity didn't have them yet. foundation_articles already had
-- seo_title/seo_description/faq_json from 0001 but no admin field to set them —
-- this migration only adds what was truly missing at the schema level.

ALTER TABLE foundation_articles ADD COLUMN tags TEXT;

ALTER TABLE tools ADD COLUMN summary TEXT;
ALTER TABLE tools ADD COLUMN seo_title TEXT;
ALTER TABLE tools ADD COLUMN seo_description TEXT;
ALTER TABLE tools ADD COLUMN tags TEXT;
ALTER TABLE tools ADD COLUMN faq_json TEXT;

ALTER TABLE blog_posts ADD COLUMN tags TEXT;
ALTER TABLE blog_posts ADD COLUMN faq_json TEXT;

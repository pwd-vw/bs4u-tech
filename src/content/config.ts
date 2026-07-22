import { defineCollection, z } from 'astro:content';

// learn/blog/stories moved to D1 (see src/lib/content.ts) — tutorials stays as a
// content collection per claude.md (lower priority, not part of this migration).
const tutorialsCollection = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    device: z.enum(['raspberry-pi5', 'radxa-dragon-q6a', 'edge-generic']),
    order: z.number(),
    level: z.enum(['beginner', 'intermediate', 'advanced']).default('beginner'),
    description: z.string().optional(),
    githubPath: z.string().optional(),
  }),
});

export const collections = {
  tutorials: tutorialsCollection,
};

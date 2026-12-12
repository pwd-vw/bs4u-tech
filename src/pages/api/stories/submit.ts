/**
 * Spoke → Hub story submission — ปิดแล้ว (LMS ระยะ C, เจ้าของสั่ง 12 ธ.ค. 2569)
 * Stories ย้ายเป็นโพสต์ "จากทีมงาน" ใน /showcase · เว็บโปรเจกต์ Spoke ยังพักไว้ — เปิดใหม่เมื่อโปรเจกต์กลับมา
 */
import type { APIRoute } from 'astro';

export const prerender = false;

export const POST: APIRoute = async ({ request }) => {
  // อ่าน body ให้หมดก่อนตอบ — ตอบโดยไม่อ่าน body ทำให้ client บางตัวโดนตัดการเชื่อมต่อ (ECONNRESET)
  await request.arrayBuffer().catch(() => null);
  return new Response(JSON.stringify({ error: 'Gone — stories ย้ายไป /showcase/ (โพสต์จากทีมงาน) ช่องรับจาก Spoke ปิดแล้ว' }), {
    status: 410,
    headers: { 'Content-Type': 'application/json' },
  });
};

import 'server-only';
import { prisma } from '@/lib/prisma';

const MAX_REQUESTS = 5;
const WINDOW_MS = 60 * 1000;

export async function enforceAIRateLimit(adminId, action) {
  const key = `ai:${action}:${adminId}`;
  const now = new Date();
  const existing = await prisma.adminLoginThrottle.findUnique({ where: { key } });

  if (existing?.lockedUntil && existing.lockedUntil > now) {
    throw new Error('AI_RATE_LIMITED');
  }

  if (
    existing &&
    (existing.lockedUntil || now.getTime() - existing.updatedAt.getTime() >= WINDOW_MS)
  ) {
    await prisma.adminLoginThrottle.deleteMany({ where: { key } });
  }

  const bucket = await prisma.adminLoginThrottle.upsert({
    where: { key },
    create: { key, failures: 1 },
    update: { failures: { increment: 1 }, lockedUntil: null },
  });

  if (bucket.failures > MAX_REQUESTS) {
    await prisma.adminLoginThrottle.update({
      where: { key },
      data: { lockedUntil: new Date(now.getTime() + WINDOW_MS) },
    });
    throw new Error('AI_RATE_LIMITED');
  }
}

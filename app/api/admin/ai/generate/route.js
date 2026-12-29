import { z } from 'zod';
import { requireAdmin } from '@/lib/admin';
import { aiErrorResponse } from '@/lib/ai/errors';
import { AI_FEATURES } from '@/lib/ai/features';
import { generateAIContent } from '@/lib/ai/service';

export const runtime = 'nodejs';

const schema = z.object({
  feature: z.enum(AI_FEATURES.map(({ id }) => id)),
  prompt: z.string().trim().min(1).max(12000),
  maxOutputTokens: z.number().int().min(1).max(8192).default(2048),
}).strict();

export async function POST(request) {
  try {
    const input = schema.parse(await request.json());
    const admin = await requireAdmin();
    const result = await generateAIContent({
      adminId: admin.id,
      ...input,
    });

    return Response.json(result, {
      headers: { 'Cache-Control': 'no-store' },
    });
  } catch (error) {
    return aiErrorResponse(error);
  }
}

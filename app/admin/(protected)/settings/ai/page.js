import { redirect } from 'next/navigation';
import { getUserPermissions, requirePermission } from '@/lib/admin';
import AIIntegrationSettings from '@/components/admin/AIIntegrationSettings';

export default async function AIIntegrationPage() {
  let canEdit = false;
  try {
    const admin = await requirePermission('settings.view');
    const permissions = await getUserPermissions(admin.id);
    canEdit = permissions.has('settings.edit');
  } catch {
    redirect('/admin');
  }

  return (
    <>
      <div className="eyebrow">Store control</div>
      <h1>AI Integration</h1>
      <p className="muted">
        Connect Gemini securely and control which AI features may use the
        connection.
      </p>
      <AIIntegrationSettings canEdit={canEdit} />
    </>
  );
}

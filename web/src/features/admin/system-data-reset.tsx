"use client";

import { useState } from "react";
import { Alert } from "@/components/ui/alert";
import { Button } from "@/components/ui/button";
import { Card, CardHeader } from "@/components/ui/card";
import { TextInput } from "@/components/ui/inputs";
import { actionError, useResource } from "@/features/workspace/use-resource";
import { adminApi } from "./admin-api";

const CONFIRMATION_PHRASE = "RESET MEDNET DATA";

export function SystemDataResetCard() {
  const { resource, reload } = useResource(
    (signal) => adminApi.systemDataResetPreview(signal),
    "system-data-reset",
  );
  const [confirmation, setConfirmation] = useState("");
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<string | null>(null);
  const [completedAt, setCompletedAt] = useState<string | null>(null);

  async function resetSystemData() {
    setFailure(null);
    setCompletedAt(null);
    setBusy(true);
    try {
      const result = await adminApi.resetSystemData(confirmation);
      setCompletedAt(result.completedAt);
      setConfirmation("");
      reload();
    } catch (error) {
      setFailure(actionError(error, "System data could not be reset. Refresh the preview and try again."));
    } finally {
      setBusy(false);
    }
  }

  return (
    <Card className="border-critical-border">
      <CardHeader eyebrow="Super administrator only" title="Destructive system reset" />
      <div className="mt-4 flex flex-col gap-4">
        <p className="text-data text-text-secondary">
          Permanently clears MedNet records and every non-superadmin account. All SUPER_ADMIN accounts, the active
          administrator session, database schema, and environment configuration are preserved. Other sessions are
          revoked. Existing audit events are cleared and one reset event is recorded. External Google or Supabase
          accounts are not deleted.
        </p>

        {resource.state === "loading" ? (
          <p role="status" className="text-data text-text-secondary">Loading reset preview…</p>
        ) : resource.state === "error" ? (
          <Alert
            tone="critical"
            title="The reset preview could not be loaded"
            action={<Button variant="secondary" size="sm" onClick={reload}>Retry</Button>}
          >
            {resource.message}
          </Alert>
        ) : !resource.data.available ? (
          <Alert tone="warning" title="Reset is not available">
            {resource.data.unavailableReason}
          </Alert>
        ) : (
          <>
            <section aria-label="Reset preview" className="rounded-sm border border-border bg-surface-soft p-4">
              <h3 className="font-bold text-ink">Records to be removed</h3>
              <ul className="mt-2 grid gap-x-6 gap-y-1 text-data sm:grid-cols-2">
                {resource.data.affectedData.map((item) => (
                  <li key={item.label} className="flex min-w-0 justify-between gap-3">
                    <span className="text-text-secondary">{item.label}</span>
                    <span className="font-semibold tabular-nums text-ink">{item.records.toLocaleString()}</span>
                  </li>
                ))}
              </ul>
              <p className="mt-3 border-t border-border pt-3 text-caption text-text-secondary">
                {resource.data.preservedSuperAdminAccounts.toLocaleString()} SUPER_ADMIN account(s) will be retained.
              </p>
            </section>

            <TextInput
              label={`Type ${CONFIRMATION_PHRASE} to confirm`}
              description="This cannot be undone. It is available in production and local environments to superadmins. Review the counts and verify a restorable backup before confirming a production reset."
              value={confirmation}
              onChange={(event) => setConfirmation(event.target.value)}
              autoComplete="off"
              spellCheck={false}
            />
            <div className="flex flex-col gap-3 sm:flex-row sm:items-center">
              <Button
                variant="destructive"
                loading={busy}
                disabled={busy || confirmation !== CONFIRMATION_PHRASE}
                onClick={() => void resetSystemData()}
              >
                Reset all MedNet data
              </Button>
              <span className="text-caption text-text-muted">
                Only the exact confirmation phrase enables this action.
              </span>
            </div>
          </>
        )}

        {failure ? <Alert tone="critical" live="assertive" title="Reset failed">{failure}</Alert> : null}
        {completedAt ? (
          <Alert tone="success" live="polite" title="System data reset completed">
            The reset event has been recorded. The current superadministrator session remains active.
          </Alert>
        ) : null}
      </div>
    </Card>
  );
}

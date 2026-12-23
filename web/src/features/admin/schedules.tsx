"use client";

import { CalendarClock, Lock } from "lucide-react";
import { useState } from "react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardHeader } from "@/components/ui/card";
import { SelectField } from "@/components/ui/inputs";
import { StateMessage } from "@/components/ui/state-message";
import {
  CARE_TIME_ZONE_LABEL,
  consultationModeLabel,
  formatDayHeading,
  formatSlot,
  formatTimeRange,
  groupByDay,
} from "@/features/find-care/format";
import { listAvailability } from "@/features/find-care/provider-api";
import { ErrorRow, LoadingRows } from "@/features/workspace/states";
import { useResource } from "@/features/workspace/use-resource";
import { adminApi } from "./admin-api";

const HELD = ["PENDING", "CONFIRMED", "RESCHEDULE_REQUESTED"];

/**
 * Read-only schedules of approved providers, for both administrative roles. Open times come from the
 * public directory endpoint; held times from the administrator appointment list, which carries no
 * patient names or reasons. Only the provider can publish or close a time, so there are no actions here.
 */
export function ProviderSchedulesPanel() {
  const { resource, reload } = useResource((signal) => adminApi.providersPage({ status: "APPROVED" }, 0, 100, signal));
  const [chosen, setChosen] = useState("");

  if (resource.state === "loading") return <LoadingRows label="Loading approved providers" />;
  if (resource.state === "error") {
    return <ErrorRow title="Approved providers could not be loaded" status={resource.status} onRetry={reload} />;
  }
  const providers = resource.data.content;
  if (!providers.length) {
    return (
      <StateMessage
        kind="empty"
        title="No approved providers yet"
        description="A schedule appears here once an application is approved."
      />
    );
  }
  const selected = providers.find((provider) => provider.id === chosen) ?? providers[0];

  return (
    <div className="grid gap-6">
      <div className="max-w-xl">
        <SelectField
          label="Provider"
          value={selected.id}
          onChange={(event) => setChosen(event.target.value)}
          options={providers.map((provider) => ({
            value: provider.id,
            label: `${provider.displayName} · ${provider.specialty}`,
          }))}
        />
        {resource.data.totalElements > providers.length ? (
          <p className="mt-1.5 text-caption text-text-secondary">Showing the first {providers.length} approved providers.</p>
        ) : null}
      </div>
      <ProviderScheduleCards key={selected.id} providerId={selected.id} name={selected.displayName} />
    </div>
  );
}

function ProviderScheduleCards({ providerId, name }: { providerId: string; name: string }) {
  const open = useResource((signal) => listAvailability(providerId, { page: 0, size: 100 }, signal), providerId);
  const appointments = useResource((signal) => adminApi.appointments(0, 100, signal), providerId);
  const [now] = useState(() => new Date());

  const held =
    appointments.resource.state === "ready"
      ? appointments.resource.data.content
          .filter((a) => a.providerApplicationId === providerId && HELD.includes(a.status) && new Date(a.endsAt) > now)
          .sort((a, b) => a.startsAt.localeCompare(b.startsAt))
      : [];

  return (
    <div className="grid items-start gap-6 lg:grid-cols-2">
      <Card>
        <CardHeader eyebrow="Schedule" title="Open times" />
        <p className="mt-1.5 text-data text-text-secondary">
          Times patients can request from {name}, in {CARE_TIME_ZONE_LABEL}.
        </p>
        <div className="mt-4 border-t border-border">
          {open.resource.state === "loading" ? (
            <LoadingRows label="Loading open times" />
          ) : open.resource.state === "error" ? (
            <ErrorRow title="Open times could not be loaded." status={open.resource.status} onRetry={open.reload} />
          ) : open.resource.data.content.length ? (
            <div className="flex flex-col gap-5 pt-4">
              {groupByDay(open.resource.data.content).map((group) => (
                <section key={group.day} aria-label={formatDayHeading(group.slots[0].startsAt)}>
                  <h3 className="text-data font-semibold text-ink">{formatDayHeading(group.slots[0].startsAt)}</h3>
                  <ul className="mt-2 divide-y divide-line-soft rounded-sm border border-border">
                    {group.slots.map((slot) => (
                      <li key={slot.id} className="flex items-center gap-3 px-4 py-2.5">
                        <CalendarClock aria-hidden size={18} strokeWidth={1.8} className="text-green-800" />
                        <span className="min-w-0 flex-1 text-data text-ink">
                          {formatTimeRange(slot.startsAt, slot.endsAt)} · {consultationModeLabel(slot.consultationMode)}
                        </span>
                      </li>
                    ))}
                  </ul>
                </section>
              ))}
              {open.resource.data.totalElements > open.resource.data.content.length ? (
                <p className="text-caption text-text-secondary">Showing the next {open.resource.data.content.length} open times.</p>
              ) : null}
            </div>
          ) : (
            <StateMessage kind="empty" layout="inline" className="mt-4" title="No open times published." />
          )}
        </div>
      </Card>
      <Card>
        <CardHeader eyebrow="Reserved" title="Requested and booked times" />
        <p className="mt-1.5 text-data text-text-secondary">Upcoming times held by a request or appointment.</p>
        <div className="mt-4 border-t border-border">
          {appointments.resource.state === "loading" ? (
            <LoadingRows label="Loading reserved times" rows={2} />
          ) : appointments.resource.state === "error" ? (
            <ErrorRow title="Reserved times could not be loaded." status={appointments.resource.status} onRetry={appointments.reload} />
          ) : (
            <>
              {held.length ? (
                <ul aria-label="Reserved times" className="divide-y divide-line-soft">
                  {held.map((appointment) => (
                    <li key={appointment.id} className="flex flex-wrap items-center gap-3 py-3">
                      <Lock aria-hidden size={18} strokeWidth={1.8} className="text-text-secondary" />
                      <span className="min-w-0 flex-1 text-data text-ink">
                        {formatSlot(appointment.startsAt, appointment.endsAt)} · {consultationModeLabel(appointment.consultationMode)}
                      </span>
                      <Badge tone={appointment.status === "CONFIRMED" ? "success" : "warning"}>
                        {appointment.status === "CONFIRMED" ? "Booked" : appointment.status === "PENDING" ? "Requested" : "Reschedule requested"}
                      </Badge>
                    </li>
                  ))}
                </ul>
              ) : (
                <StateMessage kind="empty" layout="inline" className="mt-4" title="No reserved times." />
              )}
              {appointments.resource.data.totalElements > appointments.resource.data.content.length ? (
                <p className="mt-2 text-caption text-text-secondary">Based on the latest 100 appointment requests.</p>
              ) : null}
            </>
          )}
          <Button
            variant="tertiary"
            size="sm"
            className="mt-3"
            onClick={() => {
              open.reload();
              appointments.reload();
            }}
          >
            Refresh
          </Button>
        </div>
      </Card>
    </div>
  );
}

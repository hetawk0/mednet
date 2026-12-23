"use client";

import { useState } from "react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { SearchInput } from "@/components/ui/inputs";
import { Pagination } from "@/components/ui/pagination";
import { StateMessage } from "@/components/ui/state-message";
import {
  CARE_TIME_ZONE_LABEL,
  consultationModeLabel,
  formatDayHeading,
  formatTimeRange,
  groupByDay,
} from "@/features/find-care/format";
import { useDebouncedValue, usePageFor } from "@/features/workspace/paging";
import { ErrorRow, LoadingRows } from "@/features/workspace/states";
import { useResource } from "@/features/workspace/use-resource";
import { adminApi, type ProviderSchedule, type ScheduleSlot } from "./admin-api";

const PREVIEW = 6;

/**
 * Read-only schedules of every approved provider, for both administrative roles. A time is open or
 * reserved; no patient is named. Only the provider can publish or close a time, so there are no actions.
 */
export function ProviderSchedulesPanel() {
  const [query, setQuery] = useState("");
  const search = useDebouncedValue(query.trim());
  const [size, setSize] = useState(10);
  const [page, setPage] = usePageFor(`${search}-${size}`);
  const { resource, reload } = useResource(
    (signal) => adminApi.schedules(search, page, size, signal),
    JSON.stringify([search, page, size]),
  );

  return (
    <div className="grid gap-4">
      <div role="search" aria-label="Schedule filters" className="max-w-xl">
        <SearchInput label="Search providers" placeholder="Name or specialty" value={query} onChange={(event) => setQuery(event.target.value)} />
      </div>
      {resource.state === "loading" ? (
        <LoadingRows label="Loading schedules" />
      ) : resource.state === "error" ? (
        <ErrorRow title="Schedules could not be loaded" status={resource.status} onRetry={reload} />
      ) : resource.data.content.length === 0 ? (
        <StateMessage kind="empty" title={search ? "No providers match" : "No approved providers yet"} />
      ) : (
        <>
          <p aria-live="polite" className="text-caption text-text-secondary">
            {resource.data.totalElements} {resource.data.totalElements === 1 ? "provider" : "providers"} · times in {CARE_TIME_ZONE_LABEL}
          </p>
          <div className="grid items-start gap-4 grid-cols-[repeat(auto-fill,minmax(min(100%,21rem),1fr))]">
            {resource.data.content.map((provider) => (
              <ScheduleCard key={provider.id} provider={provider} />
            ))}
          </div>
          <Pagination
            page={resource.data.number + 1}
            totalPages={resource.data.totalPages}
            onPageChange={(next) => setPage(next - 1)}
            label="Schedule pages"
            pageSize={size}
            onPageSizeChange={setSize}
            totalItems={resource.data.totalElements}
            pageSizes={[10, 20, 50]}
          />
        </>
      )}
    </div>
  );
}

function ScheduleCard({ provider }: { provider: ProviderSchedule }) {
  const [now] = useState(() => new Date());
  const [all, setAll] = useState(false);
  const [past, setPast] = useState(false);
  const upcoming = provider.slots.filter((slot) => new Date(slot.endsAt) > now);
  const earlier = provider.slots.filter((slot) => new Date(slot.endsAt) <= now).reverse();
  const open = upcoming.filter((slot) => slot.status === "OPEN").length;
  const last = earlier[0];

  return (
    <Card className="flex flex-col gap-3">
      <div className="flex flex-wrap items-start justify-between gap-2">
        <div className="min-w-0">
          <h3 className="text-data font-semibold text-ink [overflow-wrap:anywhere]">{provider.displayName}</h3>
          <p className="text-caption text-text-secondary">{provider.specialty}</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Badge tone={open ? "success" : "warning"}>{open} open</Badge>
          <Badge tone="info">{upcoming.length - open} reserved</Badge>
        </div>
      </div>

      {upcoming.length ? (
        <SlotDays slots={all ? upcoming : upcoming.slice(0, PREVIEW)} label={`Upcoming times of ${provider.displayName}`} />
      ) : (
        <p className="text-data text-text-secondary">
          No upcoming times{last ? `. The last one was ${formatDayHeading(last.startsAt)}.` : " and none in the last 90 days."}
        </p>
      )}

      {past ? <SlotDays slots={earlier} label={`Past times of ${provider.displayName}`} past /> : null}

      <div className="flex flex-wrap gap-2">
        {upcoming.length > PREVIEW ? (
          <Button variant="tertiary" size="sm" aria-expanded={all} onClick={() => setAll(!all)}>
            {all ? "Show fewer" : `Show all ${upcoming.length}`}
          </Button>
        ) : null}
        {earlier.length ? (
          <Button
            variant="tertiary"
            size="sm"
            aria-expanded={past}
            aria-label={`${past ? "Hide" : "Show"} past times of ${provider.displayName}`}
            onClick={() => setPast(!past)}
          >
            {past ? "Hide past" : `Past times (${earlier.length})`}
          </Button>
        ) : null}
      </div>
    </Card>
  );
}

/** One row per day, with the day's times side by side so a week fits on a phone screen. */
function SlotDays({ slots, label, past = false }: { slots: ScheduleSlot[]; label: string; past?: boolean }) {
  return (
    <ul aria-label={label} className="divide-y divide-line-soft border-t border-border">
      {groupByDay(slots).map((group) => (
        <li key={group.day} className="grid gap-1.5 py-2 sm:grid-cols-[10rem_minmax(0,1fr)]">
          <span className="text-caption font-semibold text-text-secondary">{formatDayHeading(group.slots[0].startsAt)}</span>
          <span className="flex flex-wrap gap-1.5">
            {group.slots.map((slot) => (
              <span
                key={slot.id}
                title={consultationModeLabel(slot.consultationMode)}
                className={`rounded-sm border px-2 py-1 text-caption tabular-nums ${
                  past || slot.status !== "OPEN" ? "border-border bg-surface-soft text-text-secondary" : "border-action bg-action-subtle text-green-900"
                }`}
              >
                {formatTimeRange(slot.startsAt, slot.endsAt)} · {slot.consultationMode === "IN_PERSON" ? "In person" : "Text"}
                {slot.status === "OPEN" ? "" : ` · ${slot.patientName || "Reserved"}`}
              </span>
            ))}
          </span>
        </li>
      ))}
    </ul>
  );
}

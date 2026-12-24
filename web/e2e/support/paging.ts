/**
 * Helpers shared by the browser API stubs so paged and filtered endpoints answer in the same shape as
 * the Spring Boot API (`Page<T>`: zero-based `number`, `size`, `totalElements`, `totalPages`).
 */

/** One page of `rows`, using the request's `page` and `size` parameters as the API does. */
export function pageOf<T>(rows: T[], url: URL, defaultSize = 20) {
  const size = Math.max(1, Number(url.searchParams.get("size") ?? defaultSize));
  const number = Math.max(0, Number(url.searchParams.get("page") ?? 0));
  return {
    content: rows.slice(number * size, number * size + size),
    totalElements: rows.length,
    totalPages: Math.ceil(rows.length / size),
    number,
    size,
  };
}

/** Applies the optional `status` and case-insensitive `search` filters used by request queues. */
export function filterQueue<T extends { status: string }>(rows: T[], url: URL, searchable: (row: T) => string) {
  const status = url.searchParams.get("status");
  const search = (url.searchParams.get("search") ?? "").trim().toLowerCase();
  return rows.filter(
    (row) => (!status || row.status === status) && (!search || searchable(row).toLowerCase().includes(search)),
  );
}

/** `GET`/`PATCH /notifications/preferences` for a verified account, kept per stubbed page. */
export function preferencesStub() {
  const preferences = { emailEnabled: true, emailVerified: true };
  return (method: string, body: { emailEnabled?: boolean } | undefined) => {
    if (method === "PATCH" && typeof body?.emailEnabled === "boolean") preferences.emailEnabled = body.emailEnabled;
    return { ...preferences };
  };
}

type ViewRow = { status: string; startsAt: string; endsAt: string; rescheduleRequestedBy?: string | null };

/** `GET /appointments?view=`: the API's filtering, ordering and tab counts. */
export function appointmentViewOf<T extends ViewRow>(rows: T[], url: URL, role: "patient" | "provider") {
  const now = new Date().toISOString();
  const view = url.searchParams.get("view")!;
  const ahead = (row: T, statuses: string[]) => statuses.includes(row.status) && new Date(row.endsAt).toISOString() > now;
  const asked = (row: T) =>
    row.status === "PENDING" || (row.status === "RESCHEDULE_REQUESTED" && row.rescheduleRequestedBy === "PATIENT");
  const soonest = (list: T[]) => [...list].sort((a, b) => a.startsAt.localeCompare(b.startsAt));
  const latest = (list: T[]) => [...list].sort((a, b) => b.startsAt.localeCompare(a.startsAt));
  const upcoming =
    role === "patient"
      ? rows.filter((row) => ahead(row, ["PENDING", "CONFIRMED", "RESCHEDULE_REQUESTED"]))
      : rows.filter((row) => !asked(row) && ahead(row, ["CONFIRMED", "RESCHEDULE_REQUESTED"]));
  const requests = role === "provider" ? rows.filter(asked) : [];
  const views: Record<string, T[]> = {
    ...(role === "provider" ? { requests: soonest(requests) } : {}),
    upcoming: soonest(upcoming),
    history: latest(rows.filter((row) => !upcoming.includes(row) && !requests.includes(row))),
  };
  const counts = Object.fromEntries(Object.entries(views).map(([name, list]) => [name, list.length]));
  const today = soonest(rows.filter((row) => row.startsAt.slice(0, 10) === now.slice(0, 10)));
  return { ...pageOf(view === "today" ? today : views[view], url, 25), counts };
}

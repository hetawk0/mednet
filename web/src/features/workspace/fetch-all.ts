import type { Page } from "@/features/find-care/provider-api";

/** Every row of a paged endpoint, requested 100 at a time (the API's largest page). */
export async function fetchAllPages<T>(
  fetchPage: (page: number, size: number) => Promise<Page<T>>,
  pageSize = 100,
): Promise<T[]> {
  const first = await fetchPage(0, pageSize);
  if (!Number.isSafeInteger(first.totalPages) || first.totalPages < 0) {
    throw new Error("The API returned invalid pagination metadata.");
  }

  const records = [...first.content];
  for (let page = 1; page < first.totalPages; page += 1) {
    const next = await fetchPage(page, pageSize);
    records.push(...next.content);
  }
  return records;
}

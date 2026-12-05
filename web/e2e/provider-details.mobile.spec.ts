import { devices, expect, test } from "@playwright/test";

test.use({ ...devices["iPhone 12"], defaultBrowserType: "chromium" });

test("provider details drawer fits an iPhone 12 viewport", async ({ page }) => {
  const provider = {
    id: "p1",
    displayName: "Dr. Ama Kollie",
    specialty: "Family medicine",
    credentialReference: "x",
    nextAvailableAt: null,
  };
  await page.route("**/api/v1/providers?**", (route) =>
    route.fulfill({
      json: { content: [provider], totalElements: 1, totalPages: 1, number: 0, size: 12 },
    }),
  );
  await page.route("**/api/v1/providers/specialties", (route) =>
    route.fulfill({ json: [{ specialty: provider.specialty, providers: 1 }] }),
  );
  await page.route("**/api/v1/providers/p1/availability**", (route) =>
    route.fulfill({
      json: {
        content: [
          { id: "s1", startsAt: "2026-12-06T09:00:00Z", endsAt: "2026-12-06T09:30:00Z", consultationMode: "IN_PERSON" },
          { id: "s2", startsAt: "2026-12-06T14:30:00Z", endsAt: "2026-12-06T15:00:00Z", consultationMode: "TEXT" },
        ],
        totalElements: 2,
        totalPages: 1,
        number: 0,
        size: 25,
      },
    }),
  );
  await page.route("**/api/v1/auth/session", (route) =>
    route.fulfill({ status: 401, json: { success: false, error: { code: "UNAUTHORIZED", message: "x" } } }),
  );

  await page.goto("/find-care?provider=p1");

  const drawer = page.getByRole("dialog", { name: "Open times · Dr. Ama Kollie" });
  await expect(drawer).toBeVisible();
  await expect(drawer.getByRole("heading", { name: "Open times · Dr. Ama Kollie" })).toBeVisible();
  await expect(drawer.getByRole("radio")).toHaveCount(2);

  const bounds = await drawer.boundingBox();
  if (!bounds) throw new Error("Expected the provider details drawer to have a visible bounding box.");
  expect(bounds.x).toBeGreaterThanOrEqual(0);
  expect(bounds.y).toBeGreaterThanOrEqual(0);
  expect(bounds.width).toBeLessThanOrEqual(390);
  expect(bounds.height).toBeLessThanOrEqual(844);
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
});

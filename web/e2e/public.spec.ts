import AxeBuilder from "@axe-core/playwright";
import { expect, test, type Page } from "@playwright/test";

/**
 * Public pages with the API stubbed in the browser (layout, accessibility, links, keyboard).
 * Live behaviour against the real API is covered by find-care.live.spec.ts.
 */
const inHours = (h: number) => new Date(Date.now() + h * 3_600_000).toISOString();
const providers = [
  { id: "p1", displayName: "Dr. Ama Kollie", specialty: "Family medicine", credentialReference: "x", nextAvailableAt: inHours(26) },
  { id: "p2", displayName: "Dr. Joseph Tarr", specialty: "Pediatrics", credentialReference: "x", nextAvailableAt: null },
  { id: "p3", displayName: "Dr. Musu Kamara", specialty: "Family medicine", credentialReference: "x", nextAvailableAt: inHours(50) },
];
/** `GET /providers/specialties` for the providers above (Phase 5D). */
const specialties = [
  { specialty: "Family medicine", providers: 2 },
  { specialty: "Pediatrics", providers: 1 },
];
const slots = [
  { id: "s1", startsAt: inHours(26), endsAt: inHours(26.5), consultationMode: "IN_PERSON" },
  { id: "s2", startsAt: inHours(50), endsAt: inHours(50.5), consultationMode: "TEXT" },
];
const page = (content: unknown[]) => ({ content, totalElements: content.length, totalPages: 1, number: 0, size: 25 });

async function stubApi(p: Page, { down = false } = {}) {
  await p.route("**/api/v1/providers?**", (route) => {
    if (down) return route.fulfill({ status: 502, body: "" });
    const url = new URL(route.request().url());
    const specialty = url.searchParams.get("specialty")?.toLowerCase() ?? "";
    const search = url.searchParams.get("search")?.toLowerCase() ?? "";
    const filtered = providers.filter(
      (provider) =>
        (!specialty || provider.specialty.toLowerCase().includes(specialty)) &&
        (!search || `${provider.displayName} ${provider.specialty}`.toLowerCase().includes(search)),
    );
    return route.fulfill({ json: page(filtered) });
  });
  await p.route("**/api/v1/providers/*/availability**", (route) => route.fulfill({ json: page(slots) }));
  await p.route("**/api/v1/providers/specialties", (route) => (down ? route.fulfill({ status: 502, body: "" }) : route.fulfill({ json: specialties })));
  await p.route(/\/api\/v1\/providers\/p\d$/, (route) => {
    const found = providers.find((provider) => route.request().url().endsWith(`/${provider.id}`));
    return found ? route.fulfill({ json: found }) : route.fulfill({ status: 404, json: { success: false, error: { code: "NOT_FOUND", message: "Provider not found", details: [] } } });
  });
  await p.route("**/api/v1/auth/session", (route) =>
    route.fulfill({ status: 401, json: { success: false, error: { code: "UNAUTHORIZED", message: "x" } } }),
  );
}

async function expectNoHorizontalScroll(p: Page) {
  const overflow = await p.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  expect(overflow, "no horizontal scroll").toBeLessThanOrEqual(0);
}

async function expectNoAxeViolations(p: Page) {
  const results = await new AxeBuilder({ page: p })
    .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"])
    .exclude("nextjs-portal")
    .analyze();
  expect(results.violations.map((v) => `${v.id} (${v.impact}): ${v.nodes[0]?.target.join(" ")}`)).toEqual([]);
}

test.describe("public pages", () => {
  for (const path of ["/", "/find-care", "/about", "/services"]) {
    test(`${path} fits, has one h1, and passes WCAG AA checks`, async ({ page: p }) => {
      await stubApi(p);
      await p.goto(path);
      await expect(p.getByRole("heading", { level: 1 })).toHaveCount(1);
      if (path === "/" || path === "/find-care") await expect(p.getByText("Dr. Ama Kollie").first()).toBeVisible();
      await expectNoHorizontalScroll(p);
      await expectNoAxeViolations(p);
    });
  }

  test("an unknown address answers 404 with a branded page and a way back", async ({ page: p }) => {
    await stubApi(p);
    const response = await p.goto("/no-such-page");
    expect(response?.status()).toBe(404);
    await expect(p.getByRole("heading", { level: 1, name: "Page not found" })).toBeVisible();
    await expect(p.getByRole("main").getByRole("link", { name: "Go to the homepage" })).toHaveAttribute("href", "/");
    await expect(p.getByRole("banner")).toBeVisible();
    await expectNoHorizontalScroll(p);
    await expectNoAxeViolations(p);
  });

  test("every internal link on the public pages resolves (no dead links)", async ({ page: p, request }) => {
    await stubApi(p);
    const hrefs = new Set<string>();
    for (const path of ["/", "/about", "/services", "/find-care"]) {
      await p.goto(path);
      await expect(p.getByRole("contentinfo")).toBeVisible();
      for (const href of await p.locator("a[href^='/']").evaluateAll((links) => links.map((a) => a.getAttribute("href")!))) {
        hrefs.add(href.split("#")[0].split("?")[0] || "/");
      }
    }
    for (const href of hrefs) {
      if (href.startsWith("/api/")) continue;
      expect((await request.get(href)).status(), href).toBe(200);
    }
    // Every reference footer link is present and routed (placeholders where content is pending).
    const footer = p.getByRole("contentinfo");
    for (const [name, href] of [
      ["For providers", "/for-providers"],
      ["Contact", "/contact"],
      ["Help center", "/help"],
      ["Privacy", "/privacy"],
      ["Accessibility", "/accessibility"],
      ["Terms of service", "/terms"],
    ]) {
      await expect(footer.getByRole("link", { name, exact: true })).toHaveAttribute("href", href);
    }
  });

  test("placeholder pages say their content is pending and offer a contact route", async ({ page: p }) => {
    await stubApi(p);
    for (const path of ["/help", "/privacy", "/accessibility", "/terms"]) {
      await p.goto(path);
      await expect(p.getByRole("heading", { level: 1 })).toBeVisible();
      await expect(p.getByText("This page is being prepared and is not yet approved.")).toBeVisible();
      await expect(p.getByRole("main").getByRole("link", { name: "Contact MedNet" })).toHaveAttribute("href", "/contact");
      await expect(p.getByRole("main").getByRole("link", { name: "mednet913@gmail.com" })).toHaveCount(0);
      await expectNoHorizontalScroll(p);
      await expectNoAxeViolations(p);
    }
  });

  test("publishes the supplied About, contact and provider requirements", async ({ page: p }) => {
    await stubApi(p);
    await p.goto("/about");
    await expect(p.getByText(/committed to transforming healthcare access in Liberia through technology and innovation/)).toBeVisible();

    await p.goto("/contact");
    const main = p.getByRole("main");
    await expect(main.getByRole("link", { name: "Call MedNet" })).toHaveAttribute("href", "tel:+231775773955");
    await expect(main.getByRole("link", { name: "Email MedNet" })).toHaveAttribute("href", "mailto:mednet913@gmail.com");
    await expect(main.getByRole("link", { name: "+231 775 773 955" })).toHaveCount(0);
    await expect(main.getByRole("link", { name: "mednet913@gmail.com" })).toHaveCount(0);
    await expect(main.getByText("Johnsonville, Montserrado County, Liberia")).toHaveCount(0);
    const footer = p.getByRole("contentinfo");
    await expect(footer.getByRole("link", { name: "+231 775 773 955" })).toHaveAttribute("href", "tel:+231775773955");
    await expect(footer.getByRole("link", { name: "mednet913@gmail.com" })).toHaveAttribute("href", "mailto:mednet913@gmail.com");
    await expect(footer.getByText("Johnsonville, Montserrado County, Liberia")).toBeVisible();
    await expect(footer).not.toContainText("MedNet does not replace emergency services.");

    await p.goto("/for-providers");
    const requirements = p.getByRole("region", { name: "Professional requirements" });
    for (const credential of [
      "Medical license",
      "Pharmaceutical license",
      "Nursing license",
      "Laboratory science license",
      "Physician assistant license",
    ]) {
      await expect(requirements).toContainText(credential);
    }
    await expect(p.getByRole("link", { name: "Apply as a provider" })).toHaveAttribute("href", "/sign-up/provider");
    await expect(p.getByRole("link", { name: "Already started? Sign in to continue" })).toHaveAttribute(
      "href",
      "/sign-in?redirect=%2Fprovider",
    );

    await p.goto("/sign-in");
    await expect(p.getByRole("link", { name: "See requirements and apply" })).toHaveAttribute("href", "/for-providers");
  });

  test("homepage shows only real specialties, real providers and no fees", async ({ page: p }) => {
    await stubApi(p);
    await p.goto("/");
    const categories = p.getByRole("region", { name: "Start with the right kind of care" });
    await expect(categories.getByRole("link", { name: /Family medicine.*2 approved providers/ })).toHaveAttribute(
      "href",
      "/find-care?specialty=Family%20medicine",
    );
    await expect(categories.getByRole("link", { name: /Pediatrics.*1 approved provider/ })).toBeVisible();
    await expect(categories.getByRole("link", { name: /Laboratory requests/ })).toHaveAttribute("href", "/services#laboratory");
    const text = await p.locator("main").innerText();
    expect(text).not.toMatch(/USD|Video consultation|payout|Profile verified/);
  });

  test("the directory being down shows error states, not empty promises", async ({ page: p }) => {
    await stubApi(p, { down: true });
    await p.goto("/");
    await expect(p.getByText("Providers could not be loaded")).toBeVisible();
    await p.goto("/find-care");
    await expect(p.getByText("Providers could not be loaded")).toBeVisible();
    await expect(p.getByRole("button", { name: "Try again" })).toBeVisible();
  });

  test("patients can browse providers by department or specialty", async ({ page: p }) => {
    await stubApi(p);
    await p.goto("/find-care");
    const department = p.getByRole("combobox", { name: "Department or specialty" });
    await expect(department).toBeEnabled();
    await department.selectOption("Family medicine");
    await p.getByRole("button", { name: "Search", exact: true }).click();
    await expect(p).toHaveURL(/specialty=Family\+medicine/);
    await expect(p.getByText("2 providers found")).toBeVisible();
    await expect(p.getByText("Dr. Ama Kollie")).toBeVisible();
    await expect(p.getByText("Dr. Joseph Tarr")).toHaveCount(0);

    await p.getByRole("link", { name: "Remove specialty filter: Family medicine" }).click();
    await expect(p).toHaveURL(/\/find-care$/);
    await p.getByRole("combobox", { name: "Department or specialty" }).selectOption("");
    await p.getByRole("button", { name: "Search", exact: true }).click();
    await expect(p).toHaveURL(/\/find-care(?:\?search=)?$/);
    expect(new URL(p.url()).searchParams.has("specialty")).toBe(false);
  });

  test("open times drawer: keyboard, Escape and focus", async ({ page: p }) => {
    await stubApi(p);
    await p.goto("/find-care");
    const trigger = p.getByRole("link", { name: "See open times: Dr. Ama Kollie" });
    await trigger.focus();
    await p.keyboard.press("Enter");
    const drawer = p.getByRole("dialog", { name: "Open times · Dr. Ama Kollie" });
    await expect(drawer).toBeVisible();
    await expect(drawer.getByRole("radio")).toHaveCount(2);
    await expectNoAxeViolations(p);

    await drawer.getByRole("radio").first().focus();
    await p.keyboard.press("Space");
    await expect(drawer.getByRole("radio").first()).toBeChecked();
    await expect(drawer.getByRole("link", { name: "Sign in to request this time" })).toHaveAttribute(
      "href",
      `/sign-in?redirect=${encodeURIComponent("/find-care?provider=p1&slot=s1")}`,
    );
    await p.keyboard.press("Escape");
    await expect(drawer).toBeHidden();
    await expect(p).toHaveURL(/\/find-care$/);
    await expectNoHorizontalScroll(p);
  });

  test("hero search works without JavaScript-only behaviour (plain GET form)", async ({ page: p }) => {
    await stubApi(p);
    await p.goto("/");
    const form = p.getByRole("search", { name: "Find a doctor" });
    await expect(form).toHaveAttribute("action", "/find-care");
    await form.getByRole("searchbox", { name: "What care do you need?" }).fill("Pediatrics");
    await form.getByRole("searchbox").press("Enter");
    await expect(p).toHaveURL(/\/find-care\?search=Pediatrics$/);
  });
});

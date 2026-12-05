import type { Locator, Page } from "@playwright/test";

export async function openWorkspaceNavigation(page: Page, workspace: string, compact: boolean): Promise<Locator> {
  if (compact) {
    await page.getByRole("button", { name: "Open workspace navigation" }).click();
  }
  return page.getByRole("navigation", { name: workspace });
}

export async function openAccountActions(page: Page, workspace: string, compact: boolean): Promise<Locator> {
  if (compact) {
    await page.getByRole("button", { name: "Open workspace navigation" }).click();
    return page.getByRole("dialog", { name: workspace });
  }
  await page.getByRole("button", { name: "Account" }).click();
  return page.getByRole("menu");
}

export function accountAction(actions: Locator, name: string, compact: boolean): Locator {
  return compact
    ? actions.getByRole("button", { name })
    : actions.getByRole("menuitem", { name });
}

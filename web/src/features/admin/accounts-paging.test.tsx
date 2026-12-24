import { fireEvent, render, screen, within } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { AccountsPanel } from "./accounts";
import { adminApi, type PlatformAccount } from "./admin-api";

vi.mock("./admin-workspace", () => ({
  useAdmin: () => ({
    session: { email: "root@example.test", role: "SUPER_ADMIN" },
    can: { manageAccountStatus: true, editAccounts: true, changeVerification: true, deleteAccounts: true },
  }),
}));

vi.mock("./admin-api", async (importOriginal) => {
  const actual = await importOriginal<typeof import("./admin-api")>();
  return { ...actual, adminApi: { ...actual.adminApi, accounts: vi.fn(), deleteAccount: vi.fn() } };
});

const account = (index: number) =>
  ({
    id: `id-${index}`,
    publicId: `PT-${index}`,
    email: `person${index}@example.test`,
    displayName: `Person ${index}`,
    accountType: "PATIENT",
    status: "ACTIVE",
    emailVerified: true,
    createdAt: "2026-01-01T00:00:00Z",
    updatedAt: "2026-01-01T00:00:00Z",
  }) as PlatformAccount;

describe("account list paging", () => {
  it("steps back a page after the only row of the last page is deleted", async () => {
    // jsdom has no <dialog> modal support.
    HTMLDialogElement.prototype.showModal ??= function (this: HTMLDialogElement) {
      this.setAttribute("open", "");
    };
    HTMLDialogElement.prototype.close ??= function (this: HTMLDialogElement) {
      this.removeAttribute("open");
    };
    let rows = Array.from({ length: 26 }, (_, index) => account(index));
    vi.mocked(adminApi.accounts).mockImplementation(async (page = 0, size = 25) => ({
      content: rows.slice(page * size, (page + 1) * size),
      number: page,
      size,
      totalElements: rows.length,
      totalPages: Math.ceil(rows.length / size),
    }));
    vi.mocked(adminApi.deleteAccount).mockImplementation(async (id) => {
      rows = rows.filter((row) => row.id !== id);
    });

    render(<AccountsPanel />);
    await screen.findAllByText("Person 0");
    fireEvent.click(screen.getByRole("button", { name: "Next page" }));
    fireEvent.click((await screen.findAllByRole("button", { name: "Open Person 25" }))[0]!);
    fireEvent.click(screen.getByRole("button", { name: "Delete account" }));
    fireEvent.click(within(screen.getByRole("dialog")).getByRole("button", { name: "Delete account" }));

    expect((await screen.findAllByText("Person 0")).length).toBeGreaterThan(0);
    expect(screen.queryByText("No accounts match these filters")).not.toBeInTheDocument();
  }, 20_000);
});

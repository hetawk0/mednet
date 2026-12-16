"use client";

import Link from "next/link";
import { Menu as MenuIcon } from "lucide-react";
import { usePathname } from "next/navigation";
import { useState } from "react";
import type { ReactNode } from "react";
import {
  WORKSPACES,
  activeNavItemId,
  workspaceNavItems,
  type WorkspaceDefinition,
  type WorkspaceId,
  type WorkspaceNavItem,
} from "@/features/workspace/workspaces";
import { Avatar } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { Drawer } from "@/components/ui/dialog";
import type { MenuItem } from "@/components/ui/menu";
import { cn } from "@/lib/cn";
import { Wordmark } from "./wordmark";

export type WorkspaceUser = {
  name: string;
  /** e.g. "Patient account" */
  description: string;
};

type WorkspaceShellProps = {
  /** Looked up here (client side) because nav icons are components and cannot cross the server boundary. */
  workspaceId: WorkspaceId;
  user: WorkspaceUser;
  /** Small line above the title, e.g. the date or "Current workspace". */
  eyebrow?: string;
  title: string;
  /** Top-bar controls; live account menus move into the mobile navigation drawer. */
  actions?: ReactNode;
  /** Direct account actions shown in the mobile drawer instead of a nested dropdown. */
  mobileAccountItems?: MenuItem[];
  /** Full-width notice above the top bar that stays visible while scrolling (preview workspaces). */
  banner?: ReactNode;
  children: ReactNode;
};

/**
 * Shared workspace navigation: a labelled drawer on phones, a compact rail on tablets, and a
 * full sidebar on wide screens.
 */
export function WorkspaceShell({
  workspaceId,
  user,
  eyebrow,
  title,
  actions,
  mobileAccountItems,
  banner,
  children,
}: WorkspaceShellProps) {
  const pathname = usePathname();
  const workspace = WORKSPACES[workspaceId];
  const navItems = workspaceNavItems(workspace);
  const activeId = activeNavItemId(workspace, pathname);

  return (
    <div className="grid min-h-dvh grid-cols-1 bg-canvas md:grid-cols-[var(--width-sidebar-rail)_minmax(0,1fr)] lg:grid-cols-[var(--width-sidebar)_minmax(0,1fr)]">
      <a
        href="#workspace-content"
        className="sr-only z-50 rounded-sm bg-surface px-4 py-3 text-ink focus:not-sr-only focus:fixed focus:top-3 focus:left-3"
      >
        Skip to content
      </a>

      <aside className="sticky top-0 z-20 hidden h-dvh flex-col bg-sidebar px-3 py-6 text-white md:flex lg:overflow-y-auto lg:px-5 [&_:focus-visible]:outline-green-100">
        <div className="px-1 lg:px-2">
          <span className="lg:hidden">
            <Wordmark tone="light" compact />
          </span>
          <span className="hidden lg:inline">
            <Wordmark tone="light" size="lg" />
          </span>
        </div>

        <p className="mt-8 hidden px-2 text-eyebrow font-semibold text-green-100 uppercase lg:block">
          {workspace.label}
        </p>

        <nav aria-label={workspace.label} className="mt-6 lg:mt-3">
          <NavList
            items={navItems}
            activeId={activeId}
            numbered={workspace.navStyle === "numbered"}
          />
        </nav>

        <div className="mt-auto border-t border-white/15 pt-4">
          {workspace.footerItems ? (
            <NavList items={workspace.footerItems} activeId={activeId} numbered={false} />
          ) : (
            <UserBadge user={user} tone="light" />
          )}
        </div>
      </aside>

      <div className="flex min-w-0 flex-col">
        {banner ? <div className="sticky top-0 z-10">{banner}</div> : null}
        <header className="flex min-h-[4.75rem] items-center gap-4 border-b border-border bg-surface px-4 md:px-6 lg:px-8">
          <MobileWorkspaceNavigation
            key={pathname}
            workspace={workspace}
            activeId={activeId}
            user={user}
            accountItems={mobileAccountItems}
          />
          <div className="min-w-0 flex-1">
            {eyebrow ? (
              <p className="text-caption text-text-secondary [overflow-wrap:anywhere] md:truncate">{eyebrow}</p>
            ) : null}
            <h1 title={title} className="text-xl font-semibold text-ink [overflow-wrap:anywhere] md:truncate md:text-[1.375rem]">
              {title}
            </h1>
          </div>
          <div className={cn("ml-auto flex shrink-0 items-center gap-3", workspace.preview ? "" : "hidden md:flex")}>
            {actions}
            {workspace.footerItems ? (
              <div className="flex items-center gap-3 md:border-l md:border-border md:pl-4">
                <UserBadge user={user} tone="dark" />
              </div>
            ) : null}
          </div>
        </header>

        <main id="workspace-content" className="min-w-0 flex-1 px-4 py-6 md:px-6 md:py-8 lg:px-8">
          {children}
        </main>
      </div>
    </div>
  );
}

function MobileWorkspaceNavigation({
  workspace,
  activeId,
  user,
  accountItems,
}: {
  workspace: WorkspaceDefinition;
  activeId?: string;
  user: WorkspaceUser;
  accountItems?: MenuItem[];
}) {
  const [open, setOpen] = useState(false);
  const navItems = workspaceNavItems(workspace);

  return (
    <>
      <Button
        variant="tertiary"
        className="size-11 shrink-0 px-0 md:hidden"
        aria-label="Open workspace navigation"
        aria-expanded={open}
        aria-haspopup="dialog"
        onClick={() => setOpen(true)}
      >
        <MenuIcon aria-hidden size={20} strokeWidth={1.8} />
      </Button>
      <Drawer open={open} onClose={() => setOpen(false)} title={workspace.label} side="left">
        <nav aria-label={workspace.label}>
          <NavList
            items={navItems}
            activeId={activeId}
            numbered={false}
            presentation="drawer"
            onNavigate={() => setOpen(false)}
          />
        </nav>
        {workspace.preview ? null : (
          <div className="mt-4 border-t border-border pt-4">
            <UserBadge user={user} tone="dark" showDetails />
            {accountItems && accountItems.length > 0 ? (
              <section
                aria-labelledby={`${workspace.id}-account-options`}
                className="mt-4 border-t border-border pt-4"
              >
                <h3
                  id={`${workspace.id}-account-options`}
                  className="text-eyebrow font-semibold text-text-secondary uppercase"
                >
                  Account options
                </h3>
                <ul className="mt-2 flex flex-col gap-1">
                  {accountItems.map((item) => (
                    <li key={item.id}>
                      <button
                        type="button"
                        aria-disabled={item.disabled || undefined}
                        onClick={() => {
                          if (item.disabled) return;
                          setOpen(false);
                          item.onSelect();
                        }}
                        className={cn(
                          "flex min-h-11 w-full items-center rounded-sm px-3 text-left text-body text-ink hover:bg-surface-soft aria-disabled:cursor-not-allowed aria-disabled:opacity-[0.42]",
                          item.tone === "critical" && "text-critical",
                        )}
                      >
                        {item.label}
                      </button>
                    </li>
                  ))}
                </ul>
              </section>
            ) : null}
            {workspace.footerItems ? (
              <nav
                aria-label={`${workspace.name} secondary navigation`}
                className="mt-4 border-t border-border pt-4"
              >
                <NavList
                  items={workspace.footerItems}
                  activeId={activeId}
                  numbered={false}
                  presentation="drawer"
                  onNavigate={() => setOpen(false)}
                />
              </nav>
            ) : null}
          </div>
        )}
      </Drawer>
    </>
  );
}

function NavList({
  items,
  activeId,
  numbered,
  presentation = "sidebar",
  onNavigate,
}: {
  items: WorkspaceNavItem[];
  activeId?: string;
  numbered: boolean;
  presentation?: "sidebar" | "drawer";
  onNavigate?: () => void;
}) {
  const inDrawer = presentation === "drawer";
  return (
    <ul className="flex flex-col gap-1">
      {items.map((item, index) => {
        const active = item.id === activeId;
        const Icon = item.icon;
        const number = String(index + 1).padStart(2, "0");
        return (
          <li key={item.id}>
            <Link
              href={item.href}
              aria-current={active ? "page" : undefined}
              onClick={inDrawer ? onNavigate : undefined}
              className={cn(
                "group relative flex min-h-11 items-center gap-3 rounded-sm text-body",
                inDrawer
                  ? "justify-start px-3 text-ink hover:bg-surface-soft"
                  : "justify-center px-2 text-white/85 hover:bg-white/10 hover:text-white lg:justify-start lg:px-3",
                active && inDrawer
                  ? "bg-green-50 font-semibold text-green-900 before:absolute before:inset-y-2 before:left-0 before:w-[3px] before:rounded-full before:bg-green-700"
                  : active &&
                  "bg-white/10 font-semibold text-white before:absolute before:inset-y-2 before:left-0 before:w-[3px] before:rounded-full before:bg-green-100",
              )}
            >
              {inDrawer ? (
                Icon ? <Icon aria-hidden size={20} strokeWidth={1.8} className="shrink-0" /> : null
              ) : numbered ? (
                Icon ? (
                  <>
                    <Icon aria-hidden size={20} strokeWidth={1.8} className="shrink-0 lg:hidden" />
                    <span
                      aria-hidden
                      className="hidden size-7 shrink-0 items-center justify-center rounded-sm bg-white/10 text-eyebrow font-semibold tabular-nums lg:inline-flex"
                    >
                      {number}
                    </span>
                  </>
                ) : (
                  <span
                    aria-hidden
                    className="inline-flex size-7 shrink-0 items-center justify-center rounded-sm bg-white/10 text-eyebrow font-semibold tabular-nums"
                  >
                    {number}
                  </span>
                )
              ) : Icon ? (
                <Icon aria-hidden size={20} strokeWidth={1.8} className="shrink-0" />
              ) : null}
              <span className={inDrawer ? "min-w-0" : "sr-only lg:not-sr-only"}>{item.label}</span>
              {inDrawer ? null : (
                <span
                  aria-hidden
                  className="pointer-events-none absolute top-1/2 left-full z-30 ml-3 hidden -translate-y-1/2 rounded-sm bg-green-950 px-3 py-1.5 text-caption font-semibold whitespace-nowrap text-white shadow-overlay ring-1 ring-white/15 group-hover:block group-focus-visible:block lg:hidden!"
                >
                  {item.label}
                </span>
              )}
            </Link>
          </li>
        );
      })}
    </ul>
  );
}

function UserBadge({
  user,
  tone,
  showDetails = false,
}: {
  user: WorkspaceUser;
  tone: "light" | "dark";
  showDetails?: boolean;
}) {
  return (
    <div className="flex items-center gap-3">
      <Avatar name={user.name} />
      <span
        className={cn(
          "min-w-0 flex-col",
          showDetails ? "flex" : tone === "light" ? "hidden lg:flex" : "hidden md:flex",
        )}
      >
        <span
          className={cn(
            "truncate text-data font-semibold",
            tone === "light" ? "text-white" : "text-ink",
          )}
        >
          {user.name}
        </span>
        <span
          className={cn(
            "truncate text-caption",
            tone === "light" ? "text-green-100" : "text-text-secondary",
          )}
        >
          {user.description}
        </span>
      </span>
    </div>
  );
}

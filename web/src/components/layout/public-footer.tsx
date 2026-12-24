import { Mail, MapPin, Phone } from "lucide-react";
import Link from "next/link";
import { EkdCredit } from "./ekd-credit";
import { PUBLIC_FOOTER_COLUMNS } from "./public-nav";
import { PUBLIC_CONTACT } from "./public-contact";
import { Wordmark } from "./wordmark";

/**
 * The brand and navigation come first; a contact band closes the footer before its copyright row.
 * Navigation stays in two columns on phones and expands to three link columns on larger screens.
 */
export function PublicFooter() {
  return (
    <footer className="border-t border-border bg-surface py-8 md:py-10">
      <div className="mx-auto max-w-page px-4 md:px-6 lg:px-8">
        <div className="grid grid-cols-2 gap-x-6 gap-y-8 md:grid-cols-[1.4fr_1fr_1fr] md:gap-x-10 lg:grid-cols-[1.5fr_repeat(3,1fr)] lg:gap-x-12">
          <div className="col-span-2 md:col-span-1">
            <Wordmark size="lg" priority={false} />
            <p className="mt-3 text-body leading-6 text-text-secondary">Professional healthcare access for Liberia.</p>
          </div>
          {PUBLIC_FOOTER_COLUMNS.map((column) => (
            <nav key={column.title} aria-label={column.title}>
              <h2 className="mb-2 text-body leading-6 font-bold text-ink">{column.title}</h2>
              <ul className="flex flex-col gap-1">
                {column.links.map((link) => (
                  <li key={link.label}>
                    <Link
                      href={link.href}
                      className="inline-flex min-h-11 w-fit items-center rounded-sm text-body font-medium text-text-secondary hover:text-action hover:underline hover:underline-offset-4"
                    >
                      {link.label}
                    </Link>
                  </li>
                ))}
              </ul>
            </nav>
          ))}
        </div>
        <section
          aria-labelledby="public-footer-contact-title"
          className="mt-8 grid gap-5 rounded-md bg-action-subtle p-5 md:grid-cols-[minmax(0,0.8fr)_minmax(0,2fr)] md:items-center md:p-6"
        >
          <h2 id="public-footer-contact-title" className="text-h2 font-semibold tracking-[-0.02em] text-green-950">
            Contact MedNet
          </h2>
          <address className="not-italic">
            <ul className="grid gap-x-6 gap-y-3 sm:grid-cols-2 lg:grid-cols-3">
              <li className="flex min-w-0 items-center gap-3">
                <Phone aria-hidden size={18} strokeWidth={1.8} className="shrink-0 text-action" />
                <a
                  href={PUBLIC_CONTACT.phone.href}
                  className="inline-flex min-h-11 min-w-0 items-center text-body font-semibold text-action underline underline-offset-2"
                >
                  {PUBLIC_CONTACT.phone.label}
                </a>
              </li>
              <li className="flex min-w-0 items-center gap-3">
                <Mail aria-hidden size={18} strokeWidth={1.8} className="shrink-0 text-action" />
                <a
                  href={PUBLIC_CONTACT.email.href}
                  className="inline-flex min-h-11 min-w-0 items-center break-all text-body font-semibold text-action underline underline-offset-2"
                >
                  {PUBLIC_CONTACT.email.label}
                </a>
              </li>
              <li className="flex min-w-0 items-start gap-3 sm:col-span-2 lg:col-span-1">
                <MapPin aria-hidden size={18} strokeWidth={1.8} className="mt-3 shrink-0 text-action" />
                <span className="py-2 text-body leading-6 text-text-secondary">{PUBLIC_CONTACT.address}</span>
              </li>
            </ul>
          </address>
        </section>
        <div className="mt-8 flex flex-col gap-2 border-t border-border pt-5 text-caption text-text-muted sm:flex-row sm:justify-between">
          <span>&copy; {new Date().getFullYear()} MedNet.</span>
          <EkdCredit />
          <span>English &middot; Liberia</span>
        </div>
      </div>
    </footer>
  );
}

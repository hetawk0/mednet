import type { ReactNode } from "react";
import Link from "next/link";
import { PageIntro } from "@/components/layout/page-intro";
import { ButtonLink } from "@/components/ui/button";

export type PublicContentSection = {
  id: string;
  title: string;
  content: ReactNode;
};

export function PublicContentPage({
  eyebrow,
  title,
  intro,
  updatedAt,
  sections,
}: {
  eyebrow: string;
  title: string;
  intro: string;
  updatedAt: string;
  sections: PublicContentSection[];
}) {
  return (
    <main id="main-content">
      <PageIntro eyebrow={eyebrow} title={title} centered>
        {intro}
      </PageIntro>
      <div className="mx-auto max-w-page px-4 py-8 md:px-6 md:py-12 lg:px-8">
        <div className="mx-auto max-w-6xl">
          <p className="text-caption text-text-muted">Last updated: {updatedAt}</p>
          <div className="mt-5 grid items-start gap-6 lg:grid-cols-[15rem_minmax(0,1fr)] lg:gap-10">
            <nav
              aria-label={`${title} contents`}
              className="h-fit rounded-md border border-border bg-surface p-5 shadow-card"
            >
              <h2 className="text-body font-semibold text-ink">On this page</h2>
              <ol className="mt-2 flex flex-wrap gap-x-4 gap-y-1 lg:flex-col lg:gap-0">
                {sections.map((section) => (
                  <li key={section.id}>
                    <Link
                      href={`#${section.id}`}
                      className="inline-flex min-h-11 items-center rounded-sm text-data font-medium text-action underline underline-offset-2"
                    >
                      {section.title}
                    </Link>
                  </li>
                ))}
              </ol>
            </nav>
            <article className="min-w-0 max-w-[72ch] space-y-9">
              {sections.map((section) => (
                <section
                  key={section.id}
                  aria-labelledby={section.id}
                  className="scroll-mt-24"
                >
                  <h2 id={section.id} className="text-h2 font-semibold tracking-[-0.02em] text-green-950">
                    {section.title}
                  </h2>
                  <div className="mt-3 space-y-4 text-body leading-7 text-text-secondary">{section.content}</div>
                </section>
              ))}
            </article>
          </div>
          <div className="mt-10 flex flex-col gap-4 rounded-md bg-action-subtle p-5 md:flex-row md:items-center md:justify-between md:p-6">
            <div>
              <h2 className="text-title font-semibold text-green-950">Need help?</h2>
              <p className="mt-1 text-body text-text-secondary">Contact MedNet and our team can point you in the right direction.</p>
            </div>
            <ButtonLink href="/contact" variant="secondary">
              Contact MedNet
            </ButtonLink>
          </div>
        </div>
      </div>
    </main>
  );
}

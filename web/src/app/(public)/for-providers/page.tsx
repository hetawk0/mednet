import type { Metadata } from "next";
import { PageIntro } from "@/components/layout/page-intro";
import { ButtonLink } from "@/components/ui/button";
import { Card, CardHeader } from "@/components/ui/card";

export const metadata: Metadata = {
  title: "Join MedNet as a provider",
  description: "Learn the professional license requirements and application steps for healthcare providers joining MedNet.",
};

const requirements = [
  { profession: "Medical doctors", credential: "Medical license" },
  { profession: "Pharmacists", credential: "Pharmaceutical license" },
  { profession: "Nurses", credential: "Nursing license" },
  { profession: "Laboratory scientists", credential: "Laboratory science license" },
  { profession: "Physician assistants", credential: "Physician assistant license" },
];

export default function Page() {
  return (
    <main id="main-content">
      <PageIntro
        eyebrow="For providers"
        title="Join MedNet as a healthcare provider"
        actions={
          <>
            <ButtonLink href="/sign-up/provider">Apply as a provider</ButtonLink>
            <ButtonLink href="/sign-in?redirect=%2Fprovider" variant="secondary">
              Already started? Sign in to continue
            </ButtonLink>
          </>
        }
      >
        MedNet welcomes healthcare professionals who want to make care more accessible across Liberia. Submit your professional
        details and the license or registration reference required for your field so a MedNet administrator can review your
        application.
      </PageIntro>
      <section aria-labelledby="requirements-title" className="mx-auto max-w-page px-4 py-10 md:px-6 lg:px-8 lg:py-14">
        <h2 id="requirements-title" className="text-title text-ink">
          Professional requirements
        </h2>
        <p className="mt-2 max-w-2xl text-body text-text-secondary">
          Applicants should have the applicable professional license or registration for their area of practice.
        </p>
        <ul className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {requirements.map(({ profession, credential }) => (
            <li key={profession}>
              <Card as="article" className="h-full">
                <CardHeader eyebrow="Required credential" title={profession} />
                <p className="mt-3 text-data text-ink-soft">{credential}</p>
              </Card>
            </li>
          ))}
        </ul>
        <Card className="mt-6">
          <CardHeader eyebrow="Application details" title="What to prepare" />
          <p className="mt-3 text-data text-ink-soft">
            The application asks for your display name, profession or specialty, and the relevant license or registration
            reference. MedNet records the reference you submit; it does not independently verify credentials. The current form
            does not accept document uploads.
          </p>
          <p className="mt-3 text-data text-ink-soft">
            If you already have a patient account, use <strong>Apply as a provider</strong> in your patient account menu to
            submit an application without creating another account.
          </p>
        </Card>
      </section>
    </main>
  );
}

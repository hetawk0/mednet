import type { Metadata } from "next";
import { PageIntro } from "@/components/layout/page-intro";
import { ButtonLink } from "@/components/ui/button";
import { Card, CardHeader, Eyebrow } from "@/components/ui/card";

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

const applicationSteps = [
  { title: "Use one MedNet account", detail: "Create an account, or apply from your patient account menu" },
  { title: "Add professional details", detail: "Display name, profession, or specialty" },
  { title: "Provide your credential reference", detail: "License or registration reference for your field" },
  { title: "Administrator review", detail: "Track your status; approval adds provider access without removing patient access" },
];

export default function Page() {
  return (
    <main id="main-content">
      <PageIntro
        eyebrow="For providers"
        title="Join MedNet as a healthcare provider"
        actions={
          <>
            <ButtonLink href="/sign-up/provider">Create a provider account</ButtonLink>
            <ButtonLink href="/sign-in?redirect=%2Fprovider" variant="secondary">
              Sign in with an existing account
            </ButtonLink>
          </>
        }
      >
        Whether you are new to MedNet or already have a patient account, you can apply with one account. Share your professional
        details and license or registration reference, then follow your application status as a MedNet administrator reviews it.
      </PageIntro>
      <section aria-labelledby="journey-title" className="mx-auto max-w-page px-4 py-10 md:px-6 lg:px-8 lg:py-14">
        <div className="max-w-3xl">
          <Eyebrow tone="action" size="section">Application journey</Eyebrow>
          <h2 id="journey-title" className="mt-2 text-h2 font-semibold tracking-[-0.02em] text-green-950">
            Your application, step by step
          </h2>
          <p className="mt-2 text-body text-text-secondary">
            Start with one account, share the details for your profession, and follow the review from your account.
          </p>
        </div>
        <ol className="mt-6 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
          {applicationSteps.map(({ title, detail }, index) => (
            <li key={title}>
              <Card as="article" className="h-full">
                <p className="text-eyebrow font-bold tracking-[0.08em] text-action">STEP {index + 1}</p>
                <h3 className="mt-2 text-title font-semibold text-ink">{title}</h3>
                <p className="mt-2 text-data text-text-secondary">{detail}</p>
              </Card>
            </li>
          ))}
        </ol>
      </section>
      <section aria-labelledby="requirements-title" className="mx-auto max-w-page px-4 pb-12 md:px-6 lg:px-8 lg:pb-16">
        <div className="max-w-3xl">
          <Eyebrow tone="action" size="section">What to prepare</Eyebrow>
          <h2 id="requirements-title" className="mt-2 text-h2 font-semibold tracking-[-0.02em] text-green-950">
            Professional requirements
          </h2>
          <p className="mt-2 text-body text-text-secondary">
            Applicants should have the applicable professional license or registration for their area of practice.
          </p>
        </div>
        <ul className="mt-6 grid gap-4 md:grid-cols-2 lg:grid-cols-3">
          {requirements.map(({ profession, credential }) => (
            <li key={profession}>
              <Card as="article" className="h-full">
                <CardHeader eyebrow="Required credential" title={profession} titleAs="h3" />
                <p className="mt-3 text-data text-ink-soft">{credential}</p>
              </Card>
            </li>
          ))}
        </ul>
      </section>
    </main>
  );
}

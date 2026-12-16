import type { Metadata } from "next";
import Link from "next/link";
import { PublicContentPage } from "@/features/public/public-content-page";

export const metadata: Metadata = {
  title: "Help center",
  description: "Find guidance on MedNet accounts, appointments, provider applications and care services.",
};

export default function Page() {
  return (
    <PublicContentPage
      eyebrow="Support"
      title="How can we help?"
      intro="Find clear steps for getting started, requesting care and using MedNet. If you still need help, contact our team."
      updatedAt="16 December 2026"
      sections={[
        {
          id: "getting-started",
          title: "Getting started",
          content: (
            <>
              <p>
                Create a patient account to manage care through MedNet. You will need to verify your email address before
                using account features. If you already have an account,{" "}
                <Link className="font-semibold text-action underline underline-offset-2" href="/sign-in">
                  sign in
                </Link>{" "}
                instead of registering again.
              </p>
              <p>
                You can apply to become a provider from your patient account menu, or start from the{" "}
                <Link className="font-semibold text-action underline underline-offset-2" href="/for-providers">
                  For providers
                </Link>{" "}
                page. Your patient account remains available while a provider application is reviewed.
              </p>
            </>
          ),
        },
        {
          id: "find-and-request-care",
          title: "Find and request care",
          content: (
            <>
              <p>
                Search the provider directory by name or specialty. Open a provider’s available times, choose an
                appointment option and send a request. A request is not confirmed until the provider accepts it.
              </p>
              <p>
                MedNet currently supports in-person appointments and text consultations. Visit{" "}
                <Link className="font-semibold text-action underline underline-offset-2" href="/find-care">
                  Find care
                </Link>{" "}
                to browse providers and available times.
              </p>
            </>
          ),
        },
        {
          id: "appointments-and-messages",
          title: "Appointments and messages",
          content: (
            <>
              <p>
                Check your patient workspace for appointment status and details. Messaging is available for eligible
                appointments after the provider confirms the request.
              </p>
              <p>
                If you need to change an appointment, open it in your workspace and use the available options before its
                scheduled start time.
              </p>
            </>
          ),
        },
        {
          id: "records-and-services",
          title: "Records, laboratory and home care",
          content: (
            <>
              <p>
                Your patient workspace brings together your health information, laboratory requests and home care
                requests. Results become available when they have completed the required review and release steps.
              </p>
              <p>
                You can manage provider access to your records from the sharing controls in your patient workspace.
                Access depends on your consent and an eligible care relationship.
              </p>
            </>
          ),
        },
        {
          id: "account-access",
          title: "Account access",
          content: (
            <>
              <p>
                If you cannot sign in, use{" "}
                <Link className="font-semibold text-action underline underline-offset-2" href="/reset">
                  reset your password
                </Link>{" "}
                to regain access. Keep your password private and contact MedNet if you think someone else has used your
                account.
              </p>
              <p>
                For questions about an application, account or service request, contact us using the details on the{" "}
                <Link className="font-semibold text-action underline underline-offset-2" href="/contact">
                  Contact page
                </Link>
                .
              </p>
            </>
          ),
        },
      ]}
    />
  );
}

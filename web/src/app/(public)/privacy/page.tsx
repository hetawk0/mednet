import type { Metadata } from "next";
import { PublicContentPage } from "@/features/public/public-content-page";

export const metadata: Metadata = {
  title: "Privacy",
  description: "Learn what information MedNet uses to provide care services and how access to health information is managed.",
};

export default function Page() {
  return (
    <PublicContentPage
      eyebrow="Policies"
      title="Privacy"
      intro="This notice explains the information MedNet handles when you use the platform and the controls available for your account and health information."
      updatedAt="16 December 2026"
      sections={[
        {
          id: "information-we-handle",
          title: "Information we handle",
          content: (
            <>
              <p>
                The information MedNet handles depends on how you use the platform. It can include account and contact
                details, provider profile and application details, appointment requests, messages, home care requests,
                laboratory requests and results, and health information you choose to add to your record.
              </p>
              <p>
                Health information may include medical history, allergies, diagnoses, medication schedules, vital
                readings, consultation messages and laboratory results.
              </p>
            </>
          ),
        },
        {
          id: "how-information-is-used",
          title: "How information is used",
          content: (
            <p>
              MedNet uses information to operate accounts, support provider applications, coordinate appointment and
              service requests, make records available to the people you authorize, send account and service
              communications, protect the platform and meet applicable obligations.
            </p>
          ),
        },
        {
          id: "who-can-access-information",
          title: "Who can access information",
          content: (
            <>
              <p>
                Providers can access patient information only when the care relationship and required consent allow it.
                Patients can manage provider access through record-sharing controls. Laboratory staff can access the
                information needed for their assigned laboratory work.
              </p>
              <p>
                Administrative staff manage accounts and platform workflows. The application does not provide them
                access to patient clinical records. Access to sensitive records and changes is recorded for audit.
              </p>
              <p>
                MedNet also relies on service providers to support platform operations, such as hosting, account
                authentication and email delivery.
              </p>
            </>
          ),
        },
        {
          id: "cookies-and-security",
          title: "Cookies and account security",
          content: (
            <>
              <p>
                MedNet uses a session cookie to keep you signed in. The session is protected with security controls,
                including protections for account-changing requests. The web app does not store your session credentials
                in browser storage.
              </p>
              <p>
                Use a strong, private password and contact MedNet if you suspect someone has accessed your account.
                Avoid sending detailed health information through ordinary email.
              </p>
            </>
          ),
        },
        {
          id: "retention-and-requests",
          title: "Retention and privacy requests",
          content: (
            <>
              <p>
                MedNet keeps information for as long as it is needed to provide the service, support care records,
                protect platform security and meet applicable recordkeeping obligations. Retention periods differ by
                information type.
              </p>
              <p>
                To ask about information associated with your account, or to request access, correction or deletion,
                contact MedNet. A deletion request may be limited where information needs to remain available for care,
                security, audit or applicable legal requirements.
              </p>
            </>
          ),
        },
        {
          id: "notice-updates",
          title: "Updates to this notice",
          content: (
            <p>
              This notice may be updated as MedNet services and information practices change. The date at the top of
              the page shows when it was last reviewed.
            </p>
          ),
        },
      ]}
    />
  );
}

import type { Metadata } from "next";
import Link from "next/link";
import { PublicContentPage } from "@/features/public/public-content-page";

export const metadata: Metadata = {
  title: "Terms of service",
  description: "Understand how MedNet works, what to expect from care requests and how to use the platform responsibly.",
};

export default function Page() {
  return (
    <PublicContentPage
      eyebrow="Policies"
      title="Terms of service"
      intro="These terms explain the current MedNet services and the responsibilities that help keep the platform useful and respectful."
      updatedAt="16 December 2026"
      sections={[
        {
          id: "using-mednet",
          title: "Using MedNet",
          content: (
            <p>
              MedNet is a digital platform that helps people in Liberia find healthcare providers and use services such
              as appointment requests, text consultations, laboratory requests and home care requests. The services
              available to you depend on your account and the features currently offered.
            </p>
          ),
        },
        {
          id: "accounts-and-security",
          title: "Accounts and security",
          content: (
            <>
              <p>
                Keep your account information accurate and your sign-in details private. You are responsible for
                activity carried out through your account. Contact MedNet promptly if you believe someone else has
                accessed it.
              </p>
              <p>
                Use MedNet only for lawful purposes. Do not impersonate another person, access another person’s
                information without permission, interfere with the platform or submit information you are not
                authorized to share.
              </p>
            </>
          ),
        },
        {
          id: "care-and-appointments",
          title: "Care and appointments",
          content: (
            <>
              <p>
                MedNet provides digital tools for connecting with healthcare professionals; care is provided by the
                professional, not by the platform. Appointment requests remain pending until the provider accepts
                them. Available appointment modes are shown when you make a request.
              </p>
              <p>
                A provider application asks for professional details and a license or registration reference. MedNet
                records the reference submitted, but does not independently verify credentials. Approval to join the
                directory is not a guarantee of professional outcomes.
              </p>
            </>
          ),
        },
        {
          id: "health-information",
          title: "Health information and consent",
          content: (
            <p>
              Share only information you are permitted to provide. Patient record access is limited by the care
              relationship and the patient’s consent. Patients can manage provider access through the record-sharing
              controls available in their account.
            </p>
          ),
        },
        {
          id: "service-changes",
          title: "Service changes",
          content: (
            <p>
              MedNet’s features may change as the platform develops. Some services or functions may not be available
              for every account or at every time. For help with an account, request or service, contact MedNet.
            </p>
          ),
        },
        {
          id: "contact",
          title: "Questions",
          content: (
            <p>
              If you have a question about these terms or using MedNet, visit the{" "}
              <Link className="font-semibold text-action underline underline-offset-2" href="/contact">
                Contact page
              </Link>
              .
            </p>
          ),
        },
      ]}
    />
  );
}

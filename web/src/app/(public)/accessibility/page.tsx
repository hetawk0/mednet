import type { Metadata } from "next";
import { PUBLIC_CONTACT } from "@/components/layout/public-contact";
import { PublicContentPage } from "@/features/public/public-content-page";

export const metadata: Metadata = {
  title: "Accessibility",
  description: "MedNet’s accessibility goals, current status and ways to request help or report an accessibility barrier.",
};

export default function Page() {
  return (
    <PublicContentPage
      eyebrow="Accessibility"
      title="Access for everyone"
      intro="MedNet aims to make its website and digital health services clear and usable for as many people as possible."
      updatedAt="16 December 2026"
      sections={[
        {
          id: "our-commitment",
          title: "Our commitment",
          content: (
            <>
              <p>
                Our accessibility work is guided by the{" "}
                <a
                  className="font-semibold text-action underline underline-offset-2"
                  href="https://www.w3.org/TR/WCAG22/"
                >
                  Web Content Accessibility Guidelines (WCAG) 2.2 Level AA
                </a>
                , a W3C Recommendation. We consider accessibility in page structure, keyboard use, text readability,
                color contrast, form labels and responsive layouts.
              </p>
              <p>
                This is a goal, not a claim that every MedNet page or workflow currently conforms to every WCAG
                criterion. MedNet has not completed a full WCAG 2.2 AA conformance audit.
              </p>
            </>
          ),
        },
        {
          id: "getting-help",
          title: "Getting help",
          content: (
            <p>
              If a page or feature creates a barrier, contact us at{" "}
              <a className="font-semibold text-action underline underline-offset-2" href={PUBLIC_CONTACT.email.href}>
                {PUBLIC_CONTACT.email.label}
              </a>{" "}
              or{" "}
              <a className="font-semibold text-action underline underline-offset-2" href={PUBLIC_CONTACT.phone.href}>
                {PUBLIC_CONTACT.phone.label}
              </a>
              . You can also ask for help using a service or receiving information in another format.
            </p>
          ),
        },
        {
          id: "report-a-barrier",
          title: "Report an accessibility barrier",
          content: (
            <>
              <p>To help us understand and address the issue, include:</p>
              <ul className="list-disc space-y-2 pl-6">
                <li>the page or feature where you encountered the barrier;</li>
                <li>what you were trying to do and what happened; and</li>
                <li>the device, browser or assistive technology you were using, if you know it.</li>
              </ul>
              <p>
                Please do not include passwords or unnecessary health information in your report. We will use the
                details to investigate the issue and improve the experience.
              </p>
            </>
          ),
        },
      ]}
    />
  );
}

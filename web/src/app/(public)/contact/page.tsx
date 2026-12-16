import type { Metadata } from "next";
import { Mail, Phone } from "lucide-react";
import { PageIntro } from "@/components/layout/page-intro";
import { PUBLIC_CONTACT } from "@/components/layout/public-contact";
import { ButtonLink } from "@/components/ui/button";

export const metadata: Metadata = {
  title: "Contact MedNet",
  description: `Contact MedNet in ${PUBLIC_CONTACT.address}.`,
};

export default function Page() {
  return (
    <main id="main-content">
      <PageIntro
        eyebrow="Contact"
        title="Get in touch"
        centered
        actions={
          <>
            <ButtonLink href={PUBLIC_CONTACT.phone.href} leadingIcon={<Phone aria-hidden size={18} strokeWidth={1.8} />}>
              Call MedNet
            </ButtonLink>
            <ButtonLink
              href={PUBLIC_CONTACT.email.href}
              variant="secondary"
              leadingIcon={<Mail aria-hidden size={18} strokeWidth={1.8} />}
            >
              Email MedNet
            </ButtonLink>
          </>
        }
      >
        Choose how you would like to reach us.
      </PageIntro>
    </main>
  );
}

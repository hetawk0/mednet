import type { Metadata } from "next";
import { Mail, MapPin, Phone } from "lucide-react";
import { PageIntro } from "@/components/layout/page-intro";
import { Card, CardHeader } from "@/components/ui/card";

export const metadata: Metadata = {
  title: "Contact MedNet",
  description: "Contact MedNet in Johnsonville, Montserrado County, Liberia.",
};

export default function Page() {
  return (
    <main id="main-content">
      <PageIntro eyebrow="Contact" title="Contact MedNet">
        Get in touch with the MedNet team using the contact details below.
      </PageIntro>
      <section aria-label="MedNet contact details" className="mx-auto grid max-w-page gap-4 px-4 py-10 md:grid-cols-3 md:px-6 lg:px-8 lg:py-14">
        <Card as="article">
          <CardHeader eyebrow="Call us" title="Phone" />
          <div className="mt-4 flex items-center gap-3">
            <Phone aria-hidden size={20} className="shrink-0 text-action" />
            <a className="min-h-11 content-center text-data font-semibold text-green-800 underline" href="tel:+231775773955">
              +231 775 773 955
            </a>
          </div>
        </Card>
        <Card as="article">
          <CardHeader eyebrow="Write to us" title="Email" />
          <div className="mt-4 flex items-center gap-3">
            <Mail aria-hidden size={20} className="shrink-0 text-action" />
            <a className="min-h-11 content-center break-all text-data font-semibold text-green-800 underline" href="mailto:mednet913@gmail.com">
              mednet913@gmail.com
            </a>
          </div>
        </Card>
        <Card as="article">
          <CardHeader eyebrow="Find us" title="Address" />
          <div className="mt-4 flex items-start gap-3">
            <MapPin aria-hidden size={20} className="mt-1 shrink-0 text-action" />
            <p className="text-data text-ink">Johnsonville, Montserrado County, Liberia</p>
          </div>
        </Card>
      </section>
    </main>
  );
}

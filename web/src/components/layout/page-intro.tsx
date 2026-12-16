import type { ReactNode } from "react";
import Image from "next/image";
import { Eyebrow } from "@/components/ui/card";

/**
 * Intro band for public information pages without a reference layout (About, Services, Find care).
 * Built from the homepage hero: the same brand gradient, action-green eyebrow and semibold heading,
 * at H1 size instead of display size. Interpretation logged in DESIGN_SYSTEM.md §14.
 */
export function PageIntro({
  eyebrow,
  title,
  children,
  actions,
  image,
  centered = false,
}: {
  eyebrow: string;
  title: string;
  children: ReactNode;
  actions?: ReactNode;
  image?: { src: string; alt: string };
  centered?: boolean;
}) {
  return (
    <div className="bg-[linear-gradient(105deg,#f9faf8_0%,#f2f6f3_56%,#e7f2ed_100%)]">
      <div
        className={`mx-auto max-w-page px-4 py-12 md:px-6 md:py-16 lg:px-8 lg:py-20 ${
          image ? "grid gap-8 lg:grid-cols-[minmax(0,1.1fr)_minmax(0,0.9fr)] lg:items-center lg:gap-12" : ""
        }`}
      >
        <div className={`min-w-0 ${centered ? "text-center" : ""}`}>
          <Eyebrow tone="action">{eyebrow}</Eyebrow>
          <h1
            className={`mt-3 max-w-3xl font-semibold tracking-[-0.03em] text-green-950 ${
              centered
                ? "mx-auto text-[2.5rem] leading-[3rem] md:text-[3.5rem] md:leading-[4rem]"
                : "text-[2.25rem] leading-[2.75rem] md:text-[3rem] md:leading-[3.5rem]"
            }`}
          >
            {title}
          </h1>
          <div
            className={`mt-4 max-w-2xl text-text-secondary ${
              centered ? "mx-auto text-xl leading-[1.6]" : "text-[1.125rem] leading-[1.65]"
            }`}
          >
            {children}
          </div>
          {actions ? <div className={`mt-8 flex flex-wrap gap-3 ${centered ? "justify-center" : ""}`}>{actions}</div> : null}
        </div>
        {image ? (
          <div className="relative mx-auto aspect-[4/3] w-full max-w-[34rem] overflow-hidden rounded-[10rem_10rem_0.75rem_0.75rem] border border-border shadow-overlay lg:max-w-none">
            <Image
              src={image.src}
              alt={image.alt}
              fill
              priority
              unoptimized
              sizes="(min-width: 1200px) 40vw, 100vw"
              className="object-cover"
            />
          </div>
        ) : null}
      </div>
    </div>
  );
}

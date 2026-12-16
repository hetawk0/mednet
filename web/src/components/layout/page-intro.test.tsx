import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { PageIntro } from "./page-intro";

describe("PageIntro", () => {
  it("renders optional local photography with descriptive alternative text", () => {
    render(
      <PageIntro
        eyebrow="Services"
        title="Care options"
        image={{ src: "/images/digital-care.webp", alt: "Healthcare professional using a phone" }}
      >
        Explore MedNet services.
      </PageIntro>,
    );

    expect(screen.getByRole("img", { name: "Healthcare professional using a phone" })).toHaveAttribute(
      "src",
      "/images/digital-care.webp",
    );
  });

  it("keeps photography optional for pages without image content", () => {
    render(
      <PageIntro eyebrow="Help" title="How can we help?">
        Get support with MedNet.
      </PageIntro>,
    );

    expect(screen.queryByRole("img")).not.toBeInTheDocument();
  });

  it("can center a page introduction without adding content", () => {
    render(
      <PageIntro eyebrow="Help" title="Help center" centered>
        This page is being prepared and is not yet approved.
      </PageIntro>,
    );

    expect(screen.getByRole("heading", { level: 1 }).parentElement).toHaveClass("text-center");
  });
});

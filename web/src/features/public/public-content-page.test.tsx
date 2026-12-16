import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { PublicContentPage } from "./public-content-page";

describe("PublicContentPage", () => {
  it("provides a readable article container and working section navigation", () => {
    render(
      <PublicContentPage
        eyebrow="Policies"
        title="Privacy"
        intro="How MedNet handles information."
        updatedAt="16 December 2026"
        sections={[
          {
            id: "information",
            title: "Information we handle",
            content: <p>Account and care information.</p>,
          },
        ]}
      />,
    );

    expect(screen.getByRole("navigation", { name: "Privacy contents" }).className).toContain("bg-surface");
    expect(screen.getByRole("link", { name: "Information we handle" })).toHaveAttribute("href", "#information");
    expect(screen.getByRole("region", { name: "Information we handle" })).toHaveAttribute(
      "aria-labelledby",
      "information",
    );
    expect(screen.getByRole("heading", { name: "Information we handle" })).toHaveAttribute("id", "information");
  });
});

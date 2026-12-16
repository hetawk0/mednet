import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { HomeHero } from "./home-hero";

describe("HomeHero", () => {
  it("keeps the care search usable and serves its photo directly", () => {
    render(<HomeHero />);

    expect(screen.getByRole("search", { name: "Find a doctor" })).toHaveAttribute("action", "/find-care");
    expect(screen.getByRole("button", { name: "Find a doctor" })).toHaveAttribute("type", "submit");
    expect(screen.getByRole("img", { name: "Two healthcare workers reviewing information together" })).toHaveAttribute(
      "src",
      "/images/hero-care.jpg",
    );
  });
});

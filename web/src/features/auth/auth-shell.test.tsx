import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { AuthShell } from "./auth-shell";

describe("AuthShell", () => {
  it("serves the sign-in photo directly instead of using the unavailable image optimizer", () => {
    render(
      <AuthShell eyebrow="Secure access" title="Sign in securely." description="Sign in to your account." showPhoto>
        <div>Sign-in form</div>
      </AuthShell>,
    );

    expect(
      screen.getByRole("img", { name: "Two healthcare professionals reviewing information on a tablet" }),
    ).toHaveAttribute("src", "/images/hero-care.jpg");
  });
});

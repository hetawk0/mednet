import { ImageResponse } from "next/og";

// The picture shown when a link is shared.
export const alt = "MedNet: Find doctors and request appointments";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OpengraphImage() {
  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "center",
          padding: 80,
          background: "#0b3b3c",
          color: "#f5fbfb",
        }}
      >
        <div style={{ display: "flex", fontSize: 44, color: "#7dd3c7" }}>
          MedNet
        </div>
        <div style={{ display: "flex", fontSize: 72, marginTop: 24, lineHeight: 1.15 }}>
          Find doctors and request appointments
        </div>
        <div style={{ display: "flex", fontSize: 32, marginTop: 40, opacity: 0.75 }}>
          Healthcare in Liberia
        </div>
      </div>
    ),
    size,
  );
}

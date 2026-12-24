import type { MetadataRoute } from "next";

// Public pages only. Add a new public page here so search engines find it.
const PATHS = [
  "/",
  "/find-care",
  "/services",
  "/for-providers",
  "/about",
  "/help",
  "/contact",
  "/accessibility",
  "/privacy",
  "/terms",
];

export default function sitemap(): MetadataRoute.Sitemap {
  return PATHS.map((path) => ({ url: `https://mednetlib.com${path}` }));
}

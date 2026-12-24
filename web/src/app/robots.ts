import type { MetadataRoute } from "next";

export default function robots(): MetadataRoute.Robots {
  return {
    rules: { userAgent: "*", allow: "/", disallow: ["/api/", "/admin", "/patient", "/provider", "/laboratory", "/home-care", "/account", "/preview", "/foundation"] },
    sitemap: "https://mednetlib.com/sitemap.xml",
  };
}

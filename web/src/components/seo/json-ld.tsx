// Structured data that tells search engines what this product is.
const DATA = {
  "@context": "https://schema.org",
  "@type": "WebSite",
  "name": "MedNet",
  "url": "https://mednetlib.com",
  "description": "Find approved doctors in Liberia and request appointments."
};

export function JsonLd() {
  return (
    <script
      type="application/ld+json"
      dangerouslySetInnerHTML={{ __html: JSON.stringify(DATA) }}
    />
  );
}

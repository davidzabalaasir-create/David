import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Genera HTML estático en out/: sirve para Vercel, Nginx, Apache...
  output: "export",
  trailingSlash: true,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;

/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'export', // Forces Next.js to build static assets into the 'out' directory
  images: {
    unoptimized: true, // Required for static HTML exports
  },
};

module.exports = nextConfig;
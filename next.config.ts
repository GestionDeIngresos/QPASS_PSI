import type { NextConfig } from "next";

// El worker Node se inicia por ruta: incluir también sus dependencias dinámicas.
const archivosOCR = [
  './node_modules/@tesseract.js-data/spa/**/*',
  './node_modules/tesseract.js/package.json',
  './node_modules/tesseract.js/src/**/*',
  './node_modules/tesseract.js-core/**/*',
  './node_modules/bmp-js/**/*',
  './node_modules/regenerator-runtime/**/*',
  './node_modules/is-url/**/*',
  './node_modules/wasm-feature-detect/**/*',
  './node_modules/node-fetch/**/*',
  './node_modules/whatwg-url/**/*',
  './node_modules/tr46/**/*',
  './node_modules/webidl-conversions/**/*',
  './node_modules/pdfjs-dist/package.json',
  './node_modules/pdfjs-dist/legacy/build/**/*',
  './node_modules/pdfjs-dist/standard_fonts/**/*',
  './node_modules/pdfjs-dist/wasm/**/*',
];

const nextConfig: NextConfig = {
  poweredByHeader: false,
  async headers() {
    return [{ source: '/:path*', headers: [
      { key: 'X-Frame-Options', value: 'DENY' },
      { key: 'X-Content-Type-Options', value: 'nosniff' },
      { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
      { key: 'Permissions-Policy', value: 'camera=(self), microphone=(), geolocation=(), payment=(), usb=()' },
      ...(process.env.NODE_ENV === 'production' ? [{ key: 'Strict-Transport-Security', value: 'max-age=31536000; includeSubDomains' }] : []),
    ] }]
  },
  images: {
    remotePatterns: process.env.NEXT_PUBLIC_SUPABASE_URL ? [{
      protocol: 'https',
      hostname: new URL(process.env.NEXT_PUBLIC_SUPABASE_URL).hostname,
      pathname: '/storage/v1/object/public/eventos/**',
      search: '',
    }] : [],
  },
  serverExternalPackages: ['tesseract.js', 'tesseract.js-core', '@tesseract.js-data/spa', 'pdfjs-dist', '@napi-rs/canvas', 'sharp'],
  outputFileTracingIncludes: {
    '/api/pagos/qr': ['./assets/pagos/**/*'],
    '/eventos/*/comprar': archivosOCR,
  },
  experimental: { serverActions: { bodySizeLimit: '6mb' } },
};

export default nextConfig;

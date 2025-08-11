import React from 'react';

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="min-h-screen font-sans antialiased bg-gray-50 text-gray-900">
        <header className="p-4 shadow bg-white mb-4">
          <h1 className="text-xl font-bold">FracMint</h1>
        </header>
        <main className="container mx-auto p-4">{children}</main>
      </body>
    </html>
  );
}

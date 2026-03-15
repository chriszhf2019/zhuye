import type { Metadata } from "next";
import { Inter, JetBrains_Mono } from "next/font/google";
import "./globals.css";
import { ThemeProvider } from "@/components/theme-provider";
import { ClerkProvider } from "@clerk/nextjs";

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
  display: "swap",
});

const jetbrains = JetBrains_Mono({
  subsets: ["latin"],
  variable: "--font-jetbrains",
  display: "swap",
});

export const metadata: Metadata = {
  title: {
    default: "VeloLabs.top - 速度与创新的实验场",
    template: "%s | VeloLabs.top"
  },
  description: "记录开发历程，沉淀技术工具。探索我们的 Web 应用、小程序和知识库。",
  keywords: ["VeloLabs", "开发", "技术工具", "Web应用", "小程序", "知识库", "React", "Next.js", "TypeScript"],
  authors: [{ name: "VeloLabs" }],
  creator: "VeloLabs",
  publisher: "VeloLabs",
  formatDetection: {
    email: false,
    address: false,
    telephone: false,
  },
  metadataBase: new URL("https://velolabs.top"),
  openGraph: {
    type: "website",
    locale: "zh_CN",
    url: "https://velolabs.top",
    title: "VeloLabs.top - 速度与创新的实验场",
    description: "记录开发历程，沉淀技术工具",
    siteName: "VeloLabs.top",
    images: [
      {
        url: "/og-image.png",
        width: 1200,
        height: 630,
        alt: "VeloLabs.top"
      }
    ]
  },
  twitter: {
    card: "summary_large_image",
    title: "VeloLabs.top - 速度与创新的实验场",
    description: "记录开发历程，沉淀技术工具",
    images: ["/og-image.png"],
    creator: "@velolabs"
  },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      "max-video-preview": -1,
      "max-image-preview": "large",
      "max-snippet": -1,
    },
  },
  verification: {
    google: "your-google-verification-code",
  },
};

const jsonLd = {
  "@context": "https://schema.org",
  "@type": "WebSite",
  name: "VeloLabs.top",
  url: "https://velolabs.top",
  description: "记录开发历程，沉淀技术工具",
  potentialAction: {
    "@type": "SearchAction",
    target: "https://velolabs.top/search?q={search_term_string}",
    "query-input": "required name=search_term_string"
  },
  author: {
    "@type": "Organization",
    name: "VeloLabs",
    url: "https://velolabs.top"
  }
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="zh-CN" suppressHydrationWarning>
      <head>
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
        />
      </head>
      <body className={`${inter.variable} ${jetbrains.variable} font-sans antialiased`}>
        <ClerkProvider>
          <ThemeProvider
            attribute="class"
            defaultTheme="dark"
            enableSystem
            disableTransitionOnChange
          >
            {children}
          </ThemeProvider>
        </ClerkProvider>
      </body>
    </html>
  );
}

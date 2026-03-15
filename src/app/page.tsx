import { Navbar } from "@/components/navbar";
import { HeroSection } from "@/components/hero-section";
import { WebApplications } from "@/components/web-applications";
import { MobileApps } from "@/components/mobile-apps";
import { KnowledgeBase } from "@/components/knowledge-base";
import { Footer } from "@/components/footer";

export default function Home() {
  return (
    <main className="min-h-screen">
      <Navbar />
      <div className="pt-16">
        <HeroSection />
        <WebApplications />
        <MobileApps />
        <KnowledgeBase />
        <Footer />
      </div>
    </main>
  );
}

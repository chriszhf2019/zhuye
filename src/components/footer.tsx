"use client";

import * as React from "react";
import { Github, Mail } from "lucide-react";
import { cn } from "@/lib/utils";

export const Footer = React.memo(function Footer() {
  return (
    <footer className="border-t border-border/30 bg-card/30">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div className="flex flex-col sm:flex-row justify-between items-center gap-4">
          <div className="flex items-center gap-2">
            <div className="w-6 h-6 rounded-md bg-primary flex items-center justify-center">
              <span className="text-primary-foreground font-bold text-sm">V</span>
            </div>
            <span className="text-sm text-muted-foreground">© 2026 VeloLabs.top</span>
          </div>
          <div className="flex items-center gap-3">
            <a
              href="https://github.com"
              target="_blank"
              rel="noopener noreferrer"
              className={cn(
                "p-2 rounded-md border border-border/50",
                "hover:bg-secondary hover:border-primary/30",
                "transition-all"
              )}
            >
              <Github className="h-4 w-4 text-muted-foreground" />
            </a>
            <a
              href="mailto:contact@velolabs.top"
              className={cn(
                "p-2 rounded-md border border-border/50",
                "hover:bg-secondary hover:border-primary/30",
                "transition-all"
              )}
            >
              <Mail className="h-4 w-4 text-muted-foreground" />
            </a>
          </div>
        </div>
      </div>
    </footer>
  );
});

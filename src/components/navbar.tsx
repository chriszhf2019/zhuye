"use client";

import * as React from "react";
import { SearchButton } from "./search-button";
import { ThemeToggle } from "./theme-toggle";
import { GithubLink } from "./github-link";
import { Settings } from "lucide-react";
import { cn } from "@/lib/utils";
import Link from "next/link";

export function Navbar() {
  return (
    <nav
      role="navigation"
      aria-label="主导航"
      className={cn(
        "fixed top-0 left-0 right-0 z-50",
        "border-b border-border/40 backdrop-blur-md",
        "bg-background/80"
      )}
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-16">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-lg bg-primary flex items-center justify-center">
              <span className="text-primary-foreground font-bold text-lg">V</span>
            </div>
            <span className="font-semibold text-lg hidden sm:inline">
              VeloLabs.top
            </span>
          </div>

          <div className="flex items-center gap-2">
            <SearchButton />
            <ThemeToggle />
            <GithubLink />
            <Link
              href="/admin"
              className="p-2 hover:bg-secondary rounded-lg transition-colors"
              title="管理后台"
            >
              <Settings className="h-5 w-5 text-muted-foreground" />
            </Link>
          </div>
        </div>
      </div>
    </nav>
  );
}

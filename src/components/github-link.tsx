"use client";

import * as React from "react";
import { Github } from "lucide-react";
import { cn } from "@/lib/utils";

export const GithubLink = React.memo(function GithubLink() {
  return (
    <a
      href="https://github.com"
      target="_blank"
      rel="noopener noreferrer"
      aria-label="GitHub 链接"
      className={cn(
        "p-2 rounded-lg hover:bg-secondary transition-colors",
        "text-foreground focus:outline-none focus:ring-2 focus:ring-primary"
      )}
    >
      <Github className="h-5 w-5" />
    </a>
  );
});

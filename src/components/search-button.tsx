"use client";

import * as React from "react";
import { Search } from "lucide-react";
import { cn } from "@/lib/utils";

export const SearchButton = React.memo(function SearchButton() {
  return (
    <button
      aria-label="搜索"
      className={cn(
        "flex items-center gap-2 px-3 py-2 rounded-lg",
        "bg-secondary/50 hover:bg-secondary",
        "text-sm text-muted-foreground",
        "transition-colors focus:outline-none focus:ring-2 focus:ring-primary"
      )}
    >
      <Search className="h-4 w-4" />
      <span className="hidden sm:inline">搜索</span>
      <kbd className="hidden sm:inline-flex h-5 select-none items-center gap-1 rounded border bg-muted px-1.5 font-mono text-[10px] font-medium opacity-60">
        <span className="text-xs">⌘</span>K
      </kbd>
    </button>
  );
});

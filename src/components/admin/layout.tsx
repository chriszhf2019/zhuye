import * as React from "react";
import { cn } from "@/lib/utils";

export function LayoutGrid({ children }: { children: React.ReactNode }) {
  return (
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
      {children}
    </div>
  );
}

export function LayoutSidebar({ children }: { children: React.ReactNode }) {
  return (
    <div className="w-64 bg-zinc-950 border-r border-zinc-800 flex flex-col">
      {children}
    </div>
  );
}

export function LayoutSidebarTrigger({ 
  children, 
  active = false, 
  className = "",
  onClick
}: { 
  children: React.ReactNode;
  active?: boolean;
  className?: string;
  onClick?: () => void;
}) {
  return (
    <button
      onClick={onClick}
      className={cn(
        "w-full flex items-center gap-3 px-4 py-3 text-left transition-colors",
        active ? "bg-zinc-800 text-white" : "text-zinc-400 hover:text-zinc-200",
        className
      )}
    >
      {children}
    </button>
  );
}

export function LayoutSidebarItem({ 
  children, 
  active = false, 
  className = "",
  onClick
}: { 
  children: React.ReactNode;
  active?: boolean;
  className?: string;
  onClick?: () => void;
}) {
  return (
    <LayoutSidebarTrigger active={active} className={className} onClick={onClick}>
      {children}
    </LayoutSidebarTrigger>
  );
}

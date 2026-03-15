import * as React from "react";
import { motion } from "framer-motion";
import { 
  LayoutGrid, 
  LayoutSidebarItem,
  LayoutSidebarTrigger
} from "@/components/admin/layout";
import { 
  DashboardOverview
} from "@/components/admin/dashboard-overview";
import { 
  Tag as TagIcon,
  Shield,
  TrendingUp,
  BookOpen,
  BarChart3
} from "lucide-react";
import { cn } from "@/lib/utils";

export function LayoutSidebar({ activeTab, setActiveTab }: { activeTab: "overview" | "content" | "leaderboards" | "articles" | "stats" | "tags" | "ip-logs", setActiveTab: (tab: "overview" | "content" | "leaderboards" | "articles" | "stats" | "tags" | "ip-logs") => void }) {
  const tabs: { id: "overview" | "content" | "leaderboards" | "articles" | "stats" | "tags" | "ip-logs"; label: string; icon: any }[] = [
    { id: "overview", label: "概览", icon: LayoutGrid },
    { id: "content", label: "内容", icon: LayoutGrid },
    { id: "leaderboards", label: "排行榜", icon: TrendingUp },
    { id: "articles", label: "文章", icon: BookOpen },
    { id: "stats", label: "统计", icon: BarChart3 },
    { id: "tags", label: "标签", icon: TagIcon },
    { id: "ip-logs", label: "IP 日志", icon: Shield },
  ];

  return (
    <div className="w-64 bg-zinc-900 border-r border-zinc-800 flex flex-col">
      <div className="p-6 space-y-2">
        {tabs.map((tab) => (
          <LayoutSidebarItem
            key={tab.id}
            active={activeTab === tab.id}
            onClick={() => setActiveTab(tab.id)}
          >
            <tab.icon className="h-5 w-5" />
            <span className="ml-2">{tab.label}</span>
          </LayoutSidebarItem>
        ))}
      </div>

      <div className="mt-6 border-t border-zinc-800 p-6">
        <div className="flex items-center gap-2 mb-4">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-lg bg-primary flex items-center justify-center">
              <span className="text-primary-foreground font-bold text-lg">V</span>
            </div>
            <div>
              <h2 className="text-xl font-bold text-zinc-100">VeloLabs Admin</h2>
              <p className="text-sm text-zinc-400">实验室管理后台</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

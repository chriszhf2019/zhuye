"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";
import { Eye, ThumbsUp, TrendingUp } from "lucide-react";

type ProjectType = "web" | "mobile";

const leaderboardData = [
  { rank: 1, name: "代码片段管理器", views: 45678, useful: 1205, cheers: 88, type: "web" as ProjectType },
  { rank: 2, name: "API 测试工具", views: 38921, useful: 2341, cheers: 156, type: "web" as ProjectType },
  { rank: 3, name: "JSON 格式化工具", views: 345678, useful: 2103, cheers: 142, type: "web" as ProjectType },
  { rank: 4, name: "任务清单小程序", views: 234567, useful: 5678, cheers: 423, type: "mobile" as ProjectType },
  { rank: 5, name: "记账助手", views: 198456, useful: 3456, cheers: 234, type: "mobile" as ProjectType },
];

export function LeaderboardCard() {
  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      className="bg-zinc-900 border border-zinc-800 rounded-xl p-6"
    >
      <div className="flex items-center justify-between mb-6">
        <h3 className="text-lg font-semibold text-zinc-100">排行榜</h3>
        <button className="text-sm text-zinc-400 hover:text-zinc-300 transition-colors">
          查看全部
        </button>
      </div>

      <div className="space-y-4">
        {leaderboardData.map((item, index) => (
          <LeaderboardItem
            key={item.name}
            rank={item.rank}
            name={item.name}
            views={item.views}
            useful={item.useful}
            cheers={item.cheers}
            type={item.type}
          />
        ))}
      </div>
    </motion.div>
  );
}

function LeaderboardItem({ rank, name, views, useful, cheers, type }: { rank: number; name: string; views: number; useful: number; cheers: number; type: "web" | "mobile" }) {
  return (
    <motion.div
      initial={{ opacity: 0, x: -20 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ duration: 0.3, delay: rank * 0.05 }}
      className="flex items-center gap-4 p-3 bg-zinc-800 rounded-lg hover:bg-zinc-700 transition-colors"
    >
      <div className={cn(
        "w-8 h-8 rounded-full flex items-center justify-center font-bold text-sm",
        rank === 1 ? "bg-yellow-500 text-white" :
        rank === 2 ? "bg-gray-400 text-white" :
        rank === 3 ? "bg-orange-600 text-white" :
        "bg-zinc-600 text-zinc-300"
      )}>
        {rank}
      </div>
      
      <div className="flex-1">
        <div className="flex items-center gap-2">
          <span className="font-medium text-zinc-100">{name}</span>
          <span className={cn(
            "text-xs px-2 py-0.5 rounded-full",
            type === "web" ? "bg-blue-500/10 text-blue-500" : "bg-green-500/10 text-green-500"
          )}>
            {type === "web" ? "Web" : "Mobile"}
          </span>
        </div>
      </div>

      <div className="flex items-center gap-4 text-sm text-zinc-400">
        <div className="flex items-center gap-1">
          <Eye className="h-4 w-4" />
          <span>{formatNumber(views)}</span>
        </div>
        <div className="flex items-center gap-1">
          <ThumbsUp className="h-4 w-4" />
          <span>{formatNumber(useful)}</span>
        </div>
        <div className="flex items-center gap-1">
          <TrendingUp className="h-4 w-4" />
          <span>{formatNumber(cheers)}</span>
        </div>
      </div>
    </motion.div>
  );
}

function formatNumber(num: number): string {
  if (num >= 1000) {
    return `${(num / 1000).toFixed(1)}k`;
  }
  return num.toString();
}

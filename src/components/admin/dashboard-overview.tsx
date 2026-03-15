"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { 
  Eye, 
  ThumbsUp, 
  TrendingUp, 
  BookOpen, 
  Users, 
  BarChart3, 
  Plus,
  LayoutGrid as LayoutGridIcon
} from "lucide-react";
import { cn } from "@/lib/utils";

export function DashboardOverview() {
  const stats = {
    totalViews: 245678,
    totalUseful: 12345,
    totalCheers: 5678,
    totalProjects: 12,
    totalArticles: 48,
    activeUsers: 342,
    weeklyGrowth: 12.5,
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="space-y-6"
    >
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatsCard
          title="总访问量"
          value={formatNumber(stats.totalViews)}
          change="+15.2%"
          icon={Eye}
          color="bg-blue-500"
        />
        <StatsCard
          title="总有用数"
          value={formatNumber(stats.totalUseful)}
          change="+8.7%"
          icon={ThumbsUp}
          color="bg-green-500"
        />
        <StatsCard
          title="总加油数"
          value={formatNumber(stats.totalCheers)}
          change="+5.3%"
          icon={TrendingUp}
          color="bg-yellow-500"
        />
        <StatsCard
          title="项目总数"
          value={stats.totalProjects.toString()}
          change="+3"
          icon={LayoutGridIcon}
          color="bg-purple-500"
        />
        <StatsCard
          title="文章总数"
          value={stats.totalArticles.toString()}
          change="+6"
          icon={BookOpen}
          color="bg-pink-500"
        />
        <StatsCard
          title="活跃用户"
          value={stats.activeUsers.toString()}
          change="+2.4%"
          icon={Users}
          color="bg-cyan-500"
        />
        <StatsCard
          title="周增长率"
          value={`${stats.weeklyGrowth}%`}
          change="+1.2%"
          icon={BarChart3}
          color="bg-indigo-500"
        />
      </div>

      <div className="mt-8 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.1 }}
          className="col-span-1 md:col-span-2 lg:col-span-3 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <h3 className="text-lg font-semibold mb-4 text-zinc-100">快速操作</h3>
          <div className="grid grid-cols-2 gap-4">
            <button className="p-4 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors flex items-center justify-center">
              <Plus className="h-5 w-5 mr-2" />
              新建项目
            </button>
            <button className="p-4 bg-green-600 hover:bg-green-700 text-white rounded-lg transition-colors flex items-center justify-center">
              <Plus className="h-5 w-5 mr-2" />
              新建文章
            </button>
          </div>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.2 }}
          className="col-span-1 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <h3 className="text-lg font-semibold mb-4 text-zinc-100">访问趋势</h3>
          <div className="h-48 flex items-center justify-center">
            <div className="text-4xl font-bold text-blue-500">+15.2%</div>
            <p className="text-sm text-zinc-400">本周增长</p>
          </div>
        </motion.div>
      </div>
    </motion.div>
  );
}

function StatsCard({ title, value, change, icon: Icon, color }: { title: string; value: string; change: string; icon: any; color: string }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="bg-zinc-900 border border-zinc-800 rounded-xl p-6 hover:border-zinc-700 transition-colors"
    >
      <div className="flex items-start justify-between mb-4">
        <div className={cn("p-2 rounded-lg", color)}>
          <Icon className="h-5 w-5 text-white" />
        </div>
        <span className="text-sm text-green-500">{change}</span>
      </div>
      <h3 className="text-sm text-zinc-400 mb-1">{title}</h3>
      <p className="text-2xl font-bold text-zinc-100">{value}</p>
    </motion.div>
  );
}

function formatNumber(num: number): string {
  if (num >= 1000) {
    return `${(num / 1000).toFixed(1)}k`;
  }
  return num.toString();
}

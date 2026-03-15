"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { 
  TrendingUp, 
  BarChart3, 
  Edit, 
  Save, 
  Download, 
  AlertTriangle,
  RefreshCw
} from "lucide-react";
import { cn } from "@/lib/utils";

interface ProjectStats {
  id: string;
  name: string;
  type: "web" | "mobile" | "article";
  initialViews: number;
  initialUseful: number;
  initialCheers: number;
  currentViews: number;
  currentUseful: number;
  currentCheers: number;
}

const projects: ProjectStats[] = [
  {
    id: "1",
    name: "代码片段管理器",
    type: "web",
    initialViews: 1000,
    initialUseful: 50,
    initialCheers: 10,
    currentViews: 45678,
    currentUseful: 1205,
    currentCheers: 88,
  },
  {
    id: "2",
    name: "API 测试工具",
    type: "web",
    initialViews: 800,
    initialUseful: 100,
    initialCheers: 15,
    currentViews: 38921,
    currentUseful: 2341,
    currentCheers: 156,
  },
  {
    id: "3",
    name: "JSON 格式化工具",
    type: "web",
    initialViews: 1500,
    initialUseful: 80,
    initialCheers: 20,
    currentViews: 345678,
    currentUseful: 2103,
    currentCheers: 142,
  },
  {
    id: "4",
    name: "任务清单小程序",
    type: "mobile",
    initialViews: 2000,
    initialUseful: 120,
    initialCheers: 25,
    currentViews: 234567,
    currentUseful: 5678,
    currentCheers: 423,
  },
];

export function StatsManagement() {
  const [selectedProject, setSelectedProject] = React.useState<ProjectStats | null>(null);
  const [showAdjustModal, setShowAdjustModal] = React.useState(false);
  const [adjustment, setAdjustment] = React.useState({
    views: 0,
    useful: 0,
    cheers: 0,
  });

  const handleAdjustment = () => {
    if (selectedProject) {
      console.log("调整数据:", selectedProject.id, adjustment);
      setShowAdjustModal(false);
      setAdjustment({ views: 0, useful: 0, cheers: 0 });
    }
  };

  const handleExport = () => {
    const csvContent = [
      ["项目名称", "类型", "当前访问量", "初始访问量", "当前有用数", "初始有用数", "当前加油数", "初始加油数", "调整值"],
      ...projects.map((project) => [
        [
          project.name,
          project.type,
          project.currentViews.toString(),
          project.initialViews.toString(),
          project.currentUseful.toString(),
          project.initialUseful.toString(),
          project.currentCheers.toString(),
          project.initialCheers.toString(),
          "0",
          "0",
          "0",
        ],
      ]),
    ];

    const csvString = csvContent.map((row) => row.join(",")).join("\n");
    const blob = new Blob([csvString], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "velolabs-stats.csv";
    a.click();
    URL.revokeObjectURL(url);
  };

  const calculateGrowth = (current: number, initial: number) => {
    const growth = ((current - initial) / initial) * 100;
    return growth > 0 ? `+${growth.toFixed(1)}%` : `${growth.toFixed(1)}%`;
  };

  const getGrowthValue = (current: number, initial: number) => {
    return ((current - initial) / initial) * 100;
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="space-y-6"
    >
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold text-zinc-100">数据统计与调整</h2>
        <button
          onClick={handleExport}
          className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
        >
          <Download className="h-5 w-5 mr-2" />
          导出 CSV
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.1 }}
          className="col-span-1 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <h3 className="text-lg font-semibold mb-4 text-zinc-100">项目列表</h3>
          <div className="space-y-4">
            {projects.map((project) => (
              <div
                key={project.id}
                onClick={() => setSelectedProject(project)}
                className={cn(
                  "p-4 bg-zinc-800 border border-zinc-700 rounded-lg cursor-pointer transition-all",
                  selectedProject?.id === project.id ? "border-blue-500" : ""
                )}
              >
                <div className="flex items-center justify-between">
                  <div>
                    <h4 className="text-base font-semibold text-zinc-100">{project.name}</h4>
                    <div className="flex items-center gap-2 text-sm text-zinc-400">
                      <span className={cn("px-2 py-1 rounded-full text-xs", project.type === "web" ? "bg-blue-500" : "bg-green-500")}>
                        {project.type}
                      </span>
                      <span className="text-xs text-zinc-500">
                        {new Date().toLocaleDateString("zh-CN")}
                      </span>
                    </div>
                  </div>
                  <button
                    onClick={(e) => {
                      e.stopPropagation();
                      setSelectedProject(project);
                      setShowAdjustModal(true);
                    }}
                    className="p-2 bg-zinc-700 hover:bg-zinc-600 text-white rounded-lg transition-colors"
                  >
                    <Edit className="h-4 w-4" />
                  </button>
                </div>

                <div className="grid grid-cols-2 gap-4 mt-4 pt-4 border-t border-zinc-700">
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">当前</p>
                    <p className="text-2xl font-bold text-zinc-100">{project.currentViews.toLocaleString()}</p>
                  </div>
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">初始</p>
                    <p className="text-2xl font-bold text-zinc-100">{project.initialViews.toLocaleString()}</p>
                  </div>
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">增长</p>
                    <p className={cn("text-2xl font-bold", getGrowthValue(project.currentViews, project.initialViews) > 0 ? "text-green-500" : "text-red-500")}>
                      {calculateGrowth(project.currentViews, project.initialViews)}
                    </p>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4 mt-4 pt-4 border-t border-zinc-700">
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">当前</p>
                    <p className="text-2xl font-bold text-zinc-100">{project.currentUseful.toLocaleString()}</p>
                  </div>
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">初始</p>
                    <p className="text-2xl font-bold text-zinc-100">{project.initialUseful.toLocaleString()}</p>
                  </div>
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">增长</p>
                    <p className={cn("text-2xl font-bold", getGrowthValue(project.currentUseful, project.initialUseful) > 0 ? "text-green-500" : "text-red-500")}>
                      {calculateGrowth(project.currentUseful, project.initialUseful)}
                    </p>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4 mt-4 pt-4 border-t border-zinc-700">
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">当前</p>
                    <p className="text-2xl font-bold text-zinc-100">{project.currentCheers.toLocaleString()}</p>
                  </div>
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">初始</p>
                    <p className="text-2xl font-bold text-zinc-100">{project.initialCheers.toLocaleString()}</p>
                  </div>
                  <div className="text-center">
                    <p className="text-xs text-zinc-400 mb-1">增长</p>
                    <p className={cn("text-2xl font-bold", getGrowthValue(project.currentCheers, project.initialCheers) > 0 ? "text-green-500" : "text-red-500")}>
                      {calculateGrowth(project.currentCheers, project.initialCheers)}
                    </p>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.2 }}
          className="col-span-1 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <h3 className="text-lg font-semibold mb-4 text-zinc-100">全局统计</h3>
          <div className="grid grid-cols-2 gap-4">
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">总项目数</p>
              <p className="text-3xl font-bold text-zinc-100">{projects.length}</p>
            </div>
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">总访问量</p>
              <p className="text-3xl font-bold text-zinc-100">
                {projects.reduce((sum, project) => sum + project.currentViews, 0).toLocaleString()}
              </p>
            </div>
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">总有用数</p>
              <p className="text-3xl font-bold text-zinc-100">
                {projects.reduce((sum, project) => sum + project.currentUseful, 0).toLocaleString()}
              </p>
            </div>
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">总加油数</p>
              <p className="text-3xl font-bold text-zinc-100">
                {projects.reduce((sum, project) => sum + project.currentCheers, 0).toLocaleString()}
              </p>
            </div>
          </div>

          <div className="mt-6 p-4 bg-yellow-500/10 border border-yellow-500/20 rounded-lg">
            <div className="flex items-center gap-2">
              <AlertTriangle className="h-5 w-5 text-yellow-900" />
              <p className="text-sm text-yellow-900">
                <strong>注意：</strong>数据调整会影响前台显示，请谨慎操作
              </p>
            </div>
          </div>
        </motion.div>
      </div>

      {selectedProject && showAdjustModal && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 max-w-2xl w-full"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl font-bold mb-6 text-zinc-100">调整数据</h3>
            <p className="text-sm text-zinc-400 mb-4">
              调整 <strong className="text-zinc-100">{selectedProject.name}</strong> 的初始数据
            </p>

            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">访问量调整</label>
                <input
                  type="number"
                  value={adjustment.views}
                  onChange={(e) => setAdjustment({ ...adjustment, views: parseInt(e.target.value) || 0 })}
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                  placeholder="输入调整值（正数增加，负数减少）"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">有用数调整</label>
                <input
                  type="number"
                  value={adjustment.useful}
                  onChange={(e) => setAdjustment({ ...adjustment, useful: parseInt(e.target.value) || 0 })}
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                  placeholder="输入调整值（正数增加，负数减少）"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">加油数调整</label>
                <input
                  type="number"
                  value={adjustment.cheers}
                  onChange={(e) => setAdjustment({ ...adjustment, cheers: parseInt(e.target.value) || 0 })}
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                  placeholder="输入调整值（正数增加，负数减少）"
                />
              </div>
            </div>

            <div className="flex gap-3 mt-6">
              <button
                onClick={handleAdjustment}
                className="flex-1 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
              >
                <Save className="h-5 w-5 mr-2" />
                保存调整
              </button>
              <button
                onClick={() => {
                  setShowAdjustModal(false);
                  setAdjustment({ views: 0, useful: 0, cheers: 0 });
                }}
                className="flex-1 px-4 py-2 bg-zinc-700 hover:bg-zinc-600 text-white rounded-lg transition-colors"
              >
                取消
              </button>
            </div>
          </motion.div>
        </div>
      )}
    </motion.div>
  );
}

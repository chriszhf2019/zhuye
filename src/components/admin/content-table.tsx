"use client";

import * as React from "react";
import { motion, AnimatePresence } from "framer-motion";
import { cn } from "@/lib/utils";

interface Project {
  id: string;
  name: string;
  type: "web" | "mobile" | "article";
  status: "draft" | "published" | "beta" | "hidden";
  views: number;
  useful: number;
  cheers: number;
  featured: boolean;
  tags: string[];
  createdAt: string;
  updatedAt: string;
}

const projects: Project[] = [
  {
    id: "1",
    name: "代码片段管理器",
    type: "web",
    status: "published",
    views: 45678,
    useful: 1205,
    cheers: 88,
    featured: true,
    tags: ["React", "TypeScript", "工具"],
    createdAt: "2024-01-15",
    updatedAt: "2024-03-10",
  },
  {
    id: "2",
    name: "API 测试工具",
    type: "web",
    status: "beta",
    views: 38921,
    useful: 2341,
    cheers: 156,
    featured: false,
    tags: ["API", "测试", "开发"],
    createdAt: "2024-01-20",
    updatedAt: "2024-03-12",
  },
  {
    id: "3",
    name: "任务清单小程序",
    type: "mobile",
    status: "published",
    views: 234567,
    useful: 5678,
    cheers: 423,
    featured: true,
    tags: ["小程序", "任务", "效率"],
    createdAt: "2024-02-01",
    updatedAt: "2024-03-15",
  },
];

const getStatusColor = (status: Project["status"]) => {
  switch (status) {
    case "published":
      return "bg-green-500";
    case "beta":
      return "bg-yellow-500";
    case "draft":
      return "bg-zinc-600";
    case "hidden":
      return "bg-gray-600";
    default:
      return "bg-blue-500";
  }
};

const getStatusText = (status: Project["status"]) => {
  switch (status) {
    case "published":
      return "已上线";
    case "beta":
      return "测试中";
    case "draft":
      return "开发中";
    case "hidden":
      return "已隐藏";
    default:
      return "未知";
  }
};

export function ContentTable() {
  const [searchQuery, setSearchQuery] = React.useState("");
  const [selectedProject, setSelectedProject] = React.useState<Project | null>(null);

  const filteredProjects = projects.filter(
    (project) =>
      project.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      project.tags.some((tag) =>
        tag.toLowerCase().includes(searchQuery.toLowerCase())
      )
  );

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="space-y-6"
    >
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold text-zinc-100">内容管理</h2>
        <div className="flex items-center gap-4">
          <input
            type="text"
            placeholder="搜索项目..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="px-4 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white placeholder-zinc-500 focus:outline-none focus:ring-2 focus:ring-blue-500 w-64"
          />
          <button className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors">
            新建项目
          </button>
        </div>
      </div>

      <div className="bg-zinc-900 border border-zinc-800 rounded-xl overflow-hidden">
        <table className="w-full">
          <thead className="bg-zinc-800">
            <tr>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">项目</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">类型</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">状态</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">访问量</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">有用</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">加油</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">精选</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">更新</th>
              <th className="px-6 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">操作</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-zinc-800">
            {filteredProjects.map((project, index) => (
              <tr
                key={project.id}
                onClick={() => setSelectedProject(project)}
                className="hover:bg-zinc-800 transition-colors cursor-pointer"
              >
                <td className="px-6 py-4 whitespace-nowrap">
                  <div className="flex items-center gap-2">
                    <span className="font-medium text-zinc-100">{project.name}</span>
                    {project.featured && (
                      <span className="px-2 py-0.5 bg-yellow-500 text-xs text-white rounded-full">精选</span>
                    )}
                  </div>
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <span className={cn(
                    "px-2 py-1 rounded-full text-xs font-medium",
                    project.type === "web" ? "bg-blue-500" : project.type === "mobile" ? "bg-green-500" : "bg-purple-500"
                  )}>
                    {project.type}
                  </span>
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <span className={cn(
                    "px-2 py-1 rounded-full text-xs font-medium",
                    getStatusColor(project.status)
                  )}>
                    {getStatusText(project.status)}
                  </span>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-zinc-400">
                  {formatNumber(project.views)}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-zinc-400">
                  {formatNumber(project.useful)}
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-zinc-400">
                  {formatNumber(project.cheers)}
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <button
                    onClick={(e) => e.stopPropagation()}
                    className={cn(
                      "w-6 h-6 rounded-full flex items-center justify-center transition-colors",
                      project.featured ? "bg-yellow-500 hover:bg-yellow-600" : "bg-zinc-700 hover:bg-zinc-600"
                    )}
                  >
                    {project.featured ? "★" : "☆"}
                  </button>
                </td>
                <td className="px-6 py-4 whitespace-nowrap text-sm text-zinc-400">
                  {project.updatedAt}
                </td>
                <td className="px-6 py-4 whitespace-nowrap">
                  <button className="px-3 py-1 bg-blue-600 hover:bg-blue-700 text-white rounded transition-colors text-sm">
                    编辑
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {selectedProject && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 max-w-2xl w-full"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl font-bold mb-6 text-zinc-100">编辑项目</h3>
            
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">项目名称</label>
                <input
                  type="text"
                  defaultValue={selectedProject.name}
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">类型</label>
                <select className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500">
                  <option value="web">Web 应用</option>
                  <option value="mobile">小程序</option>
                  <option value="article">文章</option>
                </select>
              </div>

              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">状态</label>
                <select className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500">
                  <option value="draft">开发中</option>
                  <option value="beta">测试中</option>
                  <option value="published">已上线</option>
                  <option value="hidden">已隐藏</option>
                </select>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-zinc-400 mb-2">有用数</label>
                  <input
                    type="number"
                    defaultValue={selectedProject.useful}
                    className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-zinc-400 mb-2">加油数</label>
                  <input
                    type="number"
                    defaultValue={selectedProject.cheers}
                    className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                </div>
              </div>

              <div>
                <label className="flex items-center gap-2 mb-2">
                  <input
                    type="checkbox"
                    defaultChecked={selectedProject.featured}
                    className="w-5 h-5 rounded border-zinc-700 text-zinc-400 focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                  <span className="text-sm font-medium text-zinc-400">设为精选</span>
                </label>
              </div>

              <div className="flex gap-3">
                <button className="flex-1 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors">
                  保存更新
                </button>
                <button
                  onClick={() => setSelectedProject(null)}
                  className="flex-1 px-4 py-2 bg-zinc-700 hover:bg-zinc-600 text-white rounded-lg transition-colors"
                >
                  取消
                </button>
              </div>
            </div>
          </motion.div>
        </div>
      )}
    </motion.div>
  );
}

function formatNumber(num: number): string {
  if (num >= 1000) {
    return `${(num / 1000).toFixed(1)}k`;
  }
  return num.toString();
}

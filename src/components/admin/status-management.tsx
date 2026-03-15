"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";

interface StatusOption {
  value: "draft" | "published" | "beta" | "hidden";
  label: string;
  color: string;
  count: number;
}

const statusOptions: StatusOption[] = [
  { value: "draft", label: "草稿", color: "bg-zinc-600", count: 3 },
  { value: "beta", label: "测试中", color: "bg-yellow-500", count: 2 },
  { value: "published", label: "已上线", color: "bg-green-500", count: 12 },
  { value: "hidden", label: "已隐藏", color: "bg-gray-600", count: 1 },
];

export function StatusManagement() {
  const [selectedStatus, setSelectedStatus] = React.useState<StatusOption["value"] | null>(null);
  const [bulkAction, setBulkAction] = React.useState<"none" | "publish" | "hide" | "delete">("none");

  const handleBulkAction = (action: "publish" | "hide" | "delete") => {
    setBulkAction(action);
    console.log(`批量${action}操作`);
  };

  const handleStatusChange = (status: StatusOption["value"]) => {
    setSelectedStatus(status);
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="space-y-6"
    >
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold text-zinc-100">状态管理</h2>
        <div className="flex gap-2">
          <select
            value={bulkAction}
            onChange={(e) => setBulkAction(e.target.value as typeof bulkAction)}
            className="px-4 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
          >
            <option value="none">选择操作</option>
            <option value="publish">批量发布</option>
            <option value="hide">批量隐藏</option>
            <option value="delete">批量删除</option>
          </select>
          {bulkAction !== "none" && (
            <button
              onClick={() => handleBulkAction(bulkAction)}
              className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
            >
              确认操作
            </button>
          )}
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {statusOptions.map((option) => (
          <motion.div
            key={option.value}
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            whileHover={{ scale: 1.05 }}
            className={cn(
              "bg-zinc-900 border border-zinc-800 rounded-xl p-6 cursor-pointer transition-all",
              selectedStatus === option.value ? "border-blue-500" : ""
            )}
            onClick={() => handleStatusChange(option.value)}
          >
            <div className="flex items-center justify-between mb-4">
              <div className="flex items-center gap-4">
                <div className={cn("w-12 h-12 rounded-xl flex items-center justify-center", option.color)}>
                  <span className="text-2xl font-bold text-white">{option.count}</span>
                </div>
                <div>
                  <h3 className="text-lg font-semibold text-zinc-100">{option.label}</h3>
                  <p className="text-sm text-zinc-400">
                    点击查看该状态的所有项目
                  </p>
                </div>
              </div>
            </div>

            {selectedStatus === option.value && (
              <div className="pt-4 border-t border-zinc-700">
                <div className="flex gap-3">
                  <button className="flex-1 px-4 py-2 bg-zinc-800 hover:bg-zinc-700 text-white rounded-lg transition-colors">
                    取消选择
                  </button>
                  <button
                    onClick={() => {
                      if (bulkAction === "publish") {
                        handleBulkAction("publish");
                      } else if (bulkAction === "hide") {
                        handleBulkAction("hide");
                      } else if (bulkAction === "delete") {
                        handleBulkAction("delete");
                      }
                    }}
                    className="flex-1 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
                  >
                    确认{bulkAction === "publish" ? "发布" : bulkAction === "hide" ? "隐藏" : "删除"}
                  </button>
                </div>
              </div>
            )}
          </motion.div>
        ))}
      </div>

      <div className="mt-8 bg-zinc-900 border border-zinc-800 rounded-xl p-6">
        <h3 className="text-lg font-semibold mb-4 text-zinc-100">状态变更历史</h3>
        <div className="space-y-3">
          <div className="flex items-center justify-between p-3 bg-zinc-800 rounded-lg">
            <div>
              <p className="text-sm text-zinc-400">2024-03-15 14:32</p>
              <p className="text-sm text-zinc-300">代码片段管理器: 草稿 → 已上线</p>
            </div>
            <span className="px-3 py-1 bg-green-500 rounded-full text-xs text-white">成功</span>
          </div>
          <div className="flex items-center justify-between p-3 bg-zinc-800 rounded-lg">
            <div>
              <p className="text-sm text-zinc-400">2024-03-15 10:15</p>
              <p className="text-sm text-zinc-300">API 测试工具: 测试中 → 草稿</p>
            </div>
            <span className="px-3 py-1 bg-yellow-500 rounded-full text-xs text-white">进行中</span>
          </div>
          <div className="flex items-center justify-between p-3 bg-zinc-800 rounded-lg">
            <div>
              <p className="text-sm text-zinc-400">2024-03-14 16:45</p>
              <p className="text-sm text-zinc-300">任务清单小程序: 草稿 → 已上线</p>
            </div>
            <span className="px-3 py-1 bg-green-500 rounded-full text-xs text-white">成功</span>
          </div>
        </div>
      </div>
    </motion.div>
  );
}

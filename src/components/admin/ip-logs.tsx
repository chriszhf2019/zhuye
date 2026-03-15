"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { 
  Shield, 
  AlertTriangle, 
  Globe, 
  Calendar,
  Search,
  Filter,
  Ban,
  CheckCircle,
  XCircle,
  RefreshCw,
  Download,
  Trash2
} from "lucide-react";
import { cn } from "@/lib/utils";

interface IPLog {
  id: string;
  ipAddress: string;
  actionCount: number;
  suspicious: boolean;
  blocked: boolean;
  country: string;
  city: string;
  createdAt: string;
  lastActivity: string;
}

const ipLogs: IPLog[] = [
  {
    id: "1",
    ipAddress: "192.168.1.100",
    actionCount: 45,
    suspicious: true,
    blocked: false,
    country: "CN",
    city: "Beijing",
    createdAt: "2024-03-15T10:30:00",
    lastActivity: "2 分钟前",
  },
  {
    id: "2",
    ipAddress: "203.0.113.42",
    actionCount: 12,
    suspicious: false,
    blocked: false,
    country: "CN",
    city: "Beijing",
    createdAt: "2024-03-15T10:25:00",
    lastActivity: "5 分钟前",
  },
  {
    id: "3",
    ipAddress: "45.33.32.156",
    actionCount: 89,
    suspicious: true,
    blocked: false,
    country: "US",
    city: "New York",
    createdAt: "2024-03-15T10:20:00",
    lastActivity: "1 分钟前",
  },
  {
    id: "4",
    ipAddress: "182.254.128.90",
    actionCount: 234,
    suspicious: false,
    blocked: false,
    country: "CN",
    city: "Shanghai",
    createdAt: "2024-03-15T10:15:00",
    lastActivity: "30 分钟前",
  },
];

const suspiciousPatterns = [
  {
    name: "高频访问",
    description: "同一 IP 在 1 分钟内超过 50 次访问",
    threshold: 50,
    timeWindow: "1 分钟",
  },
  {
    name: "异常增长",
    description: "单日增长超过 500%",
    threshold: 500,
    timeWindow: "1 天",
  },
  {
    name: "重复模式",
    description: "相同操作间隔小于 1 秒",
    threshold: 1,
    timeWindow: "1 秒",
  },
];

export function IPLogs() {
  const [searchQuery, setSearchQuery] = React.useState("");
  const [selectedLog, setSelectedLog] = React.useState<IPLog | null>(null);
  const [showBlockModal, setShowBlockModal] = React.useState(false);
  const [autoClean, setAutoClean] = React.useState(false);

  const filteredLogs = ipLogs.filter(
    (log) =>
      log.ipAddress.toLowerCase().includes(searchQuery.toLowerCase()) ||
      log.city.toLowerCase().includes(searchQuery.toLowerCase()) ||
      log.country.toLowerCase().includes(searchQuery.toLowerCase())
  );

  const suspiciousLogs = ipLogs.filter((log) => log.suspicious);
  const blockedLogs = ipLogs.filter((log) => log.blocked);

  const handleBlock = (logId: string) => {
    console.log("封禁 IP:", logId);
    setShowBlockModal(false);
  };

  const handleUnblock = (logId: string) => {
    console.log("解封 IP:", logId);
  };

  const handleAutoClean = () => {
    if (autoClean) {
      console.log("自动清理可疑数据");
    }
  };

  const getIPColor = (ip: string) => {
    if (ip.startsWith("192.168.")) {
      return "text-blue-500";
    } else if (ip.startsWith("10.")) {
      return "text-green-500";
    } else if (ip.startsWith("172.")) {
      return "text-yellow-500";
    }
    return "text-red-500";
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="space-y-6"
    >
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold text-zinc-100">反作弊和 IP 日志系统</h2>
        <div className="flex gap-2">
          <button
            onClick={handleAutoClean}
            className={cn(
              "px-4 py-2 bg-yellow-600 hover:bg-yellow-700 text-white rounded-lg transition-colors",
              autoClean && "ring-2 ring-yellow-500"
            )}
          >
            <RefreshCw className="h-5 w-5 mr-2" />
            {autoClean ? "停止清理" : "自动清理"}
          </button>
          <button className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors">
            <Download className="h-5 w-5 mr-2" />
            导出日志
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.1 }}
          className="col-span-1 md:col-span-2 lg:col-span-3 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <h3 className="text-lg font-semibold mb-4 text-zinc-100">统计概览</h3>
          <div className="grid grid-cols-2 gap-4">
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">总 IP 记录</p>
              <p className="text-3xl font-bold text-zinc-100">{ipLogs.length}</p>
            </div>
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">可疑 IP</p>
              <p className="text-3xl font-bold text-red-500">{suspiciousLogs.length}</p>
            </div>
            <div className="bg-zinc-800 rounded-lg p-4">
              <p className="text-xs text-zinc-400 mb-2">已封禁</p>
              <p className="text-3xl font-bold text-zinc-100">{blockedLogs.length}</p>
            </div>
          </div>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.2 }}
          className="col-span-1 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <h3 className="text-lg font-semibold mb-4 text-zinc-100">可疑模式检测</h3>
          <div className="space-y-3">
            {suspiciousPatterns.map((pattern, index) => (
              <div
                key={pattern.name}
                className="flex items-center justify-between p-3 bg-zinc-800 rounded-lg"
              >
                <div className="flex items-center gap-3">
                  <AlertTriangle className="h-5 w-5 text-yellow-500" />
                  <div>
                    <p className="text-sm font-medium text-zinc-100">{pattern.name}</p>
                    <p className="text-xs text-zinc-400">{pattern.description}</p>
                  </div>
                </div>
                <div className="flex items-center gap-2">
                  <input
                    type="checkbox"
                    defaultChecked={false}
                    className="w-5 h-5 rounded border-zinc-700 text-zinc-400"
                  />
                  <div className="flex items-center gap-2">
                    <span className="text-sm text-zinc-400">阈值</span>
                    <input
                      type="number"
                      defaultValue={pattern.threshold}
                      className="w-24 px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                    />
                  </div>
                </div>
              </div>
            ))}
          </div>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.3 }}
          className="col-span-1 md:col-span-2 lg:col-span-1 bg-zinc-900 border border-zinc-800 rounded-xl p-6"
        >
          <div className="flex items-center justify-between mb-6">
            <h3 className="text-lg font-semibold mb-4 text-zinc-100">日志列表</h3>
            <div className="flex gap-2">
              <input
                type="text"
                placeholder="搜索 IP 地址..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                className="flex-1 px-4 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
              />
              <select className="px-4 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500">
                <option value="all">全部</option>
                <option value="suspicious">可疑</option>
                <option value="blocked">已封禁</option>
              </select>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-zinc-800">
                <tr>
                  <th className="px-4 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">IP 地址</th>
                  <th className="px-4 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">国家/地区</th>
                  <th className="px-4 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">操作数</th>
                  <th className="px-4 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">状态</th>
                  <th className="px-4 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">最后活动</th>
                  <th className="px-4 py-3 text-left text-xs font-medium text-zinc-400 uppercase tracking-wider">操作</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-zinc-800">
                {filteredLogs.map((log) => (
                  <tr
                    key={log.id}
                    onClick={() => setSelectedLog(log)}
                    className={cn(
                      "hover:bg-zinc-800 transition-colors cursor-pointer",
                      log.suspicious ? "bg-red-900/20" : log.blocked ? "bg-gray-900/20" : ""
                    )}
                  >
                    <td className="px-4 py-3 whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <Globe className="h-4 w-4" />
                        <span className={cn("font-mono text-sm", getIPColor(log.ipAddress))}>
                          {log.ipAddress}
                        </span>
                      </div>
                    </td>
                    <td className="px-4 py-3 whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <span className="text-sm text-zinc-400">{log.country}</span>
                        <span className="text-xs text-zinc-500">/</span>
                        <span className="text-sm text-zinc-400">{log.city}</span>
                      </div>
                    </td>
                    <td className="px-4 py-3 whitespace-nowrap text-center">
                      <span className="text-lg font-semibold text-zinc-100">{log.actionCount}</span>
                    </td>
                    <td className="px-4 py-3 whitespace-nowrap">
                      {log.suspicious ? (
                        <span className="px-2 py-1 bg-red-500 rounded-full text-xs text-white">可疑</span>
                      ) : log.blocked ? (
                        <span className="px-2 py-1 bg-gray-500 rounded-full text-xs text-white">已封禁</span>
                      ) : (
                        <span className="px-2 py-1 bg-green-500 rounded-full text-xs text-white">正常</span>
                      )}
                    </td>
                    <td className="px-4 py-3 whitespace-nowrap text-sm text-zinc-400">
                      {log.lastActivity}
                    </td>
                    <td className="px-4 py-3 whitespace-nowrap">
                      <div className="flex gap-2">
                        {!log.blocked && (
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              setShowBlockModal(true);
                            }}
                            className="p-1 bg-red-600 hover:bg-red-700 text-white rounded transition-colors"
                            title="封禁此 IP"
                          >
                            <Ban className="h-4 w-4" />
                          </button>
                        )}
                        {log.blocked && (
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              handleUnblock(log.id);
                            }}
                            className="p-1 bg-green-600 hover:bg-green-700 text-white rounded transition-colors"
                            title="解封此 IP"
                          >
                            <CheckCircle className="h-4 w-4" />
                          </button>
                        )}
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                          }}
                          className="p-1 bg-zinc-700 hover:bg-zinc-600 text-white rounded transition-colors"
                          title="查看详情"
                        >
                          <Filter className="h-4 w-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </motion.div>
      </div>

      {selectedLog && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 max-w-2xl w-full"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl font-bold mb-6 text-zinc-100">IP 日志详情</h3>
            
            <div className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <p className="text-sm text-zinc-400 mb-2">IP 地址</p>
                  <p className="text-lg font-mono text-zinc-100">{selectedLog.ipAddress}</p>
                </div>
                <div>
                  <p className="text-sm text-zinc-400 mb-2">国家/地区</p>
                  <p className="text-lg text-zinc-100">{selectedLog.country} / {selectedLog.city}</p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <p className="text-sm text-zinc-400 mb-2">操作数</p>
                  <p className="text-lg font-bold text-zinc-100">{selectedLog.actionCount}</p>
                </div>
                <div>
                  <p className="text-sm text-zinc-400 mb-2">状态</p>
                  <p className="text-lg font-semibold">
                    {selectedLog.suspicious ? (
                      <span className="text-red-500">可疑</span>
                    ) : selectedLog.blocked ? (
                      <span className="text-gray-500">已封禁</span>
                    ) : (
                      <span className="text-green-500">正常</span>
                    )}
                  </p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <p className="text-sm text-zinc-400 mb-2">创建时间</p>
                  <p className="text-lg text-zinc-100">{new Date(selectedLog.createdAt).toLocaleString("zh-CN")}</p>
                </div>
                <div>
                  <p className="text-sm text-zinc-400 mb-2">最后活动</p>
                  <p className="text-lg text-zinc-100">{selectedLog.lastActivity}</p>
                </div>
              </div>

              <div className="bg-zinc-800 rounded-lg p-4">
                <h4 className="text-sm font-semibold text-zinc-100 mb-3">活动历史</h4>
                <div className="space-y-2 text-sm text-zinc-400">
                  <p>• 2024-03-15 10:30:00 - 首次记录</p>
                  <p>• 2024-03-15 10:25:00 - 5 次操作</p>
                  <p>• 2024-03-15 10:20:00 - 标记为可疑</p>
                  <p>• 2024-03-15 10:15:00 - 8 次操作</p>
                </div>
              </div>
            </div>

            <div className="flex gap-3">
              <button
                onClick={() => setShowBlockModal(false)}
                className="flex-1 px-4 py-2 bg-zinc-700 hover:bg-zinc-600 text-white rounded-lg transition-colors"
              >
                关闭
              </button>
            </div>
          </motion.div>
        </div>
      )}

      {showBlockModal && selectedLog && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 max-w-md w-full"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl font-bold mb-6 text-zinc-100">
              {selectedLog.blocked ? "解封 IP 地址" : "封禁 IP 地址"}
            </h3>
            
            <div className="space-y-4">
              <div>
                <p className="text-sm text-zinc-400 mb-2">IP 地址</p>
                <p className="text-lg font-mono text-zinc-100">{selectedLog.ipAddress}</p>
              </div>

              <div>
                <p className="text-sm text-zinc-400 mb-2">封禁原因</p>
                <textarea
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500 min-h-[80px]"
                  placeholder="输入封禁原因..."
                  rows={3}
                />
              </div>

              <div className="flex gap-3">
                <button
                  onClick={() => {
                    if (selectedLog.blocked) {
                      handleUnblock(selectedLog.id);
                    } else {
                      handleBlock(selectedLog.id);
                    }
                    setShowBlockModal(false);
                  }}
                  className={cn(
                    "flex-1 px-4 py-2 rounded-lg transition-colors",
                    selectedLog.blocked ? "bg-green-600 hover:bg-green-700" : "bg-red-600 hover:bg-red-700"
                  )}
                >
                  {selectedLog.blocked ? (
                    <>
                      <CheckCircle className="h-5 w-5 mr-2" />
                      确认解封
                    </>
                  ) : (
                    <>
                      <Ban className="h-5 w-5 mr-2" />
                      确认封禁
                    </>
                  )}
                </button>
                <button
                  onClick={() => setShowBlockModal(false)}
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

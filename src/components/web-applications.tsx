"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { ExternalLink, Globe, Zap, Archive } from "lucide-react";
import { cn } from "@/lib/utils";

const webApps = [
  {
    name: "Code Snippet Manager",
    description: "高效管理代码片段，支持多语言语法高亮和标签分类",
    icon: Globe,
    status: "Live",
    statusColor: "green",
    link: "#",
  },
  {
    name: "API Tester",
    description: "快速测试 RESTful API，支持请求历史和自动化测试",
    icon: Zap,
    status: "Beta",
    statusColor: "yellow",
    link: "#",
  },
  {
    name: "JSON Formatter",
    description: "在线 JSON 格式化工具，支持压缩、美化、校验",
    icon: Archive,
    status: "Live",
    statusColor: "green",
    link: "#",
  },
  {
    name: "Markdown Editor",
    description: "实时预览 Markdown 编辑器，支持导出 PDF 和 HTML",
    icon: Globe,
    status: "Beta",
    statusColor: "yellow",
    link: "#",
  },
  {
    name: "Image Optimizer",
    description: "在线图片压缩和优化工具，支持多种格式",
    icon: Zap,
    status: "Live",
    statusColor: "green",
    link: "#",
  },
  {
    name: "Color Palette",
    description: "生成和管理配色方案，支持多种色彩模式",
    icon: Archive,
    status: "Archived",
    statusColor: "gray",
    link: "#",
  },
];

const statusColors = {
  green: "bg-green-500/10 text-green-500",
  yellow: "bg-yellow-500/10 text-yellow-500",
  gray: "bg-gray-500/10 text-gray-500",
};

export function WebApplications() {
  return (
    <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 sm:py-16 lg:py-20">
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true }}
        transition={{ duration: 0.6 }}
        className="mb-8 sm:mb-12"
      >
        <h2 className="text-2xl sm:text-3xl font-bold mb-4 flex items-center">
          <span className="w-2 h-8 bg-primary mr-3 rounded-full" />
          Web 应用
        </h2>
        <p className="text-muted-foreground text-sm sm:text-base">
          探索我们的在线工具和应用程序
        </p>
      </motion.div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
        {webApps.map((app, index) => (
          <motion.div
            key={app.name}
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ duration: 0.6, delay: index * 0.1 }}
            whileHover={{ y: -4 }}
            className={cn(
              "group relative bg-card border border-border rounded-2xl p-6",
              "hover:border-primary/50 transition-all duration-300",
              "hover:shadow-lg hover:shadow-primary/5"
            )}
          >
            <div
              className={cn(
                "w-12 h-12 rounded-lg flex items-center justify-center mb-4",
                "bg-primary/10 text-primary"
              )}
            >
              <app.icon className="h-6 w-6" />
            </div>

            <h3 className="text-lg sm:text-xl font-semibold mb-2">
              {app.name}
            </h3>

            <p className="text-muted-foreground text-sm mb-4 line-clamp-2">
              {app.description}
            </p>

            <div className="flex items-center justify-between">
              <span
                className={cn(
                  "text-xs px-2 py-1 rounded-full font-medium",
                  statusColors[app.statusColor as keyof typeof statusColors]
                )}
              >
                {app.status}
              </span>

              <a
                href={app.link}
                className={cn(
                  "flex items-center gap-1 text-primary text-sm font-medium",
                  "group-hover:underline"
                )}
              >
                立即使用
                <ExternalLink className="h-4 w-4" />
              </a>
            </div>
          </motion.div>
        ))}
      </div>
    </section>
  );
}

"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { ArrowRight, Clock, Tag } from "lucide-react";
import { cn } from "@/lib/utils";

const articles = [
  {
    title: "React 19 新特性深度解析",
    excerpt: "探索 React 19 带来的新功能和性能优化",
    category: "React",
    updatedAt: "2024-01-15",
    readTime: "8 min",
  },
  {
    title: "Golang 并发编程最佳实践",
    excerpt: "深入理解 Go 语言的并发模型和 goroutine",
    category: "Golang",
    updatedAt: "2024-01-10",
    readTime: "12 min",
  },
  {
    title: "常见算法面试题解析",
    excerpt: "系统讲解高频面试算法题和解题思路",
    category: "算法",
    updatedAt: "2024-01-08",
    readTime: "15 min",
  },
  {
    title: "产品思维与技术实现",
    excerpt: "如何平衡产品需求和技术可行性",
    category: "产品思考",
    updatedAt: "2024-01-05",
    readTime: "10 min",
  },
  {
    title: "Next.js 15 性能优化指南",
    excerpt: "提升 Next.js 应用性能的实用技巧",
    category: "React",
    updatedAt: "2024-01-03",
    readTime: "9 min",
  },
  {
    title: "TypeScript 高级类型系统",
    excerpt: "掌握 TypeScript 的高级类型和泛型",
    category: "TypeScript",
    updatedAt: "2024-01-01",
    readTime: "11 min",
  },
];

const categoryColors: Record<string, string> = {
  React: "bg-blue-500/10 text-blue-500 border-blue-500/20",
  Golang: "bg-cyan-500/10 text-cyan-500 border-cyan-500/20",
  算法: "bg-purple-500/10 text-purple-500 border-purple-500/20",
  产品思考: "bg-pink-500/10 text-pink-500 border-pink-500/20",
  TypeScript: "bg-blue-600/10 text-blue-600 border-blue-600/20",
};

export function KnowledgeBase() {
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
          知识库
        </h2>
        <p className="text-muted-foreground text-sm sm:text-base">
          技术文章和学习笔记
        </p>
      </motion.div>

      <div className="space-y-3 sm:space-y-4">
        {articles.map((article, index) => (
          <motion.article
            key={article.title}
            initial={{ opacity: 0, x: -20 }}
            whileInView={{ opacity: 1, x: 0 }}
            viewport={{ once: true }}
            transition={{ duration: 0.6, delay: index * 0.1 }}
            whileHover={{ x: 4 }}
            className={cn(
              "group relative bg-card border border-border rounded-xl p-4 sm:p-6",
              "hover:border-primary/50 transition-all duration-300",
              "cursor-pointer"
            )}
          >
            <div className="flex flex-col sm:flex-row sm:items-start gap-4">
              <div className="flex-1">
                <div className="flex items-center gap-2 mb-2">
                  <span
                    className={cn(
                      "text-xs px-2 py-1 rounded-full border font-medium",
                      categoryColors[article.category]
                    )}
                  >
                    {article.category}
                  </span>
                </div>

                <h3 className="text-base sm:text-lg font-semibold mb-2 group-hover:text-primary transition-colors">
                  {article.title}
                </h3>

                <p className="text-sm text-muted-foreground line-clamp-2">
                  {article.excerpt}
                </p>
              </div>

              <div className="flex sm:flex-col items-center gap-3 sm:gap-2 text-xs text-muted-foreground">
                <div className="flex items-center gap-1">
                  <Clock className="h-3 w-3" />
                  <span>{article.readTime}</span>
                </div>
                <div className="hidden sm:block text-xs">
                  {article.updatedAt}
                </div>
                <ArrowRight className="h-4 w-4 text-primary group-hover:translate-x-1 transition-transform" />
              </div>
            </div>
          </motion.article>
        ))}
      </div>

      <motion.div
        initial={{ opacity: 0, y: 20 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true }}
        transition={{ duration: 0.6, delay: 0.6 }}
        className="mt-8 text-center"
      >
        <button
          className={cn(
            "px-6 py-3 rounded-lg border border-border",
            "hover:bg-secondary hover:border-primary/50",
            "transition-all font-medium text-sm"
          )}
        >
          查看全部文章
        </button>
      </motion.div>
    </section>
  );
}

"use client";

import * as React from "react";
import { motion, AnimatePresence } from "framer-motion";
import { 
  Save, 
  Eye, 
  FileText, 
  ImagePlus, 
  X, 
  Bold, 
  Italic, 
  List, 
  Heading1, 
  Heading2, 
  Heading3,
  Link,
  Code,
  Type,
  Calendar,
  Tag,
  Plus
} from "lucide-react";
import { cn } from "@/lib/utils";

interface Article {
  id: string;
  title: string;
  slug: string;
  content: string;
  excerpt: string;
  coverImage: string | null;
  tags: string[];
  status: "draft" | "published" | "hidden";
  seoTitle: string;
  seoDescription: string;
  createdAt: string;
  updatedAt: string;
}

export function ArticleEditor() {
  const [article, setArticle] = React.useState<Partial<Article>>({
    title: "",
    slug: "",
    content: "",
    excerpt: "",
    coverImage: null,
    tags: [],
    status: "draft",
    seoTitle: "",
    seoDescription: "",
  });
  const [showPreview, setShowPreview] = React.useState(false);
  const [activeTab, setActiveTab] = React.useState<"edit" | "preview" | "seo">("edit");

  const handleSave = () => {
    console.log("保存文章:", article);
  };

  const handlePublish = () => {
    setArticle({ ...article, status: "published" });
    console.log("发布文章:", article);
  };

  const handleAddTag = (tag: string) => {
    if (!article.tags?.includes(tag)) {
      setArticle({ ...article, tags: [...(article.tags || []), tag] });
    }
  };

  const handleRemoveTag = (tag: string) => {
    setArticle({ ...article, tags: (article.tags || []).filter((t) => t !== tag) });
  };

  return (
    <div className="min-h-screen bg-zinc-950 text-zinc-100">
      <div className="flex">
        <div className="w-64 bg-zinc-900 border-r border-zinc-800 flex flex-col">
          <div className="p-6 space-y-2">
            <h2 className="text-xl font-bold text-zinc-100">文章编辑器</h2>
            <div className="space-y-4">
              <button
                onClick={() => setActiveTab("edit")}
                className={cn(
                  "w-full flex items-center gap-3 px-4 py-3 rounded-lg transition-colors",
                  activeTab === "edit" ? "bg-zinc-800 text-white" : "text-zinc-400 hover:text-zinc-200"
                )}
              >
                <FileText className="h-5 w-5" />
                <span>编辑</span>
              </button>
              <button
                onClick={() => setActiveTab("preview")}
                className={cn(
                  "w-full flex items-center gap-3 px-4 py-3 rounded-lg transition-colors",
                  activeTab === "preview" ? "bg-zinc-800 text-white" : "text-zinc-400 hover:text-zinc-200"
                )}
              >
                <Eye className="h-5 w-5" />
                <span>预览</span>
              </button>
              <button
                onClick={() => setActiveTab("seo")}
                className={cn(
                  "w-full flex items-center gap-3 px-4 py-3 rounded-lg transition-colors",
                  activeTab === "seo" ? "bg-zinc-800 text-white" : "text-zinc-400 hover:text-zinc-200"
                )}
              >
                <Type className="h-5 w-5" />
                <span>SEO 设置</span>
              </button>
            </div>
          </div>
        </div>

        <main className="flex-1 overflow-hidden">
          <div className="flex-1 flex-col overflow-y-auto">
            <div className="p-8">
              <AnimatePresence mode="wait">
                {activeTab === "edit" && (
                  <motion.div
                    initial={{ opacity: 0, x: 20 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: -20 }}
                    transition={{ duration: 0.3 }}
                    className="space-y-6"
                  >
                    <div className="space-y-4">
                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">文章标题</label>
                        <input
                          type="text"
                          value={article.title}
                          onChange={(e) => setArticle({ ...article, title: e.target.value })}
                          className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="输入文章标题..."
                        />
                      </div>

                      <div className="grid grid-cols-2 gap-4">
                        <div>
                          <label className="block text-sm font-medium text-zinc-400 mb-2">URL Slug</label>
                          <input
                            type="text"
                            value={article.slug}
                            onChange={(e) => setArticle({ ...article, slug: e.target.value })}
                            className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                            placeholder="url-slug"
                          />
                        </div>
                        <div>
                          <label className="block text-sm font-medium text-zinc-400 mb-2">封面图片</label>
                          <div className="flex items-center gap-2">
                            <input
                              type="text"
                              value={article.coverImage || ""}
                              onChange={(e) => setArticle({ ...article, coverImage: e.target.value || null })}
                              className="flex-1 bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                              placeholder="图片 URL 或上传"
                            />
                            <button
                              type="button"
                              className="p-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
                            >
                              <ImagePlus className="h-5 w-5" />
                            </button>
                          </div>
                        </div>
                      </div>

                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">摘要</label>
                        <textarea
                          value={article.excerpt}
                          onChange={(e) => setArticle({ ...article, excerpt: e.target.value })}
                          className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500 min-h-[100px]"
                          placeholder="输入文章摘要..."
                          rows={3}
                        />
                      </div>

                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">标签</label>
                        <div className="flex flex-wrap gap-2">
                          {(article.tags || []).map((tag) => (
                            <span
                              key={tag}
                              className="px-3 py-1 bg-zinc-800 border border-zinc-700 rounded-full text-sm text-zinc-300 flex items-center gap-2"
                            >
                              <Tag className="h-4 w-4" />
                              {tag}
                              <button
                                type="button"
                                onClick={() => handleRemoveTag(tag)}
                                className="ml-1 text-zinc-500 hover:text-zinc-400 transition-colors"
                              >
                                <X className="h-3 w-3" />
                              </button>
                            </span>
                          ))}
                          <button
                            type="button"
                            onClick={() => {
                              const newTag = prompt("输入新标签:");
                              if (newTag) {
                                handleAddTag(newTag);
                              }
                            }}
                            className="px-3 py-1 bg-zinc-800 border border-zinc-700 rounded-lg text-zinc-300 hover:bg-zinc-700 transition-colors"
                          >
                            <Plus className="h-4 w-4" />
                            添加标签
                          </button>
                        </div>
                      </div>

                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">内容 (Markdown)</label>
                        <textarea
                          value={article.content}
                          onChange={(e) => setArticle({ ...article, content: e.target.value })}
                          className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500 min-h-[400px] font-mono"
                          placeholder="开始写作... (支持 Markdown)"
                          rows={15}
                        />
                      </div>
                    </div>

                    <div className="flex gap-3">
                      <button
                        onClick={handleSave}
                        className="flex-1 px-6 py-3 bg-zinc-800 hover:bg-zinc-700 text-white rounded-lg transition-colors"
                      >
                        <Save className="h-5 w-5 mr-2" />
                        保存草稿
                      </button>
                      <button
                        onClick={handlePublish}
                        className="flex-1 px-6 py-3 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
                      >
                        <FileText className="h-5 w-5 mr-2" />
                        发布文章
                      </button>
                    </div>
                  </motion.div>
                )}

                {activeTab === "preview" && (
                  <motion.div
                    initial={{ opacity: 0, x: 20 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: -20 }}
                    transition={{ duration: 0.3 }}
                    className="space-y-6"
                  >
                    <div className="bg-zinc-900 border border-zinc-800 rounded-xl p-6">
                      <h3 className="text-xl font-bold mb-4 text-zinc-100">预览</h3>
                      <div className="prose prose-invert max-w-none">
                        <h1 className="text-3xl font-bold mb-4">{article.title || "无标题"}</h1>
                        {article.coverImage && (
                          <img
                            src={article.coverImage}
                            alt={article.title}
                            className="w-full h-64 object-cover rounded-lg mb-6"
                          />
                        )}
                        <p className="text-lg text-zinc-300 mb-4">{article.excerpt}</p>
                        <div className="flex flex-wrap gap-2 mb-4">
                          {(article.tags || []).map((tag) => (
                            <span
                              key={tag}
                              className="px-3 py-1 bg-zinc-800 border border-zinc-700 rounded-full text-sm text-zinc-300"
                            >
                              <Tag className="h-4 w-4" />
                              {tag}
                            </span>
                          ))}
                        </div>
                        <div
                          className="prose prose-invert prose-headings:font-bold prose-a:text-blue-400 prose-strong:text-blue-400"
                          dangerouslySetInnerHTML={{ __html: article.content || '' }}
                        />
                      </div>
                    </div>
                  </motion.div>
                )}

                {activeTab === "seo" && (
                  <motion.div
                    initial={{ opacity: 0, x: 20 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: -20 }}
                    transition={{ duration: 0.3 }}
                    className="space-y-6"
                  >
                    <div className="space-y-4">
                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">SEO 标题</label>
                        <input
                          type="text"
                          value={article.seoTitle}
                          onChange={(e) => setArticle({ ...article, seoTitle: e.target.value })}
                          className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                          placeholder="用于搜索引擎的标题"
                        />
                      </div>

                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">SEO 描述</label>
                        <textarea
                          value={article.seoDescription}
                          onChange={(e) => setArticle({ ...article, seoDescription: e.target.value })}
                          className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500 min-h-[100px]"
                          placeholder="用于搜索引擎的描述..."
                          rows={4}
                        />
                      </div>

                      <div>
                        <label className="block text-sm font-medium text-zinc-400 mb-2">文章状态</label>
                        <select
                          value={article.status}
                          onChange={(e) => setArticle({ ...article, status: e.target.value as Article["status"] })}
                          className="w-full bg-zinc-900 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          <option value="draft">草稿</option>
                          <option value="published">已发布</option>
                          <option value="hidden">隐藏</option>
                        </select>
                      </div>

                      <div className="bg-zinc-800 border border-zinc-700 rounded-lg p-4">
                        <h4 className="text-sm font-semibold text-zinc-100 mb-3">SEO 预览</h4>
                        <div className="space-y-2 text-sm text-zinc-400">
                          <p><strong>标题:</strong> {article.seoTitle || "未设置"}</p>
                          <p><strong>描述:</strong> {article.seoDescription || "未设置"}</p>
                          <p><strong>状态:</strong> {article.status}</p>
                          <p><strong>标签:</strong> {(article.tags || []).join(", ") || "无"}</p>
                        </div>
                      </div>
                    </div>
                  </motion.div>
                )}
              </AnimatePresence>
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}

"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { 
  Plus, 
  X, 
  Edit, 
  Tag as TagIcon,
  Search
} from "lucide-react";
import { cn } from "@/lib/utils";

interface Tag {
  id: string;
  name: string;
  color: string;
  count: number;
  createdAt: string;
}

const initialTags: Tag[] = [
  { id: "1", name: "React", color: "bg-blue-500", count: 8, createdAt: "2024-01-15" },
  { id: "2", name: "TypeScript", color: "bg-blue-600", count: 12, createdAt: "2024-01-20" },
  { id: "3", name: "Next.js", color: "bg-indigo-500", count: 6, createdAt: "2024-01-25" },
  { id: "4", name: "工具", color: "bg-green-500", count: 15, createdAt: "2024-02-01" },
  { id: "5", name: "API", color: "bg-purple-500", count: 9, createdAt: "2024-02-15" },
  { id: "6", name: "开发", color: "bg-pink-500", count: 7, createdAt: "2024-03-01" },
  { id: "7", name: "设计", color: "bg-yellow-500", count: 4, createdAt: "2024-03-15" },
];

export function TagManagement() {
  const [tags, setTags] = React.useState<Tag[]>(initialTags);
  const [searchQuery, setSearchQuery] = React.useState("");
  const [selectedTag, setSelectedTag] = React.useState<Tag | null>(null);
  const [showCreateModal, setShowCreateModal] = React.useState(false);
  const [editingTag, setEditingTag] = React.useState<Partial<Tag> | null>(null);

  const filteredTags = tags.filter(
    (tag) =>
      tag.name.toLowerCase().includes(searchQuery.toLowerCase())
  );

  const handleCreateTag = () => {
    const newTag = {
      id: Date.now().toString(),
      name: "",
      color: "bg-zinc-600",
      count: 0,
      createdAt: new Date().toISOString(),
    };
    setTags([...tags, newTag]);
    setShowCreateModal(false);
  };

  const handleUpdateTag = () => {
    if (editingTag && editingTag.id) {
      setTags(tags.map((tag) =>
        tag.id === editingTag.id ? { ...tag, ...editingTag } as Tag : tag
      ));
      setEditingTag(null);
    }
  };

  const handleDeleteTag = (tagId: string) => {
    setTags(tags.filter((tag) => tag.id !== tagId));
    if (selectedTag?.id === tagId) {
      setSelectedTag(null);
    }
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
      className="space-y-6"
    >
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold text-zinc-100">标签管理</h2>
        <button
          onClick={() => setShowCreateModal(true)}
          className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
        >
          <Plus className="h-5 w-5 mr-2" />
          新建标签
        </button>
      </div>

      <div className="mb-6">
        <input
          type="text"
          placeholder="搜索标签..."
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          className="w-full px-4 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
        />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredTags.map((tag) => (
          <motion.div
            key={tag.id}
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            whileHover={{ scale: 1.05 }}
            className="bg-zinc-900 border border-zinc-800 rounded-xl p-6 cursor-pointer transition-all"
            onClick={() => setSelectedTag(tag)}
          >
            <div className="flex items-center justify-between mb-4">
              <div className="flex items-center gap-3">
                <div className={cn("w-12 h-12 rounded-xl flex items-center justify-center", tag.color)}>
                  <TagIcon className="h-6 w-6 text-white" />
                </div>
                <div>
                  <h3 className="text-lg font-semibold text-zinc-100">{tag.name}</h3>
                  <p className="text-sm text-zinc-400">
                    {tag.count} 个项目
                  </p>
                  <p className="text-xs text-zinc-500">
                    创建于 {new Date(tag.createdAt).toLocaleDateString("zh-CN")}
                  </p>
                </div>
              </div>
              <div className="flex gap-2">
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    setEditingTag(tag);
                  }}
                  className="p-2 bg-zinc-800 hover:bg-zinc-700 text-white rounded-lg transition-colors"
                >
                  <Edit className="h-4 w-4" />
                </button>
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    handleDeleteTag(tag.id);
                  }}
                  className="p-2 bg-red-600 hover:bg-red-700 text-white rounded-lg transition-colors"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>
            </div>

            <div className="border-t border-zinc-700 pt-4">
              <div className="flex items-center justify-between">
                <div className="flex gap-2">
                  <div className="flex items-center gap-2">
                    <Search className="h-4 w-4 text-zinc-400" />
                    <span className="text-sm text-zinc-400">使用次数</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <TagIcon className="h-4 w-4 text-zinc-400" />
                    <span className="text-sm text-zinc-400">颜色</span>
                  </div>
                </div>
              </div>
              <span className="text-xs text-zinc-500">
                {new Date(tag.createdAt).toLocaleDateString("zh-CN")}
              </span>
            </div>
          </motion.div>
        ))}
      </div>

      {selectedTag && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 max-w-md w-full"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl font-bold mb-6 text-zinc-100">编辑标签</h3>
            
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">标签名称</label>
                <input
                  type="text"
                  defaultValue={selectedTag.name}
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">标签颜色</label>
                <div className="grid grid-cols-6 gap-2">
                  {["bg-blue-500", "bg-blue-600", "bg-indigo-500", "bg-green-500", "bg-purple-500", "bg-pink-500", "bg-yellow-500", "bg-zinc-600"].map((color) => (
                    <button
                      key={color}
                      type="button"
                      onClick={() => setEditingTag({ ...selectedTag, color })}
                      className={cn(
                        "w-8 h-8 rounded-lg flex items-center justify-center transition-all",
                        editingTag?.color === color ? "ring-2 ring-offset-2 ring-blue-500" : ""
                      )}
                    >
                      <div className={cn("w-6 h-6 rounded-full", color)} />
                    </button>
                  ))}
                </div>
              </div>
            </div>

            <div className="flex gap-3">
              <button
                onClick={handleUpdateTag}
                className="flex-1 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
              >
                保存更新
              </button>
              <button
                onClick={() => setSelectedTag(null)}
                className="flex-1 px-4 py-2 bg-zinc-700 hover:bg-zinc-600 text-white rounded-lg transition-colors"
              >
                取消
              </button>
            </div>
          </motion.div>
        </div>
      )}

      {showCreateModal && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 max-w-md w-full"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl font-bold mb-6 text-zinc-100">新建标签</h3>
            
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">标签名称</label>
                <input
                  type="text"
                  value={editingTag?.name || ""}
                  onChange={(e) => setEditingTag({ ...editingTag, name: e.target.value })}
                  className="w-full bg-zinc-800 border border-zinc-700 rounded-lg p-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
                  placeholder="输入标签名称..."
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-zinc-400 mb-2">标签颜色</label>
                <div className="grid grid-cols-6 gap-2">
                  {["bg-blue-500", "bg-blue-600", "bg-indigo-500", "bg-green-500", "bg-purple-500", "bg-pink-500", "bg-yellow-500", "bg-zinc-600"].map((color) => (
                    <button
                      key={color}
                      type="button"
                      onClick={() => setEditingTag({ ...editingTag, color })}
                      className={cn(
                        "w-8 h-8 rounded-lg flex items-center justify-center transition-all",
                        editingTag?.color === color ? "ring-2 ring-offset-2 ring-blue-500" : ""
                      )}
                    >
                      <div className={cn("w-6 h-6 rounded-full", color)} />
                    </button>
                  ))}
                </div>
              </div>
            </div>

            <div className="flex gap-3">
              <button
                onClick={handleCreateTag}
                className="flex-1 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
              >
                创建标签
              </button>
              <button
                onClick={() => setShowCreateModal(false)}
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

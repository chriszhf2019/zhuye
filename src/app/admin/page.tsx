"use client";

import { useAuth, UserButton, useUser } from "@clerk/nextjs";
import { redirect, useRouter } from "next/navigation";
import { motion } from "framer-motion";

export default function AdminPage() {
  const { isLoaded, isSignedIn } = useAuth();
  const { user } = useUser();
  const router = useRouter();

  if (!isLoaded) {
    return (
      <div className="min-h-screen bg-zinc-950 text-zinc-100 flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-2 border-zinc-700 border-t-blue-500"></div>
        <p className="mt-4 text-zinc-400">加载中...</p>
      </div>
    );
  }

  if (!isSignedIn) {
    redirect("/login");
    return null;
  }

  return (
    <div className="min-h-screen bg-zinc-950 text-zinc-100">
      <div className="flex">
        <div className="w-64 bg-zinc-900 border-r border-zinc-800 flex flex-col">
          <div className="p-6 space-y-2">
            <h2 className="text-xl font-bold text-zinc-100">VeloLabs Admin</h2>
            <p className="text-sm text-zinc-400">实验室管理后台</p>
          </div>

          <div className="mt-6 border-t border-zinc-800 p-6">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-lg font-semibold text-zinc-100">管理员信息</h3>
              <UserButton />
            </div>
          </div>

          <div className="flex items-center gap-2 mb-4">
            <div className="flex items-center gap-2">
              <div className="w-10 h-10 rounded-full bg-primary flex items-center justify-center">
                <span className="text-primary-foreground font-bold text-lg">V</span>
              </div>
              <div>
                <p className="text-sm text-zinc-400">当前管理员</p>
                <p className="text-base font-semibold text-zinc-100">{user?.emailAddresses[0]?.emailAddress || 'admin@velolabs.top'}</p>
              </div>
            </div>
            <button
              onClick={() => router.push("/login")}
              className="p-2 bg-zinc-800 hover:bg-zinc-700 text-white rounded-lg transition-colors"
            >
              切换账号
            </button>
          </div>
        </div>

        <main className="flex-1 overflow-hidden">
          <div className="flex-1 flex-col overflow-y-auto">
            <div className="p-8">
              <motion.div
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.6 }}
              >
                <div className="space-y-6">
                  <div className="flex items-center justify-between mb-6">
                    <h2 className="text-2xl font-bold text-zinc-100">欢迎回来，管理员</h2>
                    <p className="text-sm text-zinc-400">您已成功登录 VeloLabs 管理后台</p>
                  </div>

                  <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
                    <div className="bg-zinc-900 border border-zinc-800 rounded-xl p-6">
                      <h3 className="text-lg font-semibold mb-4 text-zinc-100">快速操作</h3>
                      <div className="grid grid-cols-2 gap-4">
                        <button
                          onClick={() => router.push("/admin?tab=content")}
                          className="p-4 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
                        >
                          管理内容
                        </button>
                        <button
                          onClick={() => router.push("/admin?tab=articles")}
                          className="p-4 bg-green-600 hover:bg-green-700 text-white rounded-lg transition-colors"
                        >
                          管理文章
                        </button>
                      </div>

                      <div className="bg-zinc-800 rounded-lg p-4">
                        <h4 className="text-base font-semibold text-zinc-100 mb-2">数据概览</h4>
                        <div className="space-y-2 text-sm text-zinc-400">
                          <p>• 总项目数: 3</p>
                          <p>• 总文章数: 2</p>
                          <p>• 总访问量: 1,245,678</p>
                          <p>• 总有用数: 12,345</p>
                          <p>• 总加油数: 5,678</p>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </motion.div>
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}

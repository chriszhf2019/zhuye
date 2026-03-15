"use client";

import * as React from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Smartphone, QrCode, Download, ExternalLink } from "lucide-react";
import { cn } from "@/lib/utils";

const mobileApps = [
  {
    name: "任务清单",
    description: "简洁高效的任务管理应用",
    type: "Mini-program",
    icon: Smartphone,
    color: "bg-blue-500",
    qrCode: "#",
  },
  {
    name: "记账助手",
    description: "智能记账，轻松理财",
    type: "Mini-program",
    icon: Smartphone,
    color: "bg-green-500",
    qrCode: "#",
  },
  {
    name: "健康追踪",
    description: "记录运动和健康数据",
    type: "App",
    icon: Download,
    color: "bg-purple-500",
    downloadLink: "#",
  },
  {
    name: "天气助手",
    description: "实时天气和空气质量",
    type: "Mini-program",
    icon: Smartphone,
    color: "bg-yellow-500",
    qrCode: "#",
  },
];

export function MobileApps() {
  const [selectedApp, setSelectedApp] = React.useState<string | null>(null);

  return (
    <>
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
            小程序与 App
          </h2>
          <p className="text-muted-foreground text-sm sm:text-base">
            移动端应用，随时随地使用
          </p>
        </motion.div>

        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 sm:gap-6">
          {mobileApps.map((app, index) => (
            <motion.div
              key={app.name}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ duration: 0.6, delay: index * 0.1 }}
              whileHover={{ scale: 1.05 }}
              onClick={() => {
                if (app.type === "Mini-program") {
                  setSelectedApp(app.name);
                }
              }}
              className={cn(
                "group relative bg-card border border-border rounded-2xl p-6",
                "hover:border-primary/50 transition-all duration-300",
                "cursor-pointer",
                "flex flex-col items-center text-center"
              )}
            >
              <div
                className={cn(
                  "w-16 h-16 rounded-2xl flex items-center justify-center mb-4",
                  "text-white shadow-lg",
                  app.color
                )}
              >
                <app.icon className="h-8 w-8" />
              </div>

              <h3 className="text-base sm:text-lg font-semibold mb-2">
                {app.name}
              </h3>

              <p className="text-muted-foreground text-xs sm:text-sm mb-3 line-clamp-2">
                {app.description}
              </p>

              <div className="mt-auto">
                {app.type === "Mini-program" ? (
                  <button
                    className={cn(
                      "flex items-center gap-1 text-primary text-xs sm:text-sm font-medium",
                      "group-hover:underline"
                    )}
                  >
                    <QrCode className="h-4 w-4" />
                    扫码体验
                  </button>
                ) : (
                  <a
                    href={app.downloadLink}
                    onClick={(e) => e.stopPropagation()}
                    className={cn(
                      "flex items-center gap-1 text-primary text-xs sm:text-sm font-medium",
                      "group-hover:underline"
                    )}
                  >
                    <Download className="h-4 w-4" />
                    立即下载
                  </a>
                )}
              </div>

              {app.type === "Mini-program" && (
                <div className="absolute top-2 right-2">
                  <span className="text-xs px-2 py-1 bg-secondary rounded-full text-muted-foreground">
                    小程序
                  </span>
                </div>
              )}
            </motion.div>
          ))}
        </div>
      </section>

      <AnimatePresence>
        {selectedApp && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4"
            onClick={() => setSelectedApp(null)}
          >
            <motion.div
              initial={{ scale: 0.9, opacity: 0 }}
              animate={{ scale: 1, opacity: 1 }}
              exit={{ scale: 0.9, opacity: 0 }}
              className="bg-card border border-border rounded-2xl p-8 max-w-sm w-full"
              onClick={(e) => e.stopPropagation()}
            >
              <div className="text-center">
                <h3 className="text-xl font-semibold mb-4">
                  {selectedApp}
                </h3>
                <div className="bg-white rounded-lg p-4 mb-4">
                  <div className="w-48 h-48 bg-gray-100 rounded-lg flex items-center justify-center mx-auto">
                    <QrCode className="h-24 w-24 text-gray-400" />
                  </div>
                </div>
                <p className="text-sm text-muted-foreground mb-4">
                  使用微信扫描二维码体验小程序
                </p>
                <button
                  onClick={() => setSelectedApp(null)}
                  className="w-full px-4 py-2 bg-primary text-primary-foreground rounded-lg hover:bg-primary/90 transition-colors"
                >
                  关闭
                </button>
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
}

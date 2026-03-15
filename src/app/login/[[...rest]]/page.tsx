"use client";

import * as React from "react";
import { motion } from "framer-motion";
import { SignIn } from "@clerk/nextjs";
import { useRouter } from "next/navigation";

export default function LoginPage() {
  const router = useRouter();

  return (
    <div className="min-h-screen bg-zinc-950 text-zinc-100 flex items-center justify-center">
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6 }}
        className="w-full max-w-md"
      >
        <div className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 shadow-2xl">
          <div className="text-center mb-8">
            <div className="w-16 h-16 rounded-xl bg-primary flex items-center justify-center mx-auto mb-6">
              <span className="text-3xl font-bold text-primary-foreground">V</span>
            </div>
            <h1 className="text-3xl font-bold text-zinc-100 mb-2">
              管理员登录
            </h1>
            <p className="text-sm text-zinc-400 mb-6">
              请使用管理员账号登录 VeloLabs 管理后台
            </p>
          </div>

          <SignIn
            routing="path"
            path="/login"
            forceRedirectUrl="/admin"
            signUpUrl="/sign-up"
          />
        </div>
      </motion.div>
    </div>
  );
}
